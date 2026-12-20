import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';

/// Resolves [AppLocalizations] for [context].
///
/// Uses the mounted delegate when present. Otherwise falls back to synchronous
/// [lookupAppLocalizations] from [Localizations.localeOf] - same path as
/// [AppLocalizations.delegate]. Fixes first-frame / route-swap races where
/// `AppLocalizations.of` is still null while locale is already set (Crashlytics
/// a156d362cb7cc461849a2067956b8dc9).
AppLocalizations appL10n(BuildContext context) {
  final mounted = Localizations.of<AppLocalizations>(context, AppLocalizations);
  if (mounted != null) return mounted;
  return lookupAppLocalizations(Localizations.localeOf(context));
}