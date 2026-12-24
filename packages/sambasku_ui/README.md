# sambasku_ui

Komponen UI bersama SambasKu.

- `AppMotion`: durasi dan kurva animasi. Pakai ini, bukan `Duration` lepas.
- `AppStateView`: tampilan kosong, gagal memuat, atau butuh masuk.
- `showAppSideDrawer`: panel kanan setinggi layar.

Batasan: package ini tidak boleh mengimpor fitur, router, provider, atau l10n
aplikasi. Teks dikirim lewat parameter. Varian yang butuh l10n/router ada di
`lib/shared/widgets/app_state_views.dart`.
