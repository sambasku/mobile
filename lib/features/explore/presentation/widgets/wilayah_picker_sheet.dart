import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/region.dart';
import '../providers/regions_providers.dart';

/// Pilih satu kecamatan atau desa sebelum buka detail statistik.
Future<Region?> showWilayahPickerSheet(
  BuildContext context, {
  required RegionType type,
  required String title,
}) {
  return showModalBottomSheet<Region>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (ctx) => _WilayahPickerSheetBody(type: type, title: title),
  );
}

class _WilayahPickerSheetBody extends ConsumerStatefulWidget {
  const _WilayahPickerSheetBody({required this.type, required this.title});

  final RegionType type;
  final String title;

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

    final maxH = MediaQuery.sizeOf(context).height * 0.55;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        12,
        8,
        12,
        12 + MediaQuery.paddingOf(context).bottom,
      ),
      child: SizedBox(
        height: maxH,
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.title,
            style: theme.typography.body.md.copyWith(fontWeight: FontWeight.w700),
          ),
          const Gap(8),
          FTextField(
            control: FTextFieldControl.managed(
              onChange: (v) => setState(() => _q = v.text.trim().toLowerCase()),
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
          const Gap(8),
          Expanded(
            child: regionsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: FCircularProgress(size: .sm)),
              ),
              error: (_, _) => Text(l10n.regionStatisticLoadError),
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
                  return Text(
                    l10n.exploreStatistikPickerEmpty,
                    style: theme.typography.body.sm.copyWith(
                      color: theme.colors.mutedForeground,
                    ),
                  );
                }
                return ListView.separated(
                  shrinkWrap: true,
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final r = filtered[i];
                    return FTile(
                      title: Text(r.name),
                      onPress: () => Navigator.pop(context, r),
                    );
                  },
                );
              },
            ),
          ),
        ],
        ),
      ),
    );
  }
}