import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/utils/format_number.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/theme/f_colors_x.dart';
import '../../../../core/widgets/busy_aware_icon.dart';
import '../../../../core/widgets/scroll_hint.dart';
import '../../../../core/widgets/shell_orientation.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../domain/failures/vote_failure.dart';
import '../../../dictionary/dictionary_router.dart';
import '../../../dictionary/presentation/providers/audio_player_controller.dart';
import '../../../dictionary/presentation/providers/pronunciation_providers.dart';
import '../../../dictionary/presentation/providers/word_detail_providers.dart';
import '../../domain/entities/vote_deck_item.dart';
import '../providers/vote_deck_providers.dart';
import '../providers/vote_submit_queue.dart';
import '../utils/refresh_vote_deck.dart';
import 'vote_deck_class_shortcut.dart';
import 'vote_deck_pronunciation.dart';
import 'vote_deck_swipe_card.dart';
import 'vote_deck_word_card.dart';
import '../../../../l10n/app_localizations.dart';

/// Aksi yang sedang diproses di deck vote (spinner hanya di rewind).
enum VotePendingAction { rewind }

/// #109: detail pesan error deck - VoteFailure pakai message asli
/// (errorCode menyusul), exception lain teks generik (bukan toString()
/// yang bocor nama class ter-obfuscate).
String _deckErrorDetail(Object error) => switch (error) {
  VoteFailure(:final message, :final errorCode) =>
    errorCode != null ? '$message ($errorCode)' : message,
  _ => '',
};

/// Section deck nilai kata di tab Kontribusi.
///
/// Loading / ganti kartu / action bar mengikuti pola sesi tinjau
/// (`ReviewSessionPage`): skeleton kerangka kartu, AnimatedSwitcher,
/// footer ikon downvote · lewati · upvote · rewind.
class VoteDeckSection extends ConsumerStatefulWidget {
  const VoteDeckSection({super.key});

  @override
  ConsumerState<VoteDeckSection> createState() => _VoteDeckSectionState();
}

class _VoteDeckSectionState extends ConsumerState<VoteDeckSection> {
  VotePendingAction? _pendingAction;
  bool _loggedView = false;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authStatusProvider);
    final deck = ref.watch(voteDeckControllerProvider).value;
    final remaining = deck == null || deck.items.isEmpty
        ? null
        : l10n.voteDeckRemainingInline(
            formatRibuan(deck.items.length),
            deck.hasMore ? '+' : '',
          );

    // Landscape: tinggi sempit, header dibuang total supaya kartu lebih
    // tinggi; sisa kartu pindah ke atas kolom tombol aksi (dua baris).
    final landscape = isLandscapeOf(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!landscape) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.voteDeckHelper,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.typography.body.sm.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colors.mutedForeground,
                  ),
                ),
              ),
              if (remaining != null) ...[
                const Gap(8),
                Text(
                  remaining,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.typography.body.xs.copyWith(
                    color: theme.colors.mutedForeground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
          const Gap(8),
        ],
        Expanded(
          child: auth.when(
            loading: () => const _VoteDeckCardPlaceholder(),
            error: (_, _) => const _GuestDeck(),
            data: (status) => status.isAuth
                ? _AuthDeck(
                    pendingAction: _pendingAction,
                    onPendingAction: (action) =>
                        setState(() => _pendingAction = action),
                    onDeckVisible: () {
                      if (_loggedView) return;
                      _loggedView = true;
                      AnalyticsService.instance.log(
                        AnalyticsEvents.voteDeckView,
                      );
                    },
                  )
                : const _GuestDeck(),
          ),
        ),
      ],
    );
  }
}

