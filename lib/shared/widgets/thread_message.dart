import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';

import '../../core/models/external_link.dart';
import '../utils/parse_hashtags.dart';
import '../utils/public_account_name.dart';
import '../utils/thread_reply_draft.dart';
import 'public_account_name.dart';
import 'user_avatar.dart';
import '../../../l10n/app_localizations.dart';

/// Label peran di header thread. Centang hijau sudah mewakili verifikator,
/// jadi label teks tidak lagi ditampilkan (dibiarkan untuk kompatibilitas
/// caller lama).
String threadAuthorRoleLabel({required bool isVerifier}) =>
    isVerifier ? 'Verifikator' : 'Kontributor';

/// Baris pesan thread (komentar kata / balasan bantuan) - layout kanonik.
///
/// ```
/// [Avatar] Nama ✓  2h
///          @username
///          isi komentar…
///          [footer]                    [hapus]
/// ```
class ThreadMessageRow extends StatelessWidget {
  const ThreadMessageRow({
    super.key,
    required this.username,
    required this.body,
    this.displayName,
    this.avatarUrl,
    this.isVerifier = false,
    this.isSponsor = false,
    this.sponsorTier,
    this.displayedRoleBadge,
    this.dateLabel,
    this.metaParts = const [],
    this.isRedacted = false,
    this.onUsernameTap,
    this.onMentionTap,
    this.onHashtagTap,
    this.onDelete,
    this.onEdit,
    this.onReport,
    this.onBlockAuthor,
    this.onReply,
    this.isEdited = false,
    this.editedLabel,
    this.onShowEditHistory,
    this.media,
    this.bodyWidget,
    this.footer,
    this.onLongPress,
    this.highlighted = false,
  });

  /// Username mentah (nullable); dipakai untuk tap profil.
  final String? username;

  /// Nama tampilan; fallback ke [username] lewat [displayPublicAccountLabel].
  final String? displayName;

  /// URL avatar publik; null → inisial.
  final String? avatarUrl;

  /// true → centang hijau di samping nama.
  final bool isVerifier;
  final bool isSponsor;
  final String? sponsorTier;
  final String? displayedRoleBadge;

  final String body;

  /// Humanize singkat di header (mis. `2 jam` dari [formatRelativeCompact]).
  final String? dateLabel;

  /// Bagian meta setelah tanggal (status, "Disematkan", dsb.).
  final List<String> metaParts;
  final bool isRedacted;
  final VoidCallback? onUsernameTap;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;

  /// Laporkan konten baris ini (bukan milik viewer).
  final VoidCallback? onReport;

  /// Blokir penulis baris ini (satu arah).
  final VoidCallback? onBlockAuthor;

  /// Shortcut balas (#205): tampil bila non-null dan baris tidak redacted.
  final VoidCallback? onReply;

  /// true → tampilkan [editedLabel] di meta (tap → [onShowEditHistory]).
  final bool isEdited;

  /// Label tappable sunting (mis. dari l10n.commentEdited).
  final String? editedLabel;
  final VoidCallback? onShowEditHistory;

  /// Tap `@username` di body → callback (navigasi profil).
  final ValueChanged<String>? onMentionTap;

  /// Tap `#tag` di body → timeline hashtag. Null → `context.push('/hashtags/:tag')`.
  final ValueChanged<String>? onHashtagTap;

  /// Konten di bawah body (mis. player audio balasan).
  final Widget? media;

  /// Ganti [MentionBodyText] bila body non-empty (mis. [JinyeLemmaBody]).
  final Widget? bodyWidget;

  /// Konten di bawah body (mis. [VoteButtons]).
  final Widget? footer;

  /// Long-press baris (mis. picker react komentar).
  final VoidCallback? onLongPress;

