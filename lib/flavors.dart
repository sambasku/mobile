import 'package:flutter/foundation.dart';

// Flavor aplikasi
enum Flavor { staging, production }

class F {
  F._();

  /// Bukan `late final`: tes flavor (staging lalu production) harus
  /// bisa ganti nilai di isolate yang sama. `main()` tetap assign sekali.
  static late Flavor appFlavor;

  static String get name => appFlavor.name;

  static bool get isStaging => appFlavor == Flavor.staging;

  /// Sembunyikan ribbon versi dan floating devtool, flavor tetap staging.
  /// `flutter run --flavor staging --dart-define=SCREENSHOT_MODE=true`
  static const hideDevChrome = bool.fromEnvironment('SCREENSHOT_MODE');

  /// Label "BETA" di samping wordmark header: semua build staging, dan semua
  /// build iOS termasuk produksi. App Store 2.2 bisa menolak build berlabel
  /// beta: kembalikan ke `isStaging` sebelum kirim ke App Store.
  static bool get isBeta =>
      isStaging || (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS);

  static String get title => isStaging ? 'SambasKu' : 'SambasKu';

  /// Path aset logo in-app + sumber ikon launcher (pola jnn_mobile).
  static String get logoAsset =>
      isStaging ? 'assets/icons/logo.staging.png' : 'assets/icons/logo.png';
}
