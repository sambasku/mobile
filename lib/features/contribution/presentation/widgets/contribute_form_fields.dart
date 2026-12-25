import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../l10n/app_localizations.dart';

/// Label field form usul. [action] opsional di ujung kanan.
class ContributeFieldLabel extends StatelessWidget {
  const ContributeFieldLabel(this.text, {super.key, this.hint, this.action});

  final String text;

  /// Petunjuk pendek di bawah label.
  final String? hint;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Wrap: tombol turun baris saat huruf besar, bukan memotong label.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                text,
                style: theme.typography.body.sm.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colors.foreground,
                ),
              ),
              ?action,
            ],
          ),
          if (hint != null) ...[
            const Gap(2),
            Text(
              hint!,
              style: theme.typography.body.xs.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Error merah di bawah field. Kosong = tidak makan tempat.
class ContributeInlineError extends StatelessWidget {
  const ContributeInlineError(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final text = message;
    if (text == null || text.isEmpty) return const SizedBox.shrink();
    final theme = context.theme;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        text,
        style: theme.typography.body.sm.copyWith(color: theme.colors.error),
      ),
    );
  }
}

/// Kotak pilih: nilai terpilih atau [hint].
class ContributeSelectField extends StatelessWidget {
  const ContributeSelectField({
    super.key,
    required this.selectedLabel,
    required this.hint,
    required this.onTap,
    this.maxLines = 1,
  });

  final String? selectedLabel;
  final String hint;
  final VoidCallback? onTap;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final hasValue = selectedLabel != null && selectedLabel!.isNotEmpty;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(color: theme.colors.border),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  hasValue ? selectedLabel! : hint,
                  maxLines: maxLines,
                  overflow: TextOverflow.ellipsis,
                  style: theme.typography.body.sm.copyWith(
                    color: hasValue
                        ? theme.colors.foreground
                        : theme.colors.mutedForeground,
                  ),
                ),
              ),
              Icon(
                FLucideIcons.chevronsUpDown,
                size: 16,
                color: theme.colors.mutedForeground,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ContributeSelectFieldSkeleton extends StatelessWidget {
  const ContributeSelectFieldSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final materialBrightness = Theme.of(context).brightness;
    final isDark = materialBrightness == Brightness.dark;
    final muted = context.theme.colors.muted;
    PaintingEffect shimmerResolver(Brightness brightness) => ShimmerEffect(
      baseColor: isDark
          ? muted.withValues(alpha: 0.35)
          : const Color(0xFFE7E7EA),
      highlightColor: isDark
          ? muted.withValues(alpha: 0.55)
          : const Color(0xFFF4F4F5),
      duration: const Duration(milliseconds: 1500),
    );

    return SkeletonizerConfig(
      data: SkeletonizerConfigData(effectResolver: shimmerResolver),
      child: const Skeletonizer(
        enabled: true,
        child: IgnorePointer(
          child: ContributeSelectField(
            selectedLabel: 'Memuat pilihan',
            hint: '',
            onTap: null,
          ),
        ),
      ),
    );
  }
}

/// Referensi (kelas kata, dialek, kategori) gagal dimuat: pesan + Ulangi.
class ContributeReferenceError extends StatelessWidget {
  const ContributeReferenceError({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            message,
            style: context.theme.typography.body.sm.copyWith(
              color: context.theme.colors.error,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        FButton(
          onPress: onRetry,
          variant: FButtonVariant.ghost,
          child: Text(AppLocalizations.of(context).contributeRetry),
        ),
      ],
    );
  }
}

/// Chip pilihan setinggi 44 supaya mudah diketuk.
class ContributeChoiceChips extends StatelessWidget {
  const ContributeChoiceChips({
    super.key,
    required this.options,
    required this.labelOf,
    required this.selected,
    required this.onTap,
  });

  final List<String> options;
  final String Function(String option) labelOf;
  final Set<String> selected;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final option in options)
          Semantics(
            button: true,
            selected: selected.contains(option),
            child: Material(
              color: selected.contains(option)
                  ? theme.colors.primary
                  : theme.colors.background,
              shape: StadiumBorder(
                side: BorderSide(
                  color: selected.contains(option)
                      ? theme.colors.primary
                      : theme.colors.border,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onTap(option),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Center(
                      widthFactor: 1,
                      heightFactor: 1,
                      child: Text(
                        labelOf(option),
                        style: theme.typography.body.sm.copyWith(
                          fontWeight: FontWeight.w500,
                          color: selected.contains(option)
                              ? theme.colors.primaryForeground
                              : theme.colors.foreground,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Kolom terjemahan Indonesia dengan tombol "Cari di KBBI" di baris label.
class ContributeTranslationField extends StatelessWidget {
  const ContributeTranslationField({
    super.key,
    required this.controller,
    required this.label,
    required this.onOpenKbbi,
    this.textInputAction,
  });

  final TextEditingController controller;
  final String label;
  final VoidCallback onOpenKbbi;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ContributeFieldLabel(
          label,
          action: FButton(
            variant: FButtonVariant.ghost,
            size: FButtonSizeVariant.sm,
            mainAxisSize: MainAxisSize.min,
            onPress: onOpenKbbi,
            prefix: const Icon(FLucideIcons.bookOpen, size: 16),
            child: Text(l10n.contributeKbbiSheetTitle),
          ),
        ),
        Semantics(
          label: label,
          child: FTextField(
            control: FTextFieldControl.managed(controller: controller),
            hint: l10n.contributeTranslationHint,
            minLines: 1,
            maxLines: 4,
            keyboardType: TextInputType.text,
            textAlignVertical: TextAlignVertical.top,
            textInputAction: textInputAction,
          ),
        ),
      ],
    );
  }
}