  /// Latar lembut (mis. balasan disematkan).
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final label = displayPublicAccountLabel(
      displayName: displayName,
      username: username,
    );
    // Tampilkan @username bila label memakai display name - user perlu tahu
    // handle untuk mention (issue: susah mention karena username tak terlihat).
    final showHandle =
        !isRedacted && isLinkablePublicUsername(username) && username != label;
    final nameStyle = theme.typography.body.xs.copyWith(
      fontWeight: FontWeight.w700,
      height: 1.2,
      color: onUsernameTap == null || isRedacted
          ? theme.colors.foreground
          : theme.colors.primary,
    );
    final metaStyle = theme.typography.body.xs.copyWith(
      color: theme.colors.mutedForeground,
      fontSize: 11,
      height: 1.2,
    );

    final content = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        UserAvatar(
          name: label,
          imageUrl: avatarUrl,
          size: 28,
          username: username,
        ),
        const Gap(8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: PublicAccountName(
                      label: label,
                      isVerifier: isVerifier,
                      isSponsor: isSponsor,
                      sponsorTier: sponsorTier,
                      displayedRoleBadge: displayedRoleBadge,
                      onTap: onUsernameTap == null || isRedacted
                          ? null
                          : onUsernameTap,
                      style: nameStyle,
                    ),
                  ),
                  if (_hasTrailingMeta) ...[
                    const Gap(6),
                    Flexible(
                      child: _ThreadMetaRow(
                        dateLabel: dateLabel,
                        metaParts: metaParts,
                        isEdited: isEdited,
                        editedLabel: editedLabel,
                        onShowEditHistory: onShowEditHistory,
                        style: metaStyle,
                        editedStyle: metaStyle.copyWith(
                          color: theme.colors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  if ((onEdit != null ||
                          onDelete != null ||
                          onReport != null ||
                          onBlockAuthor != null) &&
                      footer == null &&
                      !_showReplyAction) ...[
                    const Gap(4),
                    _ThreadRowActions(
                      onEdit: onEdit,
                      onDelete: onDelete,
                      onReport: onReport,
                      onBlockAuthor: onBlockAuthor,
                    ),
                  ],
                ],
              ),
              // Handle @username di baris sendiri di bawah nama - user perlu
              // tahu handle untuk mention (issue: username tak terlihat).
              if (showHandle) ...[
                const Gap(2),
                Text(
                  '@$username',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: metaStyle,
                ),
              ],
              const Gap(3),
              if (body.trim().isNotEmpty)
                bodyWidget ??
                    MentionBodyText(
                      body: body,
                      isRedacted: isRedacted,
                      onMentionTap: onMentionTap,
                      onHashtagTap: onHashtagTap,
                      style: theme.typography.body.xs.copyWith(
                        height: 1.35,
                        fontStyle: isRedacted
                            ? FontStyle.italic
                            : FontStyle.normal,
                        color: isRedacted
                            ? theme.colors.mutedForeground
                            : theme.colors.foreground,
                      ),
                    ),
              if (media != null) ...[
                if (body.trim().isNotEmpty) const Gap(6),
                media!,
              ],
              if (footer != null ||
                  _showReplyAction ||
                  onEdit != null ||
                  onDelete != null ||
                  onReport != null ||
                  onBlockAuthor != null) ...[
                const Gap(4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (footer != null)
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: footer!,
                        ),
                      )
                    else
                      const Spacer(),
                    if (_showReplyAction)
                      _ThreadReplyButton(onPressed: onReply!),
                    _ThreadRowActions(
                      onEdit: onEdit,
                      onDelete: onDelete,
                      onReport: onReport,
                      onBlockAuthor: onBlockAuthor,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );

    final row = highlighted
        ? DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colors.secondary,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: theme.colors.primary.withValues(alpha: 0.35),
              ),
            ),
            child: Padding(padding: const EdgeInsets.all(8), child: content),
          )
        : content;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: onLongPress == null
          ? row
          : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onLongPress: onLongPress,
              child: row,
            ),
    );
  }

  bool get _hasTrailingMeta =>
      (dateLabel != null && dateLabel!.isNotEmpty) ||
      metaParts.any((p) => p.trim().isNotEmpty) ||
      (isEdited && onShowEditHistory != null);

  bool get _showReplyAction => onReply != null && !isRedacted;
}

