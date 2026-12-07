import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart'
  show
      AnnotatedRegion,
      Brightness,
      CircularProgressIndicator,
      Color,
      Colors,
      Theme,
      showModalBottomSheet;
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/widgets/image_preview.dart';
import '../../../../core/utils/display_image_url.dart';
import '../../../../core/utils/format_datetime.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/entity_comments/entity_comment.dart';
import '../../../../shared/entity_comments/entity_comments_section.dart';
import '../../../../shared/providers/thread_audio_player_provider.dart';
import '../../../../shared/widgets/cached_network_image_with_fallback.dart';
import '../../../../shared/widgets/thread_audio_player.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../presence/presentation/online_presence_provider.dart';
import '../../../user_profile/user_profile_router.dart';
import '../../data/jinye_providers.dart';
import '../../domain/jinye_models.dart';
import '../../jinye_router.dart';
import '../widgets/jinye_circle_ring_frame.dart';

List<String> _jinyeDisplayImageUrls(JinyeItem? detail) {
  if (detail == null) return const [];
  return [
    for (final img in detail.images)
      if (img.displaySource case final src? when src.isNotEmpty) src,
  ];
}

/// Satu frame bila tanpa foto (teks/suara); else jumlah foto published.
int _jinyeFrameCount(JinyeItem? detail) {
  final n = _jinyeDisplayImageUrls(detail).length;
  return n == 0 ? 1 : n;
}

/// Semua orientasi: contain + blur. `cover` hanya fallback bila probe dimensi gagal.
bool _jinyePhotoUseLetterbox(double width, double height) => true;

class JinyeCircleViewerEntry {
  const JinyeCircleViewerEntry({
    required this.userId,
    required this.displayName,
    required this.avatarUrl,
    required this.jinyeId,
    this.username,
  });

  final String userId;
  final String? displayName;
  final String? avatarUrl;
  final String jinyeId;
  final String? username;
}

class JinyeCircleViewerArgs {
  const JinyeCircleViewerArgs({
    required this.entries,
    required this.initialIndex,
    this.authUserId,
  });

  final List<JinyeCircleViewerEntry> entries;
  final int initialIndex;
  final String? authUserId;
}

class JinyeCircleViewerPage extends ConsumerStatefulWidget {
  const JinyeCircleViewerPage({super.key, required this.args});

  final JinyeCircleViewerArgs args;

  @override
  ConsumerState<JinyeCircleViewerPage> createState() =>
      _JinyeCircleViewerPageState();
}

