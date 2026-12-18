// Join + encoding AST map v1 di client (lihat docs/STATISTIC_AST_BOOK.md).

/// Tipe field encoding AST v1.
enum StatisticFieldType { year, intType, string }

StatisticFieldType? parseStatisticFieldType(Object? raw) {
  return switch (raw) {
    'year' => StatisticFieldType.year,
    'int' => StatisticFieldType.intType,
    'string' => StatisticFieldType.string,
    _ => null,
  };
}

String normalizeJoinValue(String raw, List<String> ops) {
  var out = raw;
  for (final op in ops) {
    switch (op) {
      case 'nfc':
        // ponytail: nama wilayah Latin NFC; String Dart cukup untuk match v1
        break;
      case 'trim':
        out = out.trim();
      case 'collapseSpace':
        out = out.replaceAll(RegExp(r'\s+'), ' ');
    }
  }
  return out;
}

/// Nilai sumbu X setelah parse menurut `encoding.x.type`.
sealed class StatisticXValue implements Comparable<StatisticXValue> {
  const StatisticXValue();

  String get dedupeKey;
  String get axisLabel;

  /// Posisi numerik di fl_chart (year/int = nilai; string = diisi chart lewat index).
  double? get plotNumber;
}

final class StatisticXYear extends StatisticXValue {
  const StatisticXYear(this.year);

  final int year;

  @override
  String get dedupeKey => 'y:$year';

  @override
  String get axisLabel => '$year';

  @override
  double get plotNumber => year.toDouble();

  @override
  int compareTo(StatisticXValue other) {
    if (other is StatisticXYear) return year.compareTo(other.year);
    return dedupeKey.compareTo(other.dedupeKey);
  }
}

final class StatisticXInt extends StatisticXValue {
  const StatisticXInt(this.value);

  final int value;

  @override
  String get dedupeKey => 'i:$value';

  @override
  String get axisLabel => '$value';

  @override
  double get plotNumber => value.toDouble();

  @override
  int compareTo(StatisticXValue other) {
    if (other is StatisticXInt) return value.compareTo(other.value);
    return dedupeKey.compareTo(other.dedupeKey);
  }
}

final class StatisticXString extends StatisticXValue {
  const StatisticXString(this.value);

  final String value;

  @override
  String get dedupeKey => 's:$value';

  @override
  String get axisLabel => value;

  @override
  double? get plotNumber => null;

  @override
  int compareTo(StatisticXValue other) {
    if (other is StatisticXString) return value.compareTo(other.value);
    return dedupeKey.compareTo(other.dedupeKey);
  }
}

/// Parse raw cell ke [StatisticXValue] menurut tipe AST. Null = kontrak gagal.
StatisticXValue? parseStatisticXValue(String raw, StatisticFieldType type) {
  switch (type) {
    case StatisticFieldType.year:
      if (!RegExp(r'^\d{4}$').hasMatch(raw)) return null;
      final n = int.parse(raw);
      if (n < 1900 || n > 2100) return null;
      return StatisticXYear(n);
    case StatisticFieldType.intType:
      if (!RegExp(r'^\d+$').hasMatch(raw)) return null;
      return StatisticXInt(int.parse(raw));
    case StatisticFieldType.string:
      if (raw.isEmpty) return null;
      return StatisticXString(raw);
  }
}

int? parseStatisticYInt(String raw) {
  if (!RegExp(r'^\d+$').hasMatch(raw)) return null;
  return int.parse(raw);
}

/// Titik chart setelah join ke satu kecamatan.
class StatisticChartPoint {
  const StatisticChartPoint({
    required this.x,
    required this.y,
    required this.seriesKey,
  });

  final StatisticXValue x;
  final int y;
  final String seriesKey;
}

class StatisticChartModel {
  const StatisticChartModel({
    required this.title,
    required this.xType,
    required this.xLabel,
    required this.yLabel,
    required this.yUnit,
    required this.seriesLabel,
    required this.points,
    required this.seriesKeys,
  });

  final String title;
  final StatisticFieldType xType;
  final String xLabel;
  final String yLabel;
  final String? yUnit;
  final String? seriesLabel;
  final List<StatisticChartPoint> points;
  final List<String> seriesKeys;
}

