import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:forui/forui.dart';

import 'social_icon_button.dart';

export 'social_icon_button.dart' show GoogleAuthDivider;

/// Tombol Google (Forui, bar penuh). Login dan register memakai widget yang sama.
class GoogleAuthButton extends StatelessWidget {
  const GoogleAuthButton({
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
    return FButton(
      onPress: isLoading ? null : onPress,
      prefix: isLoading
          ? const FCircularProgress()
          : SvgPicture.asset(
              SocialIconButton.googleAsset,
              width: 18,
              height: 18,
            ),
      child: Text(label),
    );
  }
}