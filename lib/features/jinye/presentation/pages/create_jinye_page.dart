import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/layout/shell_bottom_nav_inset.dart';
import '../../../../core/network/api_error_text.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/utils/mention_text_editing_controller.dart';
import '../../../../shared/widgets/attachment_images_field.dart';
import '../../../../shared/widgets/thread_message.dart';
import '../../../../shared/widgets/dismiss_keyboard_on_tap.dart';
import '../../../../shared/widgets/floating_overlay_icon_button.dart';
import '../../../../shared/widgets/keyboard_dismiss_exclusion.dart';
import '../../../../shared/widgets/listenable_selector_builder.dart';
import '../../../../shared/widgets/record_thread_audio_sheet.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../comment/presentation/providers/mention_suggest_providers.dart';
import '../../../comment/presentation/widgets/mention_suggest_overlay.dart';
import '../../data/jinye_providers.dart';
import '../../domain/jinye_models.dart';
import '../../jinye_router.dart';
import '../providers/jinye_create_quota_provider.dart';
import '../utils/jinye_quota_message.dart';
import '../widgets/jinye_create_quota_gate.dart';
import '../widgets/jinye_create_photo_caption_layer.dart';
import '../widgets/jinye_create_style_sheet.dart';
import '../widgets/jinye_create_photo_strip.dart';
import '../widgets/jinye_ask_card.dart';
import '../widgets/jinye_create_story_dock.dart';
import '../../domain/jinye_canvas_colors.dart';
import '../../domain/jinye_hex_color.dart';

bool _jinyeCreateCanSubmit({
  required bool isAuth,
  required bool quotaReady,
  required bool submitting,
  required bool anyImageUploading,
  required bool askMode,
  required String trimmed,
  required String askLemma,
  required bool hasImagesReady,
  required bool hasAudio,
  required int maxBody,
}) {
  if (!isAuth || !quotaReady || submitting || anyImageUploading) {
    return false;
  }
  if (askMode) {
    return askLemma.isNotEmpty &&
        askLemma.length <= 80 &&
        !askLemma.contains('\n');
  }
  return trimmed.length <= maxBody &&
      (trimmed.isNotEmpty || hasImagesReady || hasAudio);
}

/// Form kirim Jinye (teks / suara / foto). CTA di [FScaffold.footer].
class CreateJinyePage extends HookConsumerWidget {
  const CreateJinyePage({super.key});

  static const _maxBody = 500;

  /// Highlight counter saat sisa sedikit (pola chat publik).
  static const _bodyCountWarnAt = 450;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final auth = ref.watch(authStatusProvider).value;
    final isAuth = auth?.isAuth ?? false;
    final quota = ref.watch(jinyeCreateQuotaProvider);
    final body = useMemoized(MentionTextEditingController.new);
    useEffect(() => body.dispose, [body]);
    final bodyFocus = useFocusNode();
    final images = useState<List<AttachmentImageSlot>>(const []);
    final photoPickerKey = useMemoized(
      GlobalKey<AttachmentImagesFieldState>.new,
    );

    useEffect(() {
      if (!isAuth) return null;
      Future.microtask(
        () => ref.read(jinyeCreateQuotaProvider.notifier).refresh(),
      );
      return null;
    }, [isAuth]);

