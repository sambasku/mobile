import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../core/models/speaker_status.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../explore/domain/entities/region.dart';
import '../../../explore/presentation/providers/regions_providers.dart';
import '../../domain/entities/username_availability.dart';
import '../models/edit_profile_state.dart';
import '../providers/edit_profile_providers.dart';
import '../../../../l10n/app_localizations.dart';

class EditProfilePage extends HookConsumerWidget {
  const EditProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(editProfileProvider);
    final username = useTextEditingController();
    final displayName = useTextEditingController();
    final bio = useTextEditingController();
    final regionId = useState<String?>(null);
    final villageId = useState<String?>(null);
    final speakerStatus = useState<SpeakerStatus?>(null);
    useListenable(username);
    useListenable(displayName);
    useListenable(bio);

    final regionsAsync = ref.watch(regionsProvider);
    final regions = regionsAsync.asData?.value;
    final catalogReady = regions != null;
    final catalogLoading = regionsAsync.isLoading && regions == null;

    useEffect(() {
      Future.microtask(() async {
        final loaded = await ref.read(editProfileProvider.notifier).load();
        if (loaded == null || !context.mounted) return;
        username.text = loaded.username;
        displayName.text = loaded.displayName;
        bio.text = loaded.bio;
        speakerStatus.value = SpeakerStatus.tryParse(loaded.speakerStatus);
        regionId.value = loaded.regionId;
        villageId.value = loaded.villageId;
      });
      return null;
    }, const []);

    useEffect(() {
      void listener() {
        ref.read(editProfileProvider.notifier).onUsernameChanged(username.text);
      }

      username.addListener(listener);
      return () => username.removeListener(listener);
    }, [username]);

    ref.listen(editProfileProvider.select((s) => s.successMessage), (_, next) {
      if (next == null || !context.mounted) return;
      showFToast(
        context: context,
        title: Text(next),
        variant: .primary,
      );
      if (context.mounted && context.canPop()) {
        context.pop();
      } else if (context.mounted) {
        context.go('/profile');
      }
    });

    ref.listen(editProfileProvider.select((s) => s.errorMessage), (_, next) {
      if (next == null || !context.mounted) return;
      showAppErrorSheet(context, message: next).whenComplete(() {
        if (context.mounted) {
          ref.read(editProfileProvider.notifier).clearError();
        }
      });
    });

    final canSubmit = state.canSubmitUsername &&
        displayName.text.trim().isNotEmpty &&
        displayName.text.trim().length <= 100 &&
        bio.text.trim().length <= 500 &&
        !state.isSubmitting &&
        !state.isLoading;

    void submit() => ref.read(editProfileProvider.notifier).submit(
          username: username.text.trim(),
          displayName: displayName.text,
          bio: bio.text,
          speakerStatus: speakerStatus.value?.wire,
          regionId: regionId.value,
          villageId: villageId.value,
        );

