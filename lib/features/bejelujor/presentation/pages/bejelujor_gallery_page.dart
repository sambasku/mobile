import 'dart:io';

import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/bejelujor_providers.dart';
import '../../domain/bejelujor_models.dart';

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
        error: (e, _) => Center(child: Text(e.toString())),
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
          final persons = {
            for (final p
                in graphAsync.asData?.value.persons ??
                    const <BejelujorPerson>[])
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

Future<void> _openLightbox(
  BuildContext context, {
  required List<BejelujorMedia> items,
  required int initialIndex,
  required Map<String, BejelujorPerson> persons,
  required String unknownLabel,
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
  });

  final List<BejelujorMedia> items;
  final int initialIndex;
  final Map<String, BejelujorPerson> persons;
  final String unknownLabel;

  @override
  State<_BejelujorLightbox> createState() => _BejelujorLightboxState();
}

class _BejelujorLightboxState extends State<_BejelujorLightbox> {
  late final PageController _pages;
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, widget.items.length - 1);
    _pages = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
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
        child: Stack(
          children: [
            PageView.builder(
              controller: _pages,
              itemCount: widget.items.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) {
                final item = widget.items[i];
                return InteractiveViewer(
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
            if (subtitle.isNotEmpty)
              Positioned(
                left: 16,
                right: 16,
                bottom: widget.items.length > 1 ? 40 : 16,
                child: Text(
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
              ),
            if (widget.items.length > 1)
              Positioned(
                left: 16,
                right: 16,
                bottom: 12,
                child: Text(
                  '${_index + 1} / ${widget.items.length}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
