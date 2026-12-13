import 'package:material_ui/material_ui.dart'
    show Colors, InkWell, Material, Tooltip;
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import '../../../../core/utils/format_datetime.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/public_account_name.dart';
import '../../../../shared/widgets/thread_audio_player.dart';
import '../../../../shared/widgets/thread_message.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../../../shared/utils/public_account_name.dart';
import '../../../jinye/domain/jinye_models.dart' show JinyeReactionSummary;
import '../../domain/pantun_models.dart';
import 'pantun_reactions_wrap.dart';

/// Kartu pantun bergaya thread (konsisten dengan [ThreadMessageRow] di
/// Ruang Diskusi): avatar + nama ✓ + handle + tanggal, isi 4 baris, footer.
///
/// Bait dibagi dua kelompok visual: baris 1-2 (pembayang) redup, baris 3-4
/// (isi) tegas - pembeda struktur tanpa perlu badge pola rima.
class PantunCard extends StatelessWidget {
  const PantunCard({
    super.key,
    required this.pantun,
    this.onTap,
    this.footer,
    this.onUsernameTap,
    this.showReactions = true,
    this.onReactionChanged,
    this.highlighted = false,
    this.isEdited = false,
    this.editedLabel,
    this.onShowEditHistory,
  });

  final Pantun pantun;
  final VoidCallback? onTap;

  /// Aksi di kanan baris vote (mis. hapus/lapor), gaya [ThreadMessageRow].
  /// Tanpa bar vote, aksi dirender rata kiri.
  final Widget? footer;
  final VoidCallback? onUsernameTap;

  /// Tampilkan bar reaksi (pola Jinye). False untuk skeleton/preview.
  final bool showReactions;

  /// Sinkron summary ke feed/detail setelah PUT/DELETE sukses.
  final ValueChanged<JinyeReactionSummary>? onReactionChanged;

  /// Latar lembut untuk balasan yang dituju deep-link (`?reply=`).
  final bool highlighted;
  final bool isEdited;
  final String? editedLabel;
  final VoidCallback? onShowEditHistory;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final label = displayPublicAccountLabel(
      displayName: pantun.displayName,
      username: pantun.username,
    );
    final showHandle =
        pantun.username != null &&
        pantun.username != label &&
        pantun.username!.isNotEmpty;

    final content = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        UserAvatar(
          name: label,
          imageUrl: pantun.avatarUrl,
          size: 28,
          username: pantun.username,
        ),
        const Gap(8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: PublicAccountName(
                      label: label,
                      isVerifier: pantun.isVerifier,
                      onTap: onUsernameTap,
                      style: theme.typography.body.sm.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                        color: onUsernameTap == null
                            ? theme.colors.foreground
                            : theme.colors.primary,
                      ),
                    ),
                  ),
                  const Gap(6),
                  Flexible(
                    child: _PantunMetaRow(
                      dateLabel: formatRelativeAgo(pantun.createdAt),
                      isEdited: isEdited,
                      editedLabel: editedLabel,
                      onShowEditHistory: onShowEditHistory,
                      style: theme.typography.body.sm.copyWith(
                        color: theme.colors.mutedForeground,
                        fontSize: 11,
                        height: 1.2,
                      ),
                      editedStyle: theme.typography.body.sm.copyWith(
                        color: theme.colors.primary,
                        fontSize: 11,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              // Handle @username di baris sendiri di bawah nama.
              if (showHandle) ...[
                const Gap(2),
                Text(
                  '@${pantun.username}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.typography.body.sm.copyWith(
                    color: theme.colors.mutedForeground,
                    fontSize: 11,
                    height: 1.2,
                  ),
                ),
              ],
              const Gap(4),
              // Bait diberi aksen garis kiri supaya beda dari meta header,
              // tapi tetap satu blok padat (bukan 4 kartu terpisah).
              Container(
                padding: const EdgeInsets.only(left: 10),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: theme.colors.primary.withValues(alpha: 0.35),
                      width: 3,
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < pantun.lines.length; i++) ...[
                      // Jeda antar kelompok: pembayang (1-2) vs isi (3-4).
                      if (i == 2) const Gap(4),
                      Text(
                        pantun.lines[i],
                        style: theme.typography.body.sm.copyWith(
                          height: 1.35,
                          color: i < 2
                              ? theme.colors.mutedForeground
                              : theme.colors.foreground,
                          fontWeight: i < 2 ? FontWeight.w400 : FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (pantun.hasAudio) ...[
                const Gap(8),
                ThreadAudioPlayer(
                  audioId: pantun.id,
                  url: pantun.audioUrl!,
                  durationMs: pantun.audioDurationMs,
                ),
              ],
              // Reaksi kiri + aksi (hapus/lapor) kanan - satu baris (pola thread).
              if (showReactions || footer != null) ...[
                const Gap(4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (showReactions)
                      Flexible(
                        child: PantunReactionsWrap(
                          pantun: pantun,
                          onSummaryChanged: onReactionChanged,
                        ),
                      )
                    else
                      const Spacer(),
                    ?footer,
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );

    final padded = Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: onTap == null
          ? content
          : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: content,
            ),
    );
    if (!highlighted) return padded;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.secondary,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.colors.primary.withValues(alpha: 0.35)),
      ),
      child: Padding(padding: const EdgeInsets.all(8), child: padded),
    );
  }
}

