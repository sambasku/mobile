import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import 'file_persist_helper.dart';
import 'compress_image_for_upload.dart';
import 'permission_helper.dart';
import 'photo_pick_constants.dart';
import '../widgets/image_crop_page.dart';
import '../../../l10n/app_localizations.dart';

enum PhotoPickSource { camera, gallery, file, mediaExplorer }

/// Shows the "Pilih Sumber" bottom sheet.
void showImageSheetDrawer(
  BuildContext context, {
  ImagePicker? picker,
  Function(XFile image)? onImagePicked,
  Function(XFile image)? onCameraCaptured,
  Function(File image)? onFilePicked,
  Function(File image)? onPicked,
  Function(File image, PhotoPickSource source)? onPickedWithSource,

  /// Setelah crop: (cropped, original). Kalau non-null, dipakai menggantikan
  /// [onPicked]/[onPickedWithSource] untuk hasil crop (supaya dual cover bisa
  /// unggah keduanya). Lewati crop / cropEnabled=false tetap lewat onPicked.
  void Function(File cropped, File original)? onPickedWithOriginal,
  Function()? onRemoved,

  /// Dipanggil setelah sheet ditutup - buka Media Explorer (stock).
  VoidCallback? onMediaExplorer,
  bool cameraPicker = true,
  bool galleryPicker = true,
  bool filePicker = true,
  bool mediaExplorerPicker = false,
  bool requireGpsForCamera = false,
  // Resize picker + post-pick WebP (mobile-base-stack §9.2).
  double maxWidth = kPhotoPickMaxWidth,
  double maxHeight = kPhotoPickMaxHeight,
  int imageQuality = kPhotoPickQuality,

  /// Tampilkan ImageCropPage setelah pick (default true).
  /// Setel false untuk share_sheet atau konteks tanpa crop.
  bool cropEnabled = true,

  /// Kunci rasio crop (mis. logo 1:1). Null = user pilih Bebas/1:1/….
  CropAspectRatio? lockedAspectRatio,

  /// Batas pilih galeri multi. Null / ≤1 = [pickImage] tunggal (lama).
  /// >1 = [pickMultiImage] dengan limit ini. Crop hanya bila hasil 1 file.
  int? maxPickCount,

  /// Hasil batch galeri (>1 file, tanpa crop). Null = loop [onPicked] per file.
  void Function(List<File> files)? onPickedMany,
}) {
  final imagePicker = picker ?? ImagePicker();
  var picking = false;

  Future<void> runSingleFlight(Future<void> Function() action) async {
    if (picking) return;
    picking = true;
    try {
      await action();
    } finally {
      picking = false;
    }
  }

  // Picker memanggil onSuccess lalu pop(sheetContext) secara sinkron; crop
  // dijadwalkan sesudahnya supaya pop itu tidak menutup halaman crop.
  // Batal crop → pick dibuang; Lewati → foto asli.
  void deliver(File file, void Function(File file) emit) {
    if (!cropEnabled) return emit(file);
    Future<void>.delayed(Duration.zero, () async {
      if (!context.mounted) return;
      final cropped = await cropImage(
        context,
        file.path,
        lockedAspectRatio: lockedAspectRatio,
      );
      // null = batal (back). Lewati / simpan → File non-null.
      // Salin ke path unik supaya upload tidak membaca berkas sumber
      // yang bisa tertimpa (#283 preview pra-crop).
      if (cropped == null) return;
      final persisted = await copyToUniqueTempPath(cropped);
      final pair = onPickedWithOriginal;
      if (pair != null) {
        final originalPersisted = await copyToUniqueTempPath(file);
        pair(persisted, originalPersisted);
        return;
      }
      emit(persisted);
    });
  }

  void emitGalleryFile(File file) {
    onImagePicked?.call(XFile(file.path));
    onPickedWithSource?.call(file, PhotoPickSource.gallery);
    onPicked?.call(file);
  }

  void deliverGalleryBatch(List<File> files) {
    if (files.isEmpty) return;
    if (files.length == 1) {
      deliver(files.first, emitGalleryFile);
      return;
    }
    // Batch multi: tanpa crop.
    final many = onPickedMany;
    if (many != null) {
      many(files);
      return;
    }
    for (final file in files) {
      emitGalleryFile(file);
    }
  }

  final galleryMultiLimit = maxPickCount;

  // Issue mobile#385: pop sheet dulu (pola Media Explorer), lalu buka picker
  // dengan parent [context]. FunTouch/Vivo sering dispose sheetContext saat
  // system picker terbuka; kalau pick masih diikat ke sheet, hasil hilang.
  Future<void> runAfterSheetClosed(
    BuildContext sheetCtx,
    Future<void> Function() action,
  ) async {
    Navigator.of(sheetCtx).pop();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!context.mounted) return;
    await action();
  }

  showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sc) {
      // ponytail: Forui root sering tanpa Material; InkWell/IconButton butuhnya.
      return Material(
        color: Theme.of(sc).colorScheme.surface,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Pilih Sumber',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(sc).pop(),
                      icon: const Icon(Icons.close, size: 20),
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                // GridView di bottom sheet memicu assert semantics
                // ("Invisible SemanticsNodes…"); pakai Wrap 4 kolom.
                LayoutBuilder(
                  builder: (layoutContext, constraints) {
                    const gap = 8.0;
                    const columns = 4;
                    final cellWidth =
                        (constraints.maxWidth - gap * (columns - 1)) / columns;
                    final buttons = <Widget>[
                      if (cameraPicker)
                        _SourceButton(
                          icon: Icons.camera_alt_outlined,
                          label: AppLocalizations.of(
                            layoutContext,
                          ).imageSheetCamera,
                          onTap: () => runSingleFlight(
                            () => runAfterSheetClosed(
                              sc,
                              () => openCamera(
                                context,
                                imagePicker,
                                (xfile) => deliver(File(xfile.path), (file) {
                                  onCameraCaptured?.call(XFile(file.path));
                                  onPickedWithSource?.call(
                                    file,
                                    PhotoPickSource.camera,
                                  );
                                  onPicked?.call(file);
                                }),
                                maxWidth: maxWidth,
                                maxHeight: maxHeight,
                                imageQuality: imageQuality,
                                closeHostOnSuccess: false,
                              ),
                            ),
                          ),
                        ),
                      if (galleryPicker)
                        _SourceButton(
                          icon: Icons.photo_outlined,
                          label: AppLocalizations.of(
                            layoutContext,
                          ).imageSheetGallery,
                          onTap: () => runSingleFlight(
                            () => runAfterSheetClosed(
                              sc,
                              () async {
                                if (galleryMultiLimit != null &&
                                    galleryMultiLimit > 1) {
                                  await pickImagesFromGallery(
                                    context,
                                    imagePicker,
                                    deliverGalleryBatch,
                                    maxWidth: maxWidth,
                                    maxHeight: maxHeight,
                                    imageQuality: imageQuality,
                                    limit: galleryMultiLimit,
                                    closeHostOnSuccess: false,
                                  );
                                  return;
                                }
                                await pickImageFromGallery(
                                  context,
                                  imagePicker,
                                  (xfile) =>
                                      deliver(File(xfile.path), emitGalleryFile),
                                  maxWidth: maxWidth,
                                  maxHeight: maxHeight,
                                  imageQuality: imageQuality,
                                  closeHostOnSuccess: false,
                                );
                              },
                            ),
                          ),
                        ),
                      if (filePicker)
                        _SourceButton(
                          icon: Icons.insert_drive_file_outlined,
                          label: AppLocalizations.of(
                            layoutContext,
                          ).imageSheetFile,
                          onTap: () => runSingleFlight(
                            () => runAfterSheetClosed(
                              sc,
                              () => pickImageFromFile(
                                context,
                                (picked) => deliver(picked, (file) {
                                  onFilePicked?.call(file);
                                  onPickedWithSource?.call(
                                    file,
                                    PhotoPickSource.file,
                                  );
                                  onPicked?.call(file);
                                }),
                                closeHostOnSuccess: false,
                              ),
                            ),
                          ),
                        ),
                      if (mediaExplorerPicker && onMediaExplorer != null)
                        _SourceButton(
                          icon: Icons.travel_explore_outlined,
                          label: AppLocalizations.of(
                            layoutContext,
                          ).imageSheetExplorer,
                          onTap: () {
                            // Pop dulu, baru buka Media Explorer setelah animasi
                            // sheet sumber selesai. Kalau showModal langsung di
                            // frame yang sama, sheet baru sering langsung hilang
                            // / hasil pilih jadi null.
                            Navigator.of(sc).pop();
                            Future<void>.delayed(
                              const Duration(milliseconds: 300),
                              onMediaExplorer,
                            );
                          },
                        ),
                      _SourceButton(
                        icon: Icons.restart_alt,
                        label: AppLocalizations.of(
                          layoutContext,
                        ).imageSheetReset,
                        onTap: () => onRemoved?.call(),
                      ),
                    ];
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final button in buttons)
                          SizedBox(
                            width: cellWidth,
                            height: cellWidth * 0.95,
                            child: button,
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Future<void> openCamera(
  BuildContext context,
  ImagePicker picker,
  Function(XFile) onSuccess, {
  double maxWidth = kPhotoPickMaxWidth,
  double maxHeight = kPhotoPickMaxHeight,
  int imageQuality = kPhotoPickQuality,
  bool closeHostOnSuccess = true,
}) async {
  try {
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      if (context.mounted) showPermissionDeniedDialog(context);
      return;
    }

    final picked = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      // Intermediate hampir lossless; satu-satunya encode lossy di
      // compressImageForUpload.
      imageQuality: 100,
    );
    if (picked == null) return;

    final persisted = await copyToUniqueTempPath(File(picked.path));
    final compressed = await compressImageForUpload(
      persisted,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      quality: imageQuality,
    );
    onSuccess(XFile(compressed.path));
    if (closeHostOnSuccess && context.mounted) {
      Navigator.of(context).pop();
    }
  } catch (e, st) {
    debugPrint('[Camera] $e\n$st');
    if (context.mounted) {
      showFToast(
        context: context,
        title: Text(AppLocalizations.of(context).imageSheetCameraOpenFailed),
      );
    }
  }
}

/// Pilih 1 gambar dari galeri dengan fallback ke `FilePicker` bila
/// `image_picker` melempar `PlatformException` (kecuali `already_active`).
/// Mengembalikan `null` bila user batal atau picker sudah aktif.
Future<File?> pickImageFromGalleryRaw(
  ImagePicker picker, {
  double? maxWidth,
  double? maxHeight,
  int? imageQuality,
  Future<File?> Function()? fallbackFilePicker,
}) async {
  try {
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      imageQuality: imageQuality,
    );
    return picked == null ? null : File(picked.path);
  } on PlatformException catch (e, st) {
    if (e.code == 'already_active') {
      debugPrint('[Gallery] picker sudah aktif, abaikan tap ganda: $e');
      return null;
    }
    debugPrint('[Gallery] PlatformException, fallback FilePicker: $e\n$st');
    return (fallbackFilePicker ?? _pickGalleryFallbackFile)();
  }
}

Future<void> pickImageFromGallery(
  BuildContext context,
  ImagePicker picker,
  Function(XFile) onSuccess, {
  double maxWidth = kPhotoPickMaxWidth,
  double maxHeight = kPhotoPickMaxHeight,
  int imageQuality = kPhotoPickQuality,
  Future<File?> Function()? fallbackFilePicker,
  Future<File> Function(File file)? processFile,
  bool closeHostOnSuccess = true,
}) async {
  try {
    final file = await pickImageFromGalleryRaw(
      picker,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      imageQuality: 100,
      fallbackFilePicker: fallbackFilePicker,
    );
    // Issue mobile#385: jangan buang hasil hanya karena host (sheet) unmount.
    // Persist + onSuccess tetap jalan; toast/pop hanya jika context hidup.
    if (file == null) return;

    final navigatorToClose = (closeHostOnSuccess && context.mounted)
        ? Navigator.of(context)
        : null;
    await _finalizeGalleryFile(
      file,
      onSuccess,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      imageQuality: imageQuality,
      processFile: processFile,
      navigatorToClose: navigatorToClose,
    );
  } catch (e, st) {
    debugPrint('[Gallery] $e\n$st');
    if (context.mounted) {
      showFToast(
        context: context,
        title: Text(AppLocalizations.of(context).imageSheetGalleryPickFailed),
      );
    }
  }
}

Future<void> _finalizeGalleryFile(
  File file,
  Function(XFile) onSuccess, {
  required double maxWidth,
  required double maxHeight,
  required int imageQuality,
  Future<File> Function(File file)? processFile,
  NavigatorState? navigatorToClose,
}) async {
  final processed = processFile != null
      ? await processFile(file)
      : await compressImageForUpload(
          await copyToUniqueTempPath(file),
          maxWidth: maxWidth,
          maxHeight: maxHeight,
          quality: imageQuality,
        );
  onSuccess(XFile(processed.path));
  if (navigatorToClose != null && navigatorToClose.mounted) {
    navigatorToClose.pop();
  }
}

/// Hasil [pickImagesFromGalleryRaw]: daftar file + apakah multi gagal lalu
/// degrade ke single.
class GalleryMultiPickResult {
  const GalleryMultiPickResult(this.files, {this.degradedFromMulti = false});

  final List<File> files;
  final bool degradedFromMulti;
}

/// Pilih beberapa gambar dari galeri (`pickMultiImage`).
///
/// [limit] ≥2 memakai multi. Gagal multi (`PlatformException` selain
/// `already_active`) → degrade ke single pick (`degradedFromMulti: true`).
/// Kosong = batal / sudah aktif.
Future<GalleryMultiPickResult> pickImagesFromGalleryRaw(
  ImagePicker picker, {
  required int limit,
  double? maxWidth,
  double? maxHeight,
  int? imageQuality,
  Future<File?> Function()? fallbackFilePicker,
}) async {
  if (limit < 2) {
    final one = await pickImageFromGalleryRaw(
      picker,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      imageQuality: imageQuality,
      fallbackFilePicker: fallbackFilePicker,
    );
    return GalleryMultiPickResult(
      one == null ? const [] : [one],
    );
  }
  try {
    final picked = await picker.pickMultiImage(
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      imageQuality: imageQuality,
      limit: limit,
    );
    return GalleryMultiPickResult([for (final x in picked) File(x.path)]);
  } on PlatformException catch (e, st) {
    if (e.code == 'already_active') {
      debugPrint('[GalleryMulti] picker sudah aktif, abaikan tap ganda: $e');
      return const GalleryMultiPickResult([]);
    }
    debugPrint(
      '[GalleryMulti] PlatformException, degrade ke single: $e\n$st',
    );
    final one = await pickImageFromGalleryRaw(
      picker,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      imageQuality: imageQuality,
      fallbackFilePicker: fallbackFilePicker,
    );
    return GalleryMultiPickResult(
      one == null ? const [] : [one],
      degradedFromMulti: true,
    );
  }
}

/// Multi-pick galeri + compress WebP per file. [onSuccess] dapat 0..N file.
Future<void> pickImagesFromGallery(
  BuildContext context,
  ImagePicker picker,
  void Function(List<File> files) onSuccess, {
  required int limit,
  double maxWidth = kPhotoPickMaxWidth,
  double maxHeight = kPhotoPickMaxHeight,
  int imageQuality = kPhotoPickQuality,
  Future<File?> Function()? fallbackFilePicker,
  Future<File> Function(File file)? processFile,
  bool closeHostOnSuccess = true,
}) async {
  try {
    final result = await pickImagesFromGalleryRaw(
      picker,
      limit: limit,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      imageQuality: 100,
      fallbackFilePicker: fallbackFilePicker,
    );
    if (result.files.isEmpty) return;

    if (result.degradedFromMulti && context.mounted) {
      showFToast(
        context: context,
        title: Text(
          AppLocalizations.of(context).imageSheetGalleryMultiFallback,
        ),
      );
    }

    final navigatorToClose = (closeHostOnSuccess && context.mounted)
        ? Navigator.of(context)
        : null;

    final out = <File>[];
    for (final file in result.files) {
      final processed = processFile != null
          ? await processFile(file)
          : await compressImageForUpload(
              await copyToUniqueTempPath(file),
              maxWidth: maxWidth,
              maxHeight: maxHeight,
              quality: imageQuality,
            );
      out.add(processed);
    }
    onSuccess(out);
    if (navigatorToClose != null && navigatorToClose.mounted) {
      navigatorToClose.pop();
    }
  } catch (e, st) {
    debugPrint('[GalleryMulti] $e\n$st');
    if (context.mounted) {
      showFToast(
        context: context,
        title: Text(AppLocalizations.of(context).imageSheetGalleryPickFailed),
      );
    }
  }
}

Future<File?> _pickGalleryFallbackFile() async {
  final platformFile = await FilePicker.pickFile(type: FileType.image);
  if (platformFile == null) return null;
  return _resolvePlatformFile(platformFile);
}

Future<File?> _resolvePlatformFile(PlatformFile platformFile) async {
  final path = platformFile.path;
  if (path != null && path.isNotEmpty) {
    return File(path);
  }
  final bytes = await platformFile.readAsBytes();
  if (bytes.isEmpty) return null;
  final dir = await pickedPersistDir();
  final source = File(
    '${dir.path}/pick_${DateTime.now().microsecondsSinceEpoch}_${platformFile.name}',
  );
  await source.writeAsBytes(bytes, flush: true);
  return source;
}

Future<void> pickImageFromFile(
  BuildContext context,
  Function(File) onSuccess, {
  bool closeHostOnSuccess = true,
}) async {
  try {
    final platformFile = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'],
    );
    if (platformFile == null) return;

    final source = await _resolvePlatformFile(platformFile);
    if (source == null) return;

    final persisted = await copyToUniqueTempPath(source);
    // ponytail: flutter_image_compress memperlakukan min* sebagai batas sisi
    // pendek, jadi 4000x3000 jadi ~1600x1200 (kamera/galeri sudah di-cap
    // image_picker). Upgrade: hitung target sisi panjang sebelum compress.
    final compressed = await compressImageForUpload(persisted);
    onSuccess(compressed);
    if (closeHostOnSuccess && context.mounted) {
      Navigator.of(context).pop();
    }
  } catch (e, st) {
    debugPrint('[ImageSheet] file pick $e\n$st');
    if (context.mounted) {
      showFToast(
        context: context,
        title: Text(AppLocalizations.of(context).imageSheetFilePickFailed),
      );
    }
  }
}

class _SourceButton extends StatelessWidget {
  const _SourceButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = Theme.of(context).dividerColor.withValues(alpha: 0.6);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}
