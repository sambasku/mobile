import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:dio/dio.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../core/widgets/image_preview.dart';
import '../../../../core/widgets/pull_down_dismissible.dart';
import '../../../../core/utils/display_image_url.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/providers/thread_audio_player_provider.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/widgets/cached_network_image_with_fallback.dart';
import '../../../../shared/widgets/dismiss_keyboard_on_tap.dart';
import '../../../../shared/widgets/keyboard_dismiss_exclusion.dart';
import '../../../../shared/widgets/thread_audio_player.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../presence/presentation/online_presence_provider.dart';
import '../../../user_profile/user_profile_router.dart';
import '../../data/jinye_providers.dart';
import '../../domain/jinye_models.dart';
import '../../jinye_router.dart';
import '../../domain/jinye_canvas_colors.dart';
import '../../domain/jinye_hex_color.dart';
import '../utils/jinye_quota_message.dart';
import '../widgets/jinye_circle_ring_frame.dart';
import '../widgets/jinye_ask_card.dart';
import '../widgets/jinye_ask_send_intent_sheet.dart';
import '../widgets/jinye_my_answer_banner.dart';
import '../widgets/jinye_op_reactions.dart';
import '../widgets/jinye_viewer_count_control.dart';

/// Samakan batas body komentar dengan API Jinye (validator max 500).
const _kJinyeCircleCommentMax = 500;

