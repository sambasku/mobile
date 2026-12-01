import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';

/// Konstanta aset SVG provider sosial (login + linked accounts).
class SocialIconButton {
  SocialIconButton._();

  static const googleAsset = 'assets/svg/google-icon.svg';
  static const githubAsset = 'assets/svg/github-icon.svg';
}

class GoogleAuthDivider extends StatelessWidget {
  const GoogleAuthDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final muted = theme.colors.mutedForeground.withValues(alpha: 0.25);
    return Row(
      children: [
        Expanded(child: Container(height: 1, color: muted)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'atau',
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
        ),
        Expanded(child: Container(height: 1, color: muted)),
      ],
    );
  }
}