class _GuestDeck extends ConsumerWidget {
  const _GuestDeck();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final samples = ref.watch(voteDeckGuestSamplesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: samples.when(
            loading: () => const _VoteDeckCardPlaceholder(),
            error: (_, _) => const _VoteDeckCardPlaceholder(),
            data: (items) {
              if (items.isEmpty) {
                return const _VoteDeckCardPlaceholder(enabled: false);
              }
              final w = items.first;
              return _CardShell(
                child: VoteDeckMeaningFace(
                  lemma: w.lemma,
                  sense: w.sense,
                  wordTypeLabel: w.wordTypeLabel,
                  onLockedTap: () => context.push('/login'),
                ),
              );
            },
          ),
        ),
        const Gap(12),
        FAlert(
          title: Text(l10n.voteDeckLoginPrompt),
          icon: const Icon(FLucideIcons.logIn),
        ),
        const Gap(8),
        FButton(
          onPress: () => context.push('/login'),
          child: Text(l10n.voteDeckLoginCta),
        ),
        const Gap(12),
      ],
    );
  }
}

class _AuthDeck extends ConsumerStatefulWidget {
  const _AuthDeck({
    required this.pendingAction,
    required this.onPendingAction,
    required this.onDeckVisible,
  });

  final VotePendingAction? pendingAction;
  final ValueChanged<VotePendingAction?> onPendingAction;
  final VoidCallback onDeckVisible;

  @override
  ConsumerState<_AuthDeck> createState() => _AuthDeckState();
}

class _AuthDeckState extends ConsumerState<_AuthDeck> {
  bool get _rewinding => widget.pendingAction == VotePendingAction.rewind;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onDeckVisible();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(voteDeckControllerProvider);

    ref.listen(voteSubmitQueueProvider, (prev, next) {
      if (next.errorSeq == 0) return;
      if (prev != null && prev.errorSeq == next.errorSeq) return;
      final failed = next.failedItem;
      if (failed != null) {
        ref.read(voteDeckControllerProvider.notifier).reinsertFront(failed);
      }
      if (!context.mounted) return;
      final message = next.errorMessage ?? l10n.voteDeckSubmitFailed;
      showFToast(context: context, title: Text(message));
    });

