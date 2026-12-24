import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../core/cache/cache_entry.dart';
import '../../../../core/cache/cache_key.dart';
import '../../../../core/cache/cache_providers.dart';
import '../../../../core/network/network_providers.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/theme/f_colors_x.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/state/local_form_draft_store.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/utils/form_draft_reset_sheet.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../my_contributions/presentation/providers/my_contributions_providers.dart';
import '../models/bulk_submit_word_state.dart';
import '../providers/bulk_lemma_check_provider.dart';
import '../providers/bulk_submit_word_providers.dart';
import '../utils/invalidate_word_detail.dart';
import '../../../../shared/utils/message_dialog.dart';

class BulkContributePage extends ConsumerStatefulWidget {
  const BulkContributePage({
    super.key,
    this.initialLemma,
    this.initialSearchIn,
    this.initialSearchMissId,
    this.spellCorrection = false,
    this.contributeFrom,
  });

  final String? initialLemma;
  final String? initialSearchIn;
  final String? initialSearchMissId;
  final bool spellCorrection;

  /// Query `from` pada `/contribute/bulk` (disimpan untuk navigasi balik konsisten).
  final String? contributeFrom;

  @override
  ConsumerState<BulkContributePage> createState() => _BulkContributePageState();
}

class _RowControllers {
  _RowControllers({String lemma = '', String translation = ''})
    : lemmaCtrl = TextEditingController(text: lemma),
      translationCtrl = TextEditingController(text: translation);

  final TextEditingController lemmaCtrl;
  final TextEditingController translationCtrl;

  void dispose() {
    lemmaCtrl.dispose();
    translationCtrl.dispose();
  }
}

