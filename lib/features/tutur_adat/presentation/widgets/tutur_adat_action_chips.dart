import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../tutur_adat_router.dart';
import '../utils/tutur_adat_auth.dart';

/// Baris aksi hub Tutur Adat - pola beranda [ActionChipsRow]:
/// kotak ikon 1:1 + label bawah, scroll horizontal.
class TuturAdatActionChips extends ConsumerWidget {
  const TuturAdatActionChips({
    super.key,
    this.padding = const EdgeInsets.fromLTRB(12, 0, 12, 0),
  });

  final EdgeInsets padding;

  static const double _tileSize = 48;
  static const double _labelSlot = 28;
  static const double height = _tileSize + 6 + _labelSlot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    void showComingSoon() {
      showFToast(
        context: context,
        title: Text(l10n.exploreComingSoon),
      );
    }

    final items = <_Chip>[
      _Chip(
        icon: FLucideIcons.plus,
        label: l10n.tuturAdatChipCatatanBaru,
        onPress: () async {
          final ok = await ensureTuturAdatAuth(
            context,
            ref,
            body: l10n.tuturAdatLoginContributeBody,
          );
          if (!ok || !context.mounted) return;
          context.push(TuturAdatRouter.contribute.path);
        },
      ),
      _Chip(
        icon: FLucideIcons.quote,
        // Label chip sengaja dipecah (Peri- / Bahasa); judul halaman tetap utuh.
        label: l10n.tuturAdatChipPeribahasa,
        semanticsLabel: l10n.wordTypePeribahasa,
        onPress: () => context.push(
          TuturAdatRouter.phraseTypePath(TuturAdatRouter.phrasePeribahasa),
        ),
      ),
      _Chip(
        icon: FLucideIcons.messageCircle,
        label: l10n.wordTypeIdiom,
        onPress: () => context.push(
          TuturAdatRouter.phraseTypePath(TuturAdatRouter.phraseIdiom),
        ),
      ),
      _Chip(
        icon: FLucideIcons.ban,
        label: l10n.tuturAdatChipPantangLarang,
        soon: true,
        soonLabel: l10n.tuturAdatChipSoon,
        onPress: showComingSoon,
      ),
      _Chip(
        icon: FLucideIcons.bookOpen,
        label: l10n.tuturAdatChipPepatah,
        soon: true,
        soonLabel: l10n.tuturAdatChipSoon,
        onPress: showComingSoon,
      ),
    ];

    return SizedBox(
      height: height,
      child: ListView.separated(
        key: const ValueKey('tutur_adat_action_chips'),
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: items.length,
        separatorBuilder: (_, _) => const Gap(8),
        itemBuilder: (context, i) => _Tile(item: items[i]),
      ),
    );
  }
}

class _Chip {
  const _Chip({
    required this.icon,
    required this.label,
    required this.onPress,
    this.semanticsLabel,
    this.soon = false,
    this.soonLabel,
  });

  final IconData icon;
  final String label;
  final String? semanticsLabel;
  final VoidCallback onPress;
  final bool soon;
  final String? soonLabel;
}

class _Tile extends StatelessWidget {
  const _Tile({required this.item});

  final _Chip item;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    const size = TuturAdatActionChips._tileSize;
    final semantics = [
      item.semanticsLabel ?? item.label.replaceAll('\n', ' '),
      if (item.soon && item.soonLabel != null) item.soonLabel!,
    ].join(', ');
    return Semantics(
      button: true,
      label: semantics,
      child: FTappable(
        onPress: item.onPress,
        child: SizedBox(
          width: size,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: size,
                height: size,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: theme.colors.secondary,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: theme.colors.border),
                        ),
                        child: Center(
                          child: Icon(
                            item.icon,
                            size: 18,
                            color: theme.colors.foreground,
                          ),
                        ),
                      ),
                    ),
                    if (item.soon && item.soonLabel != null)
                      Positioned(
                        top: 2,
                        right: 2,
                        child: _SoonPill(label: item.soonLabel!),
                      ),
                  ],
                ),
              ),
              const Gap(6),
              Text(
                item.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.typography.body.xs.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  height: 1.1,
                  color: theme.colors.foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SoonPill extends StatelessWidget {
  const _SoonPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.primary,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
        child: Text(
          label,
          style: theme.typography.body.xs.copyWith(
            fontSize: 8,
            fontWeight: FontWeight.w700,
            height: 1,
            color: theme.colors.primaryForeground,
          ),
        ),
      ),
    );
  }
}
