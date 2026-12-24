import 'dart:async';

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

import '../../../../core/network/network_providers.dart';
import '../../../../core/widgets/pending_review_badge_icon.dart';
import '../../../../core/widgets/word_approved_badge_icon.dart';
import '../../../../shared/widgets/simple_list.dart';
import '../../dictionary_router.dart';
import '../../domain/entities/word_summary.dart';
import '../dictionary_labels.dart';
import '../providers/lemma_merge_selection_provider.dart';

typedef LemmaMergeSubtitleBuilder = String? Function(
  BuildContext context,
  WordSummary item,
);

class LemmaMergeWordTile extends ConsumerWidget {
  const LemmaMergeWordTile({
    super.key,
    required this.item,
    required this.subtitleBuilder,
    this.fromSearch = false,
  });

  final WordSummary item;

  /// true = tile ini hasil pencarian (query terisi): tap dicatat sebagai
  /// sinyal "ramai dicari" FYP (#472), best-effort.
  final bool fromSearch;
  final LemmaMergeSubtitleBuilder subtitleBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final sel = ref.watch(lemmaMergeSelectionProvider);
    final notifier = ref.read(lemmaMergeSelectionProvider.notifier);
    final subtitle = subtitleBuilder(context, item);
    final selected = sel.selected.containsKey(item.id);

    Widget trailing;
    if (sel.active) {
      trailing = FCheckbox(
        value: selected,
        onChange: (_) => notifier.toggle(item),
      );
    } else {
      trailing = item.showsAsVerified
          ? const WordApprovedBadgeIcon()
          : const PendingReviewBadgeIcon();
    }

    return Semantics(
      label: l10n.lemmaMergeHoldHint(item.lemma),
      child: GestureDetector(
        onLongPress: () {
          if (!sel.active) {
            unawaited(HapticFeedback.mediumImpact());
            notifier.startWith(item);
          } else {
            notifier.toggle(item);
          }
        },
        child: SimpleListRow(
          title: item.lemma,
          subtitle: subtitle != null ? Text(subtitle) : null,
          trailing: trailing,
          onTap: () {
            if (sel.active) {
              notifier.toggle(item);
              return;
            }
            FocusManager.instance.primaryFocus?.unfocus();
            if (fromSearch) unawaited(_recordSearchHit(ref, item.id));
            context.push(
              DictionaryRouter.detail.path.replaceFirst(':id', item.id),
            );
          },
        ),
      ),
    );
  }
}

/// `POST /words/:id/view?src=search` - view + sinyal dicari (dedupe harian di
/// server). Detail kata mengirim view biasa lagi; itu no-op karena dedupe.
Future<void> _recordSearchHit(WidgetRef ref, String wordId) async {
  try {
    await ref.read(dioProvider).post<dynamic>(
      '/api/v1/words/${Uri.encodeComponent(wordId)}/view',
      queryParameters: {'src': 'search'},
      options: Options(sendTimeout: const Duration(seconds: 5)),
    );
  } catch (_) {
    // best-effort
  }
}

String? defaultWordTileSubtitle(BuildContext context, WordSummary item) {
  final gloss = item.sense?.trim();
  if (gloss != null && gloss.isNotEmpty) return gloss;
  if (item.wordType != 'word') {
    return wordSummaryTypeLabel(item, AppLocalizations.of(context));
  }
  return null;
}
