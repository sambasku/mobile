import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/region.dart';
import '../providers/regions_providers.dart';

typedef WilayahPickerSelect = void Function(Region region);

/// Pilih kecamatan/desa. [onRegionSelected] dipanggil saat tap baris; sheet tidak
/// ditutup otomatis supaya masih ada saat user back dari detail statistik.
Future<void> showWilayahPickerSheet(
  BuildContext context, {
  required RegionType type,
  required String title,
  required WilayahPickerSelect onRegionSelected,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    enableDrag: true,
    builder: (sheetContext) {
      final maxFraction = 0.72.clamp(0.4, 0.9);
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: maxFraction * 0.62,
        minChildSize: 0.22,
        maxChildSize: maxFraction,
        shouldCloseOnMinExtent: true,
        builder: (ctx, scrollController) => _WilayahPickerSheetBody(
          type: type,
          title: title,
          scrollController: scrollController,
          onRegionSelected: onRegionSelected,
        ),
      );
    },
  );
}

class _WilayahPickerSheetBody extends ConsumerStatefulWidget {
  const _WilayahPickerSheetBody({
    required this.type,
    required this.title,
    required this.scrollController,
    required this.onRegionSelected,
  });

  final RegionType type;
  final String title;
  final ScrollController scrollController;
  final WilayahPickerSelect onRegionSelected;

  @override
  ConsumerState<_WilayahPickerSheetBody> createState() =>
      _WilayahPickerSheetBodyState();
}

class _WilayahPickerSheetBodyState extends ConsumerState<_WilayahPickerSheetBody> {
  var _q = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final regionsAsync = ref.watch(regionsProvider);
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colors.border,
                borderRadius: BorderRadius.circular(2),
              ),
              child: const SizedBox(width: 36, height: 4),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              widget.title,
              style: theme.typography.body.md.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const Gap(8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: FTextField(
              control: FTextFieldControl.managed(
                onChange: (v) =>
                    setState(() => _q = v.text.trim().toLowerCase()),
              ),
              hint: l10n.exploreStatistikPickerSearchHint,
              clearable: (value) => value.text.isNotEmpty,
              prefixBuilder: (context, style, variants) =>
                  FTextField.prefixIconBuilder(
                    context,
                    style,
                    variants,
                    const Icon(FLucideIcons.search),
                  ),
            ),
          ),
          const Gap(8),
          Expanded(
            child: regionsAsync.when(
              loading: () => const Center(child: FCircularProgress(size: .sm)),
              error: (_, _) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(l10n.regionStatisticLoadError),
              ),
              data: (all) {
                final list = (all ?? const <Region>[])
                    .where((r) => r.type == widget.type)
                    .toList()
                  ..sort((a, b) => a.name.compareTo(b.name));
                final filtered = _q.isEmpty
                    ? list
                    : list
                        .where((r) => r.name.toLowerCase().contains(_q))
                        .toList();
                if (filtered.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                    child: Text(
                      l10n.exploreStatistikPickerEmpty,
                      style: theme.typography.body.sm.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  controller: widget.scrollController,
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  padding: EdgeInsets.fromLTRB(12, 2, 12, 8 + bottom),
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final r = filtered[i];
                    return Material(
                      type: MaterialType.transparency,
                      child: InkWell(
                        onTap: () => widget.onRegionSelected(r),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  r.name,
                                  style: theme.typography.body.sm.copyWith(
                                    fontWeight: FontWeight.w600,
                                    height: 1.3,
                                  ),
                                ),
                              ),
                              const Gap(8),
                              Icon(
                                FLucideIcons.chevronRight,
                                size: 20,
                                color: theme.colors.mutedForeground,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}