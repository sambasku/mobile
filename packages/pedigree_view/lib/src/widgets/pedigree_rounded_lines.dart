import 'dart:math' as math;
import 'dart:ui';

import '../layout/pedigree_layout_engine.dart';

/// Radius maksimum tikungan siku. Dibatasi panjang segmen, jadi di celah
/// generasi yang sempit tikungannya ikut mengecil.
const double kPedigreeLineCornerRadius = 8;

/// Satu path per segmen: garis lurus yang dipangkas di tikungan L, plus
/// lengkung kecil di tikungan itu. Pertemuan T (bus ke banyak anak) tetap siku.
List<Path> pedigreeRoundedPaths(
  List<PedigreeSegment> segments, {
  double radius = kPedigreeLineCornerRadius,
}) {
  String familyOf(PedigreeSegment s) =>
      '${s.parentIds.join(',')}|${s.childIds.join(',')}|'
      '${s.spouseIds.join(',')}|${s.dissolved}';
  String pointKey(Offset p) =>
      '${(p.dx * 100).round()}:${(p.dy * 100).round()}';
  bool horizontal(PedigreeSegment s) => (s.a.dy - s.b.dy).abs() < 0.01;
  double length(PedigreeSegment s) => (s.b - s.a).distance;

  final ends = <String, List<int>>{};
  final byFamily = <String, List<int>>{};
  for (var i = 0; i < segments.length; i++) {
    final s = segments[i];
    if (length(s) < 0.01) continue;
    final family = familyOf(s);
    byFamily.putIfAbsent(family, () => []).add(i);
    ends.putIfAbsent('$family@${pointKey(s.a)}', () => []).add(i);
    ends.putIfAbsent('$family@${pointKey(s.b)}', () => []).add(i);
  }

  bool passesThrough(String family, Offset p, int a, int b) {
    for (final i in byFamily[family] ?? const <int>[]) {
      if (i == a || i == b) continue;
      final s = segments[i];
      final onX =
          p.dx >= math.min(s.a.dx, s.b.dx) - 0.01 &&
          p.dx <= math.max(s.a.dx, s.b.dx) + 0.01;
      final onY =
          p.dy >= math.min(s.a.dy, s.b.dy) - 0.01 &&
          p.dy <= math.max(s.a.dy, s.b.dy) + 0.01;
      if (onX && onY) return true;
    }
    return false;
  }

  // Tikungan L: (titik, segmen a, segmen b).
  final corners = <({Offset at, int first, int second})>[];
  final cornerCount = List<int>.filled(segments.length, 0);
  for (final entry in ends.entries) {
    if (entry.value.length != 2) continue;
    final first = entry.value[0];
    final second = entry.value[1];
    if (horizontal(segments[first]) == horizontal(segments[second])) continue;
    final s = segments[first];
    final other = segments[second];
    final at =
        (s.a - other.a).distance < 0.02 || (s.a - other.b).distance < 0.02
        ? s.a
        : s.b;
    final family = entry.key.substring(0, entry.key.lastIndexOf('@'));
    if (passesThrough(family, at, first, second)) continue;
    corners.add((at: at, first: first, second: second));
    cornerCount[first]++;
    cornerCount[second]++;
  }

  double room(int i) {
    final len = length(segments[i]);
    return cornerCount[i] > 1 ? len / 2 : len;
  }

  final trimStart = List<double>.filled(segments.length, 0);
  final trimEnd = List<double>.filled(segments.length, 0);
  final arcs = List<List<(Offset, Offset, Offset)>>.generate(
    segments.length,
    (_) => [],
  );
  for (final corner in corners) {
    final r = math.min(
      radius,
      math.min(room(corner.first), room(corner.second)),
    );
    if (r < 0.5) continue;
    Offset away(int i) {
      final s = segments[i];
      final far = (s.a - corner.at).distance < 0.02 ? s.b : s.a;
      final d = far - corner.at;
      return d / d.distance;
    }

    final from = corner.at + away(corner.first) * r;
    final to = corner.at + away(corner.second) * r;
    for (final i in [corner.first, corner.second]) {
      if ((segments[i].a - corner.at).distance < 0.02) {
        trimStart[i] = r;
      } else {
        trimEnd[i] = r;
      }
    }
    arcs[corner.first].add((from, corner.at, to));
  }

  return [
    for (var i = 0; i < segments.length; i++)
      () {
        final s = segments[i];
        final path = Path();
        final len = length(s);
        if (len < 0.01) return path..moveTo(s.a.dx, s.a.dy);
        final dir = (s.b - s.a) / len;
        final start = s.a + dir * trimStart[i];
        final end = s.b - dir * trimEnd[i];
        path
          ..moveTo(start.dx, start.dy)
          ..lineTo(end.dx, end.dy);
        for (final (from, control, to) in arcs[i]) {
          path
            ..moveTo(from.dx, from.dy)
            ..quadraticBezierTo(control.dx, control.dy, to.dx, to.dy);
        }
        return path;
      }(),
  ];
}
