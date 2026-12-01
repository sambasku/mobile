import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';

/// Chip audio feed: pola [AudioPlayerSurface] (play di container sekunder),
/// tanpa waveform - konteks list aktivitas.
class FeedAudioChip extends StatelessWidget {
  const FeedAudioChip({
    super.key,
    required this.label,
    this.durationMs,
  });

  final String label;
  final int? durationMs;

  static String? formatDurationLabel(int? durationMs) {
    if (durationMs == null || durationMs <= 0) return null;
    final total = (durationMs / 1000).round().clamp(0, 9999);
    final m = total ~/ 60;
    final s = total % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    final timeLabel = formatDurationLabel(durationMs);

    return Semantics(
      container: true,
      label: l10n.threadAudioPlay,
      child: Material(
        color: theme.colors.secondary.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: [
              SizedBox(
                width: 28,
                height: 28,
                child: Center(
                  child: Icon(
                    FLucideIcons.play,
                    size: 18,
                    color: theme.colors.primary,
                  ),
                ),
              ),
              const Gap(6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.typography.body.xs.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (timeLabel != null && timeLabel.isNotEmpty) ...[
                const Gap(6),
                Text(
                  timeLabel,
                  maxLines: 1,
                  softWrap: false,
                  style: theme.typography.body.xs.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Slot kanan 72×72: ikon putar (paralel thumbnail foto).
class FeedAudioThumb extends StatelessWidget {
  const FeedAudioThumb({super.key, required this.semanticsLabel});

  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    const size = 72.0;

    return Semantics(
      label: semanticsLabel,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Material(
          color: theme.colors.secondary.withValues(alpha: 0.4),
          child: SizedBox(
            width: size,
            height: size,
            child: Center(
              child: Icon(
                FLucideIcons.play,
                size: 28,
                color: theme.colors.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}