import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/utils/image_sheet_drawer.dart';
import '../../../../shared/widgets/image_crop_page.dart';
import '../../../../shared/utils/phone_country.dart';
import '../../../../shared/utils/phone_country_picker_sheet.dart';
import '../../../../shared/utils/phone_national_digits_formatter.dart';
import '../../../../shared/widgets/calendar_date_picker_sheet.dart';
import '../../../../shared/widgets/phone_country_flag.dart';
import '../../../../shared/widgets/pasteable_url_field.dart';
import '../../../edit_profile/domain/providers/edit_profile_domain_providers.dart';
import '../../data/baleho_api.dart';
import '../../domain/baleho_models.dart';
import '../providers/baleho_board_provider.dart';
import '../widgets/baleho_deeplink_picker_sheet.dart';
import '../widgets/baleho_referral_search_sheet.dart';
import '../widgets/baleho_slide_content_sheet.dart';

const _kDayPresets = [7, 14, 30];
const _kMinDays = 1;
const _kMaxDays = 30;

/// Selaras API `baleho.validator.ts` (title/body/cta_label).
const _kTitleMax = 120;
const _kBodyMax = 320;
const _kCtaMax = 40;

/// Highlight counter saat sisa sedikit (pola chat/jinye, ~85%).
const _kTitleWarnAt = 100;
const _kBodyWarnAt = 280;
const _kCtaWarnAt = 34;

/// Form pesan slot Baleho - compact, childPad FScaffold, awam.
class BalehoBookPage extends ConsumerStatefulWidget {
  const BalehoBookPage({
    super.key,
    required this.selection,
    this.referralUsername,
  });

  final BalehoSelection selection;
  final String? referralUsername;

  @override
  ConsumerState<BalehoBookPage> createState() => _BalehoBookPageState();
}

/// Satu slide child: hanya media. Judul/CTA/aksi di parent form.
class _FrameForm {
  _FrameForm();

  String mediaType = 'image';
  final mediaUrl = TextEditingController();
  String? uploadedUrl;

  /// Notifier supaya sheet konten tetap rebuild saat upload (drawer return dulu).
  final uploading = ValueNotifier<bool>(false);

  void dispose() {
    uploading.dispose();
    mediaUrl.dispose();
  }
}

class _BalehoBookPageState extends ConsumerState<BalehoBookPage> {
  final _frames = <_FrameForm>[_FrameForm()];

  /// Parent copy: dipakai semua slide di sheet + wire API.
  final _title = TextEditingController();
  final _body = TextEditingController();
  final _cta = TextEditingController();
  final _actionPayload = TextEditingController();
  var _actionType = 'in_app';
  String? _entityType;
  String? _entityId;
  late final TextEditingController _referral;
  late final TextEditingController _daysCtrl;
  var _busy = false;
  var _days = 30;
  String? _reactivateCreativeId;
  String? _reactivateLabel;
  var _reactivateFrameCount = 1;
  List<BalehoCreativeSummary>? _creatives;
  late final TextEditingController _phone;
  var _phoneCountry = kPhoneCountryId;
  late DateTime _startDate;
  late DateTime _endDate;
  var _syncingDuration = false;

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  String _dateLabel(DateTime? d) =>
      d == null ? '' : DateFormat.yMMMMd('id').format(d);

  String get _startsOnWire => DateFormat('yyyy-MM-dd').format(_startDate);

