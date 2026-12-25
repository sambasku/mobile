import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../core/utils/format_datetime.dart';
import '../../../../core/utils/https_url.dart';
import '../../../../shared/models/content_related_link.dart';
import '../../../../shared/state/form_draft_attachments.dart';
import '../../../../shared/state/local_form_draft_store.dart';
import '../../../../shared/utils/content_related_nav.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/widgets/content_related_picker_sheet.dart';
import '../../../../shared/utils/form_draft_reset_sheet.dart';
import '../../../../shared/widgets/attachment_images_field.dart';
import '../../../../shared/widgets/markdown/app_markdown_field.dart';
import '../../../../shared/widgets/option_picker_sheet.dart';
import '../../../../shared/widgets/optional_form_section.dart';
import '../../../../shared/widgets/pasteable_url_field.dart';
import '../../../explore/domain/sambas_map_config.dart';
import '../../../explore/presentation/pages/place_pin_picker_page.dart';
import '../../../explore/presentation/widgets/sambas_map_view.dart';
import '../../domain/entities/event.dart';
import '../../domain/entities/event_contribution.dart';
import '../../domain/event_contribute_schedule.dart';
import '../../domain/event_schedule_format.dart';
import '../providers/event_proposals_provider.dart';
import '../providers/event_providers.dart';
import '../../../../l10n/app_localizations.dart';

/// Form usulan acara. Boleh anonim - server yang mensyaratkan login
/// hanya untuk daftar usulan pribadi.
class EventContributePage extends ConsumerStatefulWidget {
  const EventContributePage({
    super.key,
    this.eventSlug,
    this.contributionId,
  });

  /// Prefill usulan perbaikan dari acara published (related + field lain).
  final String? eventSlug;

  /// Kirim ulang usulan `needs_revision` (PUT, bukan POST baru).
  final String? contributionId;

  @override
  ConsumerState<EventContributePage> createState() =>
      _EventContributePageState();
}

