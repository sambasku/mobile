import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'dart:async';

import '../../../../core/cache/cache_entry.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/cache/cache_key.dart';
import '../../../../core/cache/cache_providers.dart';
import '../../../../core/network/network_providers.dart';
import '../../../../l10n/app_localizations.dart';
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
      final langs = await ref.read(_phraseLanguagesProvider.future);
      if (!context.mounted) return;
      final languageId =
          langs.where((e) => e.code.toUpperCase() == 'SBS').firstOrNull?.id ??
          '';
      final translationLanguageId =
          langs.where((e) => e.code.toUpperCase() == 'IDN').firstOrNull?.id ??
          '';
      if (languageId.isEmpty) {
        showAppErrorSheet(context, message: l10n.tuturAdatPhraseSubmitFailed);
        return;
      }
      final classes = await ref.read(_phraseWordClassesProvider.future);
      if (!context.mounted) return;
      final wordClassId =
          classes
              .where((e) => e.code.toLowerCase() == 'umum')
              .firstOrNull
              ?.id ??
          classes.firstOrNull?.id ??
          '';
      await ref.read(submitWordProvider.notifier).submit(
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
              busy ? l10n.tuturAdatPhraseSubmitting : l10n.tuturAdatSubmitButton,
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

class _RefItem {
  const _RefItem({required this.id, required this.name, required this.code});
  final String id;
  final String name;
  final String code;
}

final _phraseLanguagesProvider = FutureProvider.autoDispose<List<_RefItem>>((
  ref,
) async {
  final cache = ref.watch(cachedJsonClientProvider);
  final dio = ref.watch(dioProvider);
  final key = buildCacheKey(
    method: 'GET',
    path: '/api/v1/languages',
    query: const {'is_active': 'true'},
  );
  final data = await cache.getOrFetch(
    key: key,
    cacheClass: CacheClass.referenceStatic,
    fetch: () async {
      final resp = await dio.get<dynamic>('/api/v1/languages?is_active=true');
      final body = resp.data;
      if (body is! Map) throw StateError('Envelope languages tidak valid');
      return Map<String, dynamic>.from(body);
    },
  );
  final arr = data['data'];
  if (arr is! List) return [];
  return arr
      .whereType<Map>()
      .map(
        (e) => _RefItem(
          id: e['id']?.toString() ?? '',
          name: e['name']?.toString() ?? '',
          code: e['code']?.toString() ?? '',
        ),
      )
      .where((e) => e.id.isNotEmpty)
      .toList(growable: false);
});

final _phraseWordClassesProvider = FutureProvider.autoDispose<List<_RefItem>>((
  ref,
) async {
  final cache = ref.watch(cachedJsonClientProvider);
  final dio = ref.watch(dioProvider);
  final key = buildCacheKey(method: 'GET', path: '/api/v1/word-classes');
  final data = await cache.getOrFetch(
    key: key,
    cacheClass: CacheClass.referenceStatic,
    fetch: () async {
      final resp = await dio.get<dynamic>('/api/v1/word-classes');
      final body = resp.data;
      if (body is! Map) throw StateError('Envelope word-classes tidak valid');
      return Map<String, dynamic>.from(body);
    },
  );
  final arr = data['data'];
  if (arr is! List) return [];
  return arr
      .whereType<Map>()
      .map(
        (e) => _RefItem(
          id: e['id']?.toString() ?? '',
          name: e['name']?.toString() ?? '',
          code: e['code']?.toString() ?? '',
        ),
      )
      .where((e) => e.id.isNotEmpty)
      .toList(growable: false);
});
