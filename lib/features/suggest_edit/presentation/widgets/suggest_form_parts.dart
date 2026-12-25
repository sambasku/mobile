import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/cached_network_image_with_fallback.dart';
import '../../../contribution/presentation/widgets/contribute_form_fields.dart';
import '../../../dictionary/domain/entities/word_detail.dart';

/// Isi yang sedang tayang, tampil di bawah isian hanya setelah diubah.
class SuggestCurrentValue extends StatelessWidget {
  const SuggestCurrentValue({
    super.key,
    required this.value,
    required this.changed,
  });

  final String value;
  final bool changed;

  @override
  Widget build(BuildContext context) {
    if (!changed || value.isEmpty) return const SizedBox.shrink();
    final theme = context.theme;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        AppLocalizations.of(context).suggestCurrentValue(value),
        style: theme.typography.body.xs.copyWith(
          color: theme.colors.mutedForeground,
        ),
      ),
    );
  }
}

/// [SuggestCurrentValue] untuk kolom teks: ikut berubah saat mengetik.
class SuggestCurrentText extends StatelessWidget {
  const SuggestCurrentText({
    super.key,
    required this.controller,
    required this.original,
  });

  final TextEditingController controller;
  final String original;

  @override
  Widget build(BuildContext context) {
    final value = original.trim();
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => SuggestCurrentValue(
        value: value,
        changed: controller.text.trim() != value,
      ),
    );
  }
}

/// Alasan opsional: tombol kecil dulu, kolomnya terbuka saat dibutuhkan.
class SuggestReasonField extends StatefulWidget {
  const SuggestReasonField({super.key, required this.controller, this.error});

  final TextEditingController controller;
  final String? error;

  @override
  State<SuggestReasonField> createState() => _SuggestReasonFieldState();
}

class _SuggestReasonFieldState extends State<SuggestReasonField> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Draft atau error server bisa datang setelah layar terbuka. Sekali
    // terbuka, kolom tidak menutup lagi walau teksnya dikosongkan.
    _open = _open || widget.controller.text.isNotEmpty || widget.error != null;
    if (!_open) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: FButton(
          variant: FButtonVariant.ghost,
          size: FButtonSizeVariant.sm,
          mainAxisSize: MainAxisSize.min,
          onPress: () => setState(() => _open = true),
          prefix: const Icon(FLucideIcons.plus, size: 16),
          child: Text(l10n.suggestReasonAdd),
        ),
      );
    }
    return FTextField(
      control: FTextFieldControl.managed(controller: widget.controller),
      label: Text(l10n.suggestReasonLabel),
      hint: l10n.suggestReasonHint,
      error: widget.error == null ? null : Text(widget.error!),
      minLines: 1,
      maxLines: 3,
    );
  }
}

/// Satu makna di "Ubah makna". Tertutup = satu baris ringkas; tanda
/// "Diubah" tetap terlihat supaya perubahan di makna lain tidak terlupa.
class SuggestMeaningCard extends StatelessWidget {
  const SuggestMeaningCard({
    super.key,
    required this.title,
    required this.changed,
    required this.open,
    required this.onToggle,
    required this.child,
  });

  final String title;
  final bool changed;
  final bool open;
  final VoidCallback onToggle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Material(
      color: theme.colors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: open,
            child: InkWell(
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.typography.body.sm.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (changed) ...[
                      const Gap(8),
                      FBadge(
                        variant: FBadgeVariant.secondary,
                        child: Text(
                          AppLocalizations.of(context).suggestChangedMark,
                        ),
                      ),
                    ],
                    const Gap(8),
                    Icon(
                      open ? FLucideIcons.chevronUp : FLucideIcons.chevronDown,
                      size: 16,
                      color: theme.colors.mutedForeground,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (open)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: child,
            ),
        ],
      ),
    );
  }
}

/// Pilih satu dari isi yang sudah ada (contoh kalimat, pelafalan).
class SuggestPickTiles extends StatelessWidget {
  const SuggestPickTiles({
    super.key,
    required this.label,
    required this.items,
    required this.selectedId,
    required this.onPick,
  });

  final String label;
  final List<({String id, String title, String? subtitle})> items;
  final String? selectedId;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ContributeFieldLabel(label),
        FTileGroup(
          children: [
            for (final item in items)
              FTile(
                title: Text(item.title),
                subtitle: item.subtitle == null ? null : Text(item.subtitle!),
                suffix: item.id == selectedId
                    ? Icon(
                        FLucideIcons.check,
                        size: 16,
                        color: context.theme.colors.primary,
                      )
                    : null,
                onPress: () => onPick(item.id),
              ),
          ],
        ),
      ],
    );
  }
}

/// Isi yang sudah ada; dicentang = diusulkan untuk dilepas. Kosong = tidak
/// makan tempat.
class SuggestRemoveList extends StatelessWidget {
  const SuggestRemoveList({
    super.key,
    required this.label,
    required this.items,
    required this.isRemoved,
    required this.onChange,
  });

  final String label;
  final List<({String id, String label})> items;
  final bool Function(String id) isRemoved;
  final void Function(String id, bool removed) onChange;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ContributeFieldLabel(
            label,
            hint: AppLocalizations.of(context).suggestRemoveHint,
          ),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: FCheckbox(
                value: isRemoved(item.id),
                label: Text(item.label),
                onChange: (v) => onChange(item.id, v),
              ),
            ),
        ],
      ),
    );
  }
}

/// Foto yang sudah tayang: tandai hapus atau jadikan foto utama.
class SuggestExistingPhotoRow extends StatelessWidget {
  const SuggestExistingPhotoRow({
    super.key,
    required this.image,
    required this.removed,
    required this.markedPrimary,
    required this.onRemovedChange,
    required this.onSetPrimary,
  });

  final WordImage image;
  final bool removed;
  final bool markedPrimary;
  final ValueChanged<bool> onRemovedChange;
  final VoidCallback onSetPrimary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 56,
              height: 56,
              child: CachedNetworkImageWithFallback(
                imageUrl: image.url,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const Gap(12),
          Expanded(
            child: FCheckbox(
              value: removed,
              label: Text(
                image.isPrimary
                    ? l10n.suggestRemovePrimary
                    : l10n.suggestRemove,
              ),
              onChange: onRemovedChange,
            ),
          ),
          if (!removed && !image.isPrimary)
            FButton(
              variant: FButtonVariant.outline,
              size: FButtonSizeVariant.sm,
              mainAxisSize: MainAxisSize.min,
              onPress: onSetPrimary,
              child: Text(
                markedPrimary
                    ? l10n.suggestPrimaryMark
                    : l10n.suggestSetPrimary,
              ),
            ),
        ],
      ),
    );
  }
}
