import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gal/gal.dart';
import 'package:gap/gap.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../core/network/api_error_text.dart';
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/utils/format_datetime.dart';
import '../../../../l10n/app_localizations.dart';
import 'share_labels.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/utils/file_persist_helper.dart';
import '../../../../shared/utils/permission_helper.dart';
import '../../../core/error/unexpected_error.dart';
import '../../auth/auth_router.dart';
import '../../auth/presentation/providers/auth_status_providers.dart';
import '../../jinye/data/jinye_providers.dart';
import '../../jinye/domain/jinye_models.dart';
import '../../jinye/presentation/providers/jinye_create_quota_provider.dart';
import '../../jinye/presentation/utils/jinye_quota_message.dart';
import '../../tujuman/domain/tujuman_share.dart' show composeTujumanJinyeBody;
import 'word_card_share_dest_sheet.dart';
import '../../../shared/widgets/image_credit.dart';
import '../../dictionary/domain/entities/word_detail.dart';
import '../data/share_background_repository.dart';
import '../domain/share_models.dart';
import 'share_card_renderer.dart';
import 'share_fullscreen.dart';
import 'share_image_explorer_sheet.dart';
import 'share_solid_color_sheet.dart';
import 'widgets/share_card_canvas.dart';
import 'widgets/share_skeleton.dart';

/// Buka sheet share kartu dari detail kata.
/// [onShared]: share sheet tidak dibatalkan (bukan simpan ke galeri).
Future<void> showWordShareSheet(
  BuildContext context, {
  required WordDetail detail,
  required ShareBackgroundRepository backgrounds,
  VoidCallback? onShared,
}) {
  AnalyticsService.instance.log(
    AnalyticsEvents.shareStart,
    params: {'word_id': detail.id},
  );
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    clipBehavior: Clip.none,
    builder: (sheetContext) {
      return _WordShareSheetBody(
        detail: detail,
        backgrounds: backgrounds,
        onShared: onShared,
      );
    },
  );
}

String buildShareQuery(WordDetail detail, WordMeaning meaning) {
  final padanan = pickPadanan(meaning) ?? '';
  final category = detail.categories.isNotEmpty
      ? detail.categories.first.name
      : '';
  final parts = [
    padanan,
    category,
  ].map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
  if (parts.isEmpty) return 'indonesia culture';
  return parts.join(' ');
}

String? pickPadanan(WordMeaning meaning) {
  final direct = meaning.translations.where((t) => t.type == 'direct');
  if (direct.isNotEmpty) return direct.first.text;
  if (meaning.translations.isNotEmpty) return meaning.translations.first.text;
  return null;
}

ShareSenseLine senseLineFromMeaning(WordMeaning meaning) {
  final definition = meaning.definition?.trim();
  return ShareSenseLine(
    wordClassCode: meaning.wordClassCode,
    padanan: pickPadanan(meaning),
    definition: (definition == null || definition.isEmpty || definition == '-')
        ? null
        : definition,
  );
}

/// Maks. 3 makna untuk kartu; urut `orderIndex` naik.
List<ShareSenseLine> senseLinesForCard(
  List<WordMeaning> meanings, {
  required bool allMeanings,
  required WordMeaning selected,
  int max = 3,
}) {
  if (!allMeanings || meanings.length <= 1) {
    return [senseLineFromMeaning(selected)];
  }
  final sorted = [...meanings]
    ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
  return sorted.take(max).map(senseLineFromMeaning).toList(growable: false);
}

ShareCardData buildCardData({
  required WordDetail detail,
  required WordMeaning meaning,
  required ShareEditorSettings settings,
  String? photographer,
  String? provider,
  String? license,
  String? source,
  bool isVideo = false,
}) {
  final senses = senseLinesForCard(
    detail.meanings,
    allMeanings: settings.showAllMeanings,
    selected: meaning,
  );
  return ShareCardData(
    lemma: detail.lemma,
    wordClassName: meaning.wordClassName,
    wordClassCode: meaning.wordClassCode,
    definition: meaning.definition,
    padanan: pickPadanan(meaning),
    senses: senses,
    exampleSentence: settings.showExample && meaning.examples.isNotEmpty
        ? meaning.examples.first.sourceSentence
        : null,
    photographer: photographer,
    provider: provider,
    license: license,
    source: source,
    isVideo: isVideo,
    variantsLine: spellingVariantsLine(detail),
    isVerified: detail.isVerified,
  );
}

String? spellingVariantsLine(WordDetail detail) {
  final seen = <String>{detail.lemma.trim().toLowerCase()};
  final parts = <String>[];
  for (final v in detail.variants) {
    final form = v.form.trim();
    if (form.isEmpty) continue;
    if (!seen.add(form.toLowerCase())) continue;
    parts.add(form);
  }
  if (parts.isEmpty) return null;
  return parts.join(' / ');
}

class _WordShareSheetBody extends ConsumerStatefulWidget {
  const _WordShareSheetBody({
    required this.detail,
    required this.backgrounds,
    this.onShared,
  });

  final WordDetail detail;
  final ShareBackgroundRepository backgrounds;
  final VoidCallback? onShared;

  @override
  ConsumerState<_WordShareSheetBody> createState() => _WordShareSheetBodyState();
}

class _WordShareSheetBodyState extends ConsumerState<_WordShareSheetBody> {
  final GlobalKey _repaintKey = GlobalKey();
  final GlobalKey _overlayKey = GlobalKey();
  final GlobalKey _pngFallbackKey = GlobalKey();

