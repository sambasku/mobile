import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/event/domain/entities/event_contribution.dart';
import 'package:sambasku_mobile/shared/models/content_related_link.dart';

void main() {
  test('eventContributionRelatedWire omit bila null', () {
    expect(eventContributionRelatedWire(null), isEmpty);
  });

  test('eventContributionRelatedWire kirim ref tanpa title', () {
    final wire = eventContributionRelatedWire(const [
      ContentRelatedLink(
        kind: 'place',
        id: '01PLC',
        title: 'Nama (UI saja)',
        slug: 'nama',
      ),
    ]);
    expect(wire.containsKey('related'), isTrue);
    expect(wire['related'], [
      {'kind': 'place', 'id': '01PLC', 'slug': 'nama'},
    ]);
  });

  test('eventContributionRelatedWire menerima array kosong', () {
    final wire = eventContributionRelatedWire(const []);
    expect(wire['related'], isEmpty);
  });

  test('EventContributionDraft.toBody tidak menyertakan related bila null', () {
    final body = EventContributionDraft(
      name: 'Pawai',
      description: 'Desk',
      categoryId: 'budaya-tradisi',
      startsAt: DateTime.utc(2026, 1, 1, 8),
      related: null,
    ).toBody();
    expect(body.containsKey('related'), isFalse);
  });
}