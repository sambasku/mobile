import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

/// Garis antar baris feed aktivitas (beranda, profil, Bekesah di beranda).
///
/// Warna penuh [FColors.border] - selaras diskusi, lebih terbaca dari divider
/// setengah alpha yang dipakai sebelumnya di beranda.
class ActivityFeedListDivider extends StatelessWidget {
  const ActivityFeedListDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Divider(height: 1, color: context.theme.colors.border);
  }
}