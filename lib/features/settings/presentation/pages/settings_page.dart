import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/feature_flags.dart';
import '../../../../core/i18n/locale_controller.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../about/about_router.dart';
import '../../../dictionary/presentation/widgets/lemma_dataset_settings_section.dart';
import '../../../profile/presentation/widgets/appearance_tiles.dart';
import '../../../report_bug/report_bug_router.dart';
import '../../settings_router.dart';
import 'notification_prefs_section.dart';
import 'voice_opt_in_section.dart';

/// Pengaturan aplikasi: preferensi non-identitas (bahasa, tampilan,
/// dukungan, tentang). Guest dan user login sama-sama boleh masuk
/// (kontrak MOBILE-I18N Section 8.2).
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(localeControllerProvider);

    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(l10n.settingsTitle),
        prefixes: [
          FHeaderAction.back(
            onPress: () =>
                context.canPop() ? context.pop() : context.go('/profile'),
          ),
        ],
      ),
      // childPad sudah kasih inset horizontal; ListView hanya vertical scroll end.
      child: ListView(
        padding: const EdgeInsets.fromLTRB(0, 4, 0, 32),
        children: [
          if (FeatureFlags.multiLanguageEnabled) ...[
            FTileGroup(
              label: Text(l10n.settingsGroupLanguage),
              children: [
                FTile(
                  prefix: const Icon(FLucideIcons.languages, size: 18),
                  title: Text(l10n.settingsLanguageTile),
                  subtitle: Text(locale.label),
                  suffix: const Icon(FLucideIcons.chevronRight, size: 16),
                  onPress: () => context.push(SettingsRouter.language.path),
                ),
              ],
            ),
            const Gap(8),
          ],
          FTileGroup(
            label: Text(l10n.settingsGroupAppearance),
            children: [
              themeModeTile(ref),
              paletteTile(ref),
              fontScaleTile(ref),
            ],
          ),
          const Gap(8),
          const NotificationPrefsSection(),
          const LemmaDatasetSettingsSection(),
          const VoiceOptInSection(),
          FTileGroup(
            label: Text(l10n.settingsGroupSafety),
            children: [
              FTile(
                prefix: const Icon(FLucideIcons.ban, size: 18),
                title: Text(l10n.settingsBlockedUsers),
                suffix: const Icon(FLucideIcons.chevronRight, size: 16),
                onPress: () =>
                    context.push(SettingsRouter.blockedUsers.path),
              ),
              FTile(
                prefix: const Icon(FLucideIcons.volumeX, size: 18),
                title: Text(l10n.settingsMutedJinyeUsers),
                suffix: const Icon(FLucideIcons.chevronRight, size: 16),
                onPress: () =>
                    context.push(SettingsRouter.mutedJinyeUsers.path),
              ),
            ],
          ),
          const Gap(8),
          FTileGroup(
            label: Text(l10n.settingsGroupSupport),
            children: [
              FTile(
                prefix: const Icon(FLucideIcons.flag, size: 18),
                title: Text(l10n.settingsReportBug),
                suffix: const Icon(FLucideIcons.chevronRight, size: 16),
                onPress: () => context.push(ReportBugRouter.reportBug.path),
              ),
            ],
          ),
          const Gap(8),
          FTileGroup(
            label: Text(l10n.settingsGroupAbout),
            children: [
              FTile(
                prefix: const Icon(FLucideIcons.info, size: 18),
                title: Text(l10n.settingsAboutApp),
                suffix: const Icon(FLucideIcons.chevronRight, size: 16),
                onPress: () => context.push(AboutRouter.about.path),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
