import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../shared/reference/reference_data.dart';
import '../../../../shared/utils/public_account_name.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../domain/entities/word_detail.dart';
import '../providers/pronunciation_providers.dart';
import '../../../../shared/microphone/ensure_microphone_ready.dart';
import 'audio_player_tile.dart';
import 'record_pronunciation_sheet.dart';

/// Daftar audio pelafalan + tombol rekam (kata atau contoh kalimat).
/// Tile selalu compact (pola contoh) + progress bar saat diputar.
class PronunciationSection extends ConsumerWidget {
  const PronunciationSection({
    super.key,
    required this.wordId,
    required this.languageId,
    required this.audios,
    this.exampleId,
    this.compact = false,
    this.showAudios = true,
    this.showRecord = true,
    this.sectionLabel,

    /// Teks yang dilafalkan: lemma (audio kata) atau kalimat contoh.
    this.spokenText,
  });

  final String wordId;
  final String languageId;
  final List<WordAudio> audios;
  final String? exampleId;
  final bool compact;

  /// Pisahkan pemutar audio dan CTA rekam bila letaknya berbeda di halaman.
  final bool showAudios;
  final bool showRecord;
  final String? sectionLabel;
  final String? spokenText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uploadUnavailable = ref.watch(
      pronunciationUploadUnavailableProvider(wordId),
    );
    final canRecord = showRecord && !uploadUnavailable;
    final sorted = showAudios ? sortWordAudios(audios) : const <WordAudio>[];
    final spoken = spokenText?.trim();
    final emptyAudios = sorted.isEmpty;

    if (emptyAudios && !canRecord) {
      return const SizedBox.shrink();
    }

    final dialectsAsync = ref.watch(referenceDialectsProvider(languageId));
    final dialectMap = {
      for (final d in dialectsAsync.value ?? const <ReferenceItem>[])
        d.id: d.name,
    };

    final l10n = AppLocalizations.of(context);
    final isExample = exampleId != null;
    final recordLabel = isExample
        ? l10n.dictRecordExampleAudio
        : l10n.dictRecordPronunciation;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!compact) ...[
          Text(
            sectionLabel ?? l10n.dictPronunciationSection,
            style: context.theme.typography.body.sm.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: 0.06,
              color: context.theme.colors.mutedForeground,
              fontSize: 11,
            ),
          ),
          const Gap(6),
        ],
        if (spoken != null && spoken.isNotEmpty && !compact) ...[
          Text(
            spoken,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.theme.typography.body.sm.copyWith(
              fontWeight: FontWeight.w700,
              fontStyle: FontStyle.italic,
              height: 1.3,
            ),
          ),
          const Gap(4),
        ],
        if (sorted.isNotEmpty) ...[
          ...sorted.map(
            (a) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: AudioPlayerTile(
                wordId: wordId,
                audio: a,
                dialectName: a.dialectId == null
                    ? null
                    : dialectMap[a.dialectId],
              ),
            ),
          ),
        ] else if (!compact) ...[
          Text(
            l10n.dictNoPronunciationAudio,
            style: context.theme.typography.body.sm.copyWith(
              color: context.theme.colors.mutedForeground,
            ),
          ),
          const Gap(6),
        ],
        if (canRecord)
          ContributionCtaTile(
            icon: FLucideIcons.mic,
            label: recordLabel,
            onTap: () => _openRecord(context, ref),
          ),
      ],
    );
  }

  Future<void> _openRecord(BuildContext context, WidgetRef ref) async {
    final auth = await ref.read(authStatusProvider.future);
    if (!context.mounted) return;
    if (!auth.isAuth) {
      showFToast(
        context: context,
        title: Text(AppLocalizations.of(context).dictLoginToRecord),
      );
      context.push('/login');
      return;
    }

    final micReady = await ensureMicrophoneReady(context);
    if (!context.mounted || !micReady) return;

    await showRecordPronunciationSheet(
      context,
      ref: ref,
      wordId: wordId,
      languageId: languageId,
      exampleId: exampleId,
      spokenText: spokenText,
      // Atribusi = identitas akun (nama tampilan), bukan handle username.
      defaultSpeakerName: displayPublicAccountLabel(
        displayName: auth.displayName,
        username: auth.username,
      ),
    );
  }
}

/// Tile CTA kontribusi dengan gaya permukaan identik [AudioPlayerSurface].
class ContributionCtaTile extends StatelessWidget {
  const ContributionCtaTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: theme.colors.secondary.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 28,
                  height: 28,
                  child: Center(
                    child: Icon(
                      icon,
                      size: 18,
                      color: theme.colors.primary,
                    ),
                  ),
                ),
                const Gap(6),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.typography.body.xs.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
