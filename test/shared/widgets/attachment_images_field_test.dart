import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:fpdart/fpdart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:sambasku_mobile/shared/widgets/attachment_images_field.dart';

const _guestHint = 'Masuk untuk lampirkan gambar (opsional).';

void main() {
  late File photo;

  setUp(() async {
    photo = File(
      '${Directory.systemTemp.path}/attachment_images_field_test.jpg',
    );
    await photo.writeAsBytes(const [0xFF, 0xD8, 0xFF, 0xD9]);
  });

  tearDown(() async {
    if (await photo.exists()) await photo.delete();
  });

  testWidgets('enabled false menampilkan hint login', (tester) async {
    await tester.pumpWidget(
      _wrap(
        AttachmentImagesField(
          enabled: false,
          images: const [],
          onChanged: (_) {},
          upload: _unusedUpload,
        ),
      ),
    );

    expect(find.text(_guestHint), findsOneWidget);
    expect(find.text('Tambah'), findsNothing);
  });

  testWidgets('busy tidak menampilkan hint login dan thumbnail tetap', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        AttachmentImagesField(
          busy: true,
          images: [
            AttachmentImageSlot(id: 'slot-1', localPath: photo.path),
          ],
          onChanged: (_) {},
          upload: _unusedUpload,
        ),
      ),
    );

    expect(find.text(_guestHint), findsNothing);
    expect(find.byIcon(FLucideIcons.x), findsOneWidget);
    expect(find.text('Tambah'), findsOneWidget);
  });

  testWidgets('centang hanya muncul sesaat setelah lampiran selesai diunggah', (
    tester,
  ) async {
    Future<void> show(bool uploading) => tester.pumpWidget(
      _wrap(
        AttachmentImagesField(
          images: [
            AttachmentImageSlot(
              id: 'slot-1',
              localPath: photo.path,
              uploading: uploading,
              uploaded: uploading
                  ? null
                  : const AttachmentUploadedImage(
                      url: 'https://example.com/a.jpg',
                      providerFileId: 'a',
                    ),
            ),
          ],
          onChanged: (_) {},
          upload: _unusedUpload,
        ),
      ),
    );
    final check = find.byIcon(FLucideIcons.circleCheck);
    double opacity() => tester
        .widget<FadeTransition>(
          find.ancestor(of: check, matching: find.byType(FadeTransition)).first,
        )
        .opacity
        .value;
    await show(true);
    expect(check, findsNothing);
    await show(false);
    await tester.pump(const Duration(milliseconds: 250));
    expect(opacity(), 1);
    await tester.pump(const Duration(milliseconds: 650));
    expect(opacity(), 0);
    await show(false);
    await tester.pump(const Duration(milliseconds: 250));
    expect(opacity(), 0);
  });

  testWidgets('hapus saat upload tidak menghidupkan slot lagi', (tester) async {
    final gate =
        Completer<Either<AttachmentUploadFailure, AttachmentUploadedImage>>();
    final key = GlobalKey<AttachmentImagesFieldState>();
    var images = <AttachmentImageSlot>[];

    await tester.pumpWidget(
      _wrap(
        StatefulBuilder(
          builder: (context, setState) {
            return AttachmentImagesField(
              key: key,
              images: images,
              onChanged: (next) => setState(() => images = next),
              upload: (file, {required bool isPrimary}) => gate.future,
            );
          },
        ),
      ),
    );

    final started = key.currentState!.debugStartUpload(photo);
    await tester.runAsync(() async {
      final deadline = DateTime.now().add(const Duration(seconds: 2));
      while (images.isEmpty && DateTime.now().isBefore(deadline)) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await tester.pump();

    expect(images, hasLength(1));
    final id = images.single.id;

    await tester.tap(find.byIcon(FLucideIcons.x));
    await tester.pump();
    expect(images, isEmpty);

    gate.complete(
      Either.right(
        const AttachmentUploadedImage(
          url: 'https://example.com/a.jpg',
          providerFileId: 'a',
        ),
      ),
    );
    await started;
    await tester.pump();

    expect(images.where((slot) => slot.id == id), isEmpty);
  });
}

Future<Either<AttachmentUploadFailure, AttachmentUploadedImage>> _unusedUpload(
  File file, {
  required bool isPrimary,
}) {
  return Future.error(StateError('upload tidak dipakai'));
}

Widget _wrap(Widget child) {
  final theme = foruiPalettes['zinc']!.light.touch;
  return MaterialApp(
    locale: const Locale('id'),
    localizationsDelegates: const [
      ...AppLocalizations.localizationsDelegates,
      ...FLocalizations.localizationsDelegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: FTheme(
      data: theme,
      child: FScaffold(child: child),
    ),
  );
}
