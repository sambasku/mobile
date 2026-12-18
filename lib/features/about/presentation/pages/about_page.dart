import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/models/external_link.dart';
import '../../../../l10n/app_localizations.dart';

import '../../../../core/widgets/brand_logo.dart';
import '../../../../core/widgets/sponsor_badge_icon.dart';
import '../../../../shared/widgets/cached_network_image_with_fallback.dart';
import '../../../../shared/widgets/image_placeholder_256.dart';
import '../../../../shared/widgets/profile_hero_shell.dart';
import '../../../../shared/widgets/profile_identity_header.dart';
import '../../../../shared/widgets/public_browse_list_divider.dart';
import '../../../user_profile/presentation/widgets/profile_activity_section.dart'
    show OverlapAboveBox, ProfileBarClearanceHeader;
import '../../about_router.dart';
import '../../data/datasources/about_api_datasource.dart';
import '../../../usaha/usaha_router.dart';
import '../../../user_profile/user_profile_router.dart';
import '../../../verifier_application/verifier_application_router.dart';
import '../providers/about_api_providers.dart';
import 'oss_licenses_page.dart';

/// Halaman About: identitas app + blok info & fitur (murni info app).
/// Daftar Sponsor/Tim pindah ke halaman Komunitas (Phase 5).
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  /// Profil organisasi sekaligus daftar repo publik (kode sumber).
  static final Uri githubUri = Uri.parse('https://github.com/sambasku');

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);

    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(l10n.aboutTitle),
        prefixes: [
          FHeaderAction.back(
            onPress: () =>
                context.canPop() ? context.pop() : context.go('/profile'),
          ),
        ],
      ),
      child: FutureBuilder<PackageInfo>(
        future: PackageInfo.fromPlatform(),
        builder: (context, snapshot) {
          final info = snapshot.data;
          final versionLabel = info == null
              ? '…'
              : '${info.version} (${info.buildNumber})';

          return ListView(
            padding: const EdgeInsets.fromLTRB(0, 8, 0, 32),
            children: [
              const BrandMark(size: kBrandMarkHeroSize),
              const Gap(8),
              Text(
                AppLocalizations.of(context).aboutTagline,
                textAlign: TextAlign.center,
                style: theme.typography.body.xs.copyWith(
                  height: 1.2,
                  color: theme.colors.mutedForeground,
                ),
              ),
              const Gap(2),
              Text(
                AppLocalizations.of(context).aboutVersion(versionLabel),
                textAlign: TextAlign.center,
                style: theme.typography.body.xs.copyWith(
                  height: 1.2,
                  color: theme.colors.mutedForeground,
                ),
              ),
              const Gap(16),
              _AboutBlock(title: l10n.aboutWhatTitle, body: l10n.aboutWhatBody),
              const Gap(16),
              _AboutLinkBlock(
                title: l10n.aboutSourceTitle,
                body: l10n.aboutSourceBody,
                actionLabel: l10n.aboutSourceAction,
                onPress: () => launchExternalUrl(AboutPage.githubUri),
              ),
              const Gap(16),
              _AboutLinkBlock(
                title: l10n.aboutOssTitle,
                body: l10n.aboutOssBody,
                actionLabel: l10n.aboutOssAction,
                icon: FLucideIcons.bookOpen,
                onPress: () => context.push(OssLicensesPage.path),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Halaman Sponsor ATAU Tim (tanpa tab atas).
/// Dipilih lewat [showTeam]: true = Tim Kami (+ chip), false = Sponsor & Mitra.
class SponsorshipTeamPage extends StatelessWidget {
  const SponsorshipTeamPage({super.key, this.showTeam = false});

  final bool showTeam;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = showTeam ? l10n.aboutTabTeam : l10n.aboutSponsorsSectionTitle;
    final coverHeight = ProfileIdentityHeader.coverHeightOf(
      ProfileHeaderVariant.compact,
      MediaQuery.sizeOf(context).width,
    );
    final barOffset =
        MediaQuery.paddingOf(context).top + ProfileHeroShell.barHeight;

    return FScaffold(
      childPad: false,
      child: ProfileHeroShell(
        showBack: true,
        onBack: () =>
            context.canPop() ? context.pop() : context.go('/explore/komunitas'),
        backLabel: l10n.commonBack,
        coverHeight: coverHeight,
        title: title,
        compactActions: true,
        scrollView: showTeam
            ? _TeamTab(topClearance: barOffset)
            : _SponsorsTab(topClearance: barOffset),
      ),
    );
  }
}

class _SponsorsTab extends ConsumerWidget {
  const _SponsorsTab({required this.topClearance});

  final double topClearance;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(aboutSponsorshipsProvider);
        await ref.read(aboutSponsorshipsProvider.future);
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPersistentHeader(
            pinned: true,
            delegate: ProfileBarClearanceHeader(height: topClearance),
          ),
          SliverToBoxAdapter(
            child: OverlapAboveBox(
              overlap: topClearance,
              child: _AboutHeroBanner(
                asset: 'assets/images/community/sponsor.webp',
                title: l10n.aboutSponsorsSectionTitle,
                subtitle: l10n.aboutSponsorsHeroSubtitle,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            sliver: SliverList.list(
              children: [
                _CompactTappableCta(
                  title: l10n.aboutSponsorsCtaTitle,
                  body: l10n.aboutSponsorsCtaBody,
                  actionLabel: l10n.aboutSponsorsCtaAction,
                  actionIcon: FLucideIcons.handshake,
                  onPress: () => context.push(AboutRouter.sponsorshipForm.path),
                ),
                const Gap(16),
                const _SponsorsSection(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum _TeamChip { tim, verifikator, kontributor }

/// Tab Tim: chip filter Tim | Verifikator | Kontributor (pola chip aktivitas).
/// Data Tim = users.is_team lewat GET /about/team.
class _TeamTab extends ConsumerStatefulWidget {
  const _TeamTab({required this.topClearance});

  final double topClearance;

  @override
  ConsumerState<_TeamTab> createState() => _TeamTabState();
}

class _TeamTabState extends ConsumerState<_TeamTab> {
  var _chip = _TeamChip.tim;
  final _scroll = ScrollController();
  Object? _fillToken;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_maybeLoadMore);
  }

  @override
  void dispose() {
    _scroll.removeListener(_maybeLoadMore);
    _scroll.dispose();
    super.dispose();
  }

  void _maybeLoadMore() {
    if (_chip != _TeamChip.kontributor || !_scroll.hasClients) return;
    final data = ref.read(aboutContributorsProvider).value;
    if (data == null || !data.hasMore || data.loadingMore) return;
    if (_scroll.position.maxScrollExtent - _scroll.position.pixels < 200) {
      ref.read(aboutContributorsProvider.notifier).loadMore();
    }
  }

  /// Halaman penuh tapi viewport belum penuh - paksa muat lagi sampai
  /// bisa scroll atau habis.
  void _scheduleFillCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      if (_chip != _TeamChip.kontributor) return;
      final data = ref.read(aboutContributorsProvider).value;
      if (data == null || !data.hasMore || data.loadingMore) return;
      if (_scroll.position.maxScrollExtent <= _scroll.position.pixels) {
        _maybeLoadMore();
      }
    });
  }

  Future<void> _refresh() async {
    switch (_chip) {
      case _TeamChip.tim:
        ref.invalidate(aboutTeamProvider);
        await ref.read(aboutTeamProvider.future);
      case _TeamChip.verifikator:
        ref.invalidate(aboutVerifiersProvider);
        await ref.read(aboutVerifiersProvider.future);
      case _TeamChip.kontributor:
        ref.invalidate(aboutContributorsProvider);
        await ref.read(aboutContributorsProvider.future);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (title, body) = switch (_chip) {
      _TeamChip.tim => (l10n.aboutTabTeam, l10n.aboutTeamSectionBody),
      _TeamChip.verifikator => (
        l10n.aboutVerifiersTitle,
        l10n.aboutVerifiersSectionBody,
      ),
      _TeamChip.kontributor => (
        l10n.aboutContributorsTitle,
        l10n.aboutContributorsSectionBody,
      ),
    };
    if (_chip == _TeamChip.kontributor) {
      final contributors = ref.watch(aboutContributorsProvider).value;
      if (contributors != null &&
          contributors.hasMore &&
          !contributors.loadingMore) {
        final fillToken = Object.hash(
          contributors.items.length,
          contributors.hasMore,
        );
        if (fillToken != _fillToken) {
          _fillToken = fillToken;
          _scheduleFillCheck();
        }
      }
    }
    return RefreshIndicator(
      onRefresh: _refresh,
      child: CustomScrollView(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPersistentHeader(
            pinned: true,
            delegate: ProfileBarClearanceHeader(height: widget.topClearance),
          ),
          SliverToBoxAdapter(
            child: OverlapAboveBox(
              overlap: widget.topClearance,
              child: _AboutHeroBanner(
                asset: 'assets/images/community/tim.webp',
                title: l10n.aboutTabTeam,
                subtitle: l10n.aboutTeamHeroSubtitle,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            sliver: SliverList.list(
              children: [
                _TeamFilterChips(
                  selected: _chip,
                  onSelect: (c) {
                    _fillToken = null;
                    setState(() => _chip = c);
                  },
                ),
                const Gap(12),
                _AboutBlock(title: title, body: body),
                const Gap(12),
                _TeamCtaSection(chip: _chip),
                switch (_chip) {
                  _TeamChip.tim => const _TeamCoreSection(),
                  _TeamChip.verifikator => const _VerifiersSection(),
                  _TeamChip.kontributor => const _ContributorsFlatSection(),
                },
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TeamCtaSection extends StatelessWidget {
  const _TeamCtaSection({required this.chip});

  final _TeamChip chip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (chip) {
      _TeamChip.tim => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: _CompactTappableCta(
          title: l10n.aboutTeamCtaTitle,
          body: l10n.aboutTeamCtaBody,
          actionLabel: l10n.aboutContributeWhoEntryAction,
          actionIcon: FLucideIcons.users,
          onPress: () => context.push(AboutRouter.teamContribute.path),
        ),
      ),
      _TeamChip.verifikator => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: _CompactTappableCta(
          title: l10n.aboutVerifierCtaTitle,
          body: l10n.aboutVerifierCtaBody,
          actionLabel: l10n.aboutVerifierCtaAction,
          actionIcon: FLucideIcons.shieldCheck,
          onPress: () => context.push(VerifierApplicationRouter.apply.path),
        ),
      ),
      _TeamChip.kontributor => const SizedBox.shrink(),
    };
  }
}

/// Satu area tappable: judul + body + label aksi (compact).
class _CompactTappableCta extends StatelessWidget {
  const _CompactTappableCta({
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.actionIcon,
    required this.onPress,
  });

  final String title;
  final String body;
  final String actionLabel;
  final IconData actionIcon;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onPress,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.typography.body.sm.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colors.foreground,
                      ),
                    ),
                    const Gap(2),
                    Text(
                      body,
                      style: theme.typography.body.xs.copyWith(
                        color: theme.colors.mutedForeground,
                        height: 1.35,
                      ),
                    ),
                    const Gap(4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(actionIcon, size: 12, color: theme.colors.primary),
                        const Gap(4),
                        Text(
                          actionLabel,
                          style: theme.typography.body.xs.copyWith(
                            fontWeight: FontWeight.w600,
                            color: theme.colors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(
                FLucideIcons.chevronRight,
                size: 16,
                color: theme.colors.mutedForeground,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TeamFilterChips extends StatelessWidget {
  const _TeamFilterChips({required this.selected, required this.onSelect});

  final _TeamChip selected;
  final ValueChanged<_TeamChip> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final labels = {
      _TeamChip.tim: l10n.aboutChipTeam,
      _TeamChip.verifikator: l10n.aboutChipVerifiers,
      _TeamChip.kontributor: l10n.aboutChipContributors,
    };
    // Scaffold childPad sudah inset horizontal - jangan dobel 12.
    return SizedBox(
      height: 32,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(vertical: 2),
        itemCount: labels.length,
        separatorBuilder: (_, _) => const Gap(6),
        itemBuilder: (context, i) {
          final chip = labels.keys.elementAt(i);
          final isSelected = chip == selected;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onSelect(chip),
            child: FBadge(
              variant: isSelected
                  ? FBadgeVariant.primary
                  : FBadgeVariant.secondary,
              child: Text(labels[chip]!),
            ),
          );
        },
      ),
    );
  }
}

/// Inti Tim: users.is_team (avatar + team_as + note).
class _TeamCoreSection extends ConsumerWidget {
  const _TeamCoreSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(aboutTeamProvider);
    final members = async.value;
    if (async.isLoading && members == null) {
      return const _SectionSkeleton(tileCount: 3);
    }
    if (members == null || members.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 0),
        child: Text(
          l10n.aboutTeamChipEmpty,
          style: context.theme.typography.body.sm.copyWith(
            color: context.theme.colors.mutedForeground,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < members.length; i++) ...[
          _TeamMemberTile(member: members[i]),
          if (i < members.length - 1) ...[
            const Gap(8),
            const PublicBrowseListDivider(),
            const Gap(8),
          ],
        ],
      ],
    );
  }
}

/// Warga: nama saja + paginasi server.
class _ContributorsFlatSection extends ConsumerWidget {
  const _ContributorsFlatSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(aboutContributorsProvider);
    final state = async.value;
    if (async.isLoading && state == null) {
      return const _SectionSkeleton(tileCount: 4);
    }
    if (state == null || state.items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 0),
        child: Text(
          l10n.aboutTeamChipEmpty,
          style: context.theme.typography.body.sm.copyWith(
            color: context.theme.colors.mutedForeground,
          ),
        ),
      );
    }

    final theme = context.theme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in state.items)
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => UserProfileRouter.open(
                context,
                item.username,
                displayName: item.displayName,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  item.displayName,
                  style: theme.typography.body.sm.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colors.foreground,
                  ),
                ),
              ),
            ),
          ),
        if (state.loadingMore) ...[
          const Gap(8),
          const Center(child: FCircularProgress(size: .sm)),
        ],
      ],
    );
  }
}

/// Verifikator: satu baris kompak (avatar, nama, chevron) + paginasi server.
class _VerifiersSection extends ConsumerWidget {
  const _VerifiersSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(aboutVerifiersProvider);
    final state = async.value;
    if (async.isLoading && state == null) {
      return const _SectionSkeleton(tileCount: 3);
    }
    if (state == null || state.items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 0),
        child: Text(
          l10n.aboutTeamChipEmpty,
          style: context.theme.typography.body.sm.copyWith(
            color: context.theme.colors.mutedForeground,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < state.items.length; i++) ...[
          _CompactVerifierTile(verifier: state.items[i]),
          if (i < state.items.length - 1) ...[
            const Gap(6),
            const PublicBrowseListDivider(),
            const Gap(6),
          ],
        ],
        if (state.hasMore) ...[
          const Gap(8),
          FButton(
            variant: FButtonVariant.outline,
            onPress: state.loadingMore
                ? null
                : () => ref.read(aboutVerifiersProvider.notifier).loadMore(),
            prefix: state.loadingMore ? const FCircularProgress() : null,
            child: Text(l10n.aboutContributorsLoadMore),
          ),
        ],
      ],
    );
  }
}