class _BulkContributePageState extends ConsumerState<BulkContributePage>
    with LocalDraftKeeper<_BulkDraft> {
  final Map<String, _RowControllers> _ctrls = {};
  final Set<String> _listening = {};
  // Snapshot untuk capture/flush saat dispose (jangan baca ref di situ).
  List<({String lemma, String translation})> _draftRowsCache = const [];

  @override
  String get draftKey {
    final miss = widget.initialSearchMissId?.trim();
    final lemma = (widget.initialLemma ?? '').trim().toLowerCase();
    final mode = widget.spellCorrection ? 'spell' : 'new';
    final scope = (miss != null && miss.isNotEmpty)
        ? 'miss:$miss'
        : (lemma.isEmpty ? 'blank' : 'lemma:$lemma');
    return 'lemma:bulk:$mode:$scope';
  }

  @override
  bool get draftHasContent => captureDraft().hasContent;

  @override
  String get draftToken => [
    for (final row in _draftRowsCache) '${row.lemma}\u0001${row.translation}',
  ].join('\u0002');

  void _refreshDraftCache([List<BulkContributeRow>? rows]) {
    final source = rows ?? ref.read(bulkSubmitWordProvider).rows;
    _draftRowsCache = [
      for (final row in source)
        (lemma: row.lemma, translation: row.translation),
    ];
  }

  @override
  _BulkDraft captureDraft() => _BulkDraft(rows: _draftRowsCache);

  @override
  void restoreDraft(_BulkDraft draft) {
    ref.read(bulkSubmitWordProvider.notifier).applyDraftRows(draft.rows);
    final rows = ref.read(bulkSubmitWordProvider).rows;
    _syncControllers(rows);
    for (final row in rows) {
      final c = _ctrls[row.id];
      if (c == null) continue;
      if (c.lemmaCtrl.text != row.lemma) c.lemmaCtrl.text = row.lemma;
      if (c.translationCtrl.text != row.translation) {
        c.translationCtrl.text = row.translation;
      }
    }
  }

  @override
  void onLocalDraftRestored() {
    if (mounted) setState(() {});
  }

  @override
  Map<String, dynamic> encodeDraft(_BulkDraft draft) => {
    'rows': [
      for (final row in draft.rows)
        {'lemma': row.lemma, 'translation': row.translation},
    ],
  };

  @override
  _BulkDraft? decodeDraft(Map<String, dynamic> map) {
    final raw = map['rows'];
    if (raw is! List) return null;
    final rows = <({String lemma, String translation})>[];
    for (final item in raw) {
      if (item is! Map) continue;
      rows.add((
        lemma: item['lemma']?.toString() ?? '',
        translation: item['translation']?.toString() ?? '',
      ));
    }
    return _BulkDraft(rows: rows);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final guest = !(ref.read(authStatusProvider).value?.isAuth ?? false);
      AnalyticsService.instance.log(
        AnalyticsEvents.contributeStart,
        params: {
          'guest': guest ? 1 : 0,
          'from': widget.initialSearchMissId != null
              ? (widget.spellCorrection ? 'bulk_miss_correct' : 'bulk_miss')
              : 'bulk',
        },
      );
      // G3b: prefill baris pertama dari miss / koreksi ejaan.
      ref
          .read(bulkSubmitWordProvider.notifier)
          .seedFromMiss(
            lemma: widget.initialLemma,
            searchIn: widget.initialSearchIn,
            searchMissId: widget.initialSearchMissId,
            spellCorrection: widget.spellCorrection,
          );
      final rows = ref.read(bulkSubmitWordProvider).rows;
      _syncControllers(rows);
      // Controllers bisa sudah ada dari kunjungan sebelumnya - samakan teks.
      for (final row in rows) {
        final c = _ctrls[row.id];
        if (c == null) continue;
        if (c.lemmaCtrl.text != row.lemma) c.lemmaCtrl.text = row.lemma;
        if (c.translationCtrl.text != row.translation) {
          c.translationCtrl.text = row.translation;
        }
      }
      // Draft lokal menimpa seed bila ada.
      await loadLocalDraft();
    });
  }

  @override
  void dispose() {
    disposeLocalDraftBindings();
    for (final c in _ctrls.values) {
      c.dispose();
    }
    _ctrls.clear();
    _listening.clear();
    super.dispose();
  }

  Future<void> _resetForm() async {
    if (!draftHasContent) return;
    final l10n = AppLocalizations.of(context);
    final ok = await confirmFormDraftReset(context, l10n);
    if (!ok || !mounted) return;
    ref.read(bulkSubmitWordProvider.notifier).resetToEmptyRows();
    final rows = ref.read(bulkSubmitWordProvider).rows;
    _syncControllers(rows);
    for (final row in rows) {
      final c = _ctrls[row.id];
      if (c == null) continue;
      c.lemmaCtrl.text = row.lemma;
      c.translationCtrl.text = row.translation;
    }
    await abandonLocalDraft();
    if (mounted) setState(() {});
  }

  void _syncControllers(List<BulkContributeRow> rows) {
    _refreshDraftCache(rows);
    final ids = rows.map((r) => r.id).toSet();
    var changed = false;
    for (final id in _ctrls.keys.toList(growable: false)) {
      if (ids.contains(id)) continue;
      _ctrls.remove(id)?.dispose();
      _listening.remove(id);
      changed = true;
    }
    for (final row in rows) {
      final existing = _ctrls[row.id];
      if (existing == null) {
        final created = _RowControllers(
          lemma: row.lemma,
          translation: row.translation,
        );
        _ctrls[row.id] = created;
        _attachListeners(row.id, created);
        changed = true;
        continue;
      }
      if (!_listening.contains(row.id)) {
        _attachListeners(row.id, existing);
      }
    }
    if (changed && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    }
  }

  void _attachListeners(String id, _RowControllers c) {
    if (_listening.contains(id)) return;
    _listening.add(id);
    void onEdit() {
      if (!mounted) return;
      final notifier = ref.read(bulkSubmitWordProvider.notifier);
      final row = ref
          .read(bulkSubmitWordProvider)
          .rows
          .where((r) => r.id == id)
          .firstOrNull;
      if (row == null || !row.isEditable) return;
      notifier.updateRow(
        id,
        lemma: c.lemmaCtrl.text,
        translation: c.translationCtrl.text,
      );
    }

    void onEditAndDraft() {
      onEdit();
      _refreshDraftCache();
      noteDraftChanged();
    }

    c.lemmaCtrl.addListener(onEditAndDraft);
    c.translationCtrl.addListener(onEditAndDraft);
  }

  Future<void> _submit() async {
    final languages =
        ref.read(_bulkLanguagesProvider).value ?? const <_BulkOption>[];
    final wordClasses =
        ref.read(_bulkWordClassesProvider).value ?? const <_BulkOption>[];
    final languageId =
        languages.where((e) => e.code.toUpperCase() == 'SBS').firstOrNull?.id ??
        '';
    final translationLanguageId =
        languages.where((e) => e.code.toUpperCase() == 'IDN').firstOrNull?.id ??
        '';
    final wordClassId =
        wordClasses
            .where((e) => e.code.toLowerCase() == 'umum')
            .firstOrNull
            ?.id ??
        wordClasses.firstOrNull?.id ??
        '';

    String? dialectId;
    if (languageId.isNotEmpty) {
      final dialects = ref.read(_bulkDialectsProvider(languageId)).value;
      dialectId =
          dialects?.where((e) => e.isDefault).firstOrNull?.id ??
          dialects
              ?.where((e) => e.code.toLowerCase() == 'umum')
              .firstOrNull
              ?.id;
    }

    await ref
        .read(bulkSubmitWordProvider.notifier)
        .submitPending(
          languageId: languageId,
          translationLanguageId: translationLanguageId,
          wordClassId: wordClassId,
          dialectId: dialectId,
        );
  }

  Future<void> _showBatchResultDialog(BulkSubmitWordState state) async {
    final l10n = AppLocalizations.of(context);
    final sent = state.sentCount;
    final failed = state.failedCount;
    final allOk = state.allSendableSucceeded && failed == 0;

    final title = allOk
        ? l10n.contributeBulkSentTitle
        : l10n.contributeBulkPartialTitle;
    final body = allOk
        ? (sent == 1
              ? l10n.contributeBulkSentOne
              : l10n.contributeBulkSentMany(sent))
        : l10n.contributeBulkPartialBody(sent, failed);

    final choice = await showFMessageDialog<String>(
      context: context,
      barrierDismissible: false,
      title: Text(title),
      body: Text(body),
      actions: (dialogContext) => [
        if (allOk) ...[
          FButton(
            onPress: () => Navigator.of(dialogContext).pop('list'),
            child: Text(l10n.contributeSeeProposals),
          ),
          FButton(
            variant: FButtonVariant.outline,
            onPress: () => Navigator.of(dialogContext).pop('back'),
            child: Text(l10n.commonBack),
          ),
        ] else ...[
          FButton(
            onPress: () => Navigator.of(dialogContext).pop('stay'),
            child: Text(l10n.contributeBulkFix),
          ),
          FButton(
            variant: FButtonVariant.outline,
            onPress: () => Navigator.of(dialogContext).pop('list'),
            child: Text(l10n.contributeSeeProposals),
          ),
        ],
      ],
    );

    if (!mounted) return;
    ref.read(bulkSubmitWordProvider.notifier).clearBatchFinished();

    switch (choice) {
      case 'list':
        ref.invalidate(myContributionsListControllerProvider);
        context.pushReplacement('/contributions');
      case 'back':
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/contribute');
        }
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final state = ref.watch(bulkSubmitWordProvider);
    final notifier = ref.read(bulkSubmitWordProvider.notifier);
    final isAuth = ref.watch(authStatusProvider).value?.isAuth ?? false;

    ref.listen<List<BulkContributeRow>>(
      bulkSubmitWordProvider.select((s) => s.rows),
      (_, rows) {
        _syncControllers(rows);
      },
    );

    ref.listen<String?>(bulkSubmitWordProvider.select((s) => s.errorMessage), (
      _,
      next,
    ) {
      if (next == null || !context.mounted) return;
      showAppErrorSheet(context, message: next).whenComplete(() {
        if (context.mounted) notifier.clearError();
      });
    });

    ref.listen<bool>(bulkSubmitWordProvider.select((s) => s.batchFinished), (
      prev,
      next,
    ) {
      if (next != true || prev == true) return;
      if (!context.mounted) return;
      final latest = ref.read(bulkSubmitWordProvider);
      // Issue #28: buang cache detail untuk tiap kata yang baru terkirim.
      for (final row in latest.rows.where(
        (r) => r.wordId?.isNotEmpty == true,
      )) {
        unawaited(invalidateWordDetailCaches(ref, row.wordId!, row.lemma));
      }
      if (latest.allSendableSucceeded) {
        unawaited(commitLocalDraft());
      } else {
        noteDraftChanged();
      }
      _showBatchResultDialog(latest);
    });

    // Prefetch dialek setelah bahasa SBS diketahui.
    final languagesAsync = ref.watch(_bulkLanguagesProvider);
    final sambasId = languagesAsync.value
        ?.where((e) => e.code.toUpperCase() == 'SBS')
        .firstOrNull
        ?.id;
    if (sambasId != null) {
      ref.watch(_bulkDialectsProvider(sambasId));
    }
    ref.watch(_bulkWordClassesProvider);

    final sendingNow = state.rows.any(
      (r) => r.status == BulkRowSubmitStatus.sending,
    );
    final progressCurrent = state.isSubmitting
        ? (state.progressDone + (sendingNow ? 1 : 0)).clamp(
            0,
            state.progressTotal,
          )
        : state.progressDone;
    final footerLabel = state.isSubmitting
        ? l10n.contributeBulkProgress(progressCurrent, state.progressTotal)
        : (state.isRetryMode
              ? l10n.contributeBulkResendPending
              : l10n.contributeBulkSendAll);

    return FScaffold(
      header: FHeader.nested(
        title: Text(l10n.contributeBulkHeader),
        prefixes: [
          FHeaderAction.back(
            onPress: () =>
                context.canPop() ? context.pop() : context.go('/contribute'),
          ),
        ],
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
            onPress: state.isSubmitting || !state.hasPendingSendable
                ? null
                : _submit,
            prefix: state.isSubmitting ? const FCircularProgress() : null,
            child: Text(footerLabel),
          ),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(0, 4, 0, 8),
        children: [
          Text(
            isAuth
                ? l10n.contributeBulkSentPending
                : l10n.contributeBulkSentGuest,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
          const Gap(4),
          Text(
            l10n.contributeBulkMaxRowsHint(BulkSubmitWordState.maxRows),
            style: theme.typography.body.sm,
          ),
          const Gap(10),
          _BulkTable(
            rows: state.rows,
            ctrls: _ctrls,
            isSubmitting: state.isSubmitting,
            onRemove: (id) {
              notifier.removeRow(id);
              noteDraftChanged();
            },
          ),
          const Gap(10),
          if (state.rows.length < BulkSubmitWordState.maxRows)
            FButton(
              variant: FButtonVariant.outline,
              onPress: state.isSubmitting
                  ? null
                  : () {
                      notifier.addRow();
                      noteDraftChanged();
                    },
              prefix: const Icon(FLucideIcons.plus),
              child: Text(l10n.contributeBulkAddRow),
            )
          else
            Text(
              l10n.contributeBulkMaxRows(BulkSubmitWordState.maxRows),
              style: theme.typography.body.sm.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
        ],
      ),
    );
  }
}

