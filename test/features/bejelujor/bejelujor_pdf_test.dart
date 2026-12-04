import 'package:flutter_test/flutter_test.dart';
import 'package:pedigree_view/pedigree_view.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_pdf.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_descendant_book.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('descendantBook PDF menghasilkan byte %PDF', () async {
    final graph = BejelujorGraphSnapshot(
      tree: const BejelujorTree(
        id: 't',
        title: 'Tes',
        createdAt: '2026-01-01T00:00:00Z',
        updatedAt: '2026-01-01T00:00:00Z',
      ),
      persons: [
        BejelujorPerson(
          id: 'u',
          treeId: 't',
          name: 'Udin',
          sex: BejelujorSex.male,
          updatedAt: '2026-01-01T00:00:00Z',
        ),
      ],
      families: const [],
      children: const [],
      events: const [],
    );
    final md = BejelujorDescendantBook.toMarkdown(
      focusId: 'u',
      graph: graph,
    );
    final bytes = await BejelujorPdf.descendantBook(
      markdown: md,
      title: 'Keturunan Udin - silsilah keluarga',
    );
    expect(bytes.length, greaterThan(100));
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('fanChart PDF menghasilkan byte %PDF', () async {
    final pedigree = PedigreeGraphData(
      nodes: {
        'x': const PedigreeNodeData(id: 'x', primaryLabel: 'X'),
        'f': const PedigreeNodeData(id: 'f', primaryLabel: 'F'),
        'm': const PedigreeNodeData(id: 'm', primaryLabel: 'M'),
      },
      families: const [
        PedigreeFamilyData(id: 'p', partner1Id: 'f', partner2Id: 'm'),
      ],
      childLinks: const [
        PedigreeChildLinkData(familyId: 'p', personId: 'x'),
      ],
    );
    final layout = PedigreeFanLayout.build(
      graph: pedigree,
      focalPersonId: 'x',
      generations: 4,
    )!;
    final bytes = await BejelujorPdf.fanChart(
      layout: layout,
      graph: pedigree,
      title: 'Bagan kipas X',
    );
    expect(bytes.length, greaterThan(100));
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });
}