  @override
  void initState() {
    super.initState();
    _referral = TextEditingController(
      text: widget.referralUsername?.trim() ?? '',
    );
    _daysCtrl = TextEditingController(text: '$_days');
    _daysCtrl.addListener(_syncDaysFromCtrl);
    final today = _dateOnly(DateTime.now());
    _startDate = today;
    _endDate = today.add(Duration(days: _days - 1));
    _phone = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) => _prefillPhone());
  }

  @override
  void dispose() {
    _daysCtrl.removeListener(_syncDaysFromCtrl);
    _phone.dispose();
    _referral.dispose();
    _daysCtrl.dispose();
    _title.dispose();
    _body.dispose();
    _cta.dispose();
    _actionPayload.dispose();
    for (final f in _frames) {
      f.dispose();
    }
    super.dispose();
  }

  /// Counter `{current}/{max}` + warn mendekati batas (Forui `counterBuilder`).
  FTextFieldCounterBuilder _charCounter({required int warnAt}) {
    return (context, current, max, focused) {
      if (max == null) return null;
      final theme = context.theme;
      final l10n = AppLocalizations.of(context);
      return Text(
        l10n.balehoFieldCharCount(current, max),
        style: theme.typography.body.xs3.copyWith(
          color: current >= warnAt
              ? theme.colors.destructive
              : theme.colors.mutedForeground,
        ),
      );
    };
  }

  void _syncDaysFromCtrl() {
    _onDaysTextChanged(_daysCtrl.text);
  }

  void _setDays(int value) {
    final next = value.clamp(_kMinDays, _kMaxDays);
    setState(() {
      _days = next;
      final text = '$next';
      if (_daysCtrl.text != text) {
        _daysCtrl.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
      }
      _applyDaysToEndDate(next);
    });
  }

  void _onDaysTextChanged(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits != raw) {
      _daysCtrl.value = TextEditingValue(
        text: digits,
        selection: TextSelection.collapsed(offset: digits.length),
      );
    }
    if (digits.isEmpty) {
      setState(() => _days = 0);
      return;
    }
    final parsed = int.tryParse(digits);
    if (parsed == null) return;
    setState(() {
      _days = parsed;
      _applyDaysToEndDate(parsed);
    });
  }

  Future<void> _prefillPhone() async {
    final result = await ref.read(getMyProfileUseCaseProvider).call();
    if (!mounted) return;
    result.match((_) {}, (profile) {
      final stored = profile.phone?.trim();
      if (stored == null || stored.isEmpty) return;
      final parsed = parseStoredPhone(stored);
      setState(() {
        _phoneCountry = parsed.country;
        _phone.text = parsed.national;
      });
    });
  }

  void _syncDaysFromDates() {
    if (_syncingDuration) return;
    _syncingDuration = true;
    final days = _endDate.difference(_startDate).inDays + 1;
    final clamped = days.clamp(_kMinDays, _kMaxDays);
    setState(() {
      _days = clamped;
      if (_daysCtrl.text != '$clamped') {
        _daysCtrl.value = TextEditingValue(
          text: '$clamped',
          selection: TextSelection.collapsed(offset: '$clamped'.length),
        );
      }
    });
    _syncingDuration = false;
  }

  void _applyDaysToEndDate(int days) {
    if (_syncingDuration) return;
    _syncingDuration = true;
    final clamped = days.clamp(_kMinDays, _kMaxDays);
    final end = _startDate.add(Duration(days: clamped - 1));
    setState(() => _endDate = _dateOnly(end));
    _syncingDuration = false;
  }

  DateTime get _maxEndDate =>
      _startDate.add(const Duration(days: _kMaxDays - 1));

  void _clampEndAfterStartChange() {
    if (_endDate.isBefore(_startDate)) {
      _endDate = _startDate;
    }
    final maxEnd = _maxEndDate;
    if (_endDate.isAfter(maxEnd)) {
      _endDate = maxEnd;
    }
    _syncDaysFromDates();
  }

  bool _isValidBalehoPhone(String digits) {
    return RegExp(r'^62\d{8,13}$').hasMatch(digits) ||
        RegExp(r'^60\d{9,12}$').hasMatch(digits);
  }

  FTile _scheduleTile({
    required String title,
    required String? value,
    required String placeholder,
    required VoidCallback onPress,
  }) {
    return FTile(
      prefix: const Icon(FLucideIcons.calendar, size: 18),
      title: Text(title),
      subtitle: Text(value != null && value.isNotEmpty ? value : placeholder),
      suffix: const Icon(FLucideIcons.chevronRight, size: 16),
      onPress: onPress,
    );
  }

  String _mapError(AppLocalizations l10n, BalehoApiException e) {
    return switch (e.code) {
      'SLOT_TAKEN' => l10n.balehoErrorSlotTaken,
      'BALEHO_ACTIVE_LIMIT' => l10n.balehoErrorActiveLimit,
      'BALEHO_FINGERPRINT_DUP' => l10n.balehoErrorFingerprintDup,
      'BALEHO_UPLOAD_FAILED' => l10n.balehoErrorUpload,
      'BALEHO_CREATE_FAILED' => l10n.balehoErrorCreate,
      'RATE_LIMITED' => l10n.balehoErrorRateLimited,
      _ =>
        e.message.isNotEmpty && !e.message.startsWith('BALEHO_')
            ? e.message
            : l10n.balehoErrorCreate,
    };
  }

  Future<void> _loadCreatives() async {
    try {
      final list = await ref.read(balehoApiProvider).listMyCreatives();
      if (!mounted) return;
      setState(() => _creatives = list);
    } catch (_) {
      if (!mounted) return;
      setState(() => _creatives = const []);
    }
  }

  Future<void> _pickReactivate() async {
    final l10n = AppLocalizations.of(context);
    if (_creatives == null) await _loadCreatives();
    if (!mounted) return;
    final items = _creatives ?? const <BalehoCreativeSummary>[];
    if (items.isEmpty) {
      await showAppErrorSheet(context, message: l10n.balehoReactivateEmpty);
      return;
    }
    final choice = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 8, 0, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FTileGroup(
                  children: [
                    FTile(
                      title: Text(l10n.balehoReactivateTitle),
                      subtitle: Text(l10n.balehoReactivateSubtitle),
                    ),
                    for (final c in items)
                      FTile(
                        title: Text(
                          (c.title?.trim().isNotEmpty ?? false)
                              ? c.title!.trim()
                              : l10n.balehoReactivateUntitled,
                        ),
                        subtitle: Text(
                          c.lastReferralUsername == null ||
                                  c.lastReferralUsername!.isEmpty
                              ? c.id
                              : l10n.balehoReactivateRefHint(
                                  c.lastReferralUsername!,
                                ),
                        ),
                        onPress: () => Navigator.pop(ctx, c.id),
                      ),
                    FTile(
                      title: Text(l10n.balehoReactivateClear),
                      onPress: () => Navigator.pop(ctx, ''),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
    if (!mounted || choice == null) return;
    if (choice.isEmpty) {
      setState(() {
        _reactivateCreativeId = null;
        _reactivateLabel = null;
        _reactivateFrameCount = 1;
      });
      return;
    }
    final picked = items.where((c) => c.id == choice).firstOrNull;
    setState(() {
      _reactivateCreativeId = choice;
      _reactivateLabel = (picked?.title?.trim().isNotEmpty ?? false)
          ? picked!.title!.trim()
          : l10n.balehoReactivateUntitled;
      final n = picked?.frameCount ?? 1;
      _reactivateFrameCount = n < 1 ? 1 : n;
      if (picked?.lastReferralUsername != null &&
          picked!.lastReferralUsername!.isNotEmpty) {
        _referral.text = picked.lastReferralUsername!;
      }
    });
  }

  Future<void> _pickReferralUser() async {
    final picked = await showBalehoReferralSearchSheet(
      context,
      initialQuery: _referral.text.trim(),
    );
    if (!mounted || picked == null) return;
    setState(() => _referral.text = picked.username);
  }

  int get _slideCount {
    if (_reactivateCreativeId != null) {
      return _reactivateFrameCount < 1 ? 1 : _reactivateFrameCount;
    }
    return _frames.isEmpty ? 1 : _frames.length;
  }

  String? _validate(AppLocalizations l10n) {
    final intlPhone = toInternationalPhoneDigits(
      _phoneCountry,
      _phone.text.trim(),
    );
    if (intlPhone.isEmpty || !_isValidBalehoPhone(intlPhone)) {
      return l10n.balehoValidationPhone;
    }
    if (_days < _kMinDays || _days > _kMaxDays) {
      return l10n.balehoValidationDays;
    }
    // Reaktivasi: konten dari creative lama - skip validasi frame.
    if (_reactivateCreativeId != null && _reactivateCreativeId!.isNotEmpty) {
      return null;
    }
    if (_frames.isEmpty) return l10n.balehoValidationNeedFrame;
    final payload = _actionPayload.text.trim();
    if (payload.isEmpty) return l10n.balehoValidationAction;
    if (_actionType == 'external') {
      final u = Uri.tryParse(payload);
      if (u == null || (u.scheme != 'http' && u.scheme != 'https')) {
        return l10n.balehoValidationExternalUrl;
      }
    }
    for (final f in _frames) {
      f.mediaType = 'image';
      final url = (f.uploadedUrl ?? f.mediaUrl.text).trim();
      if (url.isEmpty) return l10n.balehoValidationMediaUrl;
    }
    return null;
  }

  /// Rasio crop = ukuran slot (sel kotak → w:h). Label disederhanakan (4×2 → 2:1).
  CropAspectRatio get _slotCropAspect {
    final w = widget.selection.w;
    final h = widget.selection.h;
    final g = w.gcd(h);
    return CropAspectRatio(label: '${w ~/ g}:${h ~/ g}', ratio: w / h);
  }

  bool get _anyUploading => _frames.any((f) => f.uploading.value);

  Future<void> _pickImage(_FrameForm frame) async {
    final l10n = AppLocalizations.of(context);
    showImageSheetDrawer(
      context,
      lockedAspectRatio: _slotCropAspect,
      onPicked: (file) async {
        frame.uploading.value = true;
        if (mounted) setState(() {});
        try {
          final url = await ref.read(balehoApiProvider).uploadImage(file);
          if (!mounted) return;
          frame.uploadedUrl = url;
          frame.mediaUrl.text = url;
          frame.mediaType = 'image';
          frame.uploading.value = false;
          setState(() {});
          showFToast(context: context, title: Text(l10n.balehoUploadOk));
        } on BalehoApiException catch (e) {
          frame.uploading.value = false;
          if (!mounted) return;
          setState(() {});
          await showAppErrorSheet(context, message: _mapError(l10n, e));
        } catch (_) {
          frame.uploading.value = false;
          if (!mounted) return;
          setState(() {});
          await showAppErrorSheet(context, message: l10n.balehoErrorUpload);
        }
      },
    );
  }

  Future<void> _submit() async {
    if (_busy || _anyUploading) return;
    final l10n = AppLocalizations.of(context);
    final err = _validate(l10n);
    if (err != null) {
      await showAppErrorSheet(context, message: err);
      return;
    }
    setState(() => _busy = true);
    try {
      final title = _title.text.trim();
      final body = _body.text.trim();
      final cta = _cta.text.trim();
      final payload = _actionPayload.text.trim();
      // Parent copy di-stamp ke tiap frame (wire API per-frame); sheet &
      // aksi baca frame pertama sebagai parent.
      final drafts = [
        for (final f in _frames)
          BalehoFrameDraft(
            mediaType: f.mediaType,
            mediaUrl: (f.uploadedUrl ?? f.mediaUrl.text).trim().isEmpty
                ? null
                : (f.uploadedUrl ?? f.mediaUrl.text).trim(),
            title: title.isEmpty ? null : title,
            body: body.isEmpty ? null : body,
            ctaLabel: cta.isEmpty ? null : cta,
            actionType: _actionType,
            actionPayload: payload,
          ),
      ];
      await ref
          .read(balehoApiProvider)
          .createPlacement(
            col: widget.selection.col,
            row: widget.selection.row,
            w: widget.selection.w,
            h: widget.selection.h,
            frames: drafts,
            referralUsername: _referral.text.trim().isEmpty
                ? null
                : _referral.text.trim(),
            creativeId: _reactivateCreativeId,
            entityType: _entityType,
            entityId: _entityId,
            days: _days,
            startsOn: _startsOnWire,
            confirmationPhone: toInternationalPhoneDigits(
              _phoneCountry,
              _phone.text.trim(),
            ),
          );
      if (!mounted) return;
      ref.invalidate(balehoBoardProvider(1));
      showFToast(context: context, title: Text(l10n.balehoSubmitOk));
      context.pop(true);
    } on BalehoApiException catch (e) {
      if (!mounted) return;
      await showAppErrorSheet(context, message: _mapError(l10n, e));
      if (e.code == 'SLOT_TAKEN') {
        ref.invalidate(balehoBoardProvider(1));
      }
    } catch (_) {
      if (!mounted) return;
      await showAppErrorSheet(context, message: l10n.balehoErrorCreate);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final sel = widget.selection;

    return FScaffold(
      header: FHeader.nested(
        title: Text(l10n.balehoBookPageTitle),
        prefixes: [
          FHeaderAction.back(
            onPress: (_busy || _anyUploading) ? null : () => context.pop(),
          ),
        ],
      ),
      footer: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _BalehoQuoteFooterTotal(
                cells: sel.w * sel.h,
                days: _days < 1 ? 0 : _days,
                slides: _slideCount,
              ),
              const Gap(8),
              FButton(
                onPress: (_busy || _anyUploading) ? null : _submit,
                prefix: (_busy || _anyUploading)
                    ? const FCircularProgress()
                    : null,
                child: Text(
                  _anyUploading
                      ? l10n.balehoUploading
                      : _busy
                      ? l10n.balehoSubmitting
                      : l10n.balehoSubmit,
                ),
              ),
            ],
          ),
        ),
      ),
      // childPad FScaffold sudah horizontal - jangan dobel.
      child: ListView(
        padding: const EdgeInsets.fromLTRB(0, 4, 0, 8),
        children: [
          Text(
            l10n.balehoSlotSummary(
              '${sel.w}x${sel.h}',
              sel.col + 1,
              sel.row + 1,
            ),
            style: theme.typography.body.sm.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const Gap(4),
          Text(
            l10n.balehoTosBody,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
          const Gap(12),
          FTextField(
            control: FTextFieldControl.managed(controller: _phone),
            label: Text(l10n.balehoBookPhoneLabel),
            hint: l10n.balehoBookPhoneHint,
            keyboardType: TextInputType.phone,
            enabled: !_busy,
            inputFormatters: const [PhoneNationalDigitsFormatter()],
            prefixBuilder: (context, style, variants) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _busy
                  ? null
                  : () async {
                      final picked = await showPhoneCountryPickerSheet(
                        context,
                        selected: _phoneCountry,
                      );
                      if (picked == null || !mounted) return;
                      setState(() => _phoneCountry = picked);
                    },
              child: Padding(
                padding: const EdgeInsets.only(left: 12, right: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PhoneCountryFlag.fromCountry(_phoneCountry, size: 18),
                    const Gap(6),
                    Text(_phoneCountry.prefixLabel),
                  ],
                ),
              ),
            ),
          ),
          const Gap(12),
          FTileGroup(
            children: [
              _scheduleTile(
                title: l10n.balehoStartDateLabel,
                value: _dateLabel(_startDate),
                placeholder: l10n.eventPickDate,
                onPress: _busy
                    ? () {}
                    : () async {
                        final picked = await showCalendarDatePickerSheet(
                          context,
                          title: l10n.balehoStartDateLabel,
                          initial: _startDate,
                          minDate: _dateOnly(DateTime.now()),
                        );
                        if (picked == null || !mounted) return;
                        setState(() {
                          _startDate = _dateOnly(picked);
                          _clampEndAfterStartChange();
                        });
                      },
              ),
              _scheduleTile(
                title: l10n.balehoEndDateLabel,
                value: _dateLabel(_endDate),
                placeholder: l10n.eventPickDate,
                onPress: _busy
                    ? () {}
                    : () async {
                        final picked = await showCalendarDatePickerSheet(
                          context,
                          title: l10n.balehoEndDateLabel,
                          initial: _endDate,
                          minDate: _startDate,
                          maxDate: _maxEndDate,
                        );
                        if (picked == null || !mounted) return;
                        setState(() {
                          _endDate = _dateOnly(picked);
                          _syncDaysFromDates();
                        });
                      },
              ),
            ],
          ),
          const Gap(4),
          Text(
            l10n.balehoDurationDaysCount(_days < 1 ? 0 : _days),
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
          const Gap(12),
          FTextField(
            control: FTextFieldControl.managed(controller: _daysCtrl),
            label: Text(l10n.balehoDaysLabel),
            hint: l10n.balehoDaysHint,
            keyboardType: TextInputType.number,
            enabled: !_busy,
          ),
          const Gap(6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final d in _kDayPresets)
                GestureDetector(
                  onTap: _busy ? null : () => _setDays(d),
                  child: FBadge(
                    variant: _days == d
                        ? FBadgeVariant.primary
                        : FBadgeVariant.secondary,
                    child: Text(l10n.balehoDaysChip(d)),
                  ),
                ),
            ],
          ),
          const Gap(12),
          FTileGroup(
            label: Text(l10n.balehoReferralLabel),
            description: Text(l10n.balehoReferralDescription),
            children: [
              FTile(
                enabled: !_busy && _reactivateCreativeId == null,
                prefix: Icon(
                  _referral.text.trim().isNotEmpty
                      ? FLucideIcons.userCheck
                      : FLucideIcons.userSearch,
                  size: 18,
                  color: theme.colors.primary,
                ),
                title: Text(
                  _referral.text.trim().isNotEmpty
                      ? '@${_referral.text.trim()}'
                      : l10n.balehoReferralPickTitle,
                ),
                subtitle: Text(
                  _referral.text.trim().isNotEmpty
                      ? l10n.balehoReferralSelectedHint
                      : l10n.balehoReferralHint,
                ),
                suffix:
                    _referral.text.trim().isNotEmpty &&
                        !_busy &&
                        _reactivateCreativeId == null
                    ? Semantics(
                        button: true,
                        label: l10n.balehoReferralClearSemantics,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => setState(() => _referral.clear()),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              FLucideIcons.x,
                              size: 16,
                              color: theme.colors.mutedForeground,
                            ),
                          ),
                        ),
                      )
                    : const Icon(FLucideIcons.chevronRight, size: 16),
                onPress: _busy || _reactivateCreativeId != null
                    ? null
                    : _pickReferralUser,
              ),
            ],
          ),
          const Gap(12),
          FTileGroup(
            children: [
              FTile(
                prefix: Icon(
                  FLucideIcons.refreshCw,
                  size: 18,
                  color: theme.colors.primary,
                ),
                title: Text(l10n.balehoReactivateCta),
                subtitle: Text(_reactivateLabel ?? l10n.balehoReactivateHint),
                suffix: const Icon(FLucideIcons.chevronRight, size: 16),
                onPress: _busy ? null : _pickReactivate,
              ),
            ],
          ),
          const Gap(16),
          Text(
            l10n.balehoContentSection,
            style: theme.typography.body.md.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const Gap(8),
          if (_reactivateCreativeId != null) ...[
            Text(
              l10n.balehoReactivateUsingOld,
              softWrap: true,
              style: theme.typography.body.sm.copyWith(
                color: theme.colors.foreground.withValues(alpha: 0.75),
              ),
            ),
            const Gap(8),
          ],
          if (_reactivateCreativeId == null) ...[
            // Parent: judul + body + teks tombol + aksi (satu untuk semua slide).
            FTextField(
              control: FTextFieldControl.managed(controller: _title),
              label: Text(l10n.balehoTitleLabel),
              enabled: !_busy,
              maxLines: 2,
              maxLength: _kTitleMax,
              counterBuilder: _charCounter(warnAt: _kTitleWarnAt),
            ),
            const Gap(8),
            FTextField(
              control: FTextFieldControl.managed(controller: _body),
              label: Text(l10n.balehoBodyLabel),
              description: Text(l10n.balehoBodyHint),
              enabled: !_busy,
              maxLines: 4,
              maxLength: _kBodyMax,
              counterBuilder: _charCounter(warnAt: _kBodyWarnAt),
            ),
            const Gap(8),
            FTextField(
              control: FTextFieldControl.managed(controller: _cta),
              label: Text(l10n.balehoCtaLabel),
              enabled: !_busy,
              maxLines: 1,
              maxLength: _kCtaMax,
              counterBuilder: _charCounter(warnAt: _kCtaWarnAt),
            ),
            const Gap(12),
            Text(
              l10n.balehoActionKindLabel,
              style: theme.typography.body.sm.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const Gap(6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final a in ['in_app', 'external'])
                  GestureDetector(
                    onTap: _busy
                        ? null
                        : () => _setParentActionType(context, a),
                    child: FBadge(
                      variant: _actionType == a
                          ? FBadgeVariant.primary
                          : FBadgeVariant.secondary,
                      child: Text(
                        a == 'in_app'
                            ? l10n.balehoActionInApp
                            : l10n.balehoActionExternal,
                      ),
                    ),
                  ),
              ],
            ),
            const Gap(8),
            if (_actionType == 'in_app') ...[
              FTileGroup(
                children: [
                  FTile(
                    prefix: const Icon(FLucideIcons.link, size: 18),
                    title: Text(l10n.balehoDeeplinkPickCta),
                    subtitle: Text(
                      _actionPayload.text.trim().isEmpty
                          ? l10n.balehoDeeplinkEmpty
                          : _actionPayload.text.trim(),
                    ),
                    suffix: const Icon(FLucideIcons.chevronRight, size: 16),
                    onPress: _busy ? null : () => _pickParentDeeplink(context),
                  ),
                ],
              ),
              const Gap(8),
            ],
            if (_actionType == 'external')
              PasteableUrlField(
                controller: _actionPayload,
                label: Text(l10n.balehoActionUrlLabel),
                hint: l10n.balehoActionUrlHint,
                enabled: !_busy,
                maxLines: 4,
              )
            else
              FTextField(
                control: FTextFieldControl.managed(controller: _actionPayload),
                label: Text(l10n.balehoActionPathLabel),
                hint: l10n.balehoActionPathHint,
                enabled: !_busy,
                maxLines: 4,
              ),
            const Gap(16),
            for (var i = 0; i < _frames.length; i++) ...[
              if (i > 0) const Gap(12),
              _FrameEditor(
                index: i,
                frame: _frames[i],
                busy: _busy || _anyUploading,
                aspectRatio: sel.w / sel.h,
                onChanged: () => setState(() {}),
                onPickImage: () => _pickImage(_frames[i]),
                onRemove: _frames.length <= 1
                    ? null
                    : () => setState(() {
                        _frames.removeAt(i).dispose();
                      }),
              ),
            ],
            if (_frames.length < 10) ...[
              const Gap(12),
              FButton(
                variant: FButtonVariant.outline,
                onPress: (_busy || _anyUploading)
                    ? null
                    : () => setState(() => _frames.add(_FrameForm())),
                child: Text(l10n.balehoAddFrame),
              ),
            ],
          ],
          const Gap(20),
          _BalehoQuoteBreakdown(
            sizeLabel: '${sel.w}x${sel.h}',
            cells: sel.w * sel.h,
            days: _days < 1 ? 0 : _days,
            slides: _slideCount,
          ),
        ],
      ),
    );
  }

  Future<void> _pickParentDeeplink(BuildContext context) async {
    final pick = await showBalehoDeeplinkPickerSheet(
      context,
      selectedPath: _actionPayload.text,
    );
    if (pick == null) return;
    setState(() {
      _actionPayload.text = pick.path;
      _actionPayload.selection = TextSelection.collapsed(
        offset: pick.path.length,
      );
      _entityType = pick.entityType;
      _entityId = pick.entityId;
    });
  }

  Future<void> _setParentActionType(BuildContext context, String a) async {
    setState(() => _actionType = a);
    if (a == 'in_app' && !_busy) {
      await _pickParentDeeplink(context);
    }
  }
}

