import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/display_image_url.dart';
import '../../../../shared/widgets/cached_network_image_with_fallback.dart';
import 'karya_media_frame.dart';

/// Thumb daftar karya: cover sebagai background + icon type di atas (stack).
///
/// Tanpa [coverUrl]: hanya icon di atas warna frame (seperti sebelum ada cover).
class KaryaCoverThumb extends StatelessWidget {
  const KaryaCoverThumb({
    super.key,
    required this.coverUrl,
    required this.width,
    required this.height,
    required this.icon,
    required this.iconSize,
    this.borderRadius = 8,
  });

  final String? coverUrl;
  final double width;
  final double height;
  final IconData icon;
  final double iconSize;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final url = (coverUrl ?? '').trim();
    final hasCover = url.isNotEmpty;
    final iconWidget = Icon(
      icon,
      size: iconSize,
      color: theme.colors.primary,
    );

    return KaryaMediaFrame(
      width: width,
      height: height,
      borderRadius: borderRadius,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (hasCover)
            CachedNetworkImageWithFallback(
              imageUrl: displayImageUrl(url, width: 96) ?? url,
              fallbackUrl: url,
              fit: BoxFit.cover,
              fallback: const SizedBox.shrink(),
            ),
          if (hasCover)
            const ColoredBox(color: Color(0x33000000)),
          Center(child: iconWidget),
        ],
      ),
    );
  }
}
