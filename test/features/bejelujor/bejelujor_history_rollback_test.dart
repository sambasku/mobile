import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_history.dart';

void main() {
  test('create → delete', () {
    final op = reverseOpFromHistory(
      const BejelujorHistoryItem(
        id: 'h1',
        entity: 'person',
        entityId: '01BJPERSON0000000000000001',
        rev: 2,
        op: 'create',
        before: null,
        after: {'name': 'Baru'},
        actorUserId: 'u1',
        at: '2026-12-04T00:00:00.000Z',
      ),
      baseRev: 2,
    );
    expect(op?.action, 'delete');
    expect(op?.id, '01BJPERSON0000000000000001');
  });

  test('update → upsert dari before', () {
    final op = reverseOpFromHistory(
      const BejelujorHistoryItem(
        id: 'h2',
        entity: 'person',
        entityId: '01BJPERSON0000000000000001',
        rev: 3,
        op: 'update',
        before: {'name': 'Lama', 'sex': 'M'},
        after: {'name': 'Baru', 'sex': 'M'},
        actorUserId: 'u1',
        at: '2026-12-04T00:00:00.000Z',
      ),
      baseRev: 3,
    );
    expect(op?.action, 'upsert');
    expect(op?.fields?['name'], 'Lama');
  });
}
