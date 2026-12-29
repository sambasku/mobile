import 'package:envied/envied.dart';

import '../../flavors.dart';

part 'env.g.dart';

// Env compile-time via envied (Section 8) - host dipilih per flavor,
// TIDAK ADA host hardcode di datasource.
@Envied(path: '.env')
abstract final class Env {
  @EnviedField(varName: 'SAMBASKU_API_HOST_STAGING')
  static const String apiHostStaging = _Env.apiHostStaging;

  @EnviedField(varName: 'SAMBASKU_API_HOST_PRODUCTION', optional: true)
  static const String? apiHostProduction = _Env.apiHostProduction;

  /// Tier cadangan produksi, urut. Dipakai circuit breaker di
  /// `core/network/failover/` - layar tidak tahu ada lebih dari satu host.
  @EnviedField(varName: 'SAMBASKU_API_HOST_FALLBACK_PRODUCTION', optional: true)
  static const String? apiHostFallbackProduction =
      _Env.apiHostFallbackProduction;

  @EnviedField(varName: 'SAMBASKU_API_HOST_FALLBACK2_PRODUCTION', optional: true)
  static const String? apiHostFallback2Production =
      _Env.apiHostFallback2Production;

  /// Relay Bejanjang Lok. URL publik, dipilih per flavor. Kosong = game offline.
  @EnviedField(varName: 'SAMBASKU_RELAY_URL_STAGING', optional: true)
  static const String? relayUrlStaging = _Env.relayUrlStaging;

  @EnviedField(varName: 'SAMBASKU_RELAY_URL_PRODUCTION', optional: true)
  static const String? relayUrlProduction = _Env.relayUrlProduction;

  /// Web OAuth client ID per env (sama dengan API `GOOGLE_CLIENT_ID`
  /// di wrangler/`.env` yang matching). Dipakai sebagai `serverClientId`.
  @EnviedField(varName: 'GOOGLE_WEB_CLIENT_ID_STAGING', optional: true)
  static const String? googleWebClientIdStaging = _Env.googleWebClientIdStaging;

  @EnviedField(varName: 'GOOGLE_WEB_CLIENT_ID_PRODUCTION', optional: true)
  static const String? googleWebClientIdProduction =
      _Env.googleWebClientIdProduction;

  /// iOS OAuth client ID per env (bundle ID iOS, project GCP yang sama).
  /// Dipakai sebagai `clientId` di iOS saja; Android tidak memakai ini.
  @EnviedField(varName: 'GOOGLE_IOS_CLIENT_ID_STAGING', optional: true)
  static const String? googleIosClientIdStaging =
      _Env.googleIosClientIdStaging;

  @EnviedField(varName: 'GOOGLE_IOS_CLIENT_ID_PRODUCTION', optional: true)
  static const String? googleIosClientIdProduction =
      _Env.googleIosClientIdProduction;

  /// GitHub OAuth App Client ID per env (sama dengan API `GITHUB_CLIENT_ID`).
  /// Secret hanya di backend (tukar code).
  @EnviedField(varName: 'GITHUB_CLIENT_ID_STAGING', optional: true)
  static const String? githubClientIdStaging = _Env.githubClientIdStaging;

  @EnviedField(varName: 'GITHUB_CLIENT_ID_PRODUCTION', optional: true)
  static const String? githubClientIdProduction = _Env.githubClientIdProduction;

  /// Domain web publik (share URL + dokumentasi deep link). Staging vs prod.
  @EnviedField(varName: 'SAMBASKU_WEB_APP_URL_STAGING', optional: true)
  static const String? webAppUrlStaging = _Env.webAppUrlStaging;

  @EnviedField(varName: 'SAMBASKU_WEB_APP_URL_PRODUCTION', optional: true)
  static const String? webAppUrlProduction = _Env.webAppUrlProduction;

  /// Supabase project URL (cermin realtime chat). Publishable, bukan secret.
  @EnviedField(varName: 'SUPABASE_URL_STAGING', optional: true)
  static const String? supabaseUrlStaging = _Env.supabaseUrlStaging;

  @EnviedField(varName: 'SUPABASE_URL_PRODUCTION', optional: true)
  static const String? supabaseUrlProduction = _Env.supabaseUrlProduction;

  /// Supabase anon/publishable key. Jangan pakai service_role di mobile.
  @EnviedField(varName: 'SUPABASE_ANON_KEY_STAGING', optional: true)
  static const String? supabaseAnonKeyStaging = _Env.supabaseAnonKeyStaging;