/// Gabung beberapa model (bandingkan kecamatan) jadi satu plot.
/// `seriesKey` jadi `{region} · {seri}` (atau nama region saja bila seri kosong).
StatisticChartModel? mergeStatisticChartModels({
  required String title,
  required List<({String regionLabel, StatisticChartModel model})> parts,
}) {
  if (parts.isEmpty) return null;
  final points = <StatisticChartPoint>[];
  final keys = <String>[];
  final first = parts.first.model;
  for (final part in parts) {
    for (final p in part.model.points) {
      final sk = p.seriesKey.isEmpty
          ? part.regionLabel
          : '${part.regionLabel} · ${p.seriesKey}';
      if (!keys.contains(sk)) keys.add(sk);
      points.add(
        StatisticChartPoint(x: p.x, y: p.y, seriesKey: sk),
      );
    }
  }
  if (points.isEmpty) return null;
  points.sort((a, b) {
    final c = a.seriesKey.compareTo(b.seriesKey);
    if (c != 0) return c;
    return a.x.compareTo(b.x);
  });
  return StatisticChartModel(
    title: title,
    xType: first.xType,
    xLabel: first.xLabel,
    yLabel: first.yLabel,
    yUnit: first.yUnit,
    seriesLabel: first.seriesLabel,
    points: points,
    seriesKeys: keys,
  );
}

class StatisticListColumn {
  const StatisticListColumn({
    required this.field,
    required this.type,
    required this.label,
  });

  final String field;
  final StatisticFieldType type;
  final String label;
}

class StatisticListTableModel {
  const StatisticListTableModel({
    required this.title,
    required this.columns,
    required this.rows,
  });

  final String title;
  final List<StatisticListColumn> columns;
  final List<Map<String, String>> rows;
}

String? _cellAsString(Map<String, dynamic> row, String field) {
  if (!row.containsKey(field)) return null;
  final v = row[field];
  if (v == null) return null;
  if (v is String) return v;
  if (v is num && v.isFinite) return '$v';
  return null;
}

/// Tabel daftar (output_kind `table` + `encoding.table_columns`), scope kabupaten.
StatisticListTableModel? buildListTableForKabupaten({
  required Map<String, dynamic> ast,
  required List<Map<String, dynamic>> rows,
  required String titleTemplate,
  String regionName = 'Kabupaten',
}) {
  final encoding = ast['encoding'];
  if (encoding is! Map) return null;
  final colsRaw = encoding['table_columns'];
  if (colsRaw is! List || colsRaw.isEmpty) return null;

  final columns = <StatisticListColumn>[];
  for (final raw in colsRaw) {
    if (raw is! Map) return null;
    final field = raw['field'];
    final label = raw['label'];
    final type = parseStatisticFieldType(raw['type']);
    if (field is! String || label is! String || type == null) return null;
    columns.add(StatisticListColumn(field: field, type: type, label: label));
  }

  final join = ast['join'];
  if (join is! Map) return null;
  final local = join['local'];
  if (local is! Map || local['entity'] != 'kabupaten') return null;

  final title = titleTemplate.contains('{name}')
      ? titleTemplate.replaceAll('{name}', regionName)
      : titleTemplate;

  final outRows = <Map<String, String>>[];
  var index = 0;
  for (final row in rows) {
    index += 1;
    final cells = <String, String>{};
    for (final col in columns) {
      if (col.field == 'no') {
        final raw = _cellAsString(row, 'no');
        cells[col.field] = raw ?? '$index';
        continue;
      }
      final raw = _cellAsString(row, col.field);
      if (raw == null) return null;
      cells[col.field] = raw;
    }
    outRows.add(cells);
  }
  if (outRows.isEmpty) return null;

  return StatisticListTableModel(
    title: title,
    columns: columns,
    rows: outRows,
  );
}

const kStatisticRenderableChartTypes = {
  'line',
  'bar_horizontal',
  'bar_vertical',
  'pie',
};

/// Encoding `x`+`y`(+`series`): boleh diganti tampilan antar tipe ini di mobile.
const kStatisticCartesianChartTypes = {
  'line',
  'bar_horizontal',
  'bar_vertical',
};

