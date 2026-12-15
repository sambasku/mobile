import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/jinye_my_answer.dart';

/// Keterangan untuk viewer yang sudah menjawab Jinye tanya ini.
class JinyeMyAnswerBanner extends StatelessWidget {
  const JinyeMyAnswerBanner({
    required this.answer,
    this.onCanvas = false,
    super.key,
  });

  final JinyeMyAnswer answer;
  final bool onCanvas;

  @override
  Widget build(BuildContext context) {
    final copy = describeJinyeMyAnswer(answer);
    if (copy == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final caption = _caption(l10n, copy);
    final theme = context.theme;
    final background = onCanvas
        ? Colors.black.withValues(alpha: 0.45)
        : theme.colors.foreground.withValues(alpha: 0.06);
    final foreground = onCanvas ? Colors.white : theme.colors.foreground;

    return Semantics(
      label: caption,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(
            caption,
            textAlign: TextAlign.center,
            style: theme.typography.body.xs.copyWith(
              color: foreground,
              height: 1.35,
            ),
          ),
        ),
      ),
    );
  }
}

String _caption(AppLocalizations l10n, JinyeAskAnswerCopy copy) {
  switch (copy.tone) {
    case JinyeAskAnswerTone.onePending:
      return l10n.jinyeAskAnsweredOnePending;
    case JinyeAskAnswerTone.oneVerified:
      return l10n.jinyeAskAnsweredOneVerified;
    case JinyeAskAnswerTone.oneRejected:
      return l10n.jinyeAskAnsweredOneRejected;
    case JinyeAskAnswerTone.allPending:
      return l10n.jinyeAskAnsweredAllPending(copy.count);
    case JinyeAskAnswerTone.allVerified:
      return l10n.jinyeAskAnsweredAllVerified(copy.count);
    case JinyeAskAnswerTone.allRejected:
      return l10n.jinyeAskAnsweredAllRejected(copy.count);
    case JinyeAskAnswerTone.mixed:
      final parts = <String>[
        if (copy.verifiedCount > 0)
          l10n.jinyeAskAnsweredVerifiedPart(copy.verifiedCount),
        if (copy.pendingCount > 0)
          l10n.jinyeAskAnsweredPendingPart(copy.pendingCount),
        if (copy.rejectedCount > 0)
          l10n.jinyeAskAnsweredRejectedPart(copy.rejectedCount),
      ];
      return l10n.jinyeAskAnsweredMany(copy.count, parts.join(', '));
  }
}
