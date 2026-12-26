import 'package:flutter/widgets.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';

import '../utils/leave_review.dart';

/// Layar penuh ketika peran tidak boleh meninjau. Bukan toast:
/// form keputusan tidak ikut tergambar.
class ReviewForbiddenPage extends StatelessWidget {
  const ReviewForbiddenPage({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final canPop = reviewCanPop(context);
    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) leaveReview(context);
      },
      child: reviewIosEdgeBackIfNeeded(
        canPop: canPop,
        onBack: () => leaveReview(context),
        child: FScaffold(
          header: FHeader.nested(
            title: Text(AppLocalizations.of(context).commonVerifierArea),
            prefixes: [FHeaderAction.back(onPress: () => leaveReview(context))],
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    FLucideIcons.shieldOff,
                    size: 36,
                    color: theme.colors.mutedForeground,
                  ),
                  const Gap(12),
                  Text(
                    AppLocalizations.of(context).commonForbiddenBody,
                    textAlign: TextAlign.center,
                    style: theme.typography.body.lg.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Gap(8),
                  Text(
                    message ?? AppLocalizations.of(context).commonForbiddenRole,
                    textAlign: TextAlign.center,
                    style: theme.typography.body.sm.copyWith(
                      color: theme.colors.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