class _JinyeCircleViewerPageState extends ConsumerState<JinyeCircleViewerPage>
    with SingleTickerProviderStateMixin {
  static const _pullDismissSlop = 18.0;
  static const _endSwipePullMax = 88.0;
  static const _endSwipeCloseThreshold = 68.0;

  late final PageController _pageController;
  late final AnimationController _endSwipeAnim;
  late int _index;

  /// Index foto dalam Jinye aktif (pola IG Stories).
  int _imageIndex = 0;
  Timer? _seenTimer;
  String? _lastSeenId;

  /// Offset tarik ke bawah untuk dismiss.
  double _pullDy = 0;

  /// Pinch zoom aktif: jangan tap prev/next atau swipe dismiss.
  bool _photoPinchZoomed = false;

  /// InteractiveViewer sedang interaksi (sebelum scale > 1).
  bool _photoGestureLocked = false;

  /// Pointer di layar viewer (pinch dua jari = jangan dismiss).
  int _activePhotoPointers = 0;

  /// Slop tarik turun: beri jendela jari kedua saat pinch cepat.
  double _pullSlopRemainder = 0;

  /// Tarik horizontal melewati Jinye terakhir (indikator + lepas untuk keluar).
  double _endSwipePull = 0;

  List<JinyeCircleViewerEntry> get _entries => widget.args.entries;

  bool get _photoGesturesBlocked =>
      _photoPinchZoomed || _photoGestureLocked || _activePhotoPointers >= 2;

  bool _atLastStoryBoundary(JinyeItem? detail) {
    if (_entries.isEmpty || _index < _entries.length - 1) return false;
    final frames = _jinyeFrameCount(detail);
    return _imageIndex >= frames - 1;
  }

  void _setEndSwipePull(double value) {
    _endSwipePull = value.clamp(0.0, _endSwipePullMax);
  }

  void _runEndSwipeTween({
    required double begin,
    required double end,
    required Duration duration,
    VoidCallback? onComplete,
  }) {
    _endSwipeAnim.stop();
    _endSwipeAnim.duration = duration;
    final tween = Tween<double>(begin: begin, end: end);
    void tick() {
      if (!mounted) return;
      setState(() => _setEndSwipePull(tween.evaluate(_endSwipeAnim)));
    }

    _endSwipeAnim
      ..reset()
      ..addListener(tick)
      ..forward().whenComplete(() {
        _endSwipeAnim.removeListener(tick);
        onComplete?.call();
      });
  }

  void _snapEndSwipeBack() {
    final from = _endSwipePull;
    if (from <= 0) return;
    _runEndSwipeTween(
      begin: from,
      end: 0,
      duration: const Duration(milliseconds: 220),
      onComplete: () {
        if (mounted) setState(() => _endSwipePull = 0);
      },
    );
  }

  void _nudgeEndSwipeHint() {
    if (!_atLastStoryBoundary(_detailFor(_index))) return;
    _runEndSwipeTween(
      begin: 0,
      end: 26,
      duration: const Duration(milliseconds: 160),
      onComplete: () {
        if (!mounted) return;
        _runEndSwipeTween(
          begin: _endSwipePull,
          end: 0,
          duration: const Duration(milliseconds: 240),
          onComplete: () {
            if (mounted) setState(() => _endSwipePull = 0);
          },
        );
      },
    );
  }

  void _closeFromEndSwipe() {
    if (_endSwipePull < _endSwipeCloseThreshold) {
      _snapEndSwipeBack();
      return;
    }
    _stopAudio();
    unawaited(
      _flushSeenForIndex(_index).whenComplete(() {
        if (mounted) unawaited(_closeViewer());
      }),
    );
  }

  bool _onCircleScrollNotification(ScrollNotification notification) {
    final detail = _detailFor(_index);
    if (!_atLastStoryBoundary(detail)) {
      if (_endSwipePull > 0) setState(() => _endSwipePull = 0);
      return false;
    }
    if (_photoGesturesBlocked || _pullDy > 0) return false;

    if (notification is ScrollStartNotification) {
      _endSwipeAnim.stop();
    }

    if (notification is OverscrollNotification) {
      final atEnd =
          notification.metrics.pixels >= notification.metrics.maxScrollExtent - 1;
      if (atEnd && notification.overscroll != 0) {
        setState(() {
          _setEndSwipePull(
            _endSwipePull + notification.overscroll.abs(),
          );
        });
      }
    } else if (notification is ScrollUpdateNotification) {
      final metrics = notification.metrics;
      if (metrics.pixels >= metrics.maxScrollExtent - 0.5) {
        final delta = notification.scrollDelta ?? 0;
        if (delta != 0) {
          setState(() {
            _setEndSwipePull(_endSwipePull + delta);
          });
        }
      }
    } else if (notification is ScrollEndNotification) {
      if (_endSwipePull >= _endSwipeCloseThreshold) {
        _closeFromEndSwipe();
      } else if (_endSwipePull > 0) {
        _snapEndSwipeBack();
      }
    }
    return false;
  }

  void _onPhotoZoomActiveChanged(bool zoomed) {
    if (_photoPinchZoomed == zoomed) return;
    setState(() => _photoPinchZoomed = zoomed);
  }

  void _onPhotoInteractionStart() {
    if (_photoGestureLocked) return;
    setState(() => _photoGestureLocked = true);
  }

  void _onPhotoInteractionEnd() {
    if (!_photoGestureLocked) return;
    setState(() => _photoGestureLocked = false);
  }

  void _onPhotoPointerDown() {
    _activePhotoPointers++;
    if (_activePhotoPointers >= 2) {
      _pullSlopRemainder = 0;
      if (!_photoGestureLocked) _photoGestureLocked = true;
    }
    setState(() {});
  }

  void _onPhotoPointerUp() {
    if (_activePhotoPointers <= 0) return;
    final willBeEmpty = _activePhotoPointers == 1;
    _activePhotoPointers--;
    _pullSlopRemainder = 0;
    if (_activePhotoPointers < 2 && !_photoPinchZoomed) {
      _photoGestureLocked = false;
    }
    setState(() {});
    if (willBeEmpty) _finishPullGesture();
  }

  /// Dismiss lewat Listener (bukan VerticalDrag) supaya pinch cepat tidak kalah arena.
  void _onPhotoPullDelta(double dy) {
    if (_activePhotoPointers != 1) return;
    if (_photoPinchZoomed || _photoGestureLocked) return;
    if (dy == 0) return;
    if (_pullDy == 0) {
      if (dy <= 0) {
        _pullSlopRemainder = 0;
        return;
      }
      _pullSlopRemainder += dy;
      if (_pullSlopRemainder < _pullDismissSlop) return;
      _stopAudio();
      final firstPull = _pullSlopRemainder;
      _pullSlopRemainder = 0;
      setState(() {
        _pullDy = firstPull.clamp(0.0, 420.0);
      });
      return;
    }
    setState(() {
      _pullDy = (_pullDy + dy).clamp(0.0, 420.0);
    });
  }

  void _finishPullGesture() {
    if (_photoGesturesBlocked) {
      setState(() => _pullDy = 0);
      return;
    }
    if (_pullDy > 72) {
      unawaited(_closeViewer());
      return;
    }
    setState(() => _pullDy = 0);
  }

  @override
  void initState() {
    super.initState();
    final max = (_entries.isEmpty ? 1 : _entries.length) - 1;
    _index = widget.args.initialIndex.clamp(0, max < 0 ? 0 : max);
    _pageController = PageController(initialPage: _index);
    _endSwipeAnim = AnimationController(vsync: this);
    // Jangan mutate Riverpod di initState: strip Home watch
    // jinyeCircleLocalSeenIdsProvider → crash saat mount.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _scheduleForCurrent();
    });
  }

  @override
  void dispose() {
    _seenTimer?.cancel();
    _endSwipeAnim.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _stopAudio() {
    unawaited(ref.read(threadAudioPlayerProvider.notifier).stop());
  }

  Future<void> _closeViewer() async {
    _stopAudio();
    await _flushSeenForIndex(_index);
    if (!mounted) return;
    final navigator = Navigator.of(context);
    if (navigator.canPop()) navigator.pop();
  }

  void _scheduleForCurrent() {
    _seenTimer?.cancel();
    if (_entries.isEmpty) return;
    final entry = _entries[_index];
    final isOwn =
        widget.args.authUserId != null &&
        widget.args.authUserId == entry.userId;
    // Tidak ada auto-next: pindah Jinye hanya lewat swipe/tap manual.
    if (_lastSeenId == entry.jinyeId) return;
    // Optimistic: ring strip langsung non-hijau (termasuk ring sendiri).
    _markLocalSeen(entry.jinyeId);
    // Own: cukup localSeen; jangan POST /views ke Jinye sendiri.
    if (isOwn) return;
    _seenTimer = Timer(const Duration(milliseconds: 350), () {
      unawaited(_persistSeen(entry.jinyeId));
    });
  }

  void _markLocalSeen(String jinyeId) {
    ref.read(jinyeCircleLocalSeenIdsProvider.notifier).add(jinyeId);
  }

  Future<void> _persistSeen(String jinyeId) async {
    if (_lastSeenId == jinyeId) return;
    try {
      await ref.read(jinyeRepositoryProvider).recordView(jinyeId);
      _lastSeenId = jinyeId;
      if (mounted) ref.invalidate(jinyeCirclesProvider);
    } catch (_) {
      // Jangan set _lastSeenId: boleh retry saat buka lagi.
    }
  }

  Future<void> _flushSeenForIndex(int index) async {
    if (index < 0 || index >= _entries.length) return;
    final entry = _entries[index];
    final isOwn =
        widget.args.authUserId != null &&
        widget.args.authUserId == entry.userId;
    _seenTimer?.cancel();
    _markLocalSeen(entry.jinyeId);
    if (isOwn) return;
    await _persistSeen(entry.jinyeId);
  }

  void _goTo(int next) {
    if (_entries.isEmpty) return;
    if (next < 0) return;
    if (next >= _entries.length) {
      _nudgeEndSwipeHint();
      return;
    }
    if (next == _index) return;
    // Stop segera saat mulai pindah (jangan tunggu onPageChanged).
    _stopAudio();
    _pageController.animateToPage(
      next,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  JinyeItem? _detailFor(int index) {
    if (index < 0 || index >= _entries.length) return null;
    return ref.read(jinyeDetailProvider(_entries[index].jinyeId)).asData?.value;
  }

  void _next() {
    if (_entries.isEmpty) return;
    final frames = _jinyeFrameCount(_detailFor(_index));
    if (_imageIndex < frames - 1) {
      setState(() => _imageIndex++);
      return;
    }
    _goTo(_index + 1);
  }

  void _prev() {
    if (_imageIndex > 0) {
      setState(() => _imageIndex--);
      return;
    }
    _goTo(_index - 1);
  }

  void _onPageChanged(int page) {
    if (page == _index) return;
    final leaving = _index;
    final goingBack = page < _index;
    final arriveDetail = _detailFor(page);
    final frames = _jinyeFrameCount(arriveDetail);
    _stopAudio();
    setState(() {
      _index = page;
      _endSwipePull = 0;
      // Mundur ke Jinye sebelumnya: landas di frame terakhir (pola IG).
      _imageIndex = goingBack ? frames - 1 : 0;
    });
    unawaited(_flushSeenForIndex(leaving));
    _scheduleForCurrent();
  }

  Future<void> _openViewers(String jinyeId) async {
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      // ConsumerWidget sendiri: ref.watch di builder parent tidak rebuild
      // route sheet setelah FutureProvider selesai (tetap skeleton).
      builder: (_) => _JinyeViewersSheet(jinyeId: jinyeId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_entries.isEmpty) {
      return FScaffold(
        childPad: false,
        child: Center(child: Text(l10n.jinyeDetailLoadFailed)),
      );
    }
    final entry = _entries[_index];
    final auth = ref.watch(authStatusProvider).value;
    final isAuth = auth?.isAuth == true;
    final myId = auth?.userId?.trim() ?? '';
    final isOwn =
        isAuth && myId.isNotEmpty && myId == entry.userId.trim();
    final entryUserId = entry.userId.trim();
    final entryUsername = entry.username?.trim() ?? '';
    final entryOnline = !isOwn &&
        (entryUserId.isNotEmpty || entryUsername.isNotEmpty) &&
        ref.watch(onlinePresenceProvider).isOtherOnline(
              userId: entryUserId,
              username: entryUsername,
              selfUserId: auth?.userId,
              selfUsername: auth?.username,
            );
    // Watch detail supaya segmen progress ikut rebuild saat foto selesai load.
    final currentDetail = ref
        .watch(jinyeDetailProvider(entry.jinyeId))
        .asData
        ?.value;
    final frameCount = _jinyeFrameCount(currentDetail);
    final imageIndex = _imageIndex.clamp(0, frameCount - 1);
    final topPad = MediaQuery.paddingOf(context).top + 52;
    final detailAsync = ref.watch(jinyeDetailProvider(entry.jinyeId));

    // Dismiss tarik turun via Listener (bukan VerticalDrag) agar tidak rebut
    // arena dari InteractiveViewer saat pinch cepat. Tap prev/next di induk.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: StopThreadAudioOnLeave(
        child: FScaffold(
          childPad: false,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (event) {
              if (_photoGesturesBlocked || _pullDy > 16) return;
              final width = MediaQuery.sizeOf(context).width;
              if (event.localPosition.dx < width * 0.35) {
                _prev();
              } else {
                _next();
              }
            },
            child: Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (_) => _onPhotoPointerDown(),
              onPointerUp: (_) => _onPhotoPointerUp(),
              onPointerCancel: (_) => _onPhotoPointerUp(),
              onPointerMove: (event) => _onPhotoPullDelta(event.delta.dy),
              child: Transform.translate(
            offset: Offset(
              -_endSwipePull *
                  (_atLastStoryBoundary(currentDetail) ? 0.42 : 0),
              _pullDy,
            ),
            child: Opacity(
              opacity: (1 - (_pullDy / 360)).clamp(0.4, 1.0),
              child: Stack(
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: MediaQuery.paddingOf(context).top + 88,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.55),
                            Colors.black.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: NotificationListener<ScrollNotification>(
                      onNotification: _onCircleScrollNotification,
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: _entries.length,
                        onPageChanged: _onPageChanged,
                        physics: _pullDy > 0 || _photoGesturesBlocked
                            ? const NeverScrollableScrollPhysics()
                            : const BouncingScrollPhysics(
                                parent: PageScrollPhysics(),
                              ),
                        itemBuilder: (context, pageIndex) {
                        final pageEntry = _entries[pageIndex];
                        return _JinyeCirclePageBody(
                          jinyeId: pageEntry.jinyeId,
                          topPad: topPad,
                          imageIndex: pageIndex == _index ? imageIndex : 0,
                          zoomReportingEnabled: pageIndex == _index,
                          onPhotoZoomActiveChanged: _onPhotoZoomActiveChanged,
                          onPhotoInteractionStart: _onPhotoInteractionStart,
                          onPhotoInteractionEnd: _onPhotoInteractionEnd,
                        );
                        },
                      ),
                    ),
                  ),
                  if (_endSwipePull > 0 &&
                      _atLastStoryBoundary(currentDetail))
                    _JinyeCircleEndSwipeHint(
                      pull: _endSwipePull,
                      maxPull: _endSwipePullMax,
                      closeThreshold: _endSwipeCloseThreshold,
                      label: l10n.jinyeCircleLastReleaseToClose,
                      topPad: topPad,
                    ),
                  Positioned(
                    top: MediaQuery.paddingOf(context).top + 4,
                    left: 10,
                    right: 10,
                    child: Column(
                      children: [
                        _SegmentProgress(
                          count: frameCount,
                          activeIndex: imageIndex,
                        ),
                        const Gap(6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: _ProfileChrome(
                                displayName:
                                    entry.displayName ?? l10n.jinyeDetailTitle,
                                avatarUrl: entry.avatarUrl,
                                username: entry.username,
                                userId: entry.userId,
                                semanticsLabel: l10n.profileViewPublic,
                                showOnlinePresence: !isOwn,
                                excludeDotSemantics: entryOnline,
                              ),
                            ),
                            if (entryOnline)
                              const Padding(
                                padding: EdgeInsets.only(right: 6),
                                child: JinyeStoryOnlineStatusLabel(),
                              ),
                            if (isOwn)
                              _ChromeIcon(
                                icon: FLucideIcons.eye,
                                semanticsLabel: l10n.jinyeCircleViewersTitle,
                                onTap: () {
                                  _stopAudio();
                                  _openViewers(entry.jinyeId);
                                },
                              ),
                            _ChromeIcon(
                              icon: FLucideIcons.x,
                              semanticsLabel: l10n.commonClose,
                              onTap: () => unawaited(_closeViewer()),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: detailAsync.when(
                      data: (detail) => _JinyeCircleBottomChrome(
                        detail: detail,
                        isOwn: isOwn,
                        onOpenDetail: () {
                          _stopAudio();
                          context.push(JinyeRouter.detailPath(entry.jinyeId));
                        },
                        onOpenComments: () {
                          _stopAudio();
                          unawaited(
                            showEntityCommentsSheet(
                              context,
                              target: EntityCommentTarget.jinye,
                              entityId: entry.jinyeId,
                              autofocusComposer: true,
                            ),
                          );
                        },
                        onCreateNew: () {
                          if (!isAuth) {
                            context.push('/login');
                            return;
                          }
                          _stopAudio();
                          context.push(JinyeRouter.create.path);
                        },
                      ),
                      loading: () => _JinyeCircleBottomChrome(
                        detail: null,
                        isOwn: isOwn,
                        onOpenDetail: () {
                          _stopAudio();
                          context.push(JinyeRouter.detailPath(entry.jinyeId));
                        },
                        onOpenComments: () {
                          _stopAudio();
                          unawaited(
                            showEntityCommentsSheet(
                              context,
                              target: EntityCommentTarget.jinye,
                              entityId: entry.jinyeId,
                              autofocusComposer: true,
                            ),
                          );
                        },
                        onCreateNew: () {
                          if (!isAuth) {
                            context.push('/login');
                            return;
                          }
                          _stopAudio();
                          context.push(JinyeRouter.create.path);
                        },
                      ),
                      error: (_, _) => const SizedBox.shrink(),
                    ),
                  ),
                ],
              ),
            ),
          ),
            ),
          ),
        ),
      ),
    );
  }
}

