import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'dart:async';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/reference/reference_data.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../contribution/domain/usecases/submit_anon_word_use_case.dart';
import '../../../contribution/presentation/providers/submit_word_providers.dart';
import '../../tutur_adat_router.dart';

/// Form usul phrase generik: teks entri (label dinamis) + makna.
class PhraseContributePage extends HookConsumerWidget {
  const PhraseContributePage({super.key, required this.wordType});

  final String wordType;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final entryLabel = wordType == TuturAdatRouter.phraseIdiom
        ? l10n.wordTypeIdiom
        : l10n.wordTypePeribahasa;
    final lemmaCtrl = useTextEditingController();
    final maknaCtrl = useTextEditingController();
    final lemmaFocus = useFocusNode();
    final maknaFocus = useFocusNode();
    final submitState = ref.watch(submitWordProvider);
    final busy = submitState.isSubmitting;

    useEffect(() {
      unawaited(AnalyticsService.instance.logTuturAdatContributeOpen());
      return null;
    }, const []);

    ref.listen(submitWordProvider, (prev, next) {
      if (!context.mounted) return;
      final msg = next.errorMessage;
      if (msg != null && msg != prev?.errorMessage) {
        showAppErrorSheet(context, message: msg).whenComplete(() {
          if (context.mounted) {
            ref.read(submitWordProvider.notifier).clearError();
          }
        });
        return;
      }
      if (next.result != null && prev?.result == null) {
        unawaited(AnalyticsService.instance.logTuturAdatContributeSubmit());
        showFToast(
          context: context,
          title: Text(l10n.tuturAdatPhraseSubmitSuccess),
        );
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(TuturAdatRouter.phraseTypePath(wordType));
        }
      }
    });

    Future<void> onSubmit() async {
      final lemma = lemmaCtrl.text.trim();
      final makna = maknaCtrl.text.trim();
      if (lemma.isEmpty || makna.isEmpty) {
        showFToast(
          context: context,
          title: Text(l10n.tuturAdatPhraseFieldRequired),
          variant: FToastVariant.destructive,
        );
        return;
      }
      final langs = await ref.read(referenceLanguagesProvider.future);
      if (!context.mounted) return;
      final languageId = referenceLanguageId(langs, 'SBS') ?? '';
      final translationLanguageId = referenceLanguageId(langs, 'IDN') ?? '';
      if (languageId.isEmpty) {
        showAppErrorSheet(context, message: l10n.tuturAdatPhraseSubmitFailed);
        return;
      }
      final classes = await ref.read(referenceWordClassesProvider.future);
      if (!context.mounted) return;
      final wordClassId =
          classes
              .where((e) => e.code.toLowerCase() == 'umum')
              .firstOrNull
              ?.id ??
          classes.firstOrNull?.id ??
          '';
      await ref
          .read(submitWordProvider.notifier)
          .submit(
            lemma: lemma,
            languageId: languageId,
            wordType: wordType,
            translationLanguageId: translationLanguageId,
            meanings: [
              SubmitAnonWordMeaningParams(
                wordClassId: wordClassId,
                definition: makna,
                isHaveDefinition: true,
                isHaveTranslation: false,
                meaningSource: 'manual',
                translationTexts: const [],
              ),
            ],
          );
    }

    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(l10n.tuturAdatPhraseContributeTitle(entryLabel)),
        prefixes: [
          FHeaderAction.back(
            onPress: busy
                ? null
                : () => context.canPop()
                      ? context.pop()
                      : context.go(TuturAdatRouter.phraseTypePath(wordType)),
          ),
        ],
      ),
      footer: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: FButton(
            onPress: busy ? null : onSubmit,
            prefix: busy ? const FCircularProgress() : null,
            child: Text(
              busy
                  ? l10n.tuturAdatPhraseSubmitting
                  : l10n.tuturAdatSubmitButton,
            ),
          ),
        ),
      ),
      child: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          // minLines 2; maxLines null = tinggi ikut baris baru (Forui multiline).
          FTextField.multiline(
            control: FTextFieldControl.managed(controller: lemmaCtrl),
            focusNode: lemmaFocus,
            label: Text(entryLabel),
            hint: l10n.tuturAdatPhraseEntryPlaceholder(entryLabel),
            enabled: !busy,
            minLines: 2,
            maxLines: null,
            textInputAction: TextInputAction.newline,
          ),
          const Gap(12),
          FTextField.multiline(
            control: FTextFieldControl.managed(controller: maknaCtrl),
            focusNode: maknaFocus,
            label: Text(l10n.tuturAdatPhraseMaknaLabel),
            hint: l10n.tuturAdatPhraseMaknaPlaceholder,
            enabled: !busy,
            maxLines: 4,
            minLines: 2,
          ),
        ],
      ),
    );
  }
}
