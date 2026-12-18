import 'package:dio/dio.dart';

/// Client publik statistik Open Data (`GET /api/v1/statistics`).
class StatisticsApi {
  StatisticsApi(this._dio);

  final Dio _dio;

  static const listPath = '/api/v1/statistics';

  /// Satu halaman daftar master enabled. [q] dicari di server; [before] =
  /// `next_cursor` halaman sebelumnya (mobile#506).
  Future<StatisticListPage> listPage({
    String? geoScope,
    String? q,
    String? before,
    int limit = 20,
  }) async {
    final res = await _dio.get<dynamic>(
      listPath,
      queryParameters: {
        if (geoScope != null && geoScope.isNotEmpty) 'geo_scope': geoScope,
        if (q != null && q.isNotEmpty) 'q': q,
        'before': ?before,
        'limit': limit,
      },
      options: Options(receiveTimeout: const Duration(seconds: 15)),
    );
    final data = _dataMap(res.data);
    final items = data['items'];
    return StatisticListPage(
      items: items is! List
          ? const []
          : [
              for (final raw in items.whereType<Map>())
                ?StatisticListItem.tryParse(Map<String, dynamic>.from(raw)),
            ],
      nextCursor: data['next_cursor'] as String?,
    );
  }

  Future<StatisticDetail> getBySlug(String slug) async {
    final res = await _dio.get<dynamic>(
      '$listPath/$slug',
      options: Options(receiveTimeout: const Duration(seconds: 20)),
    );
    final data = _dataMap(res.data);
    return StatisticDetail.parse(data);
  }

  /// Beacon view internal (mobile#498): unik per pembaca per hari + total buka.
  Future<void> recordView(String slug) async {
    await _dio.post<dynamic>(
      '$listPath/${Uri.encodeComponent(slug)}/view',
      options: Options(sendTimeout: const Duration(seconds: 5)),
    );
  }

  static Map<String, dynamic> _dataMap(Object? body) {
    if (body is! Map) {
      throw StateError('Body statistics API bukan object');
    }
    final data = body['data'];
    if (data is! Map) {
      throw StateError('Field data statistics API tidak valid');
    }
    return Map<String, dynamic>.from(data);
  }
}

class StatisticListPage {
  const StatisticListPage({required this.items, this.nextCursor});

  final List<StatisticListItem> items;
  final String? nextCursor;
}

class StatisticProviderCredit {
  const StatisticProviderCredit({
    required this.name,
    required this.url,
    this.logoUrl,
    this.description,
  });

  final String name;
  final String url;
  final String? logoUrl;
  final String? description;

  static StatisticProviderCredit? tryParse(Map<String, dynamic>? raw) {
    if (raw == null) return null;
    final name = raw['name'];
    final url = raw['url'];
    if (name is! String || name.isEmpty || url is! String || url.isEmpty) {
      return null;
    }
    return StatisticProviderCredit(
      name: name,
      url: url,
      logoUrl: raw['logo_url'] as String?,
      description: raw['description'] as String?,
    );
  }
}

class StatisticListItem {
  const StatisticListItem({
    required this.slug,
    required this.geoScope,
    required this.outputKind,
    required this.chartType,
    required this.mapVersion,
    required this.metadataTitle,
    required this.titleTemplate,
    required this.provider,
  });

  final String slug;
  final String geoScope;
  final String outputKind;
  final String chartType;
  final int mapVersion;
  final String metadataTitle;
  final String titleTemplate;
  final StatisticProviderCredit provider;

  static StatisticListItem? tryParse(Map<String, dynamic> raw) {
    final slug = raw['slug'];
    final geoScope = raw['geo_scope'] as String? ?? 'kecamatan';
    final outputKind = raw['output_kind'] as String? ?? 'chart';
    final chartType = raw['chart_type'];
    final mapVersion = raw['map_version'];
    final metadataTitle = raw['metadata_title'];
    final titleTemplate = raw['title_template'];
    final provider = StatisticProviderCredit.tryParse(
      raw['provider'] is Map
          ? Map<String, dynamic>.from(raw['provider'] as Map)
          : null,
    );
    if (slug is! String ||
        slug.isEmpty ||
        chartType is! String ||
        mapVersion is! num ||
        metadataTitle is! String ||
        titleTemplate is! String ||
        provider == null) {
      return null;
    }
    return StatisticListItem(
      slug: slug,
      geoScope: geoScope,
      outputKind: outputKind,
      chartType: chartType,
      mapVersion: mapVersion.toInt(),
      metadataTitle: metadataTitle,
      titleTemplate: titleTemplate,
      provider: provider,
    );
  }
}

sealed class StatisticDetail {
  const StatisticDetail({required this.slug});

  final String slug;

  static StatisticDetail parse(Map<String, dynamic> raw) {
    final slug = raw['slug'];
    if (slug is! String || slug.isEmpty) {
      throw StateError('Slug statistik tidak valid');
    }
    final enabled = raw['enabled'] == true;
    if (!enabled) {
      return StatisticDetailDisabled(
        slug: slug,
        reason: (raw['reason'] as String?) ?? 'DISABLED',
      );
    }
    final geoScope = raw['geo_scope'] as String? ?? 'kecamatan';
    final outputKind = raw['output_kind'] as String? ?? 'chart';
    final chartType = raw['chart_type'];
    final mapVersion = raw['map_version'];
    final metadataTitle = raw['metadata_title'];
    final titleTemplate = raw['title_template'];
    final originUrl = raw['origin_url'];
    final provider = StatisticProviderCredit.tryParse(
      raw['provider'] is Map
          ? Map<String, dynamic>.from(raw['provider'] as Map)
          : null,
    );
    final ast = raw['ast'];
    final rows = raw['rows'];
    if (chartType is! String ||
        mapVersion is! num ||
        metadataTitle is! String ||
        titleTemplate is! String ||
        provider == null ||
        ast is! Map ||
        rows is! List) {
      return StatisticDetailDisabled(slug: slug, reason: 'CONTRACT_BROKEN');
    }
  final parsedOrigin =
      originUrl is String && originUrl.trim().isNotEmpty ? originUrl.trim() : null;
    return StatisticDetailEnabled(
      slug: slug,
      geoScope: geoScope,
      outputKind: outputKind,
      chartType: chartType,
      mapVersion: mapVersion.toInt(),
      metadataTitle: metadataTitle,
      titleTemplate: titleTemplate,
      originUrl: parsedOrigin,
      provider: provider,
      ast: Map<String, dynamic>.from(ast),
      rows: [
        for (final r in rows.whereType<Map>()) Map<String, dynamic>.from(r),
      ],
    );
  }
}

final class StatisticDetailDisabled extends StatisticDetail {
  const StatisticDetailDisabled({required super.slug, required this.reason});

  final String reason;
}

final class StatisticDetailEnabled extends StatisticDetail {
  const StatisticDetailEnabled({
    required super.slug,
    required this.geoScope,
    required this.outputKind,
    required this.chartType,
    required this.mapVersion,
    required this.metadataTitle,
    required this.titleTemplate,
    required this.originUrl,
    required this.provider,
    required this.ast,
    required this.rows,
  });

  final String geoScope;
  final String outputKind;
  final String chartType;
  final int mapVersion;
  final String metadataTitle;
  final String titleTemplate;
  final String? originUrl;
  final StatisticProviderCredit provider;
  final Map<String, dynamic> ast;
  final List<Map<String, dynamic>> rows;
}