class _JinyeCirclePageBody extends ConsumerWidget {
  const _JinyeCirclePageBody({
    required this.jinyeId,
    required this.topPad,
    required this.imageIndex,
    required this.zoomReportingEnabled,
    required this.onPhotoZoomActiveChanged,
    required this.onPhotoInteractionStart,
    required this.onPhotoInteractionEnd,
  });

  final String jinyeId;
  final double topPad;
  final int imageIndex;
  final bool zoomReportingEnabled;
  final ValueChanged<bool> onPhotoZoomActiveChanged;
  final VoidCallback onPhotoInteractionStart;
  final VoidCallback onPhotoInteractionEnd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final detailAsync = ref.watch(jinyeDetailProvider(jinyeId));

    return detailAsync.when(
      data: (detail) {
        final urls = _jinyeDisplayImageUrls(detail);
        final body = detail.body.trim();
        return ColoredBox(
          color: Colors.black,
          child: _JinyeCirclePhotoStage(
            urls: urls,
            imageIndex: imageIndex,
            bodyFallback: body,
            emptyLabel: l10n.jinyePreviewEmpty,
            topPad: topPad,
            zoomReportingEnabled: zoomReportingEnabled,
            onPhotoZoomActiveChanged: onPhotoZoomActiveChanged,
            onPhotoInteractionStart: onPhotoInteractionStart,
            onPhotoInteractionEnd: onPhotoInteractionEnd,
          ),
        );
      },
      loading: () => _JinyeCirclePageSkeleton(topPad: topPad),
      error: (_, _) => Center(child: Text(l10n.jinyeDetailLoadFailed)),
    );
  }
}

