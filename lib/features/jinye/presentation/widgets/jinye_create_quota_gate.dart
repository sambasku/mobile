import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../providers/jinye_create_quota_provider.dart';

/// Countdown kuota create Jinye (pola ring timer ping).
class JinyeCreateQuotaGate extends ConsumerWidget {
  const JinyeCreateQuotaGate({
    super.key,
    required this.textColor,
    required this.mutedColor,
    required this.onBack,
  });

  final Color textColor;
  final Color mutedColor;
  final VoidCallback onBack;

  static String _clock(AppLocalizations l10n, Duration rem) {
    final safe = rem.isNegative ? Duration.zero : rem;
    return l10n.jinyeCreateQuotaCountdown(
      '${safe.inMinutes}',
      safe.inSeconds.remainder(60).toString().padLeft(2, '0'),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = FTheme.of(context);
    final quota = ref.watch(jinyeCreateQuotaProvider);
    final rem = quota.remaining;
    final safeRem = rem.isNegative ? Duration.zero : rem;
    final ready = safeRem <= Duration.zero && !quota.loading;
    final totalMs =
        (quota.cooldownSeconds <= 0 ? 300 : quota.cooldownSeconds) * 1000;
    final remainingRatio = ready
        ? 0.0
        : (safeRem.inMilliseconds / totalMs).clamp(0.0, 1.0);
    final clock = _clock(l10n, rem);

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.jinyeCreateQuotaTitle,
            textAlign: TextAlign.center,
            style: theme.typography.body.lg.copyWith(
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
          const Gap(20),
          Center(
            child: SizedBox(
              width: 148,
              height: 148,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: ready ? 0 : remainingRatio.clamp(0.02, 1.0),
                      strokeWidth: 8,
                      backgroundColor: theme.colors.secondary,
                      color: theme.colors.primary,
                      strokeCap: StrokeCap.round,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Semantics(
                        label: ready
                            ? l10n.jinyeCreateQuotaReady
                            : l10n.jinyeCreateQuotaSemantics(clock),
                        child: Text(
                          ready ? _clock(l10n, Duration.zero) : clock,
                          textAlign: TextAlign.center,
                          style: theme.typography.body.xl.copyWith(
                            fontSize: 36,
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: textColor,
                            height: 1.1,
                          ),
                        ),
                      ),
                      const Gap(4),
                      Icon(
                        FLucideIcons.pencilLine,
                        size: 18,
                        color: mutedColor,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const Gap(20),
          Text(
            ready ? l10n.jinyeCreateQuotaReady : l10n.jinyeCreateQuotaHint,
            textAlign: TextAlign.center,
            style: theme.typography.body.sm.copyWith(
              color: mutedColor,
              height: 1.4,
            ),
          ),
          const Gap(20),
          FButton(onPress: onBack, child: Text(l10n.commonBack)),
        ],
      ),
    );
  }
}