class _BulkDraft {
  const _BulkDraft({required this.rows});

  final List<({String lemma, String translation})> rows;

  bool get hasContent => rows.any(
    (r) => r.lemma.trim().isNotEmpty || r.translation.trim().isNotEmpty,
  );
}

/// Lebar kolom hapus = tinggi baris, supaya tombolnya mudah diketuk.
const _bulkActionWidth = 44.0;

class _BulkTable extends StatelessWidget {
  const _BulkTable({
    required this.rows,
    required this.ctrls,
    required this.isSubmitting,
    required this.onRemove,
  });

  final List<BulkContributeRow> rows;
  final Map<String, _RowControllers> ctrls;
  final bool isSubmitting;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final border = theme.colors.border;

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: border),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _BulkTableHeader(borderColor: border),
            for (var i = 0; i < rows.length; i++)
              _BulkTableRow(
                index: i,
                row: rows[i],
                ctrls: ctrls[rows[i].id],
                cellStyle: _bulkCellStyle(theme.colors.primary),
                borderColor: border,
                canRemove:
                    rows.length > 1 && rows[i].canRemove && !isSubmitting,
                onRemove: () => onRemove(rows[i].id),
              ),
          ],
        ),
      ),
    );
  }
}

class _BulkTableHeader extends StatelessWidget {
  const _BulkTableHeader({required this.borderColor});

  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final style = theme.typography.body.xs.copyWith(
      fontWeight: FontWeight.w600,
      color: theme.colors.mutedForeground,
    );
    final divider = Border(left: BorderSide(color: borderColor));

