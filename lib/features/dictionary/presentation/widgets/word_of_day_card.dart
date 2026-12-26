import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../shared/widgets/interaction_motion.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/theme/app_fonts.dart';
import '../../../../shared/profile/profile_covers_provider.dart';
import '../../../../core/utils/format_datetime.dart';
import '../../dictionary_router.dart';
import '../../domain/entities/word_of_day.dart';
import '../providers/card_images_providers.dart';
import '../providers/word_of_day_providers.dart';

/// Kartu Kata Hari Ini. Soft-fail: loading = shimmer; null/error = hilang.
class WordOfDayCard extends ConsumerWidget {
  const WordOfDayCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(wordOfDayProvider);

    final content = async.when(
      loading: () => const _WordOfDaySkeleton(),
      error: (_, _) => const SizedBox.shrink(),
      data: (item) {
        if (item == null) return const SizedBox.shrink();
        return _WordOfDayBody(item: item);
      },
    );
    if (MediaQuery.disableAnimationsOf(context)) return content;
    return AnimatedSwitcher(
      duration: AppMotion.change,
      switchInCurve: Curves.easeOutCubic,
      child: content,
    );
  }
}

class _WordOfDayBody extends ConsumerWidget {
  const _WordOfDayBody({required this.item});

  final WordOfDay item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.theme;
    final translation = item.firstTranslation;
    final definition = item.firstDefinition;
    final dateLabel = formatDateYmd(item.date);
    final textShadow = [
      Shadow(
        color: Colors.black.withValues(alpha: 0.45),
        blurRadius: 4,
        offset: const Offset(0, 1),
      ),
    ];

    // Scrim lebih pekat di dark mode (kontras teks + ketenangan malam).
    final scrimAlpha = Theme.of(context).brightness == Brightness.dark
        ? 0.45
        : 0.30;

