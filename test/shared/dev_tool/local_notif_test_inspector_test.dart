import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/services/local_notifications.dart';
import 'package:sambasku_mobile/core/services/notification_service.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/shared/dev_tool/local_notif_test/local_notif_test_inspector.dart';
import 'package:sambasku_mobile/shared/dev_tool/local_notif_test/local_notif_test_log.dart';

const _badgeChannel = MethodChannel('app_badge_plus');
const _permissionChannel = MethodChannel(
  'flutter.baseflow.com/permissions/methods',
);

class _FakeLocalNotifications extends Fake implements LocalNotifications {
  bool allowed = true;
  Object? showError;
  final shown = <({Map<String, String?> payload, String? imageUrl})>[];
  final scheduled = <({Map<String, String?> payload, Duration delay})>[];
  final _active = <int>{};

  @override
  Future<bool> isAllowed() async => allowed;

  @override
  Future<Set<int>> activeIds() async => {..._active};

  @override
  Future<List<AndroidNotificationChannel>?> channels() async => const [
    AndroidNotificationChannel(
      LocalNotifications.channelId,
      'SambasKu',
      importance: Importance.high,
    ),
  ];

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
    required Map<String, String?> payload,
    String? imageUrl,
  }) async {
    if (showError case final error?) throw error;
    shown.add((payload: payload, imageUrl: imageUrl));
    _active.add(id);
  }

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required Map<String, String?> payload,
    required Duration delay,
  }) async => scheduled.add((payload: payload, delay: delay));
}

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  late _FakeLocalNotifications local;
  late List<int> badges;

  setUp(() {
    final original = NotificationService.localNotifications;
    local = _FakeLocalNotifications();
    NotificationService.localNotifications = local;
    addTearDown(() => NotificationService.localNotifications = original);
    badges = [];
    messenger.setMockMethodCallHandler(_badgeChannel, (call) async {
      if (call.method == 'isSupported') return false;
      badges.add((call.arguments as Map)['count'] as int);
      return null;
    });
    // 0 = PermissionStatus.denied.
    messenger.setMockMethodCallHandler(_permissionChannel, (_) async => 0);
    LocalNotifTestLog.clear();
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(_badgeChannel, null);
    messenger.setMockMethodCallHandler(_permissionChannel, null);
  });

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: FTheme(
          data: foruiPalettes[defaultPalette]!.light.touch,
          child: FToaster(
            child: Material(
              child: LocalNotifTestPage(loadToken: () async => 'token-uji'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  String lastLog() => LocalNotifTestLog.entries.value.first;

  testWidgets('status izin, channel, badge, dan token tampil', (tester) async {
    await open(tester);

    expect(find.text('Diizinkan'), findsOneWidget);
    expect(find.text('sambasku_notifications (importance 4)'), findsOneWidget);
    expect(find.text('Tidak didukung app_badge_plus'), findsOneWidget);
    expect(find.text('token-uji'), findsOneWidget);
  });

  testWidgets('banner teks dan gambar lewat NotificationService', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, 'Tampilkan teks');
    expect(local.shown.single.payload, {'type': 'dev_tool_test'});
    expect(local.shown.single.imageUrl, isNull);
    expect(lastLog(), contains('ada di tray OS'));

    await tap(tester, 'Isi WebP');
    await tap(tester, 'Tampilkan gambar');
    expect(local.shown.last.imageUrl, endsWith('.webp'));
  });

  testWidgets('izin ditolak: tidak ada banner, alasannya tercatat', (
    tester,
  ) async {
    local.allowed = false;
    await open(tester);
    expect(find.text('Belum diizinkan'), findsOneWidget);

    await tap(tester, 'Tampilkan teks');
    await tap(tester, '10 detik');
    expect(local.shown, isEmpty);
    expect(local.scheduled, isEmpty);
    expect(LocalNotifTestLog.entries.value, hasLength(2));
    expect(lastLog(), contains('izin belum ada'));
  });

  testWidgets('error dari plugin tercatat di log', (tester) async {
    local.showError = PlatformException(code: 'rusak');
    await open(tester);
    await tap(tester, 'Tampilkan teks');
    expect(find.textContaining('GAGAL'), findsWidgets);
    expect(lastLog(), contains('rusak'));
  });

  testWidgets('banner terjadwal memakai jeda yang dipilih', (tester) async {
    await open(tester);
    await tap(tester, '10 detik');
    expect(local.scheduled.single.delay, const Duration(seconds: 10));
    expect(local.scheduled.single.payload, {'type': 'dev_tool_test'});
  });

  testWidgets('badge_sync dibatasi 99 tanpa banner, reset jadi 0', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, 'Isi 120');
    await tap(tester, 'Kirim badge_sync');
    await tap(tester, 'Reset badge');
    expect(badges, [99, 0]);
    expect(local.shown, isEmpty);
  });

  testWidgets('tap yang tercatat sebelum halaman dibuka tetap terlihat', (
    tester,
  ) async {
    LocalNotifTestLog.add('Tap diterima: {type: word}');
    await open(tester);
    expect(find.textContaining('Tap diterima'), findsOneWidget);
  });
}