class _CompactVerifierTile extends StatelessWidget {
  const _CompactVerifierTile({required this.verifier});

  final AboutVerifier verifier;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => UserProfileRouter.open(
          context,
          verifier.username,
          displayName: verifier.displayName,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipOval(
                child: SizedBox(
                  width: 32,
                  height: 32,
                  child: verifier.avatarUrl == null
                      ? const ImagePlaceholder256()
                      : CachedNetworkImageWithFallback(
                          imageUrl: verifier.avatarUrl!,
                          fallback: const ImagePlaceholder256(),
                          fit: BoxFit.cover,
                        ),
                ),
              ),
              const Gap(10),
              Expanded(
                child: Text(
                  verifier.displayName,
                  style: theme.typography.body.sm.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colors.foreground,
                  ),
                ),
              ),
              Icon(
                FLucideIcons.chevronRight,
                size: 16,
                color: theme.colors.mutedForeground,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TeamMemberTile extends StatelessWidget {
  const _TeamMemberTile({required this.member});

  final AboutTeamMember member;

  @override
  Widget build(BuildContext context) {
    final role = member.teamAs?.trim();
    final noteLines = member.teamNoteLines;
    return _PersonAvatarTile(
      username: member.username,
      displayName: member.primaryName,
      avatarUrl: member.avatarUrl,
      roleLine: (role != null && role.isNotEmpty) ? role : null,
      noteLines: noteLines,
    );
  }
}

class _PersonAvatarTile extends StatelessWidget {
  const _PersonAvatarTile({
    required this.username,
    required this.displayName,
    this.avatarUrl,
    this.roleLine,
    this.noteLines = const [],
  });

  final String username;
  final String displayName;
  final String? avatarUrl;
  final String? roleLine;
  final List<String> noteLines;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final tile = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 10),
          child: ClipOval(
            child: SizedBox(
              width: 40,
              height: 40,
              child: avatarUrl == null
                  ? const ImagePlaceholder256()
                  : CachedNetworkImageWithFallback(
                      imageUrl: avatarUrl!,
                      fallback: const ImagePlaceholder256(),
                      fit: BoxFit.cover,
                    ),
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                displayName,
                style: theme.typography.body.sm.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colors.foreground,
                ),
              ),
              if (roleLine case final role? when role.isNotEmpty) ...[
                const Gap(2),
                Text(
                  role,
                  style: theme.typography.body.xs.copyWith(
                    fontWeight: FontWeight.w500,
                    color: theme.colors.primary,
                    height: 1.4,
                  ),
                ),
              ],
              if (noteLines.isNotEmpty)
                for (final line in noteLines) ...[
                  const Gap(2),
                  Text(
                    line,
                    style: theme.typography.body.xs.copyWith(
                      color: theme.colors.mutedForeground,
                      fontStyle: FontStyle.italic,
                      height: 1.4,
                    ),
                  ),
                ],
            ],
          ),
        ),
      ],
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () =>
            UserProfileRouter.open(context, username, displayName: displayName),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Expanded(child: tile),
              Icon(
                FLucideIcons.chevronRight,
                size: 16,
                color: theme.colors.mutedForeground,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Daftar sponsor dari API. Soft-fail bila kosong/gagal.
class _SponsorsSection extends ConsumerWidget {
  const _SponsorsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(aboutSponsorshipsProvider);
    final sponsors = async.value;
    if (async.isLoading && sponsors == null) {
      return const _SectionSkeleton(tileCount: 3);
    }
    if (sponsors == null || sponsors.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          children: [
            Icon(
              FLucideIcons.handshake,
              size: 40,
              color: context.theme.colors.mutedForeground,
            ),
            const Gap(12),
            Text(
              l10n.aboutSponsorsEmptyTitle,
              textAlign: TextAlign.center,
              style: context.theme.typography.body.sm.copyWith(
                color: context.theme.colors.mutedForeground,
              ),
            ),
          ],
        ),
      );
    }

    final theme = context.theme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              l10n.aboutSponsorsSectionTitle,
              style: theme.typography.body.sm.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colors.foreground,
              ),
            ),
            const Gap(4),
            Tooltip(
              message: l10n.aboutSponsorsTooltip,
              triggerMode: TooltipTriggerMode.tap,
              showDuration: const Duration(seconds: 6),
              child: Icon(
                FLucideIcons.info,
                size: 14,
                color: theme.colors.mutedForeground,
              ),
            ),
          ],
        ),
        const Gap(4),
        for (final sponsor in sponsors) ...[
          _SponsorTile(sponsor: sponsor),
          const Gap(8),
        ],
      ],
    );
  }
}

