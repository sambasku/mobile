import 'package:flutter_test/flutter_test.dart';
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
}