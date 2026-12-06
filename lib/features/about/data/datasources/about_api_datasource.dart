import 'package:dio/dio.dart';

/// Tim inti (users.is_team) dari API.
class AboutTeamMember {
  const AboutTeamMember({
    required this.username,
    required this.displayName,
    this.teamFullName,
    this.avatarUrl,
    this.teamAs,
    this.teamNote,
  });

  final String username;
  final String displayName;
  final String? teamFullName;
  final String? avatarUrl;
  final String? teamAs;
  final String? teamNote;

  /// Nama utama di halaman Tim Kami: team_full_name jika terisi, fallback displayName.
  String get primaryName {
    final full = teamFullName?.trim();
    if (full != null && full.isNotEmpty) return full;
    return displayName;
  }

  static AboutTeamMember? fromJson(Map<String, dynamic> json) {
    final username = json['username'];
    final displayName = json['display_name'];
    if (username is! String || displayName is! String) return null;
    final rawFullName = json['team_full_name'];
    final fullName = rawFullName is String && rawFullName.trim().isNotEmpty
        ? rawFullName.trim()
        : null;
    return AboutTeamMember(
      username: username,
      displayName: displayName,
      teamFullName: fullName,
      avatarUrl: json['avatar_url'] is String
          ? json['avatar_url'] as String
          : null,
      teamAs: json['team_as'] is String ? json['team_as'] as String : null,
      teamNote: json['team_note'] is String ? json['team_note'] as String : null,
    );
  }

  /// Baris kontribusi (max 5) dari `team_note` multiline API.
  List<String> get teamNoteLines => parseTeamNoteLines(teamNote);
}

const _maxTeamNoteLines = 5;

List<String> parseTeamNoteLines(String? raw) {
  if (raw == null) return const [];
  final lines = raw
      .split(RegExp(r'\r?\n'))
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty);
  return lines.take(_maxTeamNoteLines).toList(growable: false);
}

/// Nama flat kontributor (role contributor).
class AboutContributorName {
  const AboutContributorName({
    required this.username,
    required this.displayName,
  });

  final String username;
  final String displayName;

  static AboutContributorName? fromJson(Map<String, dynamic> json) {
    final username = json['username'];
    final displayName = json['display_name'];
    if (username is! String || displayName is! String) return null;
    return AboutContributorName(username: username, displayName: displayName);
  }
}

class AboutContributorsPage {
  const AboutContributorsPage({
    required this.items,
    required this.nextCursor,
    required this.hasMore,
  });

  final List<AboutContributorName> items;
  final String? nextCursor;
  final bool hasMore;
}

class AboutVerifiersPage {
  const AboutVerifiersPage({
    required this.items,
    required this.nextCursor,
    required this.hasMore,
  });

  final List<AboutVerifier> items;
  final String? nextCursor;
  final bool hasMore;
}

/// Verifikator (role reviewer) - avatar + nama.
class AboutVerifier {
  const AboutVerifier({
    required this.username,
    required this.displayName,
    this.avatarUrl,
  });

  final String username;
  final String displayName;
  final String? avatarUrl;

  static AboutVerifier? fromJson(Map<String, dynamic> json) {
    final username = json['username'];
    final displayName = json['display_name'];
    if (username is! String || displayName is! String) return null;
    return AboutVerifier(
      username: username,
      displayName: displayName,
      avatarUrl: json['avatar_url'] is String
          ? json['avatar_url'] as String
          : null,
    );
  }
}

/// Prioritas gambar tile: logo root → avatar user → cover usaha.
String? resolveSponsorImageUrl({
  String? logoUrl,
  String? avatarUrl,
  String? usahaImageUrl,
}) {
  for (final u in [logoUrl, avatarUrl, usahaImageUrl]) {
    final t = u?.trim();
    if (t != null && t.isNotEmpty) return t;
  }
  return null;
}

/// Sumber gambar setelah resolve - untuk bentuk circular vs rounded.
enum SponsorImageSource { logo, avatar, usaha }

SponsorImageSource? resolveSponsorImageSource({
  String? logoUrl,
  String? avatarUrl,
  String? usahaImageUrl,
}) {
  final logo = logoUrl?.trim();
  if (logo != null && logo.isNotEmpty) return SponsorImageSource.logo;
  final avatar = avatarUrl?.trim();
  if (avatar != null && avatar.isNotEmpty) return SponsorImageSource.avatar;
  final usaha = usahaImageUrl?.trim();
  if (usaha != null && usaha.isNotEmpty) return SponsorImageSource.usaha;
  return null;
}

/// Sponsor dari API (mirror CDN fields).
class AboutSponsorship {
  const AboutSponsorship({
    required this.id,
    required this.name,
    required this.since,
    required this.note,
    this.username,
    this.description,
    this.logoUrl,
    this.url,
    this.kind,
    this.tier,
    this.usahaId,
    this.avatarUrl,
    this.usahaImageUrl,
    this.userDisplayName,
    this.usahaSlug,
  });

  final String id;
  final String name;
  final String since;
  final String note;
  final String? username;
  final String? description;
  final String? logoUrl;
  final String? url;
  /// perorangan | usaha
  final String? kind;
  /// perak | emas | intan | mustika
  final String? tier;
  final String? usahaId;
  final String? avatarUrl;
  final String? usahaImageUrl;
  final String? userDisplayName;
  final String? usahaSlug;

