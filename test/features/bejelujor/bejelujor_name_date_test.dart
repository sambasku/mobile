import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';

void main() {
  group('BejelujorPersonName', () {
    test('formatDisplay dari bagian terstruktur', () {
      const name = BejelujorPersonName(
        prefix: 'Pak Haji',
        given: 'Udin',
        surname: 'bin Hasan',
        suffix: 'Jr.',
      );
      expect(name.formatDisplay(), 'Pak Haji Udin bin Hasan Jr.');
    });

    test('toGedcomNameLine dengan surname', () {
      const name = BejelujorPersonName(given: 'John', surname: 'Smith');
      expect(name.toGedcomNameLine(), 'John /Smith/');
    });

    test('toGedcomNameLine fallback display tidak ganti slash jadi underscore',
        () {
      const name = BejelujorPersonName(displayFallback: 'Udin /Hasan/');
      // Slash di teks bebas diganti spasi lalu dibungkus sebagai surname.
      expect(name.toGedcomNameLine(), '/Udin  Hasan /');
      expect(name.toGedcomNameLine().contains('_'), isFalse);
    });

    test('sub-tag NPFX dan NICK', () {
      const name = BejelujorPersonName(
        given: 'Udin',
        prefix: 'Haji',
        nickname: 'Din',
      );
      expect(name.toGedcomSubTags(), {'NPFX': 'Haji', 'NICK': 'Din'});
    });
  });

  group('BejelujorEventDate', () {
    test('exact full date ke GEDCOM', () {
      const d = BejelujorEventDate(
        kind: BejelujorDateKind.exact,
        from: '1980-12-05',
      );
      expect(d.toGedcom(), '5 DEC 1980');
    });

    test('about year', () {
      const d = BejelujorEventDate(
        kind: BejelujorDateKind.about,
        from: '1980',
      );
      expect(d.toGedcom(), 'ABT 1980');
    });

    test('between', () {
      const d = BejelujorEventDate(
        kind: BejelujorDateKind.between,
        from: '1980',
        to: '1990',
      );
      expect(d.toGedcom(), 'BET 1980 AND 1990');
    });

    test('range bulan', () {
      const d = BejelujorEventDate(
        kind: BejelujorDateKind.range,
        from: '1980-03',
        to: '1980-05',
      );
      expect(d.toGedcom(), 'FROM MAR 1980 TO MAY 1980');
    });

    test('fallback dateText bila struct kosong', () {
      const d = BejelujorEventDate(dateText: 'sebelum perang');
      expect(d.toGedcom(), 'sebelum perang');
    });

    test('iso partial validasi', () {
      expect(BejelujorEventDate.isValidIsoPartial(null), isTrue);
      expect(BejelujorEventDate.isValidIsoPartial('1980'), isTrue);
      expect(BejelujorEventDate.isValidIsoPartial('1980-12'), isTrue);
      expect(BejelujorEventDate.isValidIsoPartial('1980-12-05'), isTrue);
      expect(BejelujorEventDate.isValidIsoPartial('1980-13-01'), isFalse);
      expect(BejelujorEventDate.isValidIsoPartial('ABT 1980'), isFalse);
    });
  });
}
