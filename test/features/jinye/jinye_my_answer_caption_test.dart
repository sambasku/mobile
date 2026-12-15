import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/jinye/domain/jinye_my_answer.dart';

void main() {
  test('satu jawaban menunggu', () {
    final copy = describeJinyeMyAnswer(
      const JinyeMyAnswer(
        count: 1,
        verifiedCount: 0,
        pendingCount: 1,
        rejectedCount: 0,
      ),
    );
    expect(copy?.tone, JinyeAskAnswerTone.onePending);
  });

  test('campuran melewatkan angka nol', () {
    final copy = describeJinyeMyAnswer(
      const JinyeMyAnswer(
        count: 3,
        verifiedCount: 1,
        pendingCount: 2,
        rejectedCount: 0,
      ),
    );
    expect(copy?.tone, JinyeAskAnswerTone.mixed);
    expect(copy?.rejectedCount, 0);
    expect(copy?.verifiedCount, 1);
  });

  test('beberapa jawaban satu status', () {
    final copy = describeJinyeMyAnswer(
      const JinyeMyAnswer(
        count: 2,
        verifiedCount: 2,
        pendingCount: 0,
        rejectedCount: 0,
      ),
    );
    expect(copy?.tone, JinyeAskAnswerTone.allVerified);
  });

  test('belum menjawab tidak punya keterangan', () {
    expect(
      describeJinyeMyAnswer(
        const JinyeMyAnswer(
          count: 0,
          verifiedCount: 0,
          pendingCount: 0,
          rejectedCount: 0,
        ),
      ),
      isNull,
    );
    expect(describeJinyeMyAnswer(null), isNull);
  });
}
