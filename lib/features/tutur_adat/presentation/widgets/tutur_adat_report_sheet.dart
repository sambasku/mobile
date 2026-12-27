import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'dart:async';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../data/tutur_adat_providers.dart';

List<(String, String)> _reasons(AppLocalizations l10n) => [
  ('inappropriate', l10n.contentReportInappropriate),
  ('sexual', l10n.contentReportSexual),
  ('harassment', l10n.contentReportHarassment),
  ('hate_speech', l10n.contentReportHateSpeech),
  ('misinformation', l10n.tuturAdatReportMisinformation),
  ('spam', l10n.contentReportSpam),
  ('other', l10n.contentReportOther),
];

Future<bool> showTuturAdatReportSheet(
  BuildContext context, {
  required String targetType,
  required String targetId,
}) async {
  final sent = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) =>
        _TuturAdatReportSheet(targetType: targetType, targetId: targetId),
  );
  return sent ?? false;
}

Future<void> reportTuturAdatFromUi(
  BuildContext context,
  WidgetRef ref, {
  required String targetType,
  required String targetId,
}) async {
  // Samakan dengan ensureTuturAdatAuth: baca AsyncValue, jangan asumsikan non-null.
  final authed = ref.read(authStatusProvider).value?.isAuth == true;
  if (!authed) {
    if (!context.mounted) return;
    showFToast(
      context: context,
      title: Text(AppLocalizations.of(context).contentReportLoginFirst),
    );
    await context.push('/login');
    return;
  }
  if (!context.mounted) return;

  final sent = await showTuturAdatReportSheet(
    context,
    targetType: targetType,
    targetId: targetId,
  );
  if (!sent || !context.mounted) return;
  showFToast(
    context: context,
    title: Text(AppLocalizations.of(context).contentReportSent),
    variant: FToastVariant.primary,
  );
}

class _TuturAdatReportSheet extends ConsumerStatefulWidget {
  const _TuturAdatReportSheet({
    required this.targetType,
    required this.targetId,
  });

  final String targetType;
  final String targetId;

  @override
  ConsumerState<_TuturAdatReportSheet> createState() =>
      _TuturAdatReportSheetState();
}

class _TuturAdatReportSheetState extends ConsumerState<_TuturAdatReportSheet> {
  String _reason = 'inappropriate';
  final _note = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final note = _note.text.trim();
    if (_reason == 'other' && note.isEmpty) {
      showFToast(context: context, title: Text(l10n.reportNoteRequiredToast));
      return;
    }

    setState(() => _sending = true);
    try {
      await ref
          .read(tuturAdatRepositoryProvider)
          .submitReport(
            targetType: widget.targetType,
            targetId: widget.targetId,
            reasonCode: _reason,
            note: note.isEmpty ? null : note,
          );
      unawaited(AnalyticsService.instance.logTuturAdatReportSubmit());
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      showFToast(
        context: context,
        title: Text(l10n.contentReportFailed),
        variant: FToastVariant.destructive,
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final noteRequired = _reason == 'other';

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.tuturAdatReportTitle,
                style: theme.typography.body.lg.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Gap(4),
              Text(
                l10n.tuturAdatReportBody,
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
              const Gap(12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final reason in _reasons(l10n))
                    GestureDetector(
                      onTap: _sending
                          ? null
                          : () => setState(() => _reason = reason.$1),
                      child: FBadge(
                        variant: _reason == reason.$1
                            ? FBadgeVariant.primary
                            : FBadgeVariant.secondary,
                        child: Text(reason.$2),
                      ),
                    ),
                ],
              ),
              const Gap(12),
              TextField(
                controller: _note,
                minLines: 2,
                maxLines: 4,
                maxLength: 500,
                decoration: InputDecoration(
                  hintText: noteRequired
                      ? l10n.reportNoteLabelRequired
                      : l10n.reportNoteLabelOptional,
                ),
              ),
              const Gap(8),
              FButton(
                onPress: _sending ? null : _submit,
                prefix: _sending ? const FCircularProgress() : null,
                child: Text(
                  _sending ? l10n.reportSubmitting : l10n.reportSubmit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