/// Hanya area foto. [imageIndex] ganti di sini; caption/VN tidak ikut.
class _JinyeCirclePhotoStage extends StatelessWidget {
  const _JinyeCirclePhotoStage({
    required this.urls,
    required this.imageIndex,
    required this.bodyFallback,
    required this.emptyLabel,
    required this.topPad,
    required this.zoomReportingEnabled,
    required this.onPhotoZoomActiveChanged,
    required this.onPhotoInteractionStart,
    required this.onPhotoInteractionEnd,
  });

  final List<String> urls;
  final int imageIndex;
  final String bodyFallback;
  final String emptyLabel;
  final double topPad;
  final bool zoomReportingEnabled;
  final ValueChanged<bool> onPhotoZoomActiveChanged;
  final VoidCallback onPhotoInteractionStart;
  final VoidCallback onPhotoInteractionEnd;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    if (urls.isEmpty) {
      final text = bodyFallback.isNotEmpty ? bodyFallback : emptyLabel;
      return Padding(
        padding: EdgeInsets.fromLTRB(24, topPad, 24, 0),
        child: Center(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: theme.typography.body.sm.copyWith(
              height: 1.35,
              fontWeight: FontWeight.w600,
              color: bodyFallback.isEmpty
                  ? Colors.white.withValues(alpha: 0.55)
                  : Colors.white,
            ),
          ),
        ),
      );
    }

    final safeIndex = imageIndex.clamp(0, urls.length - 1);
    return ColoredBox(
      color: Colors.black,
      child: IndexedStack(
        index: safeIndex,
        sizing: StackFit.expand,
        children: [
          for (var i = 0; i < urls.length; i++)
            _JinyeStoryPhotoFrame(
              key: ValueKey(urls[i]),
              url: urls[i],
              zoomReportingEnabled: zoomReportingEnabled && i == safeIndex,
              onZoomActiveChanged: onPhotoZoomActiveChanged,
              onInteractionStart: onPhotoInteractionStart,
              onInteractionEnd: onPhotoInteractionEnd,
            ),
        ],
      ),
    );
  }
}

