import 'dart:async';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../../user_profile/domain/entities/public_profile.dart';
import '../../../user_profile/domain/providers/user_profile_domain_providers.dart';

/// Bottom sheet cari + multi-pilih username untuk undangan silsilah.
Future<List<MentionSuggestion>?> showBejelujorInviteUserSheet(
  BuildContext context, {
  List<MentionSuggestion> initiallySelected = const [],
  Set<String> excludeUserIds = const {},
}) {
  final container = ProviderScope.containerOf(context);
  return showModalBottomSheet<List<MentionSuggestion>>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    builder: (_) => UncontrolledProviderScope(
      container: container,
      child: _BejelujorInviteUserSheetBody(
        initiallySelected: initiallySelected,
        excludeUserIds: excludeUserIds,
      ),
    ),
  );
}

class _BejelujorInviteUserSheetBody extends ConsumerStatefulWidget {
  const _BejelujorInviteUserSheetBody({
    this.initiallySelected = const [],
    this.excludeUserIds = const {},
  });

  final List<MentionSuggestion> initiallySelected;
  final Set<String> excludeUserIds;

  @override
  ConsumerState<_BejelujorInviteUserSheetBody> createState() =>
      _BejelujorInviteUserSheetBodyState();
}

class _BejelujorInviteUserSheetBodyState
    extends ConsumerState<_BejelujorInviteUserSheetBody> {
  late final TextEditingController _queryCtrl;
  late final Map<String, MentionSuggestion> _selected;
  Timer? _debounce;
  var _seq = 0;
  var _loading = false;
  var _searched = false;
  var _failed = false;
  List<MentionSuggestion> _hits = const [];

  @override
  void initState() {
    super.initState();
    _queryCtrl = TextEditingController();
    _queryCtrl.addListener(_onQueryChanged);
    _selected = {
      for (final u in widget.initiallySelected) u.id: u,
    };
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _queryCtrl.removeListener(_onQueryChanged);
    _queryCtrl.dispose();
    super.dispose();
  }

  void _onQueryChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _search);
  }

  double _sheetHeight(BuildContext context) {
    final media = MediaQuery.of(context);
    final available = media.size.height - media.viewInsets.bottom;
    if (available <= 0) return 0;
    final target = available * 0.78;
    final minH = available < 320 ? available : 300.0;
    return target.clamp(minH, available);
  }

  Future<void> _search() async {
    final raw = _queryCtrl.text.trim();
    final q = raw.startsWith('@') ? raw.substring(1).trim() : raw;
    if (q.length < 2) {
      ++_seq;
      setState(() {
        _hits = const [];
        _searched = false;
        _loading = false;
        _failed = false;
      });
      return;
    }

    final seq = ++_seq;
    setState(() {
      _loading = true;
      _failed = false;
    });

    final result = await ref.read(suggestMentionsUseCaseProvider).call(q);
    if (!mounted || seq != _seq) return;

    result.match(
      (_) => setState(() {
        _hits = const [];
        _searched = true;
        _loading = false;
        _failed = true;
      }),
      (items) => setState(() {
        _hits = [
          for (final u in items)
            if (!widget.excludeUserIds.contains(u.id)) u,
        ];
        _searched = true;
        _loading = false;
      }),
    );
  }

  void _toggle(MentionSuggestion user) {
    setState(() {
      if (_selected.containsKey(user.id)) {
        _selected.remove(user.id);
      } else {
        _selected[user.id] = user;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final selectedCount = _selected.length;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: _sheetHeight(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
              child: Row(
                children: [
                  Icon(
                    FLucideIcons.search,
                    size: 18,
                    color: theme.colors.primary,
                  ),
                  const Gap(8),
                  Expanded(
                    child: Text(
                      l10n.bejelujorMembersInvitePickTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typography.body.lg.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  FButton(
                    variant: FButtonVariant.ghost,
                    onPress: () => Navigator.of(context).pop(),
                    child: const Icon(FLucideIcons.x, size: 18),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: FTextField(
                control: FTextFieldControl.managed(controller: _queryCtrl),
                hint: l10n.bejelujorMembersInvitePickHint,
                autofocus: true,
                textInputAction: TextInputAction.search,
                onSubmit: (_) {
                  _debounce?.cancel();
                  _search();
                },
                suffixBuilder: _loading
                    ? (context, style, _) => Padding(
                        padding: style.clearButtonPadding,
                        child: const FCircularProgress(size: .sm),
                      )
                    : null,
              ),
            ),
            if (selectedCount > 0) ...[
              const Gap(8),
              // Pill FBadge sama chip kategori feed beranda.
              SizedBox(
                height: 32,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: _selected.length,
                  separatorBuilder: (_, _) => const Gap(6),
                  itemBuilder: (context, index) {
                    final u = _selected.values.elementAt(index);
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _toggle(u),
                      child: FBadge(
                        // Sama chip filter feed terpilih = primary.
                        variant: FBadgeVariant.primary,
                        child: Text('@${u.username}'),
                      ),
                    );
                  },
                ),
              ),
            ],
            const Gap(8),
            Expanded(child: _buildHits(l10n, theme)),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: FButton(
                  onPress: selectedCount == 0
                      ? null
                      : () => Navigator.of(context).pop(
                            _selected.values.toList(growable: false),
                          ),
                  child: Text(
                    l10n.bejelujorMembersInvitePickConfirm(selectedCount),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHits(AppLocalizations l10n, FThemeData theme) {
    if (!_searched && _loading) {
      return const Center(child: FCircularProgress());
    }
    if (_failed) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            l10n.bejelujorMembersInvitePickFailed,
            textAlign: TextAlign.center,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
        ),
      );
    }
    if (_hits.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            _searched
                ? l10n.bejelujorMembersInvitePickEmpty
                : l10n.bejelujorMembersInvitePickPrompt,
            textAlign: TextAlign.center,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
        ),
      );
    }
    // Pola sama `baleho_referral_search_sheet`: avatar 36 + nama + @user.
    return ListView.builder(
      itemCount: _hits.length,
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 24),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemBuilder: (context, index) {
        final user = _hits[index];
        final name = user.displayName?.trim();
        final hasName = name != null && name.isNotEmpty;
        final selected = _selected.containsKey(user.id);
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _toggle(user),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              child: Row(
                children: [
                  UserAvatar(
                    size: 36,
                    name: hasName ? name : user.username,
                    imageUrl: user.avatarUrl,
                    username: user.username,
                  ),
                  const Gap(10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hasName ? name : '@${user.username}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.typography.body.sm.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (hasName) ...[
                          const Gap(2),
                          Text(
                            '@${user.username}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.typography.body.sm.copyWith(
                              color: theme.colors.mutedForeground,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Gap(8),
                  Icon(
                    selected ? FLucideIcons.circleCheck : FLucideIcons.circle,
                    size: 18,
                    color: selected
                        ? theme.colors.primary
                        : theme.colors.mutedForeground,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
