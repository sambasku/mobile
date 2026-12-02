import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_person_lifespan.dart';
import 'package:sambasku_mobile/features/bejelujor/presentation/widgets/bejelujor_event_date_field.dart';

void main() {
  test('tanggal penuh ISO terbaca, teks GEDCOM tidak', () {
    expect(
      formatBejelujorPickerDate(parseBejelujorPickerDate('1990-03-15')!),
      '1990-03-15',
    );
    expect(parseBejelujorPickerDate('1884'), isNull);
    expect(parseBejelujorPickerDate('1 JAN 1990'), isNull);
    expect(parseBejelujorPickerDate('1990-02-31'), isNull);
    expect(parseBejelujorPickerDate(''), isNull);
  });

  test(
    'umur dihitung sampai hari yang dipilih, belum ulang tahun tetap kurang',
    () {
      expect(
        bejelujorCompletedAge(
          DateTime.utc(2000, 12, 31),
          DateTime.utc(2026, 12, 2),
        ),
        25,
      );
      expect(
        bejelujorCompletedAge(
          DateTime.utc(2000, 1, 1),
          DateTime.utc(2026, 12, 2),
        ),
        26,
      );
    },
  );
}
