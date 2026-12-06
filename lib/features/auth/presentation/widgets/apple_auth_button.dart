import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// Tombol resmi Sign in with Apple (iOS only).
class AppleAuthButton extends StatelessWidget {
  const AppleAuthButton({
    super.key,
    required this.onPress,
    this.isLoading = false,
  });

  final VoidCallback? onPress;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final enabled = onPress != null && !isLoading;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      alignment: Alignment.center,
      children: [
        SignInWithAppleButton(
          onPressed: enabled ? onPress : null,
          style: isDark
              ? SignInWithAppleButtonStyle.white
              : SignInWithAppleButtonStyle.black,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          height: 44,
        ),
        if (isLoading)
          const Positioned.fill(
            child: ColoredBox(
              color: Color(0x66000000),
              child: Center(child: FCircularProgress(size: .sm)),
            ),
          ),
      ],
    );
  }
}