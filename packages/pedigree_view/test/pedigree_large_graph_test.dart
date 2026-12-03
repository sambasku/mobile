import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pedigree_view/pedigree_view.dart';

PedigreeGraphData _buildLargeTree({required int targetPersons}) {
  final nodes = <String, PedigreeNodeData>{};
  final families = <PedigreeFamilyData>[];
  final childLinks = <PedigreeChildLinkData>[];

  var nextId = 1;
  String addPerson(String label) {
    final id = 'p$nextId';
    nextId++;
    nodes[id] = PedigreeNodeData(id: id, primaryLabel: label);
    return id;
  }

  final rootA = addPerson('Root A');
  final rootB = addPerson('Root B');
  var famIdx = 1;
  var currentCouples = <(String, String)>[(rootA, rootB)];
  families.add(
    PedigreeFamilyData(
      id: 'f${famIdx++}',
      partner1Id: rootA,
      partner2Id: rootB,
    ),
  );

  // Setiap pasangan punya 2-3 anak; tiap anak menikah dan melanjutkan cabang.
  var coupleCursor = 0;
  while (nodes.length < targetPersons && coupleCursor < currentCouples.length) {
    final famId = families[coupleCursor].id;
    coupleCursor++;
    final kidsCount = 3;
    for (var k = 0; k < kidsCount && nodes.length < targetPersons; k++) {
      final child = addPerson('Orang $nextId');
      childLinks.add(PedigreeChildLinkData(familyId: famId, personId: child));
      if (nodes.length < targetPersons) {
        final spouse = addPerson('Pasangan $nextId');
        final nextFamId = 'f${famIdx++}';
        families.add(
          PedigreeFamilyData(
            id: nextFamId,
            partner1Id: child,
            partner2Id: spouse,
          ),
        );
        currentCouples.add((child, spouse));
      }
    }
  }

  return PedigreeGraphData(
    nodes: nodes,
    families: families,
    childLinks: childLinks,
  );
}

void main() {
  test('1500 orang: visibility + layout selesai cepat', () {
    final graph = _buildLargeTree(targetPersons: 1500);
    expect(graph.nodes.length, greaterThanOrEqualTo(1500));

    final sw = Stopwatch()..start();
    final view = PedigreeFocalVisibility.compute(
      graph: graph,
      focalPersonId: 'p1',
    );
    final sub = PedigreeFocalVisibility.subgraph(
      graph: graph,
      visiblePersonIds: view.visiblePersonIds,
    );
    final layout = PedigreeLayoutEngine.build(graph: sub, focalPersonId: 'p1');
    sw.stop();

    expect(layout, isNotNull);
    expect(layout!.nodeTopLeft.length, sub.nodes.length);
    // Target jauh di bawah 2 detik bahkan di debug VM.
    expect(sw.elapsedMilliseconds, lessThan(2000));
  });

  testWidgets('viewport culling & LOD overview membatasi jumlah widget node', (
    tester,
  ) async {
    final graph = _buildLargeTree(targetPersons: 600);
    final layout = PedigreeLayoutEngine.build(
      graph: graph,
      focalPersonId: 'p1',
    )!;
    final transform = TransformationController();
    final selection = ValueNotifier<String?>(null);
    addTearDown(() {
      transform.dispose();
      selection.dispose();
    });

    final builtIds = <String>{};
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 400,
          height: 800,
          child: PedigreeInteractiveCanvas(
            graph: graph,
            focalPersonId: 'p1',
            layout: layout,
            theme: PedigreeViewTheme.material(ThemeData.light()),
            transform: transform,
            selectionListenable: selection,
            onTogglePersonSelected: (id) =>
                selection.value = selection.value == id ? null : id,
            nodeBuilder: (context, node) {
              builtIds.add(node.personId);
              return SizedBox(
                width: kPedigreeNodeWidth,
                height: kPedigreeNodeHeight,
                child: Text(node.person.primaryLabel),
              );
            },
          ),
        ),
      ),
    );

    // Di skala 1.0, hanya sebagian kecil dari 600 node yang dipasang di viewport.
    expect(builtIds.length, lessThan(120));

    // Zoom-out jauh ke bawah ambang LOD (0.15 < 0.2): semua kartu digambar
    // lewat CustomPainter, 0 node widget dipasang saat belum ada seleksi.
    builtIds.clear();
    transform.value = Matrix4.diagonal3Values(0.15, 0.15, 1.0);
    await tester.pump();
    expect(builtIds, isEmpty);

    // Saat satu node dipilih di mode overview, hanya 1 widget (node terpilih)
    // yang dipasang supaya toolbar tetap interaktif.
    selection.value = 'p1';
    await tester.pump();
    expect(builtIds, {'p1'});
  });
}