    return async.when(
      // Kerangka kartu (bukan spinner) - sama pola sesi tinjau.
      loading: () => const _VoteDeckCardPlaceholder(),
      error: (error, _) {
        // #127 self-healing: 401/UNAUTHORIZED = sesi berakhir, bukan error
        // jaringan. Jangan tawarkan refresh (dead-end) - arahkan login ulang.
        final detail = _deckErrorDetail(error);
        final sessionEnded =
            detail.contains('UNAUTHORIZED') ||
            detail.contains('Token tidak disertakan');
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FAlert(
              variant: sessionEnded
                  ? FAlertVariant.primary
                  : FAlertVariant.destructive,
              title: Text(
                sessionEnded
                    ? l10n.voteDeckSessionEnded
                    : l10n.voteDeckLoadFailed,
              ),
              icon: Icon(
                sessionEnded ? FLucideIcons.logIn : FLucideIcons.circleAlert,
              ),
            ),
            // #109: pesan failure backend, atau teks generik utk exception
            // tak dikenal - jangan toString() mentah (bocor nama class
            // ter-obfuscate seperti "Instance of 'tTb'").
            if (detail.isNotEmpty && !sessionEnded) ...[
              const Gap(6),
              Text(
                detail,
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
            ],
          ],
        );
      },
      data: (state) {
        if (state.items.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                Icon(
                  FLucideIcons.circleCheck,
                  size: 36,
                  color: theme.colors.mutedForeground,
                ),
                const Gap(10),
                Text(
                  l10n.voteDeckEmpty,
                  style: theme.typography.body.sm.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (state.canRewind) ...[
                  const Gap(16),
                  _VoteDeckActionBar(
                    pendingAction: widget.pendingAction,
                    canRewind: true,
                    onRefresh: () => refreshVoteDeck(ref),
                    onDisagree: null,
                    onSkip: null,
                    onAgree: null,
                    onRewind: () => _rewind(context, ref),
                  ),
                ],
              ],
            ),
          );
        }

        final item = state.items.first;
        if (state.items.length > 1) _prefetchDetail(state.items[1].wordId);
        final uploadUnavailable = ref.watch(
          pronunciationUploadUnavailableProvider(item.wordId),
        );
        final needWritten =
            (item.pronunciationValue == null ||
            item.pronunciationValue!.trim().isEmpty);
        final needAudio = !item.hasAudio && !uploadUnavailable;

        final landscape = isLandscapeOf(context);
        final card = AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          // expand: Stack AnimatedSwitcher memberi constraint longgar.
          child: SizedBox.expand(
            key: ValueKey('card-${item.id}'),
            child: VoteDeckSwipeCard(
              itemKey: item.id,
              enabled: !_rewinding,
              onSwiped: (dir) =>
                  _cast(context, ref, item: item, direction: dir),
              child: VoteDeckWordCard(
                item: item,
                onOpenDetail: _rewinding
                    ? null
                    : () => _openDetail(context, item),
                onWordClassTap: _rewinding
                    ? null
                    : () => pickAndSubmitVoteDeckWordClass(
                        context: context,
                        ref: ref,
                        item: item,
                      ),
                onAddWrittenPronunciation: _rewinding || !needWritten
                    ? null
                    : () => openVoteDeckWrittenPronunciation(
                        context: context,
                        ref: ref,
                        item: item,
                      ),
                onRecordPronunciation: _rewinding || !needAudio
                    ? null
                    : () => openVoteDeckRecordPronunciation(
                        context: context,
                        ref: ref,
                        item: item,
                      ),
              ),
            ),
          ),
        );
        final bar = _VoteDeckActionBar(
          vertical: landscape,
          remainingLabel: l10n.voteDeckRemaining(
            formatRibuan(state.items.length),
            state.hasMore ? '+' : '',
          ),
          pendingAction: widget.pendingAction,
          canRewind: state.canRewind,
          onRefresh: () => refreshVoteDeck(ref),
          onDisagree: _rewinding
              ? null
              : () => _castBar(
                  context,
                  ref,
                  item: item,
                  direction: VoteDeckSwipeDirection.disagree,
                ),
          onSkip: _rewinding
              ? null
              : () => _castBar(
                  context,
                  ref,
                  item: item,
                  direction: VoteDeckSwipeDirection.skip,
                ),
          onAgree: _rewinding
              ? null
              : () => _castBar(
                  context,
                  ref,
                  item: item,
                  direction: VoteDeckSwipeDirection.agree,
                ),
          onRewind: () => _rewind(context, ref),
          // Kartu tidak digeser: deck keepAlive, kembali ke kata yang
          // sama. Refresh setelah form tertutup supaya chip/field tidak
          // basi bila usulan di-self-apply (#159), pin meaning aktif
          // ke depan supaya tidak loncat (#263).
          onFix: () async {
            await context.push(
              Uri(
                path: '/suggest-edit/${item.wordId}',
                queryParameters: {'meaning': item.id},
              ).toString(),
            );
            if (context.mounted) {
              await ref
                  .read(voteDeckControllerProvider.notifier)
                  .refreshKeepingFront(item.id);
            }
          },
        );
        // Landscape: tombol aksi pindah ke kolom di sisi kanan layar, kartu
        // mengisi sisa lebar. Garis pembatas menembus sampai tepi layar.
        if (landscape) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: card,
                ),
              ),
              FullHeightSideLine(
                color: theme.colors.border,
                onRight: false,
                child: bar,
              ),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: card),
            const Gap(8),
            bar,
          ],
        );
      },
    );
  }

  // ponytail: wordDetailProvider keepAlive, jadi cache tumbuh satu entri per
  // kata yang dinilai selama sesi. Kalau memori jadi masalah, pakai varian
  // autoDispose khusus deck.
  void _prefetchDetail(String wordId) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(wordDetailProvider(wordId).future).ignore();
    });
  }

  /// Detail kata (komentar, riwayat, …). Vote di detail = kartu dianggap
  /// sudah dinilai; logikanya di controller karena widget ini dispose
  /// selama route root terbuka.
  Future<void> _openDetail(BuildContext context, VoteDeckItem item) async {
    ref.read(wordDetailAudioPlayerProvider(item.wordId).notifier).stop();
    final deck = ref.read(voteDeckControllerProvider.notifier);
    final dropped = await deck.openDetail(
      item,
      () => context.push(
        DictionaryRouter.detail.path.replaceFirst(':id', item.wordId),
      ),
    );
    // Context widget ini mungkin sudah dispose: toast lewat navigator root
    // (di bawah FToaster).
    final root = AppRouter.rootNavigatorKey.currentContext;
    if (!dropped || root == null || !root.mounted) return;
    showFToast(
      context: root,
      title: Text(AppLocalizations.of(context).voteDeckSavedFromDetail),
    );
  }

  /// Tap action bar: getar dulu, lalu jalankan cast yang sama dengan swipe.
  /// Bukan haptic di dalam [_cast]: jalur swipe sudah dapat getar di
  /// [SwipeDecisionCard._commit] - dua-duanya jalan = getar ganda.
  void _castBar(
    BuildContext context,
    WidgetRef ref, {
    required VoteDeckItem item,
    required VoteDeckSwipeDirection direction,
  }) {
    unawaited(HapticFeedback.mediumImpact());
    _cast(context, ref, item: item, direction: direction);
  }

  Future<bool> _cast(
    BuildContext context,
    WidgetRef ref, {
    required VoteDeckItem item,
    required VoteDeckSwipeDirection direction,
  }) async {
    if (_rewinding) return false;
    // AnimatedSwitcher menahan kartu lama ~220ms; audio berhenti saat swipe.
    ref.read(wordDetailAudioPlayerProvider(item.wordId).notifier).stop();

    if (direction == VoteDeckSwipeDirection.skip) {
      ref.read(voteDeckControllerProvider.notifier).skipAndAdvance(item);
      return true;
    }

    final value = direction == VoteDeckSwipeDirection.agree ? 1 : -1;
    ref
        .read(voteDeckControllerProvider.notifier)
        .castOptimistic(item: item, value: value);

    AnalyticsService.instance.log(
      AnalyticsEvents.voteDeckSwipe,
      params: {
        'direction': direction == VoteDeckSwipeDirection.agree
            ? 'right'
            : 'left',
        'meaning_id': item.id,
      },
    );
    return true;
  }

  Future<void> _rewind(BuildContext context, WidgetRef ref) async {
    if (_rewinding) return;
    widget.onPendingAction(VotePendingAction.rewind);
    final failure = await ref
        .read(voteDeckControllerProvider.notifier)
        .rewind();
    if (!context.mounted) {
      widget.onPendingAction(null);
      return;
    }
    widget.onPendingAction(null);
    if (failure != null) {
      showFToast(context: context, title: Text(failure.message));
      return;
    }
    showFToast(
      context: context,
      title: Text(AppLocalizations.of(context).voteDeckRewound),
    );
  }
}

