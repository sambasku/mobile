import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_data_health.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_event_date.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';

void main() {
  final now = DateTime(2026, 12, 5);

  BejelujorGraphSnapshot empty() => const BejelujorGraphSnapshot(
    tree: BejelujorTree(
      id: 't',
      title: 'X',
      createdAt: '2026-01-01',
      updatedAt: '2026-01-01',
    ),
    persons: [],
    families: [],
    children: [],
    events: [],
  );

  test('tree kosong = 0', () {
    final report = scoreBejelujorDataHealth(empty(), now: now);
    expect(report.total, 0);
  });

  test('nama lengkap + tanggal + solo = skor tinggi', () {
    final graph = BejelujorGraphSnapshot(
      tree: const BejelujorTree(
        id: 't',
        title: 'X',
        createdAt: '2026-01-01',
        updatedAt: '2026-01-01',
      ),
      persons: const [
        BejelujorPerson(
          id: 'p1',
          treeId: 't',
          name: 'Ayu Sambas',
          given: 'Ayu',
          surname: 'Sambas',
          sex: BejelujorSex.female,
          isLiving: true,
          updatedAt: '2026-01-01',
        ),
      ],
      families: const [],
      children: const [],
      events: [
        BejelujorEvent(
          id: 'e1',
          treeId: 't',
          personId: 'p1',
          type: BejelujorEventType.birth,
          dateKind: BejelujorDateKind.exact,
          dateFrom: '1990-01-02',
          updatedAt: '2026-01-01',
        ),
      ],
    );
    final report = scoreBejelujorDataHealth(graph, now: now);
    expect(report.dims.firstWhere((d) => d.id == BejelujorDataHealthDim.name).score, 100);
    expect(report.dims.firstWhere((d) => d.id == BejelujorDataHealthDim.dates).score, 100);
    expect(report.dims.firstWhere((d) => d.id == BejelujorDataHealthDim.connectivity).score, 100);
    expect(report.dims.firstWhere((d) => d.id == BejelujorDataHealthDim.privacy).score, 100);
    expect(report.total, greaterThanOrEqualTo(90));
  });

  test('nama tanpa given/surname = name 0', () {
    const graph = BejelujorGraphSnapshot(
      tree: BejelujorTree(
        id: 't',
        title: 'X',
        createdAt: '2026-01-01',
        updatedAt: '2026-01-01',
      ),
      persons: [
        BejelujorPerson(
          id: 'p1',
          treeId: 't',
          name: 'Ayu',
          sex: BejelujorSex.female,
          isLiving: true,
          updatedAt: '2026-01-01',
        ),
      ],
      families: [],
      children: [],
      events: [],
    );
    final report = scoreBejelujorDataHealth(graph, now: now);
    expect(report.dims.firstWhere((d) => d.id == BejelujorDataHealthDim.name).score, 0);
  });

  test('wafat sebelum lahir menurunkan skor usia', () {
    final graph = BejelujorGraphSnapshot(
      tree: const BejelujorTree(
        id: 't',
        title: 'X',
        createdAt: '2026-01-01',
        updatedAt: '2026-01-01',
      ),
      persons: const [
        BejelujorPerson(
          id: 'p1',
          treeId: 't',
          name: 'X',
          given: 'A',
          surname: 'B',
          sex: BejelujorSex.male,
          isLiving: false,
          updatedAt: '2026-01-01',
        ),
      ],
      families: const [],
      children: const [],
      events: [
        BejelujorEvent(
          id: 'b',
          treeId: 't',
          personId: 'p1',
          type: BejelujorEventType.birth,
          dateFrom: '2000-01-01',
          updatedAt: '2026-01-01',
        ),
        BejelujorEvent(
          id: 'd',
          treeId: 't',
          personId: 'p1',
          type: BejelujorEventType.death,
          dateFrom: '1990-01-01',
          updatedAt: '2026-01-01',
        ),
      ],
    );
    final report = scoreBejelujorDataHealth(graph, now: now);
    expect(
      report.dims.firstWhere((d) => d.id == BejelujorDataHealthDim.age).score,
      lessThan(100),
    );
  });
}