/// Tinggi / diameter aksi footer circle (love, kirim).
const _kJinyeCircleFooterActionSize = 40.0;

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
    this.seen = false,
  });

  final String userId;
  final String? displayName;
  final String? avatarUrl;
  final String jinyeId;
  final String? username;
  final bool seen;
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
  /// Ruang visual swipe melewati Jinye terakhir.
  static const _endSwipePullMax = 100.0;
  /// Ambang tutup: hanya nilai pull SAAT LEPAS (bukan peak) yang dihitung.
  static const _endSwipeCloseThreshold = 52.0;
  /// Gain kecil: tarik absolut dari bounce, bukan akumulasi kasar.
  static const _endSwipeOverscrollGain = 1.15;

  late final PageController _pageController;
  late final PageController _photoPageController;
  late final AnimationController _endSwipeAnim;
  late final TextEditingController _commentController;
  late final FocusNode _commentFocus;
  late int _index;
  bool _commentSending = false;

  /// Naik saat ganti story / reset composer; sukses kirim diabaikan kalau beda.
  int _commentSendGen = 0;

  /// Tap story saat keyboard/composer terbuka: dismiss saja, jangan prev/next.
  /// DismissKeyboardOnTap unfocus di pointerDown → hasFocus sudah false di
  /// onTapUp, jadi harus dilacak dari onTapDown (+ viewInsets).
  bool _storyTapDismissesKeyboard = false;

  /// Index foto dalam Jinye aktif (pola IG Stories).
  int _imageIndex = 0;
  Timer? _seenTimer;
  String? _lastSeenId;

  /// Tarik-turun dismiss (shared tracker; end-swipe horizontal tetap lokal).
  final PullDownDismissTracker _pullDismiss = PullDownDismissTracker();

  /// Pinch zoom aktif: jangan tap prev/next atau swipe dismiss.
  bool _photoPinchZoomed = false;

  /// InteractiveViewer sedang interaksi (sebelum scale > 1).
  bool _photoGestureLocked = false;

  /// Pointer di layar viewer (pinch dua jari = jangan dismiss).
  int _activePhotoPointers = 0;

  /// Akumulasi geser pull-down (axis-lock vs horizontal pager).
  double _pullAxisAccumDx = 0;
  double _pullAxisAccumDy = 0;
  static const _pullAxisSlop = 12.0;

  /// Tarik horizontal melewati Jinye terakhir (ValueNotifier = tanpa
  /// setState full-tree → animasi tidak patah-patah).
  late final ValueNotifier<double> _endSwipePullN;

  double get _endSwipePull => _endSwipePullN.value;

  List<JinyeCircleViewerEntry> get _entries => widget.args.entries;

  bool get _photoGesturesBlocked =>
      _photoPinchZoomed || _photoGestureLocked || _activePhotoPointers >= 2;

  void _resetPullAxisAccum() {
    _pullAxisAccumDx = 0;
    _pullAxisAccumDy = 0;
  }

  /// Multi-foto: pager dalam di tengah frame; luar hanya di tepi posting.
  bool _outerPageScrollLockedForPhotos() {
    final frames = _jinyeFrameCount(_detailFor(_index));
    if (frames <= 1) return false;
    return _imageIndex > 0 && _imageIndex < frames - 1;
  }

  void _onPhotoPageChanged(int photoIndex) {
    if (!mounted || photoIndex == _imageIndex) return;
    setState(() => _imageIndex = photoIndex);
  }

  void _jumpPhotoPage(int index) {
    if (!_photoPageController.hasClients) return;
    final frames = _jinyeFrameCount(_detailFor(_index));
    final target = index.clamp(0, frames > 0 ? frames - 1 : 0);
    if (_photoPageController.page?.round() == target) return;
    _photoPageController.jumpToPage(target);
  }

  bool _atLastStoryBoundary(JinyeItem? detail) {
    if (_entries.isEmpty || _index < _entries.length - 1) return false;
    final frames = _jinyeFrameCount(detail);
    return _imageIndex >= frames - 1;
  }

  void _setEndSwipePull(double value) {
    final next = value.clamp(0.0, _endSwipePullMax);
    if (next == 0) {
      if (_endSwipePullN.value != 0) _endSwipePullN.value = 0;
      return;
    }
    // Skip update mikro → kurangi rebuild ListenableBuilder.
    if ((next - _endSwipePullN.value).abs() < 0.4) return;
    _endSwipePullN.value = next;
  }

  void _clearEndSwipePull() {
    if (_endSwipePullN.value != 0) _endSwipePullN.value = 0;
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
      _setEndSwipePull(tween.evaluate(_endSwipeAnim));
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
      duration: const Duration(milliseconds: 280),
      onComplete: () {
        if (mounted) _clearEndSwipePull();
      },
    );
  }

  void _nudgeEndSwipeHint() {
    if (!_atLastStoryBoundary(_detailFor(_index))) return;
    _runEndSwipeTween(
      begin: 0,
      end: 28,
      duration: const Duration(milliseconds: 180),
      onComplete: () {
        if (!mounted) return;
        _runEndSwipeTween(
          begin: _endSwipePull,
          end: 0,
          duration: const Duration(milliseconds: 280),
          onComplete: () {
            if (mounted) _clearEndSwipePull();
          },
        );
      },
    );
  }

  void _closeFromEndSwipe() {
    // Hanya pull saat lepas - peak diabaikan supaya batal (tarik balik) aman.
    if (_endSwipePull < _endSwipeCloseThreshold) {
      _snapEndSwipeBack();
      return;
    }
    _clearEndSwipePull();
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
      if (_endSwipePull > 0) _clearEndSwipePull();
      return false;
    }
    if (_photoGesturesBlocked || _pullDy > 0) return false;

    if (notification is ScrollStartNotification) {
      _endSwipeAnim.stop();
    }

    if (notification is ScrollUpdateNotification ||
        notification is OverscrollNotification) {
      final metrics = notification.metrics;
      final atEnd = metrics.pixels >= metrics.maxScrollExtent - 0.5;
      if (!atEnd) {
        // Sudah tidak di ujung: batalkan tarik.
        if (_endSwipePull > 0) _setEndSwipePull(0);
        return false;
      }

      // Bounce: jarak absolut mengikuti jari (maju + mundur).
      final extra = metrics.pixels - metrics.maxScrollExtent;
      if (extra > 0) {
        _setEndSwipePull(extra * _endSwipeOverscrollGain);
      } else if (notification is OverscrollNotification) {
        // Android: overscroll >0 maju, <0 tarik balik (batal sebagian).
        if (notification.overscroll != 0) {
          _setEndSwipePull(
            _endSwipePull +
                notification.overscroll * _endSwipeOverscrollGain,
          );
        }
      } else if (extra <= 0 && _endSwipePull > 0) {
        // Lepas bounce / jari kembali ke dalam halaman.
        _setEndSwipePull(0);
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
    _resetPullAxisAccum();
    _activePhotoPointers++;
    if (_activePhotoPointers >= 2) {
      _pullDismiss.clearSlop();
      if (!_photoGestureLocked) _photoGestureLocked = true;
    }
    setState(() {});
  }

  void _onPhotoPointerUp() {
    if (_activePhotoPointers <= 0) return;
    final willBeEmpty = _activePhotoPointers == 1;
    _activePhotoPointers--;
    _pullDismiss.clearSlop();
    if (_activePhotoPointers < 2 && !_photoPinchZoomed) {
      _photoGestureLocked = false;
    }
    setState(() {});
    if (willBeEmpty) _finishPullGesture();
  }

  void _onPhotoPointerMove(double dx, double dy) {
    _pullAxisAccumDx += dx;
    _pullAxisAccumDy += dy;
    final ax = _pullAxisAccumDx.abs();
    final ay = _pullAxisAccumDy.abs();
    if (ax < _pullAxisSlop && ay < _pullAxisSlop) return;
    if (ay <= ax) return;
    _onPhotoPullDelta(dy);
  }

  /// Dismiss lewat Listener (bukan VerticalDrag) supaya pinch cepat tidak kalah arena.
  void _onPhotoPullDelta(double dy) {
    final wasIdle = _pullDismiss.pullDy == 0;
    final changed = _pullDismiss.applyDelta(
      dy: dy,
      enabled: !_photoPinchZoomed &&
          !_photoGestureLocked &&
          !_commentFocus.hasFocus,
      activePointers: _activePhotoPointers,
    );
    if (!changed) return;
    if (wasIdle && _pullDismiss.pullDy > 0) _stopAudio();
    setState(() {});
  }

  void _finishPullGesture() {
    final dismiss = _pullDismiss.finish(blocked: _photoGesturesBlocked);
    if (dismiss) {
      unawaited(_closeViewer());
      return;
    }
    setState(() {});
  }

  double get _pullDy => _pullDismiss.pullDy;

  @override
  void initState() {
    super.initState();
    final max = (_entries.isEmpty ? 1 : _entries.length) - 1;
    _index = widget.args.initialIndex.clamp(0, max < 0 ? 0 : max);
    _pageController = PageController(initialPage: _index);
    _photoPageController = PageController(initialPage: _imageIndex);
    _endSwipeAnim = AnimationController(vsync: this);
    _endSwipePullN = ValueNotifier<double>(0);
    _commentController = TextEditingController();
    // Jangan addListener+setState di FocusNode: rebuild page saat tap pertama
    // memutus koneksi IME (border aktif, keyboard baru tap kedua).
    _commentFocus = FocusNode();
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
    _endSwipePullN.dispose();
    _pageController.dispose();
    _photoPageController.dispose();
    _commentController.dispose();
    _commentFocus.dispose();
    super.dispose();
  }

  void _resetCommentComposer() {
    _commentSendGen++;
    _commentController.clear();
    if (_commentFocus.hasFocus) {
      _commentFocus.unfocus();
    }
    unawaited(hideSoftKeyboard());
  }

  void _dismissCommentKeyboard() {
    if (_commentFocus.hasFocus) {
      _commentFocus.unfocus();
    }
    unawaited(hideSoftKeyboard());
  }

  void _promptCommentLogin() {
    final l10n = AppLocalizations.of(context);
    showFToast(
      context: context,
      title: Text(l10n.jinyeReactionLoginFirst),
    );
    context.push('/login');
  }

  Future<void> _confirmAskThenSendCircleComment({
    required String jinyeId,
    required bool isAuth,
    required String? askLemma,
  }) async {
    final l10n = AppLocalizations.of(context);
    if (!isAuth) {
      showFToast(
        context: context,
        title: Text(l10n.jinyeReactionLoginFirst),
      );
      context.push('/login');
      return;
    }
    final body = _commentController.text.trim();
    if (body.isEmpty || _commentSending) return;
    if (body.characters.length > _kJinyeCircleCommentMax) return;

    final lemma = askLemma?.trim() ?? '';
    if (!jinyeAskSendNeedsIntent(
      isAsk: lemma.isNotEmpty,
      isReply: false,
      hasSticker: false,
      hasImage: false,
    )) {
      await _sendCircleComment(jinyeId: jinyeId, isAuth: isAuth);
      return;
    }

    final choice = await showJinyeAskSendIntentSheet(context, lemma: lemma);
    if (choice == null || !mounted) return;
    unawaited(
      AnalyticsService.instance.logJinyeAskSendIntent(
        jinyeId: jinyeId,
        kind: choice ? 'meaning' : 'comment',
        surface: 'circle',
      ),
    );
    await _sendCircleComment(
      jinyeId: jinyeId,
      isAuth: isAuth,
      asAnswer: choice,
    );
  }

  Future<void> _sendCircleComment({
    required String jinyeId,
    required bool isAuth,
    bool asAnswer = false,
  }) async {
    final l10n = AppLocalizations.of(context);
    if (!isAuth) {
      showFToast(
        context: context,
        title: Text(l10n.jinyeReactionLoginFirst),
      );
      context.push('/login');
      return;
    }
    final body = _commentController.text.trim();
    if (body.isEmpty || _commentSending) return;
    if (body.characters.length > _kJinyeCircleCommentMax) return;

    final sendGen = _commentSendGen;
    final targetId = jinyeId;
    setState(() => _commentSending = true);
    _stopAudio();
    try {
      final created = await ref.read(jinyeRepositoryProvider).createComment(
            jinyeId: targetId,
            body: body,
            asAnswer: asAnswer,
          );
      if (!mounted) return;
      // Story sudah berganti / composer di-reset: jangan toast/clear di sini.
      final stillSameStory = _entries.isNotEmpty &&
          _entries[_index].jinyeId == targetId &&
          sendGen == _commentSendGen;
      unawaited(
        asAnswer
            ? AnalyticsService.instance.logJinyeAskAnswerSubmit(
                jinyeId: targetId,
                verified: created.answerVerified == true,
              )
            : AnalyticsService.instance.logJinyeCircleCommentSubmit(
                jinyeId: targetId,
              ),
      );
      ref.invalidate(jinyeDetailProvider(targetId));
      if (!stillSameStory) return;
      _commentController.clear();
      _commentFocus.unfocus();
      unawaited(hideSoftKeyboard());
      showFToast(
        context: context,
        title: Text(l10n.jinyeCommentSent),
      );
    } on DioException catch (e) {
      if (!mounted) return;
      if (sendGen != _commentSendGen) return;
      final code = e.response?.data is Map
          ? (e.response!.data as Map)['error_code']
          : null;
      final mapped = _mapCircleCommentDio(e, l10n);
      if (code == 'RATE_LIMITED') {
        showFToast(context: context, title: Text(mapped));
      } else {
        await showAppErrorSheet(context, message: mapped);
      }
    } catch (_) {
      if (!mounted) return;
      if (sendGen != _commentSendGen) return;
      await showAppErrorSheet(context, message: l10n.jinyeCommentFailed);
    } finally {
      if (mounted) setState(() => _commentSending = false);
    }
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

  int _userSlideStart(String userId) {
    var start = _index;
    while (start > 0 && _entries[start - 1].userId == userId) {
      start--;
    }
    return start;
  }

  int _userSlideCount(String userId) {
    final start = _userSlideStart(userId);
    var end = start;
    while (end + 1 < _entries.length && _entries[end + 1].userId == userId) {
      end++;
    }
    return end - start + 1;
  }

  int _userSlideIndex(String userId) => _index - _userSlideStart(userId);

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
      if (_photoPageController.hasClients) {
        unawaited(
          _photoPageController.nextPage(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
          ),
        );
      } else {
        setState(() => _imageIndex++);
      }
      return;
    }
    _goTo(_index + 1);
  }

  void _prev() {
    if (_imageIndex > 0) {
      if (_photoPageController.hasClients) {
        unawaited(
          _photoPageController.previousPage(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
          ),
        );
      } else {
        setState(() => _imageIndex--);
      }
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
    _resetCommentComposer();
    _clearEndSwipePull();
    final nextImageIndex = goingBack ? frames - 1 : 0;
    setState(() {
      _index = page;
      // Mundur ke Jinye sebelumnya: landas di frame terakhir (pola IG).
      _imageIndex = nextImageIndex;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _jumpPhotoPage(nextImageIndex);
    });
    unawaited(_flushSeenForIndex(leaving));
    _scheduleForCurrent();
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
    final segmentCount =
        frameCount > 1 ? frameCount : _userSlideCount(entry.userId);
    final segmentActive =
        frameCount > 1 ? imageIndex : _userSlideIndex(entry.userId);
    final topPad = MediaQuery.paddingOf(context).top + 52;
    final detailAsync = ref.watch(jinyeDetailProvider(entry.jinyeId));

    // Dismiss tarik turun via Listener (bukan VerticalDrag) agar tidak rebut
    // arena dari InteractiveViewer saat pinch cepat. Tap prev/next di induk.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: StopThreadAudioOnLeave(
        child: FScaffold(
          childPad: false,
          // Footer Absolute + viewInsets; jangan dobel shrink body.
          resizeToAvoidBottomInset: false,
          // GestureDetector prev/next HANYA di PageView - jangan bungkus
          // footer, kalau tidak TextField kalah arena tap (keyboard tidak naik).
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: (event) {
              if (pointerHitsKeyboardDismissExclusion(
                event.position,
                viewId: event.viewId,
              )) {
                return;
              }
              _onPhotoPointerDown();
            },
            onPointerUp: (_) => _onPhotoPointerUp(),
            onPointerCancel: (_) => _onPhotoPointerUp(),
            onPointerMove: (event) {
              if (pointerHitsKeyboardDismissExclusion(
                event.position,
                viewId: event.viewId,
              )) {
                return;
              }
              _onPhotoPointerMove(event.delta.dx, event.delta.dy);
            },
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Konten story digeser; child PageView tidak di-rebuild tiap pull.
                ListenableBuilder(
                  listenable: _endSwipePullN,
                  builder: (context, child) {
                    final atLast = _atLastStoryBoundary(currentDetail);
                    return Transform.translate(
                      offset: Offset(
                        -_endSwipePullN.value * (atLast ? 0.4 : 0),
                        _pullDy,
                      ),
                      child: Opacity(
                        opacity: PullDownDismissTracker.opacityFor(_pullDy),
                        child: child,
                      ),
                    );
                  },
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
                        child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (_) {
                          _storyTapDismissesKeyboard = _commentFocus.hasFocus ||
                              MediaQuery.viewInsetsOf(context).bottom > 0;
                        },
                        onTapCancel: () {
                          _storyTapDismissesKeyboard = false;
                        },
                        onTapUp: (event) {
                          if (_photoGesturesBlocked || _pullDy > 16) {
                            _storyTapDismissesKeyboard = false;
                            return;
                          }
                          if (_storyTapDismissesKeyboard ||
                              _commentFocus.hasFocus ||
                              MediaQuery.viewInsetsOf(context).bottom > 0) {
                            _storyTapDismissesKeyboard = false;
                            _dismissCommentKeyboard();
                            return;
                          }
                          final width = MediaQuery.sizeOf(context).width;
                          if (event.localPosition.dx < width * 0.35) {
                            _prev();
                          } else {
                            _next();
                          }
                        },
                        child: NotificationListener<ScrollNotification>(
                          onNotification: _onCircleScrollNotification,
                          child: ListenableBuilder(
                            listenable: _commentFocus,
                            builder: (context, _) {
                              final lockScroll = _pullDy > 0 ||
                                  _photoGesturesBlocked ||
                                  _commentFocus.hasFocus ||
                                  _outerPageScrollLockedForPhotos();
                              final lockPhotoPager = _pullDy > 0 ||
                                  _photoGesturesBlocked ||
                                  _commentFocus.hasFocus;
                              return PageView.builder(
                                controller: _pageController,
                                itemCount: _entries.length,
                                onPageChanged: _onPageChanged,
                                physics: lockScroll
                                    ? const NeverScrollableScrollPhysics()
                                    : const BouncingScrollPhysics(
                                        parent: PageScrollPhysics(),
                                      ),
                                itemBuilder: (context, pageIndex) {
                                  final pageEntry = _entries[pageIndex];
                                  final pageActive = pageIndex == _index;
                                  return _JinyeCirclePageBody(
                                    key: ValueKey(pageEntry.jinyeId),
                                    jinyeId: pageEntry.jinyeId,
                                    isAuth: isAuth,
                                    topPad: topPad,
                                    imageIndex: pageActive ? imageIndex : 0,
                                    photoPageController:
                                        pageActive ? _photoPageController : null,
                                    onPhotoPageChanged: pageActive
                                        ? _onPhotoPageChanged
                                        : null,
                                    photoPagerLocked: lockPhotoPager,
                                    zoomReportingEnabled: pageActive,
                                    onPhotoZoomActiveChanged:
                                        _onPhotoZoomActiveChanged,
                                    onPhotoInteractionStart:
                                        _onPhotoInteractionStart,
                                    onPhotoInteractionEnd:
                                        _onPhotoInteractionEnd,
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                      // Blur: Positioned.fill WAJIB (anak Stack non-positioned
                      // SizedBox.shrink mengecilkan seluruh Stack → layar putih).
                      Positioned.fill(
                        child: IgnorePointer(
                          child: ListenableBuilder(
                            listenable: _commentFocus,
                            builder: (context, _) {
                              if (!_commentFocus.hasFocus) {
                                return const SizedBox.expand();
                              }
                              return ClipRect(
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(
                                    sigmaX: 18,
                                    sigmaY: 18,
                                  ),
                                  child: const ColoredBox(
                                    color: Color(0x66000000),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      Positioned(
                        top: MediaQuery.paddingOf(context).top + 4,
                    left: 10,
                    right: 10,
                    child: Column(
                      children: [
                        _SegmentProgress(
                          count: segmentCount,
                          activeIndex: segmentActive,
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
                              JinyeViewerCountControl(
                                jinyeId: entry.jinyeId,
                                count: currentDetail?.viewerCount ?? 0,
                                lightOnDark: true,
                                onBeforeOpen: _stopAudio,
                              ),
                            _ChromeIcon(
                              icon: FLucideIcons.maximize2,
                              semanticsLabel: l10n.jinyeCircleViewJinye,
                              onTap: () {
                                _stopAudio();
                                context.push(
                                  JinyeRouter.detailPath(entry.jinyeId),
                                );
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
                    bottom: MediaQuery.viewInsetsOf(context).bottom,
                    child: detailAsync.when(
                      data: (detail) => _JinyeCircleBottomChrome(
                        detail: detail,
                        isAuth: isAuth,
                        isOwn: isOwn,
                        jinyeId: entry.jinyeId,
                        commentController: _commentController,
                        commentFocus: _commentFocus,
                        commentSending: _commentSending,
                        onPromptLogin: _promptCommentLogin,
                        onCreateJinye: () {
                          _stopAudio();
                          context.push(JinyeRouter.create.path);
                        },
                        onSendComment: () => unawaited(
                          _sendCircleComment(
                            jinyeId: entry.jinyeId,
                            isAuth: isAuth,
                          ),
                        ),
                        onSendAnswer: () => unawaited(
                          _confirmAskThenSendCircleComment(
                            jinyeId: entry.jinyeId,
                            isAuth: isAuth,
                            askLemma: detail.askLemma,
                          ),
                        ),
                      ),
                      loading: () => _JinyeCircleBottomChrome(
                        detail: null,
                        isAuth: isAuth,
                        isOwn: isOwn,
                        jinyeId: entry.jinyeId,
                        commentController: _commentController,
                        commentFocus: _commentFocus,
                        commentSending: _commentSending,
                        onPromptLogin: _promptCommentLogin,
                        onCreateJinye: () {
                          _stopAudio();
                          context.push(JinyeRouter.create.path);
                        },
                        onSendComment: () => unawaited(
                          _sendCircleComment(
                            jinyeId: entry.jinyeId,
                            isAuth: isAuth,
                          ),
                        ),
                        onSendAnswer: () => unawaited(
                          _confirmAskThenSendCircleComment(
                            jinyeId: entry.jinyeId,
                            isAuth: isAuth,
                            askLemma: null,
                          ),
                        ),
                      ),
                      error: (_, _) => const SizedBox.shrink(),
                    ),
                  ),
                    ],
                  ),
                ),
                // Hint di luar Transform: lebar tetap, tidak ikut geser kasar.
                ListenableBuilder(
                  listenable: _endSwipePullN,
                  builder: (context, _) {
                    if (_endSwipePullN.value <= 0 ||
                        !_atLastStoryBoundary(currentDetail)) {
                      return const SizedBox.shrink();
                    }
                    return _JinyeCircleEndSwipeHint(
                      pull: _endSwipePullN.value,
                      maxPull: _endSwipePullMax,
                      closeThreshold: _endSwipeCloseThreshold,
                      label: l10n.jinyeCircleLastReleaseToClose,
                      topPad: topPad,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _JinyeCirclePageBody extends ConsumerWidget {
  const _JinyeCirclePageBody({
    super.key,
    required this.jinyeId,
    required this.isAuth,
    required this.topPad,
    required this.imageIndex,
    this.photoPageController,
    this.onPhotoPageChanged,
    this.photoPagerLocked = false,
    required this.zoomReportingEnabled,
    required this.onPhotoZoomActiveChanged,
    required this.onPhotoInteractionStart,
    required this.onPhotoInteractionEnd,
  });

  final String jinyeId;
  final bool isAuth;
  final double topPad;
  final int imageIndex;
  final PageController? photoPageController;
  final ValueChanged<int>? onPhotoPageChanged;
  final bool photoPagerLocked;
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
        final askLemma = detail.askLemma?.trim();
        final body = askLemma != null && askLemma.isNotEmpty
            ? ''
            : detail.body.trim();
        return JinyeOpReactionsWrap(
          jinyeId: jinyeId,
          isAuth: isAuth,
          enabled: !detail.isPlainRepost,
          placement: JinyeOpReactionsPlacement.circleStage,
          initialSummary: detail.reactionSummary,
          child: ColoredBox(
            color: JinyeCanvasColors.toColor(detail.canvasColor),
            child: _JinyeCirclePhotoStage(
              jinyeId: jinyeId,
              urls: urls,
              imageIndex: imageIndex,
              photoPageController: photoPageController,
              onPhotoPageChanged: onPhotoPageChanged,
              photoPagerLocked: photoPagerLocked,
              bodyFallback: body,
              emptyLabel: l10n.jinyePreviewEmpty,
              topPad: topPad,
              canvasColor: JinyeCanvasColors.toColor(detail.canvasColor),
              textColor: JinyeHexColor.toColor(detail.textColor),
              askLemma: askLemma,
              zoomReportingEnabled: zoomReportingEnabled,
              onPhotoZoomActiveChanged: onPhotoZoomActiveChanged,
              onPhotoInteractionStart: onPhotoInteractionStart,
              onPhotoInteractionEnd: onPhotoInteractionEnd,
            ),
          ),
        );
      },
      loading: () => _JinyeCirclePageSkeleton(topPad: topPad),
      error: (_, _) => Center(child: Text(l10n.jinyeDetailLoadFailed)),
    );
  }
}

/// Hanya area foto. Multi-foto = PageView dalam; caption/VN tidak ikut.
class _JinyeCirclePhotoStage extends StatelessWidget {
  const _JinyeCirclePhotoStage({
    required this.jinyeId,
    required this.urls,
    required this.imageIndex,
    this.photoPageController,
    this.onPhotoPageChanged,
    this.photoPagerLocked = false,
    required this.bodyFallback,
    required this.emptyLabel,
    required this.topPad,
    required this.canvasColor,
    required this.textColor,
    this.askLemma,
    required this.zoomReportingEnabled,
    required this.onPhotoZoomActiveChanged,
    required this.onPhotoInteractionStart,
    required this.onPhotoInteractionEnd,
  });

  final String jinyeId;
  final List<String> urls;
  final int imageIndex;
  final PageController? photoPageController;
  final ValueChanged<int>? onPhotoPageChanged;
  final bool photoPagerLocked;
  final String bodyFallback;
  final String emptyLabel;
  final double topPad;
  final Color canvasColor;
  final Color textColor;
  final String? askLemma;
  final bool zoomReportingEnabled;
  final ValueChanged<bool> onPhotoZoomActiveChanged;
  final VoidCallback onPhotoInteractionStart;
  final VoidCallback onPhotoInteractionEnd;

  static Key photoPagerKey(String jinyeId) =>
      ValueKey<String>('jinye-photo-pager:$jinyeId');

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    if (urls.isEmpty) {
      final lemma = askLemma?.trim();
      if (lemma != null && lemma.isNotEmpty) {
        return Padding(
          // Sisakan composer bawah supaya quote tidak ketutup footer.
          padding: EdgeInsets.fromLTRB(16, topPad, 16, 96),
          child: Center(
            child: JinyeAskCenterQuote(
              lemma: lemma,
              onCanvas: true,
              textColor: textColor,
            ),
          ),
        );
      }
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
                  ? textColor.withValues(alpha: 0.55)
                  : textColor,
            ),
          ),
        ),
      );
    }

    final safeIndex = imageIndex.clamp(0, urls.length - 1);
    final usePhotoPager =
        urls.length > 1 &&
        photoPageController != null &&
        onPhotoPageChanged != null;

    if (!usePhotoPager) {
      return ColoredBox(
        color: canvasColor,
        child: _JinyeStoryPhotoFrame(
          key: ValueKey(urls[safeIndex]),
          url: urls[safeIndex],
          zoomReportingEnabled: zoomReportingEnabled,
          onZoomActiveChanged: onPhotoZoomActiveChanged,
          onInteractionStart: onPhotoInteractionStart,
          onInteractionEnd: onPhotoInteractionEnd,
        ),
      );
    }

    return ColoredBox(
      color: canvasColor,
      child: PageView.builder(
        key: photoPagerKey(jinyeId),
        controller: photoPageController,
        onPageChanged: onPhotoPageChanged,
        physics: photoPagerLocked
            ? const NeverScrollableScrollPhysics()
            : const PageScrollPhysics(parent: BouncingScrollPhysics()),
        itemCount: urls.length,
        itemBuilder: (context, i) => _JinyeStoryPhotoFrame(
          key: ValueKey(urls[i]),
          url: urls[i],
          zoomReportingEnabled: zoomReportingEnabled && i == imageIndex,
          onZoomActiveChanged: onPhotoZoomActiveChanged,
          onInteractionStart: onPhotoInteractionStart,
          onInteractionEnd: onPhotoInteractionEnd,
        ),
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

/// Caption, VN, love, dan composer komentar (pola Instagram Stories).
class _JinyeCircleBottomChrome extends StatelessWidget {
  const _JinyeCircleBottomChrome({
    required this.detail,
    required this.isAuth,
    required this.isOwn,
    required this.jinyeId,
    required this.commentController,
    required this.commentFocus,
    required this.commentSending,
    required this.onPromptLogin,
    required this.onCreateJinye,
    required this.onSendComment,
    required this.onSendAnswer,
  });

  final JinyeItem? detail;
  final bool isAuth;
  final bool isOwn;
  final String jinyeId;
  final TextEditingController commentController;
  final FocusNode commentFocus;
  final bool commentSending;
  final VoidCallback onPromptLogin;
  final VoidCallback onCreateJinye;
  final VoidCallback onSendComment;
  final VoidCallback onSendAnswer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final item = detail;
    final urls = item == null ? const <String>[] : _jinyeDisplayImageUrls(item);
    final body = item?.body.trim() ?? '';
    final captionColor = JinyeHexColor.toColor(item?.textColor);
    final showCaption = urls.isNotEmpty && body.isNotEmpty;
    final audio = item?.audio;
    final hasAudio =
        item?.hasAudio == true && (audio?.url.isNotEmpty ?? false);
    final hasContent = showCaption || hasAudio;
    final reactionId = item?.id ?? jinyeId;
    final showReactions = item == null || !item.isPlainRepost;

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
                    fontWeight: FontWeight.w600,
                    color: captionColor,
                    shadows: const [
                      Shadow(color: Color(0x99000000), blurRadius: 8),
                    ],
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
            // Jawaban lengkap ada di halaman detail. Footer circle hanya
            // composer, supaya quote di tengah tidak ketutup.
            if (item?.myAnswer != null) ...[
              JinyeMyAnswerBanner(answer: item!.myAnswer!, onCanvas: true),
              const Gap(12),
            ],
            // Urutan IG Stories: field | love | kirim (kanan).
            // TextField selalu terpasang saat login supaya tap native buka IME
            // (jangan arm/placeholder + requestFocus manual).
            KeyboardDismissExclusion(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        final fieldStyle = theme.typography.body.sm.copyWith(
                          color: Colors.white,
                          height: 1.3,
                        );
                        final hintStyle = fieldStyle.copyWith(
                          color: Colors.white.withValues(alpha: 0.55),
                        );
                        // child= TextField stabil: ListenableBuilder hanya
                        // rebuild dekorasi border, bukan EditableText/IME.
                        return ListenableBuilder(
                          listenable: commentFocus,
                          builder: (context, child) {
                            final active = commentFocus.hasFocus;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              curve: Curves.easeOut,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(
                                  alpha: active ? 0.2 : 0.12,
                                ),
                                borderRadius: BorderRadius.circular(
                                  _kJinyeCircleFooterActionSize / 2,
                                ),
                                border: Border.all(
                                  color: Colors.white.withValues(
                                    alpha: active ? 0.95 : 0.22,
                                  ),
                                  width: active ? 2 : 1,
                                ),
                              ),
                              child: child,
                            );
                          },
                          child: Material(
                            type: MaterialType.transparency,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              child: isAuth
                                  ? Builder(
                                      builder: (context) {
                                        // Jawab arti: multiline auto-grow
                                        // (Enter = baris baru). Komentar
                                        // biasa: Enter kirim.
                                        final isAsk = item?.askLemma != null;
                                        return TextField(
                                          controller: commentController,
                                          focusNode: commentFocus,
                                          enabled: !commentSending,
                                          showCursor: true,
                                          cursorWidth: 2.5,
                                          cursorColor: Colors.white,
                                          enableInteractiveSelection: true,
                                          minLines: 1,
                                          maxLines: isAsk ? 8 : 4,
                                          maxLength: _kJinyeCircleCommentMax,
                                          textInputAction: isAsk
                                              ? TextInputAction.newline
                                              : TextInputAction.send,
                                          keyboardType: isAsk
                                              ? TextInputType.multiline
                                              : TextInputType.text,
                                          textCapitalization:
                                              TextCapitalization.sentences,
                                          onSubmitted: isAsk
                                              ? null
                                              : (_) => onSendComment(),
                                          style: fieldStyle,
                                          decoration: InputDecoration(
                                            isDense: true,
                                            border: InputBorder.none,
                                            counterText: '',
                                            hintText: isAsk
                                                ? l10n.jinyeAskAnswerHint
                                                : l10n.jinyeCircleCommentHint,
                                            // Hint panjang jangan menaikkan
                                            // field kosong jadi 2 baris.
                                            hintMaxLines: 1,
                                            hintStyle: hintStyle,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                              vertical: 10,
                                            ),
                                          ),
                                        );
                                      },
                                    )
                                  : GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: onPromptLogin,
                                      child: SizedBox(
                                        width: double.infinity,
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 10,
                                          ),
                                          child: Text(
                                            l10n.jinyeCircleCommentHint,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: hintStyle,
                                          ),
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  if (showReactions) ...[
                    const Gap(8),
                    JinyeOpReactionsWrap(
                      jinyeId: reactionId,
                      isAuth: isAuth,
                      placement: JinyeOpReactionsPlacement.circleBar,
                      initialSummary: item?.reactionSummary,
                    ),
                  ],
                  if (isOwn) ...[
                    const Gap(8),
                    _CircleFooterIconButton(
                      semanticsLabel: l10n.jinyeCircleCreateNew,
                      onTap: onCreateJinye,
                      child: Icon(
                        FLucideIcons.plus,
                        size: 18,
                        color: Colors.white.withValues(alpha: 0.92),
                      ),
                    ),
                  ],
                  const Gap(8),
                  ListenableBuilder(
                    listenable: commentController,
                    builder: (context, _) {
                      final canSend = isAuth &&
                          !commentSending &&
                          commentController.text.trim().isNotEmpty;
                      return _CircleFooterIconButton(
                        semanticsLabel: item?.askLemma != null
                            ? l10n.jinyeAskCommentCta
                            : l10n.jinyeCommentSend,
                        onTap: canSend
                            ? (item?.askLemma != null
                                ? onSendAnswer
                                : onSendComment)
                            : null,
                        child: commentSending
                            ? const FCircularProgress(size: .sm)
                            : Icon(
                                FLucideIcons.send,
                                size: 18,
                                color: Colors.white.withValues(
                                  alpha: canSend ? 0.92 : 0.35,
                                ),
                              ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Strip kanan tetap (lebar tidak berubah) - gradient lembut + label fade.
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

  static const _stripWidth = 112.0;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final rawProgress = (pull / closeThreshold).clamp(0.0, 1.0);
    final rawReveal = (pull / maxPull).clamp(0.0, 1.0);
    // Curve supaya awal lembut, bukan loncat.
    final progress = Curves.easeOutCubic.transform(rawProgress);
    final reveal = Curves.easeOutCubic.transform(rawReveal);
    final pastThreshold = pull >= closeThreshold;
    final labelOpacity = ((progress - 0.18) / 0.5).clamp(0.0, 1.0);

    return Positioned(
      right: 0,
      top: 0,
      bottom: 0,
      width: _stripWidth,
      child: IgnorePointer(
        child: Semantics(
          label: label,
          child: Stack(
            fit: StackFit.expand,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    stops: const [0.0, 0.4, 1.0],
                    colors: [
                      Colors.black.withValues(alpha: 0),
                      Colors.black.withValues(alpha: 0.18 * reveal),
                      Colors.black.withValues(alpha: 0.5 * reveal),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(top: topPad, right: 12),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Opacity(
                    opacity: reveal.clamp(0.0, 1.0),
                    child: Transform.translate(
                      offset: Offset(18 * (1 - reveal), 0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Transform.scale(
                            scale: 0.88 + progress * 0.14,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(
                                  alpha: 0.08 + progress * 0.14,
                                ),
                                border: Border.all(
                                  color: Colors.white.withValues(
                                    alpha: 0.35 + progress * 0.55,
                                  ),
                                  width: 1.5 + progress * 0.6,
                                ),
                              ),
                              child: SizedBox(
                                width: 46,
                                height: 46,
                                child: Icon(
                                  pastThreshold
                                      ? FLucideIcons.x
                                      : FLucideIcons.chevronRight,
                                  size: pastThreshold ? 18 : 22,
                                  color: Colors.white.withValues(
                                    alpha: 0.75 + progress * 0.25,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const Gap(12),
                          SizedBox(
                            width: _stripWidth - 28,
                            child: Opacity(
                              opacity: labelOpacity,
                              child: Text(
                                label,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                softWrap: true,
                                overflow: TextOverflow.fade,
                                style: theme.typography.body.xs.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  height: 1.25,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tombol aksi footer circle (kirim): lingkaran penuh.
class _CircleFooterIconButton extends StatelessWidget {
  const _CircleFooterIconButton({
    required this.semanticsLabel,
    required this.child,
    this.onTap,
  });

  final String semanticsLabel;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticsLabel,
      child: Material(
        color: Colors.white.withValues(alpha: enabled ? 0.12 : 0.06),
        shape: CircleBorder(
          side: BorderSide(
            color: Colors.white.withValues(alpha: enabled ? 0.28 : 0.14),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: _kJinyeCircleFooterActionSize,
            height: _kJinyeCircleFooterActionSize,
            child: Center(child: child),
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

String _mapCircleCommentDio(DioException error, AppLocalizations l10n) {
  final code = error.response?.data is Map
      ? (error.response!.data as Map)['error_code']
      : null;
  if (code == 'RATE_LIMITED') {
    return jinyeQuotaRateLimitedMessage(error, l10n);
  }
  final msg = error.response?.data is Map
      ? (error.response!.data as Map)['message']
      : null;
  if (msg is String && msg.trim().isNotEmpty) return msg;
  return l10n.jinyeCommentFailed;
}