    return ColoredBox(
      color: theme.colors.secondary,
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Text(
                AppLocalizations.of(context).contributeBulkColumnSambas,
                style: style,
              ),
            ),
          ),
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(border: divider),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Text(
                  AppLocalizations.of(context).contributeBulkColumnIndonesia,
                  style: style,
                ),
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(border: divider),
            child: const SizedBox(width: _bulkActionWidth, height: 32),
          ),
        ],
      ),
    );
  }
}

class _BulkTableRow extends ConsumerWidget {
  const _BulkTableRow({
    required this.index,
    required this.row,
    required this.ctrls,
    required this.cellStyle,
    required this.borderColor,
    required this.canRemove,
    required this.onRemove,
  });

  final int index;
  final BulkContributeRow row;
  final _RowControllers? ctrls;
  final FTextFieldStyleDelta cellStyle;
  final Color borderColor;
  final bool canRemove;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final locked = !row.isEditable || row.status == BulkRowSubmitStatus.sending;
    final n = index + 1;
    final error = row.errorMessage?.trim();
    final failed = row.status == BulkRowSubmitStatus.failed;
    final divider = Border(left: BorderSide(color: borderColor));
    final lemma = ctrls?.lemmaCtrl.text ?? row.lemma;
    final existingWordId = ref.watch(
      bulkLemmaCheckProvider.select((marks) {
        final key = lemma.trim().toLowerCase();
        final mark = marks[key];
        if (mark == null || !mark.exists) return null;
        return mark.wordId;
      }),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: failed ? theme.colors.error.withValues(alpha: 0.06) : null,
        border: Border(top: BorderSide(color: borderColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: _cell(
                  controller: ctrls?.lemmaCtrl,
                  hint: index == 0 ? 'ngupi' : null,
                  semanticsLabel: existingWordId == null
                      ? l10n.contributeBulkLemmaField(n)
                      : l10n.contributeBulkLemmaExists(n),
                  locked: locked,
                  textInputAction: TextInputAction.next,
                  // Issue #181: icon di ujung lemma, bukan kolom baru.
                  // ExcludeSemantics: FButton/ikon di suffix Forui 0.22
                  // bentrok dengan MergeSemantics field.
                  suffixBuilder: existingWordId == null
                      ? null
                      : (context, style, _) => Padding(
                          padding: style.clearButtonPadding,
                          child: ExcludeSemantics(
                            child: GestureDetector(
                              onTap: () {
                                AnalyticsService.instance.logWordOpen(
                                  wordId: existingWordId,
                                  source: 'bulk_lemma',
                                );
                                context.push('/words/$existingWordId');
                              },
                              child: Icon(
                                FLucideIcons.circleAlert,
                                size: 16,
                                color: theme.colors.warning,
                              ),
                            ),
                          ),
                        ),
                ),
              ),
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(border: divider),
                  child: _cell(
                    controller: ctrls?.translationCtrl,
                    hint: index == 0 ? 'minum kopi' : null,
                    semanticsLabel: l10n.contributeBulkTranslationField(n),
                    locked: locked,
                    textInputAction: TextInputAction.done,
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(border: divider),
                child: SizedBox(
                  width: _bulkActionWidth,
                  height: _bulkActionWidth,
                  child: Center(child: _action(context, theme)),
                ),
              ),
            ],
          ),
          if (error != null && error.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              child: Text(
                error,
                style: theme.typography.body.xs.copyWith(
                  color: theme.colors.error,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _cell({
    required TextEditingController? controller,
    required String? hint,
    required String semanticsLabel,
    required bool locked,
    required TextInputAction textInputAction,
    FFieldIconBuilder<FTextFieldStyle>? suffixBuilder,
  }) {
    if (controller == null) return const SizedBox(height: 40);
    return Semantics(
      label: semanticsLabel,
      child: FTextField(
        control: FTextFieldControl.managed(controller: controller),
        size: FTextFieldSizeVariant.sm,
        style: cellStyle,
        hint: hint,
        enabled: !locked,
        readOnly: locked,
        textInputAction: textInputAction,
        suffixBuilder: suffixBuilder,
      ),
    );
  }

  Widget _action(BuildContext context, FThemeData theme) {
    final l10n = AppLocalizations.of(context);
    final failed = row.status == BulkRowSubmitStatus.failed;
    switch (row.status) {
      case BulkRowSubmitStatus.sending:
        return Center(
          child: SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: theme.colors.primary,
            ),
          ),
        );
      case BulkRowSubmitStatus.sent:
        return Icon(
          FLucideIcons.circleCheck,
          size: 16,
          color: theme.colors.primary,
          semanticLabel: l10n.contributeBulkRowSent,
        );
      case BulkRowSubmitStatus.idle:
      case BulkRowSubmitStatus.failed:
        if (!canRemove) return const SizedBox.shrink();
        return SizedBox.expand(
          child: FButton.icon(
            variant: FButtonVariant.ghost,
            size: FButtonSizeVariant.xs,
            onPress: onRemove,
            child: Icon(
              FLucideIcons.trash2,
              size: 16,
              color: failed ? theme.colors.error : theme.colors.mutedForeground,
              semanticLabel: l10n.contributeBulkRemoveRow(index + 1),
            ),
          ),
        );
    }
  }
}

FTextFieldStyleDelta _bulkCellStyle(Color focusColor) {
  return FTextFieldStyleDelta.delta(
    border: FVariantsValueDelta.delta([
      FVariantValueDeltaOperation.all(InputBorder.none),
      FVariantValueDeltaOperation.exact(
        {FTextFieldVariant.focused},
        UnderlineInputBorder(
          borderSide: BorderSide(color: focusColor, width: 2),
        ),
      ),
    ]),
    color: FVariantsValueDelta.delta([
      FVariantValueDeltaOperation.all(const Color(0x00000000)),
    ]),
    contentPadding: EdgeInsetsGeometryDelta.value(
      const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
    ),
  );
}

class _BulkOption {
  const _BulkOption({
    required this.id,
    required this.name,
    required this.code,
    this.isDefault = false,
  });