enum _JinyePhotoLayout { pending, cover, letterbox }

/// Satu foto story: contain + blur letterbox (semua orientasi).
class _JinyeStoryPhotoFrame extends StatefulWidget {
  const _JinyeStoryPhotoFrame({
    super.key,
    required this.url,
    required this.zoomReportingEnabled,
    this.onZoomActiveChanged,
    this.onInteractionStart,
    this.onInteractionEnd,
  });

  final String url;
  final bool zoomReportingEnabled;
  final ValueChanged<bool>? onZoomActiveChanged;
  final VoidCallback? onInteractionStart;
  final VoidCallback? onInteractionEnd;

  @override
  State<_JinyeStoryPhotoFrame> createState() => _JinyeStoryPhotoFrameState();
}

class _JinyeStoryPhotoFrameState extends State<_JinyeStoryPhotoFrame> {
  _JinyePhotoLayout _layout = _JinyePhotoLayout.pending;

  @override
  void initState() {
    super.initState();
    _probeAspect();
  }

  @override
  void didUpdateWidget(covariant _JinyeStoryPhotoFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      setState(() => _layout = _JinyePhotoLayout.pending);
      _probeAspect();
    }
  }

  void _probeAspect() {
    final display = displayImageUrl(widget.url, width: 1200) ?? widget.url;
    final provider = NetworkImage(display);
    final stream = provider.resolve(const ImageConfiguration());
    late ImageStreamListener listener;
    listener = ImageStreamListener(
      (info, _) {
        if (!mounted) return;
        final w = info.image.width.toDouble();
        final h = info.image.height.toDouble();
        setState(() {
          _layout = _jinyePhotoUseLetterbox(w, h)
              ? _JinyePhotoLayout.letterbox
              : _JinyePhotoLayout.cover;
        });
        stream.removeListener(listener);
      },
      onError: (_, _) {
        if (!mounted) return;
        setState(() => _layout = _JinyePhotoLayout.cover);
        stream.removeListener(listener);
      },
    );
    stream.addListener(listener);
  }

  @override
  Widget build(BuildContext context) {
    final display = displayImageUrl(widget.url, width: 1200) ?? widget.url;
    if (_layout == _JinyePhotoLayout.letterbox ||
        _layout == _JinyePhotoLayout.pending) {
      return Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
              child: Opacity(
                opacity: 0.88,
                child: Transform.scale(
                  scale: 1.12,
                  child: CachedNetworkImageWithFallback(
                    imageUrl: display,
                    fallbackUrl: widget.url,
                    fit: BoxFit.cover,
                    showLoadingSpinner: false,
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: ZoomableNetworkImage(
              imageUrl: display,
              fallbackUrl: widget.url,
              onZoomActiveChanged: widget.onZoomActiveChanged,
              onInteractionStart: widget.onInteractionStart,
              onInteractionEnd: widget.onInteractionEnd,
              zoomReportingEnabled: widget.zoomReportingEnabled,
            ),
          ),
        ],
      );
    }

    return ZoomableNetworkImage(
      imageUrl: display,
      fallbackUrl: widget.url,
      fit: BoxFit.cover,
      onZoomActiveChanged: widget.onZoomActiveChanged,
      onInteractionStart: widget.onInteractionStart,
      onInteractionEnd: widget.onInteractionEnd,
      zoomReportingEnabled: widget.zoomReportingEnabled,
    );
  }
}