/// Filter rows ke [regionId] / [regionName]; bangun model chart.
/// Null = sembunyikan (join kosong, kontrak gagal, atau tipe belum didukung).
///
/// Pie: `encoding.slice` + `y`; opsional `x` (tahun) = 1 tahun → 1 pie,
/// potongan = nilai slice (mis. Laki-laki / Perempuan). Model: `x` = tahun,
/// `seriesKey` = label slice.
StatisticChartModel? buildChartForRegion({
  required Map<String, dynamic> ast,
  required List<Map<String, dynamic>> rows,
  required String regionId,
  required String regionName,
  String? regionCode,
  required String titleTemplate,
  required String chartType,
}) {
  if (!kStatisticRenderableChartTypes.contains(chartType)) return null;

  final reshape = ast['reshape'];
  if (reshape is! Map || reshape['op'] != 'identity') return null;

  final join = ast['join'];
  if (join is! Map) return null;
  final local = join['local'];
  final source = join['source'];
  if (local is! Map || source is! Map) return null;
  final entity = local['entity'];
  if (entity is! String) return null;
  final isKabupaten = entity == 'kabupaten';
  final isKecamatan = entity == 'kecamatan';
  final isDesa = entity == 'desa';
  if (!isKabupaten && !isKecamatan && !isDesa) return null;
  final localField = local['field'];
  final sourceField = source['field'];
  if (localField is! String || sourceField is! String) return null;

  final normalizeOps = <String>[
    for (final op in (join['normalize'] as List? ?? const []))
      if (op is String) op,
  ];

  final aliases = <({String from, String localId})>[
    for (final a in (join['aliases'] as List? ?? const []).whereType<Map>())
      if (a['from'] is String && a['localId'] is String)
        (from: a['from'] as String, localId: a['localId'] as String),
  ];

  final encoding = ast['encoding'];
  if (encoding is! Map) return null;

  final regionNameNorm = normalizeJoinValue(regionName, normalizeOps);
  final aliasFromNorm = {
    for (final a in aliases)
      if (a.localId == regionId) normalizeJoinValue(a.from, normalizeOps),
  };

  bool rowMatches(Map<String, dynamic> row) {
    if (isKabupaten) return true;
    final raw = _cellAsString(row, sourceField);
    if (raw == null) return false;
    final n = normalizeJoinValue(raw, normalizeOps);
    if (localField == 'name' && n == regionNameNorm) return true;
    if (localField == 'code' && regionCode != null && n == regionCode) return true;
    return aliasFromNorm.contains(n);
  }

  final matched = rows.where(rowMatches).toList();
  if (matched.isEmpty) return null;

  if (chartType == 'pie') {
    return _buildPieModel(
      encoding: encoding,
      matched: matched,
      regionName: regionName,
      titleTemplate: titleTemplate,
    );
  }

  final x = encoding['x'];
  final y = encoding['y'];
  if (x is! Map || y is! Map) return null;
  final xField = x['field'];
  final yField = y['field'];
  final xLabel = x['label'];
  final yLabel = y['label'];
  final xType = parseStatisticFieldType(x['type']);
  if (xField is! String ||
      yField is! String ||
      xLabel is! String ||
      yLabel is! String ||
      xType == null) {
    return null;
  }
  // Line/bar v1: Y selalu int (buku).
  if (y['type'] != 'int') return null;

  final series = encoding['series'];
  String? seriesField;
  String? seriesLabel;
  if (series is Map) {
    final f = series['field'];
    final l = series['label'];
    if (f is! String || l is! String) return null;
    seriesField = f;
    seriesLabel = l;
  }

  final points = <StatisticChartPoint>[];
  final seen = <String>{};

  for (final row in matched) {
    final xRaw = _cellAsString(row, xField);
    final yRaw = _cellAsString(row, yField);
    if (xRaw == null || yRaw == null) return null;
    final xVal = parseStatisticXValue(xRaw, xType);
    final yVal = parseStatisticYInt(yRaw);
    if (xVal == null || yVal == null) return null;
    final seriesKey = seriesField == null
        ? ''
        : (_cellAsString(row, seriesField) ?? '');
    final dedupe = '${xVal.dedupeKey}|$seriesKey';
    if (!seen.add(dedupe)) {
      // Dobel X+seri = sembunyikan chart (kontrak buku).
      return null;
    }
    points.add(
      StatisticChartPoint(x: xVal, y: yVal, seriesKey: seriesKey),
    );
  }

  if (points.isEmpty) return null;
  points.sort((a, b) {
    final c = a.seriesKey.compareTo(b.seriesKey);
    if (c != 0) return c;
    return a.x.compareTo(b.x);
  });

  final keys = <String>[];
  for (final p in points) {
    if (!keys.contains(p.seriesKey)) keys.add(p.seriesKey);
  }

  final titleName = regionName.isNotEmpty ? regionName : titleTemplate;
  return StatisticChartModel(
    title: titleTemplate.contains('{name}')
        ? titleTemplate.replaceAll('{name}', regionName)
        : titleName,
    xType: xType,
    xLabel: xLabel,
    yLabel: yLabel,
    yUnit: y['unit'] as String?,
    seriesLabel: seriesLabel,
    points: points,
    seriesKeys: keys,
  );
}

