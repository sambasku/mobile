import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Font lokal di `assets/fonts/`.
///
/// Hanya bobot yang dipakai yang dibundel. Bobot/gaya lain disintesis engine
/// dari face yang ada, jadi menambah face baru ke sebuah keluarga bisa
/// mengubah tampilan teks yang sudah ada (mis. OTP: Orbitron 400 + w600).
abstract final class AppFonts {
  static const charisSilFamily = 'CharisSIL';
  static const interFamily = 'Inter';
  static const orbitronFamily = 'Orbitron';
  static const playfairDisplayFamily = 'PlayfairDisplay';
  static const frauncesFamily = 'Fraunces';
  static const outfitFamily = 'Outfit';
  static const plusJakartaSansFamily = 'PlusJakartaSans';
  static const sourceSans3Family = 'SourceSans3';
  static const dmSansFamily = 'DMSans';

  /// Nama tampilan lisensi → folder di `assets/fonts/`.
  static const licenseFolders = <String, String>{
    'Charis SIL': 'CharisSIL',
    'DM Sans': 'DMSans',
    'Fraunces': 'Fraunces',
    'Inter': 'Inter',
    'Orbitron': 'Orbitron',
    'Outfit': 'Outfit',
    'Playfair Display': 'PlayfairDisplay',
    'Plus Jakarta Sans': 'PlusJakartaSans',
    'Source Sans 3': 'SourceSans3',
  };

  static TextStyle charisSil({
    double? fontSize,
    FontWeight? fontWeight,
    FontStyle? fontStyle,
    double? height,
    Color? color,
  }) => TextStyle(
    fontFamily: charisSilFamily,
    fontSize: fontSize,
    fontWeight: fontWeight,
    fontStyle: fontStyle,
    height: height,
    color: color,
  );

  static TextStyle inter({
    double? fontSize,
    FontWeight? fontWeight,
    double? height,
    Color? color,
  }) => TextStyle(
    fontFamily: interFamily,
    fontSize: fontSize,
    fontWeight: fontWeight,
    height: height,
    color: color,
  );

  static TextStyle playfairDisplay({
    double? fontSize,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
    Color? color,
  }) => TextStyle(
    fontFamily: playfairDisplayFamily,
    fontSize: fontSize,
    fontWeight: fontWeight,
    height: height,
    letterSpacing: letterSpacing,
    color: color,
  );

  static TextStyle fraunces({
    double? fontSize,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
  }) => TextStyle(
    fontFamily: frauncesFamily,
    fontSize: fontSize,
    fontWeight: fontWeight,
    height: height,
    letterSpacing: letterSpacing,
  );

  static TextStyle outfit({
    double? fontSize,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
  }) => TextStyle(
    fontFamily: outfitFamily,
    fontSize: fontSize,
    fontWeight: fontWeight,
    height: height,
    letterSpacing: letterSpacing,
  );

  static TextStyle plusJakartaSans({
    double? fontSize,
    FontWeight? fontWeight,
    double? height,
  }) => TextStyle(
    fontFamily: plusJakartaSansFamily,
    fontSize: fontSize,
    fontWeight: fontWeight,
    height: height,
  );

  static TextStyle sourceSans3({
    double? fontSize,
    FontWeight? fontWeight,
    double? height,
  }) => TextStyle(
    fontFamily: sourceSans3Family,
    fontSize: fontSize,
    fontWeight: fontWeight,
    height: height,
  );

  static TextStyle dmSans({
    double? fontSize,
    FontWeight? fontWeight,
    double? height,
  }) => TextStyle(
    fontFamily: dmSansFamily,
    fontSize: fontSize,
    fontWeight: fontWeight,
    height: height,
  );

  /// Daftarkan lisensi OFL font ke [LicenseRegistry] (halaman lisensi About).
  static void registerLicenses() {
    LicenseRegistry.addLicense(() async* {
      for (final MapEntry(key: name, value: folder) in licenseFolders.entries) {
        final text = await rootBundle.loadString(
          'assets/fonts/$folder/OFL.txt',
        );
        yield LicenseEntryWithLineBreaks([name], text);
      }
    });
  }
}
