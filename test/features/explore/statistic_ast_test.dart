import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/explore/domain/statistic_ast.dart';

void main() {
  Map<String, dynamic> astWithXType(String xType, {String field = 'tahun'}) => {
    'reshape': {'op': 'identity'},
    'join': {
      'local': {'entity': 'kecamatan', 'field': 'name'},
      'source': {'field': 'uraian'},
      'normalize': ['nfc', 'trim', 'collapseSpace'],
      'aliases': [
        {'from': 'Slakau Tmr', 'localId': '01KECSELATIMUR'},
      ],
    },
    'encoding': {
      'x': {'field': field, 'type': xType, 'label': 'X'},
      'y': {
        'field': 'jumlah',
        'type': 'int',
        'label': 'Jumlah',
        'unit': 'Orang',
      },
      'series': {
        'field': 'keterangan',
        'type': 'string',
        'label': 'Jenis kelamin',
      },
    },
  };

  final rows = [
    {
      'uraian': 'Selakau Timur',
      'keterangan': 'Laki-laki',
      'jumlah': '100',
      'tahun': '2024',
    },
    {
      'uraian': 'Selakau Timur',
      'keterangan': 'Perempuan',
      'jumlah': '90',
      'tahun': '2024',
    },
    {
      'uraian': 'Galing',
      'keterangan': 'Laki-laki',
      'jumlah': '200',
      'tahun': '2024',
    },
    {
      'uraian': 'Slakau Tmr',
      'keterangan': 'Laki-laki',
      'jumlah': '50',
      'tahun': '2023',
    },
  ];

  test('join by name keeps only current kecamatan', () {
    final model = buildLineChartForRegion(
      ast: astWithXType('year'),
      rows: rows,
      regionId: '01KECSELATIMUR',
      regionName: 'Selakau Timur',
      titleTemplate: 'Penduduk Kec. {name}',
      chartType: 'line',
    );
    expect(model, isNotNull);
    expect(model!.title, 'Penduduk Kec. Selakau Timur');
    expect(model.xType, StatisticFieldType.year);
    expect(model.points.length, 3);
    expect(model.seriesKeys, ['Laki-laki', 'Perempuan']);
    expect(model.seriesLabel, 'Jenis kelamin');
    expect(model.points.first.x, isA<StatisticXYear>());
    final y2024 = {
      for (final p in model.points)
        if (p.x is StatisticXYear && (p.x as StatisticXYear).year == 2024)
          p.seriesKey: p.y,
    };
    expect(y2024['Laki-laki'], 100);
    expect(y2024['Perempuan'], 90);
  });

  test('other kecamatan rows dropped', () {
    final model = buildLineChartForRegion(
      ast: astWithXType('year'),
      rows: rows,
      regionId: '01KECGALING',
      regionName: 'Galing',
      titleTemplate: 'Penduduk Kec. {name}',
      chartType: 'line',
    );
    expect(model, isNotNull);
    expect(model!.points.length, 1);
    expect(model.points.first.y, 200);
  });

  test('duplicate x+series hides chart', () {
    final dup = [
      ...rows.where((r) => r['uraian'] == 'Galing'),
      {
        'uraian': 'Galing',
        'keterangan': 'Laki-laki',
        'jumlah': '201',
        'tahun': '2024',
      },
    ];
    final model = buildLineChartForRegion(
      ast: astWithXType('year'),
      rows: dup,
      regionId: '01KECGALING',
      regionName: 'Galing',
      titleTemplate: 'x',
      chartType: 'line',
    );
    expect(model, isNull);
  });

  test('x type int parses digit field', () {
    final model = buildLineChartForRegion(
      ast: astWithXType('int', field: 'tahun'),
      rows: [
        {
          'uraian': 'Galing',
          'keterangan': 'Laki-laki',
          'jumlah': '10',
          'tahun': '1',
        },
        {
          'uraian': 'Galing',
          'keterangan': 'Laki-laki',
          'jumlah': '20',
          'tahun': '2',
        },
      ],
      regionId: '01KECGALING',
      regionName: 'Galing',
      titleTemplate: 'T',
      chartType: 'line',
    );
    expect(model, isNotNull);
    expect(model!.xType, StatisticFieldType.intType);
    expect(model.points.map((p) => (p.x as StatisticXInt).value), [1, 2]);
  });

  test('x type string uses categorical values', () {
    final model = buildLineChartForRegion(
      ast: {
        'reshape': {'op': 'identity'},
        'join': {
          'local': {'entity': 'kecamatan', 'field': 'name'},
          'source': {'field': 'uraian'},
          'normalize': ['trim'],
          'aliases': <Map<String, String>>[],
        },
        'encoding': {
          'x': {'field': 'bulan', 'type': 'string', 'label': 'Bulan'},
          'y': {'field': 'jumlah', 'type': 'int', 'label': 'Jumlah'},
        },
      },
      rows: [
        {'uraian': 'Galing', 'bulan': 'Jan', 'jumlah': '3'},
        {'uraian': 'Galing', 'bulan': 'Feb', 'jumlah': '5'},
      ],
      regionId: '01KECGALING',
      regionName: 'Galing',
      titleTemplate: 'T',
      chartType: 'line',
    );
    expect(model, isNotNull);
    expect(model!.xType, StatisticFieldType.string);
    expect(
      model.points.map((p) => (p.x as StatisticXString).value).toList(),
      ['Feb', 'Jan'], // sorted by string compare
    );
  });

  test('normalize collapseSpace', () {
    expect(
      normalizeJoinValue('  Selakau   Timur  ', ['trim', 'collapseSpace']),
      'Selakau Timur',
    );
  });

  test('mergeStatisticChartModels prefixes series with region', () {
    final a = buildChartForRegion(
      ast: astWithXType('year'),
      rows: rows,
      regionId: '01KECSELATIMUR',
      regionName: 'Selakau Timur',
      titleTemplate: 'T {name}',
      chartType: 'line',
    )!;
    final b = buildChartForRegion(
      ast: astWithXType('year'),
      rows: rows,
      regionId: '01KECGALING',
      regionName: 'Galing',
      titleTemplate: 'T {name}',
      chartType: 'line',
    )!;
    final merged = mergeStatisticChartModels(
      title: 'Banding',
      parts: [
        (regionLabel: 'Selakau Timur', model: a),
        (regionLabel: 'Galing', model: b),
      ],
    );
    expect(merged, isNotNull);
    expect(merged!.title, 'Banding');
    expect(
      merged.seriesKeys.any((k) => k.startsWith('Selakau Timur · ')),
      isTrue,
    );
    expect(merged.seriesKeys.any((k) => k.startsWith('Galing · ')), isTrue);
  });

  test('cartesian family shares renderable set', () {
    expect(
      kStatisticCartesianChartTypes,
      {'line', 'bar_horizontal', 'bar_vertical'},
    );
    expect(
      kStatisticCartesianChartTypes
          .difference(kStatisticRenderableChartTypes),
      isEmpty,
    );
  });

  test('bar_horizontal builds same series model as line', () {
    final model = buildChartForRegion(
      ast: astWithXType('year'),
      rows: rows,
      regionId: '01KECSELATIMUR',
      regionName: 'Selakau Timur',
      titleTemplate: 'Penduduk Kec. {name}',
      chartType: 'bar_horizontal',
    );
    expect(model, isNotNull);
    expect(model!.seriesKeys, ['Laki-laki', 'Perempuan']);
    expect(model.points.length, 3);
  });

  test('pie: one year one pie, slices from keterangan', () {
    final model = buildChartForRegion(
      ast: {
        'reshape': {'op': 'identity'},
        'join': {
          'local': {'entity': 'kecamatan', 'field': 'name'},
          'source': {'field': 'uraian'},
          'normalize': ['nfc', 'trim', 'collapseSpace'],
          'aliases': [
            {'from': 'Slakau Tmr', 'localId': '01KECSELATIMUR'},
          ],
        },
        'encoding': {
          'x': {'field': 'tahun', 'type': 'year', 'label': 'Tahun'},
          'slice': {
            'field': 'keterangan',
            'type': 'string',
            'label': 'Jenis kelamin',
          },
          'y': {
            'field': 'jumlah',
            'type': 'int',
            'label': 'Jumlah',
            'unit': 'Orang',
          },
        },
      },
      rows: [
        ...rows,
        {
          'uraian': 'Selakau Timur',
          'keterangan': 'Laki-laki',
          'jumlah': '110',
          'tahun': '2025',
        },
        {
          'uraian': 'Selakau Timur',
          'keterangan': 'Perempuan',
          'jumlah': '95',
          'tahun': '2025',
        },
      ],
      regionId: '01KECSELATIMUR',
      regionName: 'Selakau Timur',
      titleTemplate: 'Penduduk Kec. {name}',
      chartType: 'pie',
    );
    expect(model, isNotNull);
    expect(model!.seriesKeys, ['Laki-laki', 'Perempuan']);
    expect(model.seriesLabel, 'Jenis kelamin');
    expect(model.xType, StatisticFieldType.year);
    final years = {
      for (final p in model.points)
        if (p.x is StatisticXYear) (p.x as StatisticXYear).year,
    };
    expect(years, {2023, 2024, 2025});
    final y2024 = {
      for (final p in model.points)
        if (p.x is StatisticXYear && (p.x as StatisticXYear).year == 2024)
          p.seriesKey: p.y,
    };
    expect(y2024['Laki-laki'], 100);
    expect(y2024['Perempuan'], 90);
  });

  test('effectiveStatisticOutputKind: payload markdown bila DB chart', () {
    final kind = effectiveStatisticOutputKind(
      outputKind: 'chart',
      ast: {
        'encoding': {
          'y': {'field': '_', 'type': 'string', 'label': '-'},
        },
        'payload': {'markdown': '# Judul'},
      },
    );
    expect(kind, 'markdown');
  });
}
