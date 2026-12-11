import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/karya/domain/karya.dart';

void main() {
  KaryaCredit credit(String role, String name) =>
      KaryaCredit(role: role, nameText: name);

  test('empty list yields empty groups', () {
    expect(groupKaryaCreditsByRole(const []), isEmpty);
  });

  test('single role with multiple names stays one group', () {
    final grouped = groupKaryaCreditsByRole([
      credit('vocal', 'Indra'),
      credit('vocal', 'Riyandi'),
      credit('vocal', 'Yesti'),
    ]);

    expect(grouped, hasLength(1));
    expect(grouped.single.key, 'vocal');
    expect(
      grouped.single.value.map((c) => c.nameText).toList(),
      ['Indra', 'Riyandi', 'Yesti'],
    );
  });

  test('multi role preserves first-seen group order', () {
    final grouped = groupKaryaCreditsByRole([
      credit('vocal', 'Indra'),
      credit('songwriter', 'Majinur'),
      credit('vocal', 'Riyandi'),
      credit('producer', 'Other'),
    ]);

    expect(grouped.map((e) => e.key).toList(), [
      'vocal',
      'songwriter',
      'producer',
    ]);
    expect(
      grouped[0].value.map((c) => c.nameText).toList(),
      ['Indra', 'Riyandi'],
    );
    expect(grouped[1].value.single.nameText, 'Majinur');
    expect(grouped[2].value.single.nameText, 'Other');
  });

  test('same person in two roles lands in both groups', () {
    final grouped = groupKaryaCreditsByRole([
      credit('songwriter', 'Majinur'),
      credit('vocal', 'Majinur'),
      credit('vocal', 'Yola'),
    ]);

    expect(grouped.map((e) => e.key).toList(), ['songwriter', 'vocal']);
    expect(grouped[0].value.single.nameText, 'Majinur');
    expect(
      grouped[1].value.map((c) => c.nameText).toList(),
      ['Majinur', 'Yola'],
    );
  });
}