class _ThreadReplyButton extends StatelessWidget {
  const _ThreadReplyButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    return Semantics(
      button: true,
      label: l10n.threadReply,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Text(
              l10n.threadReply,
              style: theme.typography.body.sm.copyWith(
                color: theme.colors.primary,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ThreadMetaRow extends StatelessWidget {
  const _ThreadMetaRow({
    required this.dateLabel,
    required this.metaParts,
    required this.isEdited,
    required this.editedLabel,
    required this.onShowEditHistory,
    required this.style,
    required this.editedStyle,
  });

  final String? dateLabel;
  final List<String> metaParts;
  final bool isEdited;
  final String? editedLabel;
  final VoidCallback? onShowEditHistory;
  final TextStyle style;
  final TextStyle editedStyle;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    void sep() {
      if (children.isNotEmpty) {
        children.add(Text(' · ', style: style));
      }
    }

    if (dateLabel != null && dateLabel!.isNotEmpty) {
      children.add(Text(dateLabel!, style: style));
    }
    if (isEdited && onShowEditHistory != null) {
      sep();
      children.add(
        GestureDetector(
          onTap: onShowEditHistory,
          child: Text(
            editedLabel ?? AppLocalizations.of(context).commentEdited,
            style: editedStyle,
          ),
        ),
      );
    }
    for (final part in metaParts.where((p) => p.trim().isNotEmpty)) {
      sep();
      children.add(Text(part, style: style));
    }

    if (children.isEmpty) return const SizedBox.shrink();

    // Parent header membungkus ini dengan Flexible. Beberapa Text di Row
    // masing-masing layout terhadap maxWidth penuh lalu dijumlah → overflow
    // (mis. "2 jam · Menunggu pengecekan" di samping nama panjang).
    // scaleDown menjaga GestureDetector "Diedit" tanpa TapGestureRecognizer.
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}

class _ThreadRowActions extends StatelessWidget {
  const _ThreadRowActions({
    this.onEdit,
    this.onDelete,
    this.onReport,
    this.onBlockAuthor,
  });

  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onReport;
  final VoidCallback? onBlockAuthor;

  @override
  Widget build(BuildContext context) {
    if (onEdit == null &&
        onDelete == null &&
        onReport == null &&
        onBlockAuthor == null) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (onEdit != null)
          _ThreadIconButton(
            icon: FLucideIcons.pencil,
            onPressed: onEdit!,
            semanticsLabel: l10n.commentEdit,
          ),
        if (onDelete != null)
          _ThreadIconButton(
            icon: FLucideIcons.trash,
            onPressed: onDelete!,
            semanticsLabel: l10n.commonDelete,
          ),
        if (onReport != null)
          _ThreadIconButton(
            icon: FLucideIcons.flag,
            onPressed: onReport!,
            semanticsLabel: l10n.contentReportAction,
          ),
        if (onBlockAuthor != null)
          _ThreadIconButton(
            icon: FLucideIcons.ban,
            onPressed: onBlockAuthor!,
            semanticsLabel: l10n.userBlockAction,
          ),
      ],
    );
  }
}

class _ThreadIconButton extends StatelessWidget {
  const _ThreadIconButton({
    required this.icon,
    required this.onPressed,
    required this.semanticsLabel,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticsLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: Icon(
              icon,
              size: 14,
              color: context.theme.colors.mutedForeground,
            ),
          ),
        ),
      ),
    );
  }
}

/// Composer thread kanonik: field multi-baris + kirim.
/// Opsional [onRecordAudio] / [onPickImage] / [onPickSticker] menampilkan chip aksi.
/// [suggestBuilder] dipasang di atas field (mis. autocomplete mention).
class ThreadComposer extends StatelessWidget {
  const ThreadComposer({
    super.key,
    required this.controller,
    required this.isSubmitting,
    required this.onSubmit,
    this.onRecordAudio,
    this.onPickImage,
    this.onPickSticker,
    this.attachmentPreview,
    this.replyBanner,
    this.suggestBuilder,
    this.focusNode,
    this.hint = 'Tulis komentar…',
    this.minLines = 1,
    this.maxLines = 3,
  });

  final TextEditingController controller;
  final bool isSubmitting;
  final VoidCallback onSubmit;

