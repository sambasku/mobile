import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/tujuman/domain/tujuman_models.dart';
import 'package:sambasku_mobile/features/tujuman/domain/tujuman_share.dart';

void main() {
  test('share caption max constant', () {
    expect(kTujumanShareCaptionMax, 140);
    expect(kJinyeBodyMax, 500);
  });

  test('system text prepends caption', () {
    final base = buildTujumanShareText(
      mode: TujumanMode.daily,
      guesses: const [],
      date: '2026-12-18',
      caption: 'Mantap',
    );
    expect(base.startsWith('Mantap\n'), isTrue);
    expect(base.contains('Tujuman 2026-12-18'), isTrue);
  });

  test('jinye body joins with blank line', () {
    expect(
      composeTujumanJinyeBody(
        template: 'Menyelesaikan Tujuman harian dalam 2 tebakan',
        caption: 'Yo',
      ),
      'Menyelesaikan Tujuman harian dalam 2 tebakan\n\nYo',
    );
    expect(
      composeTujumanJinyeBody(
        template: 'Menyelesaikan Tujuman harian dalam 2 tebakan',
        caption: '  ',
      ),
      'Menyelesaikan Tujuman harian dalam 2 tebakan',
    );
  });
}