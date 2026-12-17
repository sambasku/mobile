import 'dart:async';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../core/utils/display_image_url.dart';
import '../../../../core/utils/format_datetime.dart';
import '../../../../core/widgets/image_preview.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/entity_comments/entity_comment.dart';
import '../../../../shared/entity_comments/entity_comments_section.dart';
import '../../../../shared/entity_comments/photo_comment_key.dart';
import '../../../../shared/utils/public_account_name.dart';
import '../../../../shared/widgets/cached_network_image_with_fallback.dart';
import '../../../user_profile/user_profile_router.dart';
import '../../data/tujuman_providers.dart';
import '../../domain/tujuman_share_detail.dart';
import '../../tujuman_router.dart';

/// Detail share kemenangan Tujuman dari linimasa (#488): gambar grid +
/// komentar (modul photo-comment, kind `tujuman`, ref = id event).
class TujumanShareDetailPage extends ConsumerStatefulWidget {
  const TujumanShareDetailPage({super.key, required this.id});

  final String id;

  @override
  ConsumerState<TujumanShareDetailPage> createState() =>
      _TujumanShareDetailPageState();
}

class _TujumanShareDetailPageState
    extends ConsumerState<TujumanShareDetailPage> {
  @override
  void initState() {
    super.initState();
    unawaited(
      AnalyticsService.instance.log(AnalyticsEvents.tujumanShareDetailOpen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final detail = ref.watch(tujumanShareDetailProvider(widget.id));
    final commentKey = photoCommentKey('tujuman', widget.id)!;

    return FScaffold(
      childPad: false,
      scaffoldStyle: .delta(footerDecoration: .value(const BoxDecoration())),
      header: FHeader.nested(
        title: Text(l10n.tujumanShareDetailTitle),
        prefixes: [
          FHeaderAction.back(
            onPress: () => context.canPop() ? context.pop() : context.go('/'),
          ),
        ],
      ),
      footer: detail.hasValue
          ? EntityCommentEntryBar(
              target: EntityCommentTarget.photo,
              entityId: commentKey,
            )
          : null,
      child: detail.when(
        loading: () => const Center(child: FCircularProgress()),
        error: (_, _) => Padding(
          padding: const EdgeInsets.all(16),
          child: FAlert(title: Text(l10n.tujumanShareDetailNotFound)),
        ),
        data: (d) => _Body(detail: d, commentKey: commentKey),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.detail, required this.commentKey});

  final TujumanShareDetail detail;
  final String commentKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final username = detail.username;
    final name = displayPublicAccountLabel(
      displayName: detail.displayName,
      username: username,
    );
    final image = detail.imageUrl;
    final playPath = detail.isDaily
        ? TujumanRouter.daily.path
        : TujumanRouter.practice.path;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        FTileGroup(
          children: [
            FTile(
              prefix: ClipOval(
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: (detail.avatarUrl ?? '').isNotEmpty
                      ? CachedNetworkImageWithFallback(
                          imageUrl: detail.avatarUrl!,
                          fit: BoxFit.cover,
                        )
                      : ColoredBox(
                          color: theme.colors.secondary,
                          child: Icon(
                            FLucideIcons.user,
                            color: theme.colors.mutedForeground,
                          ),
                        ),
                ),
              ),
              title: Text(name),
              subtitle: Text(formatRelativeCompact(detail.occurredAt)),
              onPress: isLinkablePublicUsername(username)
                  ? () => UserProfileRouter.open(context, username!)
                  : null,
            ),
          ],
        ),
        const Gap(12),
        Text(detail.copy, style: theme.typography.body.md),
        if (image != null && image.isNotEmpty) ...[
          const Gap(12),
          GestureDetector(
            onTap: () => showImagePreview(context, urls: [image]),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: ColoredBox(
                color: theme.colors.secondary,
                child: SizedBox(
                  width: double.infinity,
                  height: 280,
                  child: CachedNetworkImageWithFallback(
                    imageUrl: displayImageUrl(image) ?? image,
                    fit: BoxFit.contain,
                    expand: false,
                  ),
                ),
              ),
            ),
          ),
        ],
        const Gap(12),
        FButton(
          variant: FButtonVariant.outline,
          onPress: () => context.push(playPath),
          child: Text(l10n.tujumanShareDetailPlay),
        ),
        const Gap(16),
        EntityCommentsSection(
          target: EntityCommentTarget.photo,
          entityId: commentKey,
        ),
      ],
    );
  }
}
