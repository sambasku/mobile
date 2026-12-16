import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/shared/entity_comments/open_comments_query.dart';

void main() {
  test('queryRequestsOpenComments menerima 1/true/yes', () {
    expect(queryRequestsOpenComments({'comments': '1'}), isTrue);
    expect(queryRequestsOpenComments({'comments': 'true'}), isTrue);
    expect(queryRequestsOpenComments({'comments': 'YES'}), isTrue);
    expect(queryRequestsOpenComments({}), isFalse);
    expect(queryRequestsOpenComments({'comments': '0'}), isFalse);
  });

  test('pathWithOpenComments menambah query tanpa menimpa yang ada', () {
    expect(
      pathWithOpenComments('/words/abc'),
      '/words/abc?comments=1',
    );
    expect(
      pathWithOpenComments('/words/abc?include_unverified=1'),
      contains('include_unverified=1'),
    );
    expect(
      pathWithOpenComments('/words/abc?include_unverified=1'),
      contains('comments=1'),
    );
  });
}