  /// Jika diisi, tampilkan chip rekam suara di atas field.
  final VoidCallback? onRecordAudio;

  /// Jika diisi, tampilkan chip lampirkan foto di atas field.
  final VoidCallback? onPickImage;

  /// Jika diisi, tampilkan chip pilih stiker di atas field.
  final VoidCallback? onPickSticker;

  /// Pratinjau lampiran (mis. thumbnail foto staging) di atas field.
  final Widget? attachmentPreview;

  /// Chip "Membalas @user" (#205) di atas aksi foto/mic.
  final Widget? replyBanner;

  /// Builder opsional untuk overlay suggestion (mis. mention autocomplete).
  final Widget Function(BuildContext)? suggestBuilder;

  /// Fokus field setelah tap Balas.
  final FocusNode? focusNode;
  final String hint;

  /// Tinggi awal; naik otomatis sampai [maxLines].
  final int minLines;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    final sizeDur = disableAnim
        ? Duration.zero
        : const Duration(milliseconds: 180);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (suggestBuilder != null) ...[suggestBuilder!(context), const Gap(4)],
        AnimatedSize(
          duration: sizeDur,
          curve: Curves.easeOutCubic,
          alignment: Alignment.bottomCenter,
          child: replyBanner != null
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: replyBanner!,
                )
              : const SizedBox.shrink(),
        ),
        AnimatedSize(
          duration: sizeDur,
          curve: Curves.easeOutCubic,
          alignment: Alignment.bottomCenter,
          child: attachmentPreview != null
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: attachmentPreview!,
                )
              : const SizedBox.shrink(),
        ),
        if (onRecordAudio != null ||
            onPickImage != null ||
            onPickSticker != null) ...[
          Row(
            children: [
              if (onPickImage != null)
                _ThreadComposerIconButton(
                  icon: FLucideIcons.image,
                  semanticsLabel: AppLocalizations.of(context).threadAddPhoto,
                  enabled: !isSubmitting,
                  onTap: onPickImage!,
                ),
              if (onPickSticker != null)
                _ThreadComposerIconButton(
                  icon: FLucideIcons.smile,
                  semanticsLabel: AppLocalizations.of(context)
                      .chatStickerSemantics,
                  enabled: !isSubmitting,
                  onTap: onPickSticker!,
                ),
              if (onRecordAudio != null)
                _ThreadComposerIconButton(
                  icon: FLucideIcons.mic,
                  semanticsLabel: AppLocalizations.of(context)
                      .threadRecordVoice,
                  enabled: !isSubmitting,
                  onTap: onRecordAudio!,
                ),
            ],
          ),
          const Gap(4),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: FTextField(
                control: FTextFieldControl.managed(controller: controller),
                focusNode: focusNode,
                hint: hint,
                enabled: !isSubmitting,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                maxLines: maxLines,
                minLines: minLines,
              ),
            ),
            const Gap(6),
            _ThreadSendButton(
              isSubmitting: isSubmitting,
              semanticsLabel: AppLocalizations.of(context).threadSend,
              color: theme.colors.primary,
              foregroundColor: theme.colors.primaryForeground,
              onSubmit: onSubmit,
            ),
          ],
        ),
      ],
    );
  }
}

class _ThreadSendButton extends StatefulWidget {
  const _ThreadSendButton({
    required this.isSubmitting,
    required this.semanticsLabel,
    required this.color,
    required this.foregroundColor,
    required this.onSubmit,
  });

  final bool isSubmitting;
  final String semanticsLabel;
  final Color color;
  final Color foregroundColor;
  final VoidCallback onSubmit;

  @override
  State<_ThreadSendButton> createState() => _ThreadSendButtonState();
}

