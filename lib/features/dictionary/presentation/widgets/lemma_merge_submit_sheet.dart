import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

import '../../../../core/network/api_error_text.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../data/lemma_merge_remote.dart';
import '../../domain/entities/word_summary.dart';

class LemmaMergeSheetResult {
  const LemmaMergeSheetResult({required this.keepWordId, this.reasonText});

  final String keepWordId;
  final String? reasonText;
}

/// Bottom sheet: pilih lemma utama lalu kirim. Sheet terkunci selama request
/// berjalan (tap di luar, swipe, dan back dinonaktifkan).
Future<LemmaMergeResult?> showLemmaMergeSubmitSheet(
  BuildContext context, {
  required List<WordSummary> items,
  required bool requireReason,
  required Future<LemmaMergeResult> Function(LemmaMergeSheetResult selection) onSubmit,
}) {
  return showModalBottomSheet<LemmaMergeResult>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    isDismissible: false,
    enableDrag: false,
    builder: (ctx) => Padding(
      padding: MediaQuery.viewInsetsOf(ctx),
      child: _LemmaMergeSubmitSheet(
        items: items,
        requireReason: requireReason,
        onSubmit: onSubmit,
      ),
    ),
  );
}

class _LemmaMergeSubmitSheet extends HookConsumerWidget {
  const _LemmaMergeSubmitSheet({
    required this.items,
    required this.requireReason,
    required this.onSubmit,
  });

  final List<WordSummary> items;
  final bool requireReason;
  final Future<LemmaMergeResult> Function(LemmaMergeSheetResult selection) onSubmit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final keepId = useState(items.first.id);
    final reason = useTextEditingController();
    final busy = useState(false);

    Future<void> submit() async {
      if (busy.value) return;
      if (requireReason && reason.text.trim().length < 10) {
        showFToast(
          context: context,
          title: Text(l10n.lemmaMergeReasonTooShort),
        );
        return;
      }
      busy.value = true;
      try {
        final result = await onSubmit(
          LemmaMergeSheetResult(
            keepWordId: keepId.value,
            reasonText: requireReason ? reason.text.trim() : null,
          ),
        );
        if (!context.mounted) return;
        Navigator.of(context).pop(result);
      } catch (e) {
        busy.value = false;
        if (!context.mounted) return;
        await showAppErrorSheet(
          context,
          message: e is DioException
              ? e.errorText(l10n.lemmaDatasetUpdateFailed)
              : l10n.lemmaDatasetUpdateFailed,
        );
      }
    }

    return PopScope(
      canPop: !busy.value,
      child: FScaffold(
        childPad: true,
        footer: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: FButton(
                    variant: FButtonVariant.outline,
                    onPress: busy.value ? null : () => Navigator.of(context).pop(),
                    child: Text(l10n.lemmaMergeCancel),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FButton(
                    onPress: busy.value ? null : submit,
                    prefix: busy.value ? const FCircularProgress(size: .sm) : null,
                    child: Text(busy.value ? l10n.lemmaMergeSubmitting : l10n.lemmaMergeSubmit),
                  ),
                ),
              ],
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.lemmaMergeSheetTitle,
              style: context.theme.typography.body.md.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.lemmaMergePickPrimary,
              style: context.theme.typography.body.sm.copyWith(
                color: context.theme.colors.mutedForeground,
              ),
            ),
            const SizedBox(height: 12),
            FTileGroup(
              children: [
                for (final w in items)
                  FTile(
                    suffix: keepId.value == w.id
                        ? Icon(FLucideIcons.check, color: context.theme.colors.primary)
                        : null,
                    title: Text(w.lemma),
                    onPress: busy.value ? null : () => keepId.value = w.id,
                  ),
              ],
            ),
            if (requireReason) ...[
              const SizedBox(height: 12),
              FTextField(
                control: FTextFieldControl.managed(controller: reason),
                hint: l10n.lemmaMergeReasonHint,
                maxLines: 3,
              ),
            ],
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
