import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart' show showModalBottomSheet;

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../data/jinye_providers.dart';
import '../../jinye_router.dart';

class JinyeCircleViewerEntry {
  const JinyeCircleViewerEntry({
    required this.userId,
    required this.displayName,
    required this.avatarUrl,
    required this.jinyeId,
  });

  final String userId;
  final String? displayName;
  final String? avatarUrl;
  final String jinyeId;
}

class JinyeCircleViewerArgs {
  const JinyeCircleViewerArgs({
    required this.entries,
    required this.initialIndex,
    this.authUserId,
  });

  final List<JinyeCircleViewerEntry> entries;
  final int initialIndex;
  final String? authUserId;
}

class JinyeCircleViewerPage extends ConsumerStatefulWidget {
  const JinyeCircleViewerPage({
    super.key,
    required this.args,
  });

  final JinyeCircleViewerArgs args;

  @override
  ConsumerState<JinyeCircleViewerPage> createState() =>
      _JinyeCircleViewerPageState();
}

class _JinyeCircleViewerPageState extends ConsumerState<JinyeCircleViewerPage> {
  late int _index = widget.args.initialIndex.clamp(0, widget.args.entries.length - 1);
  Timer? _advanceTimer;
  Timer? _seenTimer;
  String? _lastSeenId;

  @override
  void initState() {
    super.initState();
    _scheduleForCurrent();
  }

  @override
  void dispose() {
    _advanceTimer?.cancel();
    _seenTimer?.cancel();
    super.dispose();
  }

  void _scheduleForCurrent() {
    _advanceTimer?.cancel();
    _seenTimer?.cancel();
    if (widget.args.entries.isEmpty) return;
    final entry = widget.args.entries[_index];
    final isOwn = widget.args.authUserId != null &&
        widget.args.authUserId == entry.userId;
    _advanceTimer = Timer(const Duration(seconds: 5), _next);
    if (!isOwn && _lastSeenId != entry.jinyeId) {
      _seenTimer = Timer(const Duration(seconds: 1), () async {
        _lastSeenId = entry.jinyeId;
        try {
          await ref.read(jinyeRepositoryProvider).recordView(entry.jinyeId);
          if (mounted) ref.invalidate(jinyeCirclesProvider);
        } catch (_) {}
      });
    }
  }

  void _next() {
    if (_index >= widget.args.entries.length - 1) {
      if (mounted) Navigator.of(context).pop();
      return;
    }
    setState(() => _index += 1);
    _scheduleForCurrent();
  }

  void _prev() {
    if (_index <= 0) return;
    setState(() => _index -= 1);
    _scheduleForCurrent();
  }

  Future<void> _openViewers(String jinyeId) async {
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        final async = ref.watch(jinyeViewersProvider(jinyeId));
        final l10n = AppLocalizations.of(sheetContext);
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: async.when(
              data: (page) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FTileGroup(
                    children: [
                      FTile(title: Text(l10n.jinyeDetailTitle)),
                      for (final item in page.items)
                        FTile(
                          prefix: UserAvatar(
                            name: item.displayName,
                            imageUrl: item.avatarUrl,
                            size: 28,
                          ),
                          title: Text(
                            item.displayName ?? item.username ?? l10n.jinyeDetailTitle,
                          ),
                          subtitle: Text(item.seenAt.toIso8601String()),
                        ),
                    ],
                  ),
                ],
              ),
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: FCircularProgress(),
              ),
              error: (_, _) => Text(l10n.jinyeDetailLoadFailed),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final entry = widget.args.entries[_index];
    final detailAsync = ref.watch(jinyeDetailProvider(entry.jinyeId));
    final isOwn = widget.args.authUserId != null &&
        widget.args.authUserId == entry.userId;
    final progress = widget.args.entries.isEmpty
        ? 0.0
        : (_index + 1) / widget.args.entries.length;

    return FScaffold(
      child: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (event) {
                  final width = MediaQuery.sizeOf(context).width;
                  if (event.localPosition.dx < width * 0.4) {
                    _prev();
                  } else {
                    _next();
                  }
                },
                child: detailAsync.when(
                  data: (detail) {
                    String? image;
                    for (final item in detail.images) {
                      final src = item.displaySource;
                      if (src != null && src.isNotEmpty) {
                        image = src;
                        break;
                      }
                    }
                    return Container(
                      color: context.theme.colors.background,
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (image != null)
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                  image,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            )
                          else
                            Expanded(
                              child: Center(
                                child: Text(
                                  detail.body.trim().isEmpty
                                      ? l10n.jinyeDetailTitle
                                      : detail.body,
                                ),
                              ),
                            ),
                          const Gap(10),
                          if (detail.body.trim().isNotEmpty)
                            Text(
                              detail.body,
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    );
                  },
                  loading: () => const Center(child: FCircularProgress()),
                  error: (_, _) => Center(child: Text(l10n.jinyeDetailLoadFailed)),
                ),
              ),
            ),
            Positioned(
              top: 8,
              left: 12,
              right: 12,
              child: Column(
                children: [
                  _TopProgress(value: progress),
                  const Gap(8),
                  Row(
                    children: [
                      UserAvatar(
                        name: entry.displayName,
                        imageUrl: entry.avatarUrl,
                        size: 30,
                      ),
                      const Gap(8),
                      Expanded(
                        child: Text(
                          entry.displayName ?? l10n.jinyeDetailTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      FButton(
                        onPress: () => Navigator.of(context).pop(),
                        child: const Icon(FLucideIcons.x),
                      ),
                      if (isOwn) ...[
                        const Gap(6),
                        FButton(
                          onPress: () => _openViewers(entry.jinyeId),
                          child: const Icon(FLucideIcons.eye),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Row(
                children: [
                  Expanded(
                    child: FButton(
                      onPress: () => context.push(JinyeRouter.detailPath(entry.jinyeId)),
                      child: Text(l10n.jinyeSheetViewDiscussion),
                    ),
                  ),
                  if (isOwn) ...[
                    const Gap(8),
                    FButton(
                      onPress: () => context.push(JinyeRouter.create.path),
                      child: Text(l10n.jinyeSheetCreateNew),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopProgress extends StatelessWidget {
  const _TopProgress({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: SizedBox(
        height: 4,
        child: Stack(
          children: [
            Container(color: context.theme.colors.muted),
            FractionallySizedBox(
              widthFactor: clamped,
              child: Container(color: context.theme.colors.primary),
            ),
          ],
        ),
      ),
    );
  }
}
