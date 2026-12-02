import 'package:flutter/widgets.dart';

/// Siapa yang sedang membuka app. Kosong = tidak ada yang online,
/// atau klien Supabase tidak tersambung.
class OnlinePresenceSnapshot {
  const OnlinePresenceSnapshot({
    this.userIds = const {},
    this.usernames = const {},
  });

  final Set<String> userIds;

  /// Username sudah di-lowercase.
  final Set<String> usernames;

  /// True bila [userId] atau [username] ada di snapshot dan bukan akun sendiri.
  bool isOtherOnline({
    String? userId,
    String? username,
    String? selfUserId,
    String? selfUsername,
  }) {
    final id = userId?.trim() ?? '';
    final handle = username?.trim().toLowerCase() ?? '';
    if (id.isEmpty && handle.isEmpty) return false;
    final mineId = selfUserId?.trim() ?? '';
    final mineHandle = selfUsername?.trim().toLowerCase() ?? '';
    if (id.isNotEmpty && mineId.isNotEmpty && id == mineId) return false;
    if (handle.isNotEmpty && mineHandle.isNotEmpty && handle == mineHandle) {
      return false;
    }
    if (id.isNotEmpty && userIds.contains(id)) return true;
    if (handle.isNotEmpty && usernames.contains(handle)) return true;
    return false;
  }

  @override
  bool operator ==(Object other) {
    if (other is! OnlinePresenceSnapshot) return false;
    if (userIds.length != other.userIds.length) return false;
    if (usernames.length != other.usernames.length) return false;
    for (final id in userIds) {
      if (!other.userIds.contains(id)) return false;
    }
    for (final name in usernames) {
      if (!other.usernames.contains(name)) return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final ids = userIds.toList()..sort();
    final names = usernames.toList()..sort();
    return Object.hash(Object.hashAll(ids), Object.hashAll(names));
  }
}

/// Payload `track` dari channel `app-online`.
OnlinePresenceSnapshot snapshotFromPayloads(
  Iterable<Map<String, dynamic>> payloads,
) {
  final ids = <String>{};
  final names = <String>{};
  for (final payload in payloads) {
    final id = payload['user_id']?.toString().trim() ?? '';
    final name = payload['username']?.toString().trim().toLowerCase() ?? '';
    if (id.isNotEmpty) ids.add(id);
    if (name.isNotEmpty) names.add(name);
  }
  return OnlinePresenceSnapshot(userIds: ids, usernames: names);
}

enum OnlinePresenceSignal { track, untrack, ignore }

/// `inactive` tidak mengubah presence. Shade dan control center tidak
/// boleh membuat dot berkedip.
OnlinePresenceSignal presenceSignalFor(AppLifecycleState state) {
  switch (state) {
    case AppLifecycleState.resumed:
      return OnlinePresenceSignal.track;
    case AppLifecycleState.paused:
    case AppLifecycleState.hidden:
    case AppLifecycleState.detached:
      return OnlinePresenceSignal.untrack;
    case AppLifecycleState.inactive:
      return OnlinePresenceSignal.ignore;
  }
}
