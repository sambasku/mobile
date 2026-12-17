import 'dart:async';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../core/utils/format_datetime.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/public_account_name.dart';
import '../../data/chat_providers.dart';
import '../../domain/chat_models.dart';
import 'chat_search_highlight.dart';

/// Sheet cari pesan teks. Return [ChatSearchHit.id] bila user memilih hit.
Future<String?> showChatSearchSheet(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => const _ChatSearchSheet(),
  );
}

class _ChatSearchSheet extends ConsumerStatefulWidget {
  const _ChatSearchSheet();

  @override
  ConsumerState<_ChatSearchSheet> createState() => _ChatSearchSheetState();
}

class _ChatSearchSheetState extends ConsumerState<_ChatSearchSheet> {
  final _controller = TextEditingController();
  Timer? _debounce;
  var _busy = false;
  var _loadingMore = false;
  String? _error;
  String? _cursor;
  var _hasMore = false;
  var _searched = false;
  final _hits = <ChatSearchHit>[];

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String raw) {
    _debounce?.cancel();
    final q = raw.trim();
    if (q.length < 2) {
      setState(() {
        _hits.clear();
        _cursor = null;
        _hasMore = false;
        _searched = false;
        _error = null;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 320), () {
      unawaited(_runSearch(q, reset: true));
    });
  }

  Future<void> _runSearch(String q, {required bool reset}) async {
    if (!mounted) return;
    if (reset) {
      setState(() {
        _busy = true;
        _error = null;
      });
    } else {
      if (_loadingMore || !_hasMore) return;
      setState(() => _loadingMore = true);
    }

    unawaited(
      AnalyticsService.instance.logChatSearchSubmit(qLen: q.length),
    );

    final result = await ref
        .read(chatRepositoryProvider)
        .searchMessages(
          q: q,
          cursor: reset ? null : _cursor,
        );
    if (!mounted) return;

    result.match(
      (failure) {
        setState(() {
          _busy = false;
          _loadingMore = false;
          _error = failure.message;
          if (reset) {
            _hits.clear();
            _searched = true;
          }
        });
      },
      (page) {
        setState(() {
          _busy = false;
          _loadingMore = false;
          _searched = true;
          _error = null;
          if (reset) {
            _hits
              ..clear()
              ..addAll(page.items);
          } else {
            final seen = {for (final h in _hits) h.id};
            _hits.addAll(page.items.where((h) => !seen.contains(h.id)));
          }
          _hasMore = page.hasMore;
          _cursor = page.nextCursor;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    final bottom = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.72,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.chatSearchTitle,
                        style: theme.typography.body.md.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    FButton.icon(
                      onPress: () => Navigator.of(context).pop(),
                      child: Icon(
                        FLucideIcons.x,
                        size: 18,
                        semanticLabel: l10n.commonClose,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: FTextField(
                  control: FTextFieldControl.managed(
                    controller: _controller,
                    onChange: (v) => _onQueryChanged(v.text),
                  ),
                  hint: l10n.chatSearchHint,
                  maxLines: 1,
                ),
              ),
              const Gap(8),
              Expanded(
                child: _buildBody(theme, l10n),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(FThemeData theme, AppLocalizations l10n) {
    if (_error != null && _hits.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
              const Gap(8),
              FButton(
                onPress: () {
                  final q = _controller.text.trim();
                  if (q.length >= 2) unawaited(_runSearch(q, reset: true));
                },
                child: Text(l10n.chatRetry),
              ),
            ],
          ),
        ),
      );
    }

    if (_busy && _hits.isEmpty) {
      return const Center(child: FCircularProgress());
    }

    if (!_searched) {
      return Center(
        child: Text(
          l10n.chatSearchPrompt,
          textAlign: TextAlign.center,
          style: theme.typography.body.sm.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
      );
    }

    if (_hits.isEmpty) {
      return Center(
        child: Text(
          l10n.chatSearchEmpty,
          textAlign: TextAlign.center,
          style: theme.typography.body.sm.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
      itemCount: _hits.length + (_hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= _hits.length) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Center(
              child: _loadingMore
                  ? const FCircularProgress(size: .sm)
                  : FButton(
                      onPress: () {
                        final q = _controller.text.trim();
                        if (q.length >= 2) {
                          unawaited(_runSearch(q, reset: false));
                        }
                      },
                      child: Text(l10n.chatSearchLoadMore),
                    ),
            ),
          );
        }
        final hit = _hits[index];
        final q = _controller.text.trim();
        final name = displayPublicAccountLabel(
          displayName: hit.displayName,
          username: hit.username,
        );
        final when = DateTime.tryParse(hit.createdAt);
        final baseTitle = theme.typography.body.md.copyWith(
          color: theme.colors.foreground,
        );
        final hitTitle = theme.typography.body.md.copyWith(
          color: theme.colors.primary,
          fontWeight: FontWeight.w700,
        );
        return FTile(
          title: Text.rich(
            buildChatSearchHighlightSpan(
              text: hit.bodySnippet,
              query: q,
              baseStyle: baseTitle,
              highlightStyle: hitTitle,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            [
              if (name.isNotEmpty) name,
              if (when != null) formatRelativeCompact(when),
            ].join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          onPress: () {
            unawaited(
              AnalyticsService.instance.logChatSearchHitOpen(),
            );
            Navigator.of(context).pop(hit.id);
          },
        );
      },
    );
  }
}
