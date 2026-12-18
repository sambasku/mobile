import 'dart:async';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/services/analytics_service.dart';
import '../../features/auth/presentation/providers/auth_status_providers.dart';
import '../../features/report_bug/domain/bug_report_models.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/attachment_images_field.dart';
import 'content_report_api.dart';
import 'content_report_evidence_upload_service.dart';

/// Alasan laporan UGC generik. `reason_code` = kontrak content-reports.
List<(String, String)> contentReportReasons(AppLocalizations l10n) => [
      ('inappropriate', l10n.contentReportInappropriate),
      ('sexual', l10n.contentReportSexual),
      ('harassment', l10n.contentReportHarassment),
      ('hate_speech', l10n.contentReportHateSpeech),
      ('spam', l10n.contentReportSpam),
      ('other', l10n.contentReportOther),
    ];

/// Bottom sheet lapor UGC. true = laporan terkirim (atau silent dup).
Future<bool> showContentReportSheet(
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
        _ContentReportSheet(targetType: targetType, targetId: targetId),
  );
  return sent ?? false;
}

/// Alur lapor dari UI: tamu → login, lalu sheet, lalu toast sukses.
Future<void> reportContentFromUi(
  BuildContext context,
  WidgetRef ref, {
  required String targetType,
  required String targetId,
}) async {
  final auth = await ref.read(authStatusProvider.future);
  if (!auth.isAuth) {
    if (!context.mounted) return;
    showFToast(
      context: context,
      title: Text(AppLocalizations.of(context).contentReportLoginFirst),
    );
    await context.push('/login');
    return;
  }
  if (!context.mounted) return;

  final sent = await showContentReportSheet(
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

class _ContentReportSheet extends ConsumerStatefulWidget {
  const _ContentReportSheet({
    required this.targetType,
    required this.targetId,
  });

  final String targetType;
  final String targetId;

  @override
  ConsumerState<_ContentReportSheet> createState() =>
      _ContentReportSheetState();
}

class _ContentReportSheetState extends ConsumerState<_ContentReportSheet> {
  String _reason = 'inappropriate';
  final _note = TextEditingController();
  bool _sending = false;
  List<AttachmentImageSlot> _images = const [];
  bool get _isUserReport =>
      widget.targetType == ContentReportTargetType.user;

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

    if (_isUserReport && _images.any((s) => s.uploading)) {
      showFToast(
        context: context,
        title: Text(l10n.reportBugWaitUpload),
      );
      return;
    }

    final ready = _isUserReport
        ? _images.where((s) => s.isReady).toList(growable: false)
        : const <AttachmentImageSlot>[];

    setState(() => _sending = true);
    try {
      await ref.read(contentReportApiProvider).submit(
            targetType: widget.targetType,
            targetId: widget.targetId,
            reasonCode: _reason,
            note: note.isEmpty ? null : note,
            evidenceImages: [
              for (final slot in ready)
                if (slot.uploaded != null)
                  BugReportImageRef(
                    url: slot.uploaded!.url,
                    providerFileId: slot.uploaded!.providerFileId,
                  ),
            ],
          );
      if (!mounted) return;
      unawaited(
        AnalyticsService.instance.logContentReportSubmit(
          targetType: widget.targetType,
          hasEvidence: ready.isNotEmpty,
        ),
      );
      Navigator.of(context).pop(true);
    } on ContentReportFailure catch (error) {
      if (!mounted) return;
      showFToast(
        context: context,
        title: Text(error.message),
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
      padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.contentReportTitle,
            style: theme.typography.body.lg.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const Gap(4),
          Text(
            l10n.contentReportSubtitle,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
          const Gap(12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final reason in contentReportReasons(l10n))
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
          if (_isUserReport) ...[
            const Gap(8),
            Text(
              l10n.reportBugAttachmentsLabel,
              style: theme.typography.body.sm.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const Gap(8),
            AttachmentImagesField(
              busy: _sending,
              maxImages: 3,
              maxSizeMb: 5,
              images: _images,
              onChanged: (next) => setState(() => _images = next),
              upload: (file, {required isPrimary}) => ref
                  .read(contentReportEvidenceUploadServiceProvider)
                  .upload(file, isPrimary: isPrimary),
            ),
          ],
          const Gap(8),
          FButton(
            onPress: _sending ? null : _submit,
            child: Text(_sending ? l10n.reportSubmitting : l10n.reportSubmit),
          ),
        ],
      ),
    );
  }
}