/// Action bar: [Perbaiki] [undo][skip][downvote][upvote] - pola sama dengan
/// action bar sesi tinjau (Koreksi di kiri, vote sejajar di kanan).
class _VoteDeckActionBar extends StatelessWidget {
  const _VoteDeckActionBar({
    required this.pendingAction,
    required this.canRewind,
    required this.onDisagree,
    required this.onSkip,
    required this.onAgree,
    required this.onRewind,
    required this.onRefresh,
    this.onFix,
    this.vertical = false,
    this.remainingLabel,
  });

  /// Landscape saja: teks sisa kartu di atas kolom tombol.
  final String? remainingLabel;

  /// Landscape: kolom ikon di sisi kanan layar (bukan baris di bawah kartu).
  final bool vertical;
  final VotePendingAction? pendingAction;
  final bool canRewind;

  /// Buka form usul perubahan untuk kartu aktif; null = tombol disembunyikan.
  final VoidCallback? onFix;
  final VoidCallback onRefresh;
  final VoidCallback? onDisagree;
  final VoidCallback? onSkip;
  final VoidCallback? onAgree;
  final VoidCallback onRewind;

  bool get _rewinding => pendingAction == VotePendingAction.rewind;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);

    if (vertical) {
      return ColoredBox(
        color: theme.colors.background,
        // Rata kanan + menumpuk ke bawah layar.
        child: Align(
          alignment: Alignment.bottomRight,
          child: ScrollHint(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (remainingLabel != null) ...[
                    SizedBox(
                      width: 40,
                      child: Text(
                        remainingLabel!,
                        textAlign: TextAlign.center,
                        style: theme.typography.body.xs.copyWith(
                          color: theme.colors.mutedForeground,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Gap(12),
                  ],
                  if (onFix != null) ...[
                    FButton.icon(
                      variant: FButtonVariant.outline,
                      size: FButtonSizeVariant.sm,
                      semanticsLabel: l10n.voteFixAction,
                      onPress: _rewinding ? null : onFix,
                      child: const Icon(FLucideIcons.pencil),
                    ),
                    const Gap(8),
                  ],
                  FButton.icon(
                    variant: FButtonVariant.outline,
                    size: FButtonSizeVariant.sm,
                    semanticsLabel: l10n.shellActionRefresh,
                    onPress: _rewinding ? null : onRefresh,
                    child: const Icon(FLucideIcons.refreshCw),
                  ),
                  const Gap(8),
                  FButton.icon(
                    variant: FButtonVariant.outline,
                    size: FButtonSizeVariant.sm,
                    semanticsLabel: _rewinding
                        ? 'Memproses…'
                        : 'Kembali ke kartu sebelumnya',
                    onPress: _rewinding || !canRewind ? null : onRewind,
                    child: BusyAwareIcon(
                      loading: _rewinding,
                      icon: const Icon(FLucideIcons.undo),
                    ),
                  ),
                  const Gap(8),
                  FButton.icon(
                    variant: FButtonVariant.outline,
                    size: FButtonSizeVariant.sm,
                    semanticsLabel: l10n.voteDeckSkip,
                    onPress: _rewinding || onSkip == null ? null : onSkip,
                    child: const Icon(FLucideIcons.skipForward),
                  ),
                  const Gap(12),
                  FButton.icon(
                    variant: FButtonVariant.outline,
                    size: FButtonSizeVariant.sm,
                    semanticsLabel: l10n.voteDeckDisagree,
                    onPress: _rewinding || onDisagree == null
                        ? null
                        : onDisagree,
                    child: Icon(
                      FLucideIcons.arrowBigDown,
                      color: theme.colors.destructive,
                    ),
                  ),
                  const Gap(8),
                  FButton.icon(
                    variant: FButtonVariant.outline,
                    size: FButtonSizeVariant.sm,
                    semanticsLabel: l10n.voteDeckAgree,
                    onPress: _rewinding || onAgree == null ? null : onAgree,
                    child: Icon(
                      FLucideIcons.arrowBigUp,
                      color: theme.colors.success,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.background,
        border: Border(top: BorderSide(color: theme.colors.border)),
      ),
      child: Padding(
        // Horizontal 0: sejajar tepi kartu dan tombol Menu kontribusi.
        padding: const EdgeInsets.fromLTRB(0, 10, 0, 8),
        child: Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  if (onFix != null)
                    Flexible(
                      // Layar sempit (sekitar 320dp): ikon saja, bukan "P...".
                      child: LayoutBuilder(
                        builder: (context, constraints) =>
                            constraints.maxWidth < 100
                            ? Align(
                                alignment: Alignment.centerLeft,
                                child: FButton.icon(
                                  variant: FButtonVariant.outline,
                                  size: FButtonSizeVariant.sm,
                                  semanticsLabel: 'Perbaiki kata ini',
                                  onPress: _rewinding ? null : onFix,
                                  child: const Icon(FLucideIcons.pencil),
                                ),
                              )
                            : FButton(
                                variant: FButtonVariant.outline,
                                size: FButtonSizeVariant.sm,
                                semanticsLabel: 'Perbaiki kata ini',
                                onPress: _rewinding ? null : onFix,
                                prefix: const Icon(FLucideIcons.pencil),
                                child: Text(
                                  AppLocalizations.of(context).voteFixAction,
                                ),
                              ),
                      ),
                    ),
                  if (onFix != null) const Gap(8),
                  FButton.icon(
                    variant: FButtonVariant.outline,
                    size: FButtonSizeVariant.sm,
                    semanticsLabel: l10n.shellActionRefresh,
                    onPress: _rewinding ? null : onRefresh,
                    child: const Icon(FLucideIcons.refreshCw),
                  ),
                ],
              ),
            ),
            const Gap(8),
            FButton.icon(
              variant: FButtonVariant.outline,
              size: FButtonSizeVariant.sm,
              semanticsLabel: _rewinding
                  ? 'Memproses…'
                  : 'Kembali ke kartu sebelumnya',
              onPress: _rewinding || !canRewind ? null : onRewind,
              child: BusyAwareIcon(
                loading: _rewinding,
                icon: const Icon(FLucideIcons.undo),
              ),
            ),
            const Gap(8),
            FButton.icon(
              variant: FButtonVariant.outline,
              size: FButtonSizeVariant.sm,
              semanticsLabel: l10n.voteDeckSkip,
              onPress: _rewinding || onSkip == null ? null : onSkip,
              child: const Icon(FLucideIcons.skipForward),
            ),
            const Gap(12),
            // Pasangan downvote / upvote sejajar (mirip VoteButtons).
            FButton.icon(
              variant: FButtonVariant.outline,
              size: FButtonSizeVariant.sm,
              semanticsLabel: l10n.voteDeckDisagree,
              onPress: _rewinding || onDisagree == null ? null : onDisagree,
              child: Icon(
                FLucideIcons.arrowBigDown,
                color: theme.colors.destructive,
              ),
            ),
            const Gap(8),
            FButton.icon(
              variant: FButtonVariant.outline,
              size: FButtonSizeVariant.sm,
              semanticsLabel: l10n.voteDeckAgree,
              onPress: _rewinding || onAgree == null ? null : onAgree,
              child: Icon(FLucideIcons.arrowBigUp, color: theme.colors.success),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardShell extends StatelessWidget {
  const _CardShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SizedBox.expand(child: child),
      ),
    );
  }
}

/// Kerangka kartu saat antrean masih dimuat / penilaian sedang dikirim.
class _VoteDeckCardPlaceholder extends StatelessWidget {
  const _VoteDeckCardPlaceholder({this.enabled = true});

  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = theme.colors.muted;
    PaintingEffect shimmerResolver(Brightness brightness) => ShimmerEffect(
      baseColor: isDark
          ? muted.withValues(alpha: 0.35)
          : const Color(0xFFE7E7EA),
      highlightColor: isDark
          ? muted.withValues(alpha: 0.55)
          : const Color(0xFFF4F4F5),
      duration: const Duration(milliseconds: 1500),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colors.border),
      ),
      child: SizedBox.expand(
        child: SkeletonizerConfig(
          data: SkeletonizerConfigData(effectResolver: shimmerResolver),
          child: IgnorePointer(
            child: Skeletonizer(
              enabled: enabled,
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Lemma contoh skeleton',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Gap(12),
                    Text(
                      'Ringkasan arti atau terjemahan agar kerangka kartu mendekati layout asli.',
                      textAlign: TextAlign.center,
                    ),
                    Gap(10),
                    Text(
                      AppLocalizations.of(context).voteWordTypeLabel,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
