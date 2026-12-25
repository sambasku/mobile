import 'dart:io';

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:gap/gap.dart';
import 'package:image_picker/image_picker.dart';

import 'interaction_motion.dart';
import '../../core/haptics/app_haptics.dart';
import '../../core/models/image_attribution.dart';
import '../../core/utils/display_image_url.dart';
import '../../core/utils/format_number.dart';
import '../../core/widgets/image_preview.dart';
import '../../core/widgets/pull_down_dismissible.dart';
import '../../l10n/app_localizations.dart';
import '../utils/image_sheet_drawer.dart';
import 'cached_network_image_with_fallback.dart';
import 'image_credit.dart';
import 'image_crop_page.dart';

/// Hasil upload CDN ATAU referensi stock Media Explorer.
class AttachmentUploadedImage {
  const AttachmentUploadedImage({
    required this.url,
    required this.providerFileId,
    this.originalUrl,
    this.provider,
    this.sha,
    this.altText,
    this.isPrimary = false,
    this.contentWarnings = const [],
    this.attribution,
  });

  final String url;

  /// URL foto asli sebelum crop (sampul ensiklopedia). Null = tidak diunggah.
  final String? originalUrl;
  final String providerFileId;

  /// Stock: pexels|pixabay|… ; upload GitHub: null (diisi API).
  final String? provider;
  final String? sha;
  final String? altText;
  final bool isPrimary;

  /// Peringatan konten yang dipilih oleh kontributor. V1: 'kekerasan'.
  final List<String> contentWarnings;

  /// Kredit foto stock Media Explorer; upload kamera/galeri: null.
  final ImageAttribution? attribution;
}

/// Gagal upload lampiran (token/CDN/jaringan).
class AttachmentUploadFailure {
  const AttachmentUploadFailure(this.message, {this.errorCode});

  final String message;
  final String? errorCode;
}

/// Slot lokal + status upload (upload segera setelah pilih).
/// Stock Media Explorer: [localPath] kosong, [uploaded] langsung terisi.
class AttachmentImageSlot {
  const AttachmentImageSlot({
    required this.id,
    required this.localPath,
    this.uploaded,
    this.uploading = false,
    this.error = false,
    this.contentWarnings = const [],
  });

  final String id;
  final String localPath;
  final AttachmentUploadedImage? uploaded;
  final bool uploading;
  final bool error;

  /// Peringatan konten dipilih oleh kontributor (mis. ['kekerasan']).
  final List<String> contentWarnings;

  bool get isReady => uploaded != null && !uploading && !error;
  bool get isNetworkOnly => localPath.isEmpty && uploaded != null;
  bool get hasViolenceWarning => contentWarnings.contains('kekerasan');

  AttachmentImageSlot copyWith({
    AttachmentUploadedImage? uploaded,
    bool? uploading,
    bool? error,
    bool clearUploaded = false,
    List<String>? contentWarnings,
  }) {
    return AttachmentImageSlot(
      id: id,
      localPath: localPath,
      uploaded: clearUploaded ? null : (uploaded ?? this.uploaded),
      uploading: uploading ?? this.uploading,
      error: error ?? this.error,
      contentWarnings: contentWarnings ?? this.contentWarnings,
    );
  }
}

/// Slot yang sedang upload tidak boleh dihidupkan lagi dari draft:
/// proses uploadnya sudah mati bersama halaman.
List<AttachmentImageSlot> draftAttachmentSlots(
  List<AttachmentImageSlot> slots,
) {
  return [
    for (final slot in slots)
      if (slot.uploading)
        slot.copyWith(uploading: false, error: slot.uploaded == null)
      else
        slot,
  ];
}

typedef AttachmentUploadFn =
    Future<Either<AttachmentUploadFailure, AttachmentUploadedImage>> Function(
      File file, {
      required bool isPrimary,
    });

