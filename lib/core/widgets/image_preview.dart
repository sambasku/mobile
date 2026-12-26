import 'dart:async';

import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/widgets/interaction_motion.dart';
import '../../features/auth/presentation/providers/auth_status_providers.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/entity_comments/entity_comment.dart';
import '../../shared/entity_comments/entity_comment_providers.dart';
import '../../shared/entity_comments/entity_comments_section.dart';
import '../../shared/entity_comments/photo_love_api.dart';
import '../../shared/entity_comments/photo_love_providers.dart';
import '../../shared/widgets/cached_network_image_with_fallback.dart';
import '../../shared/widgets/image_placeholder_256.dart';
import '../../shared/widgets/image_credit.dart';
import '../haptics/app_haptics.dart';
import '../models/image_attribution.dart';
import '../services/analytics_service.dart';
import '../utils/format_number.dart';
import '../utils/display_image_url.dart';
import 'pull_down_dismissible.dart';

/// Path aset Flutter (`assets/...`), bukan URL jaringan.
bool isLocalAssetImagePath(String path) => path.trim().startsWith('assets/');

/// URL jaringan atau aset lokal yang bisa dibuka di [showImagePreview].
String? previewableMediaSrc({String? url, String? asset}) {
  final network = url?.trim();
  if (network != null && network.isNotEmpty) return network;
  final local = asset?.trim();
  if (local != null && local.isNotEmpty) return local;
  return null;
}

/// Buka preview fullscreen dengan pinch-zoom.
///
/// [urls] boleh satu atau banyak; [initialIndex] memilih halaman awal.
/// [credits] sejajar dengan [urls] (null = tanpa kredit).
/// [photoKeys] sejajar dengan [urls]: `<kind>/<ref>` foto untuk komentar/love;
/// null = foto tanpa interaksi (poster, dll).
/// Dipakai lintas fitur (detail kata, kontribusi, dll.).
Future<void> showImagePreview(
  BuildContext context, {
  required List<String> urls,
  List<ImageAttribution?> credits = const [],
  List<String?> photoKeys = const [],
  int initialIndex = 0,
}) {
  final keep = [
    for (var i = 0; i < urls.length; i++)
      if (urls[i].trim().isNotEmpty) i,
  ];
  final cleaned = [for (final i in keep) urls[i]];
  if (cleaned.isEmpty) return Future.value();

  final index = initialIndex.clamp(0, cleaned.length - 1);
  final reduced = MediaQuery.disableAnimationsOf(context);
  return Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<void>(
      opaque: false,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.92),
      transitionDuration: reduced ? Duration.zero : AppMotion.change,
      reverseTransitionDuration: reduced ? Duration.zero : AppMotion.release,
      transitionsBuilder: AppMotion.previewTransition,
      pageBuilder: (context, animation, _) => ImagePreview(
        urls: cleaned,
        credits: [for (final i in keep) i < credits.length ? credits[i] : null],
        photoKeys: [
          for (final i in keep) i < photoKeys.length ? photoKeys[i] : null,
        ],
        initialIndex: index,
      ),
    ),
  );
}

/// Preview gambar fullscreen + pinch/pan zoom (`InteractiveViewer`).
/// Multi-URL → swipe horizontal antar gambar.
class ImagePreview extends ConsumerStatefulWidget {
  const ImagePreview({
    super.key,
    required this.urls,
    this.credits = const [],
    this.photoKeys = const [],
    this.initialIndex = 0,
  });

  final List<String> urls;
  final List<ImageAttribution?> credits;
  final List<String?> photoKeys;
  final int initialIndex;

  @override
  ConsumerState<ImagePreview> createState() => _ImagePreviewState();
}

class _ImagePreviewState extends ConsumerState<ImagePreview> {
  late final PageController _pageController;
  late int _index;
  bool _photoPinchZoomed = false;
  bool _photoGestureLocked = false;
  double _pullDy = 0;

