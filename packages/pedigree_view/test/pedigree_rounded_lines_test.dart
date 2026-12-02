import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pedigree_view/src/layout/pedigree_layout_engine.dart';
import 'package:pedigree_view/src/widgets/pedigree_rounded_lines.dart';

double _length(Path path) =>
    path.computeMetrics().fold(0, (sum, m) => sum + m.length);

PedigreeSegment _seg(Offset a, Offset b) =>
    PedigreeSegment(a, b, parentIds: const ['p'], childIds: const ['c']);

void main() {
  test('tikungan L dipangkas dan diberi lengkung', () {
    final paths = pedigreeRoundedPaths([
      _seg(const Offset(0, 0), const Offset(0, 20)),
      _seg(const Offset(0, 20), const Offset(30, 20)),
    ]);
    // Garis tegak dipangkas radius 8, lengkung ikut di path pertama.
    expect(paths[0].getBounds().bottom, closeTo(20, 0.01));
    expect(_length(paths[1]), closeTo(30 - kPedigreeLineCornerRadius, 0.01));
  });

  test('radius mengecil di celah generasi yang sempit', () {
    final paths = pedigreeRoundedPaths([
      _seg(const Offset(0, 0), const Offset(0, 3)),
      _seg(const Offset(0, 3), const Offset(30, 3)),
    ]);
    expect(_length(paths[1]), closeTo(27, 0.01));
  });

  test('pertemuan T tetap siku', () {
    final paths = pedigreeRoundedPaths([
      _seg(const Offset(10, 0), const Offset(10, 20)),
      _seg(const Offset(0, 20), const Offset(30, 20)),
      _seg(const Offset(0, 20), const Offset(0, 40)),
    ]);
    expect(_length(paths[0]), closeTo(20, 0.01));
  });
}
