import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/bejelujor_models.dart';

/// Garis jenis kelamin yang sudah diketahui. Unknown tidak diberi garis.
const Color kBejelujorSexMaleAccent = Color(0xFF2563EB);
const Color kBejelujorSexFemaleAccent = Color(0xFFDB2777);

/// Foto utama orang (1:1) atau placeholder ikon user.
class BejelujorPersonPhoto extends StatelessWidget {
  const BejelujorPersonPhoto({
    super.key,
    required this.size,
    this.localPath,
    this.semanticsLabel,
    this.sex,
  });

  final double size;
  final String? localPath;
  final String? semanticsLabel;
  final BejelujorSex? sex;

  Color? get _sexAccent => switch (sex) {
    BejelujorSex.male => kBejelujorSexMaleAccent,
    BejelujorSex.female => kBejelujorSexFemaleAccent,
    _ => null,
  };

  /// Ikon saat belum ada foto: Mars/Venus untuk jenis kelamin, tanda tanya
  /// untuk yang belum diisi.
  IconData get _placeholderIcon => switch (sex) {
    BejelujorSex.male => FLucideIcons.mars,
    BejelujorSex.female => FLucideIcons.venus,
    _ => FLucideIcons.circleQuestionMark,
  };

  Color _placeholderColor(FThemeData theme) => switch (sex) {
    BejelujorSex.male => kBejelujorSexMaleAccent,
    BejelujorSex.female => kBejelujorSexFemaleAccent,
    _ => theme.colors.mutedForeground,
  };

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final path = localPath?.trim();
    final fileExists =
        path != null && path.isNotEmpty && File(path).existsSync();

    final placeholder = ColoredBox(
      color: theme.colors.muted,
      child: Center(
        child: Icon(
          _placeholderIcon,
          size: size * 0.42,
          color: _placeholderColor(theme),
        ),
      ),
    );

    final Widget photo;
    if (fileExists) {
      final dpr = MediaQuery.devicePixelRatioOf(context);
      final cacheWidth = (size * dpr).round();
      photo = Image.file(
        File(path),
        key: ValueKey(path),
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: cacheWidth,
        cacheHeight: cacheWidth,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => placeholder,
      );
    } else {
      photo = placeholder;
    }

    final l10n = AppLocalizations.of(context);
    final sexLabel = switch (sex) {
      BejelujorSex.male => l10n.bejelujorSexMale,
      BejelujorSex.female => l10n.bejelujorSexFemale,
      _ => null,
    };
    final spokenName = semanticsLabel?.trim();
    final label = [
      if (spokenName != null && spokenName.isNotEmpty) spokenName,
      ?sexLabel,
    ].join(', ');
    final accent = _sexAccent;
    const radius = 6.0;

    return Semantics(
      label: label.isEmpty ? null : label,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(radius),
              child: photo,
            ),
            if (accent != null)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(radius),
                      border: Border.all(color: accent, width: 2),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
