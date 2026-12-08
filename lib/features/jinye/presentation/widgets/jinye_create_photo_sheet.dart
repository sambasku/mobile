import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/attachment_images_field.dart';

/// Kelola lampiran foto di sheet sendiri supaya state tidak stale saat upload.
class JinyeCreatePhotoSheet extends HookConsumerWidget {
  const JinyeCreatePhotoSheet({
    super.key,
    required this.initialImages,
    required this.onImagesChanged,
    required this.enabled,
    required this.busy,
    required this.upload,
    required this.onUnavailable,
    required this.onLoginRequired,
    this.openPickerOnMount = false,
  });

  final List<AttachmentImageSlot> initialImages;
  final bool openPickerOnMount;
  final ValueChanged<List<AttachmentImageSlot>> onImagesChanged;
  final bool enabled;
  final bool busy;
  final AttachmentUploadFn upload;
  final VoidCallback onUnavailable;
  final VoidCallback onLoginRequired;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final images = useState<List<AttachmentImageSlot>>(initialImages);

    void sync(List<AttachmentImageSlot> next) {
      images.value = next;
      onImagesChanged(next);
    }

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.jinyeCreatePhotoLabel,
                style: theme.typography.body.sm.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Gap(8),
              AttachmentImagesField(
                openPickerOnMount: openPickerOnMount,
                enabled: enabled,
                busy: busy,
                maxImages: 4,
                maxSizeMb: 5,
                images: images.value,
                onChanged: sync,
                disabledHint: l10n.jinyeCreatePhotoLoginHint,
                disabledActionLabel: l10n.commonLoginRequiredShort,
                onDisabledAction: onLoginRequired,
                onUnavailable: onUnavailable,
                upload: upload,
              ),
            ],
          ),
        ),
      ),
    );
  }
}