/// Field lampiran gambar kanonik (mobile-base-stack §9.1).
///
/// Forui + sheet Kamera/Galeri/(Media Explorer) + upload segera + overlay.
/// Token/folder di-inject lewat [upload] per fitur.
class AttachmentImagesField extends StatefulWidget {
  const AttachmentImagesField({
    super.key,
    required this.images,
    required this.onChanged,
    required this.upload,
    this.enabled = true,
    this.busy = false,
    this.allowLocalPick = true,
    this.maxImages = 3,
    this.maxSizeMb = 5,
    this.disabledHint = 'Masuk untuk lampirkan gambar (opsional).',
    this.disabledActionLabel,
    this.onDisabledAction,
    this.onUnavailable,

    /// Buka Media Explorer (foto stock). Null = opsi Explorer disembunyikan.
    this.onPickStockImage,

    /// Kunci rasio crop (logo 1:1). Null = user pilih Bebas/1:1/….
    this.lockedAspectRatio,

    /// Setelah mount, langsung buka sheet Kamera/Galeri (slot masih kosong).
    this.openPickerOnMount = false,
  });

  final bool enabled;

  /// Form sedang kirim. Thumbnail tetap; tambah/hapus mati.
  /// Bukan mode tamu: hint login hanya saat [enabled] false.
  final bool busy;

  /// Kamera/galeri (butuh upload CDN). False = hanya Media Explorer bila ada.
  final bool allowLocalPick;
  final int maxImages;
  final int maxSizeMb;
  final List<AttachmentImageSlot> images;
  final ValueChanged<List<AttachmentImageSlot>> onChanged;
  final AttachmentUploadFn upload;

  /// Saat [enabled] false: teks + opsional CTA (mis. Masuk).
  final String disabledHint;
  final String? disabledActionLabel;
  final VoidCallback? onDisabledAction;

  /// Dipanggil sekali saat `IMAGE_UPLOAD_UNAVAILABLE` (UI sembunyikan field).
  final VoidCallback? onUnavailable;

  /// Return null jika user batal; selain itu slot stock langsung `done`.
  final Future<AttachmentUploadedImage?> Function()? onPickStockImage;

  final CropAspectRatio? lockedAspectRatio;

  /// Setelah mount, langsung buka sheet Kamera/Galeri (slot masih kosong).
  final bool openPickerOnMount;

  @override
  State<AttachmentImagesField> createState() => AttachmentImagesFieldState();
}

class AttachmentImagesFieldState extends State<AttachmentImagesField> {
  final _picker = ImagePicker();
  final Set<String> _dismissed = {};
  bool _unavailable = false;

  /// Mulai upload tanpa sheet. Tes pakai ini untuk hapus-saat-upload.
  @visibleForTesting
  Future<void> debugStartUpload(File file) => _handlePicked(file);

  /// Buka sheet pilih gambar (dipakai UI hero cover dll.).
  void openPicker() => _openPicker();

  /// Hapus slot dari luar (strip Jinye). Hormati dismiss saat upload masih jalan.
  void removeById(String id) => _remove(id);

