import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/bejelujor_sync_status.dart';

/// Pil kecil di atas kanvas. Tidak tampil kalau outbox kosong dan tidak sync.
class BejelujorSyncIndicator extends StatelessWidget {
  const BejelujorSyncIndicator({
    super.key,
    required this.status,
    this.onSyncNow,
  });

  final BejelujorSyncStatus status;

  /// Ketuk untuk pull+push. Hanya dipakai saat [status.pending] > 0 dan tidak sync.
  final VoidCallback? onSyncNow;

  @override
  Widget build(BuildContext context) {
    if (!status.syncing && status.pending == 0) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final label = status.syncing
        ? l10n.bejelujorSyncSyncing
        : l10n.bejelujorSyncPending(status.pending);

    final tappable =
        !status.syncing && status.pending > 0 && onSyncNow != null;

    final pill = DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.secondary,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (status.syncing)
              const FCircularProgress(size: .sm)
            else
              Icon(
                FLucideIcons.cloudUpload,
                size: 14,
                color: theme.colors.mutedForeground,
              ),
            const SizedBox(width: 6),
            Text(label, style: theme.typography.body.sm),
          ],
        ),
      ),
    );

    if (tappable) {
      return Semantics(
        button: true,
        label: label,
        hint: l10n.bejelujorSyncTapHint,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onSyncNow,
            borderRadius: BorderRadius.circular(999),
            child: pill,
          ),
        ),
      );
    }

    return Semantics(
      liveRegion: true,
      label: label,
      child: pill,
    );
  }
}