/// Caption, VN, dan aksi bawah dalam satu overlay (gradient + SafeArea).
class _JinyeCircleBottomChrome extends StatelessWidget {
  const _JinyeCircleBottomChrome({
    required this.detail,
    required this.isOwn,
    required this.onOpenDetail,
    required this.onOpenComments,
    required this.onCreateNew,
  });

  final JinyeItem? detail;
  final bool isOwn;
  final VoidCallback onOpenDetail;
  final VoidCallback onOpenComments;
  final VoidCallback onCreateNew;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final item = detail;
    final urls = item == null ? const <String>[] : _jinyeDisplayImageUrls(item);
    final body = item?.body.trim() ?? '';
    final showCaption = urls.isNotEmpty && body.isNotEmpty;
    final audio = item?.audio;
    final hasAudio =
        item?.hasAudio == true && (audio?.url.isNotEmpty ?? false);
    final hasContent = showCaption || hasAudio;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, 0.45, 1],
          colors: [
            Colors.black.withValues(alpha: 0),
            Colors.black.withValues(alpha: 0.35),
            Colors.black.withValues(alpha: 0.88),
          ],
        ),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(12, 20, 12, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasContent) ...[
              if (showCaption)
                Text(
                  body,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.typography.body.sm.copyWith(
                    height: 1.35,
                    color: Colors.white,
                  ),
                ),
              if (hasAudio) ...[
                if (showCaption) const Gap(10),
                Align(
                  alignment: Alignment.center,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 340),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.18),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: ThreadAudioPlayer(
                          key: ValueKey('jinye:${item!.id}'),
                          url: audio!.url,
                          audioId: 'jinye:${item.id}',
                          durationMs: audio.durationMs,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              const Gap(12),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _FooterChip(
                  icon: FLucideIcons.maximize2,
                  semanticsLabel: l10n.jinyeCircleViewJinye,
                  onTap: onOpenDetail,
                ),
                const Gap(10),
                _FooterChip(
                  icon: FLucideIcons.messageSquare,
                  semanticsLabel: l10n.jinyeCircleComment,
                  onTap: onOpenComments,
                ),
                if (isOwn) ...[
                  const Gap(10),
                  _FooterChip(
                    icon: FLucideIcons.plus,
                    semanticsLabel: l10n.jinyeCircleCreateNew,
                    onTap: onCreateNew,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Indikator swipe melewati Jinye terakhir: progress + slide, tutup hanya
/// setelah [closeThreshold].
class _JinyeCircleEndSwipeHint extends StatelessWidget {
  const _JinyeCircleEndSwipeHint({
    required this.pull,
    required this.maxPull,
    required this.closeThreshold,
    required this.label,
    required this.topPad,
  });

  final double pull;
  final double maxPull;
  final double closeThreshold;
  final String label;
  final double topPad;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final progress = (pull / closeThreshold).clamp(0.0, 1.0);
    final pastThreshold = pull >= closeThreshold;
    final slideX = (1 - (pull / maxPull).clamp(0.0, 1.0)) * 32;
    final chevronShift = progress * 12;

    return Positioned(
      right: 14,
      top: topPad,
      bottom: 120,
      child: IgnorePointer(
        child: Center(
          child: Transform.translate(
            offset: Offset(slideX, 0),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 100),
              opacity: (pull / 14).clamp(0.35, 1.0),
              child: AnimatedScale(
                duration: const Duration(milliseconds: 100),
                scale: 0.88 + progress * 0.12,
                child: Semantics(
                  label: label,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.52),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: pastThreshold
                            ? Colors.white.withValues(alpha: 0.9)
                            : Colors.white.withValues(alpha: 0.3),
                        width: pastThreshold ? 1.6 : 1,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 36,
                            height: 36,
                            child: CircularProgressIndicator(
                              value: progress,
                              strokeWidth: 2.5,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.22),
                              color: Colors.white.withValues(
                                alpha: pastThreshold ? 1 : 0.78,
                              ),
                            ),
                          ),
                          const Gap(8),
                          Transform.translate(
                            offset: Offset(chevronShift, 0),
                            child: const Icon(
                              FLucideIcons.chevronsRight,
                              size: 18,
                              color: Colors.white,
                            ),
                          ),
                          const Gap(6),
                          Text(
                            label,
                            textAlign: TextAlign.center,
                            style: theme.typography.body.xs.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              height: 1.25,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Chip aksi footer: ikon saja, kotak 1:1, label lewat semantics.
class _FooterChip extends StatelessWidget {
  const _FooterChip({
    required this.icon,
    required this.onTap,
    required this.semanticsLabel,
  });

  static const _size = 40.0;

  final IconData icon;
  final VoidCallback onTap;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticsLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: _size,
          child: AspectRatio(
            aspectRatio: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
              ),
              child: Center(
                child: Icon(icon, size: 18, color: Colors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

ShimmerEffect _jinyeCircleShimmer(BuildContext context) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final muted = context.theme.colors.muted;
  return ShimmerEffect(
    baseColor: isDark ? muted.withValues(alpha: 0.35) : const Color(0xFFE7E7EA),
    highlightColor: isDark
        ? muted.withValues(alpha: 0.55)
        : const Color(0xFFF4F4F5),
    duration: const Duration(milliseconds: 1500),
  );
}

class _JinyeCirclePageSkeleton extends StatelessWidget {
  const _JinyeCirclePageSkeleton({required this.topPad});

  final double topPad;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black,
      child: Skeletonizer(
        enabled: true,
        effect: _jinyeCircleShimmer(context),
        child: const SizedBox.expand(
          child: Bone(width: double.infinity, height: double.infinity),
        ),
      ),
    );
  }
}

/// Isi sheet "dilihat oleh" - wajib [ConsumerWidget] supaya rebuild saat
/// [jinyeViewersProvider] keluar dari loading.
class _JinyeViewersSheet extends ConsumerWidget {
  const _JinyeViewersSheet({required this.jinyeId});

  final String jinyeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(jinyeViewersProvider(jinyeId));
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          12,
          8,
          12,
          12 + MediaQuery.paddingOf(context).bottom,
        ),
        child: async.when(
          data: (page) {
            if (page.items.isEmpty) {
              return FTileGroup(
                label: Text(l10n.jinyeCircleViewersTitle),
                children: [
                  FTile(
                    title: Text(
                      l10n.jinyeCircleViewersEmpty,
                      style: theme.typography.body.sm.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                  ),
                ],
              );
            }
            return FTileGroup(
              label: Text(l10n.jinyeCircleViewersTitle),
              children: [
                for (final item in page.items)
                  FTile(
                    prefix: UserAvatar(
                      name: item.displayName ?? item.username,
                      imageUrl: item.avatarUrl,
                      size: 32,
                      userId: item.userId,
                      username: item.username,
                    ),
                    title: Text(
                      item.displayName ??
                          item.username ??
                          l10n.jinyeDetailTitle,
                    ),
                    subtitle: Text(formatRelativeCompact(item.seenAt)),
                  ),
              ],
            );
          },
          loading: () => const _JinyeCircleViewerSheetSkeleton(),
          error: (_, _) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Text(l10n.jinyeDetailLoadFailed),
          ),
        ),
      ),
    );
  }
}

class _JinyeCircleViewerSheetSkeleton extends StatelessWidget {
  const _JinyeCircleViewerSheetSkeleton();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return IgnorePointer(
      child: Skeletonizer(
        enabled: true,
        effect: _jinyeCircleShimmer(context),
        child: FTileGroup(
          label: Text(l10n.jinyeCircleViewersTitle),
          children: [
            for (var i = 0; i < 4; i++)
              FTile(
                prefix: const Bone.circle(size: 32),
                title: Text(l10n.jinyeCircleViewersTitle),
                subtitle: Text(l10n.jinyeCircleViewersEmpty),
              ),
          ],
        ),
      ),
    );
  }
}

class _ProfileChrome extends StatelessWidget {
  const _ProfileChrome({
    required this.displayName,
    required this.avatarUrl,
    required this.username,
    required this.semanticsLabel,
    required this.showOnlinePresence,
    this.userId,
    this.excludeDotSemantics = false,
  });

  final String displayName;
  final String? avatarUrl;
  final String? username;
  final String? userId;
  final String semanticsLabel;

  /// Ring strip punya titik sendiri; di story header pakai titik di avatar 26px.
  final bool showOnlinePresence;
  final bool excludeDotSemantics;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final handle = username?.trim();
    final canOpen = handle != null && handle.isNotEmpty;
    return Semantics(
      button: canOpen,
      label: semanticsLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: canOpen
            ? () => UserProfileRouter.open(
                context,
                handle,
                displayName: displayName,
              )
            : null,
        child: Row(
          children: [
            JinyeStoryHeaderAvatar(
              name: displayName,
              imageUrl: avatarUrl,
              userId: userId,
              username: username,
              showOnlinePresence: showOnlinePresence,
              excludeDotSemantics: excludeDotSemantics,
            ),
            const Gap(6),
            Expanded(
              child: Text(
                displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.typography.body.sm.copyWith(
                  fontWeight: FontWeight.w600,
                  height: 1.1,
                  color: Colors.white,
                  shadows: const [
                    Shadow(color: Color(0x99000000), blurRadius: 6),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChromeIcon extends StatelessWidget {
  const _ChromeIcon({
    required this.icon,
    required this.onTap,
    required this.semanticsLabel,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticsLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, size: 20, color: Colors.white),
        ),
      ),
    );
  }
}

/// Segmen progress ala IG Stories: satu batang per frame/foto.
class _SegmentProgress extends StatelessWidget {
  const _SegmentProgress({required this.count, required this.activeIndex});

  final int count;
  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    final n = count < 1 ? 1 : count;
    final active = activeIndex.clamp(0, n - 1);
    return Row(
      children: [
        for (var i = 0; i < n; i++) ...[
          if (i > 0) const Gap(3),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: SizedBox(
                height: 2.5,
                child: ColoredBox(
                  color: i <= active
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.35),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
