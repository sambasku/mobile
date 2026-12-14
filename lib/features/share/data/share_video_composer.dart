import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

class ShareVideoComposer {
  ShareVideoComposer._();

  @visibleForTesting
  static const channelName = 'sambasku/share_video';

  static const _channel = MethodChannel(channelName);

  /// Argumen MethodChannel `saveToGallery` (kontrak #471).
  @visibleForTesting
  static Map<String, String> saveToGalleryArgs(String path) => {'path': path};

  static Future<String> compose({
    required String videoPath,
    required String overlayPngPath,
    int maxSeconds = 15,
  }) async {
    final dir = await getTemporaryDirectory();
    final outPath =
        '${dir.path}/sambasku-share-${DateTime.now().millisecondsSinceEpoch}.mp4';
    final result = await _channel.invokeMethod<String>('compose', {
      'videoPath': videoPath,
      'overlayPngPath': overlayPngPath,
      'outputPath': outPath,
      'maxSeconds': maxSeconds,
    });
    if (result == null || result.isEmpty) {
      throw StateError('Gagal compose video');
    }
    return result;
  }

  /// Simpan MP4 ke galeri dengan tanggal = waktu generate (issue #471).
  ///
  /// Native set `DATE_TAKEN` / `creationDate` ke sekarang - jangan pakai
  /// `Gal.putVideo` yang mewarisi metadata stok (~2020).
  static Future<void> saveToGallery(String path) async {
    await _channel.invokeMethod<void>('saveToGallery', saveToGalleryArgs(path));
  }
}
