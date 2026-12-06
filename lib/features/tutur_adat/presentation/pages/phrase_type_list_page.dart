import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/exclude_semantics_on_exit.dart';
import '../../../../shared/widgets/public_browse_list_divider.dart';
import '../../../dictionary/dictionary_router.dart';
import '../../../dictionary/domain/entities/word_summary.dart';
import '../../tutur_adat_router.dart';
import '../providers/phrase_list_providers.dart';
import '../utils/tutur_adat_auth.dart';

class PhraseTypeListPage extends ConsumerStatefulWidget {
  const PhraseTypeListPage({super.key, required this.wordType});

  final String wordType;

  @override
  ConsumerState<PhraseTypeListPage> createState() => _PhraseTypeListPageState();
}

class _PhraseTypeListPageState extends ConsumerState<PhraseTypeListPage> {
  String _query = '';
  final _scroll = ScrollController();
  Timer? _debounce;
  bool _autoloadBusy = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  PhraseListQuery get _queryKey =>
      PhraseListQuery(wordType: widget.wordType, q: _query.trim());

  String _title(AppLocalizations l10n) => switch (widget.wordType) {
        TuturAdatRouter.phraseIdiom => l10n.wordTypeIdiom,
        _ => l10n.wordTypePeribahasa,
      };

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      setState(() => _query = value);
      if (_scroll.hasClients) _scroll.jumpTo(0);
    });
  }

  void _onScroll() {
    if (_autoloadBusy || !_scroll.hasClients) return;
    final state = ref.read(phraseListProvider(_queryKey)).value;
    if (state == null ||
        !state.hasMore ||
        state.isLoadingMore ||
        state.nextCursor == null) {
      return;
    }
    if (_scroll.position.maxScrollExtent - _scroll.position.pixels < 200) {
      _autoloadBusy = true;
      ref
          .read(phraseListProvider(_queryKey).notifier)
          .loadMore()
          .whenComplete(() => _autoloadBusy = false);
    }
  }

  Future<void> _reload() =>
      ref.read(phraseListProvider(_queryKey).notifier).reload(keepItems: true);

  Future<void> _openContribute() async {
    final l10n = AppLocalizations.of(context);
    final ok = await ensureTuturAdatAuth(
      context,
      ref,
      body: l10n.tuturAdatPhraseLoginContributeBody,
    );
    if (!ok || !mounted) return;
    context.push(TuturAdatRouter.phraseContributePath(widget.wordType));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final listAsync = ref.watch(phraseListProvider(_queryKey));
    final title = _title(l10n);

    return ExcludeSemanticsOnExit(
      child: FScaffold(
        childPad: true,
        header: FHeader.nested(
          title: Text(title),
          prefixes: [
            FHeaderAction.back(
              onPress: () => context.canPop()
                  ? context.pop()
                  : context.go(TuturAdatRouter.list.path),
            ),
          ],
          suffixes: [
            FHeaderAction(
              icon: const Icon(FLucideIcons.plus),
              onPress: _openContribute,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FTextField(
              control: FTextFieldControl.managed(
                onChange: (value) => _onSearchChanged(value.text),
              ),
              hint: l10n.tuturAdatPhraseSearchPlaceholder(title),
              textInputAction: TextInputAction.search,
              clearable: (value) => value.text.isNotEmpty,
              prefixBuilder: (context, style, variants) =>
                  FTextField.prefixIconBuilder(
                    context,
                    style,
                    variants,
                    const Icon(FLucideIcons.search),
                  ),
            ),
            const Gap(8),
            Expanded(
              child: listAsync.when(
                loading: () => const _SkeletonList(),
                error: (_, _) => _ErrorBody(
                  msg: l10n.tuturAdatPhraseLoadFailed,
                  retryLabel: l10n.tuturAdatRetry,
                  onRetry: _reload,
                ),
                data: (state) {
                  if (state.items.isEmpty) {
                    return _EmptyBody(
                      title: l10n.tuturAdatPhraseEmptyTitle(title),
                      body: l10n.tuturAdatPhraseEmptyBody(title),
                      onRefresh: _reload,
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: _reload,
                    child: ListView.separated(
                      controller: _scroll,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.paddingOf(context).bottom,
                      ),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      itemCount:
                          state.items.length + (state.isLoadingMore ? 1 : 0),
                      separatorBuilder: (context, _) =>
                          const PublicBrowseListDivider(),
                      itemBuilder: (context, i) {
                        if (i >= state.items.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(
                              child: FCircularProgress(size: .sm),
                            ),
                          );
                        }
                        return _PhraseTile(item: state.items[i]);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _kPhraseLeadingSize = 40.0;

class _PhraseTile extends StatelessWidget {
  const _PhraseTile({required this.item});

  final WordSummary item;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final sense = item.sense?.trim() ?? '';
    final leadingIcon = item.wordType == TuturAdatRouter.phraseIdiom
        ? FLucideIcons.messageCircle
        : FLucideIcons.quote;
    return FTappable(
      onPress: () => context.push(wordDetailPath(item.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: _kPhraseLeadingSize,
              height: _kPhraseLeadingSize,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colors.secondary,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: theme.colors.border),
                ),
                child: Center(
                  child: Icon(
                    leadingIcon,
                    size: 18,
                    color: theme.colors.foreground,
                  ),
                ),
              ),
            ),
            const Gap(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.lemma,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.typography.body.md.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (sense.isNotEmpty) ...[
                    const Gap(4),
                    Text(
                      sense,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typography.body.sm.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Gap(8),
            Icon(
              FLucideIcons.chevronRight,
              size: 18,
              color: theme.colors.mutedForeground,
            ),
          ],
        ),
      ),
    );
  }
}

class _SkeletonList extends StatelessWidget {
  const _SkeletonList();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = context.theme.colors.muted;
    return Skeletonizer(
      enabled: true,
      effect: ShimmerEffect(
        baseColor: isDark
            ? muted.withValues(alpha: 0.35)
            : const Color(0xFFE7E7EA),
        highlightColor: isDark
            ? muted.withValues(alpha: 0.55)
            : const Color(0xFFF4F4F5),
        duration: const Duration(milliseconds: 1500),
      ),
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.only(
          bottom: MediaQuery.paddingOf(context).bottom,
        ),
        itemCount: 8,
        separatorBuilder: (context, _) => const PublicBrowseListDivider(),
        itemBuilder: (_, _) => const Padding(
          padding: EdgeInsets.symmetric(vertical: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Bone(width: 220, height: 14),
              Gap(6),
              Bone(width: 140, height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyBody extends StatelessWidget {
  const _EmptyBody({
    required this.title,
    required this.body,
    required this.onRefresh,
  });

  final String title;
  final String body;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(
          bottom: MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          const Gap(48),
          Center(
            child: Icon(
              FLucideIcons.quote,
              size: 40,
              color: theme.colors.mutedForeground,
            ),
          ),
          const Gap(10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.typography.body.md.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const Gap(4),
          Text(
            body,
            textAlign: TextAlign.center,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({
    required this.msg,
    required this.retryLabel,
    required this.onRetry,
  });

  final String msg;
  final String retryLabel;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FAlert(title: Text(msg)),
          const Gap(16),
          FButton(onPress: () => onRetry(), child: Text(retryLabel)),
        ],
      ),
    );
  }
}
