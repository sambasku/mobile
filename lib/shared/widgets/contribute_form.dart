import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../models/content_related_link.dart';
import '../utils/content_related_nav.dart';
import '../utils/error_bottom_sheet.dart';
import 'attachment_images_field.dart';
import 'content_related_picker_sheet.dart';

// Pola bersama form kontribusi Eksplorasi. Urutan isi form di semua modul:
// pembuka, nama/judul, pemilih wajib, isian wajib lain, foto, "Tambah info
// lain" (OptionalFormSection), lalu tombol kirim di bawah.

/// Kalimat pembuka: apa yang wajib diisi dan apa yang terjadi setelahnya.
class ContributeFormIntro extends StatelessWidget {
  const ContributeFormIntro(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 16),
      child: Text(
        text,
        style: theme.typography.body.sm.copyWith(
          color: theme.colors.mutedForeground,
        ),
      ),
    );
  }
}

/// Label di atas isian yang tidak punya label sendiri (foto, logo, sampul).
class ContributeFormLabel extends StatelessWidget {
  const ContributeFormLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: theme.typography.body.sm.copyWith(
          color: theme.colors.foreground,
        ),
      ),
    );
  }
}

/// Baris pemilih: nama isian di atas, pilihan (atau ajakan memilih) di bawah.
class ContributePickTile extends StatelessWidget with FTileMixin {
  const ContributePickTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.placeholder,
    required this.onPress,
  });

  final IconData icon;
  final String label;

  /// Null atau kosong = belum dipilih.
  final String? value;
  final String placeholder;
  final VoidCallback? onPress;

  @override
  Widget build(BuildContext context) {
    final picked = (value ?? '').trim();
    return FTile(
      prefix: Icon(icon, size: 18),
      title: Text(label),
      subtitle: Text(picked.isEmpty ? placeholder : picked),
      suffix: const Icon(FLucideIcons.chevronRight, size: 18),
      onPress: onPress,
    );
  }
}

/// Tombol kirim yang menempel di bawah layar.
class ContributeSubmitBar extends StatelessWidget {
  const ContributeSubmitBar({
    super.key,
    required this.busy,
    required this.onSubmit,
    this.label,
  });

  final bool busy;

  /// Null = tombol mati (mis. foto belum dipilih).
  final VoidCallback? onSubmit;

  /// Default "Kirim usulan".
  final String? label;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: FButton(
          onPress: busy ? null : onSubmit,
          prefix: busy ? const FCircularProgress() : null,
          child: Text(
            busy
                ? l10n.contributeFormSending
                : label ?? l10n.contributeFormSubmit,
          ),
        ),
      ),
    );
  }
}

/// Daftar konten terkait + tombol tambah (maks 12, sama dengan batas API).
class ContributeRelatedField extends StatelessWidget {
  const ContributeRelatedField({
    super.key,
    required this.links,
    required this.enabled,
    required this.onChanged,
  });

  static const _max = 12;

  final List<ContentRelatedLink> links;
  final bool enabled;
  final ValueChanged<List<ContentRelatedLink>> onChanged;

  Future<void> _add(BuildContext context) async {
    final picked = await showContentRelatedPickerSheet(
      context,
      selected: links,
    );
    if (picked == null || !context.mounted) return;
    onChanged([...links, picked]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ContributeFormLabel(l10n.contributeFormRelated),
          if (links.isNotEmpty) ...[
            FTileGroup(
              children: [
                for (final row in links)
                  FTile(
                    title: Text(row.title),
                    subtitle: Text(contentRelatedKindLabel(l10n, row.kind)),
                    suffix: FButton.icon(
                      onPress: enabled
                          ? () => onChanged([
                              for (final e in links)
                                if (e.id != row.id) e,
                            ])
                          : null,
                      child: Icon(
                        FLucideIcons.x,
                        size: 16,
                        semanticLabel: l10n.mdEditorLinkRemove,
                      ),
                    ),
                  ),
              ],
            ),
            const Gap(8),
          ],
          FButton(
            variant: FButtonVariant.outline,
            onPress: enabled && links.length < _max
                ? () => _add(context)
                : null,
            child: Text(l10n.contentRelatedAdd),
          ),
          const Gap(4),
          Text(
            l10n.contentRelatedFormHint,
            style: theme.typography.body.xs.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}

/// Isian wajib kosong atau salah: sheet "Lengkapi dulu ya".
Future<void> showContributeIncomplete(BuildContext context, String message) =>
    showAppErrorSheet(
      context,
      title: AppLocalizations.of(context).contributeFormIncomplete,
      message: message,
    );

/// Kirim gagal: sheet "Usulan belum terkirim" berisi sebab dari server.
Future<void> showContributeFailed(BuildContext context, [String? message]) {
  final l10n = AppLocalizations.of(context);
  final reason = (message ?? '').trim();
  return showAppErrorSheet(
    context,
    title: l10n.contributeFormFailed,
    message: reason.isEmpty ? l10n.contributeFormFailedBody : reason,
  );
}

/// True bila semua foto siap dikirim. Kalau belum, pengguna diberi tahu.
bool contributePhotosReady(
  BuildContext context,
  List<AttachmentImageSlot> images,
) {
  final l10n = AppLocalizations.of(context);
  if (images.any((s) => s.uploading)) {
    showContributeIncomplete(context, l10n.contributeFormPhotoUploading);
    return false;
  }
  if (images.any((s) => s.error)) {
    showContributeIncomplete(context, l10n.contributeFormPhotoFailed);
    return false;
  }
  return true;
}

/// Usulan terkirim: toast yang sama di semua modul, lalu buka "Usulan saya".
/// Tanpa akun tidak ada daftar usulan, jadi kembali ke halaman sebelumnya.
void finishContribution(
  BuildContext context, {
  required bool isAuth,
  required String proposalsPath,
  required String fallbackPath,
}) {
  showFToast(
    context: context,
    title: Text(AppLocalizations.of(context).contributeFormSent),
  );
  if (isAuth) {
    context.pushReplacement(proposalsPath);
  } else if (context.canPop()) {
    context.pop();
  } else {
    context.go(fallbackPath);
  }
}
