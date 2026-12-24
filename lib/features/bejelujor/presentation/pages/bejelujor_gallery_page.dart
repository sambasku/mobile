import 'dart:io';

import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/unexpected_error.dart';
import '../../../../core/widgets/pull_down_dismissible.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/bejelujor_providers.dart';
import '../../domain/bejelujor_models.dart';
import '../widgets/bejelujor_person_sheet.dart';
import '../widgets/bejelujor_tree_overlay_bar.dart';

/// Galeri foto satu silsilah (lokal dulu; Cloudinary untuk online menyusul).
class BejelujorGalleryPage extends ConsumerWidget {
  const BejelujorGalleryPage({super.key, required this.treeId});

  final String treeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final mediaAsync = ref.watch(bejelujorTreeMediaProvider(treeId));
    final graphAsync = ref.watch(bejelujorGraphProvider(treeId));

    return FScaffold(
      header: FHeader.nested(
        title: Text(l10n.bejelujorGalleryTitle),
        prefixes: [
          FHeaderAction.back(
            onPress: () => context.canPop()
                ? context.pop()
                : context.go('/bejelujor/$treeId'),
          ),
        ],
      ),
      child: mediaAsync.when(
        loading: () => const Center(child: FCircularProgress()),
        error: (e, _) => Center(child: Text(safeErrorText(e))),
        data: (items) {
          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.bejelujorGalleryEmpty,
                  textAlign: TextAlign.center,
                  style: context.theme.typography.body.sm.copyWith(
                    color: context.theme.colors.mutedForeground,
                  ),
                ),
              ),
            );
          }
          final unknown = l10n.bejelujorPersonUnknown;
          final graph = graphAsync.asData?.value;
          final persons = {
            for (final p in graph?.persons ?? const <BejelujorPerson>[])
              p.id: p,
          };
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(2, 2, 2, 12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 2,
              crossAxisSpacing: 2,
            ),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final media = items[i];
              final person = media.personId == null
                  ? null
                  : persons[media.personId!];
              return _GalleryTile(
                media: media,
                personLabel: person?.displayLabel(unknown),
                onTap: () => _openLightbox(
                  context,
                  items: items,
                  initialIndex: i,
                  persons: persons,
                  unknownLabel: unknown,
                  onOpenPerson: graph == null
                      ? null
                      : (p) => _openPersonProfile(
                          context,
                          ref,
                          treeId: treeId,
                          graph: graph,
                          person: p,
                        ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _GalleryTile extends StatelessWidget {
  const _GalleryTile({
    required this.media,
    required this.onTap,
    this.personLabel,
  });

  final BejelujorMedia media;
  final String? personLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: personLabel ?? l10n.bejelujorGalleryPhotoSemantics,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.file(
                File(media.localPath),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => ColoredBox(
                  color: context.theme.colors.muted,
                  child: const Icon(FLucideIcons.imageOff, size: 20),
                ),
              ),
              if (media.uploadState == BejelujorMediaUploadState.uploading ||
                  media.uploadState == BejelujorMediaUploadState.failed)
                Positioned(
                  right: 4,
                  top: 4,
                  child: media.uploadState == BejelujorMediaUploadState.uploading
                      ? const FCircularProgress(size: .xs)
                      : Icon(
                          FLucideIcons.cloudOff,
                          size: 14,
                          color: context.theme.colors.destructive,
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _openPersonProfile(
  BuildContext context,
  WidgetRef ref, {
  required String treeId,
  required BejelujorGraphSnapshot graph,
  required BejelujorPerson person,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    enableDrag: true,
    builder: (ctx) {
      final height = MediaQuery.sizeOf(ctx).height;
      final topLimit = BejelujorTreeOverlayBar.totalHeight(ctx);
      final maxFraction = ((height - topLimit) / height).clamp(0.5, 0.95);
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: maxFraction,
        minChildSize: 0.35,
        maxChildSize: maxFraction,
        builder: (sheetCtx, scrollController) => BejelujorPersonSheet(
          treeId: treeId,
          person: person,
          graph: graph,
          allPersons: graph.persons,
          primaryPhotoPath: graph.primaryPhotoByPersonId[person.id],
          birthEvent: graph.personEvent(person.id, BejelujorEventType.birth),
          deathEvent: graph.personEvent(person.id, BejelujorEventType.death),
          spouses: graph.spousesOf(person.id),
          marriages: graph.marriagesOf(person.id),
          contacts: graph.contactsOf(person.id),
          appellations: graph.appellationsOf(person.id),
          personTitles: graph.personTitlesOf(person.id),
          personClans: graph.personClansOf(person.id),
          onChanged: () {
            ref.invalidate(bejelujorGraphProvider(treeId));
            ref.invalidate(bejelujorTreeMediaProvider(treeId));
          },
          scrollController: scrollController,
        ),
      );
    },
  );
}

Future<void> _openLightbox(
  BuildContext context, {
  required List<BejelujorMedia> items,
  required int initialIndex,
  required Map<String, BejelujorPerson> persons,
  required String unknownLabel,
  Future<void> Function(BejelujorPerson person)? onOpenPerson,
}) {
  return Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<void>(
      opaque: false,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.92),
      transitionDuration: const Duration(milliseconds: 180),
      reverseTransitionDuration: const Duration(milliseconds: 150),
      pageBuilder: (context, animation, _) => FadeTransition(
        opacity: animation,
        child: _BejelujorLightbox(
          items: items,
          initialIndex: initialIndex,
          persons: persons,
          unknownLabel: unknownLabel,
          onOpenPerson: onOpenPerson,
        ),
      ),
    ),
  );
}

class _BejelujorLightbox extends StatefulWidget {
  const _BejelujorLightbox({
    required this.items,
    required this.initialIndex,
    required this.persons,
    required this.unknownLabel,
    this.onOpenPerson,
  });

  final List<BejelujorMedia> items;
  final int initialIndex;
  final Map<String, BejelujorPerson> persons;
  final String unknownLabel;
  final Future<void> Function(BejelujorPerson person)? onOpenPerson;

  @override
  State<_BejelujorLightbox> createState() => _BejelujorLightboxState();
}

class _BejelujorLightboxState extends State<_BejelujorLightbox> {
  static const _zoomEpsilon = 1.01;

  late final PageController _pages;
  late final TransformationController _transform;
  late int _index;
  bool _zoomed = false;
  double _pullDy = 0;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, widget.items.length - 1);
    _pages = PageController(initialPage: _index);
    _transform = TransformationController()..addListener(_onTransform);
  }

  @override
  void dispose() {
    _transform.removeListener(_onTransform);
    _transform.dispose();
    _pages.dispose();
    super.dispose();
  }

  void _onTransform() {
    final next = _transform.value.getMaxScaleOnAxis() > _zoomEpsilon;
    if (next == _zoomed) return;
    setState(() => _zoomed = next);
  }

  void _resetZoom() {
    _transform.value = Matrix4.identity();
    if (_zoomed) setState(() => _zoomed = false);
  }

  void _close() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final media = widget.items[_index];
    final person = media.personId == null
        ? null
        : widget.persons[media.personId!];
    final caption = media.caption?.trim();
    final subtitle = [
      if (person != null) person.displayLabel(widget.unknownLabel),
      if (caption != null && caption.isNotEmpty) caption,
    ].join(' · ');

    return Material(
      type: MaterialType.transparency,
      child: SafeArea(
        child: PullDownDismissible(
          enabled: !_zoomed,
          onDismiss: _close,
          onPullChanged: (dy) {
            if (_pullDy == dy) return;
            setState(() => _pullDy = dy);
          },
          child: Stack(
            children: [
              PageView.builder(
                controller: _pages,
                itemCount: widget.items.length,
                physics: _pullDy > 0 || _zoomed
                    ? const NeverScrollableScrollPhysics()
                    : null,
                onPageChanged: (i) {
                  _resetZoom();
                  setState(() => _index = i);
                },
                itemBuilder: (context, i) {
                  final item = widget.items[i];
                  // Satu TransformationController hanya di halaman aktif.
                  return InteractiveViewer(
                    transformationController: i == _index ? _transform : null,
                    minScale: 1,
                    maxScale: 5,
                    child: Center(
                      child: Image.file(
                        File(item.localPath),
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const Icon(
                          FLucideIcons.imageOff,
                          color: Colors.white54,
                          size: 48,
                        ),
                      ),
                    ),
                  );
                },
              ),
              Positioned(
                top: 4,
                left: 4,
                child: IconButton(
                  tooltip: l10n.commonBack,
                  onPressed: _close,
                  style: IconButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.black38,
                  ),
                  icon: const Icon(FLucideIcons.x, size: 20),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 12,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    if (person != null && widget.onOpenPerson != null) ...[
                      if (subtitle.isNotEmpty) const SizedBox(height: 10),
                      FButton(
                        variant: FButtonVariant.secondary,
                        onPress: () async {
                          final open = widget.onOpenPerson!;
                          _close();
                          await open(person);
                        },
                        child: Text(l10n.bejelujorOpenPersonProfile),
                      ),
                    ],
                    if (widget.items.length > 1) ...[
                      const SizedBox(height: 8),
                      Text(
                        '${_index + 1} / ${widget.items.length}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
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
