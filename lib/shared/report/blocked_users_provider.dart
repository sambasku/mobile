import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/providers/auth_status_providers.dart';
import 'user_block_api.dart';

/// Set ID pengguna yang diblokir viewer (untuk filter client).
/// Kosong bila tamu / gagal muat.
final blockedUserIdsProvider = FutureProvider<Set<String>>((ref) async {
  final auth = await ref.watch(authStatusProvider.future);
  if (!auth.isAuth) return const {};
  try {
    final page = await ref.watch(userBlockApiProvider).list(limit: 50);
    return {for (final u in page.items) u.userId};
  } on UserBlockFailure {
    return const {};
  }
});

/// Daftar penuh untuk halaman Pengaturan (halaman pertama; load-more lokal).
final blockedUsersListProvider =
    FutureProvider.autoDispose<List<BlockedUser>>((ref) async {
  final auth = await ref.watch(authStatusProvider.future);
  if (!auth.isAuth) return const [];
  final page = await ref.watch(userBlockApiProvider).list(limit: 50);
  return page.items;
});