class _BalehoQuoteBreakdown extends ConsumerWidget {
  const _BalehoQuoteBreakdown({
    required this.sizeLabel,
    required this.cells,
    required this.days,
    required this.slides,
  });

  final String sizeLabel;
  final int cells;
  final int days;
  final int slides;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final amountFmt = NumberFormat.decimalPattern('id');

    return ref
        .watch(balehoPricePerCellPerDayProvider)
        .when(
          loading: () => Text(
            l10n.balehoQuoteEstimateLoading,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
          error: (_, _) => const SizedBox.shrink(),
          data: (price) {
            final total = cells * days * price * slides;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.balehoQuoteSectionTitle,
                  style: theme.typography.body.md.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Gap(8),
                FTileGroup(
                  children: [
                    FTile(
                      title: Text(l10n.balehoQuoteUnitLabel),
                      subtitle: Text(
                        l10n.balehoQuoteUnitValue(amountFmt.format(price)),
                      ),
                    ),
                    FTile(
                      title: Text(l10n.balehoQuoteSizeLabel),
                      subtitle: Text(
                        l10n.balehoQuoteSizeValue(sizeLabel, cells),
                      ),
                    ),
                    FTile(
                      title: Text(l10n.balehoQuoteDaysRowLabel),
                      subtitle: Text(l10n.balehoQuoteDaysRowValue(days)),
                    ),
                    FTile(
                      title: Text(l10n.balehoQuoteSlidesLabel),
                      subtitle: Text(l10n.balehoQuoteSlidesValue(slides)),
                    ),
                    FTile(
                      title: Text(l10n.balehoQuoteTotalLabel),
                      subtitle: Text(
                        l10n.balehoQuoteTotalValue(amountFmt.format(total)),
                        style: theme.typography.body.md.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const Gap(6),
                Text(
                  l10n.balehoQuoteFormulaHint,
                  softWrap: true,
                  style: theme.typography.body.xs.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
              ],
            );
          },
        );
  }
}

class _BalehoQuoteFooterTotal extends ConsumerWidget {
  const _BalehoQuoteFooterTotal({
    required this.cells,
    required this.days,
    required this.slides,
  });

  final int cells;
  final int days;
  final int slides;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final amountFmt = NumberFormat.decimalPattern('id');

    return ref
        .watch(balehoPricePerCellPerDayProvider)
        .when(
          loading: () => Text(
            l10n.balehoQuoteEstimateLoading,
            textAlign: TextAlign.center,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
          error: (_, _) => const SizedBox.shrink(),
          data: (price) {
            final total = cells * days * price * slides;
            return DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colors.secondary,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: theme.colors.border),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.balehoQuoteTotalLabel,
                            style: theme.typography.body.xs.copyWith(
                              color: theme.colors.mutedForeground,
                              height: 1.1,
                            ),
                          ),
                          Text(
                            l10n.balehoQuoteFooterBreakdown(
                              cells,
                              days,
                              slides,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.typography.body.xs.copyWith(
                              color: theme.colors.mutedForeground,
                              height: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Gap(8),
                    Text(
                      l10n.balehoQuoteTotalValue(amountFmt.format(total)),
                      style: theme.typography.body.md.copyWith(
                        fontWeight: FontWeight.w800,
                        color: theme.colors.primary,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
  }
}

class _FrameEditor extends StatelessWidget {
  const _FrameEditor({
    required this.index,
    required this.frame,
    required this.busy,
    required this.aspectRatio,
    required this.onChanged,
    required this.onPickImage,
    this.onRemove,
  });

  final int index;
  final _FrameForm frame;
  final bool busy;
  final double aspectRatio;
  final VoidCallback onChanged;
  final Future<void> Function() onPickImage;
  final VoidCallback? onRemove;

  String get _mediaUrl {
    return (frame.uploadedUrl ?? frame.mediaUrl.text).trim();
  }

  Future<void> _openContentSheet(BuildContext context) async {
    await showBalehoSlideContentSheet(
      context,
      slideIndex: index + 1,
      mediaType: frame.mediaType,
      onMediaTypeChanged: (t) => frame.mediaType = t,
      mediaUrl: frame.mediaUrl,
      aspectRatio: aspectRatio,
      busy: busy,
      uploading: frame.uploading,
      onPickImage: onPickImage,
      onChanged: onChanged,
    );
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final url = _mediaUrl;
    final hasImage = url.isNotEmpty;
    final ratio = aspectRatio <= 0 ? 1.0 : aspectRatio;
    // Thumb kecil di tile; lebar tetap, tinggi ikut rasio slot.
    const thumbW = 44.0;
    final thumbH = thumbW / ratio;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.balehoFrameLabel(index + 1),
                style: theme.typography.body.sm.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (onRemove != null)
              FButton(
                variant: FButtonVariant.ghost,
                onPress: busy ? null : onRemove,
                child: Text(l10n.balehoRemoveFrame),
              ),
          ],
        ),
        const Gap(6),
        ValueListenableBuilder<bool>(
          valueListenable: frame.uploading,
          builder: (context, uploading, _) {
            return FTileGroup(
              children: [
                FTile(
                  prefix: hasImage
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: SizedBox(
                            width: thumbW,
                            height: thumbH.clamp(28, 56),
                            child: Image.network(
                              url,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => ColoredBox(
                                color: theme.colors.secondary,
                                child: Icon(
                                  FLucideIcons.imageOff,
                                  size: 16,
                                  color: theme.colors.mutedForeground,
                                ),
                              ),
                            ),
                          ),
                        )
                      : Icon(
                          FLucideIcons.image,
                          size: 18,
                          color: theme.colors.primary,
                        ),
                  title: Text(l10n.balehoSlideContentCta),
                  subtitle: Text(
                    uploading
                        ? l10n.balehoUploading
                        : hasImage
                        ? l10n.balehoSlideContentFilled
                        : l10n.balehoSlideContentEmpty,
                  ),
                  suffix: uploading
                      ? const FCircularProgress(size: .sm)
                      : const Icon(FLucideIcons.chevronRight, size: 16),
                  onPress: busy || uploading
                      ? null
                      : () => _openContentSheet(context),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