/// Pie: slice → seriesKey; x opsional (tahun) → 1 pie per tahun.
StatisticChartModel? _buildPieModel({
  required Map encoding,
  required List<Map<String, dynamic>> matched,
  required String regionName,
  required String titleTemplate,
}) {
  final slice = encoding['slice'];
  final y = encoding['y'];
  if (slice is! Map || y is! Map) return null;
  final sliceField = slice['field'];
  final sliceLabel = slice['label'];
  final yField = y['field'];
  final yLabel = y['label'];
  if (sliceField is! String ||
      sliceLabel is! String ||
      yField is! String ||
      yLabel is! String) {
    return null;
  }
  if (y['type'] != 'int') return null;
  final sliceType = parseStatisticFieldType(slice['type']);
  if (sliceType == null) return null;

  final xRawEnc = encoding['x'];
  String? xField;
  String xLabel = '';
  StatisticFieldType xType = StatisticFieldType.string;
  if (xRawEnc is Map) {
    final f = xRawEnc['field'];
    final l = xRawEnc['label'];
    final t = parseStatisticFieldType(xRawEnc['type']);
    if (f is! String || l is! String || t == null) return null;
    xField = f;
    xLabel = l;
    xType = t;
  }

  final points = <StatisticChartPoint>[];
  final seen = <String>{};

  for (final row in matched) {
    final sliceRaw = _cellAsString(row, sliceField);
    final yRaw = _cellAsString(row, yField);
    if (sliceRaw == null || yRaw == null) return null;
    final sliceVal = parseStatisticXValue(sliceRaw, sliceType);
    final yVal = parseStatisticYInt(yRaw);
    if (sliceVal == null || yVal == null) return null;
    final seriesKey = sliceVal.axisLabel;
    if (seriesKey.isEmpty) return null;

    final StatisticXValue xVal;
    if (xField == null) {
      xVal = const StatisticXString('_');
    } else {
      final xr = _cellAsString(row, xField);
      if (xr == null) return null;
      final parsed = parseStatisticXValue(xr, xType);
      if (parsed == null) return null;
      xVal = parsed;
    }

    final dedupe = '${xVal.dedupeKey}|$seriesKey';
    if (!seen.add(dedupe)) return null;
    points.add(
      StatisticChartPoint(x: xVal, y: yVal, seriesKey: seriesKey),
    );
  }

  if (points.isEmpty) return null;
  points.sort((a, b) {
    final c = a.x.compareTo(b.x);
    if (c != 0) return c;
    return a.seriesKey.compareTo(b.seriesKey);
  });

  final keys = <String>[];
  for (final p in points) {
    if (!keys.contains(p.seriesKey)) keys.add(p.seriesKey);
  }

  final titleName = regionName.isNotEmpty ? regionName : titleTemplate;
  return StatisticChartModel(
    title: titleTemplate.contains('{name}')
        ? titleTemplate.replaceAll('{name}', regionName)
        : titleName,
    xType: xField == null ? StatisticFieldType.string : xType,
    xLabel: xField == null ? sliceLabel : xLabel,
    yLabel: yLabel,
    yUnit: y['unit'] as String?,
    seriesLabel: sliceLabel,
    points: points,
    seriesKeys: keys,
  );
}

/// Alias lama - sama dengan [buildChartForRegion].
StatisticChartModel? buildLineChartForRegion({
  required Map<String, dynamic> ast,
  required List<Map<String, dynamic>> rows,
  required String regionId,
  required String regionName,
  required String titleTemplate,
  required String chartType,
}) => buildChartForRegion(
  ast: ast,
  rows: rows,
  regionId: regionId,
  regionName: regionName,
  titleTemplate: titleTemplate,
  chartType: chartType,
);
