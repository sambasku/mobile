import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:sambasku_ui/sambasku_ui.dart';

import '../../l10n/app_localizations.dart';

/// Halaman yang butuh akun: ajakan masuk + tombol ke `/login`.
class LoginRequiredView extends StatelessWidget {
  const LoginRequiredView({super.key, required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) => AppStateView(
    icon: icon,
    title: title,
    actionLabel: AppLocalizations.of(context).commonLoginRequiredShort,
    onAction: () => context.push('/login'),
  );
}

/// Gagal memuat data halaman, dengan tombol "Coba lagi".
///
/// [scrollable] untuk badan halaman penuh: layar juga bisa ditarik ke bawah
/// untuk memuat ulang.
class LoadErrorView extends StatelessWidget {
  const LoadErrorView({
    super.key,
    required this.title,
    required this.onRetry,
    this.message,
    this.scrollable = false,
  });

  final String title;
  final String? message;
  final VoidCallback onRetry;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final retry = AppLocalizations.of(context).commonRetry;
    if (scrollable) {
      return AppStateView.scrollable(
        icon: FLucideIcons.circleAlert,
        title: title,
        message: message,
        actionLabel: retry,
        onAction: onRetry,
        onRefresh: () async => onRetry(),
      );
    }
    return AppStateView(
      icon: FLucideIcons.circleAlert,
      title: title,
      message: message,
      actionLabel: retry,
      onAction: onRetry,
    );
  }
}
