import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/contribution/domain/meaning_source.dart';
import 'package:sambasku_mobile/features/contribution/presentation/models/contribute_meaning.dart';
import 'package:sambasku_mobile/features/contribution/presentation/providers/contribute_reference_providers.dart';
import 'package:sambasku_mobile/shared/reference/reference_data.dart';

void main() {
  const verbId = 'wc-v';
  final picked = const ContributeMeaning().withKbbi(
    lemma: 'makan',
    definition: 'memasukkan makanan ke mulut',
    wordClassId: verbId,
  );

  test('pilihan KBBI mengisi semua isian', () {
    expect(picked.translation, 'makan');
    expect(picked.definition, 'memasukkan makanan ke mulut');
    expect(picked.wordClassId, verbId);
    expect(picked.source, MeaningSource.kbbi);
  });

  test('ganti terjemahan membuang isian yang masih persis dari KBBI', () {
    final next = picked.withTranslation('minum');
    expect(next.definition, isEmpty);
    expect(next.wordClassId, isNull);
    expect(next.source, MeaningSource.kbbiEdited);
  });

  test('ganti terjemahan mempertahankan isian yang sudah diubah', () {
    final next = picked
        .withDefinition('menyantap nasi')
        .withWordClass('wc-n')
        .withTranslation('minum');
    expect(next.definition, 'menyantap nasi');
    expect(next.wordClassId, 'wc-n');
  });

  test('terjemahan yang dikosongkan tidak membuang isian lain', () {
    final next = picked.withTranslation('');
    expect(next.definition, picked.definition);
    expect(next.wordClassId, verbId);
  });

  test('strip dianggap penjelasan arti kosong', () {
    expect(const ContributeMeaning(definition: ' - ').isEmpty, isTrue);
    expect(const ContributeMeaning(definition: 'arti').isEmpty, isFalse);
  });

  test('kelas KBBI yang umum atau tidak dikenal tidak dianggap pilihan', () {
    const classes = [
      ReferenceItem(id: 'wc-umum', name: 'Umum', code: 'umum'),
      ReferenceItem(id: verbId, name: 'Verba', code: 'v'),
    ];
    expect(matchContributeWordClassId(classes, 'umum', 'Umum'), isNull);
    expect(matchContributeWordClassId(classes, 'xyz', null), isNull);
    expect(matchContributeWordClassId(classes, 'V', null), verbId);
    expect(matchContributeWordClassId(classes, null, 'verba'), verbId);
  });
}