  String? get resolvedImageUrl => resolveSponsorImageUrl(
        logoUrl: logoUrl,
        avatarUrl: avatarUrl,
        usahaImageUrl: usahaImageUrl,
      );

  SponsorImageSource? get resolvedImageSource => resolveSponsorImageSource(
        logoUrl: logoUrl,
        avatarUrl: avatarUrl,
        usahaImageUrl: usahaImageUrl,
      );

  static AboutSponsorship? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final since = json['since'];
    final note = json['note'];
    if (id is! String || name is! String) return null;
    if (since is! String || note is! String) return null;
    return AboutSponsorship(
      id: id,
      name: name,
      since: since,
      note: note,
      username: _cleanUsername(json['username']),
      description: json['description'] is String
          ? json['description'] as String
          : null,
      logoUrl: json['logo_url'] is String ? json['logo_url'] as String : null,
      url: _cleanUrl(json['url']),
      kind: json['kind'] is String ? json['kind'] as String : null,
      tier: json['tier'] is String ? json['tier'] as String : null,
      usahaId: json['usaha_id'] is String ? json['usaha_id'] as String : null,
      avatarUrl:
          json['avatar_url'] is String ? json['avatar_url'] as String : null,
      usahaImageUrl: json['usaha_image_url'] is String
          ? json['usaha_image_url'] as String
          : null,
      userDisplayName: json['user_display_name'] is String
          ? json['user_display_name'] as String
          : null,
      usahaSlug:
          json['usaha_slug'] is String ? json['usaha_slug'] as String : null,
    );
  }
}

String? _cleanUsername(Object? raw) {
  if (raw is! String) return null;
  final t = raw.trim();
  return t.isEmpty ? null : t;
}

String? _cleanUrl(Object? raw) {
  if (raw is! String) return null;
  final t = raw.trim();
  if (t.isEmpty || t == '-') return null;
  return t;
}

/// Fetch daftar About dari API app (bukan CDN).
class AboutApiDatasource {
  AboutApiDatasource(this._dio);

  final Dio _dio;

  Future<List<AboutTeamMember>> fetchTeam() async {
    final resp = await _dio.get<dynamic>('/api/v1/about/team');
    return _parseItems(resp.data, 'items', AboutTeamMember.fromJson);
  }

  Future<List<AboutSponsorship>> fetchSponsorships() async {
    final resp = await _dio.get<dynamic>('/api/v1/about/sponsorships');
    return _parseItems(resp.data, 'items', AboutSponsorship.fromJson);
  }

  Future<List<AboutSponsorship>> fetchSplashSponsorships() async {
    final resp = await _dio.get<dynamic>('/api/v1/about/sponsorships/splash');
    return _parseItems(resp.data, 'items', AboutSponsorship.fromJson);
  }

  Future<AboutVerifiersPage> fetchVerifiers({
    int limit = 50,
    String? cursor,
  }) async {
    final resp = await _dio.get<dynamic>(
      '/api/v1/users/verifiers',
      queryParameters: {
        'limit': limit,
        'cursor': ?cursor,
      },
    );
    final body = resp.data;
    if (body is! Map) {
      throw const FormatException('Body verifiers bukan object');
    }
    final data = body['data'];
    if (data is! Map) {
      throw const FormatException('Field data tidak valid');
    }
    final rawList = data['items'];
    final items = <AboutVerifier>[];
    if (rawList is List) {
      for (final item in rawList) {
        if (item is! Map) continue;
        final parsed = AboutVerifier.fromJson(Map<String, dynamic>.from(item));
        if (parsed != null) items.add(parsed);
      }
    }
    final next = data['next_cursor'];
    return AboutVerifiersPage(
      items: items,
      nextCursor: next is String ? next : null,
      hasMore: data['has_more'] == true,
    );
  }

  Future<AboutContributorsPage> fetchContributors({
    int limit = 50,
    String? cursor,
  }) async {
    final resp = await _dio.get<dynamic>(
      '/api/v1/users/contributors',
      queryParameters: {
        'limit': limit,
        'cursor': ?cursor,
      },
    );
    final body = resp.data;
    if (body is! Map) {
      throw const FormatException('Body contributors bukan object');
    }
    final data = body['data'];
    if (data is! Map) {
      throw const FormatException('Field data tidak valid');
    }
    final rawList = data['items'];
    final items = <AboutContributorName>[];
    if (rawList is List) {
      for (final item in rawList) {
        if (item is! Map) continue;
        final parsed = AboutContributorName.fromJson(
          Map<String, dynamic>.from(item),
        );
        if (parsed != null) items.add(parsed);
      }
    }
    final next = data['next_cursor'];
    return AboutContributorsPage(
      items: items,
      nextCursor: next is String ? next : null,
      hasMore: data['has_more'] == true,
    );
  }

  List<T> _parseItems<T>(
    dynamic body,
    String key,
    T? Function(Map<String, dynamic>) parse,
  ) {
    if (body is! Map) return const [];
    final data = body['data'];
    if (data is! Map) return const [];
    final rawList = data[key];
    if (rawList is! List) return const [];
    final out = <T>[];
    for (final item in rawList) {
      if (item is! Map) continue;
      final parsed = parse(Map<String, dynamic>.from(item));
      if (parsed != null) out.add(parsed);
    }
    return out;
  }
}