    // URL: API cover aktif (admin). Alignment: home.json. Offline: asset bundled.
    final apiWotdUrl = ref.watch(profileCoversProvider).value?.wotdUrl;
    final config = ref.watch(cardImagesProvider).value;
    final wotdImage = config?.entryOf('wotd');
    final bgAlignment = wotdImage?.alignmentValue ?? Alignment.bottomCenter;
    final networkUrl = apiWotdUrl;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            // 1. Background image (CDN config, fallback asset bundled)
            Positioned.fill(
              child: networkUrl == null
                  ? Image.asset(
                      'assets/images/wotd_cover.webp',
                      fit: BoxFit.cover,
                      alignment: bgAlignment,
                    )
                  : Image.network(
                      networkUrl,
                      key: ValueKey(networkUrl),
                      fit: BoxFit.cover,
                      alignment: bgAlignment,
                      errorBuilder: (_, _, _) => Image.asset(
                        'assets/images/wotd_cover.webp',
                        fit: BoxFit.cover,
                        alignment: bgAlignment,
                      ),
                    ),
            ),
            // 2. Overlay gradient: atas terang, bawah gelap (area teks utama)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.10),
                      Colors.black.withValues(alpha: scrimAlpha),
                    ],
                    stops: const [0.0, 0.35, 1.0],
                  ),
                ),
              ),
            ),
            // 3. Konten
            PressableRow(
              onTap: () {
                FocusManager.instance.primaryFocus?.unfocus();
                AnalyticsService.instance.log(
                  AnalyticsEvents.wotdTap,
                  params: {'word_id': item.word.id},
                );
                context.push(
                  DictionaryRouter.detail.path.replaceFirst(
                    ':id',
                    item.word.id,
                  ),
                );
              },
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      // Padding kanan: sisakan ruang label versi (pojok kanan bawah).
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(10, 6, 96, 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.22),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(5),
                                    child: Icon(
                                      FLucideIcons.sun,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                const Gap(8),
                                Expanded(
                                  child: Text(
                                    item.word.lemma,
                                    maxLines: 1,
                                    softWrap: false,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.typography.body.md.copyWith(
                                      fontWeight: FontWeight.w700,
                                      height: 1.15,
                                      color: Colors.white,
                                      shadows: textShadow,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (translation.isNotEmpty) ...[
                              const Gap(2),
                              Text(
                                translation,
                                maxLines: 1,
                                softWrap: false,
                                overflow: TextOverflow.ellipsis,
                                style: theme.typography.body.xs2.copyWith(
                                  height: 1.2,
                                  color: Colors.white.withValues(alpha: 0.92),
                                  shadows: textShadow,
                                ),
                              ),
                            ],
                            const Gap(1),
                            Text(
                              definition.isNotEmpty ? definition : '-',
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.ellipsis,
                              style: theme.typography.body.xs3.copyWith(
                                height: 1.2,
                                fontStyle: FontStyle.italic,
                                color: Colors.white.withValues(alpha: 0.85),
                                shadows: textShadow,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Tanggal - mentok pojok kanan atas + chip latar gelap.
            if (dateLabel.isNotEmpty)
              Positioned(
                top: 0,
                right: 0,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(4),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 2, 8, 5),
                      child: Text(
                        dateLabel,
                        softWrap: false,
                        style: AppFonts.playfairDisplay(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          height: 1.1,
                          color: Colors.white.withValues(alpha: 0.95),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            // Versi app - pojok kanan bawah kartu (tidak menelan tap).
            const Positioned(
              right: 8,
              bottom: 6,
              child: IgnorePointer(child: _WotdVersionLabel()),
            ),
          ],
        ),
      ),
    );
  }
}

/// Teks kecil versi app di sudut kartu WOTD.
class _WotdVersionLabel extends StatefulWidget {
  const _WotdVersionLabel();

  @override
  State<_WotdVersionLabel> createState() => _WotdVersionLabelState();
}

class _WotdVersionLabelState extends State<_WotdVersionLabel> {
  late final Future<PackageInfo> _packageInfo = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo>(
      future: _packageInfo,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final version = snapshot.data!.version;
        return Text(
          'v$version',
          style: TextStyle(
            fontSize: 9,
            height: 1,
            fontWeight: FontWeight.w500,
            color: Colors.white.withValues(alpha: 0.75),
            shadows: [
              Shadow(
                color: Colors.black.withValues(alpha: 0.45),
                blurRadius: 3,
                offset: const Offset(0, 1),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WordOfDaySkeleton extends StatelessWidget {
  const _WordOfDaySkeleton();

  @override
  Widget build(BuildContext context) {
    final materialBrightness = Theme.of(context).brightness;
    final isDark = materialBrightness == Brightness.dark;
    final muted = context.theme.colors.muted;
    PaintingEffect shimmerResolver(Brightness brightness) => ShimmerEffect(
      baseColor: isDark
          ? muted.withValues(alpha: 0.35)
          : const Color(0xFFE7E7EA),
      highlightColor: isDark
          ? muted.withValues(alpha: 0.55)
          : const Color(0xFFF4F4F5),
      duration: const Duration(milliseconds: 1500),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SkeletonizerConfig(
        data: SkeletonizerConfigData(effectResolver: shimmerResolver),
        child: IgnorePointer(
          child: Material(
            color: Colors.transparent,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                // Background image
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: const AssetImage(
                          'assets/images/wotd_cover.webp',
                        ),
                        fit: BoxFit.cover,
                        alignment: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),
                // Overlay
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.10),
                          Colors.black.withValues(alpha: 0.30),
                        ],
                        stops: const [0.0, 0.35, 1.0],
                      ),
                    ),
                  ),
                ),
                // Skeleton content
                Padding(
                  padding: EdgeInsets.fromLTRB(10, 6, 10, 6),
                  child: Skeletonizer(
                    enabled: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context).dictSkeletonLemmaShort,
                        ),
                        Gap(2),
                        Text(AppLocalizations.of(context).dictSkeletonGloss),
                        Gap(1),
                        Text(AppLocalizations.of(context).dictSkeletonGloss),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