  @override
  void initState() {
    super.initState();
    if (widget.openPickerOnMount &&
        widget.enabled &&
        !widget.busy &&
        widget.images.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (widget.images.isNotEmpty) return;
        _openPicker();
      });
    }
  }

  void _openPicker() {
    if (!widget.enabled || widget.busy || _unavailable) return;
    if (widget.images.length >= widget.maxImages) {
      _toast(
        AppLocalizations.of(context).attachmentMaxImages(widget.maxImages),
      );
      return;
    }

    // Tamu / tanpa upload lokal: langsung Media Explorer (tanpa sheet kamera).
    if (!widget.allowLocalPick) {
      if (widget.onPickStockImage != null) {
        _handleStockPick();
        return;
      }
      _toast(AppLocalizations.of(context).attachmentLoginRequired);
      return;
    }

    final remaining = widget.maxImages - widget.images.length;
    // Rasio terkunci (logo/sampul) tetap single + crop pasangan.
    final multiLimit =
        widget.lockedAspectRatio == null && remaining > 1 ? remaining : null;

    showImageSheetDrawer(
      context,
      picker: _picker,
      filePicker: false,
      mediaExplorerPicker: widget.onPickStockImage != null,
      lockedAspectRatio: widget.lockedAspectRatio,
      maxPickCount: multiLimit,
      onMediaExplorer: widget.onPickStockImage == null
          ? null
          : () {
              _handleStockPick();
            },
      // Sampul dengan rasio terkunci: unggah cropped + asli (cover_url / cover_ori).
      onPicked: widget.lockedAspectRatio == null ? _handlePicked : null,
      onPickedMany: widget.lockedAspectRatio == null ? _handlePickedMany : null,
      onPickedWithOriginal: widget.lockedAspectRatio == null
          ? null
          : (cropped, original) {
              _handlePicked(cropped, originalFile: original);
            },
      onRemoved: () {
        for (final img in widget.images) {
          _dismissed.add(img.id);
        }
        widget.onChanged(const []);
        Navigator.of(context).pop();
      },
    );
  }

  Future<void> _handlePickedMany(List<File> files) async {
    if (!mounted || widget.busy || !widget.enabled || files.isEmpty) return;
    final room = widget.maxImages - widget.images.length;
    if (room <= 0) {
      _toast(
        AppLocalizations.of(context).attachmentMaxImages(widget.maxImages),
      );
      return;
    }

    final accepted = <File>[];
    for (final file in files.take(room)) {
      try {
        final size = await file.length();
        if (size > widget.maxSizeMb * 1024 * 1024) {
          if (mounted) {
            _toast(
              AppLocalizations.of(
                context,
              ).attachmentImageTooLarge(widget.maxSizeMb),
            );
          }
          continue;
        }
        accepted.add(file);
      } catch (e) {
        debugPrint('[AttachmentImages] multi size $e');
      }
    }
    if (!mounted || accepted.isEmpty) return;

    final baseEmpty = widget.images.isEmpty;
    final newSlots = <AttachmentImageSlot>[];
    for (var i = 0; i < accepted.length; i++) {
      newSlots.add(
        AttachmentImageSlot(
          id: '${DateTime.now().microsecondsSinceEpoch}_$i',
          localPath: accepted[i].path,
          uploading: true,
        ),
      );
    }
    final afterAdd = [...widget.images, ...newSlots];
    widget.onChanged(afterAdd);

    // Sequential: paralel _patch bisa saling timpa state slot.
    for (var i = 0; i < newSlots.length; i++) {
      await _upload(
        newSlots[i].id,
        accepted[i],
        isPrimary: baseEmpty && i == 0,
        afterAdd: afterAdd,
      );
    }
  }

  Future<void> _handleStockPick() async {
    final pick = widget.onPickStockImage;
    if (pick == null || !mounted || widget.busy || !widget.enabled) return;
    if (widget.images.length >= widget.maxImages) {
      _toast(
        AppLocalizations.of(context).attachmentMaxImages(widget.maxImages),
      );
      return;
    }

    final uploaded = await pick();
    if (!mounted || uploaded == null) return;
    if (widget.images.length >= widget.maxImages) {
      _toast(
        AppLocalizations.of(context).attachmentMaxImages(widget.maxImages),
      );
      return;
    }

    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final isPrimary = widget.images.isEmpty;
    final slot = AttachmentImageSlot(
      id: id,
      localPath: '',
      uploaded: AttachmentUploadedImage(
        url: uploaded.url,
        providerFileId: uploaded.providerFileId,
        provider: uploaded.provider,
        sha: uploaded.sha,
        altText: uploaded.altText,
        isPrimary: isPrimary,
        attribution: uploaded.attribution,
      ),
    );
    widget.onChanged([...widget.images, slot]);
  }

  Future<void> _handlePicked(File file, {File? originalFile}) async {
    if (!mounted || widget.busy || !widget.enabled) return;
    if (widget.images.length >= widget.maxImages) {
      _toast(
        AppLocalizations.of(context).attachmentMaxImages(widget.maxImages),
      );
      return;
    }

    try {
      final size = await file.length();
      if (size > widget.maxSizeMb * 1024 * 1024) {
        if (mounted) {
          _toast(
            AppLocalizations.of(
              context,
            ).attachmentImageTooLarge(widget.maxSizeMb),
          );
        }
        return;
      }

      final id = DateTime.now().microsecondsSinceEpoch.toString();
      final isPrimary = widget.images.isEmpty;
      final slot = AttachmentImageSlot(
        id: id,
        localPath: file.path,
        uploading: true,
      );
      final afterAdd = [...widget.images, slot];
      widget.onChanged(afterAdd);
      await _upload(
        id,
        file,
        isPrimary: isPrimary,
        afterAdd: afterAdd,
        originalFile: originalFile,
      );
    } catch (e) {
      debugPrint('[AttachmentImages] handle $e');
      if (mounted) _toast(AppLocalizations.of(context).attachmentProcessFailed);
    }
  }

  Future<void> _upload(
    String id,
    File file, {
    required bool isPrimary,
    required List<AttachmentImageSlot> afterAdd,
    File? originalFile,
  }) async {
    String? originalUrl;
    if (originalFile != null) {
      final oriResult = await widget.upload(originalFile, isPrimary: isPrimary);
      if (!mounted) return;
      final oriFailed = oriResult.fold<AttachmentUploadFailure?>((f) => f, (_) => null);
      if (oriFailed != null) {
        if (oriFailed.errorCode == 'IMAGE_UPLOAD_UNAVAILABLE') {
          setState(() => _unavailable = true);
          widget.onUnavailable?.call();
        }
        if (_dismissed.contains(id)) return;
        final failed = afterAdd
            .map(
              (s) => s.id == id
                  ? s.copyWith(uploading: false, error: true, clearUploaded: true)
                  : s,
            )
            .toList(growable: false);
        widget.onChanged(_withoutDismissed(failed));
        _toast(oriFailed.message);
        return;
      }
      originalUrl = oriResult.fold((_) => null, (ok) => ok.url);
    }

    final result = await widget.upload(file, isPrimary: isPrimary);
    if (!mounted) return;

    result.match(
      (failure) {
        if (failure.errorCode == 'IMAGE_UPLOAD_UNAVAILABLE') {
          setState(() => _unavailable = true);
          widget.onUnavailable?.call();
        }
        _patch(
          id,
          (s) => s.copyWith(uploading: false, error: true, clearUploaded: true),
          afterAdd: afterAdd,
        );
        _toast(failure.message);
      },
      (uploaded) {
        final withOri = originalUrl == null
            ? uploaded
            : AttachmentUploadedImage(
                url: uploaded.url,
                providerFileId: uploaded.providerFileId,
                originalUrl: originalUrl,
                provider: uploaded.provider,
                sha: uploaded.sha,
                altText: uploaded.altText,
                isPrimary: uploaded.isPrimary,
                contentWarnings: uploaded.contentWarnings,
                attribution: uploaded.attribution,
              );
        _patch(
          id,
          (s) =>
              s.copyWith(uploading: false, error: false, uploaded: withOri),
          afterAdd: afterAdd,
        );
      },
    );
  }

  List<AttachmentImageSlot> _withoutDismissed(List<AttachmentImageSlot> slots) {
    if (_dismissed.isEmpty) return slots;
    return [
      for (final slot in slots)
        if (!_dismissed.contains(slot.id)) slot,
    ];
  }

  /// Gabungkan list parent terkini dengan [afterAdd] supaya slot baru tidak
  /// hilang jika parent belum rebuild, dan slot paralel tidak tertimpa.
  /// Id yang user hapus ([_dismissed]) tidak boleh hidup lagi.
  List<AttachmentImageSlot> _baseForPatch(
    String id,
    List<AttachmentImageSlot> afterAdd,
  ) {
    if (_dismissed.contains(id)) return _withoutDismissed(widget.images);
    final current = _withoutDismissed(widget.images);
    if (current.any((e) => e.id == id)) return current;
    final seen = {for (final s in current) s.id};
    return [
      ...current,
      for (final s in afterAdd)
        if (!seen.contains(s.id) && !_dismissed.contains(s.id)) s,
    ];
  }

  void _patch(
    String id,
    AttachmentImageSlot Function(AttachmentImageSlot) map, {
    required List<AttachmentImageSlot> afterAdd,
  }) {
    if (_dismissed.contains(id)) return;
    final base = _baseForPatch(id, afterAdd);
    widget.onChanged([
      for (final img in base)
        if (img.id == id) map(img) else img,
    ]);
  }

  void _remove(String id) {
    if (widget.busy) return;
    _dismissed.add(id);
    widget.onChanged([
      for (final img in widget.images)
        if (img.id != id) img,
    ]);
  }

  void _toggleViolence(String id) {
    widget.onChanged([
      for (final img in widget.images)
        if (img.id == id)
          img.copyWith(
            contentWarnings: img.hasViolenceWarning
                ? img.contentWarnings
                      .where((w) => w != 'kekerasan')
                      .toList(growable: false)
                : [...img.contentWarnings, 'kekerasan'],
          )
        else
          img,
    ]);
  }

  void _toast(String message) {
    showFToast(
      context: context,
      title: Text(message),
      variant: FToastVariant.destructive,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    if (!widget.enabled) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.disabledHint,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
          if (widget.disabledActionLabel != null &&
              widget.onDisabledAction != null) ...[
            const Gap(8),
            FButton(
              variant: FButtonVariant.outline,
              onPress: widget.onDisabledAction,
              child: Text(widget.disabledActionLabel!),
            ),
          ],
        ],
      );
    }

    if (_unavailable) {
      return Text(
        'Upload gambar sementara tidak tersedia. Formulir tetap bisa dikirim tanpa gambar.',
        style: theme.typography.body.sm.copyWith(
          color: theme.colors.mutedForeground,
        ),
      );
    }

    final hintParts = <String>[
      if (widget.allowLocalPick) 'Kamera/galeri',
      if (widget.onPickStockImage != null) 'Media Explorer',
      if (widget.allowLocalPick) 'maks ${formatRibuan(widget.maxSizeMb)} MB',
      'hingga ${formatRibuan(widget.maxImages)}',
    ];

    return AnimatedSize(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppMotion.change,
      curve: Curves.easeOutCubic,
      alignment: Alignment.topLeft,
      clipBehavior: Clip.none,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < widget.images.length; i++) ...[
            _Thumb(
              key: ValueKey(widget.images[i].id),
              slot: widget.images[i],
              onRemove: widget.busy ? null : () => _remove(widget.images[i].id),
              onViolenceToggle: () => _toggleViolence(widget.images[i].id),
            ),
            if (i != widget.images.length - 1)
              Divider(height: 16, color: theme.colors.border),
          ],
          if (widget.images.isNotEmpty &&
              widget.images.length < widget.maxImages)
            const Gap(8),
          if (widget.images.length < widget.maxImages)
            FButton(
              variant: FButtonVariant.outline,
              onPress: widget.busy ? null : _openPicker,
              prefix: const Icon(FLucideIcons.imagePlus, size: 14),
              child: Text(
                widget.allowLocalPick ? 'Tambah' : 'Pilih dari Media Explorer',
              ),
            ),
          const Gap(4),
          Text(
            hintParts.join(' · '),
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _Thumb extends HookWidget {
  const _Thumb({
    super.key,
    required this.slot,
    required this.onRemove,
    required this.onViolenceToggle,
  });

  final AttachmentImageSlot slot;
  final VoidCallback? onRemove;
  final VoidCallback onViolenceToggle;

  /// Preview fullscreen: lokal (baru pilih) atau URL (sudah terunggah).
  void _preview(BuildContext context, AttachmentImageSlot s) {
    if (s.localPath.isEmpty) {
      final url = s.uploaded?.url;
      if (url == null || url.isEmpty) return;
      showImagePreview(context, urls: [url]);
      return;
    }
    final reduced = MediaQuery.disableAnimationsOf(context);
    Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        opaque: false,
        barrierDismissible: true,
        barrierColor: Colors.black.withValues(alpha: 0.92),
        transitionDuration: reduced ? Duration.zero : AppMotion.change,
        reverseTransitionDuration: reduced ? Duration.zero : AppMotion.release,
        transitionsBuilder: AppMotion.previewTransition,
        pageBuilder: (context, _, _) =>
            _LocalAttachmentPreview(path: s.localPath),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final networkUrl = slot.uploaded?.url;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final wasUploading = usePrevious(slot.uploading);
    final success = useAnimationController(
      duration: const Duration(milliseconds: 800),
      initialValue: 1,
    );
    useEffect(() {
      if (wasUploading == true && slot.isReady) {
        AppHaptics.success();
        if (!reduced) success.forward(from: 0);
      }
      return null;
    }, [slot.uploading, slot.isReady]);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 88,
          height: 88,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: GestureDetector(
                  // Tap thumbnail = preview fullscreen (pinch-zoom). Tanpa ini
                  // user cuma lihat potongan 88px dan tak bisa memeriksa foto.
                  onTap: () => _preview(context, slot),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: slot.localPath.isNotEmpty
                        ? Image.file(
                            File(slot.localPath),
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => ColoredBox(
                              color: theme.colors.muted,
                              child: Icon(
                                FLucideIcons.image,
                                color: theme.colors.mutedForeground,
                              ),
                            ),
                          )
                        : (networkUrl != null && networkUrl.isNotEmpty)
                        ? CachedNetworkImageWithFallback(
                            imageUrl:
                                displayImageUrl(networkUrl, width: 256) ??
                                networkUrl,
                            fallbackUrl: networkUrl,
                            fit: BoxFit.cover,
                          )
                        : ColoredBox(
                            color: theme.colors.muted,
                            child: Icon(
                              FLucideIcons.image,
                              color: theme.colors.mutedForeground,
                            ),
                          ),
                  ),
                ),
              ),
              if (slot.uploading)
                const Positioned.fill(
                  child: ColoredBox(
                    color: Color(0x88000000),
                    child: Center(child: FCircularProgress()),
                  ),
                ),
              if (slot.isReady && !reduced)
                Positioned.fill(
                  child: IgnorePointer(
                    child: FadeTransition(
                      opacity: TweenSequence<double>([
                        TweenSequenceItem(
                          tween: Tween(begin: 0.0, end: 1.0),
                          weight: 15,
                        ),
                        TweenSequenceItem(
                          tween: ConstantTween(1.0),
                          weight: 55,
                        ),
                        TweenSequenceItem(
                          tween: Tween(begin: 1.0, end: 0.0),
                          weight: 30,
                        ),
                      ]).animate(success),
                      child: const ColoredBox(
                        color: Color(0x66000000),
                        child: Icon(
                          FLucideIcons.circleCheck,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              if (slot.error)
                Positioned.fill(
                  child: ColoredBox(
                    color: const Color(0x88B91C1C),
                    child: Icon(
                      FLucideIcons.circleAlert,
                      color: theme.colors.primaryForeground,
                      size: 20,
                    ),
                  ),
                ),
              Positioned(
                top: -6,
                right: -6,
                child: GestureDetector(
                  onTap: onRemove,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: theme.colors.destructive,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      FLucideIcons.x,
                      size: 12,
                      color: theme.colors.primaryForeground,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        // Checkbox kekerasan di kanan thumb - hanya setelah upload siap.
        if (slot.isReady) ...[
          const Gap(10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FCheckbox(
                  value: slot.hasViolenceWarning,
                  label: Text(
                    'Foto berisi kekerasan',
                    style: theme.typography.body.xs.copyWith(
                      color: theme.colors.mutedForeground,
                    ),
                  ),
                  onChange: (_) => onViolenceToggle(),
                ),
                const Gap(2),
                Text(
                  'Centang kalau fotonya menunjukkan kekerasan (misalnya luka, darah, atau senjata yang dipakai menyerang). Tim kami juga bisa menandai ini nanti.',
                  style: theme.typography.body.xs.copyWith(
                    color: theme.colors.mutedForeground,
                    fontSize: 10,
                  ),
                ),
                if (slot.uploaded?.attribution case final credit?) ...[
                  const Gap(6),
                  ImageCredit(attribution: credit, fontSize: 11),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Slot siap → daftar `{url, providerFileId}` generik.
List<AttachmentUploadedImage> readyAttachmentImages(
  List<AttachmentImageSlot> slots,
) {
  return [
    for (final s in slots)
      if (s.isReady && s.uploaded != null) s.uploaded!,
  ];
}

class _LocalAttachmentPreview extends StatefulWidget {
  const _LocalAttachmentPreview({required this.path});

  final String path;

  @override
  State<_LocalAttachmentPreview> createState() =>
      _LocalAttachmentPreviewState();
}

class _LocalAttachmentPreviewState extends State<_LocalAttachmentPreview> {
  static const _zoomEpsilon = 1.01;

  late final TransformationController _transform;
  bool _zoomed = false;

  @override
  void initState() {
    super.initState();
    _transform = TransformationController()..addListener(_onTransform);
  }

  @override
  void dispose() {
    _transform.removeListener(_onTransform);
    _transform.dispose();
    super.dispose();
  }

  void _onTransform() {
    final next = _transform.value.getMaxScaleOnAxis() > _zoomEpsilon;
    if (next == _zoomed) return;
    setState(() => _zoomed = next);
  }

  void _close() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: SafeArea(
        child: PullDownDismissible(
          enabled: !_zoomed,
          onDismiss: _close,
          child: Stack(
            children: [
              Positioned.fill(
                child: InteractiveViewer(
                  transformationController: _transform,
                  minScale: 1,
                  maxScale: 5,
                  child: Image.file(File(widget.path), fit: BoxFit.contain),
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: IconButton(
                  tooltip: AppLocalizations.of(context).commonClose,
                  onPressed: _close,
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