  @EnviedField(varName: 'SUPABASE_ANON_KEY_PRODUCTION', optional: true)
  static const String? supabaseAnonKeyProduction =
      _Env.supabaseAnonKeyProduction;

  /// ArcGIS Location Platform API key (basemap satelit Esri World Imagery).
  /// Batasi key ke privilege Basemaps saja di dashboard Esri. Kosong = opsi
  /// Satelit disembunyikan.
  @EnviedField(varName: 'ESRI_MAPS_API_KEY', optional: true, obfuscate: true)
  static final String? esriMapsApiKey = _Env.esriMapsApiKey;

  /// Base URL API sesuai flavor aktif (staging build → staging host, dst.).
  static String get apiHost {
    return F.isStaging || apiHostProduction == null
        ? apiHostStaging
        : apiHostProduction!;
  }

  /// Relay game sesuai flavor. Tidak jatuh ke flavor lain. Kosong = offline.
  static String get relayUrl => relayUrlForFlavor(
        staging: F.isStaging,
        stagingUrl: relayUrlStaging,
        productionUrl: relayUrlProduction,
      );

  /// Pilih URL relay. Dipisah supaya cabang kosong bisa diuji tanpa ganti `.env`.
  static String relayUrlForFlavor({
    required bool staging,
    required String? stagingUrl,
    required String? productionUrl,
  }) {
    if (staging) return _nonEmpty(stagingUrl) ?? '';
    return _nonEmpty(productionUrl) ?? '';
  }

  /// Origin situs publik sesuai flavor (untuk caption share / deep link).
  static String? get webAppUrl {
    if (F.isStaging || webAppUrlProduction == null) {
      return _nonEmpty(webAppUrlStaging) ?? 'https://sambasku-web-staging.ibnuul.workers.dev';
    }
    return _nonEmpty(webAppUrlProduction) ?? 'https://sambasku.com';
  }

  /// Host cadangan setelah [apiHost], urut tier 2 lalu tier 3.
  ///
  /// Kosong di staging: flavor itu tidak punya cadangan, jadi circuit breaker
  /// tidak punya tujuan pindah dan diam saja.
  static List<String> get apiHostFallbacks {
    if (F.isStaging || apiHostProduction == null) return const [];
    return [
      _nonEmpty(apiHostFallbackProduction),
      _nonEmpty(apiHostFallback2Production),
    ].whereType<String>().toList(growable: false);
  }

  /// Client ID Google OAuth per **flavor** (bundle/package), bukan tier API.
  /// Build production wajib pakai client production walau `.env` belum
  /// mengisi host produksi (issue mobile#441).
  static String? get googleWebClientId {
    if (F.isStaging) {
      return _nonEmpty(googleWebClientIdStaging);
    }
    return _nonEmpty(googleWebClientIdProduction) ??
        _nonEmpty(googleWebClientIdStaging);
  }

  /// iOS client ID mengikuti flavor yang sama dengan [googleWebClientId].
  static String? get googleIosClientId {
    if (F.isStaging) {
      return _nonEmpty(googleIosClientIdStaging);
    }
    return _nonEmpty(googleIosClientIdProduction) ??
        _nonEmpty(googleIosClientIdStaging);
  }

  /// Client ID GitHub per flavor (sama alasan dengan [googleWebClientId]).
  static String? get githubClientId {
    if (F.isStaging) {
      return _nonEmpty(githubClientIdStaging);
    }
    return _nonEmpty(githubClientIdProduction) ??
        _nonEmpty(githubClientIdStaging);
  }

  /// URL Supabase per flavor. Kosong = chat tetap REST (tanpa realtime).
  static String? get supabaseUrl {
    if (F.isStaging || supabaseUrlProduction == null) {
      return _nonEmpty(supabaseUrlStaging);
    }
    return _nonEmpty(supabaseUrlProduction) ?? _nonEmpty(supabaseUrlStaging);
  }

  /// Anon key Supabase per flavor. Pasangan [supabaseUrl].
  static String? get supabaseAnonKey {
    if (F.isStaging || supabaseAnonKeyProduction == null) {
      return _nonEmpty(supabaseAnonKeyStaging);
    }
    return _nonEmpty(supabaseAnonKeyProduction) ??
        _nonEmpty(supabaseAnonKeyStaging);
  }

  static String? _nonEmpty(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }
}
