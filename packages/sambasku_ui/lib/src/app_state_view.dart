import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

/// Tampilan status satu halaman: kosong, gagal memuat, atau butuh masuk.
///
/// Konstruktor biasa untuk badan halaman yang tidak menggulir atau
/// `SliverFillRemaining(hasScrollBody: false)`. Pakai [AppStateView.scrollable]
/// bila halaman harus tetap bisa ditarik untuk memuat ulang.
class AppStateView extends StatelessWidget {
  const AppStateView({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  }) : onRefresh = null,
       _scrollable = false,
       assert((actionLabel == null) == (onAction == null));

  const AppStateView.scrollable({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.onRefresh,
  }) : _scrollable = true,
       assert((actionLabel == null) == (onAction == null));

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Null = tetap menggulir, tanpa indikator muat ulang sendiri.
  final RefreshCallback? onRefresh;

  final bool _scrollable;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final message = this.message;
    final actionLabel = this.actionLabel;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 40, color: theme.colors.mutedForeground),
        const Gap(10),
        Text(
          title,
          textAlign: TextAlign.center,
          style: theme.typography.body.md.copyWith(fontWeight: FontWeight.w600),
        ),
        if (message != null) ...[
          const Gap(4),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
        ],
        if (actionLabel != null) ...[
          const Gap(16),
          FButton(
            variant: FButtonVariant.outline,
            onPress: onAction,
            // Flexible: label panjang membungkus saat ukuran teks besar.
            child: Flexible(
              child: Text(actionLabel, textAlign: TextAlign.center),
            ),
          ),
        ],
      ],
    );

    if (!_scrollable) {
      return Center(
        child: Padding(padding: const EdgeInsets.all(24), child: content),
      );
    }

    final list = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        24,
        48,
        24,
        24 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [content],
    );
    final onRefresh = this.onRefresh;
    return onRefresh == null
        ? list
        : RefreshIndicator(onRefresh: onRefresh, child: list);
  }
}
