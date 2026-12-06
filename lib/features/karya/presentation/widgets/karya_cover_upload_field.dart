import 'dart:io';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/display_image_url.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/attachment_images_field.dart';
import '../../../../shared/widgets/cached_network_image_with_fallback.dart';
import '../../../../shared/widgets/image_crop_page.dart';

/// Sampul/poster karya di form usul: hero centered, tap untuk unggah atau ganti.
class KaryaCoverUploadField extends StatefulWidget {
  const KaryaCoverUploadField({
    super.key,
    required this.isFilm,
    required this.busy,
    required this.images,
    required this.onChanged,
    required this.upload,
    this.hint,
  });

  final bool isFilm;
  final bool busy;
  final List<AttachmentImageSlot> images;
  final ValueChanged<List<AttachmentImageSlot>> onChanged;
  final AttachmentUploadFn upload;
  final String? hint;

  static const double _musicSize = 200;
  static const double _filmWidth = 160;
  static const double _filmHeight = 240;

  @override
  State<KaryaCoverUploadField> createState() => _KaryaCoverUploadFieldState();
}

class _KaryaCoverUploadFieldState extends State<KaryaCoverUploadField> {
  final _fieldKey = GlobalKey<AttachmentImagesFieldState>();

  CropAspectRatio get _lockedRatio => widget.isFilm
      ? const CropAspectRatio(label: '2:3', ratio: 2 / 3)
      : kCropAspectRatioSquare;

  double get _width =>
      widget.isFilm ? KaryaCoverUploadField._filmWidth : KaryaCoverUploadField._musicSize;

  double get _height => widget.isFilm
      ? KaryaCoverUploadField._filmHeight
      : KaryaCoverUploadField._musicSize;

  void _openPicker() {
    if (widget.busy) return;
    _fieldKey.currentState?.openPicker();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final slot = widget.images.isNotEmpty ? widget.images.first : null;
    final uploadLabel = widget.isFilm
        ? l10n.karyaFormUploadCoverFilm
        : l10n.karyaFormUploadCoverMusic;

    Widget hero;
    if (slot == null) {
      hero = _EmptyPlaceholder(
        width: _width,
        height: _height,
        label: uploadLabel,
        onTap: _openPicker,
        enabled: !widget.busy,
      );
    } else {
      hero = _CoverPreview(
        slot: slot,
        width: _width,
        height: _height,
        onTap: _openPicker,
        enabled: !widget.busy,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: hero),
        if ((widget.hint ?? '').isNotEmpty) ...[
          const Gap(8),
          Text(
            widget.hint!,
            textAlign: TextAlign.center,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
              fontSize: 12,
            ),
          ),
        ],
        Offstage(
          child: AttachmentImagesField(
            key: _fieldKey,
            busy: widget.busy,
            maxImages: 1,
            maxSizeMb: 5,
            lockedAspectRatio: _lockedRatio,
            images: widget.images,
            onChanged: widget.onChanged,
            upload: widget.upload,
          ),
        ),
      ],
    );
  }
}

class _EmptyPlaceholder extends StatelessWidget {
  const _EmptyPlaceholder({
    required this.width,
    required this.height,
    required this.label,
    required this.onTap,
    required this.enabled,
  });

  final double width;
  final double height;
  final String label;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: width,
          height: height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.colors.border),
              color: theme.colors.secondary,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  FLucideIcons.imagePlus,
                  size: 28,
                  color: theme.colors.mutedForeground,
                ),
                const Gap(8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: theme.typography.body.sm.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colors.foreground,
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

class _CoverPreview extends StatelessWidget {
  const _CoverPreview({
    required this.slot,
    required this.width,
    required this.height,
    required this.onTap,
    required this.enabled,
  });

  final AttachmentImageSlot slot;
  final double width;
  final double height;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final networkUrl = slot.uploaded?.url;

    Widget image;
    if (slot.uploading) {
      image = const Center(child: FCircularProgress(size: .md));
    } else if (slot.localPath.isNotEmpty) {
      image = Image.file(
        File(slot.localPath),
        fit: BoxFit.cover,
        width: width,
        height: height,
        errorBuilder: (_, _, _) => Icon(
          FLucideIcons.image,
          color: theme.colors.mutedForeground,
        ),
      );
    } else if (networkUrl != null && networkUrl.isNotEmpty) {
      image = CachedNetworkImageWithFallback(
        imageUrl: displayImageUrl(networkUrl, width: 512) ?? networkUrl,
        fallbackUrl: networkUrl,
        fit: BoxFit.cover,
      );
    } else {
      image = Icon(FLucideIcons.image, color: theme.colors.mutedForeground);
    }

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: width,
            height: height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                image,
                if (slot.error)
                  ColoredBox(
                    color: theme.colors.destructive.withValues(alpha: 0.85),
                    child: Center(
                      child: Icon(
                        FLucideIcons.circleAlert,
                        color: theme.colors.destructiveForeground,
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