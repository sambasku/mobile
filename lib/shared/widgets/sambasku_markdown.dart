import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:forui/forui.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/image_preview.dart';
import '../../l10n/app_localizations.dart';
import 'markdown_editor/markdown_syntax.dart';
import 'cached_network_image_with_fallback.dart';
import 'markdown_link_sheet.dart';

/// Renderer markdown bersama: dipakai body pengumuman (#124) dan artikel
/// profil kecamatan (#123) supaya behaviour tap link & preview gambar
/// identik di seluruh app.
///
/// - gambar: lebar penuh, rasio asli, tap -> preview fullscreen pinch-zoom
/// - link: chip redup + icon link, label dari teks markdown -> sheet https
/// - tabel: lebar kolom mengikuti isi, scroll horizontal bila melebihi layar
/// - GFM: tabel, strikethrough, fenced code (ExtensionSet.gitHubFlavored)
class SambaskuMarkdown extends StatelessWidget {
  const SambaskuMarkdown({
    super.key,
    required this.data,
    this.selectable = true,
  });

  final String data;

  /// Teks bisa diseleksi (default true, sama dengan body pengumuman).
  final bool selectable;

  @override
  Widget build(BuildContext context) {
    final normalizedData = MarkdownSyntax.normalizePastedBulletList(data);
    // Jaring pengaman: caller sudah menyaring kosong, tapi renderer tidak
    // boleh menggambar apa pun untuk input kosong.
    if (normalizedData.trim().isEmpty) return const SizedBox.shrink();
    return MarkdownBody(
      data: normalizedData,
      selectable: selectable,
      extensionSet: md.ExtensionSet.gitHubFlavored,
      // Builder default kadang tidak rapi saat selectable + item multiline.
      // Pakai builder kustom agar marker list konsisten dengan source markdown.
      bulletBuilder: sambaskuMarkdownBulletBuilder(context),
      listItemCrossAxisAlignment: MarkdownListItemCrossAxisAlignment.start,
      imageBuilder: buildSambaskuMarkdownImage,
      builders: {'a': SambaskuMarkdownLinkBuilder()},
      // Builder `a` menangani tap sendiri; onTapLink cadangan untuk kasus
      // tanpa builder (mis. autolink edge case).
      onTapLink: (text, href, title) =>
          openSambaskuMarkdownHref(context, href),
      styleSheet: sambaskuMarkdownStyleSheet(context),
    );
  }
}

MarkdownBulletBuilder sambaskuMarkdownBulletBuilder(
  BuildContext context,
) {
  final theme = context.theme;
  final typo = theme.typography.body;
  return (MarkdownBulletParameters parameters) {
    final bullet = switch (parameters.style) {
      BulletStyle.orderedList => '${parameters.index + 1}.',
      BulletStyle.unorderedList => switch (parameters.nestLevel % 3) {
          0 => '•',
          1 => '◦',
          _ => '▪',
        },
    };
    return Text(
      bullet,
      textAlign: parameters.style == BulletStyle.orderedList
          ? TextAlign.right
          : TextAlign.center,
      style: typo.sm,
    );
  };
}

