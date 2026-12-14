import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_person_lifespan.dart';

void main() {
  test('ekstrak tahun dari teks bebas', () {
    expect(bejelujorExtractYear('1990'), 1990);
    expect(bejelujorExtractYear('15 Mar 1985'), 1985);
    expect(bejelujorExtractYear('belum ada'), null);
  });

  test('usia dari tahun lahir dan sekarang', () {
    final birth = DateTime.now().year - 30;
    expect(
      bejelujorAgeFromBirthYear(birthYear: birth, isLiving: true),
      30,
    );
    expect(
      bejelujorAgeFromBirthYear(
        birthYear: 1940,
        deathYear: 2020,
        isLiving: false,
      ),
      80,
    );
  });

  test('sibling sort: tua di kiri, tanpa lahir di kanan', () {
    BejelujorEvent birth(String id, {String? from, String? text}) =>
        BejelujorEvent(
          id: id,
          treeId: 't',
          personId: id,
          type: BejelujorEventType.birth,
          dateFrom: from,
          dateKind: from == null ? null : BejelujorDateKind.exact,
          dateText: text,
          updatedAt: '2026-01-01T00:00:00.000Z',
        );

    final older = bejelujorCanvasSiblingSortKey(
      personId: 'a',
      name: 'Zul',
      birth: birth('a', from: '1950-01-01'),
    );
    final younger = bejelujorCanvasSiblingSortKey(
      personId: 'b',
      name: 'Ana',
      birth: birth('b', from: '1980-06-15'),
    );
    final unknown = bejelujorCanvasSiblingSortKey(
      personId: 'c',
      name: 'Budi',
      birth: null,
    );
    final yearOnly = bejelujorCanvasSiblingSortKey(
      personId: 'd',
      name: 'Cici',
      birth: birth('d', text: '1970'),
    );

    final keys = [younger, unknown, older, yearOnly]..sort();
    expect(keys, [older, yearOnly, younger, unknown]);
  });

  test('birth raw: primaryIso menang atas dateText kosong', () {
    final birth = BejelujorEvent(
      id: 'e1',
      treeId: 't',
      personId: 'p1',
      type: BejelujorEventType.birth,
      dateFrom: '1990-06-15',
      dateKind: BejelujorDateKind.exact,
      dateText: null,
      updatedAt: '2026-01-01T00:00:00.000Z',
    );
    expect(bejelujorBirthRawForCanvas(birth), '1990-06-15');
    expect(bejelujorFormatCanvasDob('1990-06-15'), '15 Jun 1990');
    expect(bejelujorFormatCanvasDob('1990'), '1990');
  });
}
