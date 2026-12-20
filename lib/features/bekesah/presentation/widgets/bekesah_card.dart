import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/format_datetime.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/public_account_name.dart';
import '../../../../shared/widgets/thread_message.dart'
    show buildThreadMentionTextSpan;
import '../../../../shared/widgets/user_avatar.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../domain/bekesah_markdown.dart';
import '../../domain/bekesah_models.dart';
import 'bekesah_repost_button.dart';

class BekesahCardTile extends ConsumerWidget {
  const BekesahCardTile({super.key, required this.card, required this.onTap});

  final BekesahCard card;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    final plain = stripBekesahMarkdown(card.bodyMarkdown);
    final hasImage = extractBekesahImageUrls(card.bodyMarkdown).isNotEmpty;
    final name = displayPublicAccountLabel(
      displayName: card.displayName,
      username: card.username,
    );
    final location =
        card.locationLabel ??
        (card.hasLocation
            ? '${card.lat!.toStringAsFixed(5)}, ${card.lng!.toStringAsFixed(5)}'
            : null);
    final myId = ref.watch(authStatusProvider).value?.userId;
    final canRepost = myId != null && myId != card.userId && !card.isRepost;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UserAvatar(
            name: name,
            imageUrl: card.avatarUrl,
            userId: card.userId,
            username: card.username,
            size: 36,
          ),
          const Gap(8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FTappable(
                  onPress: onTap,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.typography.body.md.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const Gap(6),
                          Text(
                            formatRelativeCompact(card.createdAt),
                            style: theme.typography.body.xs.copyWith(
                              color: theme.colors.mutedForeground,
                            ),
                          ),
                        ],
                      ),
                      if (card.isRepost) ...[
                        const Gap(2),
                        Text(
                          l10n.bekesahIsRepost,
                          style: theme.typography.body.xs.copyWith(
                            color: theme.colors.mutedForeground,
                          ),
                        ),
                      ],
                      if (plain.isNotEmpty) ...[
                        const Gap(2),
                        Text.rich(
                          buildThreadMentionTextSpan(
                            plain,
                            baseStyle: theme.typography.body.sm,
                            mentionStyle: theme.typography.body.sm.copyWith(
                              color: theme.colors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                            hashtagStyle: theme.typography.body.sm.copyWith(
                              color: theme.colors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                            onHashtagTap: (tag) =>
                                context.push('/hashtags/$tag'),
                          ),
                          maxLines: 6,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ] else if (hasImage) ...[
                        const Gap(2),
                        Text(
                          l10n.bekesahHasImage,
                          style: theme.typography.body.sm.copyWith(
                            color: theme.colors.mutedForeground,
                          ),
                        ),
                      ],
                      if (location != null) ...[
                        const Gap(2),
                        Row(
                          children: [
                            Icon(
                              FLucideIcons.mapPin,
                              size: 14,
                              color: theme.colors.mutedForeground,
                            ),
                            const Gap(4),
                            Expanded(
                              child: Text(
                                location,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.typography.body.xs.copyWith(
                                  color: theme.colors.mutedForeground,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const Gap(6),
                Row(
                  children: [
                    Icon(
                      FLucideIcons.messageSquare,
                      size: 14,
                      color: theme.colors.mutedForeground,
                    ),
                    const Gap(4),
                    Text(
                      '${card.commentCount}',
                      style: theme.typography.body.xs.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                    const Gap(12),
                    Icon(
                      FLucideIcons.heart,
                      size: 14,
                      color: theme.colors.mutedForeground,
                    ),
                    const Gap(4),
                    Text(
                      '${card.reactionCount}',
                      style: theme.typography.body.xs.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                    const Gap(12),
                    Icon(
                      FLucideIcons.repeat,
                      size: 14,
                      color: theme.colors.mutedForeground,
                    ),
                    const Gap(4),
                    Text(
                      '${card.repostCount}',
                      style: theme.typography.body.xs.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                    if (canRepost) ...[
                      const Spacer(),
                      BekesahRepostButton(bekesahId: card.id, compact: true),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
