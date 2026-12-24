import 'dart:async' show unawaited;
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart' show showModalBottomSheet;

import '../../core/cache/cache_providers.dart';
import '../../core/network/network_providers.dart';
import '../../core/services/analytics_service.dart';
import '../../core/widgets/image_preview.dart';
import '../../features/achievement/presentation/widgets/border_picker_sheet.dart';
import '../../features/activity/presentation/providers/activity_feed_providers.dart';
import '../../features/auth/presentation/providers/auth_status_providers.dart';
import '../../features/profile/data/avatar_upload_service.dart';
import '../../features/profile/presentation/crop_profile_photo.dart';
import '../../features/user_profile/presentation/providers/user_profile_providers.dart';
import '../../features/user_profile/presentation/widgets/avatar_visibility_sheet.dart';
import '../../l10n/app_localizations.dart';
import '../utils/image_sheet_drawer.dart';
import '../utils/photo_pick_constants.dart';

/// Bottom sheet tap avatar sendiri: lihat foto, ganti foto, ubah bingkai.
Future<void> showOwnAvatarActions({
  required BuildContext context,
  required WidgetRef ref,
  required ValueNotifier<bool> uploadingAvatar,
  required String username,
  String? avatarUrl,
  String? avatarAsset,
}) async {
  final previewSrc = previewableMediaSrc(url: avatarUrl, asset: avatarAsset);
  final action = await showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      final l10n = AppLocalizations.of(sheetContext);
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FTileGroup(
              children: [
                if (previewSrc != null)
                  FTile(
                    prefix: const Icon(FLucideIcons.image),
                    title: Text(l10n.profileViewPhoto),
                    onPress: () => Navigator.of(sheetContext).pop('preview'),
                  ),
                FTile(
                  prefix: const Icon(FLucideIcons.camera),
                  title: Text(l10n.profileChangePhoto),
                  onPress: () => Navigator.of(sheetContext).pop('photo'),
                ),
                FTile(
                  prefix: const Icon(FLucideIcons.frame),
                  title: Text(l10n.profileChangeFrame),
                  onPress: () => Navigator.of(sheetContext).pop('border'),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
  if (!context.mounted) return;
  if (action == 'preview' && previewSrc != null) {
    unawaited(AnalyticsService.instance.logProfilePhotoPreview());
    await showImagePreview(context, urls: [previewSrc]);
  } else if (action == 'photo') {
    await pickAndUploadOwnAvatar(
      context: context,
      ref: ref,
      uploadingAvatar: uploadingAvatar,
      username: username,
    );
  } else if (action == 'border') {
    await Future<void>.delayed(Duration.zero);
    if (!context.mounted) return;
    await showBorderPickerSheet(context);
  }
}

Future<void> pickAndUploadOwnAvatar({
  required BuildContext context,
  required WidgetRef ref,
  required ValueNotifier<bool> uploadingAvatar,
  required String username,
}) async {
  showImageSheetDrawer(
    context,
    filePicker: false,
    cropEnabled: false,
    maxWidth: kAvatarPickMaxWidth,
    maxHeight: kAvatarPickMaxHeight,
    imageQuality: kPhotoPickQuality,
    onPicked: (file) async {
      await Future<void>.delayed(Duration.zero);
      if (!context.mounted) return;
      final File? cropped;
      try {
        cropped = await cropProfilePhoto(context, file.path);
      } catch (_) {
        if (!context.mounted) return;
        showFToast(
          context: context,
          title: Text(AppLocalizations.of(context).profilePhotoPickerFailed),
        );
        return;
      }
      if (cropped == null || !context.mounted) return;
      final visibility = await showAvatarUploadVisibilitySheet(context);
      if (visibility == null || !context.mounted) return;
      uploadingAvatar.value = true;
      try {
        final result = await AvatarUploadService(ref.read(dioProvider))
            .upload(cropped, visibility: visibility);
        if (!context.mounted) return;
        await result.match(
          (err) async {
            showFToast(context: context, title: Text(err));
          },
          (url) async {
            await ref.read(authStatusProvider.notifier).setAvatarUrl(url);
            ref.invalidate(publicProfileProvider(username));
            ref.invalidate(publicActivityProvider(username));
            await ref
                .read(responseCacheStoreProvider)
                .deleteByPrefix('GET|/api/v1/activity');
            ref.invalidate(activityFeedProvider);
            if (!context.mounted) return;
            showFToast(
              context: context,
              title: Text(AppLocalizations.of(context).profilePhotoUpdated),
            );
          },
        );
      } finally {
        if (context.mounted) uploadingAvatar.value = false;
      }
    },
  );
}
