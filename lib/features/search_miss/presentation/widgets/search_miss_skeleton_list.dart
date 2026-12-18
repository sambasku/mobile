import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/simple_list.dart';

/// Skeleton daftar search-miss (pola SimpleList: baris + Divider).
class SearchMissSkeletonList extends StatelessWidget {
  const SearchMissSkeletonList({
    super.key,
    this.itemCount = 6,
    this.padding = const EdgeInsets.fromLTRB(16, 10, 16, 24),
    this.header,
    this.shrinkWrap = false,
  });

  final int itemCount;
  final EdgeInsetsGeometry padding;
  final Widget? header;

  /// True saat dipasang di dalam sliver (mis. di bawah hero): tinggi ikut isi.
  final bool shrinkWrap;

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
      child: IgnorePointer(
        child: Skeletonizer(
          enabled: true,
          child: ListView.separated(
            shrinkWrap: shrinkWrap,
            physics: shrinkWrap
                ? const NeverScrollableScrollPhysics()
                : const AlwaysScrollableScrollPhysics(),
            padding: padding,
            itemCount: header == null ? itemCount : itemCount + 1,
            separatorBuilder: (context, index) {
              if (header != null && index == 0) {
                return const Gap(10);
              }
              return const Divider(height: 1);
            },
            itemBuilder: (context, index) {
              if (header != null && index == 0) return header!;
              final i = header == null ? index : index - 1;
              return SimpleListRow(
                title: AppLocalizations.of(
                  context,
                ).searchMissSkeletonLemma(i + 1),
                subtitle: Text(
                  AppLocalizations.of(context).searchMissSkeletonMeta,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