/// Aksi footer milik penulis/pelapor (satu widget, dua permukaan).
/// Hapus = [FLucideIcons.trash], Laporkan = [FLucideIcons.flag].
class PantunActionRow extends StatelessWidget {
  const PantunActionRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  /// Footer sunting untuk penulis sendiri.
  factory PantunActionRow.edit({
    Key? key,
    required VoidCallback onEdit,
    required String label,
  }) => PantunActionRow(
    key: key,
    icon: FLucideIcons.pencil,
    label: label,
    onTap: onEdit,
  );

  /// Footer balas (cuplikan target = kartu ini; API tetap ke induk).
  factory PantunActionRow.reply({
    Key? key,
    required VoidCallback onReply,
    required String label,
  }) => PantunActionRow(
    key: key,
    icon: FLucideIcons.messageCircle,
    label: label,
    onTap: onReply,
  );

  /// Footer hapus untuk penulis sendiri.
  factory PantunActionRow.delete({
    Key? key,
    required VoidCallback onDelete,
    String label = 'Hapus',
  }) => PantunActionRow(
    key: key,
    icon: FLucideIcons.trash,
    label: label,
    onTap: onDelete,
  );

  /// Footer laporkan untuk pantun/balasan orang lain.
  factory PantunActionRow.report({
    Key? key,
    required VoidCallback onReport,
    String label = 'Laporkan',
  }) => PantunActionRow(
    key: key,
    icon: FLucideIcons.flag,
    label: label,
    onTap: onReport,
  );

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    // Ikon saja (gaya _ThreadDeleteButton di ThreadMessageRow). Label tetap
    // dipakai untuk Semantics: screen reader butuh nama aksi, mata tidak.
    // Padding 8 + ikon 16 ≈ tinggi vote compact; target sentuh cukup tanpa
    // kotak 44x44 yang memaksa baris kedua kosong di bawah vote.
    return Semantics(
      button: true,
      label: label,
      child: Tooltip(
        message: label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Icon(icon, size: 16, color: theme.colors.mutedForeground),
            ),
          ),
        ),
      ),
    );
  }
}

class _PantunMetaRow extends StatelessWidget {
  const _PantunMetaRow({
    required this.dateLabel,
    required this.isEdited,
    required this.editedLabel,
    required this.onShowEditHistory,
    required this.style,
    required this.editedStyle,
  });

  final String dateLabel;
  final bool isEdited;
  final String? editedLabel;
  final VoidCallback? onShowEditHistory;
  final TextStyle style;
  final TextStyle editedStyle;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(dateLabel, style: style),
        if (isEdited && onShowEditHistory != null) ...[
          Text(' · ', style: style),
          GestureDetector(
            onTap: onShowEditHistory,
            child: Text(
              editedLabel ?? AppLocalizations.of(context).commentEdited,
              style: editedStyle,
            ),
          ),
        ],
      ],
    );
  }
}
