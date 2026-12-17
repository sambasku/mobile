import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../auth/auth_router.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../baleho_router.dart';

/// Riwayat booking Baleho; tamu diarahkan login dulu.
void openBalehoHistory(BuildContext context, WidgetRef ref) {
  final authed = ref.read(authStatusProvider).value?.isAuth ?? false;
  if (!authed) {
    context.push(AuthRouter.login.path);
    return;
  }
  context.push(BalehoRouter.history.path);
}
