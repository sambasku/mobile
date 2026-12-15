import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';
import 'package:sambasku_mobile/features/bejelujor/presentation/pedigree/bejelujor_pedigree_graph_adapter.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

void main() {
  test('adapter: dateFrom tanpa dateText isi age + birth label', () {
    final l10n = lookupAppLocalizations(const Locale('id'));
    final birthYear = DateTime.now().year - 30;
    final snapshot = BejelujorGraphSnapshot(
      tree: BejelujorTree(
        id: 't1',
        title: 'Test',
        createdAt: '2026-01-01T00:00:00.000Z',
        updatedAt: '2026-01-01T00:00:00.000Z',
        focalPersonId: 'p1',
      ),
      persons: [
        BejelujorPerson(
          id: 'p1',
          treeId: 't1',
          name: 'Ana',
          sex: BejelujorSex.female,
          isLiving: true,
          updatedAt: '2026-01-01T00:00:00.000Z',
        ),
      ],
      families: const [],
      children: const [],
      events: [
        BejelujorEvent(
          id: 'e1',
          treeId: 't1',
          personId: 'p1',
          type: BejelujorEventType.birth,
          dateFrom: '$birthYear-01-01',
          dateKind: BejelujorDateKind.exact,
          dateText: null,
          updatedAt: '2026-01-01T00:00:00.000Z',
        ),
      ],
    );

    final graph = bejelujorToPedigreeGraphData(snapshot, l10n);
    final node = graph.nodes['p1']!;
    expect(node.ageLabel, isNotNull);
    expect(node.ageLabel, contains('30'));
    expect(node.birthDateLabel, '1 Jan $birthYear');
  });
}
