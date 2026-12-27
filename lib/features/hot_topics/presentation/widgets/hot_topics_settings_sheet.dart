import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/hot_topics_prefs.dart';
import '../providers/hot_topics_providers.dart';

Future<void> showHotTopicsSettingsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => const _HotTopicsSettingsSheet(),
  );
}

class _HotTopicsSettingsSheet extends ConsumerStatefulWidget {
  const _HotTopicsSettingsSheet();

  @override
  ConsumerState<_HotTopicsSettingsSheet> createState() =>
      _HotTopicsSettingsSheetState();
}

class _HotTopicsSettingsSheetState
    extends ConsumerState<_HotTopicsSettingsSheet> {
  late int _windowDays;
  late int _limit;

  @override
  void initState() {
    super.initState();
    final prefs = ref.read(hotTopicsPrefsProvider);
    _windowDays = prefs.windowDays;
    _limit = prefs.limit;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final insets = MediaQuery.viewInsetsOf(context);

    return Padding(
      padding: EdgeInsets.only(bottom: insets.bottom),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.hotTopicsSettingsTitle,
                style: theme.typography.body.md.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Gap(8),
              Text(
                l10n.hotTopicsSettingsWindow,
                style: theme.typography.body.sm.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Gap(8),
              SizedBox(
                height: 32,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: HotTopicsPrefs.allowedWindowDays.length,
                  separatorBuilder: (_, _) => const Gap(6),
                  itemBuilder: (context, i) {
                    final days = HotTopicsPrefs.allowedWindowDays[i];
                    final selected = _windowDays == days;
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _windowDays = days),
                      child: FBadge(
                        variant: selected
                            ? FBadgeVariant.primary
                            : FBadgeVariant.secondary,
                        child: Text(_windowLabel(l10n, days)),
                      ),
                    );
                  },
                ),
              ),
              const Gap(12),
              FTileGroup(
                children: [
                  FTile(title: Text(l10n.hotTopicsSettingsLimit)),
                  for (final count in HotTopicsPrefs.allowedLimits)
                    FTile(
                      title: Text(l10n.hotTopicsSettingsLimitCount(count)),
                      suffix: _limit == count
                          ? Icon(
                              FLucideIcons.check,
                              size: 18,
                              color: theme.colors.primary,
                            )
                          : null,
                      onPress: () => setState(() => _limit = count),
                    ),
                ],
              ),
              const Gap(12),
              FButton(
                onPress: () async {
                  await ref
                      .read(hotTopicsPrefsProvider.notifier)
                      .apply(windowDays: _windowDays, limit: _limit);
                  if (context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
                child: Text(l10n.commonSave),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _windowLabel(AppLocalizations l10n, int days) => switch (days) {
    7 => l10n.hotTopicsSettingsWindow7d,
    30 => l10n.hotTopicsSettingsWindow30d,
    _ => l10n.hotTopicsSettingsWindow24h,
  };
}
