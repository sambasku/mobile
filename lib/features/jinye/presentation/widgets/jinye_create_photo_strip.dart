import 'dart:io';

import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/display_image_url.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/attachment_images_field.dart';
import '../../../../shared/widgets/cached_network_image_with_fallback.dart';

/// Thumbnail horizontal di atas dock: hapus / status upload.
class JinyeCreatePhotoStrip extends StatelessWidget {
  const JinyeCreatePhotoStrip({
    super.key,
    required this.images,
    required this.onRemove,
    this.enabled = true,
  });

  final List<AttachmentImageSlot> images;
  final ValueChanged<String> onRemove;
  final bool enabled;

  static const _size = 56.0;

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;

    return SizedBox(
      height: _size + 8,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        itemCount: images.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final slot = images[index];
          final networkUrl = slot.uploaded?.url;
          return SizedBox(
            width: _size,
            height: _size,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: slot.localPath.isNotEmpty
                        ? Image.file(
                            File(slot.localPath),
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => ColoredBox(
                              color: Colors.white.withValues(alpha: 0.12),
                              child: const Icon(
                                FLucideIcons.image,
                                color: Colors.white54,
                                size: 20,
                              ),
                            ),
                          )
                        : (networkUrl != null && networkUrl.isNotEmpty)
                        ? CachedNetworkImageWithFallback(
                            imageUrl:
                                displayImageUrl(networkUrl, width: 128) ??
                                networkUrl,
                            fallbackUrl: networkUrl,
                            fit: BoxFit.cover,
                          )
                        : ColoredBox(
                            color: Colors.white.withValues(alpha: 0.12),
                            child: const Icon(
                              FLucideIcons.image,
                              color: Colors.white54,
                              size: 20,
                            ),
                          ),
                  ),
                ),
                if (slot.uploading)
                  const Positioned.fill(
                    child: ColoredBox(
                      color: Color(0x88000000),
                      child: Center(
                        child: FCircularProgress(size: .sm),
                      ),
                    ),
                  ),
                if (slot.error)
                  Positioned.fill(
                    child: ColoredBox(
                      color: const Color(0x88B91C1C),
                      child: Icon(
                        FLucideIcons.circleAlert,
                        color: theme.colors.primaryForeground,
                        size: 18,
                      ),
                    ),
                  ),
                Positioned(
                  top: -6,
                  right: -6,
                  child: Semantics(
                    button: true,
                    label: l10n.jinyeCreatePhotoStripRemove,
                    child: GestureDetector(
                      onTap: enabled ? () => onRemove(slot.id) : null,
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: theme.colors.destructive,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          FLucideIcons.x,
                          size: 12,
                          color: theme.colors.primaryForeground,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
