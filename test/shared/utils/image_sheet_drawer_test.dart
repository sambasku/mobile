import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:sambasku_mobile/shared/utils/image_sheet_drawer.dart';

class _ThrowingImagePicker extends ImagePicker {
  _ThrowingImagePicker(this.error);

  final Object error;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    throw error;
  }

  @override
  Future<List<XFile>> pickMultiImage({
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    int? limit,
    bool requestFullMetadata = true,
  }) async {
    throw error;
  }
}

class _MultiThenSinglePicker extends ImagePicker {
  _MultiThenSinglePicker({
    required this.multiError,
    required this.singlePath,
  });

  final Object multiError;
  final String singlePath;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    return XFile(singlePath);
  }

  @override
  Future<List<XFile>> pickMultiImage({
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    int? limit,
    bool requestFullMetadata = true,
  }) async {
    throw multiError;
  }
}

class _MultiOkPicker extends ImagePicker {
  _MultiOkPicker(this.paths);

  final List<String> paths;

  @override
  Future<List<XFile>> pickMultiImage({
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    int? limit,
    bool requestFullMetadata = true,
  }) async {
    final capped = limit == null ? paths : paths.take(limit).toList();
    return [for (final p in capped) XFile(p)];
  }
}

/// Meniru OEM (Vivo/FunTouch): sheet dispose dulu, baru pick resolve.
class _ControllableImagePicker extends ImagePicker {
  final completer = Completer<XFile?>();

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) {
    return completer.future;
  }
}

void main() {
  Widget wrapApp(Widget child) {
    final fTheme = foruiPalettes[defaultPalette]!.light.touch;
    return MaterialApp(
      locale: const Locale('id'),
      localizationsDelegates: const [
        ...AppLocalizations.localizationsDelegates,
        ...FLocalizations.localizationsDelegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: fTheme.toApproximateMaterialTheme(),
      builder: (context, appChild) => FTheme(
        data: fTheme,
        child: FToaster(child: appChild ?? const SizedBox.shrink()),
      ),
      home: FScaffold(child: child),
    );
  }

  testWidgets('pickImageFromGallery fallback ke FilePicker saat PlatformException', (
    tester,
  ) async {
    final fallbackFile = File('/tmp/sample_fallback.jpg');
    XFile? picked;
    final picker = _ThrowingImagePicker(
      PlatformException(code: 'activity_not_found', message: 'No photo picker'),
    );

    await tester.pumpWidget(
      wrapApp(
        Builder(
          builder: (context) => Center(
            child: FButton(
              onPress: () {
                showModalBottomSheet<void>(
                  context: context,
                  useRootNavigator: true,
                  builder: (sheetContext) => FButton(
                    onPress: () => pickImageFromGallery(
                      sheetContext,
                      picker,
                      (file) => picked = file,
                      fallbackFilePicker: () async => fallbackFile,
                      processFile: (file) async => file,
                    ),
                    child: const Text('Galeri'),
                  ),
                );
              },
              child: const Text('Buka'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Galeri'));
    await tester.pumpAndSettle();

    expect(picked?.path, fallbackFile.path);
    expect(find.text('Galeri'), findsNothing);
  });

  testWidgets('pickImageFromGallery tampilkan FToast saat picker dan fallback gagal', (
    tester,
  ) async {
    final picker = _ThrowingImagePicker(
      PlatformException(code: 'activity_not_found', message: 'No photo picker'),
    );

    await tester.pumpWidget(
      wrapApp(
        Builder(
          builder: (context) => Center(
            child: FButton(
              onPress: () => pickImageFromGallery(
                context,
                picker,
                (_) {},
                fallbackFilePicker: () async =>
                    throw StateError('fallback failed'),
                processFile: (file) async => file,
              ),
              child: const Text('Galeri'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Galeri'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Gagal memilih dari galeri'), findsOneWidget);
  });

  testWidgets('pickImageFromGallery tidak fallback saat already_active (double-tap)', (
    tester,
  ) async {
    var fallbackCalled = false;
    final picker = _ThrowingImagePicker(
      PlatformException(code: 'already_active', message: 'Already active'),
    );

    await tester.pumpWidget(
      wrapApp(
        Builder(
          builder: (context) => Center(
            child: FButton(
              onPress: () => pickImageFromGallery(
                context,
                picker,
                (_) {},
                fallbackFilePicker: () async {
                  fallbackCalled = true;
                  return File('/tmp/should_not_run.jpg');
                },
                processFile: (file) async => file,
              ),
              child: const Text('Galeri'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Galeri'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(fallbackCalled, isFalse);
    expect(find.text('Gagal memilih dari galeri'), findsNothing);
  });

  // Issue mobile#385: FunTouch/Vivo sering dispose host context saat system
  // picker terbuka. Hasil pick tetap harus di-deliver (jangan gate mounted).
  testWidgets(
    'pickImageFromGallery tetap deliver saat sheetContext unmount (#385)',
    (tester) async {
      XFile? picked;
      final picker = _ControllableImagePicker();
      late BuildContext hostContext;

      await tester.pumpWidget(
        wrapApp(
          Builder(
            builder: (context) {
              hostContext = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      // Jangan await di sini: lanjut unmount dulu (pola OEM).
      unawaited(
        pickImageFromGallery(
          hostContext,
          picker,
          (file) => picked = file,
          processFile: (file) async => file,
        ),
      );
      await tester.pump();

      // Unmount host (seperti modal sheet dispose di OEM).
      await tester.pumpWidget(wrapApp(const Text('gone')));
      await tester.pump();

      picker.completer.complete(XFile('/tmp/fake_385.jpg'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));

      expect(picked?.path, '/tmp/fake_385.jpg');
    },
  );

  test('pickImagesFromGalleryRaw multi sukses hormati limit', () async {
    final picker = _MultiOkPicker(const [
      '/tmp/a.jpg',
      '/tmp/b.jpg',
      '/tmp/c.jpg',
    ]);
    final result = await pickImagesFromGalleryRaw(picker, limit: 2);
    expect(result.degradedFromMulti, isFalse);
    expect(result.files.map((f) => f.path), ['/tmp/a.jpg', '/tmp/b.jpg']);
  });

  test('pickImagesFromGalleryRaw degrade ke single saat multi gagal', () async {
    final picker = _MultiThenSinglePicker(
      multiError: PlatformException(
        code: 'activity_not_found',
        message: 'No multi',
      ),
      singlePath: '/tmp/one.jpg',
    );
    final result = await pickImagesFromGalleryRaw(
      picker,
      limit: 3,
      fallbackFilePicker: () async => null,
    );
    expect(result.degradedFromMulti, isTrue);
    expect(result.files.map((f) => f.path), ['/tmp/one.jpg']);
  });

  testWidgets('pickImagesFromGallery toast saat degrade multi', (tester) async {
    final picker = _MultiThenSinglePicker(
      multiError: PlatformException(
        code: 'activity_not_found',
        message: 'No multi',
      ),
      singlePath: '/tmp/one.jpg',
    );
    List<File>? delivered;

    await tester.pumpWidget(
      wrapApp(
        Builder(
          builder: (context) => Center(
            child: FButton(
              onPress: () => pickImagesFromGallery(
                context,
                picker,
                (files) => delivered = files,
                limit: 3,
                processFile: (file) async => file,
                fallbackFilePicker: () async => null,
              ),
              child: const Text('Multi'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Multi'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(delivered?.map((f) => f.path), ['/tmp/one.jpg']);
    expect(
      find.text('Pilih banyak gagal - coba satu foto dulu ya'),
      findsOneWidget,
    );
  });
}
