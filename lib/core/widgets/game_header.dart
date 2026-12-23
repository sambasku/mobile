import 'dart:async';

import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../haptics/game_sfx.dart';
import '../services/analytics_service.dart';

/// Tombol header untuk menyalakan / mematikan suara permainan.
class GameSoundAction extends StatelessWidget {
  const GameSoundAction({super.key, required this.game});

  /// Nama game untuk analytics (`merangkai` / `tujuman`).
  final String game;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ValueListenableBuilder<bool>(
      valueListenable: GameSfx.soundOn,
      builder: (context, on, _) => Semantics(
        label: on ? l10n.gameSoundOffSemantics : l10n.gameSoundOnSemantics,
        button: true,
        child: FHeaderAction(
          icon: Icon(
            on ? FLucideIcons.volume2 : FLucideIcons.volumeX,
            color: context.theme.colors.foreground,
          ),
          onPress: () {
            unawaited(GameSfx.setSoundOn(!on));
            unawaited(
              AnalyticsService.instance.logGameSoundToggle(
                game: game,
                enabled: !on,
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Judul header game yang selalu menyisakan 1px.
///
/// Header Forui melempar error layout saat judul yang terpotong mengisi pas
/// seluruh sisa lebar (selisih pembulatan), dan tombol suara menyempitkan ruang.
class GameHeaderTitle extends StatelessWidget {
  const GameHeaderTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: (constraints.maxWidth - 1).clamp(0.0, double.infinity),
      ),
      child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
    ),
  );
}
