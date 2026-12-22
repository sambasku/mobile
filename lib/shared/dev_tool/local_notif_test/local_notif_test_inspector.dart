import 'dart:async';

import 'package:app_badge_plus/app_badge_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/services/app_icon_badge.dart';
import '../../../core/services/local_notifications.dart';
import '../../../core/services/notification_service.dart';
import '../../widgets/simple_list.dart';
import '../dev_tool_inspector.dart';
import '../dev_tool_list_section.dart';
import 'local_notif_test_log.dart';

/// Uji izin, banner, tap, dan badge lewat [NotificationService], jalur yang
/// sama dengan FCM foreground. Pengiriman FCM dari server tidak ikut teruji.
class LocalNotifTestInspector extends DevToolInspector {
  @override
  Color get color => const Color(0xFF0F766E);

  @override
  String get description => 'Uji banner, tap, dan badge notifikasi';

  @override
  IconData get icon => FLucideIcons.bellRing;

  @override
  String get name => 'Local Notif Test';

  @override
  Widget buildPage(BuildContext context) => const LocalNotifTestPage();
}

const _pngUrl = 'https://www.gstatic.com/webp/gallery3/1.png';
const _webpUrl = 'https://www.gstatic.com/webp/gallery/1.webp';

/// Tipe tanpa rute khusus, jadi tap membuka inbox notifikasi.
const _payload = {'type': 'dev_tool_test'};

const _scheduleDelays = [Duration(seconds: 10), Duration(seconds: 30)];
const _badgeCounts = [0, 5, 120];

/// iOS baru melaporkan banner sebagai terkirim sesaat setelah `show`.
const _deliveryChecks = 6;
const _deliveryCheckInterval = Duration(milliseconds: 500);

@visibleForTesting
class LocalNotifTestPage extends StatefulWidget {
  const LocalNotifTestPage({super.key, this.loadToken = _loadFcmToken});

  final Future<String?> Function() loadToken;

  @override
  State<LocalNotifTestPage> createState() => _LocalNotifTestPageState();
}

Future<String?> _loadFcmToken() {
  // getToken deprecated di firebase_messaging 17, sama seperti
  // DeviceRegistrationService.
  // ignore: deprecated_member_use
  return FirebaseMessaging.instance.getToken();
}

class _LocalNotifTestPageState extends State<LocalNotifTestPage> {
  final _imageUrl = TextEditingController(text: _pngUrl);
  final _badge = TextEditingController(text: '5');
  late final AppLifecycleListener _lifecycle;

  String _permission = '...';
  String _channel = '...';
  String _badgeSupport = '...';
  String _tokenStatus = '...';
  String? _token;
  bool _busy = false;

  LocalNotifications get _local => NotificationService.localNotifications;

  @override
  void initState() {
    super.initState();
    // Izin bisa berubah di Pengaturan OS.
    _lifecycle = AppLifecycleListener(onResume: _refreshStatus);
    _refreshStatus();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _imageUrl.dispose();
    _badge.dispose();
    super.dispose();
  }

  void _refreshStatus() {
    unawaited(_load(_readPermission, (v) => _permission = v));
    unawaited(_load(_readChannel, (v) => _channel = v));
    unawaited(_load(_readBadgeSupport, (v) => _badgeSupport = v));
    unawaited(_load(_readToken, (v) => _tokenStatus = v));
  }

  Future<void> _load(
    Future<String> Function() read,
    void Function(String value) assign,
  ) async {
    String value;
    try {
      value = await read();
    } catch (e) {
      value = 'Gagal dibaca: $e';
    }
    if (mounted) setState(() => assign(value));
  }

  Future<String> _readPermission() async =>
      switch (await NotificationService.currentAllowAction()) {
        NotificationAllowAction.alreadyAllowed => 'Diizinkan',
        NotificationAllowAction.request => 'Belum diizinkan',
        NotificationAllowAction.openSettings => 'Ditolak permanen',
      };

  Future<String> _readChannel() async {
    final channels = await _local.channels();
    if (channels == null) return 'Tidak dipakai di platform ini';
    if (channels.isEmpty) return 'Belum ada channel';
    return [
      for (final c in channels) '${c.id} (importance ${c.importance.value})',
    ].join('\n');
  }

