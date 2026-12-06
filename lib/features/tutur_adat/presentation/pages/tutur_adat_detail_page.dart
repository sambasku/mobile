import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/entity_comments/entity_comment.dart';
import '../../../../shared/entity_comments/entity_comments_section.dart';
import '../../../../shared/utils/public_account_name.dart';
import '../../../../shared/widgets/back_to_top_button.dart';
import '../../../../shared/widgets/contributor_appreciation.dart';
import '../../../../shared/widgets/sambasku_markdown.dart';
import '../../domain/tutur_adat.entity.dart';
import '../../tutur_adat_router.dart';
import '../providers/tutur_adat_detail_providers.dart';
import '../utils/tutur_adat_auth.dart';
import '../utils/tutur_adat_back.dart';
import '../widgets/tutur_adat_clap_button.dart';
import '../widgets/tutur_adat_report_sheet.dart';

const _kBackToTopAboveFooter = 72.0;

class TuturAdatDetailPage extends ConsumerStatefulWidget {
  const TuturAdatDetailPage({super.key, required this.slug});
  final String slug;

  @override
  ConsumerState<TuturAdatDetailPage> createState() =>
      _TuturAdatDetailPageState();
}

class _TuturAdatDetailPageState extends ConsumerState<TuturAdatDetailPage> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      if (!mounted) return;
      unawaited(
        AnalyticsService.instance.logTuturAdatOpen(slug: widget.slug),
      );
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _openSuggestEdit(TuturAdatEntry entry) async {
    final l10n = AppLocalizations.of(context);
    final okAuth = await ensureTuturAdatAuth(
      context,
      ref,
      body: l10n.tuturAdatLoginContributeBody,
    );
    if (!okAuth || !mounted) return;
    context.push(TuturAdatRouter.contributeEditPath(entry.slug));
  }

  Future<void> _reportEntry(TuturAdatEntry entry) async {
    await reportTuturAdatFromUi(
      context,
      ref,
      targetType: 'entry',
      targetId: entry.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final entryAsync = ref.watch(tuturAdatEntryProvider(widget.slug));
    final entry = switch (entryAsync) {
      AsyncData(:final value) => value,
      _ => null,
    };

    if (entry == null) {
      return FScaffold(
        header: FHeader.nested(
          title: Text(l10n.tuturAdatDetailTitle),
          prefixes: [
            FHeaderAction.back(
              onPress: () => tuturAdatPopOrGoExplore(context),
            ),
          ],
        ),
        child: Center(
          child: entryAsync.isLoading
              ? const FCircularProgress()
              : Text(l10n.tuturAdatLoadFailed),
        ),
      );
    }

    return FScaffold(
      childPad: false,
      header: FHeader.nested(
        title: Text(entry.title),
        prefixes: [
          FHeaderAction.back(
            onPress: () => tuturAdatPopOrGoExplore(context),
          ),
        ],
        suffixes: [
          FHeaderAction(
            icon: const Icon(FLucideIcons.flag),
            onPress: () => unawaited(_reportEntry(entry)),
          ),
        ],
      ),
      footer: EntityCommentEntryBar(
        target: EntityCommentTarget.tuturAdat,
        entityId: entry.id,
      ),
      child: ScrollWithBackToTop(
        controller: _scroll,
        bottom: _kBackToTopAboveFooter,
        child: ListView(
          controller: _scroll,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
          children: [
            _EntryTopMeta(entry: entry, l10n: l10n),
            Text(
              entry.title,
              style: theme.typography.display.lg.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const Gap(16),
            FTileGroup(
              label: Text(l10n.tuturAdatDetailActions),
              children: [
                FTile(
                  prefix: const Icon(FLucideIcons.pencil, size: 18),
                  title: Text(l10n.tuturAdatProposeEdit),
                  suffix: const Icon(FLucideIcons.chevronRight, size: 16),
                  onPress: () => unawaited(_openSuggestEdit(entry)),
                ),
              ],
            ),
            const Gap(16),
            SambaskuMarkdown(
              data: entry.bodyMd.isEmpty
                  ? '_${l10n.tuturAdatBodyEmpty}_'
                  : entry.bodyMd,
            ),
            const Gap(16),
            TuturAdatClapButton(
              entryId: entry.id,
              initialTotal: entry.clapTotal,
              initialMine: entry.myClapCount,
            ),
          ],
        ),
      ),
    );
  }
}

class _EntryTopMeta extends StatelessWidget {
  const _EntryTopMeta({required this.entry, required this.l10n});

  final TuturAdatEntry entry;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final tags = [
      for (final t in entry.tags)
        if (t.trim().isNotEmpty) t.trim(),
    ];
    final categoryName = entry.category?.name.trim() ?? '';
    final showBadges = categoryName.isNotEmpty || tags.isNotEmpty;
    final author = entry.author;
    final showContributor =
        author != null && isLinkablePublicUsername(author.username);

    if (!showContributor && !showBadges) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showContributor)
          ContributorAppreciationSection(
            label: l10n.usahaContributorProposedBy,
            contributors: [
              ContributorCredit(
                username: author.username!,
                displayName: author.displayName ?? '',
              ),
            ],
          ),
        if (showBadges) ...[
          if (showContributor) const Gap(10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (categoryName.isNotEmpty)
                FBadge(
                  variant: FBadgeVariant.secondary,
                  child: Text(categoryName),
                ),
              for (final tag in tags)
                FBadge(
                  variant: FBadgeVariant.outline,
                  child: Text(tag),
                ),
            ],
          ),
        ],
        const Gap(16),
      ],
    );
  }
}
