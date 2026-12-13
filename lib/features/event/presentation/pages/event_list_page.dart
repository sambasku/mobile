import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/utils/display_image_url.dart';
import '../../../../core/utils/format_datetime.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/cached_network_image_with_fallback.dart';
import '../../../../shared/widgets/cover_hero.dart';
import '../../../../shared/widgets/exclude_semantics_on_exit.dart';
import '../../../../shared/widgets/profile_hero_shell.dart';
import '../../../../shared/widgets/profile_identity_header.dart';
import '../../../user_profile/presentation/widgets/profile_activity_section.dart'
    show OverlapAboveBox, ProfileBarClearanceHeader;
import '../../domain/entities/event.dart';
import '../../domain/event_calendar.dart';
import '../../event_router.dart';
import '../providers/event_browse_providers.dart';
import '../providers/event_calendar_providers.dart';
import '../providers/event_providers.dart';
import '../widgets/event_day_sheet.dart';

/// Grid 3 kolom, selaras grid wisata/kuliner (`place_list_page.dart`,
/// `cuisine_list_page.dart`): poster kotak 1:1 + nama maks 2 baris. Tanggal
/// tampil sebagai badge pill overlay di atas poster; badge status & jam
/// lengkap ada di halaman detail.
const _eventGridDelegate = SliverGridDelegateWithFixedCrossAxisCount(
  crossAxisCount: 3,
  mainAxisSpacing: 12,
  crossAxisSpacing: 8,
  childAspectRatio: 0.7,
);

/// Daftar acara (festival, pameran, kegiatan) di Sambas.
class EventListPage extends ConsumerStatefulWidget {
  const EventListPage({super.key});

  @override
  ConsumerState<EventListPage> createState() => _EventListPageState();
}

class _EventListPageState extends ConsumerState<EventListPage> {
  String? _categoryId;
  String _query = '';
  Timer? _debounce;
  final _scroll = ScrollController();
  bool _autoloadBusy = false;
  int? _fillToken;