class _EventContributePageState extends ConsumerState<EventContributePage>
    with LocalDraftKeeper<_EventDraft> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _location = TextEditingController();
  final _organizer = TextEditingController();
  final _sourceUrl = TextEditingController();
  final _sourceAttribution = TextEditingController();

  String? _categoryId;
  EventSourceType? _sourceType;
  LatLng? _point;

  /// Tanggal (UTC midnight) + jam hasil pilihan pengguna.
  DateTime? _startDate;
  FTime? _startTime;
  DateTime? _endDate;
  FTime? _endTime;

  /// Slot poster (upload segera via AttachmentImagesField, pola form usul kata).
  List<AttachmentImageSlot> _posters = const [];
  List<ContentRelatedLink> _related = const [];
  bool _relatedTouched = false;

  /// Batas poster per usulan - samakan dengan validator API (max 10).
  static const _maxPosters = 10;

  var _busy = false;
  var _done = false;
  var _prefillApplied = false;

  bool get _isResubmit =>
      widget.contributionId != null && widget.contributionId!.isNotEmpty;

  bool get _isEditPrefill =>
      widget.eventSlug != null && widget.eventSlug!.trim().isNotEmpty;

  @override
  String get draftKey {
    if (_isResubmit) {
      return 'acara:resubmit:${widget.contributionId}';
    }
    if (_isEditPrefill) {
      return 'acara:edit:${widget.eventSlug!.trim()}';
    }
    return 'acara:create';
  }

  @override
  bool get draftHasContent => captureDraft().hasContent;

  @override
  String get draftToken => [
    _name.text,
    _description.text,
    _location.text,
    _organizer.text,
    _sourceUrl.text,
    _sourceAttribution.text,
    _categoryId,
    _sourceType?.name,
    _point?.latitude,
    _point?.longitude,
    _startDate?.millisecondsSinceEpoch,
    _startTime?.hour,
    _startTime?.minute,
    _endDate?.millisecondsSinceEpoch,
    _endTime?.hour,
    _endTime?.minute,
    for (final image in _posters)
      '${image.id}|${image.localPath}|${image.uploaded?.url}',
    if (_relatedTouched)
      for (final r in _related) '${r.kind}|${r.id}|${r.title}',
  ].join('\u0001');

  @override
  _EventDraft captureDraft() => _EventDraft(
    name: _name.text,
    description: _description.text,
    location: _location.text,
    organizer: _organizer.text,
    sourceUrl: _sourceUrl.text,
    sourceAttribution: _sourceAttribution.text,
    categoryId: _categoryId,
    sourceType: _sourceType,
    lat: _point?.latitude,
    lng: _point?.longitude,
    startDate: _startDate,
    startTime: _startTime,
    endDate: _endDate,
    endTime: _endTime,
    posters: draftAttachmentSlots(_posters),
    related: List<ContentRelatedLink>.from(_related),
    relatedTouched: _relatedTouched,
  );

  @override
  void restoreDraft(_EventDraft draft) {
    _name.text = draft.name;
    _description.text = draft.description;
    _location.text = draft.location;
    _organizer.text = draft.organizer;
    _sourceUrl.text = draft.sourceUrl;
    _sourceAttribution.text = draft.sourceAttribution;
    _categoryId = draft.categoryId;
    _sourceType = draft.sourceType;
    _startDate = draft.startDate;
    _startTime = draft.startTime;
    _endDate = draft.endDate;
    _endTime = draft.endTime;
    _posters = draft.posters;
    if (draft.lat != null && draft.lng != null) {
      _point = LatLng(draft.lat!, draft.lng!);
    }
    _related = List<ContentRelatedLink>.from(draft.related);
    _relatedTouched = draft.relatedTouched;
  }

  @override
  void onLocalDraftRestored() {
    if (mounted) setState(() {});
  }

  @override
  Map<String, dynamic> encodeDraft(_EventDraft draft) => {
    'name': draft.name,
    'description': draft.description,
    'location': draft.location,
    'organizer': draft.organizer,
    'sourceUrl': draft.sourceUrl,
    'sourceAttribution': draft.sourceAttribution,
    'categoryId': draft.categoryId,
    'sourceType': draft.sourceType?.name,
    'lat': draft.lat,
    'lng': draft.lng,
    'startDate': draft.startDate?.toUtc().toIso8601String(),
    'startTime': _ftimeToDraftJson(draft.startTime),
    'endDate': draft.endDate?.toUtc().toIso8601String(),
    'endTime': _ftimeToDraftJson(draft.endTime),
    'posters': encodeAttachmentSlotsForDraft(draft.posters),
    'related': [
      for (final r in draft.related)
        {
          'kind': r.kind,
          'id': r.id,
          'title': r.title,
          if (r.slug != null && r.slug!.isNotEmpty) 'slug': r.slug,
          if (r.coverUrl != null && r.coverUrl!.isNotEmpty)
            'cover_url': r.coverUrl,
        },
    ],
    if (draft.relatedTouched) 'relatedTouched': true,
  };

  @override
  _EventDraft? decodeDraft(Map<String, dynamic> map) {
    EventSourceType? sourceType;
    final sourceName = map['sourceType']?.toString();
    if (sourceName != null) {
      for (final value in EventSourceType.values) {
        if (value.name == sourceName) {
          sourceType = value;
          break;
        }
      }
    }
    DateTime? parseDate(Object? raw) {
      if (raw is! String || raw.isEmpty) return null;
      return DateTime.tryParse(raw)?.toUtc();
    }

    return _EventDraft(
      name: map['name']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      location: map['location']?.toString() ?? '',
      organizer: map['organizer']?.toString() ?? '',
      sourceUrl: map['sourceUrl']?.toString() ?? '',
      sourceAttribution: map['sourceAttribution']?.toString() ?? '',
      categoryId: map['categoryId']?.toString(),
      sourceType: sourceType,
      lat: (map['lat'] as num?)?.toDouble(),
      lng: (map['lng'] as num?)?.toDouble(),
      startDate: parseDate(map['startDate']),
      startTime: _ftimeFromDraftJson(map['startTime']),
      endDate: parseDate(map['endDate']),
      endTime: _ftimeFromDraftJson(map['endTime']),
      posters: decodeAttachmentSlotsFromDraft(map['posters']),
      related: ContentRelatedLink.listFromJson(map['related']),
      relatedTouched: map['relatedTouched'] == true,
    );
  }

  @override
  void initState() {
    super.initState();
    watchDraftControllers([
      _name,
      _description,
      _location,
      _organizer,
      _sourceUrl,
      _sourceAttribution,
    ]);
    unawaited(loadLocalDraft());
    unawaited(AnalyticsService.instance.logAcaraContributeOpen());
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_loadPrefill()));
  }

  Future<void> _loadPrefill() async {
    if (_prefillApplied || !mounted) return;
    if (draftHasContent) return;
    if (_isEditPrefill) {
      final slug = widget.eventSlug!.trim();
      final event = await ref.read(eventRepositoryProvider).getBySlug(slug);
      if (!mounted || event == null) return;
      _applyEventPrefill(event);
      return;
    }
    if (_isResubmit) {
      final id = widget.contributionId!.trim();
      try {
        final items = await ref.read(eventContributionApiProvider).mine();
        if (!mounted) return;
        final row = items.where((e) => e.id == id).firstOrNull;
        if (row?.payload case final map?) {
          _applyPayloadPrefill(map);
        }
      } catch (_) {}
    }
  }

  void _applyEventPrefill(Event event) {
    _prefillApplied = true;
    _name.text = event.name;
    _description.text = event.description;
    _location.text = event.locationText;
    _organizer.text = event.organizer ?? '';
    _sourceUrl.text = event.sourceUrl ?? '';
    _sourceAttribution.text = event.sourceAttribution ?? '';
    _categoryId = event.category?.id ?? event.categoryId;
    _sourceType = event.sourceType;
    if (event.hasCoordinates) {
      _point = LatLng(event.lat!, event.lng!);
    }
    final starts = event.startsAt;
    if (starts != null) {
      _startDate = DateTime.utc(starts.year, starts.month, starts.day);
      _startTime = FTime(starts.hour, starts.minute);
    }
    final ends = event.endsAt;
    if (ends != null) {
      _endDate = DateTime.utc(ends.year, ends.month, ends.day);
      _endTime = FTime(ends.hour, ends.minute);
    }
    if (event.posterUrls.isNotEmpty) {
      _posters = [
        for (var i = 0; i < event.posterUrls.length; i++)
          AttachmentImageSlot(
            id: 'prefill-event-poster-$i',
            localPath: '',
            uploaded: AttachmentUploadedImage(
              url: event.posterUrls[i],
              providerFileId: event.posterUrls[i],
              isPrimary: i == 0,
            ),
          ),
      ];
    }
    _related = List<ContentRelatedLink>.from(event.related);
    _relatedTouched = false;
    sealDraftBaseline();
    if (mounted) setState(() {});
  }

  void _applyPayloadPrefill(Map<String, dynamic> map) {
    _prefillApplied = true;
    _name.text = map['name']?.toString() ?? '';
    _description.text = map['description']?.toString() ?? '';
    _location.text = map['location_text']?.toString() ?? '';
    _organizer.text = map['organizer']?.toString() ?? '';
    _sourceUrl.text = map['source_url']?.toString() ?? '';
    _sourceAttribution.text = map['source_attribution']?.toString() ?? '';
    _categoryId = map['category_id']?.toString();
    final sourceName = map['source_type']?.toString();
    if (sourceName != null) {
      for (final value in EventSourceType.values) {
        if (value.name == sourceName) {
          _sourceType = value;
          break;
        }
      }
    }
    final lat = (map['lat'] as num?)?.toDouble();
    final lng = (map['lng'] as num?)?.toDouble();
    if (lat != null && lng != null) {
      _point = LatLng(lat, lng);
    }
    final startsAt = DateTime.tryParse('${map['starts_at'] ?? ''}');
    if (startsAt != null) {
      _startDate = DateTime.utc(startsAt.year, startsAt.month, startsAt.day);
      _startTime = FTime(startsAt.hour, startsAt.minute);
    }
    final endsAt = DateTime.tryParse('${map['ends_at'] ?? ''}');
    if (endsAt != null) {
      _endDate = DateTime.utc(endsAt.year, endsAt.month, endsAt.day);
      _endTime = FTime(endsAt.hour, endsAt.minute);
    }
    final posterUrls = map['poster_urls'];
    if (posterUrls is List) {
      final slots = <AttachmentImageSlot>[];
      for (var i = 0; i < posterUrls.length; i++) {
        final url = posterUrls[i];
        if (url is! String || url.isEmpty) continue;
        slots.add(
          AttachmentImageSlot(
            id: 'prefill-poster-$i',
            localPath: '',
            uploaded: AttachmentUploadedImage(
              url: url,
              providerFileId: url,
              isPrimary: i == 0,
            ),
          ),
        );
      }
      _posters = slots;
    }
    _related = ContentRelatedLink.listFromJson(map['related']);
    _relatedTouched = false;
    sealDraftBaseline();
    if (mounted) setState(() {});
  }

  Future<void> _addRelated() async {
    if (_busy) return;
    final picked = await showContentRelatedPickerSheet(
      context,
      selected: _related,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _related = [..._related, picked];
      _relatedTouched = true;
    });
    noteDraftChanged();
  }

  void _removeRelated(ContentRelatedLink row) {
    if (_busy) return;
    setState(() {
      _related = _related.where((e) => e.id != row.id).toList();
      _relatedTouched = true;
    });
    noteDraftChanged();
  }

  List<Widget> _relatedFields(AppLocalizations l10n) {
    return [
      const Gap(12),
      Text(
        l10n.contentRelatedSection,
        style: context.theme.typography.body.sm.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      const Gap(4),
      Text(
        l10n.contentRelatedFormHint,
        style: context.theme.typography.body.sm.copyWith(
          color: context.theme.colors.mutedForeground,
          fontSize: 12,
        ),
      ),
      const Gap(6),
      if (_related.isNotEmpty)
        FTileGroup(
          children: [
            for (final row in _related)
              FTile(
                title: Text(row.title),
                subtitle: Text(contentRelatedKindLabel(l10n, row.kind)),
                suffix: FButton.icon(
                  onPress: _busy ? null : () => _removeRelated(row),
                  child: Icon(
                    FLucideIcons.x,
                    size: 16,
                    semanticLabel: l10n.mdEditorLinkRemove,
                  ),
                ),
              ),
          ],
        ),
      const Gap(6),
      FButton(
        variant: FButtonVariant.outline,
        onPress: _busy || _related.length >= 12 ? null : _addRelated,
        child: Text(l10n.contentRelatedAdd),
      ),
    ];
  }

  @override
  void dispose() {
    disposeLocalDraftBindings();
    _name.dispose();
    _description.dispose();
    _location.dispose();
    _organizer.dispose();
    _sourceUrl.dispose();
    _sourceAttribution.dispose();
    super.dispose();
  }

  /// Tanggal dari kalender = UTC midnight. Formatnya pakai komponen tanggal
  /// langsung (bukan `toLocal()`) supaya tidak bergeser sehari di zona negatif.
  static String? _dateLabel(DateTime? date) => date == null
      ? null
      : formatDateShort(DateTime(date.year, date.month, date.day));

  /// Tile untuk satu field jadwal - buka bottom sheet saat ditekan.
  FTile _scheduleTile({
    required IconData icon,
    required String title,
    required String? value,
    required String placeholder,
    required VoidCallback onPress,
  }) {
    return FTile(
      prefix: Icon(icon, size: 18),
      title: Text(title),
      subtitle: Text(value ?? placeholder),
      suffix: const Icon(FLucideIcons.chevronRight, size: 18),
      onPress: onPress,
    );
  }

  /// Bottom sheet kalender - hindari popover yang merusak layout form.
  /// [start] membatasi pilihan (tanggal selesai tidak boleh sebelum mulai).
  Future<DateTime?> _pickDate(
    BuildContext context, {
    required String title,
    DateTime? initial,
    DateTime? start,
  }) {
    final selectionController = FDateSelectionController.single(
      initial: initial,
      toggleable: false,
    );
    return showModalBottomSheet<DateTime?>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: sheetContext.theme.typography.body.md.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Gap(12),
              FCalendar.grid(
                selectionControl: FDateSelectionControl.managedSingle(
                  controller: selectionController,
                ),
                control: FGridCalendarControl(
                  selectable: start == null
                      ? null
                      : (date) => !date.isBefore(start),
                ),
              ),
              const Gap(12),
              FButton(
                onPress: () =>
                    Navigator.of(sheetContext).pop(selectionController.value),
                child: Text(AppLocalizations.of(sheetContext).eventPickDate),
              ),
            ],
          ),
        ),
      ),
    ).whenComplete(selectionController.dispose);
  }

  /// Bottom sheet jam - roda jam/menit lebih mudah disentuh daripada popover.
  Future<FTime?> _pickTime(
    BuildContext context, {
    required String title,
    required FTime initial,
  }) {
    var selected = initial;
    return showModalBottomSheet<FTime?>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: sheetContext.theme.typography.body.md.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Gap(12),
              // Roda butuh tinggi terbatas; 200 = batas popover bawaan Forui.
              SizedBox(
                height: 200,
                child: FTimePicker(
                  hour24: true,
                  control: FTimePickerControl.managed(
                    initial: initial,
                    onChange: (value) => selected = value,
                  ),
                ),
              ),
              const Gap(12),
              FButton(
                onPress: () => Navigator.of(sheetContext).pop(selected),
                child: Text(AppLocalizations.of(sheetContext).eventPickTime),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Peta layar penuh - sama dengan alur usulan wisata.
  Future<void> _openMap() async {
    final result = await Navigator.of(context, rootNavigator: true)
        .push<PlacePinPick>(
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => PlacePinPickerPage(
              initial: _point,
              requireSambasBounds: false,
            ),
          ),
        );
    if (result == null || !mounted) return;
    setState(() => _point = result.point);
  }

  /// Validasi gagal -> bottom sheet (bukan teks merah inline).
  void _validationError(String message) {
    showAppErrorSheet(
      context,
      message: message,
      title: AppLocalizations.of(context).eventFormIncomplete,
    );
  }

  Future<void> _submit() async {
    // Tanggal mulai tanpa jam → 00:00. Selesai opsional (null bila tanpa tanggal).
    final startsAt = _startDate == null ? null : combineEventDateTime(_startDate, _startTime);
    final endsAt = _endDate == null ? null : combineEventDateTime(_endDate, _endTime);
    if (_name.text.trim().isEmpty) {
      _validationError(AppLocalizations.of(context).eventFormNameRequired);
      return;
    }
    if (_categoryId == null) {
      _validationError(AppLocalizations.of(context).eventFormCategoryRequired);
      return;
    }
    if (startsAt == null || _startDate == null) {
      _validationError(AppLocalizations.of(context).eventFormStartRequired);
      return;
    }
    if (eventScheduleOrderingInvalid(
      startDate: _startDate!,
      endDate: _endDate,
      endTime: _endTime,
      startsAt: startsAt,
      endsAt: endsAt,
    )) {
      _validationError(AppLocalizations.of(context).eventFormEndBeforeStart);
      return;
    }
    final sourceRaw = _sourceUrl.text.trim();
    String sourceUrl = '';
    if (sourceRaw.isNotEmpty) {
      final normalized = normalizeHttpsUrl(sourceRaw);
      if (normalized == null) {
        _validationError(
          AppLocalizations.of(context).eventFormLinkHttpsRequired,
        );
        return;
      }
      sourceUrl = normalized;
      _sourceUrl.text = normalized;
    }

    // Poster diunggah segera oleh AttachmentImagesField; submit hanya memakai
    // URL slot siap (upload-then-submit seperti form usul kata).
    if (_posters.any((s) => s.uploading)) {
      _validationError(AppLocalizations.of(context).eventFormWaitUpload);
      return;
    }
    if (_posters.any((s) => s.error)) {
      _validationError(
        AppLocalizations.of(context).eventFormRemoveFailedPoster,
      );
      return;
    }
    final posterUrls = [
      for (final s in _posters)
        if (s.isReady && s.uploaded != null) s.uploaded!.url,
    ];
    setState(() {
      _busy = true;
    });
    try {
      final draft = EventContributionDraft(
        name: _name.text.trim(),
        description: _description.text.trim(),
        categoryId: _categoryId!,
        startsAt: startsAt,
        endsAt: endsAt,
        locationText: _location.text.trim(),
        lat: _point?.latitude,
        lng: _point?.longitude,
        organizer: _organizer.text.trim(),
        sourceUrl: sourceUrl,
        sourceType: _sourceType,
        sourceAttribution: _sourceAttribution.text.trim(),
        posterUrls: posterUrls,
        related: _relatedTouched ? _related : null,
      );
      final api = ref.read(eventContributionApiProvider);
      if (_isResubmit) {
        await api.resubmit(widget.contributionId!.trim(), draft);
      } else {
        await api.submit(draft);
      }
      unawaited(AnalyticsService.instance.logAcaraContributeSubmit());
      await commitLocalDraft();
      if (!mounted) return;
      // keepAlive: invalidate sebelum layar sukses supaya daftar usulan
      // langsung memuat item baru saat user buka /acara/usulan.
      ref.invalidate(eventProposalsControllerProvider);
      setState(() {
        _busy = false;
        _done = true;
      });
    } on EventContributionException catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      await showAppErrorSheet(context, message: e.message);
    }
  }


  void _clearFormEmpty() {
    _name.clear();
    _description.clear();
    _location.clear();
    _organizer.clear();
    _sourceUrl.clear();
    _sourceAttribution.clear();
    _categoryId = null;
    _sourceType = null;
    _point = null;
    _startDate = null;
    _startTime = null;
    _endDate = null;
    _endTime = null;
    _posters = const [];
    _related = const [];
    _relatedTouched = false;
  }

  Future<void> _resetForm() async {
    if (!draftHasContent) return;
    final l10n = AppLocalizations.of(context);
    final ok = await confirmFormDraftReset(context, l10n);
    if (!ok || !mounted) return;
    _clearFormEmpty();
    await abandonLocalDraft();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final categories = ref.watch(eventCategoriesProvider).value ?? const [];

    if (_done) {
      return _SuccessView(
        onBack: () => context.canPop() ? context.pop() : context.go('/explore'),
      );
    }

    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(AppLocalizations.of(context).eventContributeTitle),
        prefixes: [
          FHeaderAction.back(
            onPress: () =>
                context.canPop() ? context.pop() : context.go('/explore'),
          ),
        ],
        suffixes: [
          if (draftHasContent)
            Tooltip(
              message: AppLocalizations.of(context).contributeFormResetTooltip,
              child: FHeaderAction(
                icon: const Icon(FLucideIcons.trash),
                onPress: _resetForm,
              ),
            ),
        ],
      ),
      footer: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: FButton(
            onPress: _busy ? null : _submit,
            prefix: _busy ? const FCircularProgress() : null,
            child: Text(
              _busy
                  ? AppLocalizations.of(context).eventSubmitting
                  : AppLocalizations.of(context).eventSubmitCta,
            ),
          ),
        ),
      ),
      child: ListView(
        // Forui sudah beri gutter lewat `childPad` - jangan tambah
        // padding horizontal lagi (bikin konten dobel inset).
        padding: const EdgeInsets.only(top: 8, bottom: 16),
        children: [
          Text(
            AppLocalizations.of(context).eventFormIntro,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
          const Gap(16),
          FTextField(
            control: FTextFieldControl.managed(controller: _name),
            label: Text(AppLocalizations.of(context).eventFormNameLabel),
            hint: AppLocalizations.of(context).eventFormNameLabel,
          ),
          const Gap(12),
          _CategoryField(
            categories: categories,
            selectedId: _categoryId,
            onPick: (id) => setState(() {
              _categoryId = id;
            }),
          ),
          const Gap(12),
          FTileGroup(
            label: Text(AppLocalizations.of(context).eventFormScheduleLabel),
            children: [
              _scheduleTile(
                icon: FLucideIcons.calendar,
                title: AppLocalizations.of(context).eventFormStartDateLabel,
                value: _dateLabel(_startDate),
                placeholder: AppLocalizations.of(context).eventPickDate,
                onPress: () async {
                  final picked = await _pickDate(
                    context,
                    title: AppLocalizations.of(context).eventFormStartDateLabel,
                    initial: _startDate,
                  );
                  if (picked == null || !mounted) return;
                  setState(() {
                    _startDate = picked;
                    // Kalau selesai sudah diisi tapi sebelum mulai, sesuaikan.
                    final end = _endDate;
                    if (end != null && end.isBefore(picked)) {
                      _endDate = picked;
                    }
                  });
                },
              ),
              _scheduleTile(
                icon: FLucideIcons.clock,
                title: AppLocalizations.of(context).eventFormStartTimeLabel,
                value: _startTime?.toString(),
                placeholder: AppLocalizations.of(context).eventPickTime,
                onPress: () async {
                  final picked = await _pickTime(
                    context,
                    title: AppLocalizations.of(context).eventFormStartTimeLabel,
                    initial: _startTime ?? const FTime(8),
                  );
                  if (picked == null || !mounted) return;
                  setState(() => _startTime = picked);
                },
              ),
            ],
          ),
          Builder(
            builder: (context) {
              final l10n = AppLocalizations.of(context);
              final preview = formatEventContributeSchedulePreview(
                l10n,
                startDate: _startDate,
                startTime: _startTime,
                endDate: _endDate,
                endTime: _endTime,
              );
              if (preview.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  preview,
                  style: theme.typography.body.xs.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
              );
            },
          ),
          const Gap(12),
          FTextField(
            control: FTextFieldControl.managed(controller: _location),
            label: Text(AppLocalizations.of(context).eventFormLocationLabel),
            hint: AppLocalizations.of(context).eventFormLocationHint,
            minLines: 1,
            maxLines: 4,
          ),
          const Gap(12),
          Text(
            AppLocalizations.of(context).eventFormPosterLabel,
            style: theme.typography.body.md.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const Gap(4),
          Text(
            AppLocalizations.of(context).eventFormPosterHint,
            style: theme.typography.body.xs.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
          const Gap(8),
          // Poster - field kanonik (pola form usul kata): sheet kamera/galeri,
          // upload segera, thumbnail + status + hapus. Gambar pertama sampul.
          AttachmentImagesField(
            busy: _busy,
            maxImages: _maxPosters,
            maxSizeMb: 5,
            images: _posters,
            onChanged: (next) => setState(() {
              _posters = next;
              noteDraftChanged();
            }),
            upload: (file, {required bool isPrimary}) async {
              try {
                final url = await ref
                    .read(eventContributionApiProvider)
                    .uploadPoster(file);
                return Either.right(
                  AttachmentUploadedImage(
                    url: url,
                    providerFileId: url,
                    isPrimary: isPrimary,
                  ),
                );
              } on EventContributionException catch (e) {
                return Either.left(
                  AttachmentUploadFailure(e.message, errorCode: e.code),
                );
              }
            },
          ),
          OptionalFormSection(
            open:
                _isResubmit ||
                _isEditPrefill ||
                _endDate != null ||
                _endTime != null ||
                _point != null ||
                _sourceType != null ||
                _related.isNotEmpty ||
                [
                  _description,
                  _organizer,
                  _sourceUrl,
                  _sourceAttribution,
                ].any((c) => c.text.trim().isNotEmpty),
            contents: [
              AppLocalizations.of(context).eventFormDescLabel,
              AppLocalizations.of(context).eventFormEndContents,
              AppLocalizations.of(context).placeFormPinContents,
              AppLocalizations.of(context).eventFormOrganizerLabel,
              AppLocalizations.of(context).eventFormSourceLinkLabel,
            ],
            children: [
              AppMarkdownField(
                label: AppLocalizations.of(context).eventFormDescLabel,
                value: _description.text,
                placeholder: AppLocalizations.of(context).eventFormDescHint,
                imagePurpose: 'event',
                imageUploadPath: '/api/v1/event-contributions/images',
                enabled: !_busy,
                onChanged: (next) {
                  _description.text = next;
                  setState(() {});
                  noteDraftChanged();
                },
              ),
              const Gap(12),
              FTileGroup(
                children: [
                  _scheduleTile(
                    icon: FLucideIcons.calendar,
                    title: AppLocalizations.of(context).eventFormEndDateLabel,
                    value: _dateLabel(_endDate),
                    placeholder: AppLocalizations.of(context).eventPickDate,
                    onPress: () async {
                      final picked = await _pickDate(
                        context,
                        title: AppLocalizations.of(context).eventFormEndDateLabel,
                        initial: _endDate ?? _startDate,
                        start: _startDate,
                      );
                      if (picked == null || !mounted) return;
                      setState(() => _endDate = picked);
                    },
                  ),
                  _scheduleTile(
                    icon: FLucideIcons.clock,
                    title: AppLocalizations.of(context).eventFormEndTimeLabel,
                    value: _endTime?.toString(),
                    placeholder: _endDate != null
                        ? AppLocalizations.of(context)
                            .eventFormEndTimePlaceholderThroughEndDate
                        : AppLocalizations.of(context).eventPickTime,
                    onPress: () async {
                      final picked = await _pickTime(
                        context,
                        title: AppLocalizations.of(context).eventFormEndTimeLabel,
                        initial: _endTime ?? _startTime ?? const FTime(17),
                      );
                      if (picked == null || !mounted) return;
                      setState(() => _endTime = picked);
                    },
                  ),
                ],
              ),
              const Gap(12),
              if (_point == null)
                FTile(
                  prefix: const Icon(FLucideIcons.mapPinned, size: 18),
                  title: Text(AppLocalizations.of(context).usahaFormMapPin),
                  subtitle: Text(AppLocalizations.of(context).usahaFormMapPinHint),
                  onPress: _openMap,
                )
              else ...[
                GestureDetector(
                  onTap: _openMap,
                  child: AbsorbPointer(
                    child: SizedBox(height: 220, child: _PinMap(point: _point)),
                  ),
                ),
                const Gap(6),
                Text(
                  AppLocalizations.of(context).eventFormCoords(
                    _point!.latitude.toStringAsFixed(6),
                    _point!.longitude.toStringAsFixed(6),
                  ),
                  style: theme.typography.body.xs.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Gap(8),
                FButton(
                  variant: .outline,
                  onPress: () => setState(() {
                    _point = null;
                  }),
                  child: Text(AppLocalizations.of(context).eventFormClearCoords),
                ),
              ],
              const Gap(12),
              FTextField(
                control: FTextFieldControl.managed(controller: _organizer),
                label: Text(AppLocalizations.of(context).eventFormOrganizerLabel),
                hint: AppLocalizations.of(context).eventFormOrganizerHint,
              ),
              const Gap(20),
              Text(
                AppLocalizations.of(context).eventFormSourceLabel,
                style: theme.typography.body.md.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Gap(4),
              Text(
                AppLocalizations.of(context).eventFormSourceHint,
                style: theme.typography.body.xs.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
              const Gap(12),
              PasteableUrlField(
                controller: _sourceUrl,
                label: Text(AppLocalizations.of(context).eventFormSourceLinkLabel),
                hint: AppLocalizations.of(context).eventFormSourceLinkHint,
              ),
              const Gap(12),
              _SourceTypeField(
                selected: _sourceType,
                onPick: (type) => setState(() {
                  _sourceType = type;
                }),
              ),
              const Gap(12),
              FTextField(
                control: FTextFieldControl.managed(controller: _sourceAttribution),
                label: Text(AppLocalizations.of(context).eventFormCreditLabel),
                hint: AppLocalizations.of(context).eventFormCreditHint,
              ),
              ..._relatedFields(AppLocalizations.of(context)),
            ],
          ),
        ],
      ),
    );
  }
}

class _PinMap extends StatefulWidget {
  const _PinMap({required this.point});

  final LatLng? point;

  @override
  State<_PinMap> createState() => _PinMapState();
}

class _PinMapState extends State<_PinMap> {
  MapLibreMapController? _controller;
  var _styleReady = false;

  @override
  void didUpdateWidget(_PinMap old) {
    super.didUpdateWidget(old);
    if (old.point != widget.point) _draw();
  }

  Future<void> _draw() async {
    final controller = _controller;
    if (controller == null || !_styleReady) return;
    await controller.clearCircles();
    final point = widget.point;
    if (point == null) return;
    await controller.addCircle(
      CircleOptions(
        geometry: point,
        circleRadius: 8,
        circleColor: '#E11D48',
        circleStrokeWidth: 2,
        circleStrokeColor: '#FFFFFF',
      ),
    );
    // Kamera ikut ke titik baru supaya marker selalu terlihat.
    if (!mounted) return;
    await controller.animateCamera(
      CameraUpdate.newLatLngZoom(point, SambasMapConfig.placeZoom),
    );
  }

  @override
  Widget build(BuildContext context) {
    final point = widget.point;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SambasMapView(
        initialCameraPosition: CameraPosition(
          target: point ?? SambasMapConfig.center,
          zoom: point == null
              ? SambasMapConfig.fullscreenZoom
              : SambasMapConfig.placeZoom,
        ),
        annotationOrder: const [AnnotationType.circle],
        analyticsEntry: 'contribute',
        onMapCreated: (controller) => _controller = controller,
        onStyleLoaded: () {
          _styleReady = true;
          _draw();
        },
      ),
    );
  }
}

class _SuccessView extends StatelessWidget {
  const _SuccessView({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(AppLocalizations.of(context).eventProposalTitle),
        prefixes: [FHeaderAction.back(onPress: onBack)],
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                FLucideIcons.circleCheck,
                size: 44,
                color: theme.colors.primary,
              ),
              const Gap(12),
              Text(
                AppLocalizations.of(context).eventProposalSent,
                textAlign: TextAlign.center,
                style: theme.typography.body.lg.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Gap(8),
              Text(
                AppLocalizations.of(context).eventProposalSentBody,
                textAlign: TextAlign.center,
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
              const Gap(20),
              FButton(
                variant: FButtonVariant.outline,
                onPress: onBack,
                child: Text(AppLocalizations.of(context).eventProposalBack),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryField extends StatelessWidget {
  const _CategoryField({
    required this.categories,
    required this.selectedId,
    required this.onPick,
  });

  final List<EventCategoryRef> categories;
  final String? selectedId;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final selected = categories.where((c) => c.id == selectedId).firstOrNull;
    return FTile(
      title: Text(AppLocalizations.of(context).eventCategoryLabel),
      subtitle: Text(
        selected?.name ?? AppLocalizations.of(context).eventCategoryPickerHint,
      ),
      suffix: const Icon(FLucideIcons.chevronRight, size: 18),
      onPress: () => _pick(context),
    );
  }

  Future<void> _pick(BuildContext context) async {
    if (categories.isEmpty) return;
    final picked = await showOptionPickerSheet<String>(
      context,
      title: AppLocalizations.of(context).eventCategoryPickerTitle,
      icon: FLucideIcons.listFilter,
      items: [
        for (final category in categories)
          OptionPickerItem(
            value: category.id,
            label: category.name,
            selected: category.id == selectedId,
          ),
      ],
    );
    if (picked != null) onPick(picked);
  }
}

class _SourceTypeField extends StatelessWidget {
  const _SourceTypeField({required this.selected, required this.onPick});

  final EventSourceType? selected;
  final ValueChanged<EventSourceType?> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final label =
        eventSourceTypeLabel(l10n, selected) ?? l10n.eventSourcePlatformPicker;
    return FTile(
      title: Text(AppLocalizations.of(context).eventSourcePlatformLabel),
      subtitle: Text(label),
      suffix: const Icon(FLucideIcons.chevronRight, size: 18),
      onPress: () => _pick(context),
    );
  }

  Future<void> _pick(BuildContext context) async {
    final picked = await showOptionPickerSheet<EventSourceType?>(
      context,
      title: AppLocalizations.of(context).eventSourcePlatformLabel,
      icon: FLucideIcons.link,
      items: [
        OptionPickerItem(
          value: null,
          label: AppLocalizations.of(context).eventSourcePlatformNone,
          detail: AppLocalizations.of(context).eventSourcePlatformNoneDesc,
          selected: selected == null,
        ),
        for (final type in EventSourceType.values)
          OptionPickerItem(
            value: type,
            label:
                eventSourceTypeLabel(AppLocalizations.of(context), type) ??
                type.name,
            selected: type == selected,
          ),
      ],
    );
    onPick(picked);
  }
}

Map<String, dynamic>? _ftimeToDraftJson(FTime? time) {
  if (time == null) return null;
  return {'hour': time.hour, 'minute': time.minute};
}

FTime? _ftimeFromDraftJson(Object? raw) {
  if (raw is! Map) return null;
  final hour = (raw['hour'] as num?)?.toInt();
  final minute = (raw['minute'] as num?)?.toInt();
  if (hour == null || minute == null) return null;
  if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
  return FTime(hour, minute);
}

class _EventDraft {
  const _EventDraft({
    required this.name,
    required this.description,
    required this.location,
    required this.organizer,
    required this.sourceUrl,
    required this.sourceAttribution,
    required this.categoryId,
    required this.sourceType,
    required this.lat,
    required this.lng,
    required this.startDate,
    required this.startTime,
    required this.endDate,
    required this.endTime,
    required this.posters,
    this.related = const [],
    this.relatedTouched = false,
  });

  final String name;
  final String description;
  final String location;
  final String organizer;
  final String sourceUrl;
  final String sourceAttribution;
  final String? categoryId;
  final EventSourceType? sourceType;
  final double? lat;
  final double? lng;
  final DateTime? startDate;
  final FTime? startTime;
  final DateTime? endDate;
  final FTime? endTime;
  final List<AttachmentImageSlot> posters;
  final List<ContentRelatedLink> related;
  final bool relatedTouched;

  bool get hasContent =>
      name.trim().isNotEmpty ||
      description.trim().isNotEmpty ||
      location.trim().isNotEmpty ||
      organizer.trim().isNotEmpty ||
      sourceUrl.trim().isNotEmpty ||
      sourceAttribution.trim().isNotEmpty ||
      categoryId != null ||
      sourceType != null ||
      lat != null ||
      lng != null ||
      startDate != null ||
      startTime != null ||
      endDate != null ||
      endTime != null ||
      posters.isNotEmpty ||
      relatedTouched ||
      related.isNotEmpty;
}
