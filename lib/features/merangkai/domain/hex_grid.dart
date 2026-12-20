import 'dart:math' as math;
import 'dart:ui' show Offset;

const merangkaiRows = 6;
const merangkaiCols = 6;

class HexCoord {
  const HexCoord(this.r, this.c);
  final int r;
  final int c;
}

List<HexCoord> hexNeighbors(int r, int c) {
  final even = r.isEven;
  final deltas = even
      ? const [
          [-1, -1],
          [-1, 0],
          [0, -1],
          [0, 1],
          [1, -1],
          [1, 0],
        ]
      : const [
          [-1, 0],
          [-1, 1],
          [0, -1],
          [0, 1],
          [1, 0],
          [1, 1],
        ];
  final out = <HexCoord>[];
  for (final d in deltas) {
    final nr = r + d[0];
    final nc = c + d[1];
    if (nr >= 0 && nr < merangkaiRows && nc >= 0 && nc < merangkaiCols) {
      out.add(HexCoord(nr, nc));
    }
  }
  return out;
}

int cellIndex(int r, int c) => r * merangkaiCols + c;

HexCoord indexToCoord(int index) =>
    HexCoord(index ~/ merangkaiCols, index % merangkaiCols);

bool isAdjacent(HexCoord a, HexCoord b) {
  for (final n in hexNeighbors(a.r, a.c)) {
    if (n.r == b.r && n.c == b.c) return true;
  }
  return false;
}

bool isValidHexPath(List<HexCoord> cells) {
  if (cells.isEmpty) return false;
  final seen = <String>{};
  for (final cell in cells) {
    final key = '${cell.r},${cell.c}';
    if (seen.contains(key)) return false;
    seen.add(key);
    if (cell.r < 0 ||
        cell.r >= merangkaiRows ||
        cell.c < 0 ||
        cell.c >= merangkaiCols) {
      return false;
    }
  }
  for (var i = 1; i < cells.length; i++) {
    if (!isAdjacent(cells[i - 1], cells[i])) return false;
  }
  return true;
}

/// Pusat hex pointy-top untuk layout (size = radius).
Offset hexCenter(int r, int c, double size) {
  final width = math.sqrt(3) * size;
  final x = c * width + (r.isOdd ? width / 2 : 0) + width / 2;
  final y = r * size * 1.5 + size;
  return Offset(x, y);
}

HexCoord? hitTestHex(Offset local, double size) {
  var bestDist = double.infinity;
  HexCoord? best;
  for (var r = 0; r < merangkaiRows; r++) {
    for (var c = 0; c < merangkaiCols; c++) {
      final center = hexCenter(r, c, size);
      final d = (center - local).distance;
      if (d < bestDist) {
        bestDist = d;
        best = HexCoord(r, c);
      }
    }
  }
  if (bestDist > size * 1.1) return null;
  return best;
}