  /// Kalender sembunyi by default - baru diinisialisasi saat dibuka.
  bool _calendarExpanded = false;
  FGridCalendarController? _calendarController;
  EventCalendarMonth? _visibleMonth;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_maybeLoadMore);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.removeListener(_maybeLoadMore);
    _scroll.dispose();
    final cal = _calendarController;
    if (cal != null) {
      cal.removeListener(_onCalendarMonthChanged);
      cal.dispose();
    }
    super.dispose();
  }

  void _onCalendarMonthChanged() {
    final cal = _calendarController;
    if (cal == null) return;
    final month = cal.currentMonth;
    final next = EventCalendarMonth(month.year, month.month);
    if (next == _visibleMonth) return;
    setState(() => _visibleMonth = next);
  }

  void _toggleCalendar() {
    setState(() {
      _calendarExpanded = !_calendarExpanded;
      if (_calendarExpanded && _calendarController == null) {
        final now = DateTime.now();
        _visibleMonth = EventCalendarMonth(now.year, now.month);
        final cal = FGridCalendarController(
          initial: DateTime.utc(now.year, now.month),
        );
        cal.addListener(_onCalendarMonthChanged);
        _calendarController = cal;
      }
    });
  }

  EventBrowseQuery get _browseQuery => EventBrowseQuery(
    categoryId: _categoryId,
    q: _query.trim(),
    notEnded: false,
  );

  void _onSearchChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted || text == _query) return;
      setState(() => _query = text);
      _resetScroll();
    });
  }

  /// Kembalikan daftar ke atas setelah filter/cari berubah. Dijadwalkan
  /// post-frame karena provider baru masih `AsyncLoading`: `CustomScrollView`
  /// belum terpasang, jadi `jumpTo(0)` di frame ini dilewati dan daftar
  /// tetap di posisi lama (terasa "nyangkut" di tengah).
  void _resetScroll() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scroll.hasClients) _scroll.jumpTo(0);
    });
  }

  void _scheduleFillCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _maybeLoadMore();
    });
  }

  /// Halaman pertama yang tidak memenuhi layar tidak memicu scroll, jadi
  /// sisa halaman tidak pernah dimuat. Sama pola dengan daftar wisata.
  Future<void> _maybeLoadMore() async {
    if (_autoloadBusy || !_scroll.hasClients) return;
    final data = ref.read(eventBrowseProvider(_browseQuery)).value;
    if (data == null ||
        !data.hasMore ||
        data.isLoadingMore ||
        data.loadMoreFailed) {
      return;
    }
    if (_scroll.position.maxScrollExtent - _scroll.position.pixels >= 200) {
      return;
    }
    final before = data.items.length;
    _autoloadBusy = true;
    try {
      await ref.read(eventBrowseProvider(_browseQuery).notifier).loadMore();
    } finally {
      _autoloadBusy = false;
      final after = ref.read(eventBrowseProvider(_browseQuery)).value;
      if (mounted && after != null && after.items.length != before) {
        _scheduleFillCheck();
      }
    }
  }

  Future<void> _reload() => ref
      .read(eventBrowseProvider(_browseQuery).notifier)
      .reload(keepItems: true);

  Future<void> _openDaySheet(DateTime day) async {
    final month = _visibleMonth;
    if (month == null) return;
    final monthState = ref.read(eventCalendarMonthProvider(month)).value;
    final events = monthState?.eventsOnDay(day) ?? const <Event>[];
    if (!mounted) return;
    await showEventDaySheet(context, day: day, events: events);
  }

  @override
  Widget build(BuildContext context) {
    final browseQuery = _browseQuery;
    final browseAsync = ref.watch(eventBrowseProvider(browseQuery));
    final categories = ref.watch(eventCategoriesProvider).value ?? const [];
    final visibleMonth = _visibleMonth;
    final calendarAsync = _calendarExpanded && visibleMonth != null
        ? ref.watch(eventCalendarMonthProvider(visibleMonth))
        : null;
    final dateKeys = calendarAsync?.value?.dateKeys ?? const <String>{};
    final l10n = AppLocalizations.of(context);
    final calendarController = _calendarController;

    final barOffset =
        MediaQuery.paddingOf(context).top + ProfileHeroShell.barHeight;

    return ExcludeSemanticsOnExit(
      child: FScaffold(
        childPad: false,
        child: ProfileHeroShell(
          showBack: true,
          onBack: () =>
              context.canPop() ? context.pop() : context.go('/explore'),
          backLabel: l10n.commonBack,
          coverHeight: ProfileIdentityHeader.coverHeightOf(
            ProfileHeaderVariant.compact,
            MediaQuery.sizeOf(context).width,
          ),
          title: l10n.eventListTitle,
          actions: [
            ProfileHeroAction(
              icon: FLucideIcons.clipboardList,
              tooltip: l10n.eventProposalsTitle,
              onPress: () => context.push(EventRouter.proposals.path),
            ),
            ProfileHeroAction(
              icon: FLucideIcons.plus,
              tooltip: l10n.eventContributeTitle,
              onPress: () => context.push(EventRouter.contribute.path),
            ),
          ],
          compactActions: true,
          scrollView: RefreshIndicator(
            onRefresh: _reload,
            child: CustomScrollView(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                // Clearance pinned: hero overlap ke sini (pola komunitas).
                SliverPersistentHeader(
                  pinned: true,
                  delegate: ProfileBarClearanceHeader(height: barOffset),
                ),
                SliverToBoxAdapter(
                  child: OverlapAboveBox(
                    overlap: barOffset,
                    child: CoverHero(
                      asset: 'assets/images/event/hero.webp',
                      title: l10n.eventListTitle,
                      subtitle: l10n.eventListSubtitle,
                      semanticLabel: l10n.eventHeroSemantics,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        FButton(
                          variant: FButtonVariant.outline,
                          onPress: _toggleCalendar,
                          prefix: Icon(
                            _calendarExpanded
                                ? FLucideIcons.chevronUp
                                : FLucideIcons.calendarDays,
                          ),
                          child: Text(
                            _calendarExpanded
                                ? l10n.eventCalendarHide
                                : l10n.eventCalendarShow,
                          ),
                        ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeInOut,
                          alignment: Alignment.topCenter,
                          child:
                              _calendarExpanded && calendarController != null
                              ? Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: _EventMonthCalendar(
                                    controller: calendarController,
                                    dateKeys: dateKeys,
                                    hasEventsLabel: l10n
                                        .eventCalendarDayHasEventsSemantics,
                                    onDayPress: _openDaySheet,
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                ),
                // Search + chip pinned di bawah bar melayang.
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _SearchChipsHeader(
                    searchField: _buildSearchField(l10n),
                    chips: categories.isEmpty
                        ? null
                        : _CategoryBar(
                            categories: categories,
                            selectedId: _categoryId,
                            onSelect: (id) {
                              if (id == _categoryId) return;
                              setState(() => _categoryId = id);
                              _resetScroll();
                            },
                          ),
                  ),
                ),
                ...browseAsync.when(
                  loading: () => [
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: _SkeletonGrid(),
                      ),
                    ),
                  ],
                  error: (_, _) => [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _ErrorBody(onRetry: _reload),
                    ),
                  ],
                  data: (page) {
                    if (page.items.isEmpty) {
                      return [
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: _EmptyBody(
                            hasQuery: _query.trim().isNotEmpty,
                          ),
                        ),
                      ];
                    }
                    final fillToken = Object.hash(
                      browseQuery,
                      page.items.length,
                      page.hasMore,
                    );
                    if (page.hasMore && fillToken != _fillToken) {
                      _fillToken = fillToken;
                      _scheduleFillCheck();
                    }
                    return [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        sliver: SliverGrid(
                          gridDelegate: _eventGridDelegate,
                          delegate: SliverChildBuilderDelegate(
                            (context, i) =>
                                _EventGridTile(event: page.items[i]),
                            childCount: page.items.length,
                          ),
                        ),
                      ),
                      if (page.isLoadingMore)
                        const SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(child: FCircularProgress()),
                          ),
                        ),
                      if (page.loadMoreFailed)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Center(
                              child: FButton(
                                variant: FButtonVariant.outline,
                                onPress: () => ref
                                    .read(
                                      eventBrowseProvider(
                                        browseQuery,
                                      ).notifier,
                                    )
                                    .loadMore(),
                                child: Text(l10n.commonRetry),
                              ),
                            ),
                          ),
                        ),
                    ];
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchField(AppLocalizations l10n) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
    child: FTextField(
      control: FTextFieldControl.managed(
        onChange: (value) => _onSearchChanged(value.text),
      ),
      hint: l10n.eventListSearchHint,
      textInputAction: TextInputAction.search,
      clearable: (value) => value.text.isNotEmpty,
      prefixBuilder: (context, style, variants) => FTextField.prefixIconBuilder(
        context,
        style,
        variants,
        const Icon(FLucideIcons.search),
      ),
    ),
  );
}