    useEffect(() {
      if (!isAuth || quota.loading || !quota.isReady) return null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        final routeCurrent = ModalRoute.of(context)?.isCurrent ?? false;
        if (!routeCurrent) return;
        final hasPhoto = images.value.any(
          (s) => s.localPath.isNotEmpty || s.uploaded != null,
        );
        if (hasPhoto || !bodyFocus.canRequestFocus) return;
        bodyFocus.requestFocus();
      });
      return null;
    }, [isAuth, quota.loading, quota.isReady]);

    final prevPhotoCount = useRef(0);
    useEffect(() {
      final count = images.value
          .where((s) => s.localPath.isNotEmpty || s.uploaded != null)
          .length;
      if (prevPhotoCount.value == 0 && count > 0 && isAuth) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!context.mounted) return;
          final routeCurrent = ModalRoute.of(context)?.isCurrent ?? false;
          if (!routeCurrent || !bodyFocus.canRequestFocus) return;
          bodyFocus.requestFocus();
          final end = body.text.length;
          body.selection = TextSelection.collapsed(offset: end);
        });
      }
      prevPhotoCount.value = count;
      return null;
    }, [images.value, isAuth]);

    final attachmentsEnabled = useState(true);
    final pendingAudio = useState<RecordedThreadAudio?>(null);
    final submitting = useState(false);
    final showAudioPanel = useState(false);
    final isLight = Theme.of(context).brightness == Brightness.light;
    final canvasColorHex = useState<String>(
      isLight
          ? JinyeHexColor.toHex(theme.colors.background)
          : JinyeCanvasColors.defaultHex,
    );
    final textColorHex = useState<String>(
      isLight ? JinyeHexColor.toHex(theme.colors.foreground) : '#FFFFFF',
    );
    final askMode = useState(false);
    final askPreview = useState<JinyeAskPreview?>(null);
    final askPreviewDebounce = useRef<Timer?>(null);

    useEffect(() {
      unawaited(AnalyticsService.instance.logJinyeCreateOpen());
      return null;
    }, const []);

    useEffect(() {
      // Capture before cleanup: ref is unsafe once the widget unmounts.
      final mentionSuggest = ref.read(
        mentionSuggestControllerProvider.notifier,
      );
      var askPreviewLive = true;

      void scheduleAskPreview() {
        askPreviewDebounce.value?.cancel();
        if (!askMode.value) return;
        final q = body.text.trim().replaceAll(RegExp(r'\s+'), ' ');
        if (q.isEmpty) {
          askPreview.value = null;
          return;
        }
        askPreview.value = null;
        askPreviewDebounce.value = Timer(
          const Duration(milliseconds: 400),
          () async {
            if (!askPreviewLive) return;
            try {
              final result = await ref
                  .read(jinyeRepositoryProvider)
                  .previewAsk(q);
              if (askPreviewLive) askPreview.value = result;
            } catch (_) {
              if (askPreviewLive) {
                askPreview.value = const JinyeAskPreview(
                  found: false,
                  lemma: '',
                );
              }
            }
          },
        );
      }

      void onBodyChanged() {
        // Baca ulang tiap ketikan: provider autoDispose, jadi notifier dari
        // build awal sudah dibuang saat overlay baru mount (setelah cek kuota).
        ref
            .read(mentionSuggestControllerProvider.notifier)
            .onTextChanged(body.text, body.selection.baseOffset);
        scheduleAskPreview();
      }

      body.addListener(onBodyChanged);
      return () {
        askPreviewLive = false;
        askPreviewDebounce.value?.cancel();
        body.removeListener(onBodyChanged);
        mentionSuggest.dismiss();
      };
    }, [body]);

    useEffect(() {
      if (!askMode.value) {
        askPreview.value = null;
        askPreviewDebounce.value?.cancel();
        return null;
      }
      final q = body.text.trim().replaceAll(RegExp(r'\s+'), ' ');
      if (q.isEmpty) {
        askPreview.value = null;
        return null;
      }
      askPreview.value = null;
      var live = true;
      askPreviewDebounce.value?.cancel();
      askPreviewDebounce.value = Timer(
        const Duration(milliseconds: 400),
        () async {
          try {
            final result = await ref
                .read(jinyeRepositoryProvider)
                .previewAsk(q);
            if (live) askPreview.value = result;
          } catch (_) {
            if (live) {
              askPreview.value = const JinyeAskPreview(found: false, lemma: '');
            }
          }
        },
      );
      return () {
        live = false;
        askPreviewDebounce.value?.cancel();
      };
    }, [askMode.value]);

    void promptLogin() {
      showFToast(context: context, title: Text(l10n.jinyeLoginFirst));
      context.push('/login');
    }

    void leaveAskMode() {
      if (!askMode.value) return;
      askPreviewDebounce.value?.cancel();
      askMode.value = false;
    }

    Future<void> pickAudio() async {
      if (askMode.value) leaveAskMode();
      if (!isAuth || submitting.value) {
        if (!isAuth) promptLogin();
        return;
      }
      final recorded = await showRecordThreadAudioSheet(
        context,
        title: l10n.jinyeRecordSheetTitle,
        subtitle: l10n.jinyeRecordSheetSubtitle,
        submitLabel: l10n.jinyeRecordSheetUse,
      );
      if (recorded != null) {
        pendingAudio.value = recorded;
        showAudioPanel.value = true;
      }
    }

    Future<void> clearAudio() async {
      final prev = pendingAudio.value;
      pendingAudio.value = null;
      showAudioPanel.value = false;
      if (prev != null) {
        try {
          if (await prev.file.exists()) await prev.file.delete();
        } catch (_) {}
      }
    }

    Future<void> toggleAudioChip() async {
      if (askMode.value) leaveAskMode();
      if (!isAuth) {
        promptLogin();
        return;
      }
      if (submitting.value) return;
      if (showAudioPanel.value) {
        showAudioPanel.value = false;
        return;
      }
      showAudioPanel.value = true;
      if (pendingAudio.value == null) {
        await pickAudio();
        if (pendingAudio.value == null) {
          showAudioPanel.value = false;
        }
      }
    }

    Future<Either<AttachmentUploadFailure, AttachmentUploadedImage>>
    uploadJinyeImage(File file, {required bool isPrimary}) async {
      final uploader = ref.read(jinyeImageUploadServiceProvider);
      try {
        final refImg = await uploader.upload(file);
        return Either.right(
          AttachmentUploadedImage(
            url: refImg.url,
            providerFileId: refImg.providerFileId,
            isPrimary: isPrimary,
          ),
        );
      } on JinyeImageUploadUnavailable {
        return Either.left(
          AttachmentUploadFailure(
            l10n.jinyeStorageUnavailable,
            errorCode: 'IMAGE_UPLOAD_UNAVAILABLE',
          ),
        );
      } on DioException catch (e) {
        if (e.response?.statusCode == 503) {
          return Either.left(
            AttachmentUploadFailure(
              l10n.jinyeStorageUnavailable,
              errorCode: 'IMAGE_UPLOAD_UNAVAILABLE',
            ),
          );
        }
        return Either.left(
          AttachmentUploadFailure(l10n.jinyeImageUploadFailed),
        );
      } catch (_) {
        return Either.left(
          AttachmentUploadFailure(l10n.jinyeImageUploadFailed),
        );
      }
    }

    void toggleAskMode() {
      if (!isAuth) {
        promptLogin();
        return;
      }
      if (askMode.value) {
        leaveAskMode();
        return;
      }
      askMode.value = true;
      images.value = const [];
      pendingAudio.value = null;
      showAudioPanel.value = false;
      final one = body.text.replaceAll(RegExp(r'[\r\n]+'), ' ').trim();
      final clipped = one.length > 80 ? one.substring(0, 80) : one;
      if (clipped != body.text) body.text = clipped;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted || !bodyFocus.canRequestFocus) return;
        bodyFocus.requestFocus();
      });
    }

    void openPhotoSheet() {
      if (askMode.value) leaveAskMode();
      if (!isAuth) {
        promptLogin();
        return;
      }
      if (!attachmentsEnabled.value || submitting.value) return;
      photoPickerKey.currentState?.openPicker();
    }

    void removePhoto(String id) {
      if (submitting.value) return;
      photoPickerKey.currentState?.removeById(id);
      // Sinkron bila Offstage belum mount / state null.
      if (photoPickerKey.currentState == null) {
        images.value = [
          for (final s in images.value)
            if (s.id != id) s,
        ];
      }
    }

    Future<void> submit({bool skipImages = false}) async {
      if (!isAuth) {
        promptLogin();
        return;
      }
      final trimmed = body.text.trim();
      final askLemma = trimmed.replaceAll(RegExp(r'\s+'), ' ');
      final hasImagesReady = readyAttachmentImages(images.value).isNotEmpty;
      final hasAudio = pendingAudio.value != null;
      final quotaReady = !isAuth || quota.isReady;
      final canSubmit = _jinyeCreateCanSubmit(
        isAuth: isAuth,
        quotaReady: quotaReady,
        submitting: submitting.value,
        anyImageUploading: images.value.any((e) => e.uploading),
        askMode: askMode.value,
        trimmed: trimmed,
        askLemma: askLemma,
        hasImagesReady: hasImagesReady,
        hasAudio: hasAudio,
        maxBody: _maxBody,
      );
      if (!canSubmit && !skipImages) return;

      if (!skipImages &&
          attachmentsEnabled.value &&
          images.value.any((e) => e.uploading)) {
        showFToast(context: context, title: Text(l10n.jinyeWaitUpload));
        return;
      }

      submitting.value = true;
      try {
        final repo = ref.read(jinyeRepositoryProvider);
        if (askMode.value) {
          final item = await repo.create(askLemma: askLemma);
          unawaited(
            AnalyticsService.instance.logJinyeAskSubmit(jinyeId: item.id),
          );
          invalidateJinyeProfileSurfaces(ref, auth?.username);
          ref
              .read(jinyeCreateQuotaProvider.notifier)
              .applyAfterSuccessfulCreate();
          if (!context.mounted) return;
          showFToast(context: context, title: Text(l10n.jinyeCreateSuccess));
          final detailPath = JinyeRouter.detailPath(item.id);
          if (context.canPop()) context.pop();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!context.mounted) return;
            context.push(detailPath);
          });
          return;
        }
        final ready = skipImages || !attachmentsEnabled.value
            ? const <AttachmentUploadedImage>[]
            : readyAttachmentImages(images.value);

        if (!skipImages &&
            attachmentsEnabled.value &&
            images.value.isNotEmpty &&
            ready.isEmpty &&
            trimmed.isEmpty &&
            !hasAudio) {
          submitting.value = false;
          if (context.mounted) {
            await showAppErrorSheet(
              context,
              message: l10n.jinyeComposeNeedContent,
            );
          }
          return;
        }

        if (!skipImages &&
            attachmentsEnabled.value &&
            images.value.isNotEmpty &&
            ready.isEmpty &&
            (trimmed.isNotEmpty || hasAudio)) {
          submitting.value = false;
          if (!context.mounted) return;
          final sendAnyway = await showModalBottomSheet<bool>(
            context: context,
            useRootNavigator: true,
            isScrollControlled: true,
            useSafeArea: true,
            builder: (sheetContext) => Padding(
              padding: MediaQuery.of(sheetContext).viewInsets,
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FTileGroup(
                      children: [
                        FTile(
                          title: Text(l10n.jinyeAllImagesFailed),
                          subtitle: Text(l10n.jinyeAllImagesFailedBody),
                        ),
                        FTile(
                          title: const Text(''),
                          suffix: FButton(
                            variant: FButtonVariant.destructive,
                            onPress: () => Navigator.of(sheetContext).pop(true),
                            child: Text(l10n.jinyeSendWithoutImages),
                          ),
                        ),
                        FTile(
                          title: const Text(''),
                          suffix: FButton(
                            onPress: () =>
                                Navigator.of(sheetContext).pop(false),
                            child: Text(l10n.commonCancel),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
          if (sendAnyway == true) {
            await submit(skipImages: true);
          }
          return;
        }

        final audio = pendingAudio.value;
        final voiceOnly = trimmed.isEmpty && ready.isEmpty && audio != null;
        final item = await repo.create(
          body: trimmed,
          images: [
            for (final u in ready)
              JinyeImageRef(url: u.url, providerFileId: u.providerFileId),
          ],
          hasPendingAudio: voiceOnly,
          canvasColor: canvasColorHex.value,
          textColor: textColorHex.value,
        );
        unawaited(AnalyticsService.instance.logJinyeCreateSubmit());

        var audioFailed = false;
        var result = item;
        if (audio != null) {
          try {
            result = await repo.attachAudio(
              jinyeId: item.id,
              audioFile: audio.file,
              durationMs: audio.durationMs,
            );
          } catch (_) {
            audioFailed = true;
            if (voiceOnly) {
              try {
                await repo.delete(item.id);
              } catch (_) {}
              rethrow;
            }
          } finally {
            try {
              if (await audio.file.exists()) await audio.file.delete();
            } catch (_) {}
            pendingAudio.value = null;
          }
        }

        // Bubble + timeline profil + feed: tanpa ini Jinye baru tidak muncul
        // sampai pull-to-refresh / cold start.
        invalidateJinyeProfileSurfaces(ref, auth?.username);
        ref
            .read(jinyeCreateQuotaProvider.notifier)
            .applyAfterSuccessfulCreate();
        if (!context.mounted) return;
        showFToast(
          context: context,
          title: Text(
            audioFailed ? l10n.jinyeSentAudioFailed : l10n.jinyeCreateSuccess,
          ),
        );
        // Jangan pushReplacement: bentrok page key dengan shell/root
        // (GlobalKey / !keyReservation.contains). Pop create, lalu push detail.
        final detailPath = JinyeRouter.detailPath(result.id);
        if (context.canPop()) {
          context.pop();
        }
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!context.mounted) return;
          context.push(detailPath);
        });
      } on DioException catch (e) {
        if (!context.mounted) return;
        final code = e.apiCode;
        if (code == 'RATE_LIMITED') {
          final seconds = retryAfterSecondsFromDio(e);
          if (seconds != null) {
            ref
                .read(jinyeCreateQuotaProvider.notifier)
                .applyFromRetryAfterSeconds(seconds);
          } else {
            await ref.read(jinyeCreateQuotaProvider.notifier).refresh();
          }
        }
        if (!context.mounted) return;
        await showAppErrorSheet(context, message: _mapDio(e, l10n));
      } on JinyeImageUploadUnavailable {
        if (!context.mounted) return;
        await showAppErrorSheet(context, message: l10n.jinyeStorageUnavailable);
      } catch (_) {
        if (!context.mounted) return;
        await showAppErrorSheet(context, message: l10n.jinyeCreateFailed);
      } finally {
        submitting.value = false;
      }
    }

    final audio = pendingAudio.value;
    final audioSec = audio == null
        ? 0
        : (audio.durationMs / 1000).round().clamp(1, 60);

    final hasStoryPhoto = images.value.any(
      (s) => s.localPath.isNotEmpty || s.uploaded != null,
    );
    final canvasColor = JinyeCanvasColors.toColor(canvasColorHex.value);
    final textColor = JinyeHexColor.toColor(textColorHex.value);
    final canvasIsLight = canvasColor.computeLuminance() > 0.5;
    TextStyle canvasCountStyleForLength(int bodyLength) =>
        theme.typography.body.xs3.copyWith(
          color: bodyLength >= _bodyCountWarnAt
              ? theme.colors.destructive
              : textColor.withValues(alpha: 0.55),
        );
    final bodyFieldStyle = theme.typography.body.md.copyWith(
      color: textColor,
      height: 1.35,
    );
    final photoCount = images.value.length;

    void focusComposerForEdit({bool fromFloatingAddText = false}) {
      if (!isAuth || submitting.value) return;
      if (!bodyFocus.canRequestFocus) return;
      if (fromFloatingAddText) {
        unawaited(AnalyticsService.instance.logJinyeComposeAddTextTap());
      }
      bodyFocus.requestFocus();
      final end = body.text.length;
      body.selection = TextSelection.collapsed(offset: end);
    }

    void dismissComposerKeyboard() {
      if (!bodyFocus.hasFocus) return;
      bodyFocus.unfocus();
      unawaited(hideSoftKeyboard());
    }

    /// Tap canvas: edit (IME terbuka) → sembunyi; preview → fokus + IME.
    void onCanvasTapForKeyboard() {
      if (bodyFocus.hasFocus) {
        dismissComposerKeyboard();
        return;
      }
      focusComposerForEdit();
    }

    Future<void> openColorPicker() async {
      if (!isAuth || submitting.value) return;
      final picked = await showJinyeCreateStyleSheet(
        context,
        canvasHex: canvasColorHex.value,
        textHex: textColorHex.value,
      );
      if (picked != null) {
        canvasColorHex.value = picked.canvasHex;
        textColorHex.value = picked.textHex;
      }
    }

    final storyBodyStyle = bodyFieldStyle.copyWith(
      fontWeight: FontWeight.w600,
      // Tanpa blurRadius: blur teks digambar ulang tiap ketikan (lag).
      shadows: hasStoryPhoto
          ? const [Shadow(color: Color(0x8C000000), offset: Offset(0, 1))]
          : null,
    );

    // Latar footer sampai tepi layar, inset sama FBottomNavigationBar Home.
    final footerBar = DecoratedBox(
      decoration: BoxDecoration(
        color: canvasIsLight
            ? canvasColor
            : JinyeCanvasColors.footerBackground(canvasColor),
        border: Border(
          top: BorderSide(color: textColor.withValues(alpha: 0.14)),
        ),
      ),
      child: SafeArea(
        top: false,
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            12,
            6,
            12,
            8 + shellBottomNavBarInset(context),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showAudioPanel.value && audio != null) ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.jinyeCreateAudioReady(audioSec),
                        style: theme.typography.body.sm.copyWith(
                          color: textColor.withValues(alpha: 0.88),
                        ),
                      ),
                    ),
                    FButton(
                      variant: FButtonVariant.ghost,
                      onPress: submitting.value ? null : clearAudio,
                      child: Text(l10n.commonDelete),
                    ),
                    const Gap(4),
                    FButton(
                      variant: FButtonVariant.outline,
                      onPress: submitting.value || !isAuth ? null : pickAudio,
                      prefix: const Icon(FLucideIcons.mic, size: 14),
                      child: Text(l10n.jinyeCreateRerecord),
                    ),
                  ],
                ),
                const Gap(6),
              ],
              if (attachmentsEnabled.value) ...[
                if (images.value.isNotEmpty)
                  JinyeCreatePhotoStrip(
                    images: images.value,
                    enabled: isAuth && !submitting.value,
                    onRemove: removePhoto,
                  ),
                ListenableBuilder(
                  listenable: bodyFocus,
                  builder: (context, _) {
                    return JinyeCreateStoryDock(
                      enabled: isAuth && !submitting.value,
                      photoCount: photoCount,
                      canvasColor: canvasColor,
                      audioSelected: showAudioPanel.value || audio != null,
                      photoSemanticsLabel: photoCount == 0
                          ? l10n.jinyeCreateDockPhotoSemantics
                          : l10n.jinyeCreateChipPhotoCount(photoCount),
                      colorSemanticsLabel: l10n.jinyeCreateDockColorSemantics,
                      audioSemanticsLabel: audio != null
                          ? l10n.jinyeCreateChipAudioReady(audioSec)
                          : l10n.jinyeCreateDockAudioSemantics,
                      onPhotoTap: openPhotoSheet,
                      onColorTap: openColorPicker,
                      onAudioTap: toggleAudioChip,
                      onAskTap: toggleAskMode,
                      askSelected: askMode.value,
                      askSemanticsLabel: l10n.jinyeAskMode,
                      onCaptionTap: photoCount == 0
                          ? null
                          : () => focusComposerForEdit(),
                      captionActive: bodyFocus.hasFocus,
                      captionSemanticsLabel:
                          l10n.jinyeCreateDockCaptionSemantics,
                    );
                  },
                ),
              ],
              const Gap(8),
              // Rebuild tombol hanya saat boleh-kirim berubah, bukan tiap
              // ketikan.
              ListenableSelectorBuilder<bool>(
                listenable: body,
                selector: () {
                  final trimmed = body.text.trim();
                  return _jinyeCreateCanSubmit(
                    isAuth: isAuth,
                    quotaReady: !isAuth || quota.isReady,
                    submitting: submitting.value,
                    anyImageUploading: images.value.any((e) => e.uploading),
                    askMode: askMode.value,
                    trimmed: trimmed,
                    askLemma: trimmed.replaceAll(RegExp(r'\s+'), ' '),
                    hasImagesReady: readyAttachmentImages(images.value)
                        .isNotEmpty,
                    hasAudio: audio != null,
                    maxBody: _maxBody,
                  );
                },
                builder: (context, canSubmit) {
                  return FButton(
                    onPress: canSubmit
                        ? () => submit()
                        : (!isAuth ? promptLogin : null),
                    prefix: submitting.value ? const FCircularProgress() : null,
                    child: Text(
                      submitting.value
                          ? l10n.jinyeCreateSubmitting
                          : l10n.jinyeCreateSubmit,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: canvasIsLight
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
      child: FScaffold(
        childPad: false,
        resizeToAvoidBottomInset: true,
        footer: (isAuth && quota.loading) || (isAuth && !quota.isReady)
            ? null
            : footerBar,
        child: ColoredBox(
          color: canvasColor,
          child: isAuth && quota.loading
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _JinyeCreateAppBar(textColor: textColor, showClose: true),
                    const Expanded(child: Center(child: FCircularProgress())),
                  ],
                )
              : isAuth && !quota.isReady
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _JinyeCreateAppBar(textColor: textColor, showClose: true),
                    Expanded(
                      child: SafeArea(
                        top: false,
                        child: JinyeCreateQuotaGate(
                          textColor: textColor,
                          mutedColor: textColor.withValues(alpha: 0.72),
                          onBack: () => _leaveCreateJinye(context),
                        ),
                      ),
                    ),
                  ],
                )
              : Stack(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _JinyeCreateAppBar(
                          textColor: textColor,
                          showClose: false,
                        ),
                        Expanded(
                          child: KeyboardDismissExclusion(
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                if (hasStoryPhoto)
                                  RepaintBoundary(
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: onCanvasTapForKeyboard,
                                      child: _JinyeCreateStoryPreview(
                                        // Caption live di
                                        // JinyeCreatePhotoCaptionLayer;
                                        // jangan dobel di preview.
                                        bodyText: '',
                                        images: images.value,
                                        hasAudio: audio != null,
                                        audioSeconds: audioSec,
                                        emptyLabel: '',
                                        topPad: 8,
                                        canvasColor: canvasColor,
                                        textColor: textColor,
                                      ),
                                    ),
                                  )
                                else
                                  // Saat fokus, teks tidak tampil di
                                  // pratinjau: jangan rebuild tiap ketikan.
                                  ListenableSelectorBuilder<
                                    ({String previewText, bool hasText})
                                  >(
                                    listenable: Listenable.merge([
                                      body,
                                      bodyFocus,
                                    ]),
                                    selector: () {
                                      final trimmed = body.text.trim();
                                      return (
                                        previewText: bodyFocus.hasFocus
                                            ? ''
                                            : trimmed,
                                        hasText: trimmed.isNotEmpty,
                                      );
                                    },
                                    builder: (context, sel) {
                                      return Semantics(
                                        button: sel.hasText,
                                        label: sel.hasText
                                            ? l10n.jinyeCreateTapPreviewToEdit
                                            : (askMode.value
                                                  ? l10n.jinyeAskModeHint
                                                  : l10n.jinyeCreateBodyHint),
                                        child: GestureDetector(
                                          behavior: HitTestBehavior.opaque,
                                          onTap: onCanvasTapForKeyboard,
                                          child: IgnorePointer(
                                            child: _JinyeCreateStoryPreview(
                                              bodyText: askMode.value
                                                  ? ''
                                                  : sel.previewText,
                                              images: images.value,
                                              hasAudio: audio != null,
                                              audioSeconds: audioSec,
                                              emptyLabel: '',
                                              topPad: 8,
                                              canvasColor: canvasColor,
                                              textColor: textColor,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                if (askMode.value)
                                  ListenableSelectorBuilder<bool>(
                                    listenable: body,
                                    selector: () => body.text.trim().isEmpty,
                                    builder: (context, isEmpty) {
                                      if (isEmpty) {
                                        return const SizedBox.shrink();
                                      }
                                      return Positioned(
                                        left: 20,
                                        right: 20,
                                        bottom: 12,
                                        child: JinyeAskLemmaPreview(
                                          preview: askPreview.value,
                                        ),
                                      );
                                    },
                                  ),
                                if (!isAuth)
                                  SafeArea(
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          FAlert(
                                            title: Text(l10n.jinyeLoginFirst),
                                          ),
                                          const Gap(8),
                                          FButton(
                                            variant: FButtonVariant.outline,
                                            onPress: promptLogin,
                                            child: Text(
                                              l10n.commonLoginRequiredShort,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                else if (hasStoryPhoto)
                                  JinyeCreatePhotoCaptionLayer(
                                    controller: body,
                                    focusNode: bodyFocus,
                                    textColorHex: textColorHex.value,
                                    maxLength: _maxBody,
                                    enabled: !submitting.value,
                                    bodyCountWarnAt: _bodyCountWarnAt,
                                    countMutedColor: Colors.white.withValues(
                                      alpha: 0.55,
                                    ),
                                    destructiveColor: theme.colors.destructive,
                                  )
                                else if (askMode.value)
                                  Align(
                                    alignment: Alignment.center,
                                    child: JinyeAskComposeOverlay(
                                      controller: body,
                                      focusNode: bodyFocus,
                                      textColor: textColor,
                                      enabled: !submitting.value && isAuth,
                                      maxLength: 80,
                                      countStyleForLength:
                                          canvasCountStyleForLength,
                                      hint: l10n.jinyeAskModeHint,
                                    ),
                                  )
                                else
                                  _JinyeCreatePlainBodyField(
                                    controller: body,
                                    focusNode: bodyFocus,
                                    storyBodyStyle: storyBodyStyle,
                                    textColor: textColor,
                                    enabled: !submitting.value && isAuth,
                                    maxBody: _maxBody,
                                    bodyCountWarnAt: _bodyCountWarnAt,
                                    hint: l10n.jinyeCreateBodyHint,
                                    countStyleForLength:
                                        canvasCountStyleForLength,
                                  ),
                                if (isAuth &&
                                    !askMode.value &&
                                    !submitting.value)
                                  MentionSuggestOverlay(
                                    controller: body,
                                    onSelect: (username) {
                                      insertIntoComposer(body, username);
                                      unawaited(
                                        AnalyticsService.instance
                                            .logJinyeComposeMentionInsert(),
                                      );
                                    },
                                  ),
                                if (hasStoryPhoto &&
                                    isAuth &&
                                    !submitting.value)
                                  ListenableBuilder(
                                    listenable: bodyFocus,
                                    builder: (context, _) {
                                      if (bodyFocus.hasFocus) {
                                        return const SizedBox.shrink();
                                      }
                                      return Positioned(
                                        right: 12,
                                        bottom: 12,
                                        child: SafeArea(
                                          top: false,
                                          child: IconButton(
                                            style:
                                                floatingOverlayIconButtonStyle(
                                                  context,
                                                ),
                                            tooltip: l10n.jinyeComposeAddText,
                                            onPressed: () =>
                                                focusComposerForEdit(
                                                  fromFloatingAddText: true,
                                                ),
                                            icon: Icon(
                                              FLucideIcons.type,
                                              size: 20,
                                              color: theme.colors.foreground,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (attachmentsEnabled.value)
                      Offstage(
                        child: AttachmentImagesField(
                          key: photoPickerKey,
                          openPickerOnMount: false,
                          enabled: isAuth,
                          busy: submitting.value,
                          maxImages: 4,
                          maxSizeMb: 5,
                          images: images.value,
                          onChanged: (next) {
                            final added = next.length - images.value.length;
                            images.value = next;
                            if (added > 0) {
                              unawaited(
                                AnalyticsService.instance
                                    .logJinyeCreatePhotoAdd(count: added),
                              );
                            }
                          },
                          disabledHint: l10n.jinyeCreatePhotoLoginHint,
                          disabledActionLabel: l10n.commonLoginRequiredShort,
                          onDisabledAction: promptLogin,
                          onUnavailable: () {
                            attachmentsEnabled.value = false;
                            images.value = const [];
                          },
                          upload: uploadJinyeImage,
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

void _leaveCreateJinye(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go('/');
  }
}

/// Bar atas compose / jeda kuota: back kiri; tutup kanan hanya saat jeda.
class _JinyeCreateAppBar extends StatelessWidget {
  const _JinyeCreateAppBar({required this.textColor, required this.showClose});

  final Color textColor;
  final bool showClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          children: [
            Semantics(
              button: true,
              label: l10n.commonBack,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _leaveCreateJinye(context),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Icon(
                    FLucideIcons.chevronLeft,
                    size: 22,
                    color: textColor,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Text(
                l10n.jinyeCreateTitle,
                textAlign: TextAlign.center,
                style: theme.typography.body.md.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (showClose)
              Semantics(
                button: true,
                label: l10n.commonClose,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _leaveCreateJinye(context),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Icon(FLucideIcons.x, size: 22, color: textColor),
                  ),
                ),
              )
            else
              const SizedBox(width: 34),
          ],
        ),
      ),
    );
  }
}

/// Teks polos: rebuild hanya subtree ini (fokus / counter), bukan seluruh page.
class _JinyeCreatePlainBodyField extends StatelessWidget {
  const _JinyeCreatePlainBodyField({
    required this.controller,
    required this.focusNode,
    required this.storyBodyStyle,
    required this.textColor,
    required this.enabled,
    required this.maxBody,
    required this.bodyCountWarnAt,
    required this.hint,
    required this.countStyleForLength,
  });

  final MentionTextEditingController controller;
  final FocusNode focusNode;
  final TextStyle storyBodyStyle;
  final Color textColor;
  final bool enabled;
  final int maxBody;
  final int bodyCountWarnAt;
  final String hint;
  final TextStyle Function(int bodyLength) countStyleForLength;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Align(
      alignment: Alignment.center,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
        child: Material(
          type: MaterialType.transparency,
          child: ListenableBuilder(
            listenable: focusNode,
            builder: (context, _) {
              final focused = focusNode.hasFocus;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  TextField(
                    controller: controller,
                    focusNode: focusNode,
                    maxLines: 8,
                    minLines: 1,
                    maxLength: maxBody,
                    textAlign: TextAlign.center,
                    enabled: enabled,
                    style: storyBodyStyle.copyWith(
                      color: focused
                          ? textColor
                          : textColor.withValues(alpha: 0),
                    ),
                    cursorColor: textColor,
                    showCursor: focused,
                    keyboardType: TextInputType.multiline,
                    textInputAction: TextInputAction.newline,
                    decoration: InputDecoration(
                      isDense: true,
                      counterText: '',
                      border: InputBorder.none,
                      filled: false,
                      hintText: focused ? hint : null,
                      hintStyle: storyBodyStyle.copyWith(
                        color: textColor.withValues(alpha: 0.45),
                        fontWeight: FontWeight.w500,
                      ),
                      contentPadding: const EdgeInsets.fromLTRB(4, 8, 4, 22),
                    ),
                  ),
                  if (focused)
                    ListenableBuilder(
                      listenable: controller,
                      builder: (context, _) {
                        final bodyLength = controller.text.characters.length;
                        return PositionedDirectional(
                          end: 0,
                          bottom: 0,
                          child: IgnorePointer(
                            child: Semantics(
                              label: l10n.jinyeCreateBodyCharCount(
                                bodyLength,
                                maxBody,
                              ),
                              child: Text(
                                l10n.jinyeCreateBodyCharCount(
                                  bodyLength,
                                  maxBody,
                                ),
                                style: countStyleForLength(bodyLength),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _JinyeCreateStoryPreview extends StatelessWidget {
  const _JinyeCreateStoryPreview({
    required this.bodyText,
    required this.images,
    required this.hasAudio,
    required this.audioSeconds,
    required this.emptyLabel,
    required this.topPad,
    required this.canvasColor,
    required this.textColor,
  });

  final String bodyText;
  final List<AttachmentImageSlot> images;
  final bool hasAudio;
  final int audioSeconds;
  final String emptyLabel;
  final double topPad;
  final Color canvasColor;
  final Color textColor;

  AttachmentImageSlot? get _previewSlot {
    for (final slot in images) {
      if (slot.localPath.isNotEmpty || slot.uploaded != null) return slot;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final slot = _previewSlot;

    if (slot == null) {
      final display = bodyText.isNotEmpty ? bodyText : emptyLabel;
      return Padding(
        padding: EdgeInsets.fromLTRB(24, topPad, 24, 16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (hasAudio) ...[
              Icon(
                FLucideIcons.mic,
                size: 32,
                color: textColor.withValues(alpha: 0.9),
              ),
              const Gap(8),
              Text(
                '$audioSeconds dtk',
                style: theme.typography.body.sm.copyWith(
                  color: textColor.withValues(alpha: 0.72),
                ),
              ),
              if (bodyText.isNotEmpty) const Gap(16),
            ],
            if (display.trim().isNotEmpty)
              Text.rich(
                buildThreadMentionTextSpan(
                  display,
                  baseStyle: theme.typography.body.sm.copyWith(
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                    color: bodyText.isEmpty
                        ? textColor.withValues(alpha: 0.55)
                        : textColor,
                  ),
                  mentionStyle: theme.typography.body.sm.copyWith(
                    height: 1.35,
                    fontWeight: FontWeight.w800,
                    color: theme.colors.primary,
                  ),
                  hashtagStyle: theme.typography.body.sm.copyWith(
                    height: 1.35,
                    fontWeight: FontWeight.w800,
                    color: theme.colors.primary,
                  ),
                ),
                textAlign: TextAlign.center,
              ),
          ],
        ),
      );
    }

    final Widget photoLayer = slot.localPath.isNotEmpty
        ? Image.file(
            File(slot.localPath),
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            gaplessPlayback: true,
          )
        : Image.network(
            slot.uploaded!.url,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            gaplessPlayback: true,
          );

    return ColoredBox(
      color: canvasColor,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(child: RepaintBoundary(child: photoLayer)),
          if (slot.uploading)
            Positioned.fill(
              child: ColoredBox(
                color: Colors.black.withValues(alpha: 0.45),
                child: const Center(child: FCircularProgress()),
              ),
            ),
          if (bodyText.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0),
                      Colors.black.withValues(alpha: 0.65),
                    ],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
                  child: Text.rich(
                    buildThreadMentionTextSpan(
                      bodyText,
                      baseStyle: theme.typography.body.sm.copyWith(
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                        shadows: const [
                          Shadow(color: Color(0x99000000), blurRadius: 8),
                        ],
                      ),
                      mentionStyle: theme.typography.body.sm.copyWith(
                        height: 1.35,
                        fontWeight: FontWeight.w800,
                        color: theme.colors.primary,
                        shadows: const [
                          Shadow(color: Color(0x99000000), blurRadius: 8),
                        ],
                      ),
                      hashtagStyle: theme.typography.body.sm.copyWith(
                        height: 1.35,
                        fontWeight: FontWeight.w800,
                        color: theme.colors.primary,
                        shadows: const [
                          Shadow(color: Color(0x99000000), blurRadius: 8),
                        ],
                      ),
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 6,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

String _mapDio(DioException error, AppLocalizations l10n) {
  final code = error.apiCode;
  if (code == 'RATE_LIMITED') {
    return jinyeQuotaRateLimitedMessage(error, l10n);
  }
  return error.errorText(l10n.jinyeCreateFailed);
}
