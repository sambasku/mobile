import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/inline_https_web_view.dart';
import '../../../../shared/widgets/small_button.dart';

/// Cuplikan halaman web statistik (`output_kind` url) + buka in-app browser.
class RegionStatisticUrlSnippet extends StatelessWidget {
  const RegionStatisticUrlSnippet({
    super.key,
    required this.uri,
    required this.onOpenInApp,
  });

  final Uri uri;
  final VoidCallback onOpenInApp;

  static const _snippetHeight = 200.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final host = uri.host.isNotEmpty ? uri.host : uri.toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onOpenInApp,
            borderRadius: BorderRadius.circular(12),
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: theme.colors.border),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(11),
                    ),
                    child: AbsorbPointer(
                      child: InlineHttpsWebView(
                        uri: uri,
                        height: _snippetHeight,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          FLucideIcons.link,
                          size: 16,
                          color: theme.colors.mutedForeground,
                        ),
                        const Gap(6),
                        Expanded(
                          child: Text(
                            host,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.typography.body.sm.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Icon(
                          FLucideIcons.chevronRight,
                          size: 18,
                          color: theme.colors.mutedForeground,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Gap(8),
        Text(
          l10n.exploreStatistikUrlSnippetTapHint,
          style: theme.typography.body.xs.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
        const Gap(12),
        Align(
          alignment: Alignment.centerLeft,
          child: SmallButton(
            label: l10n.exploreStatistikOpenInApp,
            onPress: onOpenInApp,
          ),
        ),
      ],
    );
  }
}