class _ThreadSendButtonState extends State<_ThreadSendButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    final dur = disableAnim ? Duration.zero : const Duration(milliseconds: 160);

    return Semantics(
      button: true,
      label: widget.semanticsLabel,
      child: AnimatedScale(
        scale: _pressed && !disableAnim ? 0.88 : 1.0,
        duration: disableAnim
            ? Duration.zero
            : const Duration(milliseconds: 100),
        curve: Curves.easeOutCubic,
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTapDown: widget.isSubmitting
                ? null
                : (_) => setState(() => _pressed = true),
            onTapUp: widget.isSubmitting
                ? null
                : (_) => setState(() => _pressed = false),
            onTapCancel: () {
              if (_pressed) setState(() => _pressed = false);
            },
            onTap: widget.isSubmitting ? null : widget.onSubmit,
            child: AnimatedContainer(
              duration: dur,
              curve: Curves.easeOutCubic,
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: widget.isSubmitting
                    ? widget.color.withValues(alpha: 0.5)
                    : widget.color,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: AnimatedSwitcher(
                  duration: dur,
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) => ScaleTransition(
                    scale: animation,
                    child: FadeTransition(opacity: animation, child: child),
                  ),
                  child: widget.isSubmitting
                      ? const FCircularProgress(
                          key: ValueKey('sending'),
                          size: .xs,
                        )
                      : Icon(
                          FLucideIcons.send,
                          key: const ValueKey('send'),
                          size: 16,
                          color: widget.foregroundColor,
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ThreadComposerIconButton extends StatelessWidget {
  const _ThreadComposerIconButton({
    required this.icon,
    required this.semanticsLabel,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String semanticsLabel;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Semantics(
      button: true,
      label: semanticsLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(
              icon,
              size: 18,
              color: enabled
                  ? theme.colors.mutedForeground
                  : theme.colors.mutedForeground.withValues(alpha: 0.45),
            ),
          ),
        ),
      ),
    );
  }
}

/// Chip dismissible "Membalas @user" di atas composer (#205).
class ThreadReplyBanner extends StatelessWidget {
  const ThreadReplyBanner({
    super.key,
    required this.title,
    required this.onDismiss,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.secondary,
        borderRadius: BorderRadius.circular(8),
        border: Border(left: BorderSide(color: theme.colors.primary, width: 3)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.typography.body.sm.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colors.primary,
                    ),
                  ),
                  if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
                    const Gap(2),
                    Text(
                      subtitle!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typography.body.xs.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Semantics(
              button: true,
              label: l10n.threadReplyDismiss,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: onDismiss,
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Icon(
                      FLucideIcons.x,
                      size: 14,
                      color: theme.colors.mutedForeground,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Prompt login di kaki thread (komentar / balasan).
class ThreadLoginPrompt extends StatelessWidget {
  const ThreadLoginPrompt({
    super.key,
    required this.message,
    required this.onLogin,
  });

  final String message;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Row(
      children: [
        Expanded(
          child: Text(
            message,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
        ),
        FButton(
          variant: FButtonVariant.outline,
          onPress: onLogin,
          child: Text(AppLocalizations.of(context).commonLoginRequiredShort),
        ),
      ],
    );
  }
}

final RegExp threadMentionUsernamePattern = RegExp(
  r'@([a-zA-Z0-9_.\-]{2,30})(?![a-zA-Z0-9_.\-])',
);

/// Hanya token yang jelas URL (skema http/https). Bukan bare domain.
final RegExp threadUrlPattern = RegExp(
  r'https?://[^\s<>\[\](){}]+',
  caseSensitive: false,
);

/// Potong tanda baca trailing yang sering nempel di akhir kalimat.
String trimThreadUrlMatch(String raw) {
  return raw.replaceFirst(RegExp(r'[.,;:!?)\]\}>]+$'), '');
}

/// Parse https URL dari token; http dinaikkan ke https untuk in-app browser.
Uri? parseThreadUrlToken(String raw) {
  final cleaned = trimThreadUrlMatch(raw.trim());
  if (cleaned.isEmpty) return null;
  final uri = Uri.tryParse(cleaned);
  if (uri == null) return null;
  final scheme = uri.scheme.toLowerCase();
  if (scheme == 'https') return uri;
  if (scheme == 'http' && uri.host.isNotEmpty) {
    return uri.replace(scheme: 'https');
  }
  return null;
}

class _ThreadInlineHit {
  const _ThreadInlineHit({
    required this.start,
    required this.end,
    required this.kind,
    this.username,
    this.url,
    this.hashtag,
  });

  final int start;
  final int end;
  final String kind; // mention | url | hashtag
  final String? username;
  final Uri? url;
  final String? hashtag;
}

/// RichText span: `@username` + `#hashtag` + URL (hanya mode URL dengan skema).
TextSpan buildThreadMentionTextSpan(
  String text, {
  required TextStyle baseStyle,
  required TextStyle mentionStyle,
  ValueChanged<String>? onMentionTap,
  TextStyle? hashtagStyle,
  ValueChanged<String>? onHashtagTap,
  TextStyle? urlStyle,
  ValueChanged<Uri>? onUrlTap,
}) {
  final hits = <_ThreadInlineHit>[];

  for (final match in threadMentionUsernamePattern.allMatches(text)) {
    final username = match.group(1)!;
    hits.add(
      _ThreadInlineHit(
        start: match.start,
        end: match.end,
        kind: 'mention',
        username: username,
      ),
    );
  }

  for (final span in parseHashtagSpans(text)) {
    hits.add(
      _ThreadInlineHit(
        start: span.start,
        end: span.end,
        kind: 'hashtag',
        hashtag: span.tag,
      ),
    );
  }

  if (urlStyle != null || onUrlTap != null) {
    for (final match in threadUrlPattern.allMatches(text)) {
      final raw = match.group(0)!;
      final cleaned = trimThreadUrlMatch(raw);
      final uri = parseThreadUrlToken(cleaned);
      if (uri == null) continue;
      final end = match.start + cleaned.length;
      hits.add(
        _ThreadInlineHit(
          start: match.start,
          end: end,
          kind: 'url',
          url: uri,
        ),
      );
    }
  }

  hits.sort((a, b) {
    final byStart = a.start.compareTo(b.start);
    if (byStart != 0) return byStart;
    // Mentions menang jika overlap (jarang); hashtag di atas url.
    const rank = {'mention': 0, 'hashtag': 1, 'url': 2};
    return (rank[a.kind] ?? 9).compareTo(rank[b.kind] ?? 9);
  });

  final linkStyle = hashtagStyle ?? mentionStyle;
  final spans = <TextSpan>[];
  var lastEnd = 0;
  for (final hit in hits) {
    if (hit.start < lastEnd) continue; // overlap: skip
    if (hit.start > lastEnd) {
      spans.add(TextSpan(text: text.substring(lastEnd, hit.start)));
    }
    if (hit.kind == 'mention') {
      final username = hit.username!;
      final isRealMention = username.toLowerCase() != 'anonim';
      spans.add(
        TextSpan(
          text: text.substring(hit.start, hit.end),
          style: isRealMention ? mentionStyle : null,
          recognizer: isRealMention && onMentionTap != null
              ? (TapGestureRecognizer()..onTap = () => onMentionTap(username))
              : null,
        ),
      );
    } else if (hit.kind == 'hashtag') {
      final tag = hit.hashtag!;
      spans.add(
        TextSpan(
          text: text.substring(hit.start, hit.end),
          style: linkStyle,
          recognizer: onHashtagTap != null
              ? (TapGestureRecognizer()..onTap = () => onHashtagTap(tag))
              : null,
        ),
      );
    } else {
      final uri = hit.url!;
      spans.add(
        TextSpan(
          text: text.substring(hit.start, hit.end),
          style: urlStyle,
          recognizer: onUrlTap != null
              ? (TapGestureRecognizer()..onTap = () => onUrlTap(uri))
              : null,
        ),
      );
    }
    lastEnd = hit.end;
  }
  if (lastEnd < text.length) {
    spans.add(TextSpan(text: text.substring(lastEnd)));
  }

  return TextSpan(children: spans, style: baseStyle);
}

/// Cuplikan quote balasan thread (tanpa marker `>`) (#205).
class ThreadReplyQuoteBlock extends StatelessWidget {
  const ThreadReplyQuoteBlock({
    super.key,
    required this.quote,
    required this.style,
    this.isRedacted = false,
    this.onMentionTap,
    this.onHashtagTap,
  });

  final String quote;
  final TextStyle style;
  final bool isRedacted;
  final ValueChanged<String>? onMentionTap;
  final ValueChanged<String>? onHashtagTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final quoteStyle = style.copyWith(
      color: theme.colors.mutedForeground,
      fontStyle: FontStyle.italic,
    );
    final quoteMentionStyle = quoteStyle.copyWith(
      color: isRedacted ? null : theme.colors.primary,
      fontWeight: isRedacted ? null : FontWeight.w700,
      fontStyle: FontStyle.normal,
    );
    final quoteUrlStyle = isRedacted
        ? null
        : quoteStyle.copyWith(
            color: theme.colors.primary,
            fontStyle: FontStyle.normal,
            decoration: TextDecoration.underline,
            decorationColor: theme.colors.primary,
          );

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: theme.colors.border, width: 3)),
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: 10),
        child: RichText(
          text: buildThreadMentionTextSpan(
            quote,
            baseStyle: quoteStyle,
            mentionStyle: quoteMentionStyle,
            onMentionTap: onMentionTap,
            hashtagStyle: quoteMentionStyle,
            onHashtagTap: isRedacted
                ? null
                : (onHashtagTap ??
                      (tag) => context.push('/hashtags/$tag')),
            urlStyle: quoteUrlStyle,
            onUrlTap: isRedacted
                ? null
                : (uri) => unawaited(launchInAppBrowserUrl(uri)),
          ),
        ),
      ),
    );
  }
}

/// Teks body thread dengan deteksi `@username` + `#hashtag`: bold +
/// warna primer; tap mention → profil, tap hashtag → timeline tag.
/// Leading baris `>` dirender sebagai cuplikan quote (#205).
class MentionBodyText extends StatelessWidget {
  const MentionBodyText({
    super.key,
    required this.body,
    required this.style,
    this.isRedacted = false,
    this.onMentionTap,
    this.onHashtagTap,
  });

  final String body;
  final TextStyle style;
  final bool isRedacted;

  /// Callback dengan username yang di-tap (tanpa `@`).
  final ValueChanged<String>? onMentionTap;

  /// Tap `#tag` → timeline. Null → `context.push('/hashtags/:tag')`.
  final ValueChanged<String>? onHashtagTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final mentionStyle = style.copyWith(
      color: isRedacted ? null : theme.colors.primary,
      fontWeight: isRedacted ? null : FontWeight.w700,
    );
    // URL: warna primary + underline; hanya token http(s):// (bukan bare domain).
    final urlStyle = isRedacted
        ? null
        : style.copyWith(
            color: theme.colors.primary,
            decoration: TextDecoration.underline,
            decorationColor: theme.colors.primary,
          );

    void onUrlTap(Uri uri) {
      unawaited(launchInAppBrowserUrl(uri));
    }

    void openHashtag(String tag) {
      final tap = onHashtagTap;
      if (tap != null) {
        tap(tag);
        return;
      }
      context.push('/hashtags/$tag');
    }

    final split = splitLeadingBlockquote(body);

    if (split.quote.isEmpty) {
      return RichText(
        text: buildThreadMentionTextSpan(
          body,
          baseStyle: style,
          mentionStyle: mentionStyle,
          onMentionTap: onMentionTap,
          hashtagStyle: mentionStyle,
          onHashtagTap: isRedacted ? null : openHashtag,
          urlStyle: urlStyle,
          onUrlTap: isRedacted ? null : onUrlTap,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ThreadReplyQuoteBlock(
          quote: split.quote,
          style: style,
          isRedacted: isRedacted,
          onMentionTap: onMentionTap,
          onHashtagTap: onHashtagTap,
        ),
        if (split.rest.trim().isNotEmpty) ...[
          const Gap(6),
          RichText(
            text: buildThreadMentionTextSpan(
              split.rest,
              baseStyle: style,
              mentionStyle: mentionStyle,
              onMentionTap: onMentionTap,
              hashtagStyle: mentionStyle,
              onHashtagTap: isRedacted ? null : openHashtag,
              urlStyle: urlStyle,
              onUrlTap: isRedacted ? null : onUrlTap,
            ),
          ),
        ],
      ],
    );
  }
}