  late int _meaningIndex;
  ShareTemplateId _template = ShareTemplateId.unsplash;
  ShareRatioId _ratio = ShareRatioId.story;
  ShareEditorSettings _settings = const ShareEditorSettings();
  ShareBgSource _bgSource = ShareBgSource.stock;

  bool _loadingBg = true;
  bool _sharing = false;
  bool _saving = false;
  bool _degraded = false;
  List<ShareBackground> _bgItems = const [];
  int? _selectedBgIndex;
  File? _localImageFile;
  File? _localVideoFile;
  String? _wordImageUrl;

  WordMeaning get _meaning {
    final meanings = widget.detail.meanings;
    if (meanings.isEmpty) {
      return const WordMeaning(id: '', orderIndex: 0);
    }
    final i = _meaningIndex.clamp(0, meanings.length - 1);
    return meanings[i];
  }

  List<WordImage> get _wordImages {
    // Exclude: gambar pending (tidak ada URL asli) dan gambar kekerasan
    // (tidak auto-pilih sebagai latar kartu berbagi).
    final images = [
      for (final img in widget.detail.images)
        if (!img.isPendingReview && !img.hasViolenceWarning) img,
    ];
    images.sort((a, b) {
      if (a.isPrimary == b.isPrimary) return 0;
      return a.isPrimary ? -1 : 1;
    });
    return images;
  }

  ImageProvider? get _imageProvider {
    if (_template.forcesNoPhoto || _bgSource == ShareBgSource.none) {
      return null;
    }
    switch (_bgSource) {
      case ShareBgSource.device:
        final f = _localImageFile;
        return f != null ? FileImage(f) : null;
      case ShareBgSource.wordImage:
        final u = _wordImageUrl;
        return u != null && u.isNotEmpty ? CachedNetworkImageProvider(u) : null;
      case ShareBgSource.stock:
        final item = _selectedStock;
        if (item == null) return null;
        return CachedNetworkImageProvider(item.thumbUrl);
      case ShareBgSource.none:
        return null;
    }
  }

  ShareBackground? get _selectedStock {
    final i = _selectedBgIndex;
    if (i == null || i < 0 || i >= _bgItems.length) return null;
    return _bgItems[i];
  }

  bool get _isVideoBackground {
    if (_template.forcesNoPhoto || _bgSource == ShareBgSource.none) {
      return false;
    }
    if (_bgSource == ShareBgSource.device) return _localVideoFile != null;
    return _selectedStock?.isVideo == true;
  }

  String? get _videoUrl {
    if (!_isVideoBackground) return null;
    if (_bgSource == ShareBgSource.device) return _localVideoFile?.path;
    return _selectedStock?.url;
  }

  bool get _videoIsFile =>
      _bgSource == ShareBgSource.device && _localVideoFile != null;

  /// Kredit latar: foto stock terpilih, atau gambar kata dari Media Explorer.
  ImageAttribution? get _bgCredit {
    if (_bgSource == ShareBgSource.wordImage) {
      return widget.detail.images
          .where((img) => img.url == _wordImageUrl)
          .firstOrNull
          ?.attribution;
    }
    if (_bgSource != ShareBgSource.stock) return null;
    final i = _selectedBgIndex;
    if (i == null || i < 0 || i >= _bgItems.length) return null;
    final item = _bgItems[i];
    return item.photographer.isEmpty ? null : item.attribution;
  }

  String? get _photographer => _bgCredit?.name;

  String? get _stockProvider => _bgCredit?.provider;

  /// Creative Commons: kredit wajib ikut tercetak, jadi watermark dikunci.
  bool get _mustCredit => _stockProvider == 'openverse';

  ShareEditorSettings get _effectiveSettings =>
      _mustCredit ? _settings.copyWith(showWatermark: true) : _settings;

  ShareCardData get _cardData => buildCardData(
    detail: widget.detail,
    meaning: _meaning,
    settings: _effectiveSettings,
    photographer: _photographer,
    provider: _stockProvider,
    license: _bgCredit?.license,
    source: _bgCredit?.source,
    isVideo: _isVideoBackground && _bgSource == ShareBgSource.stock,
  );

  @override
  void initState() {
    super.initState();
    final meanings = widget.detail.meanings;
    if (meanings.isEmpty) {
      _meaningIndex = 0;
    } else {
      var best = 0;
      for (var i = 1; i < meanings.length; i++) {
        if (meanings[i].orderIndex < meanings[best].orderIndex) best = i;
      }
      _meaningIndex = best;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadBackgrounds(1));
  }

  Future<void> _loadBackgrounds(int page) async {
    setState(() => _loadingBg = true);
    final q = buildShareQuery(widget.detail, _meaning);
    final orientation = _ratio.stockOrientation;
    final results = await Future.wait([
      widget.backgrounds.listBackgrounds(
        q,
        page: page,
        sort: 'relevant',
        provider: 'unsplash',
        media: 'photo',
        orientation: orientation,
        limit: 3,
      ),
      widget.backgrounds.listBackgrounds(
        q,
        page: page,
        sort: 'relevant',
        provider: 'pixabay',
        media: 'video',
        orientation: orientation,
        limit: 3,
      ),
    ]);
    if (!mounted) return;

    final items = [for (final r in results) ...r.items];
    final degraded =
        results.every((r) => r.degraded || r.items.isEmpty) && items.isEmpty;

    setState(() {
      _loadingBg = false;
      _degraded = degraded;
      if (items.isEmpty) {
        _bgItems = const [];
        _selectedBgIndex = null;
        if (_bgSource == ShareBgSource.stock) {
          _bgSource = ShareBgSource.none;
        }
      } else {
        _bgItems = items;
        _selectedBgIndex = 0;
        if (!_template.forcesNoPhoto && _bgSource == ShareBgSource.none) {
          _bgSource = ShareBgSource.stock;
        }
      }
    });

    if (degraded && mounted) {
      showFToast(
        context: context,
        title: Text(
          AppLocalizations.of(context).shareStockUnavailable,
        ),
      );
    }
  }

