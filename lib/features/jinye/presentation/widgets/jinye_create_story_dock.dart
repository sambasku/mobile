import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

/// Toolbar bawah ala circle: foto (dengan badge), warna latar, suara.
class JinyeCreateStoryDock extends StatelessWidget {
  const JinyeCreateStoryDock({
    super.key,
    required this.photoCount,
    required this.canvasColor,
    required this.audioSelected,
    required this.onPhotoTap,
    required this.onColorTap,
    required this.onAudioTap,
    required this.photoSemanticsLabel,
    required this.colorSemanticsLabel,
    required this.audioSemanticsLabel,
    this.onCaptionTap,
    this.captionSemanticsLabel,
    this.captionActive = false,
    this.onAskTap,
    this.askSemanticsLabel,
    this.askSelected = false,
    this.enabled = true,
  });

  final int photoCount;
  final Color canvasColor;
  final bool audioSelected;
  final VoidCallback? onPhotoTap;
  final VoidCallback? onColorTap;
  final VoidCallback? onAudioTap;
  final String photoSemanticsLabel;
  final String colorSemanticsLabel;
  final String audioSemanticsLabel;
  final VoidCallback? onCaptionTap;
  final String? captionSemanticsLabel;
  final bool captionActive;
  final VoidCallback? onAskTap;
  final String? askSemanticsLabel;
  final bool askSelected;
  final bool enabled;

  static const _size = 44.0;

  @override
  Widget build(BuildContext context) {
    final inactive = !enabled;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (onAskTap != null) ...[
            _DockIcon(
              size: _size,
              selected: askSelected,
              semanticsLabel: askSemanticsLabel ?? '',
              onTap: inactive ? null : onAskTap,
              child: const Icon(
                FLucideIcons.messageCircleQuestionMark,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
          ],
          _DockIcon(
            size: _size,
            selected: audioSelected,
            semanticsLabel: audioSemanticsLabel,
            onTap: inactive ? null : onAudioTap,
            child: const Icon(FLucideIcons.mic, size: 20),
          ),
          const SizedBox(width: 16),
          _DockIcon(
            size: _size,
            selected: photoCount > 0,
            semanticsLabel: photoSemanticsLabel,
            onTap: inactive ? null : onPhotoTap,
            badge: photoCount > 0 ? '$photoCount' : null,
            child: const Icon(FLucideIcons.image, size: 20),
          ),
          if (photoCount > 0 && onCaptionTap != null) ...[
            const SizedBox(width: 16),
            _DockIcon(
              size: _size,
              selected: captionActive,
              semanticsLabel: captionSemanticsLabel ?? '',
              onTap: inactive ? null : onCaptionTap,
              child: const Icon(FLucideIcons.type, size: 20),
            ),
          ],
          const SizedBox(width: 16),
          _CanvasColorDockButton(
            size: _size,
            color: canvasColor,
            semanticsLabel: colorSemanticsLabel,
            onTap: inactive ? null : onColorTap,
          ),
        ],
      ),
    );
  }
}

/// Swatch warna saja - tanpa kotak frosted supaya warna terbaca jelas.
class _CanvasColorDockButton extends StatelessWidget {
  const _CanvasColorDockButton({
    required this.size,
    required this.color,
    required this.semanticsLabel,
    this.onTap,
  });

  final double size;
  final Color color;
  final String semanticsLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final inactive = onTap == null;
    return Semantics(
      button: true,
      label: semanticsLabel,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: size,
          height: size,
          child: Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: inactive
                      ? theme.colors.border.withValues(alpha: 0.4)
                      : theme.colors.border,
                  width: 1.5,
                ),
              ),
              child: SizedBox(width: size - 16, height: size - 16),
            ),
          ),
        ),
      ),
    );
  }
}

class _DockIcon extends StatelessWidget {
  const _DockIcon({
    required this.size,
    required this.child,
    required this.semanticsLabel,
    this.onTap,
    this.selected = false,
    this.badge,
  });

  final double size;
  final Widget child;
  final String semanticsLabel;
  final VoidCallback? onTap;
  final bool selected;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final bg = selected ? colors.primary : colors.secondary;
    final border = selected ? colors.primary : colors.border;
    final iconColor = onTap == null
        ? colors.mutedForeground
        : (selected ? colors.primaryForeground : colors.foreground);

    return Semantics(
      button: true,
      label: semanticsLabel,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: border),
                ),
                child: SizedBox(
                  width: size,
                  height: size,
                  child: Center(
                    child: IconTheme(
                      data: IconThemeData(color: iconColor, size: 20),
                      child: child,
                    ),
                  ),
                ),
              ),
              if (badge != null)
                Positioned(
                  top: -4,
                  right: -4,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: selected ? colors.background : colors.primary,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: selected ? colors.border : colors.background,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      child: Text(
                        badge!,
                        style: context.theme.typography.body.xs3.copyWith(
                          color: selected
                              ? colors.foreground
                              : colors.primaryForeground,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