  final String id;
  final String name;
  final String code;
  final bool isDefault;
}

final _bulkLanguagesProvider = FutureProvider<List<_BulkOption>>((ref) async {
  final cache = ref.watch(cachedJsonClientProvider);
  final dio = ref.watch(dioProvider);
  final key = buildCacheKey(
    method: 'GET',
    path: '/api/v1/languages',
    query: const {'is_active': 'true'},
  );
  final data = await cache.getOrFetch(
    key: key,
    cacheClass: CacheClass.referenceStatic,
    fetch: () async {
      final resp = await dio.get<dynamic>('/api/v1/languages?is_active=true');
      final body = resp.data;
      if (body is! Map) {
        throw StateError('Envelope languages tidak valid');
      }
      return Map<String, dynamic>.from(body);
    },
  );
  final arr = data['data'];
  if (arr is! List) return [];
  return arr
      .whereType<Map>()
      .map(
        (e) => _BulkOption(
          id: e['id']?.toString() ?? '',
          name: e['name']?.toString() ?? '(?)',
          code: e['code']?.toString() ?? '',
        ),
      )
      .where((e) => e.id.isNotEmpty)
      .toList(growable: false);
});

final _bulkWordClassesProvider = FutureProvider<List<_BulkOption>>((ref) async {
  final cache = ref.watch(cachedJsonClientProvider);
  final dio = ref.watch(dioProvider);
  final key = buildCacheKey(method: 'GET', path: '/api/v1/word-classes');
  final data = await cache.getOrFetch(
    key: key,
    cacheClass: CacheClass.referenceStatic,
    fetch: () async {
      final resp = await dio.get<dynamic>('/api/v1/word-classes');
      final body = resp.data;
      if (body is! Map) {
        throw StateError('Envelope word-classes tidak valid');
      }
      return Map<String, dynamic>.from(body);
    },
  );
  final arr = data['data'];
  if (arr is! List) return [];
  return arr
      .whereType<Map>()
      .map(
        (e) => _BulkOption(
          id: e['id']?.toString() ?? '',
          name: e['name']?.toString() ?? '(?)',
          code: e['code']?.toString() ?? '',
        ),
      )
      .where((e) => e.id.isNotEmpty)
      .toList(growable: false);
});

final _bulkDialectsProvider = FutureProvider.family<List<_BulkOption>, String>((
  ref,
  languageId,
) async {
  final cache = ref.watch(cachedJsonClientProvider);
  final dio = ref.watch(dioProvider);
  final query = <String, dynamic>{'language_id': languageId};
  final key = buildCacheKey(
    method: 'GET',
    path: '/api/v1/dialects',
    query: query,
  );
  final data = await cache.getOrFetch(
    key: key,
    cacheClass: CacheClass.referenceStatic,
    fetch: () async {
      final resp = await dio.get<dynamic>(
        '/api/v1/dialects',
        queryParameters: query,
      );
      final body = resp.data;
      if (body is! Map) {
        throw StateError('Envelope dialects tidak valid');
      }
      return Map<String, dynamic>.from(body);
    },
  );
  final arr = data['data'];
  if (arr is! List) return [];
  return arr
      .whereType<Map>()
      .map(
        (e) => _BulkOption(
          id: e['id']?.toString() ?? '',
          name: e['name']?.toString() ?? '(?)',
          code: e['code']?.toString() ?? '',
          isDefault: e['is_default'] == true,
        ),
      )
      .where((e) => e.id.isNotEmpty)
      .toList(growable: false);
});
