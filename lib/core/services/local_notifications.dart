import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:path_provider/path_provider.dart';
import 'package:timezone/timezone.dart' show TZDateTime, UTC;

/// Adapter tipis di atas `flutter_local_notifications`: channel, izin, banner
/// foreground, dan tap banner. Notifikasi background/terminated ditampilkan
/// oleh FCM, bukan lewat sini.
class LocalNotifications {
  LocalNotifications({
    FlutterLocalNotificationsPlugin? plugin,
    Dio? dio,
    Future<Directory> Function()? tempDirectory,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
       _dio = dio ?? Dio(),
       _tempDirectory = tempDirectory ?? getTemporaryDirectory;

  /// Jangan diubah: setelan notifikasi user dan
  /// `default_notification_channel_id` di AndroidManifest terikat ke ID ini.
  static const channelId = 'sambasku_notifications';
  static const _channelName = 'SambasKu';
  static const _channelDescription = 'Notifikasi dari SambasKu';

  /// Sama dengan `default_notification_icon` FCM di AndroidManifest.
  /// Silhouette putih maskot logo v2; status bar Android hanya memakai alpha.
  static const _androidIcon = 'ic_notification';

  /// Logo v2 berwarna. Plugin hanya resolve resource `drawable`, bukan mipmap.
  static const _androidLargeIcon = 'ic_notification_large';
  static const _accentColor = ui.Color(0xFFF5C435);
  static const _ledColor = ui.Color(0xFFFFFFFF);

  static const _imageTimeout = Duration(seconds: 5);

  /// Batas lampiran gambar iOS 10 MB. RGBA 1280 x 1280 = 6,5 MB, jadi PNG
  /// hasil encode selalu di bawah batas itu.
  static const _imageMaxSide = 1280;

  final FlutterLocalNotificationsPlugin _plugin;
  final Dio _dio;
  final Future<Directory> Function() _tempDirectory;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  /// Init plugin dan channel tanpa meminta izin OS.
  Future<void> init({
    required void Function(Map<String, String?> payload) onTap,
  }) async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(_androidIcon),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) =>
          onTap(decodePayload(response.payload)),
    );
    await _android?.createNotificationChannel(
      const AndroidNotificationChannel(
        channelId,
        _channelName,
        description: _channelDescription,
        importance: Importance.high,
        playSound: true,
        showBadge: true,
        enableLights: true,
        ledColor: _ledColor,
      ),
    );
  }

  /// Payload banner yang membuka app dari kondisi mati. Null jika app dibuka
  /// dengan cara lain.
  Future<Map<String, String?>?> launchPayload() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    return decodePayload(details.notificationResponse?.payload);
  }

  Future<bool> isAllowed() async {
    final android = _android;
    if (android != null) {
      return await android.areNotificationsEnabled() ?? false;
    }
    final permissions = await _ios?.checkPermissions();
    return permissions?.isEnabled ?? false;
  }

  /// Tampilkan banner. Gambar yang gagal dimuat tidak menggagalkan banner:
  /// versi teks tetap tampil.
  Future<void> show({
    required int id,
    required String title,
    required String body,
    required Map<String, String?> payload,
    String? imageUrl,
  }) async {
    final image = imageUrl == null || imageUrl.isEmpty
        ? null
        : await _downloadImage(imageUrl, id);
    final encodedPayload = jsonEncode(payload);
    try {
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: _details(id, title, body, image?.path),
        payload: encodedPayload,
      );
    } catch (e, st) {
      if (image == null) rethrow;
      debugPrint('Banner bergambar gagal, pakai teks: $e\n$st');
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: _details(id, title, body, null),
        payload: encodedPayload,
      );
    } finally {
      await _deleteQuietly(image);
    }
  }

  /// Jadwalkan banner teks lewat OS, jadi tetap tampil walau app sudah mati.
  /// Hanya untuk dev tool: receiver Android-nya cuma ada di manifest debug.
  /// Alarm inexact dipakai supaya tidak perlu izin exact alarm.
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required Map<String, String?> payload,
    required Duration delay,
  }) => _plugin.zonedSchedule(
    id: id,
    title: title,
    body: body,
    scheduledDate: TZDateTime.now(UTC).add(delay),
    notificationDetails: _details(id, title, body, null),
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    payload: jsonEncode(payload),
  );

  /// ID banner yang sedang ada di tray menurut OS.
  Future<Set<int>> activeIds() async {
    final active = await _plugin.getActiveNotifications();
    return {for (final n in active) ?n.id};
  }

  /// Channel yang terdaftar di Android. Null di platform tanpa channel.
  Future<List<AndroidNotificationChannel>?> channels() async =>
      _android?.getNotificationChannels();

  NotificationDetails _details(
    int id,
    String title,
    String body,
    String? imagePath,
  ) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        _channelName,
        channelDescription: _channelDescription,
        // Tanpa grup sendiri, Android 16 mengelompokkan notif otomatis dan
        // membisukan notif ke-2 dst, jadi bannernya tidak muncul selama masih
        // ada notif SambasKu di tray.
        groupKey: 'sambasku_$id',
        importance: Importance.high,
        priority: Priority.high,
        color: _accentColor,
        largeIcon: const DrawableResourceAndroidBitmap(_androidLargeIcon),
        ticker: body.isEmpty ? title : body,
        visibility: NotificationVisibility.private,
        enableLights: true,
        ledColor: _ledColor,
        ledOnMs: 300,
        ledOffMs: 700,
        styleInformation: imagePath == null
            ? null
            : BigPictureStyleInformation(
                FilePathAndroidBitmap(imagePath),
                contentTitle: title,
                summaryText: body,
              ),
      ),
      iOS: DarwinNotificationDetails(
        attachments: imagePath == null
            ? null
            : [DarwinNotificationAttachment(imagePath)],
      ),
    );
  }

  /// Unduh lalu encode ulang ke PNG. iOS menolak WebP sebagai lampiran, dan
  /// lampiran yang ditolak membuat plugin mendaftarkan konten nil (crash),
  /// jadi hanya gambar yang lolos decode yang boleh sampai ke native.
  Future<File?> _downloadImage(String url, int id) async {
    final cancelToken = CancelToken();
    try {
      final response = await _dio
          .get<List<int>>(
            url,
            options: Options(responseType: ResponseType.bytes),
            cancelToken: cancelToken,
          )
          .timeout(_imageTimeout);
      final png = await _toPng(Uint8List.fromList(response.data!));
      final directory = await _tempDirectory();
      final file = File('${directory.path}/notification_$id.png');
      return await file.writeAsBytes(png, flush: true);
    } catch (e) {
      cancelToken.cancel();
      debugPrint('Gambar notifikasi gagal dimuat: $e');
      return null;
    }
  }

  static Future<Uint8List> _toPng(Uint8List bytes) async {
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final codec = await ui.instantiateImageCodecWithSize(
      buffer,
      getTargetSize: (width, height) {
        final scale = math.min(1.0, _imageMaxSide / math.max(width, height));
        return ui.TargetImageSize(
          width: math.max(1, (width * scale).round()),
          height: math.max(1, (height * scale).round()),
        );
      },
    );
    try {
      final image = (await codec.getNextFrame()).image;
      try {
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        return data!.buffer.asUint8List();
      } finally {
        image.dispose();
      }
    } finally {
      codec.dispose();
    }
  }

  static Future<void> _deleteQuietly(File? file) async {
    if (file == null) return;
    try {
      // iOS memindahkan lampiran ke penyimpanannya sendiri.
      if (await file.exists()) await file.delete();
    } catch (e) {
      debugPrint('Hapus gambar notifikasi gagal: $e');
    }
  }

  @visibleForTesting
  static Map<String, String?> decodePayload(String? payload) {
    if (payload == null || payload.isEmpty) return const {};
    try {
      final decoded = jsonDecode(payload);
      if (decoded is! Map) return const {};
      return decoded.map((k, v) => MapEntry(k.toString(), v?.toString()));
    } on FormatException catch (e) {
      debugPrint('Payload notifikasi tidak valid: $e');
      return const {};
    }
  }
}