/// Style sheet artikel (issue #160). Dipisah supaya ukuran bisa diuji.
///
/// Skala Forui `touch`: xs 14, sm 16, md 18, lg 20, xl 22, xl2 30. Body
/// `sm` (16) sama dengan layar lain; heading turun dari xl2/xl/lg
/// (30/22/20) ke xl/md/sm (22/18/16) supaya tidak mendominasi layar kecil.
/// Korpus: h1-h6, daftar, tabel, quote, code, strike, hr, gambar, link.
MarkdownStyleSheet sambaskuMarkdownStyleSheet(BuildContext context) {
  final theme = context.theme;
  final typo = theme.typography.body;
  final colors = theme.colors;
  const bold = FontWeight.w700;
  // ponytail: `MarkdownStyleSheet.fromTheme` butuh ThemeData flutter/material,
  // sedangkan app sudah pakai material_ui (forui 0.27). Semua field yang
  // dipakai diisi eksplisit dari token forui; sisanya default null.
  return MarkdownStyleSheet(
    p: typo.sm.copyWith(height: 1.45),
    // Default pPadding null bisa terasa longgar di beberapa device; nolkan.
    pPadding: EdgeInsets.zero,
    h1: typo.xl.copyWith(fontWeight: bold, height: 1.25),
    h2: typo.md.copyWith(fontWeight: bold, height: 1.25),
    h3: typo.sm.copyWith(fontWeight: bold, height: 1.25),
    // fromTheme memberi h4-h6 style yang sama (bodyLarge); bedakan eksplisit.
    h4: typo.sm.copyWith(fontWeight: bold, height: 1.25),
    h5: typo.xs.copyWith(fontWeight: bold, height: 1.25),
    h6: typo.xs.copyWith(
      fontWeight: bold,
      height: 1.25,
      color: colors.mutedForeground,
    ),
    // Jarak di atas heading memisahkan bagian; padding bawah dijaga kecil.
    h1Padding: const EdgeInsets.only(top: 10, bottom: 2),
    h2Padding: const EdgeInsets.only(top: 8, bottom: 2),
    h3Padding: const EdgeInsets.only(top: 6, bottom: 2),
    h4Padding: const EdgeInsets.only(top: 4, bottom: 0),
    a: typo.sm.copyWith(
      color: colors.primary,
      decoration: TextDecoration.underline,
      decorationColor: colors.primary,
    ),
    em: typo.sm.copyWith(fontStyle: FontStyle.italic),
    strong: typo.sm.copyWith(fontWeight: bold),
    del: typo.sm.copyWith(
      decoration: TextDecoration.lineThrough,
      color: colors.mutedForeground,
    ),
    code: typo.sm.copyWith(
      fontFamily: 'monospace',
      backgroundColor: colors.muted,
    ),
    codeblockPadding: const EdgeInsets.all(8),
    codeblockDecoration: BoxDecoration(
      color: colors.muted,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: colors.border),
    ),
    listBullet: typo.sm,
    // Default flutter_markdown listIndent 24 + blockSpacing 8 terasa tebal
    // di layar sempit; rapatkan.
    listIndent: 16,
    blockSpacing: 6,
    // Tabel: IntrinsicColumnWidth -> lebar kolom ikut isi dan flutter_markdown
    // membungkusnya dengan scroll horizontal. Default FlexColumnWidth memecah
    // tabel 6-7 kolom jadi kolom sempit dengan teks terpotong per huruf.
    tableColumnWidth: const IntrinsicColumnWidth(),
    tableHead: typo.sm.copyWith(fontWeight: bold),
    tableBody: typo.sm,
    tableHeadAlign: TextAlign.left,
    tableCellsPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
    tableBorder: TableBorder.all(color: colors.border),
    // Default blockquote/hr memakai Colors.blue dan garis 5px yang tidak
    // adaptif dark mode; pakai warna tema + latar lembut supaya `>` terlihat.
    blockquote: typo.sm.copyWith(
      color: colors.foreground,
      height: 1.45,
    ),
    blockquotePadding: const EdgeInsets.fromLTRB(12, 6, 10, 6),
    blockquoteDecoration: BoxDecoration(
      color: colors.secondary,
      borderRadius: const BorderRadius.horizontal(right: Radius.circular(6)),
      border: Border(
        left: BorderSide(color: colors.primary, width: 3),
      ),
    ),
    horizontalRuleDecoration: BoxDecoration(
      border: Border(top: BorderSide(color: colors.border)),
    ),
  );
}

/// Gambar di body markdown: lebar penuh, tinggi ikut rasio asli (expand:
/// false); tap -> preview fullscreen dengan pinch-zoom.
// ponytail: flutter_markdown_plus membuang fragmen `#WxH` sebelum memanggil
// imageBuilder, jadi ukuran eksplisit di md diabaikan. Tambah lagi bila ada
// konten yang butuh (parse sendiri dari `data`).
Widget buildSambaskuMarkdownImage(Uri uri, String? title, String? alt) {
  final src = uri.toString();
  if (src.isEmpty) return const SizedBox.shrink();
  return Builder(
    builder: (context) => GestureDetector(
      onTap: () => showImagePreview(context, urls: [src]),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Semantics(
          button: true,
          label: alt != null && alt.isNotEmpty ? alt : 'Lihat gambar',
          child: CachedNetworkImageWithFallback(
            imageUrl: src,
            fallbackUrl: src,
            fit: BoxFit.contain,
            expand: false,
          ),
        ),
      ),
    ),
  );
}

/// Tautan markdown: chip redup + icon link; tap membuka bottomsheet in-app.
class SambaskuMarkdownLinkBuilder extends MarkdownElementBuilder {
  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    final href = element.attributes['href'];
    final uri = href == null || href.isEmpty ? null : Uri.tryParse(href);
    if (uri == null || !uri.isScheme('https')) {
      // Biarkan renderer default untuk skema non-https / href rusak.
      return null;
    }
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final raw = element.textContent.trim();
    final label = raw.isNotEmpty ? raw : l10n.markdownLinkChip;
    final fg = theme.colors.mutedForeground;
    return GestureDetector(
      onTap: () => openSambaskuMarkdownHref(context, href),
      child: Semantics(
        button: true,
        label: l10n.markdownLinkChipSemantics,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.72,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colors.secondary.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: theme.colors.border.withValues(alpha: 0.5),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(FLucideIcons.link, size: 12, color: fg),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      label,
                      style: theme.typography.body.xs.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w500,
                        height: 1.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Buka tautan markdown di bottomsheet in-app. Hanya https.
void openSambaskuMarkdownHref(BuildContext context, String? href) {
  if (href == null || href.isEmpty) return;
  final uri = Uri.tryParse(href);
  if (uri == null || !uri.isScheme('https')) return;
  // ignore: discarded_futures - sheet async; caller onTap tidak await
  showMarkdownLinkSheet(context, uri: uri);
}
