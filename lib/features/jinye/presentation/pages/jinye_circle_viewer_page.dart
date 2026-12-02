import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart'
    show Brightness, Color, Theme, showModalBottomSheet;
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/theme/f_colors_x.dart';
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
import '../../../user_profile/user_profile_router.dart';
import '../../data/jinye_providers.dart';
import '../../domain/jinye_models.dart';
import '../../jinye_router.dart';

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

class _JinyeCircleViewerPageState extends ConsumerState<JinyeCircleViewerPage> {
  late final PageController _pageController;
  late int _index;

  /// Index foto dalam Jinye aktif (pola IG Stories).
  int _imageIndex = 0;
  Timer? _seenTimer;
  String? _lastSeenId;

  /// Offset tarik ke bawah untuk dismiss.
  double _pullDy = 0;

  List<JinyeCircleViewerEntry> get _entries => widget.args.entries;

  void _onPullUpdate(DragUpdateDetails details) {
    final dy = details.delta.dy;
    if (dy == 0) return;
    // Swipe turun mulai terdengar = stop audio dulu.
    if (_pullDy == 0 && dy > 0) _stopAudio();
    setState(() {
      _pullDy = (_pullDy + dy).clamp(0.0, 420.0);
    });
  }

  void _onPullEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final shouldClose = _pullDy > 72 || velocity > 700;
    if (shouldClose) {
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
    _pageController.dispose();
    super.dispose();
  }

  void _stopAudio() {
    unawaited(ref.read(threadAudioPlayerProvider.notifier).stop());
  }

  Future<void> _closeViewer() async {
    _stopAudio();
    await _flushSeenForIndex(_index);
    if (mounted) Navigator.of(context).pop();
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
      _stopAudio();
      unawaited(
        _flushSeenForIndex(_index).whenComplete(() {
          if (mounted) Navigator.of(context).pop();
        }),
      );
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
      return FScaffold(child: Center(child: Text(l10n.jinyeDetailLoadFailed)));
    }
    final entry = _entries[_index];
    final auth = ref.watch(authStatusProvider).value;
    final isAuth = auth?.isAuth == true;
    final isOwn =
        isAuth &&
        widget.args.authUserId != null &&
        widget.args.authUserId == entry.userId;
    // Watch detail supaya segmen progress ikut rebuild saat foto selesai load.
    final currentDetail = ref
        .watch(jinyeDetailProvider(entry.jinyeId))
        .asData
        ?.value;
    final frameCount = _jinyeFrameCount(currentDetail);
    final imageIndex = _imageIndex.clamp(0, frameCount - 1);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final topPad = MediaQuery.paddingOf(context).top + 52;
    // Footer chip ~40px + gap ke konten.
    final bottomPad = bottomInset + 48;

