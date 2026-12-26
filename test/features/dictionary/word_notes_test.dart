import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/dictionary/domain/word_notes.dart';

void main() {
  test('nama sumber impor dikenali sebagai sumber', () {
    for (final raw in const [
      'Warga Tiktok',
      'Dataset Kamus Bahasa Sambas v1',
      'Dataset Kamus Bahasa Sambas V1',
      'Mister Pangalayo - Kamus Mini Bahasa Melayu Sambas',
      'Penutur Asli',
    ]) {
      expect(splitWordNotes(raw), (source: raw, note: null));
    }
  });

  test('awalan "Diambil dari" / "Dikutip dari" dibuang dari nama sumber', () {
    expect(
      splitWordNotes('Diambil dari: WikiTutur 2.0 - Melayu Sambas').source,
      'WikiTutur 2.0 - Melayu Sambas',
    );
    expect(
      splitWordNotes('Dikutip dari "Blog Urang Sambas"').source,
      '"Blog Urang Sambas"',
    );
  });

  test('penjelasan tetap jadi catatan, termasuk yang menyebut kata sumber', () {
    const raw = "Berasal dari kata ampa'";
    expect(splitWordNotes(raw), (source: null, note: raw));
    expect(splitWordNotes('sumbernya air').note, 'sumbernya air');
  });

  test('sumber dan catatan di baris berbeda dipisah', () {
    expect(splitWordNotes('Warga Tiktok\nDipakai di pesisir.'), (
      source: 'Warga Tiktok',
      note: 'Dipakai di pesisir.',
    ));
  });

  test('kosong', () {
    expect(splitWordNotes(null), (source: null, note: null));
    expect(splitWordNotes('  '), (source: null, note: null));
  });
}
