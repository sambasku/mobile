import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bekesah/domain/bekesah_markdown.dart';

void main() {
  test('teks, tag, dan tebal lolos', () {
    expect(validateBekesahDraft(body: 'Halo **kawan** #sambas'), isNull);
  });

  test('gambar markdown host diizinkan lolos tanpa teks', () {
    expect(
      validateBekesahDraft(body: '![](https://ik.imagekit.io/demo/a.jpg)'),
      isNull,
    );
  });

  test('pin tanpa teks lolos', () {
    expect(validateBekesahDraft(body: '', lat: 1.3, lng: 109.3), isNull);
  });

  test('kosong ditolak', () {
    expect(validateBekesahDraft(body: '   '), BekesahDraftCodes.empty);
  });

  test('heading dan html ditolak', () {
    expect(
      validateBekesahDraft(body: '# Judul\nisi'),
      BekesahDraftCodes.heading,
    );
    expect(
      validateBekesahDraft(body: 'hai <b>tebal</b>'),
      BekesahDraftCodes.html,
    );
  });

  test('host gambar luar ditolak', () {
    expect(
      validateBekesahDraft(body: '![](https://evil.example/a.jpg) halo'),
      BekesahDraftCodes.imageHost,
    );
  });

  test('label tanpa pin ditolak', () {
    expect(
      validateBekesahDraft(body: 'ada', locationLabel: 'Pasar'),
      BekesahDraftCodes.labelNeedsPin,
    );
  });

  test('satu koordinat ditolak', () {
    expect(
      validateBekesahDraft(body: 'ada', lat: 1),
      BekesahDraftCodes.latLngPair,
    );
  });
}
