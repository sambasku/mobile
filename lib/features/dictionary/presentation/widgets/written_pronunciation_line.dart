import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_fonts.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../domain/entities/word_detail.dart';
import '../../domain/pronunciation_format.dart';
import 'add_written_pronunciation_sheet.dart';

/// Buka sheet tambah pelafalan tertulis (guard login).
Future<void> openAddWrittenPronunciation(
  BuildContext context,
  WidgetRef ref, {
  required String wordId,
  required String lemma,
}) async {
  if (!(ref.read(authStatusProvider).value?.isAuth ?? false)) {
    showFToast(
      context: context,
      title: Text(AppLocalizations.of(context).dictLoginToAddPronunciation),
    );
    context.push('/login');
    return;
  }
  await showAddWrittenPronunciationSheet(
    context,
    wordId: wordId,
    lemma: lemma,
  );
}

/// Baris pelafalan tertulis di bawah lemma (Charis SIL, wrapped `/.../`).
/// Kosong = tidak dirender. Tap → usul perubahan.
class WrittenPronunciationLine extends ConsumerWidget {
  const WrittenPronunciationLine({
    super.key,
    required this.wordId,
    required this.detail,
  });

  final String wordId;
  final WordDetail detail;

  TextStyle _ipaStyle(FThemeData theme) {
    return AppFonts.charisSil(
      fontSize: theme.typography.body.sm.fontSize,
      fontWeight: FontWeight.w400,
      fontStyle: FontStyle.italic,
      height: 1.3,
      color: theme.colors.mutedForeground,
    );
  }

  Future<void> _openChange(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final auth = ref.read(authStatusProvider).value;
    if (!(auth?.isAuth ?? false)) {
      showFToast(
        context: context,
        title: Text(l10n.dictLoginToChangePronunciation),
      );
      context.push('/login');
      return;
    }
    final firstId = detail.pronunciations.firstOrNull?.id;
    final q = StringBuffer('category=change_pronunciation');
    if (firstId != null && detail.pronunciations.length == 1) {
      q.write('&pronunciation=$firstId');
    }
    await context.push('/suggest-edit/$wordId?$q');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    final line = pronunciationsDisplayLine(
      detail.pronunciations.map((p) => p.value),
    );

    if (line.isEmpty) return const SizedBox.shrink();

    return Align(
      alignment: Alignment.centerLeft,
      child: GestureDetector(
        onTap: () => _openChange(context, ref),
        behavior: HitTestBehavior.opaque,
        child: Semantics(
          button: true,
          label: l10n.dictChangePronunciationSemantics(line),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(line, style: _ipaStyle(theme)),
          ),
        ),
      ),
    );
  }
}
