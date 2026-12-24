import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/unexpected_error.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../share/presentation/share_card_renderer.dart';
import 'achievement_category_label.dart';
import 'achievement_share_canvas_capture.dart';
import 'achievement_share_caption.dart';
import 'achievement_share_card_canvas.dart';
import 'achievement_share_card_data.dart';
import 'achievement_share_palette.dart';

Future<void> showAchievementShareSheet(
  BuildContext context, {
  required AchievementShareCardData data,
}) {
  AnalyticsService.instance.logAchievementShareStart(
    code: data.code,
    rewardType: data.rewardType,
  );
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.theme.colors.background,
    builder: (sheetContext) => _AchievementShareSheetBody(data: data),
  );
}

class _AchievementShareSheetBody extends StatefulWidget {
  const _AchievementShareSheetBody({required this.data});

  final AchievementShareCardData data;

  @override
  State<_AchievementShareSheetBody> createState() =>
      _AchievementShareSheetBodyState();
}

class _AchievementShareSheetBodyState extends State<_AchievementShareSheetBody> {
  final GlobalKey _repaintKey = GlobalKey();
  bool _busy = false;

  Future<void> _precacheAssets() async {
    if (!mounted) return;
    final badge = widget.data.badgeUrl?.trim();
    if (badge != null && badge.isNotEmpty) {
      try {
        await precacheImage(NetworkImage(badge), context);
      } catch (_) {}
    }
    if (!mounted) return;
    final avatar = widget.data.avatarUrl?.trim();
    if (avatar != null && avatar.isNotEmpty) {
      try {
        await precacheImage(NetworkImage(avatar), context);
      } catch (_) {}
    }
    if (!mounted) return;
    final palette = AchievementSharePalette.of(Theme.of(context).brightness);
    try {
      await precacheImage(AssetImage(palette.logoAsset), context);
    } catch (_) {}
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _precacheAssets();
  }

  Rect _shareOrigin(BuildContext context) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return Rect.zero;
    final offset = box.localToGlobal(Offset.zero);
    return offset & box.size;
  }

  Future<void> _share() async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = AppLocalizations.of(context);
    try {
      await AchievementShareCanvasCapture.waitForImages(_repaintKey);
      if (!mounted) return;
      final caption = buildAchievementShareCaption(l10n, widget.data);
      final shared = await shareCardAsPng(
        repaintKey: _repaintKey,
        caption: caption,
        sharePositionOrigin: _shareOrigin(context),
      );
      if (shared && mounted) {
        await AnalyticsService.instance.logAchievementShareComplete(
          code: widget.data.code,
          rewardType: widget.data.rewardType,
        );
        if (mounted) Navigator.of(context).pop();
      }
    } catch (e, stack) {
      if (mounted) {
        showFToast(
          context: context,
          title: Text(l10n.shareFailed(unexpectedErrorText(e, stack))),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveGallery() async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = AppLocalizations.of(context);
    try {
      await AchievementShareCanvasCapture.waitForImages(_repaintKey);
      final ok = await saveCardToGallery(repaintKey: _repaintKey);
      if (!mounted) return;
      if (ok) {
        showFToast(context: context, title: Text(l10n.shareSavedToGallery));
      }
    } catch (e, stack) {
      if (mounted) {
        showFToast(
          context: context,
          title: Text(l10n.shareSaveFailed(unexpectedErrorText(e, stack))),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final categoryLabel = achievementCategoryLabel(
      l10n,
      widget.data.category,
    );
    final previewWidth = (MediaQuery.sizeOf(context).width - 48).clamp(
      200.0,
      340.0,
    );
    final palette = AchievementSharePalette.of(Theme.of(context).brightness);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.achievementShareSheetTitle,
              style: theme.typography.body.lg.copyWith(fontWeight: .w600),
            ),
            const Gap(16),
            Center(
              child: SizedBox(
                width: previewWidth,
                height: previewWidth,
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: RepaintBoundary(
                    key: _repaintKey,
                    child: AchievementShareCardCanvas(
                      data: widget.data,
                      categoryLabel: categoryLabel,
                      palette: palette,
                    ),
                  ),
                ),
              ),
            ),
            const Gap(16),
            FButton(
              onPress: _busy ? null : _share,
              prefix: _busy ? const FCircularProgress() : null,
              child: Text(l10n.achievementShareAction),
            ),
            const Gap(8),
            FButton(
              variant: FButtonVariant.outline,
              onPress: _busy ? null : _saveGallery,
              child: Text(l10n.shareSave),
            ),
          ],
        ),
      ),
    );
  }
}