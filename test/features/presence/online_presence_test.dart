import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/presence/domain/online_presence.dart';

void main() {
  test('payload kosong tidak menandai siapa pun', () {
    final snap = snapshotFromPayloads(const [
      {'name': 'Budi'},
      {'user_id': '  ', 'username': ''},
    ]);
    expect(snap.userIds, isEmpty);
    expect(snap.usernames, isEmpty);
  });

  test('user id dan username dikumpulkan, username di-lowercase', () {
    final snap = snapshotFromPayloads(const [
      {'user_id': 'u1', 'username': 'Budi'},
      {'user_id': 'u2', 'username': 'Siti'},
    ]);
    expect(snap.userIds, {'u1', 'u2'});
    expect(snap.usernames, {'budi', 'siti'});
  });

  test('orang lain online lewat id atau username', () {
    const snap = OnlinePresenceSnapshot(userIds: {'u1'}, usernames: {'budi'});
    expect(snap.isOtherOnline(userId: 'u1', selfUserId: 'me'), isTrue);
    expect(snap.isOtherOnline(username: 'Budi', selfUsername: 'saya'), isTrue);
    expect(snap.isOtherOnline(username: 'ani'), isFalse);
    expect(snap.isOtherOnline(), isFalse);
  });

  test('akun sendiri tidak dapat titik', () {
    const snap = OnlinePresenceSnapshot(userIds: {'me'}, usernames: {'saya'});
    expect(
      snap.isOtherOnline(userId: 'me', selfUserId: 'me', username: 'saya'),
      isFalse,
    );
    expect(snap.isOtherOnline(username: 'Saya', selfUsername: 'saya'), isFalse);
  });

  test('inactive tidak mengubah presence', () {
    expect(
      presenceSignalFor(AppLifecycleState.resumed),
      OnlinePresenceSignal.track,
    );
    expect(
      presenceSignalFor(AppLifecycleState.inactive),
      OnlinePresenceSignal.ignore,
    );
    expect(
      presenceSignalFor(AppLifecycleState.paused),
      OnlinePresenceSignal.untrack,
    );
    expect(
      presenceSignalFor(AppLifecycleState.hidden),
      OnlinePresenceSignal.untrack,
    );
    expect(
      presenceSignalFor(AppLifecycleState.detached),
      OnlinePresenceSignal.untrack,
    );
  });
}