    final all = regions ?? const <Region>[];
    final kecamatan = all.where((r) => r.type == RegionType.kecamatan).toList()
      ..sort(_byName);
    final desa = all
        .where((r) => r.type == RegionType.desa && r.parentId == regionId.value)
        .toList()
      ..sort(_byName);
    final menuMaxHeight = math.max(
      320.0,
      MediaQuery.sizeOf(context).height * 0.45,
    );
    final l10n = AppLocalizations.of(context);
    final canPickRegion = catalogReady && !state.isSubmitting;
    final canPickVillage = canPickRegion && regionId.value != null;

    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(l10n.profileEditTitle),
        prefixes: [
          FHeaderAction.back(
            onPress: () =>
                context.canPop() ? context.pop() : context.go('/profile'),
          ),
        ],
      ),
      footer: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: FButton(
            onPress: canSubmit ? submit : null,
            prefix: state.isSubmitting ? const FCircularProgress() : null,
            child: Text(l10n.commonSave),
          ),
        ),
      ),
      child: state.isLoading
          ? const Center(child: FCircularProgress())
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                FTextField(
                  control: .managed(controller: username),
                  enabled: !state.isSubmitting && !state.isUsernameLocked,
                  label: Text(l10n.profileUsernameLabel),
                  hint: l10n.profileUsernameHint,
                  maxLength: 30,
                  textInputAction: .next,
                ),
                const Gap(6),
                if (state.isUsernameLocked &&
                    state.usernameChangeAllowedAt != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      l10n.profileUsernameCooldown(
                        _formatAllowedAt(state.usernameChangeAllowedAt!),
                      ),
                      style: context.theme.typography.body.sm.copyWith(
                        color: context.theme.colors.mutedForeground,
                      ),
                    ),
                  ),
                _UsernameStatusLabel(
                  status: state.usernameStatus,
                  l10n: l10n,
                ),
                const Gap(8),
                FButton(
                  variant: .outline,
                  onPress: state.isSubmitting
                      ? null
                      : () => _showUsernameHistorySheet(
                            context: context,
                            ref: ref,
                            usernameController: username,
                            displayName: displayName.text,
                            bio: bio.text,
                            regionId: regionId.value,
                            villageId: villageId.value,
                          ),
                  child: Text(l10n.profileUsernameHistoryAction),
                ),
                const Gap(12),
                FTextField(
                  control: .managed(controller: displayName),
                  enabled: !state.isSubmitting,
                  label: Text(l10n.profileDisplayNameLabel),
                  hint: l10n.profileDisplayNameHint,
                  maxLength: 100,
                  textInputAction: .next,
                ),
                const Gap(12),
                FTextField(
                  control: .managed(controller: bio),
                  enabled: !state.isSubmitting,
                  label: Text(l10n.profileBioLabel),
                  hint: l10n.profileBioHint,
                  maxLength: 500,
                  maxLines: 4,
                  textInputAction: .done,
                  onSubmit: canSubmit ? (_) => submit() : null,
                ),
                const Gap(12),
                FTileGroup(
                  label: Text(l10n.profileSpeakerLabel),
                  children: [
                    FTile(
                      title: Text(l10n.profileSpeakerNative),
                      enabled: !state.isSubmitting,
                      suffix: speakerStatus.value == SpeakerStatus.native
                          ? const Icon(FLucideIcons.check, size: 16)
                          : null,
                      onPress: state.isSubmitting
                          ? null
                          : () => speakerStatus.value = SpeakerStatus.native,
                    ),
                    FTile(
                      title: Text(l10n.profileSpeakerLearner),
                      enabled: !state.isSubmitting,
                      suffix: speakerStatus.value == SpeakerStatus.learner
                          ? const Icon(FLucideIcons.check, size: 16)
                          : null,
                      onPress: state.isSubmitting
                          ? null
                          : () => speakerStatus.value = SpeakerStatus.learner,
                    ),
                  ],
                ),
                if (state.canPickRoleBadge) ...[
                  const Gap(12),
                  FTileGroup(
                    children: [
                      FTile(
                        title: Text(l10n.profileRoleBadgeTitle),
                        subtitle: Text(
                          _roleBadgeSubtitle(l10n, state.displayedRoleBadge),
                        ),
                        enabled: !state.isSubmitting,
                        onPress: state.isSubmitting
                            ? null
                            : () => _pickRoleBadge(context, ref, state),
                      ),
                    ],
                  ),
                ],
                const Gap(12),
                FTileGroup(
                  children: [
                    _regionSelect(
                      key: ValueKey('kec-${regionId.value}'),
                      title: l10n.profileDistrictLabel,
                      value: regionId.value,
                      options: kecamatan,
                      enabled: canPickRegion,
                      loading: catalogLoading,
                      catalogReady: catalogReady,
                      maxHeight: menuMaxHeight,
                      l10n: l10n,
                      onChange: (next) {
                        regionId.value = next;
                        final stillValid = all.any(
                          (r) =>
                              r.type == RegionType.desa &&
                              r.parentId == next &&
                              r.id == villageId.value,
                        );
                        if (!stillValid) villageId.value = null;
                      },
                    ),
                    _regionSelect(
                      key: ValueKey('desa-${regionId.value}-${villageId.value}'),
                      title: l10n.profileVillageLabel,
                      value: villageId.value,
                      options: desa,
                      enabled: canPickVillage,
                      loading: catalogLoading,
                      catalogReady: catalogReady,
                      maxHeight: menuMaxHeight,
                      l10n: l10n,
                      onChange: (next) => villageId.value = next,
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

class _UsernameStatusLabel extends StatelessWidget {
  const _UsernameStatusLabel({
    required this.status,
    required this.l10n,
  });

  final UsernameAvailabilityStatus status;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    if (status == UsernameAvailabilityStatus.idle ||
        status == UsernameAvailabilityStatus.current) {
      return const SizedBox.shrink();
    }

    if (status == UsernameAvailabilityStatus.checking) {
      return Row(
        children: [
          const FCircularProgress(size: .sm),
          const Gap(8),
          Text(
            l10n.profileUsernameChecking,
            style: context.theme.typography.body.sm.copyWith(
              color: colors.mutedForeground,
            ),
          ),
        ],
      );
    }

    final (text, color) = switch (status) {
      UsernameAvailabilityStatus.available => (
          l10n.profileUsernameAvailable,
          colors.primary,
        ),
      UsernameAvailabilityStatus.reclaimable => (
          l10n.profileUsernameReclaimable,
          colors.primary,
        ),
      UsernameAvailabilityStatus.taken => (
          l10n.profileUsernameTaken,
          colors.destructive,
        ),
      UsernameAvailabilityStatus.reserved => (
          l10n.profileUsernameReserved,
          colors.destructive,
        ),
      UsernameAvailabilityStatus.invalid => (
          l10n.profileUsernameInvalid,
          colors.destructive,
        ),
      _ => (l10n.profileUsernameInvalid, colors.destructive),
    };

    return Text(
      text,
      style: context.theme.typography.body.sm.copyWith(color: color),
    );
  }
}

String _formatAllowedAt(DateTime at) {
  final local = at.toLocal();
  final d = local.day.toString().padLeft(2, '0');
  final m = local.month.toString().padLeft(2, '0');
  final y = local.year.toString();
  final h = local.hour.toString().padLeft(2, '0');
  final min = local.minute.toString().padLeft(2, '0');
  return '$d/$m/$y $h:$min';
}

Future<void> _showUsernameHistorySheet({
  required BuildContext context,
  required WidgetRef ref,
  required TextEditingController usernameController,
  required String displayName,
  required String bio,
  required String? regionId,
  required String? villageId,
}) async {
  final notifier = ref.read(editProfileProvider.notifier);
  await notifier.loadUsernameHistory();
  if (!context.mounted) return;
  final l10n = AppLocalizations.of(context);
  final state = ref.read(editProfileProvider);

  await showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      final items = state.usernameHistory;
      return Padding(
        padding: MediaQuery.viewInsetsOf(sheetContext),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: .min,
            children: [
              FTileGroup(
                children: [
                  FTile(
                    title: Text(l10n.profileUsernameHistoryTitle),
                    subtitle: Text(l10n.profileUsernameHistorySubtitle),
                  ),
                  if (state.isHistoryLoading)
                    FTile(
                      title: Text(l10n.profileUsernameHistoryAction),
                      suffix: const FCircularProgress(size: .sm),
                    )
                  else if (items.isEmpty)
                    FTile(title: Text(l10n.profileUsernameHistoryEmpty))
                  else
                    for (final item in items)
                      FTile(
                        title: Text(
                          l10n.profileUsernameHistoryRow(
                            item.oldUsername,
                            item.newUsername,
                          ),
                        ),
                        subtitle: item.canReclaim
                            ? Text(l10n.profileUsernameHistoryCanReclaim)
                            : null,
                        suffix: item.canReclaim
                            ? FButton(
                                variant: .outline,
                                onPress: () {
                                  Navigator.of(sheetContext).pop();
                                  usernameController.text = item.oldUsername;
                                  ref
                                      .read(editProfileProvider.notifier)
                                      .onUsernameChanged(item.oldUsername);
                                  unawaited(
                                    ref.read(editProfileProvider.notifier).submit(
                                          username: item.oldUsername,
                                          displayName: displayName,
                                          bio: bio,
                                          regionId: regionId,
                                          villageId: villageId,
                                        ),
                                  );
                                },
                                child: Text(l10n.profileUsernameReclaimAction),
                              )
                            : null,
                      ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

int _byName(Region a, Region b) =>
    a.name.toLowerCase().compareTo(b.name.toLowerCase());

String _roleBadgeSubtitle(AppLocalizations l10n, String? badge) {
  return switch (badge) {
    'verifier' => l10n.profileRoleBadgeOptionVerifier,
    'sponsor' => l10n.profileRoleBadgeOptionSponsor,
    _ => l10n.profileRoleBadgeOptionSponsor,
  };
}

Future<void> _pickRoleBadge(
  BuildContext context,
  WidgetRef ref,
  EditProfileState state,
) async {
  final l10n = AppLocalizations.of(context);
  final current = state.displayedRoleBadge == 'verifier'
      ? 'verifier'
      : 'sponsor';
  final picked = await showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      return Padding(
        padding: MediaQuery.of(sheetContext).viewInsets,
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FTileGroup(
                label: Text(l10n.profileRoleBadgeTitle),
                children: [
                  FTile(
                    title: Text(l10n.profileRoleBadgeOptionSponsor),
                    subtitle: Text(l10n.profileRoleBadgeOptionSponsorHint),
                    suffix: current == 'sponsor'
                        ? const Icon(FLucideIcons.check, size: 16)
                        : null,
                    onPress: () => Navigator.pop(sheetContext, 'sponsor'),
                  ),
                  FTile(
                    title: Text(l10n.profileRoleBadgeOptionVerifier),
                    subtitle: Text(l10n.profileRoleBadgeOptionVerifierHint),
                    suffix: current == 'verifier'
                        ? const Icon(FLucideIcons.check, size: 16)
                        : null,
                    onPress: () => Navigator.pop(sheetContext, 'verifier'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
  if (picked == null || !context.mounted || picked == current) return;
  await ref.read(editProfileProvider.notifier).updateDisplayedRoleBadge(picked);
}

FTileMixin _regionSelect({
  required Key key,
  required String title,
  required String? value,
  required List<Region> options,
  required bool enabled,
  required bool loading,
  required bool catalogReady,
  required double maxHeight,
  required AppLocalizations l10n,
  required ValueChanged<String?> onChange,
}) {
  final known = options.where((r) => r.id == value).firstOrNull;
  final details = loading
      ? l10n.profileRegionLoading
      : !catalogReady
      ? l10n.profileRegionNotLoaded
      : (known?.name ?? value ?? l10n.profileNotFilled);
  final sentinel = value ?? '';

  return FSelectMenuTile<String>(
    key: key,
    enabled: enabled,
    title: Text(title),
    details: Text(details),
    maxHeight: maxHeight,
    selectControl: FMultiValueControl.managedRadio(
      initial: sentinel,
      onChange: (values) {
        if (!enabled || values.length != 1) return;
        final next = values.first;
        onChange(next.isEmpty ? null : next);
      },
    ),
    menu: [
      FSelectTile(value: '', title: Text(l10n.profileNotFilled)),
      if (value != null && known == null && value.isNotEmpty)
        FSelectTile(value: value, title: Text(value)),
      for (final region in options)
        FSelectTile(value: region.id, title: Text(region.name)),
    ],
  );
}