  Future<void> _pickSolidColor() async {
    final picked = await showShareSolidColorSheet(
      context,
      initial: _settings.solidColor,
    );
    if (!mounted || picked == null) return;
    setState(() {
      _settings = _settings.copyWith(
        backdropKind: ShareBackdropKind.solid,
        solidColor: picked,
      );
    });
  }

  Future<void> _openImageExplorer() async {
    if (_template.forcesNoPhoto) return;
    final selected = await showShareMediaExplorer(
      context,
      backgrounds: widget.backgrounds,
      initialVideo: _isVideoBackground,
    );
    if (!mounted || selected == null) return;
    setState(() {
      final existing = _bgItems.indexWhere((e) => e.url == selected.url);
      if (existing >= 0) {
        _selectedBgIndex = existing;
      } else {
        _bgItems = [selected, ..._bgItems];
        _selectedBgIndex = 0;
      }
      _bgSource = ShareBgSource.stock;
      _localImageFile = null;
      _localVideoFile = null;
      _wordImageUrl = null;
    });
  }

  Future<void> _pickFromSource(ImageSource source) async {
    if (_template.forcesNoPhoto) return;
    final picker = ImagePicker();
    try {
      if (source == ImageSource.camera) {
        final status = await Permission.camera.request();
        if (!status.isGranted) {
          if (mounted) showPermissionDeniedDialog(context);
          return;
        }
        final picked = await picker.pickImage(source: source);
        if (picked == null || !mounted) return;
        final persisted = await copyToUniqueTempPath(File(picked.path));
        if (!mounted) return;
        setState(() {
          _localImageFile = persisted;
          _localVideoFile = null;
          _bgSource = ShareBgSource.device;
          _wordImageUrl = null;
        });
        return;
      }

      final choice = await showModalBottomSheet<String>(
        context: context,
        useRootNavigator: true,
        builder: (ctx) {
          return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.photo_outlined),
                  title: Text(AppLocalizations.of(context).sharePhoto),
                  onTap: () => Navigator.pop(ctx, 'photo'),
                ),
                ListTile(
                  leading: const Icon(Icons.videocam_outlined),
                  title: Text(AppLocalizations.of(context).shareVideo),
                  onTap: () => Navigator.pop(ctx, 'video'),
                ),
              ],
            ),
          );
        },
      );
      if (choice == null || !mounted) return;
      if (choice == 'video') {
        final picked = await picker.pickVideo(source: ImageSource.gallery);
        if (picked == null || !mounted) return;
        final persisted = await copyToUniqueTempPath(File(picked.path));
        if (!mounted) return;
        setState(() {
          _localVideoFile = persisted;
          _localImageFile = null;
          _bgSource = ShareBgSource.device;
          _wordImageUrl = null;
        });
        return;
      }
      final picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked == null || !mounted) return;
      final persisted = await copyToUniqueTempPath(File(picked.path));
      if (!mounted) return;
      setState(() {
        _localImageFile = persisted;
        _localVideoFile = null;
        _bgSource = ShareBgSource.device;
        _wordImageUrl = null;
      });
    } catch (e, st) {
      debugPrint('[SharePick] $e\n$st');
      if (!mounted) return;
      showFToast(
        context: context,
        title: Text(
          source == ImageSource.camera
              ? AppLocalizations.of(context).shareCameraFailed
              : AppLocalizations.of(context).shareGalleryPickFailed,
        ),
        variant: FToastVariant.destructive,
      );
    }
  }

  Future<void> _onShare() async {
    if (_sharing || _saving) return;

    unawaited(
      AnalyticsService.instance.log(AnalyticsEvents.wordCardShareSheetOpen),
    );
    final target = await showWordCardShareDestSheet(context);
    if (target == null || !mounted) return;

    final l10n = AppLocalizations.of(context);
    final template = l10n.wordCardShareJinyeTemplate(widget.detail.lemma);
    final captionMax = wordCardShareCaptionMax(target, template);

    final caption = await showWordCardShareConfirmSheet(
      context,
      target: target,
      templatePreview: template,
      captionMax: captionMax,
    );
    if (caption == null || !mounted) return;

    final hasCaption = caption.isNotEmpty;
    unawaited(
      AnalyticsService.instance.log(
        AnalyticsEvents.wordCardShareConfirm,
        params: {
          'target': target.name,
          'has_caption': hasCaption ? 1 : 0,
          'word_id': widget.detail.id,
        },
      ),
    );

    if (target == WordCardShareTarget.system) {
      await _shareToSystem(extraCaption: caption);
      return;
    }

    final authed = ref.read(authStatusProvider).value?.isAuth ?? false;
    if (!authed) {
      context.push(AuthRouter.login.path);
      return;
    }

    setState(() => _sharing = true);
    File? file;
    try {
      if (target == WordCardShareTarget.jinye) {
        final quota = await _jinyeQuotaOrNull();
        if (quota != null && !quota.isReady) {
          if (!mounted) return;
          final at = quota.availableAtDate?.toLocal();
          await showAppErrorSheet(
            context,
            message: at == null
                ? l10n.jinyeCreateRateLimited
                : l10n.jinyeCreateRateLimitedUntil(formatClockLocal(at)),
          );
          return;
        }
      }
      if (!mounted) return;
      await _prepareCardCapture();
      if (!mounted) return;
      final bytes = await _captureCardPngBytes();
      final dir = await getTemporaryDirectory();
      file = File('${dir.path}/word-card-feed-share.png');
      await file.writeAsBytes(bytes, flush: true);

      if (target == WordCardShareTarget.jinye) {
        final repo = ref.read(jinyeRepositoryProvider);
        final image = await repo.uploadImage(file);
        await repo.create(
          body: composeTujumanJinyeBody(
            template: template,
            caption: caption.isEmpty ? null : caption,
          ),
          images: [image],
        );
        ref
            .read(jinyeCreateQuotaProvider.notifier)
            .applyAfterSuccessfulCreate();
        unawaited(
          AnalyticsService.instance.log(
            AnalyticsEvents.wordCardJinyeShare,
            params: {
              'word_id': widget.detail.id,
              'has_caption': hasCaption ? 1 : 0,
            },
          ),
        );
        if (!mounted) return;
        showFToast(context: context, title: Text(l10n.wordCardShareJinyeDone));
      } else {
        await widget.backgrounds.shareCardToFeed(
          wordId: widget.detail.id,
          filePath: file.path,
          caption: caption.isEmpty ? null : caption,
        );
        unawaited(
          AnalyticsService.instance.log(
            AnalyticsEvents.wordCardFeedShare,
            params: {
              'word_id': widget.detail.id,
              'has_caption': hasCaption ? 1 : 0,
            },
          ),
        );
        if (!mounted) return;
        showFToast(context: context, title: Text(l10n.wordCardShareFeedDone));
      }
      AppHaptics.success();
    } on DioException catch (e) {
      if (!mounted) return;
      final code = e.apiCode;
      await showAppErrorSheet(
        context,
        message: target == WordCardShareTarget.jinye
            ? (code == 'RATE_LIMITED'
                ? jinyeQuotaRateLimitedMessage(e, l10n)
                : l10n.wordCardShareJinyeFailed)
            : l10n.wordCardShareFeedFailed,
      );
    } on JinyeImageUploadUnavailable {
      if (!mounted) return;
      await showAppErrorSheet(context, message: l10n.jinyeStorageUnavailable);
    } catch (e, stack) {
      if (!mounted) return;
      showFToast(
        context: context,
        title: Text(l10n.shareFailed(unexpectedErrorText(e, stack))),
        variant: FToastVariant.destructive,
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  Future<JinyeCreateQuotaStatus?> _jinyeQuotaOrNull() async {
    try {
      return await ref.read(jinyeRepositoryProvider).getCreateQuotaStatus();
    } catch (_) {
      return null;
    }
  }

  Future<void> _prepareCardCapture() async {
    final provider = _imageProvider;
    if (provider != null) {
      await precacheImage(provider, context);
    }
    await Future<void>.delayed(const Duration(milliseconds: 80));
  }

  GlobalKey get _pngCaptureKey =>
      _isVideoBackground && _videoUrl != null ? _pngFallbackKey : _repaintKey;

  Future<Uint8List> _captureCardPngBytes() async {
    return captureShareCardPngBytes(_pngCaptureKey);
  }

  Future<void> _shareToSystem({String extraCaption = ''}) async {
    if (_sharing || _saving) return;
    setState(() => _sharing = true);
    try {
      await _prepareCardCapture();
      if (!mounted) return;
      final box = context.findRenderObject() as RenderBox?;
      final origin = box != null
          ? box.localToGlobal(Offset.zero) & box.size
          : const Rect.fromLTWH(0, 0, 1, 1);
      final trimmed = extraCaption.trim();
      final caption =
          trimmed.isEmpty ? _cardData.caption : '$trimmed\n${_cardData.caption}';
      final bool shared;
      if (_isVideoBackground && _videoUrl != null) {
        bool videoShared;
        try {
          videoShared = await shareCardAsVideo(
            overlayKey: _overlayKey,
            videoUrl: _videoUrl!,
            videoIsFile: _videoIsFile,
            caption: caption,
            sharePositionOrigin: origin,
          );
        } catch (e) {
          debugPrint('[ShareVideo] $e');
          if (mounted) {
            showFToast(
              context: context,
              title: Text(
                AppLocalizations.of(context).shareVideoFallbackShared,
              ),
            );
          }
          videoShared = await shareCardAsPng(
            repaintKey: _pngFallbackKey,
            caption: caption,
            sharePositionOrigin: origin,
          );
        }
        shared = videoShared;
      } else {
        shared = await shareCardAsPng(
          repaintKey: _repaintKey,
          caption: caption,
          sharePositionOrigin: origin,
        );
      }
      AnalyticsService.instance.log(
        AnalyticsEvents.shareComplete,
        params: {
          'word_id': widget.detail.id,
          'target': 'system',
        },
      );
      if (shared) {
        AppHaptics.success();
        widget.onShared?.call();
      }
    } catch (e, stack) {
      if (!mounted) return;
      showFToast(
        context: context,
        title: Text(
          AppLocalizations.of(context)
              .shareFailed(unexpectedErrorText(e, stack)),
        ),
        variant: FToastVariant.destructive,
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  Future<void> _onSave() async {
    if (_saving || _sharing) return;
    setState(() => _saving = true);
    try {
      final provider = _imageProvider;
      if (provider != null) {
        await precacheImage(provider, context);
      }
      await Future<void>.delayed(const Duration(milliseconds: 80));
      if (!mounted) return;

      var saved = false;
      if (_isVideoBackground && _videoUrl != null) {
        try {
          saved = await saveCardVideoToGallery(
            overlayKey: _overlayKey,
            videoUrl: _videoUrl!,
            videoIsFile: _videoIsFile,
          );
        } catch (e) {
          debugPrint('[ShareVideo] $e');
          if (mounted) {
            showFToast(
              context: context,
              title: Text(
                AppLocalizations.of(context).shareVideoFallbackSaved,
              ),
            );
          }
          saved = await saveCardToGallery(repaintKey: _pngFallbackKey);
        }
      } else {
        saved = await saveCardToGallery(repaintKey: _repaintKey);
      }
      if (!mounted) return;
      if (!saved) {
        showPermissionDeniedDialog(context);
        return;
      }
      AppHaptics.success();
      showFToast(
          context: context,
          title: Text(AppLocalizations.of(context).shareSavedToGallery),
        );
    } on GalException catch (e) {
      if (!mounted) return;
      if (e.type == GalExceptionType.permissionDenied) {
        showPermissionDeniedDialog(context);
        return;
      }
      showFToast(
        context: context,
        title: Text(AppLocalizations.of(context).shareSaveFailed(e.type.message)),
        variant: FToastVariant.destructive,
      );
    } catch (e, stack) {
      if (!mounted) return;
      showFToast(
        context: context,
        title: Text(
          AppLocalizations.of(context)
              .shareSaveFailed(unexpectedErrorText(e, stack)),
        ),
        variant: FToastVariant.destructive,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _openLayoutEditor() async {
    final updated = await showShareLayoutEditor(
      context,
      buildData: (settings) => buildCardData(
        detail: widget.detail,
        meaning: _meaning,
        settings: settings,
        photographer: _photographer,
        provider: _stockProvider,
        license: _bgCredit?.license,
        source: _bgCredit?.source,
        isVideo: _isVideoBackground && _bgSource == ShareBgSource.stock,
      ),
      template: _template,
      ratio: _ratio,
      settings: _effectiveSettings,
      imageProvider: _imageProvider,
      videoUrl: _videoUrl,
      videoIsFile: _videoIsFile,
    );
    if (!mounted || updated == null) return;
    // Watermark paksa CC jangan menimpa pilihan user sendiri.
    setState(
      () =>
          _settings = updated.copyWith(showWatermark: _settings.showWatermark),
    );
  }

  void _openCardFullscreen() {
    showShareCardFullscreen(
      context,
      data: _cardData,
      template: _template,
      ratio: _ratio,
      settings: _effectiveSettings,
      imageProvider: _imageProvider,
      videoUrl: _videoUrl,
      videoIsFile: _videoIsFile,
    );
  }

  void _openImageFullscreen(ImageProvider image) {
    showShareImageFullscreen(context, image: image);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    final media = MediaQuery.of(context);
    final chipSelected = theme.colors.primary;
    final chipMuted = theme.colors.mutedForeground;

    Widget styleChip({
      required String label,
      required bool selected,
      required ValueChanged<bool> onSelected,
    }) {
      return GestureDetector(
        onTap: () => onSelected(true),
        child: FBadge(
          variant: selected ? FBadgeVariant.primary : FBadgeVariant.secondary,
          child: Text(label),
        ),
      );
    }

    Widget labeledChipRow({
      required String title,
      required List<Widget> chips,
    }) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 44,
            child: Text(
              title,
              style: theme.typography.body.sm.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < chips.length; i++) ...[
                    if (i > 0) const Gap(6),
                    chips[i],
                  ],
                ],
              ),
            ),
          ),
        ],
      );
    }

    // FSwitch.leadingLabel memakai Table + IntrinsicColumnWidth di kedua
    // kolom, jadi switch menempel di samping label. Row + Expanded
    // mendorong switch ke tepi kanan (pola settings Forui).
    Widget settingsSwitchRow({
      required String label,
      required bool value,
      required ValueChanged<bool> onChange,
      bool enabled = true,
    }) {
      return Row(
        children: [
          Expanded(child: Text(label, style: theme.typography.body.sm)),
          FSwitch(
            semanticsLabel: label,
            value: value,
            enabled: enabled,
            onChange: onChange,
          ),
        ],
      );
    }

    final canExplore = !_template.forcesNoPhoto;

    // ListTile Material butuh ancestor Material; sheet ini full-Forui.
    return Material(
      type: MaterialType.transparency,
      child: Padding(
        padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
        child: SizedBox(
          height: media.size.height * 0.94,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.shareSheetTitle,
                        style: theme.typography.body.lg.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(Icons.close, color: theme.colors.foreground),
                    ),
                  ],
                ),
              ),
              // Preview-first: ambil ruang utama
              Expanded(
                flex: 5,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: Center(
                          child: AspectRatio(
                            aspectRatio: _ratio.width / _ratio.height,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: _loadingBg
                                  ? const ShareCardPreviewSkeleton()
                                  : GestureDetector(
                                      onTap: _openCardFullscreen,
                                      child: FittedBox(
                                        fit: BoxFit.contain,
                                        child: RepaintBoundary(
                                          key: _repaintKey,
                                          child: ShareCardCanvas(
                                            data: _cardData,
                                            template: _template,
                                            ratio: _ratio,
                                            settings: _effectiveSettings,
                                            imageProvider: _imageProvider,
                                            videoUrl: _videoUrl,
                                            videoIsFile: _videoIsFile,
                                          ),
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ),
                      if (!_loadingBg) ...[
                        _OffscreenCaptureBox(
                          boundaryKey: _overlayKey,
                          ratio: _ratio,
                          child: ShareCardCanvas(
                            data: _cardData,
                            template: _template,
                            ratio: _ratio,
                            settings: _effectiveSettings,
                            transparentBackdrop: true,
                          ),
                        ),
                        _OffscreenCaptureBox(
                          boundaryKey: _pngFallbackKey,
                          ratio: _ratio,
                          child: ShareCardCanvas(
                            data: _cardData,
                            template: _template,
                            ratio: _ratio,
                            settings: _effectiveSettings,
                            imageProvider: _imageProvider,
                          ),
                        ),
                      ],
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        enabled: !_loadingBg,
                        leading: Icon(
                          Icons.open_with,
                          color: theme.colors.foreground,
                        ),
                        title: Text(
                          l10n.shareAdjustPosition,
                          style: theme.typography.body.sm.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          _template.allowsMediaPan
                              ? l10n.shareAdjustHintPannable
                              : l10n.shareAdjustHintFixed,
                          style: theme.typography.body.sm.copyWith(
                            color: chipMuted,
                            fontSize: 11,
                          ),
                        ),
                        trailing: Icon(Icons.chevron_right, color: chipMuted),
                        onTap: _loadingBg ? null : _openLayoutEditor,
                      ),
                    ],
                  ),
                ),
              ),
              // Kontrol + editor (selalu terbuka)
              Expanded(
                flex: 6,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  children: [
                    Text(
                      l10n.shareSectionBackdrop,
                      style: theme.typography.body.sm.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Gap(8),
                    if (_loadingBg)
                      SizedBox(
                        height: 76,
                        child: ShareSkeleton(
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              for (var i = 0; i < 6; i++) ...[
                                Bone(
                                  width: 72,
                                  height: 72,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                if (i < 5) const Gap(8),
                              ],
                            ],
                          ),
                        ),
                      )
                    else
                      SizedBox(
                        height: 76,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            _SourceChip(
                              label: l10n.shareChipNoBackdrop,
                              selected:
                                  _bgSource == ShareBgSource.none ||
                                  _template.forcesNoPhoto,
                              selectedBorder: chipSelected,
                              gradient: _settings.backdropColors,
                              onTap: () => setState(() {
                                _bgSource = ShareBgSource.none;
                              }),
                            ),
                            const Gap(8),
                            _SourceChip(
                              label: l10n.shareChipExplorer,
                              selected: false,
                              selectedBorder: chipSelected,
                              icon: Icons.travel_explore,
                              onTap: canExplore ? _openImageExplorer : null,
                            ),
                            const Gap(8),
                            _SourceChip(
                              label: l10n.shareChipGallery,
                              selected:
                                  _bgSource == ShareBgSource.device &&
                                  (_localImageFile != null ||
                                      _localVideoFile != null),
                              selectedBorder: chipSelected,
                              icon: _localVideoFile != null
                                  ? Icons.videocam_outlined
                                  : Icons.photo_outlined,
                              onTap: _template.forcesNoPhoto
                                  ? null
                                  : () => _pickFromSource(ImageSource.gallery),
                              onLongPress: _localImageFile != null
                                  ? () => _openImageFullscreen(
                                      FileImage(_localImageFile!),
                                    )
                                  : null,
                              preview: _localImageFile != null
                                  ? FileImage(_localImageFile!)
                                  : null,
                            ),
                            const Gap(8),
                            _SourceChip(
                              label: l10n.shareChipCamera,
                              selected: false,
                              selectedBorder: chipSelected,
                              icon: Icons.camera_alt_outlined,
                              onTap: _template.forcesNoPhoto
                                  ? null
                                  : () => _pickFromSource(ImageSource.camera),
                            ),
                            const Gap(8),
                            for (final img in _wordImages) ...[
                              _SourceChip(
                                label: l10n.shareChipWord,
                                selected:
                                    _bgSource == ShareBgSource.wordImage &&
                                    _wordImageUrl == img.url,
                                selectedBorder: chipSelected,
                                preview: CachedNetworkImageProvider(img.url),
                                onTap: _template.forcesNoPhoto
                                    ? null
                                    : () => setState(() {
                                        _bgSource = ShareBgSource.wordImage;
                                        _wordImageUrl = img.url;
                                        _localImageFile = null;
                                        _localVideoFile = null;
                                      }),
                                onLongPress: () => _openImageFullscreen(
                                  CachedNetworkImageProvider(img.url),
                                ),
                              ),
                              const Gap(8),
                            ],
                            for (var i = 0; i < _bgItems.length; i++) ...[
                              _SourceChip(
                                label: _bgItems[i].isVideo
                                    ? l10n.shareVideo
                                    : shareProviderLabel(_bgItems[i].provider),
                                selected:
                                    _bgSource == ShareBgSource.stock &&
                                    _selectedBgIndex == i &&
                                    !_template.forcesNoPhoto,
                                selectedBorder: chipSelected,
                                preview: CachedNetworkImageProvider(
                                  _bgItems[i].thumbUrl,
                                ),
                                showPlay: _bgItems[i].isVideo,
                                onTap: _template.forcesNoPhoto
                                    ? null
                                    : () => setState(() {
                                        _bgSource = ShareBgSource.stock;
                                        _selectedBgIndex = i;
                                        _localImageFile = null;
                                        _localVideoFile = null;
                                        _wordImageUrl = null;
                                      }),
                                onLongPress: () => _openImageFullscreen(
                                  CachedNetworkImageProvider(
                                    _bgItems[i].thumbUrl,
                                  ),
                                ),
                              ),
                              const Gap(8),
                            ],
                          ],
                        ),
                      ),
                    if (_bgSource == ShareBgSource.stock &&
                        !_template.forcesNoPhoto &&
                        (_selectedStock?.provider == 'unsplash' ||
                            _selectedStock?.provider == 'openverse'))
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: ImageCredit(
                          attribution: _selectedStock!.attribution,
                        ),
                      ),
                    if (_degraded && _bgItems.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          l10n.shareStockUnavailable,
                          style: theme.typography.body.sm.copyWith(color: chipMuted),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        l10n.shareThumbHint,
                        style: theme.typography.body.sm.copyWith(
                          color: chipMuted,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const Gap(12),
                    labeledChipRow(
                      title: l10n.shareSectionStyle,
                      chips: ShareTemplateId.values.map((t) {
                        return styleChip(
                          label: shareTemplateLabel(t, l10n),
                          selected: _template == t,
                          onSelected: (_) {
                            setState(() {
                              _template = t;
                              if (t.forcesNoPhoto) {
                                _bgSource = ShareBgSource.none;
                              } else if (_bgSource == ShareBgSource.none &&
                                  _bgItems.isNotEmpty) {
                                _bgSource = ShareBgSource.stock;
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const Gap(8),
                    labeledChipRow(
                      title: l10n.shareSectionRatio,
                      chips: ShareRatioId.values.map((r) {
                        return styleChip(
                          label: r.label,
                          selected: _ratio == r,
                          onSelected: (_) => setState(() => _ratio = r),
                        );
                      }).toList(),
                    ),
                    if (widget.detail.meanings.length > 1) ...[
                      const Gap(8),
                      labeledChipRow(
                        title: l10n.shareSectionMeaning,
                        chips: [
                          styleChip(
                            label: l10n.shareMeaningAll,
                            selected: _settings.showAllMeanings,
                            onSelected: (_) {
                              setState(() {
                                _settings = _settings.copyWith(
                                  showAllMeanings: true,
                                );
                              });
                            },
                          ),
                          for (
                            var i = 0;
                            i < widget.detail.meanings.length;
                            i++
                          )
                            styleChip(
                              label:
                                  widget.detail.meanings[i].wordClassBracket ??
                                  widget.detail.meanings[i].wordClassName ??
                                  l10n.shareMeaningNth(i + 1),
                              selected:
                                  !_settings.showAllMeanings &&
                                  _meaningIndex == i,
                              onSelected: (_) {
                                setState(() {
                                  _meaningIndex = i;
                                  _settings = _settings.copyWith(
                                    showAllMeanings: false,
                                  );
                                });
                                _loadBackgrounds(1);
                              },
                            ),
                        ],
                      ),
                    ],
                    const Gap(16),
                    Text(
                      l10n.shareSectionEditor,
                      style: theme.typography.body.sm.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Gap(8),
                    labeledChipRow(
                      title: l10n.shareSectionFont,
                      chips: ShareFontPair.values.map((f) {
                        return styleChip(
                          label: shareFontLabel(f, l10n),
                          selected: _settings.fontPair == f,
                          onSelected: (_) => setState(() {
                            _settings = _settings.copyWith(fontPair: f);
                          }),
                        );
                      }).toList(),
                    ),
                    const Gap(8),
                    Row(
                      children: [
                        SizedBox(
                          width: 44,
                          child: Text(
                            l10n.shareLabelColor,
                            style: theme.typography.body.sm.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                for (final c in ShareTextColorId.values) ...[
                                  GestureDetector(
                                    onTap: () => setState(() {
                                      _settings = _settings.copyWith(
                                        textColorId: c,
                                      );
                                    }),
                                    child: Container(
                                      width: 32,
                                      height: 32,
                                      margin: const EdgeInsets.only(right: 8),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        color: c.lemma,
                                        border: Border.all(
                                          color: _settings.textColorId == c
                                              ? chipSelected
                                              : theme.colors.border,
                                          width: _settings.textColorId == c
                                              ? 2.5
                                              : 1,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Gap(8),
                    Row(
                      children: [
                        SizedBox(
                          width: 44,
                          child: Text(
                            l10n.shareLabelGradient,
                            style: theme.typography.body.sm.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                for (final g in ShareGradientId.values) ...[
                                  GestureDetector(
                                    onTap: () => setState(() {
                                      _settings = _settings.copyWith(
                                        gradientId: g,
                                        backdropKind:
                                            ShareBackdropKind.gradient,
                                      );
                                    }),
                                    child: Container(
                                      width: 40,
                                      height: 32,
                                      margin: const EdgeInsets.only(right: 8),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        gradient: LinearGradient(
                                          colors: g.colors,
                                        ),
                                        border: Border.all(
                                          color:
                                              _settings.backdropKind ==
                                                      ShareBackdropKind
                                                          .gradient &&
                                                  _settings.gradientId == g
                                              ? chipSelected
                                              : theme.colors.border,
                                          width:
                                              _settings.backdropKind ==
                                                      ShareBackdropKind
                                                          .gradient &&
                                                  _settings.gradientId == g
                                              ? 2.5
                                              : 1,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                                GestureDetector(
                                  onTap: _pickSolidColor,
                                  child: Container(
                                    width: 32,
                                    height: 32,
                                    margin: const EdgeInsets.only(right: 8),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      color: _settings.solidColor,
                                      border: Border.all(
                                        color:
                                            _settings.backdropKind ==
                                                ShareBackdropKind.solid
                                            ? chipSelected
                                            : theme.colors.border,
                                        width:
                                            _settings.backdropKind ==
                                                ShareBackdropKind.solid
                                            ? 2.5
                                            : 1,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Gap(8),
                    Text(l10n.shareLemmaSize, style: theme.typography.body.sm),
                    Slider(
                      value: _settings.lemmaFontScale.clamp(0.7, 1.8),
                      min: 0.7,
                      max: 1.8,
                      divisions: 5,
                      activeColor: chipSelected,
                      label: _settings.lemmaFontScale.toStringAsFixed(2),
                      onChanged: (v) => setState(() {
                        _settings = _settings.copyWith(lemmaFontScale: v);
                      }),
                    ),
                    Text(l10n.shareBodySize, style: theme.typography.body.sm),
                    Slider(
                      value: _settings.bodyFontScale.clamp(0.7, 1.6),
                      min: 0.7,
                      max: 1.6,
                      divisions: 5,
                      activeColor: chipSelected,
                      label: _settings.bodyFontScale.toStringAsFixed(2),
                      onChanged: (v) => setState(() {
                        _settings = _settings.copyWith(bodyFontScale: v);
                      }),
                    ),
                    if (_template.usesOverlay) ...[
                      Text(l10n.shareOverlayThickness, style: theme.typography.body.sm),
                      Slider(
                        value: _settings.overlayStrength,
                        min: 0,
                        max: 1,
                        divisions: 20,
                        activeColor: chipSelected,
                        label: _settings.overlayStrength.toStringAsFixed(2),
                        onChanged: (v) => setState(() {
                          _settings = _settings.copyWith(overlayStrength: v);
                        }),
                      ),
                    ],
                    settingsSwitchRow(
                      label: l10n.shareShowWordClass,
                      value: _settings.showWordClass,
                      onChange: (v) => setState(() {
                        _settings = _settings.copyWith(showWordClass: v);
                      }),
                    ),
                    const Gap(8),
                    settingsSwitchRow(
                      label: l10n.shareShowTranslation,
                      value: _settings.showPadanan,
                      onChange: (v) => setState(() {
                        _settings = _settings.copyWith(showPadanan: v);
                      }),
                    ),
                    const Gap(8),
                    settingsSwitchRow(
                      label: l10n.shareShowDefinition,
                      value: _settings.showDefinition,
                      onChange: (v) => setState(() {
                        _settings = _settings.copyWith(showDefinition: v);
                      }),
                    ),
                    const Gap(8),
                    settingsSwitchRow(
                      label: l10n.shareShowExample,
                      value:
                          _settings.showExample && _meaning.examples.isNotEmpty,
                      enabled: _meaning.examples.isNotEmpty,
                      onChange: (v) => setState(() {
                        _settings = _settings.copyWith(showExample: v);
                      }),
                    ),
                    const Gap(8),
                    settingsSwitchRow(
                      label: _mustCredit
                          ? l10n.shareWatermarkRequired
                          : l10n.shareWatermarkToggle,
                      value: _effectiveSettings.showWatermark,
                      enabled: !_mustCredit,
                      onChange: (v) => setState(() {
                        _settings = _settings.copyWith(showWatermark: v);
                      }),
                    ),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Divider(height: 1, color: theme.colors.border),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: FButton(
                              variant: FButtonVariant.outline,
                              onPress: (_saving || _sharing || _loadingBg)
                                  ? null
                                  : _onSave,
                              prefix: _saving
                                  ? const FCircularProgress()
                                  : null,
                              child: Text(l10n.shareSave),
                            ),
                          ),
                          const Gap(12),
                          Expanded(
                            child: FButton(
                              onPress: (_sharing || _saving || _loadingBg)
                                  ? null
                                  : _onShare,
                              prefix: _sharing
                                  ? const FCircularProgress()
                                  : null,
                              child: Text(l10n.shareShare),
                            ),
                          ),
                        ],
                      ),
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

class _SourceChip extends StatelessWidget {
  const _SourceChip({
    required this.label,
    required this.selected,
    this.onTap,
    this.onLongPress,
    this.preview,
    this.icon,
    this.gradient,
    this.selectedBorder,
    this.showPlay = false,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final ImageProvider? preview;
  final IconData? icon;
  final List<Color>? gradient;
  final Color? selectedBorder;
  final bool showPlay;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final border = selected
        ? (selectedBorder ?? theme.colors.primary)
        : theme.colors.border;
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Opacity(
        opacity: onTap == null ? 0.4 : 1,
        child: Container(
          width: 72,
          height: 72,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: border, width: selected ? 2.5 : 1),
            gradient: preview == null && gradient != null
                ? LinearGradient(colors: gradient!)
                : null,
            color: preview == null && gradient == null
                ? theme.colors.secondary
                : null,
            image: preview != null
                ? DecorationImage(image: preview!, fit: BoxFit.cover)
                : null,
          ),
          child: preview == null
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null)
                      Icon(
                        icon,
                        size: 22,
                        color: gradient != null
                            ? Colors.white
                            : theme.colors.foreground,
                      ),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: gradient != null
                            ? Colors.white
                            : theme.colors.foreground,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                )
              : (showPlay
                    ? const Icon(Icons.play_circle_fill, color: Colors.white)
                    : null),
        ),
      ),
    );
  }
}

/// Kartu di luar viewport tapi tetap dipaint, supaya `toImage` punya layer.
class _OffscreenCaptureBox extends StatelessWidget {
  const _OffscreenCaptureBox({
    required this.boundaryKey,
    required this.ratio,
    required this.child,
  });

  final GlobalKey boundaryKey;
  final ShareRatioId ratio;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 0,
      height: 0,
      child: OverflowBox(
        alignment: Alignment.topLeft,
        minWidth: ratio.width,
        maxWidth: ratio.width,
        minHeight: ratio.height,
        maxHeight: ratio.height,
        child: Transform.translate(
          offset: const Offset(-10000, 0),
          child: IgnorePointer(
            child: RepaintBoundary(key: boundaryKey, child: child),
          ),
        ),
      ),
    );
  }
}
