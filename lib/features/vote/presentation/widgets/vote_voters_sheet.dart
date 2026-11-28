import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../shared/utils/public_account_name.dart';
import '../../../user_profile/user_profile_router.dart';
import '../../data/providers/vote_data_providers.dart';
import '../../domain/entities/vote_target.dart';
import '../../domain/entities/vote_voter.dart';
import '../../domain/usecases/list_target_voters_use_case.dart';
import '../../../../l10n/app_localizations.dart';

/// Buka daftar pemilih. Hasil `username` dipakai buka profil setelah sheet tutup.
Future<void> showVoteVotersSheet(BuildContext context, VoteTarget target) {
  return showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) => VoteVotersSheet(target: target),
  ).then((username) {
    if (username == null || !context.mounted) return;
    UserProfileRouter.open(context, username);
  });
}

class VoteVotersSheet extends ConsumerStatefulWidget {
  const VoteVotersSheet({super.key, required this.target});

  final VoteTarget target;

  @override
  ConsumerState<VoteVotersSheet> createState() => _VoteVotersSheetState();
}

class _VoteVotersSheetState extends ConsumerState<VoteVotersSheet> {
  final List<VoteVoter> _items = [];
  String? _cursor;
  bool _hasMore = false;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    Future.microtask(_loadFirst);
  }

  ListTargetVotersUseCase get _useCase =>
      ListTargetVotersUseCase(ref.read(voteRepositoryProvider));

  Future<void> _loadFirst() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await _useCase(widget.target);
    if (!mounted) return;
    result.match(
      (failure) => setState(() {
        _loading = false;
        _error = failure.message;
      }),
      (page) => setState(() {
        _loading = false;
        _items
          ..clear()
          ..addAll(page.items);
        _cursor = page.nextCursor;
        _hasMore = page.hasMore;
      }),
    );
  }

  Future<void> _loadMore() async {
    final cursor = _cursor;
    if (_loadingMore || !_hasMore || cursor == null) return;
    setState(() => _loadingMore = true);
    final result = await _useCase(widget.target, cursor: cursor);
    if (!mounted) return;
    result.match(
      (failure) => setState(() {
        _loadingMore = false;
        _error = failure.message;
      }),
      (page) => setState(() {
        _loadingMore = false;
        _items.addAll(page.items);
        _cursor = page.nextCursor;
        _hasMore = page.hasMore;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.6;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(
                  l10n.voteVotersTitle,
                  style: theme.typography.body.lg.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: FCircularProgress(size: .sm)),
                )
              else if (_error != null && _items.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_error!, style: theme.typography.body.sm),
                      const Gap(12),
                      FButton(
                        onPress: _loadFirst,
                        child: Text(l10n.voteVotersRetry),
                      ),
                    ],
                  ),
                )
              else if (_items.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  child: Text(
                    l10n.voteVotersEmpty,
                    style: theme.typography.body.sm.copyWith(
                      color: theme.colors.mutedForeground,
                    ),
                  ),
                )
              else
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      FTileGroup(
                        children: [
                          for (final voter in _items)
                            FTile(
                              prefix: _VoterAvatar(url: voter.avatarUrl),
                              title: Text(
                                displayPublicAccountLabel(
                                  displayName: voter.displayName,
                                  username: voter.username,
                                ),
                              ),
                              subtitle: Text(
                                voter.value == 1
                                    ? l10n.voteDeckAgree
                                    : l10n.voteDeckDisagree,
                              ),
                              onPress: isLinkablePublicUsername(voter.username)
                                  ? () => Navigator.of(context).pop(
                                        voter.username,
                                      )
                                  : null,
                            ),
                        ],
                      ),
                      if (_error != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                          child: Text(
                            _error!,
                            style: theme.typography.body.sm.copyWith(
                              color: theme.colors.destructive,
                            ),
                          ),
                        ),
                      if (_hasMore)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                          child: FButton(
                            onPress: _loadingMore ? null : _loadMore,
                            prefix: _loadingMore
                                ? const FCircularProgress(size: .sm)
                                : null,
                            child: Text(l10n.voteVotersLoadMore),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VoterAvatar extends StatelessWidget {
  const _VoterAvatar({this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final fallback = Icon(
      FLucideIcons.user,
      size: 16,
      color: theme.colors.mutedForeground,
    );
    final imageUrl = url;
    if (imageUrl == null || imageUrl.isEmpty) return fallback;
    return ClipOval(
      child: Image.network(
        imageUrl,
        width: 28,
        height: 28,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}
