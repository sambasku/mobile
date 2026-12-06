import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/state/local_form_draft_store.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/utils/form_draft_reset_sheet.dart';
import '../../../../shared/widgets/markdown/app_markdown_field.dart';
import '../../../../shared/widgets/option_picker_sheet.dart';
import '../../../../shared/widgets/pasteable_url_field.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../data/karya_api.dart';
import '../../karya_router.dart';
import '../karya_providers.dart';

/// Batas fair_quote - selaras API (`KARYA_EXCERPT_FAIR_QUOTE_*`).
const _fairQuoteMaxLines = 4;
const _fairQuoteMaxChars = 500;

class KaryaExcerptPage extends ConsumerStatefulWidget {
  const KaryaExcerptPage({
    super.key,
    required this.karyaId,
    this.slug,
    this.karyaKind,
  });

  final String karyaId;
  final String? slug;
  final String? karyaKind;

  @override
  ConsumerState<KaryaExcerptPage> createState() => _KaryaExcerptPageState();
}

class _KaryaExcerptPageState extends ConsumerState<KaryaExcerptPage>
    with LocalDraftKeeper<_KaryaExcerptDraft> {
  final _text = TextEditingController();
  final _rightsNote = TextEditingController();
  final _sourceUrl = TextEditingController();
  final _startLabel = TextEditingController();
  final _endLabel = TextEditingController();
  late String _excerptKind;
  String _rightsStatus = 'fair_quote';
  var _busy = false;

  String get _defaultExcerptKind =>
      widget.karyaKind == 'film' ? 'dialogue' : 'lyrics';

  @override
  String get draftKey => 'karya_excerpt:${widget.karyaId}';

  @override
  bool get draftHasContent => captureDraft().hasContent(_defaultExcerptKind);

  @override
  String get draftToken => [
    _text.text,
    _rightsNote.text,
    _sourceUrl.text,
    _startLabel.text,
    _endLabel.text,
    _excerptKind,
    _rightsStatus,
  ].join('\u0001');

  @override
  _KaryaExcerptDraft captureDraft() => _KaryaExcerptDraft(
    text: _text.text,
    rightsNote: _rightsNote.text,
    sourceUrl: _sourceUrl.text,
    startLabel: _startLabel.text,
    endLabel: _endLabel.text,
    excerptKind: _excerptKind,
    rightsStatus: _rightsStatus,
  );

  @override
  void restoreDraft(_KaryaExcerptDraft draft) {
    _text.text = draft.text;
    _rightsNote.text = draft.rightsNote;
    _sourceUrl.text = draft.sourceUrl;
    _startLabel.text = draft.startLabel;
    _endLabel.text = draft.endLabel;
    _excerptKind = draft.excerptKind;
    _rightsStatus = draft.rightsStatus;
  }

  @override
  void onLocalDraftRestored() {
    if (mounted) setState(() {});
  }

  @override
  Map<String, dynamic> encodeDraft(_KaryaExcerptDraft draft) => {
    'text': draft.text,
    'rightsNote': draft.rightsNote,
    'sourceUrl': draft.sourceUrl,
    'startLabel': draft.startLabel,
    'endLabel': draft.endLabel,
    'excerptKind': draft.excerptKind,
    'rightsStatus': draft.rightsStatus,
  };

  @override
  _KaryaExcerptDraft? decodeDraft(Map<String, dynamic> map) {
    final kind = map['excerptKind']?.toString();
    final rights = map['rightsStatus']?.toString();
    if (kind == null || kind.isEmpty || rights == null || rights.isEmpty) {
      return null;
    }
    return _KaryaExcerptDraft(
      text: map['text']?.toString() ?? '',
      rightsNote: map['rightsNote']?.toString() ?? '',
      sourceUrl: map['sourceUrl']?.toString() ?? '',
      startLabel: map['startLabel']?.toString() ?? '',
      endLabel: map['endLabel']?.toString() ?? '',
      excerptKind: kind,
      rightsStatus: rights,
    );
  }

  @override
  void initState() {
    super.initState();
    _excerptKind = _defaultExcerptKind;
    watchDraftControllers([
      _text,
      _rightsNote,
      _sourceUrl,
      _startLabel,
      _endLabel,
    ]);
    unawaited(loadLocalDraft());
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final authed = ref.read(authStatusProvider).value?.isAuth ?? false;
      if (authed) return;
      await context.push('/login');
      if (!mounted) return;
      if (!(ref.read(authStatusProvider).value?.isAuth ?? false)) {
        context.pop();
      }
    });
  }

  @override
  void dispose() {
    disposeLocalDraftBindings();
    _text.dispose();
    _rightsNote.dispose();
    _sourceUrl.dispose();
    _startLabel.dispose();
    _endLabel.dispose();
    super.dispose();
  }

  void _clearFormEmpty() {
    _text.clear();
    _rightsNote.clear();
    _sourceUrl.clear();
    _startLabel.clear();
    _endLabel.clear();
    _excerptKind = _defaultExcerptKind;
    _rightsStatus = 'fair_quote';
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

  bool _exceedsFairQuote(String text) {
    final trimmed = text.trim();
    if (trimmed.length > _fairQuoteMaxChars) return true;
    final lines = trimmed
        .split(RegExp(r'\r?\n'))
        .where((l) => l.trim().isNotEmpty)
        .length;
    return lines > _fairQuoteMaxLines;
  }

  bool _isFullTextRights(String status) =>
      status == 'permission' ||
      status == 'licensed' ||
      status == 'public_domain';

  String? _clientValidate(AppLocalizations l10n) {
    final text = _text.text.trim();
    if (text.isEmpty) return l10n.karyaExcerptTextRequired;
    if (_rightsStatus == 'unknown') return l10n.karyaExcerptRightsUnknown;
    final over = _exceedsFairQuote(text);
    if (_rightsStatus == 'fair_quote' && over) {
      return l10n.karyaExcerptFairQuoteTooLong;
    }
    if (over && !_isFullTextRights(_rightsStatus)) {
      return l10n.karyaExcerptFullRequiresA2;
    }
    // Catatan hak opsional di UI; backend full-text tetap butuh non-empty
    // → submit mengisi '-' bila kosong.
    final url = _sourceUrl.text.trim();
    if (url.isNotEmpty) {
      final uri = Uri.tryParse(url);
      if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
        return l10n.karyaExcerptSourceUrlInvalid;
      }
    }
    return null;
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final err = _clientValidate(l10n);
    if (err != null) {
      await showAppErrorSheet(context, message: err);
      return;
    }
    setState(() => _busy = true);
    try {
      final source = _sourceUrl.text.trim();
      final start = _startLabel.text.trim();
      final end = _endLabel.text.trim();
      final noteRaw = _rightsNote.text.trim();
      final note = noteRaw.isNotEmpty
          ? noteRaw
          : (_isFullTextRights(_rightsStatus) ? '-' : '');
      await ref.read(karyaApiProvider).submit({
        'kind': 'excerpt',
        'karya_id': widget.karyaId,
        'payload': {
          'kind': _excerptKind,
          'text': _text.text.trim(),
          'rights_status': _rightsStatus,
          if (note.isNotEmpty) 'rights_note': note,
          if (source.isNotEmpty) 'source_url': source,
          if (start.isNotEmpty) 'start_label': start,
          if (end.isNotEmpty) 'end_label': end,
        },
      });
      await commitLocalDraft();
      if (!mounted) return;
      context.pushReplacement(KaryaRouter.proposals.path);
    } catch (error) {
      if (!mounted) return;
      final message = karyaErrorMessage(error);
      await showAppErrorSheet(
        context,
        message: message.isEmpty ? l10n.karyaLoadFailed : message,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  List<OptionPickerItem<String>> _kindOptions(AppLocalizations l10n) => [
        OptionPickerItem(value: 'lyrics', label: l10n.karyaExcerptKindLyrics),
        OptionPickerItem(
          value: 'dialogue',
          label: l10n.karyaExcerptKindDialogue,
        ),
        OptionPickerItem(
          value: 'book_quote',
          label: l10n.karyaExcerptKindBookQuote,
        ),
        OptionPickerItem(value: 'other', label: l10n.karyaExcerptKindOther),
      ];

  List<OptionPickerItem<String>> _rightsOptions(AppLocalizations l10n) => [
        OptionPickerItem(
          value: 'fair_quote',
          label: l10n.karyaExcerptRightsFairQuote,
        ),
        OptionPickerItem(
          value: 'permission',
          label: l10n.karyaExcerptRightsPermission,
        ),
        OptionPickerItem(
          value: 'licensed',
          label: l10n.karyaExcerptRightsLicensed,
        ),
        OptionPickerItem(
          value: 'public_domain',
          label: l10n.karyaExcerptRightsPublicDomain,
        ),
      ];

  String _kindLabel(AppLocalizations l10n, String value) {
    for (final o in _kindOptions(l10n)) {
      if (o.value == value) return o.label;
    }
    return value;
  }

  String _rightsLabel(AppLocalizations l10n, String value) {
    for (final o in _rightsOptions(l10n)) {
      if (o.value == value) return o.label;
    }
    return value;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final showRightsNote = _isFullTextRights(_rightsStatus);

    if (widget.karyaId.isEmpty) {
      return FScaffold(
        header: FHeader.nested(
          title: Text(l10n.karyaProposeExcerpt),
          prefixes: [FHeaderAction.back(onPress: () => context.pop())],
        ),
        child: Center(child: Text(l10n.karyaNotFound)),
      );
    }

    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(l10n.karyaProposeExcerpt),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
        suffixes: [
          if (draftHasContent)
            Tooltip(
              message: l10n.contributeFormResetTooltip,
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
              _busy ? l10n.karyaContributeBusy : l10n.karyaContributeSubmit,
            ),
          ),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          Text(
            l10n.karyaExcerptHint,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
              height: 1.4,
            ),
          ),
          const Gap(16),
          FTileGroup(
            children: [
              FTile(
                title: Text(l10n.karyaExcerptKind),
                subtitle: Text(_kindLabel(l10n, _excerptKind)),
                suffix: Icon(
                  FLucideIcons.chevronRight,
                  size: 16,
                  color: theme.colors.mutedForeground,
                ),
                onPress: () async {
                  final picked = await showOptionPickerSheet<String>(
                    context,
                    title: l10n.karyaExcerptKind,
                    items: _kindOptions(l10n),
                  );
                  if (picked == null || !mounted) return;
                  setState(() => _excerptKind = picked);
                  noteDraftChanged();
                },
              ),
              FTile(
                title: Text(l10n.karyaExcerptRights),
                subtitle: Text(_rightsLabel(l10n, _rightsStatus)),
                suffix: Icon(
                  FLucideIcons.chevronRight,
                  size: 16,
                  color: theme.colors.mutedForeground,
                ),
                onPress: () async {
                  final picked = await showOptionPickerSheet<String>(
                    context,
                    title: l10n.karyaExcerptRights,
                    items: _rightsOptions(l10n),
                  );
                  if (picked == null || !mounted) return;
                  setState(() => _rightsStatus = picked);
                  noteDraftChanged();
                },
              ),
            ],
          ),
          const Gap(12),
          AppMarkdownField(
            label: l10n.karyaExcerptText,
            value: _text.text,
            placeholder: l10n.karyaExcerptTextHint,
            description: l10n.karyaExcerptTextHint,
            editorTitle: l10n.karyaExcerptText,
            editorHint: l10n.karyaExcerptTextHint,
            formattingEnabled: false,
            enabled: !_busy,
            onChanged: (next) {
              _text.text = next;
              setState(() {});
            },
          ),
          if (showRightsNote) ...[
            const Gap(12),
            FTextField(
              control: FTextFieldControl.managed(controller: _rightsNote),
              label: Text(l10n.karyaExcerptRightsNote),
              description: Text(l10n.karyaExcerptRightsNoteHint),
              maxLines: 3,
              minLines: 2,
            ),
          ],
          const Gap(12),
          PasteableUrlField(
            controller: _sourceUrl,
            label: Text(l10n.karyaExcerptSourceUrl),
            description: Text(l10n.karyaExcerptSourceUrlHint),
          ),
          const Gap(12),
          FTextField(
            control: FTextFieldControl.managed(controller: _startLabel),
            label: Text(l10n.karyaExcerptStartLabel),
            description: Text(l10n.karyaExcerptStartLabelHint),
          ),
          const Gap(12),
          FTextField(
            control: FTextFieldControl.managed(controller: _endLabel),
            label: Text(l10n.karyaExcerptEndLabel),
            description: Text(l10n.karyaExcerptEndLabelHint),
          ),
        ],
      ),
    );
  }
}

class _KaryaExcerptDraft {
  const _KaryaExcerptDraft({
    required this.text,
    required this.rightsNote,
    required this.sourceUrl,
    required this.startLabel,
    required this.endLabel,
    required this.excerptKind,
    required this.rightsStatus,
  });

  final String text;
  final String rightsNote;
  final String sourceUrl;
  final String startLabel;
  final String endLabel;
  final String excerptKind;
  final String rightsStatus;

  bool hasContent(String defaultKind) =>
      text.trim().isNotEmpty ||
      rightsNote.trim().isNotEmpty ||
      sourceUrl.trim().isNotEmpty ||
      startLabel.trim().isNotEmpty ||
      endLabel.trim().isNotEmpty ||
      excerptKind != defaultKind ||
      rightsStatus != 'fair_quote';
}