  bool get _pullEnabled => !_photoPinchZoomed && !_photoGestureLocked;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, widget.urls.length - 1);
    _pageController = PageController(initialPage: _index);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(photoLoveCacheProvider.notifier).prefetch(widget.photoKeys);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _close() => Navigator.of(context).pop();

  void _onZoomActiveChanged(bool zoomed) {
    if (_photoPinchZoomed == zoomed) return;
    setState(() => _photoPinchZoomed = zoomed);
  }

  void _onInteractionStart() {
    if (_photoGestureLocked) return;
    setState(() => _photoGestureLocked = true);
  }

  void _onInteractionEnd() {
    if (!_photoGestureLocked) return;
    setState(() => _photoGestureLocked = false);
  }

  @override
  Widget build(BuildContext context) {
    final multi = widget.urls.length > 1;
    final credit = _index < widget.credits.length
        ? widget.credits[_index]
        : null;
    final photoKey = _index < widget.photoKeys.length
        ? widget.photoKeys[_index]
        : null;

    return Material(
      type: MaterialType.transparency,
      child: SafeArea(
        child: PullDownDismissible(
          enabled: _pullEnabled,
          onDismiss: _close,
          onPullChanged: (dy) {
            if (_pullDy == dy) return;
            setState(() => _pullDy = dy);
          },
          child: Stack(
            children: [
              PageView.builder(
                controller: _pageController,
                itemCount: widget.urls.length,
                physics: _pullDy > 0 || !_pullEnabled
                    ? const NeverScrollableScrollPhysics()
                    : null,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) => _ZoomableNetworkImage(
                  url: widget.urls[i],
                  onZoomActiveChanged: _onZoomActiveChanged,
                  onInteractionStart: _onInteractionStart,
                  onInteractionEnd: _onInteractionEnd,
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: Material(
                  color: Colors.black.withValues(alpha: 0.5),
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: IconButton(
                    tooltip: AppLocalizations.of(context).commonClose,
                    onPressed: _close,
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
              // Satu kolom bawah: kredit di atas, lalu baris aksi + penghitung.
              // Tanpa offset `bottom` terpisah per elemen supaya tak tumpang
              // tindih (kredit panjang, text scale besar).
              Positioned(
                left: 12,
                right: 12,
                bottom: 8,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (credit != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Center(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              child: ImageCredit(
                                attribution: credit,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (photoKey != null || multi)
                      Row(
                        children: [
                          if (photoKey != null) ...[
                            _PhotoLoveButton(
                              key: ValueKey(photoKey),
                              photoKey: photoKey,
                            ),
                            const SizedBox(width: 10),
                            _PhotoCommentButton(photoKey: photoKey),
                          ],
                          if (multi)
                            Expanded(
                              child: Text(
                                '${formatRibuan(_index + 1)} / ${formatRibuan(widget.urls.length)}',
                                textAlign: photoKey != null
                                    ? TextAlign.end
                                    : TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ZoomableNetworkImage extends StatelessWidget {
  const _ZoomableNetworkImage({
    required this.url,
    this.onZoomActiveChanged,
    this.onInteractionStart,
    this.onInteractionEnd,
  });

  final String url;
  final ValueChanged<bool>? onZoomActiveChanged;
  final VoidCallback? onInteractionStart;
  final VoidCallback? onInteractionEnd;

  @override
  Widget build(BuildContext context) {
    final asset = isLocalAssetImagePath(url);
    return ZoomableNetworkImage(
      imageUrl: asset ? url : (displayImageUrl(url, width: 1200) ?? url),
      fallbackUrl: url,
      onZoomActiveChanged: onZoomActiveChanged,
      onInteractionStart: onInteractionStart,
      onInteractionEnd: onInteractionEnd,
      fallback: const Icon(
        Icons.broken_image_outlined,
        color: Colors.white54,
        size: 48,
      ),
    );
  }
}

/// Pinch zoom in/out + pan (`InteractiveViewer`).
class ZoomableNetworkImage extends StatefulWidget {
  const ZoomableNetworkImage({
    super.key,
    required this.imageUrl,
    this.fallbackUrl,
    this.fit = BoxFit.contain,
    this.showLoadingSpinner = true,
    this.onZoomActiveChanged,
    this.onInteractionStart,
    this.onInteractionEnd,
    this.zoomReportingEnabled = true,
    this.fallback,
  });

  final String imageUrl;
  final String? fallbackUrl;
  final BoxFit fit;
  final bool showLoadingSpinner;
  final ValueChanged<bool>? onZoomActiveChanged;
  final VoidCallback? onInteractionStart;
  final VoidCallback? onInteractionEnd;
  final bool zoomReportingEnabled;
  final Widget? fallback;

  @override
  State<ZoomableNetworkImage> createState() => _ZoomableNetworkImageState();
}

class _ZoomableNetworkImageState extends State<ZoomableNetworkImage> {
  static const _zoomEpsilon = 1.01;

  late final TransformationController _controller;
  bool _zoomed = false;
  bool _notifiedMultiTouchInteraction = false;

  @override
  void initState() {
    super.initState();
    _controller = TransformationController()..addListener(_onTransform);
  }

  @override
  void didUpdateWidget(covariant ZoomableNetworkImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.zoomReportingEnabled && oldWidget.zoomReportingEnabled) {
      _resetZoom(notify: true);
    } else if (!widget.zoomReportingEnabled) {
      _resetZoom(notify: false);
    }
    if (oldWidget.imageUrl != widget.imageUrl) {
      _notifiedMultiTouchInteraction = false;
      _resetZoom(notify: widget.zoomReportingEnabled);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onTransform);
    _controller.dispose();
    super.dispose();
  }

  void _onTransform() {
    final scale = _controller.value.getMaxScaleOnAxis();
    final next = scale > _zoomEpsilon;
    if (next == _zoomed) return;
    setState(() => _zoomed = next);
    if (widget.zoomReportingEnabled) {
      widget.onZoomActiveChanged?.call(next);
    }
  }

  void _resetZoom({required bool notify}) {
    _notifiedMultiTouchInteraction = false;
    _controller.value = Matrix4.identity();
    if (!_zoomed) return;
    setState(() => _zoomed = false);
    if (notify) widget.onZoomActiveChanged?.call(false);
  }

  void _notifyMultiTouchInteraction() {
    if (_notifiedMultiTouchInteraction) return;
    _notifiedMultiTouchInteraction = true;
    widget.onInteractionStart?.call();
  }

  void _handleInteractionStart(ScaleStartDetails details) {
    if (!widget.zoomReportingEnabled) return;
    if (details.pointerCount >= 2) _notifyMultiTouchInteraction();
  }

  void _handleInteractionUpdate(ScaleUpdateDetails details) {
    if (!widget.zoomReportingEnabled) return;
    if (details.pointerCount < 2) return;
    _notifyMultiTouchInteraction();
  }

  void _handleInteractionEnd(ScaleEndDetails _) {
    if (!widget.zoomReportingEnabled) return;
    if (!_notifiedMultiTouchInteraction) return;
    _notifiedMultiTouchInteraction = false;
    widget.onInteractionEnd?.call();
  }

  @override
  Widget build(BuildContext context) {
    return InteractiveViewer(
      transformationController: _controller,
      minScale: 1,
      maxScale: 5,
      panEnabled: _zoomed,
      onInteractionStart: _handleInteractionStart,
      onInteractionUpdate: _handleInteractionUpdate,
      onInteractionEnd: _handleInteractionEnd,
      child: SizedBox.expand(
        child: isLocalAssetImagePath(widget.imageUrl)
            ? Image.asset(
                widget.imageUrl,
                fit: widget.fit,
                errorBuilder: (_, _, _) =>
                    widget.fallback ?? const ImagePlaceholder256(),
              )
            : CachedNetworkImageWithFallback(
                imageUrl: widget.imageUrl,
                fallbackUrl: widget.fallbackUrl ?? widget.imageUrl,
                fit: widget.fit,
                showLoadingSpinner: widget.showLoadingSpinner,
                fallback: widget.fallback ?? const ImagePlaceholder256(),
              ),
      ),
    );
  }
}

/// Tombol love foto + jumlah. Optimistic toggle.
class _PhotoLoveButton extends ConsumerStatefulWidget {
  const _PhotoLoveButton({super.key, required this.photoKey});

  final String photoKey;

  @override
  ConsumerState<_PhotoLoveButton> createState() => _PhotoLoveButtonState();
}

class _PhotoLoveButtonState extends ConsumerState<_PhotoLoveButton> {
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(photoLoveCacheProvider.notifier).ensureLoaded(widget.photoKey);
    });
  }

  Future<void> _promptLogin() async {
    final l10n = AppLocalizations.of(context);
    final goLogin = await showModalBottomSheet<bool>(
      context: context,
      sheetAnimationStyle: AppMotion.sheet(context),
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        top: false,
        child: FTileGroup(
          children: [
            FTile(
              title: Text(l10n.photoLoveLoginTitle),
              subtitle: Text(l10n.photoLoveLoginBody),
            ),
            FTile(
              title: Text(l10n.authLoginAction),
              onPress: () => Navigator.pop(ctx, true),
            ),
            FTile(
              title: Text(l10n.authLater),
              onPress: () => Navigator.pop(ctx, false),
            ),
          ],
        ),
      ),
    );
    if (goLogin == true && mounted) context.push('/login');
  }

  Future<void> _onTap() async {
    if (_busy) return;
    final authed = ref.read(authStatusProvider).value?.isAuth == true;
    if (!authed) {
      await _promptLogin();
      return;
    }
    // Layar bisa beralih foto sebelum respons tiba.
    final photoKey = widget.photoKey;
    final current =
        ref.read(photoLoveCacheProvider)[photoKey] ??
        const PhotoLoveState(count: 0, lovedByMe: false);
    // Samakan reaksi: getar hanya saat love, diam saat unreact.
    if (!current.lovedByMe) AppHaptics.light();
    final optimistic = PhotoLoveState(
      count: current.lovedByMe
          ? (current.count > 0 ? current.count - 1 : 0)
          : current.count + 1,
      lovedByMe: !current.lovedByMe,
    );
    final cache = ref.read(photoLoveCacheProvider.notifier);
    cache.setLocal(photoKey, optimistic);
    setState(() => _busy = true);
    try {
      final saved = await cache.toggle(
        photoKey,
        currentlyLoved: current.lovedByMe,
      );
      unawaited(AnalyticsService.instance.logPhotoLoveToggle(saved.lovedByMe));
    } catch (_) {
      cache.setLocal(photoKey, current);
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        showFToast(context: context, title: Text(l10n.photoLoveToggleFailed));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final state = ref.watch(
      photoLoveCacheProvider.select((cache) => cache[widget.photoKey]),
    );
    final loved = state?.lovedByMe ?? false;
    final count = state?.count ?? 0;
    return Semantics(
      button: true,
      label: l10n.photoLoveSemantics(formatRibuan(count), loved ? '1' : '0'),
      child: Material(
        color: theme.colors.background.withValues(alpha: 0.92),
        elevation: 2,
        shadowColor: Colors.black26,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: _busy ? null : _onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SelectionPop(
                  selected: state?.lovedByMe,
                  child: Icon(
                    FLucideIcons.heart,
                    size: 20,
                    color: loved
                        ? theme.colors.destructive
                        : theme.colors.mutedForeground,
                  ),
                ),
                Positioned(
                  right: 2,
                  bottom: 2,
                  child: AnimatedCount(
                    label: count > 0 ? formatRibuan(count) : '',
                    style: TextStyle(
                      color: theme.colors.foreground,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      height: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol komentar foto + jumlah (#387). Buka sheet komentar seragam.
class _PhotoCommentButton extends ConsumerWidget {
  const _PhotoCommentButton({required this.photoKey});

  final String photoKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final key = EntityCommentListKey(EntityCommentTarget.photo, photoKey);
    final count =
        ref
            .watch(entityCommentListControllerProvider(key))
            .value
            ?.totalLoadedCount ??
        0;
    return Semantics(
      button: true,
      label: l10n.photoCommentsOpen,
      child: Material(
        color: Colors.black.withValues(alpha: 0.55),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => showEntityCommentsSheet(
            context,
            target: EntityCommentTarget.photo,
            entityId: photoKey,
          ),
          child: SizedBox(
            width: 44,
            height: 44,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(
                  FLucideIcons.messageSquare,
                  size: 20,
                  color: Colors.white,
                ),
                Positioned(
                  right: 2,
                  bottom: 2,
                  child: AnimatedCount(
                    label: count > 0 ? formatRibuan(count) : '',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      height: 1,
                      shadows: [
                        Shadow(color: Color(0xCC000000), blurRadius: 4),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
