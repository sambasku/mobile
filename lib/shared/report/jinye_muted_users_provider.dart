import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/providers/auth_status_providers.dart';
import 'jinye_mute_api.dart';

/// Set ID author Jinye yang di-mute viewer (backup UI).
final jinyeMutedUserIdsProvider = FutureProvider<Set<String>>((ref) async {
  final auth = await ref.watch(authStatusProvider.future);
  if (!auth.isAuth) return const {};
  try {
    final page = await ref.watch(jinyeMuteApiProvider).list(limit: 50);
    return {for (final u in page.items) u.userId};
  } on JinyeMuteFailure {
    return const {};
  }
});

/// Daftar penuh untuk halaman Pengaturan.
final jinyeMutedUsersListProvider =
    FutureProvider.autoDispose<List<MutedJinyeUser>>((ref) async {
  final auth = await ref.watch(authStatusProvider.future);
  if (!auth.isAuth) return const [];
  final page = await ref.watch(jinyeMuteApiProvider).list(limit: 50);
  return page.items;
});