/// Delegate pinned: search (+ chip kategori) menempel di bawah bar melayang.
class _SearchChipsHeader extends SliverPersistentHeaderDelegate {
  const _SearchChipsHeader({required this.searchField, this.chips});

  final Widget searchField;
  final Widget? chips;

  static const double _searchOnly = 60;
  static const double _withChips = 100;

  @override
  double get minExtent => chips == null ? _searchOnly : _withChips;

  @override
  double get maxExtent => minExtent;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    final theme = context.theme;
    return ColoredBox(
      color: theme.colors.background,
      child: Column(
        children: [
          searchField,
          if (chips != null) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: chips!,
            ),
          ],
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(_SearchChipsHeader oldDelegate) => true;
}

/// Kalender bulan (Forui PageView) + titik indikator tanggal beracara.
class _EventMonthCalendar extends StatelessWidget {
  const _EventMonthCalendar({
    required this.controller,
    required this.dateKeys,
    required this.hasEventsLabel,
    required this.onDayPress,
  });

  final FGridCalendarController controller;
  final Set<String> dateKeys;
  final String hasEventsLabel;
  final FutureOr<void> Function(DateTime) onDayPress;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: FCalendar.grid(
        selectionControl: FDateSelectionControl.managedSingle(
          toggleable: false,
        ),
        control: FGridCalendarControl(controller: controller),
        onDayPress: onDayPress,
        dayBuilder: (context, styles, localizations, date, variants) {
          final base = FCalendar.defaultDayBuilder(
            context,
            styles,
            localizations,
            date,
            variants,
          );
          final hasEvents = dateKeys.contains(eventCalendarCellDateKey(date));
          if (!hasEvents) return base;
          final primary = context.theme.colors.primary;
          return Semantics(
            label: hasEventsLabel,
            child: Stack(
              alignment: Alignment.center,
              children: [
                base,
                Positioned(
                  bottom: 3,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: primary,
                      shape: BoxShape.circle,
                    ),
                    child: const SizedBox(width: 5, height: 5),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Chip kategori horizontal. "Semua" = tanpa filter.
class _CategoryBar extends StatelessWidget {
  const _CategoryBar({
    required this.categories,
    required this.selectedId,
    required this.onSelect,
  });

  final List<EventCategoryRef> categories;
  final String? selectedId;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          GestureDetector(
            onTap: () => onSelect(null),
            child: FBadge(
              variant: selectedId == null
                  ? FBadgeVariant.primary
                  : FBadgeVariant.secondary,
              child: Text(AppLocalizations.of(context).eventListAll),
            ),
          ),
          for (final category in categories) ...[
            const Gap(6),
            GestureDetector(
              onTap: () => onSelect(category.id),
              child: FBadge(
                variant: selectedId == category.id
                    ? FBadgeVariant.primary
                    : FBadgeVariant.secondary,
                child: Text(category.name),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Subtitle kartu grid: tanggal mulai singkat, mis. `17 Nov`. Jam dan status
/// lengkap ada di halaman detail.
String _gridSchedule(Event event) {
  final start = event.startsAt;
  if (start == null) return '';
  return formatDateShort(start);
}

/// Kartu acara di grid 3 kolom, bentuk sama dengan kartu wisata/kuliner:
/// poster kotak 1:1 + nama maks 2 baris. Tanggal mulai jadi badge pill
/// overlay di pojok poster - badge status & jam sengaja tidak ditampilkan
/// (sel kecil); info lengkap ada di halaman detail.
class _EventGridTile extends StatelessWidget {
  const _EventGridTile({required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final poster = event.posterUrls.isEmpty ? null : event.posterUrls.first;
    final titleStyle = theme.typography.body.xs.copyWith(
      fontWeight: FontWeight.w600,
      height: 1.25,
    );
    // fontSize fallback 14 = nilai xs Forui touch mode (lihat typography.dart);
    // fallback 12 lama bikin SizedBox lebih pendek dari teks aslinya.
    final titleHeight = (titleStyle.fontSize ?? 14) * 1.25 * 2;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () => context.push(EventRouter.detailPath(event.slug)),
        borderRadius: BorderRadius.circular(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: poster == null || poster.isEmpty
                        ? ColoredBox(
                            color: theme.colors.muted,
                            child: Icon(
                              FLucideIcons.calendarDays,
                              size: 28,
                              color: theme.colors.mutedForeground,
                            ),
                          )
                        : CachedNetworkImageWithFallback(
                            imageUrl:
                                displayImageUrl(poster, width: 480) ?? poster,
                            fallbackUrl: poster,
                            fit: BoxFit.cover,
                          ),
                  ),
                  Positioned(
                    left: 4,
                    bottom: 4,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: theme.colors.background.withValues(alpha: 0.88),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        child: Text(
                          _gridSchedule(event),
                          maxLines: 1,
                          style: theme.typography.body.xs.copyWith(
                            color: theme.colors.foreground,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Gap(6),
            SizedBox(
              height: titleHeight,
              child: Text(
                event.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: titleStyle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Skeleton grid saat loading - bentuknya sama dengan kartu asli supaya
/// transisi loading -> konten tidak "loncat".
class _SkeletonGrid extends StatelessWidget {
  const _SkeletonGrid();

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
      child: GridView.builder(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: _eventGridDelegate,
        itemCount: 9,
        itemBuilder: (_, _) => const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Bone(
                width: double.infinity,
                height: double.infinity,
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
            ),
            Gap(6),
            Bone(width: double.infinity, height: 12),
            Gap(4),
            Bone(width: 72, height: 12),
          ],
        ),
      ),
    );
  }
}

class _EmptyBody extends StatelessWidget {
  const _EmptyBody({required this.hasQuery});

  final bool hasQuery;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            FLucideIcons.calendarDays,
            size: 40,
            color: theme.colors.mutedForeground,
          ),
          const Gap(10),
          Text(
            hasQuery ? l10n.eventListEmptyQuery : l10n.eventListEmptyNoQuery,
            textAlign: TextAlign.center,
            style: theme.typography.body.md.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const Gap(4),
          Text(
            hasQuery
                ? l10n.eventListEmptyTryOther
                : l10n.eventListEmptyProposePrompt,
            textAlign: TextAlign.center,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
          const Gap(16),
          FButton(
            variant: FButtonVariant.outline,
            onPress: () => context.push(EventRouter.contribute.path),
            child: Text(l10n.eventListProposeAction),
          ),
        ],
      ),
    );
  }
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FAlert(
            title: Text(l10n.eventDetailLoadFailed),
            subtitle: Text(l10n.eventListLoadFailedSub),
          ),
          const Gap(16),
          FButton(onPress: onRetry, child: Text(l10n.commonRetry)),
        ],
      ),
    );
  }
}