bool _sponsorNameMatchesDisplay(String sponsorName, String? userDisplayName) {
  final display = userDisplayName?.trim();
  if (display == null || display.isEmpty) return true;
  return sponsorName.trim().toLowerCase() == display.toLowerCase();
}

class _SponsorTile extends StatelessWidget {
  const _SponsorTile({required this.sponsor});

  final AboutSponsorship sponsor;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final note = sponsor.note.trim();

    final imageUrl = sponsor.resolvedImageUrl;
    final imageSource = sponsor.resolvedImageSource;
    final image = SizedBox(
      width: 40,
      height: 40,
      child: imageUrl == null
          ? const ImagePlaceholder256()
          : CachedNetworkImageWithFallback(
              imageUrl: imageUrl,
              fallback: const ImagePlaceholder256(),
              fit: BoxFit.cover,
            ),
    );
    final avatar = Padding(
      padding: const EdgeInsets.only(right: 10),
      child: imageSource == SponsorImageSource.avatar
          ? ClipOval(child: image)
          : ClipRRect(borderRadius: BorderRadius.circular(8), child: image),
    );

    final username = sponsor.username;
    final usahaSlug = sponsor.usahaSlug?.trim();
    final hasUsahaSlug = usahaSlug != null && usahaSlug.isNotEmpty;
    final canNav = username != null || hasUsahaSlug;