    // GestureDetector induk mengklaim vertical drag (onVerticalDragStart
    // wajib ada) supaya menang arena vs PageView horizontal. Seluruh UI
    // ikut Transform supaya swipe turun terasa dari area mana pun.
    return StopThreadAudioOnLeave(
      child: FScaffold(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onVerticalDragStart: (_) {},
          onVerticalDragUpdate: _onPullUpdate,
          onVerticalDragEnd: _onPullEnd,
          onVerticalDragCancel: () => setState(() => _pullDy = 0),
          onTapUp: (event) {
            if (_pullDy > 16) return;
            final width = MediaQuery.sizeOf(context).width;
            if (event.localPosition.dx < width * 0.35) {
              _prev();
            } else {
              _next();
            }
          },
          child: Transform.translate(
            offset: Offset(0, _pullDy),
            child: Opacity(
              opacity: (1 - (_pullDy / 360)).clamp(0.4, 1.0),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _entries.length,
                      onPageChanged: _onPageChanged,
                      physics: _pullDy > 0
                          ? const NeverScrollableScrollPhysics()
                          : const BouncingScrollPhysics(
                              parent: PageScrollPhysics(),
                            ),
                      itemBuilder: (context, pageIndex) {
                        final pageEntry = _entries[pageIndex];
                        return _JinyeCirclePageBody(
                          jinyeId: pageEntry.jinyeId,
                          topPad: topPad,
                          bottomPad: bottomPad,
                          imageIndex: pageIndex == _index ? imageIndex : 0,
                        );
                      },
                    ),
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
                          children: [
                            Expanded(
                              child: _ProfileChrome(
                                displayName:
                                    entry.displayName ?? l10n.jinyeDetailTitle,
                                avatarUrl: entry.avatarUrl,
                                username: entry.username,
                                userId: entry.userId,
                                semanticsLabel: l10n.profileViewPublic,
                              ),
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
                    left: 10,
                    right: 10,
                    bottom: bottomInset + 8,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _FooterChip(
                          icon: FLucideIcons.maximize2,
                          semanticsLabel: l10n.jinyeCircleViewJinye,
                          onTap: () {
                            _stopAudio();
                            context.push(JinyeRouter.detailPath(entry.jinyeId));
                          },
                        ),
                        const Gap(12),
                        _FooterChip(
                          icon: FLucideIcons.messageSquare,
                          semanticsLabel: l10n.jinyeCircleComment,
                          onTap: () {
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
                        ),
                        if (isOwn) ...[
                          const Gap(12),
                          _FooterChip(
                            icon: FLucideIcons.plus,
                            semanticsLabel: l10n.jinyeCircleCreateNew,
                            onTap: () {
                              if (!isAuth) {
                                context.push('/login');
                                return;
                              }
                              _stopAudio();
                              context.push(JinyeRouter.create.path);
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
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
    required this.bottomPad,
    required this.imageIndex,
  });

  final String jinyeId;
  final double topPad;
  final double bottomPad;
  final int imageIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final detailAsync = ref.watch(jinyeDetailProvider(jinyeId));

    return detailAsync.when(
      data: (detail) {
        final urls = _jinyeDisplayImageUrls(detail);
        final body = detail.body.trim();
        final audio = detail.audio;
        // Ganti frame (tap kiri/kanan) HANYA ganti foto.
        // Caption + VN di luar slot foto - props tetap, tidak ikut imageIndex.
        return ColoredBox(
          color: theme.colors.background,
          child: Padding(
            padding: EdgeInsets.fromLTRB(12, topPad, 12, bottomPad),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _JinyeCirclePhotoStage(
                    urls: urls,
                    imageIndex: imageIndex,
                    bodyFallback: body,
                    emptyLabel: l10n.jinyePreviewEmpty,
                  ),
                ),
                _JinyeCircleCaptionAudio(
                  key: ValueKey('chrome-${detail.id}'),
                  showCaption: urls.isNotEmpty && body.isNotEmpty,
                  body: body,
                  audioUrl: detail.hasAudio ? audio?.url : null,
                  audioId: 'jinye:${detail.id}',
                  durationMs: audio?.durationMs,
                ),
              ],
            ),
          ),
        );
      },
      loading: () =>
          _JinyeCirclePageSkeleton(topPad: topPad, bottomPad: bottomPad),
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
  });

  final List<String> urls;
  final int imageIndex;
  final String bodyFallback;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    if (urls.isEmpty) {
      final text = bodyFallback.isNotEmpty ? bodyFallback : emptyLabel;
      return Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: theme.typography.body.sm.copyWith(
            height: 1.35,
            fontWeight: FontWeight.w600,
            color: bodyFallback.isEmpty ? theme.colors.mutedForeground : null,
          ),
        ),
      );
    }

    final safeIndex = imageIndex.clamp(0, urls.length - 1);
    // IndexedStack: semua foto tetap di pohon - ganti index tanpa reload
    // caption/audio di bawah, dan tanpa flash loading tiap tap.
    // Slot tetap 3:4 (layout stabil); contain = penuh tanpa crop, letterbox
    // diisi warna muted.
    return Center(
      child: AspectRatio(
        aspectRatio: 3 / 4,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: ColoredBox(
            color: theme.colors.secondary,
            child: IndexedStack(
              index: safeIndex,
              sizing: StackFit.expand,
              children: [
                for (final url in urls)
                  CachedNetworkImageWithFallback(
                    key: ValueKey(url),
                    imageUrl: displayImageUrl(url, width: 1200) ?? url,
                    fallbackUrl: url,
                    fit: BoxFit.contain,
                    showLoadingSpinner: true,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Caption + VN tetap untuk satu Jinye. Tidak menerima [imageIndex].
class _JinyeCircleCaptionAudio extends StatelessWidget {
  const _JinyeCircleCaptionAudio({
    super.key,
    required this.showCaption,
    required this.body,
    required this.audioUrl,
    required this.audioId,
    required this.durationMs,
  });

  final bool showCaption;
  final String body;
  final String? audioUrl;
  final String audioId;
  final int? durationMs;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showCaption) ...[
          const Gap(8),
          Text(
            body,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: theme.typography.body.xs.copyWith(height: 1.3),
          ),
        ],
        if (audioUrl != null && audioUrl!.isNotEmpty) ...[
          const Gap(10),
          ThreadAudioPlayer(
            key: ValueKey(audioId),
            url: audioUrl!,
            audioId: audioId,
            durationMs: durationMs,
          ),
        ],
      ],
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
  const _JinyeCirclePageSkeleton({
    required this.topPad,
    required this.bottomPad,
  });

  final double topPad;
  final double bottomPad;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.theme.colors.background,
      child: Padding(
        padding: EdgeInsets.fromLTRB(12, topPad, 12, bottomPad),
        child: Skeletonizer(
          enabled: true,
          effect: _jinyeCircleShimmer(context),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: Bone(width: double.infinity)),
              Gap(8),
              Bone(width: 220, height: 12),
              Gap(4),
              Bone(width: 160, height: 12),
            ],
          ),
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
    this.userId,
  });

  final String displayName;
  final String? avatarUrl;
  final String? username;
  final String? userId;
  final String semanticsLabel;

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
            UserAvatar(
              name: displayName,
              imageUrl: avatarUrl,
              size: 26,
              userId: userId,
              username: username,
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
                  color: canOpen
                      ? theme.colors.primary
                      : theme.colors.foreground,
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
    final theme = context.theme;
    return Semantics(
      button: true,
      label: semanticsLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, size: 20, color: theme.colors.foreground),
        ),
      ),
    );
  }
}

/// Chip aksi footer circle: ikon saja, label lewat semantics.
class _FooterChip extends StatelessWidget {
  const _FooterChip({
    required this.icon,
    required this.onTap,
    required this.semanticsLabel,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Semantics(
      button: true,
      label: semanticsLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colors.background.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: theme.colors.border),
          ),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Icon(icon, size: 18, color: theme.colors.foreground),
          ),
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
    final theme = context.theme;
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
                      ? theme.colors.success
                      : theme.colors.muted,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
