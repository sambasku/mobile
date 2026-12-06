import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sambasku_mobile/shared/state/form_draft_attachments.dart';
import 'package:sambasku_mobile/shared/widgets/attachment_images_field.dart';

void main() {
  late Directory tempRoot;

  setUp(() async {
    tempRoot = await Directory.systemTemp.createTemp('form_draft_test_');
    formDraftDocumentsRootOverride = tempRoot;
  });

  tearDown(() async {
    formDraftDocumentsRootOverride = null;
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  test('encode/decode slot dengan uploaded', () {
    const slot = AttachmentImageSlot(
      id: 'a1',
      localPath: '',
      uploaded: AttachmentUploadedImage(
        url: 'https://cdn.example/x.jpg',
        providerFileId: 'file-1',
        isPrimary: true,
      ),
    );
    final encoded = encodeAttachmentSlotsForDraft([slot]);
    final decoded = decodeAttachmentSlotsFromDraft(encoded);
    expect(decoded, hasLength(1));
    expect(decoded.first.id, 'a1');
    expect(decoded.first.uploaded?.url, 'https://cdn.example/x.jpg');
  });

  test('decode buang path lokal hilang tanpa uploaded', () {
    final decoded = decodeAttachmentSlotsFromDraft([
      {
        'id': 'gone',
        'localPath': '/tmp/does-not-exist-xyz.jpg',
        'error': false,
        'contentWarnings': <String>[],
      },
    ]);
    expect(decoded, isEmpty);
  });

  test('persistDraftAttachmentMaps copy file ke Documents', () async {
    final src = File(p.join(tempRoot.path, 'src.jpg'));
    await src.writeAsBytes([1, 2, 3, 4]);

    final out = await persistDraftAttachmentMaps(
      [
        {
          'id': 'img1',
          'localPath': src.path,
          'error': false,
          'contentWarnings': <String>[],
        },
      ],
      'wisata:create:new',
    );

    expect(out, hasLength(1));
    final dest = out.first['localPath'] as String;
    expect(File(dest).existsSync(), isTrue);
    expect(await File(dest).readAsBytes(), [1, 2, 3, 4]);
    expect(dest.contains('form_drafts'), isTrue);

    await deleteFormDraftImages('wisata:create:new');
    expect(File(dest).existsSync(), isFalse);
  });

  test('offloadLargeStringFields + hydrate roundtrip', () async {
    final big = 'x' * (formDraftLargeTextThreshold + 10);
    final offloaded = await offloadLargeStringFields({
      'title': 'pendek',
      'bodyMd': big,
    }, 'ensiklopedia:new');

    expect(offloaded['title'], 'pendek');
    expect(offloaded['bodyMd'], isA<Map>());
    expect((offloaded['bodyMd'] as Map)['_draftFile'], isNotEmpty);

    final hydrated = await hydrateLargeStringFields(
      offloaded,
      'ensiklopedia:new',
    );
    expect(hydrated['bodyMd'], big);

    await deleteAllFormDraftImages();
    final root = await formDraftsRootDir();
    expect(await root.exists(), isFalse);
  });

  test('persistDraftAttachmentMaps menjaga file field_*.txt dan prune teks basi', () async {
    const key = 'wisata:create:new';
    final src = File(p.join(tempRoot.path, 'photo.jpg'));
    await src.writeAsBytes([9, 8, 7]);
    final bigMd = '# Judul\n\n${'a' * (formDraftLargeTextThreshold + 50)}';

    final offloaded = await offloadLargeStringFields({
      'desc': bigMd,
      'images': [
        {
          'id': 'img1',
          'localPath': src.path,
          'error': false,
          'contentWarnings': <String>[],
        },
      ],
    }, key);

    // Menyimpan gambar tidak boleh menghapus file field_desc.txt yang sudah ada.
    await persistDraftAttachmentMaps(
      offloaded['images'] as List<dynamic>,
      key,
    );
    final hydrated = await hydrateLargeStringFields(offloaded, key);
    expect(hydrated['desc'], bigMd);

    // Jika teks menyusut di bawah ambang, file field_desc.txt lama dibersihkan.
    final shrunk = await offloadLargeStringFields({'desc': 'pendek'}, key);
    expect(shrunk['desc'], 'pendek');
    final dir = await formDraftImagesDir(key);
    expect(File(p.join(dir.path, 'field_desc.txt')).existsSync(), isFalse);
  });
}