    void onNav() {
      if (username != null) {
        UserProfileRouter.open(
          context,
          username,
          displayName: sponsor.userDisplayName ?? sponsor.name,
        );
        return;
      }
      if (hasUsahaSlug) {
        context.push(UsahaRouter.detailPath(usahaSlug));
      }
    }

    final displayName = sponsor.userDisplayName?.trim();
    final showMiddleDisplay =
        username != null &&
        displayName != null &&
        displayName.isNotEmpty &&
        !_sponsorNameMatchesDisplay(sponsor.name, displayName);

    final nameBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                sponsor.name,
                style: theme.typography.body.sm.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colors.foreground,
                ),
              ),
            ),
            const Gap(3),
            SponsorBadgeIcon(
              tier: sponsor.tier,
              size: 13,
              onTap: () => showSponsorBadgeInfo(context, tier: sponsor.tier),
            ),
          ],
        ),
        if (showMiddleDisplay) ...[
          const Gap(2),
          Text(
            displayName,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
        ],
        if (username case final u?) ...[
          const Gap(2),
          Text(
            '@$u',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.typography.body.xs.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
        ],
        if (sponsor.description case final desc?) ...[
          const Gap(2),
          Text(
            desc,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
              height: 1.4,
            ),
          ),
        ],
        if (note.isNotEmpty) ...[
          const Gap(4),
          Text(
            note,
            style: theme.typography.body.xs.copyWith(
              color: theme.colors.mutedForeground,
              height: 1.4,
            ),
          ),
        ],
      ],
    );

    final tile = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        avatar,
        Expanded(child: nameBlock),
      ],
    );

    // #100: profil bila username; else usaha_slug. #147: globe terpisah.
    if (!canNav && sponsor.url == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: tile,
      );
    }
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: canNav ? onNav : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Expanded(child: tile),
              if (sponsor.url case final url?) _WebsiteAction(url: url),
              if (canNav)
                Icon(
                  FLucideIcons.chevronRight,
                  size: 16,
                  color: theme.colors.mutedForeground,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// #147: aksi kecil buka website (url_launcher, browser eksternal).
/// Gagal launch -> toast; tap tidak menjalar ke tap tile (profil).
class _WebsiteAction extends StatelessWidget {
  const _WebsiteAction({required this.url});

  final String url;

  Future<void> _open(BuildContext context) async {
    var ok = false;
    try {
      final uri = Uri.tryParse(url);
      if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
        ok = await launchExternalUrl(uri);
      }
    } catch (_) {
      ok = false;
    }
    if (!ok && context.mounted) {
      showFToast(
        context: context,
        title: Text(AppLocalizations.of(context).aboutOpenWebsiteFailed),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: AppLocalizations.of(context).aboutOpenWebsiteTooltip,
      visualDensity: VisualDensity.compact,
      icon: Icon(
        FLucideIcons.globe,
        size: 16,
        color: context.theme.colors.mutedForeground,
      ),
      onPressed: () => _open(context),
    );
  }
}

/// Skeleton tile list untuk section Sponsor/Tim saat loading. Ukuran
/// meniru [_ContributorTile]/[_SponsorTile]: avatar 40 + 2 baris teks.
class _SectionSkeleton extends StatelessWidget {
  const _SectionSkeleton({required this.tileCount});

  final int tileCount;

  @override
  Widget build(BuildContext context) {
    // Pakai luminance Forui, bukan Theme.of / platformBrightness OS.
    // Skeletonizer 3 default ikut OS; OS dark + app light = bone hitam.
    final theme = context.theme;
    final isDark = theme.colors.background.computeLuminance() < 0.5;
    final muted = theme.colors.muted;
    final brightness = isDark ? Brightness.dark : Brightness.light;
    PaintingEffect shimmerResolver(Brightness _) => ShimmerEffect(
      baseColor: isDark
          ? muted.withValues(alpha: 0.35)
          : const Color(0xFFE7E7EA),
      highlightColor: isDark
          ? muted.withValues(alpha: 0.55)
          : const Color(0xFFF4F4F5),
      duration: const Duration(milliseconds: 1500),
    );

    return SkeletonizerConfig(
      data: SkeletonizerConfigData(
        brightness: brightness,
        effectResolver: shimmerResolver,
      ),
      child: Skeletonizer(
        enabled: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Bone(width: 96, height: 16),
            const Gap(4),
            for (var i = 0; i < tileCount; i++) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Bone.circle(size: 40),
                    const Gap(10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Bone(width: 140, height: 14),
                          Gap(4),
                          Bone(width: 220, height: 12),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Band gradasi semi-transparan di dasar hero (sama pola komunitas).
class _GlassBand extends StatelessWidget {
  const _GlassBand({required this.child});

  final Widget child;

  static const double _bottomRadius = 0;
  // Padding atas tinggi supaya fade 0 ke pekat tidak jadi garis.
  static const EdgeInsets _padding = EdgeInsets.fromLTRB(16, 64, 16, 14);
  static const List<double> _alphas = [0.0, 0.14, 0.42, 0.74, 0.94];
  static const List<double> _stops = [0.0, 0.38, 0.62, 0.84, 1.0];

  static Color foregroundOf(BuildContext context) =>
      context.theme.colors.foreground;

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).brightness == Brightness.light
        ? Colors.white
        : Colors.black;
    assert(
      _alphas.length == _stops.length,
      '_GlassBand alpha dan stop harus sama panjang',
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: _stops,
          colors: [for (final a in _alphas) base.withValues(alpha: a)],
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(_bottomRadius),
        ),
      ),
      child: Padding(padding: _padding, child: child),
    );
  }
}

/// Hero cover full-bleed (tinggi = cover ProfileHeroShell).
class _AboutHeroBanner extends StatelessWidget {
  const _AboutHeroBanner({
    required this.asset,
    required this.title,
    required this.subtitle,
  });

  final String asset;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final isLight = Theme.of(context).brightness == Brightness.light;
    final coverHeight = ProfileIdentityHeader.coverHeightOf(
      ProfileHeaderVariant.compact,
      MediaQuery.sizeOf(context).width,
    );

    return SizedBox(
      height: coverHeight,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(asset, fit: BoxFit.cover),
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.45, 1.0],
                  colors: isLight
                      ? [
                          Colors.white.withValues(alpha: 0.5),
                          Colors.white.withValues(alpha: 0.08),
                          Colors.white.withValues(alpha: 0),
                        ]
                      : const [
                          Color(0x40000000),
                          Color(0x14000000),
                          Color(0x00000000),
                        ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _GlassBand(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: theme.typography.body.lg.copyWith(
                      fontWeight: FontWeight.w700,
                      color: _GlassBand.foregroundOf(context),
                      height: 1.2,
                    ),
                  ),
                  const Gap(4),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.typography.body.xs.copyWith(
                      color: _GlassBand.foregroundOf(context)
                          .withValues(alpha: 0.95),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AboutBlock extends StatelessWidget {
  const _AboutBlock({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.typography.body.sm.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colors.foreground,
          ),
        ),
        const Gap(4),
        Text(
          body,
          style: theme.typography.body.sm.copyWith(
            color: theme.colors.mutedForeground,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class _AboutLinkBlock extends StatelessWidget {
  const _AboutLinkBlock({
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.onPress,
    this.icon = FLucideIcons.externalLink,
  });

  final String title;
  final String body;
  final String actionLabel;
  final VoidCallback onPress;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.typography.body.sm.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colors.foreground,
          ),
        ),
        const Gap(4),
        Text(
          body,
          style: theme.typography.body.sm.copyWith(
            color: theme.colors.mutedForeground,
            height: 1.4,
          ),
        ),
        const Gap(8),
        FButton(
          variant: FButtonVariant.outline,
          onPress: onPress,
          prefix: Icon(icon, size: 14),
          child: Text(actionLabel),
        ),
      ],
    );
  }
}
