import 'dart:async';

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/merangkai_providers.dart';
import '../../domain/merangkai_models.dart';

final merangkaiDailyLeaderboardProvider = FutureProvider.autoDispose
    .family<MerangkaiDailyLeaderboard, String?>((ref, date) async {
      return ref.read(merangkaiApiProvider).fetchDailyLeaderboard(date: date);
    });

class MerangkaiDailyLeaderboardPage extends HookConsumerWidget {
  const MerangkaiDailyLeaderboardPage({super.key, this.date});

  final String? date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(merangkaiDailyLeaderboardProvider(date));

    useEffect(() {
      unawaited(
        AnalyticsService.instance.logMerangkaiDailyLeaderboardOpen(
          date: date,
        ),
      );
      return null;
    }, [date]);

    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(l10n.merangkaiDailyLeaderboardTitle),
        prefixes: [
          FHeaderAction.back(
            onPress: () =>
                context.canPop() ? context.pop() : context.go('/entertainment/merangkai'),
          ),
        ],
      ),
      child: async.when(
        loading: () => const Center(child: FCircularProgress()),
        error: (_, _) => Center(child: Text(l10n.merangkaiLoadFailed)),
        data: (board) {
          if (board.entries.isEmpty) {
            return Center(
              child: Text(
                l10n.merangkaiDailyLeaderboardEmpty,
                textAlign: TextAlign.center,
              ),
            );
          }
          return ListView(
            children: [
              Text(
                l10n.merangkaiDailyLeaderboardDate(board.dailyDate),
                style: context.theme.typography.body.sm.copyWith(
                  color: context.theme.colors.mutedForeground,
                ),
              ),
              const Gap(12),
              FTileGroup(
                children: [
                  for (final row in board.entries)
                    FTile(
                      title: Text(
                        l10n.merangkaiDailyLeaderboardRow(
                          row.rank,
                          row.displayName?.trim().isNotEmpty == true
                              ? row.displayName!.trim()
                              : row.username?.trim().isNotEmpty == true
                                  ? row.username!
                                  : l10n.merangkaiDailyLeaderboardAnonymous,
                        ),
                      ),
                      subtitle: Text(
                        l10n.merangkaiDailyLeaderboardScore(
                          row.foundCount,
                          row.secondsRemaining,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}