  Future<String> _readBadgeSupport() async => await AppBadgePlus.isSupported()
      ? 'Didukung app_badge_plus'
      : 'Tidak didukung app_badge_plus';

  Future<String> _readToken() async {
    _token = await widget.loadToken();
    return _token ?? 'Belum ada token';
  }

  /// Log ada di paling bawah halaman, jadi hasilnya juga ditampilkan di toast.
  void _report(String message) {
    LocalNotifTestLog.add(message);
    if (mounted) showFToast(context: context, title: Text(message));
  }

  /// Jalankan aksi, catat hasil atau error-nya.
  Future<void> _run(String label, Future<String> Function() action) async {
    setState(() => _busy = true);
    try {
      _report('$label: ${await action()}');
    } catch (e, st) {
      debugPrint('Local Notif Test "$label" gagal: $e\n$st');
      _report('$label: GAGAL $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _requestPermission() => _run('Izin', () async {
    if (await NotificationService.currentAllowAction() ==
        NotificationAllowAction.openSettings) {
      return await openAppSettings()
          ? 'ditolak permanen, Pengaturan dibuka'
          : 'ditolak permanen, Pengaturan gagal dibuka';
    }
    await NotificationService.requestPermissions();
    _refreshStatus();
    return _readPermission();
  });

  Future<void> _openSettings() => _run(
    'Pengaturan',
    () async => await openAppSettings() ? 'dibuka' : 'gagal dibuka',
  );

  Future<void> _show(String label, {String? imageUrl}) => _run(label, () async {
    if (!await _local.isAllowed()) return 'tidak tampil, izin belum ada';
    final before = await _local.activeIds();
    await NotificationService.showForegroundNotification(
      RemoteMessage(
        notification: RemoteNotification(
          title: 'Local Notif Test',
          body: '$label. Tap untuk membuka inbox.',
        ),
        data: {..._payload, 'image_url': ?imageUrl},
      ),
    );
    for (var i = 0; i < _deliveryChecks; i++) {
      final added = (await _local.activeIds()).difference(before);
      if (added.isNotEmpty) return 'ada di tray OS, id ${added.first}';
      await Future<void>.delayed(_deliveryCheckInterval);
    }
    return 'terkirim ke OS, tapi tidak ditemukan di tray';
  });

  Future<void> _schedule(Duration delay) => _run(
    'Terjadwal ${delay.inSeconds} detik',
    () async {
      if (!await _local.isAllowed()) return 'tidak dijadwalkan, izin belum ada';
      await _local.schedule(
        id: DateTime.now().millisecondsSinceEpoch % 100000,
        title: 'Local Notif Test',
        body: 'Terjadwal ${delay.inSeconds} detik. Tap untuk membuka inbox.',
        payload: _payload,
        delay: delay,
      );
      return 'dijadwalkan, tutup app sekarang';
    },
  );

  int? get _badgeCount => int.tryParse(_badge.text.trim());

  Future<void> _sendBadgeSync() => _run('badge_sync', () async {
    final count = _badgeCount;
    if (count == null) return 'isi angka dulu';
    await NotificationService.showForegroundNotification(
      RemoteMessage(data: {'type': 'badge_sync', 'unread_count': '$count'}),
    );
    return 'diproses, badge diminta ${clampAppIconBadgeCount(count)}';
  });

  Future<void> _setBadge(int? count) => _run('Badge', () async {
    if (count == null) return 'isi angka dulu';
    await syncAppIconBadge(count);
    return 'diminta ${clampAppIconBadgeCount(count)}, cek ikon di layar utama';
  });

  void _copy(String text) {
    unawaited(Clipboard.setData(ClipboardData(text: text)));
    showFToast(context: context, title: const Text('Disalin'));
  }

  Widget _button(String label, VoidCallback onPress) => FButton(
    size: FButtonSizeVariant.sm,
    variant: FButtonVariant.outline,
    mainAxisSize: MainAxisSize.min,
    onPress: _busy ? null : onPress,
    child: Text(label),
  );

  Widget _hint(BuildContext context, String text) => Text(
    text,
    style: context.theme.typography.body.xs.copyWith(
      color: context.theme.colors.mutedForeground,
    ),
  );

  Widget _buttons(List<Widget> children) =>
      Wrap(spacing: 8, runSpacing: 8, children: children);

  @override
  Widget build(BuildContext context) {
    final token = _token;
    // Tanpa horizontal - childPad FScaffold DevTool sudah pad.
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        devToolListSection(
          context,
          label: 'Status',
          children: [
            SimpleListRow(
              title: 'Izin OS (${defaultTargetPlatform.name})',
              subtitle: Text(_permission),
            ),
            SimpleListRow(title: 'Channel Android', subtitle: Text(_channel)),
            SimpleListRow(
              title: 'Badge launcher',
              subtitle: Text(_badgeSupport),
            ),
            SimpleListRow(
              title: 'Token FCM',
              subtitle: Text(
                _tokenStatus,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: token == null
                  ? null
                  : FButton.icon(
                      onPress: () => _copy(token),
                      child: const Icon(FLucideIcons.copy),
                    ),
            ),
          ],
        ),
        const Gap(8),
        _buttons([
          _button('Minta izin', _requestPermission),
          _button('Buka Pengaturan', _openSettings),
          _button('Muat ulang status', _refreshStatus),
        ]),
        const Gap(20),
        devToolListSection(
          context,
          label: 'Banner sekarang',
          children: [
            FTextField(
              control: FTextFieldControl.managed(controller: _imageUrl),
              label: const Text('URL gambar'),
              keyboardType: TextInputType.url,
            ),
          ],
        ),
        const Gap(8),
        _buttons([
          _button('Isi PNG', () => _imageUrl.text = _pngUrl),
          _button('Isi WebP', () => _imageUrl.text = _webpUrl),
        ]),
        const Gap(8),
        _buttons([
          _button('Tampilkan teks', () => _show('Banner teks')),
          _button(
            'Tampilkan gambar',
            () => _show('Banner gambar', imageUrl: _imageUrl.text.trim()),
          ),
        ]),
        const Gap(4),
        _hint(
          context,
          'Kalau banner gambar tampil tanpa gambar, unduhan atau konversinya '
          'gagal. Tap satu banner, bukan grupnya: tap grup di Android hanya '
          'membuka app.',
        ),
        const Gap(20),
        devToolListSection(
          context,
          label: 'Banner terjadwal',
          children: [
            _hint(
              context,
              'Pilih jeda, lalu tutup app. Tap banner harus membuka inbox. '
              'Android bisa telat, 30 detik bisa jadi hampir 1 menit. Di '
              'sebagian HP, menutup app dari recent ikut membatalkan '
              'jadwalnya. iPhone fisik tidak bisa membuka build debug dari '
              'kondisi mati.',
            ),
          ],
        ),
        const Gap(8),
        _buttons([
          for (final delay in _scheduleDelays)
            _button('${delay.inSeconds} detik', () => _schedule(delay)),
        ]),
        const Gap(20),
        devToolListSection(
          context,
          label: 'Badge',
          children: [
            FTextField(
              control: FTextFieldControl.managed(controller: _badge),
              label: const Text('unread_count'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        const Gap(8),
        _buttons([
          for (final count in _badgeCounts)
            _button('Isi $count', () => _badge.text = '$count'),
        ]),
        const Gap(8),
        _buttons([
          _button('Kirim badge_sync', _sendBadgeSync),
          _button('Set badge saja', () => _setBadge(_badgeCount)),
          _button('Reset badge', () => _setBadge(0)),
        ]),
        const Gap(4),
        _hint(
          context,
          'badge_sync juga memuat ulang unread, jadi angkanya bisa langsung '
          'ditimpa jumlah asli. Untuk cek dukungan launcher pakai "Set badge '
          'saja", lalu lihat layar utama. Maksimal $kAppIconBadgeMax.',
        ),
        const Gap(20),
        ValueListenableBuilder(
          valueListenable: LocalNotifTestLog.entries,
          builder: (context, entries, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              devToolListSection(
                context,
                label: 'Log (kosong lagi saat app mati)',
                children: [
                  if (entries.isEmpty)
                    _hint(context, 'Belum ada aksi')
                  else
                    for (final entry in entries)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Text(
                          entry,
                          style: context.theme.typography.body.xs,
                        ),
                      ),
                ],
              ),
              if (entries.isNotEmpty) ...[
                const Gap(8),
                _buttons([
                  _button('Salin log', () => _copy(entries.join('\n'))),
                  _button('Hapus log', LocalNotifTestLog.clear),
                ]),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
