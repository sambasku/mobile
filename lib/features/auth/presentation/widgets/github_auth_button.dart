import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:forui/forui.dart';

import 'social_icon_button.dart';

/// Tombol GitHub (Forui, bar penuh). Aset SVG hitam - warna ikut
/// [colors.foreground] supaya kontras di light (outline/primary) dan dark.
class GithubAuthButton extends StatelessWidget {
  const GithubAuthButton({
    super.key,
    required this.label,
    required this.onPress,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPress;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final foreground = context.theme.colors.foreground;
    return FButton(
      variant: FButtonVariant.outline,
      onPress: isLoading ? null : onPress,
      prefix: isLoading
          ? const FCircularProgress()
          : SvgPicture.asset(
              SocialIconButton.githubAsset,
              width: 18,
              height: 18,
              colorFilter: ColorFilter.mode(foreground, BlendMode.srcIn),
            ),
      child: Text(label),
    );
  }
}