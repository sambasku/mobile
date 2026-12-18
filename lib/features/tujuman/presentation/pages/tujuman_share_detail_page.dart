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
import '../../../../shared/widgets/public_account_name.dart';
import '../../../user_profile/user_profile_router.dart';
import '../../data/tujuman_providers.dart';
import '../../domain/tujuman_models.dart';
import '../../domain/tujuman_share_detail.dart';
import '../../domain/tujuman_share_id.dart';
import '../../tujuman_router.dart';

/// Detail share kemenangan Tujuman dari linimasa (#488): gambar kartu +
/// komentar lewat bottom sheet (photo-comment kind `tujuman`, #523).
class TujumanShareDetailPage extends ConsumerStatefulWidget {
  const TujumanShareDetailPage({super.key, required this.id});

  final String id;

  @override
  ConsumerState<TujumanShareDetailPage> createState() =>
      _TujumanShareDetailPageState();
}

class _TujumanShareDetailPageState
    extends ConsumerState<TujumanShareDetailPage> {
  /// #512: ULID event polos (strip prefix wire feed bila ada).
  late final String _eventId = tujumanShareEventId(widget.id);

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
    final detail = ref.watch(tujumanShareDetailProvider(_eventId));
    final commentKey = photoCommentKey('tujuman', _eventId)!;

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
        error: (err, _) => Padding(
          padding: const EdgeInsets.all(16),
          child: FAlert(
            title: Text(_shareDetailErrorText(l10n, err)),
          ),
        ),
        data: (d) => _Body(detail: d),
      ),
    );
  }
}

String _shareDetailErrorText(AppLocalizations l10n, Object err) {
  if (err is TujumanApiException) {
    if (err.code == 'TUJUMAN_SHARE_NOT_FOUND') {
      return l10n.tujumanShareDetailNotFound;
    }
    // Tanpa response = jaringan / timeout (bukan 404).
    if (err.code == null || err.code == 'TUJUMAN_REQUEST_FAILED') {
      return l10n.tujumanShareDetailLoadFailed;
    }
  }
  return l10n.tujumanShareDetailLoadFailed;
}

class _Body extends StatelessWidget {
  const _Body({required this.detail});

  final TujumanShareDetail detail;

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
    final rawFallback = jsDelivrToRawGithubUrl(image);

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
              title: PublicAccountName(
                label: name,
                isVerifier: detail.isVerifier,
                isSponsor: detail.isSponsor,
                sponsorTier: detail.sponsorTier,
                displayedRoleBadge: detail.displayedRoleBadge,
                style: theme.typography.body.sm.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                onTap: isLinkablePublicUsername(username)
                    ? () => UserProfileRouter.open(context, username!)
                    : null,
              ),
              subtitle: Text(formatRelativeCompact(detail.occurredAt)),
              onPress: isLinkablePublicUsername(username)
                  ? () => UserProfileRouter.open(context, username!)
                  : null,
            ),
          ],
        ),
        const Gap(12),
        Text(detail.copy, style: theme.typography.body.md),
        if ((detail.caption ?? '').trim().isNotEmpty) ...[
          const Gap(6),
          Text(
            detail.caption!.trim(),
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
        ],
        if (image != null && image.isNotEmpty) ...[
          const Gap(12),
          GestureDetector(
            onTap: () => showImagePreview(context, urls: [image]),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: ColoredBox(
                color: theme.colors.secondary,
                child: AspectRatio(
                  aspectRatio: 1,
                  child: CachedNetworkImageWithFallback(
                    // #524: jangan andalkan wsrv saja untuk PNG kartu kecil.
                    imageUrl: image,
                    fallbackUrl: rawFallback ?? displayImageUrl(image),
                    fit: BoxFit.contain,
                    expand: true,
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
      ],
    );
  }
}
