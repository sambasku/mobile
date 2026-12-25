import '../../../../shared/widgets/thread_message.dart'
    show buildThreadMentionTextSpan;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../shared/widgets/interaction_motion.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/utils/display_image_url.dart';
import '../../../../core/utils/format_datetime.dart';
import '../../../../shared/widgets/cached_network_image_with_fallback.dart';
import '../../../../shared/utils/public_account_name.dart';
import '../../../../shared/widgets/public_account_name.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../baleho/domain/baleho_models.dart';
import '../../../contribution/contribution_router.dart';
import '../../../discussion/discussion_router.dart';
import '../../../dictionary/dictionary_router.dart';
import '../../../encyclopedia/encyclopedia_router.dart';
import '../../../karya/karya_router.dart';
import '../../../tutur_adat/tutur_adat_router.dart';
import '../../../entertainment/entertainment_router.dart';
import '../../../explore/explore_router.dart';
import '../../../event/event_router.dart';
import '../../../bekesah/bekesah_router.dart';
import '../../../jinye/jinye_router.dart';
import '../../../tujuman/domain/tujuman_share_id.dart';
import '../../../tujuman/tujuman_router.dart';
import '../../../layanan/layanan_router.dart';
import '../../../review/domain/review_access.dart';
import '../../../review/presentation/utils/open_pending_word_review.dart';
import '../../../user_profile/user_profile_router.dart';
import '../../../usaha/usaha_router.dart';
import '../../activity_router.dart';
import '../../domain/feed_opens_comments.dart';
import '../../../../shared/entity_comments/open_comments_query.dart';
import '../activity_labels.dart';
import '../../domain/entities/feed_activity_item.dart';
import 'activity_kind_avatar.dart';
import 'feed_audio_chip.dart';
import '../../../../l10n/app_localizations.dart';

/// Satu baris feed "Aktivitas terbaru" (home + profil publik).
class ActivityFeedTile extends ConsumerWidget {
  const ActivityFeedTile({super.key, required this.item, this.showCta = true});

  final FeedActivityItem item;

  /// false = sembunyikan label CTA + chevron di kanan (mis. profil sendiri,
  /// aksi ke karya sendiri tidak relevan). Tap baris tetap navigasi.
  final bool showCta;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.theme;
    final auth = ref.watch(authStatusProvider).value;
    final l10n = AppLocalizations.of(context);
    // #472: item trending tanpa aktor; baris nama diisi alasan tampil.
    final actorLabel = item.actor == null
        ? feedReasonLabel(l10n, item.reason) ?? l10n.feedActorFallback
        : displayPublicAccountLabel(
            displayName: item.actor!.displayName,
            username: item.actor!.username,
          );
    final canOpenProfile = isLinkablePublicUsername(item.actor?.username);
    // Trending: createdAt = umur entitas, bukan kejadian -> tanpa waktu relatif.
    final dateLabel = item.isTrending
        ? ''
        : formatRelativeCompact(DateTime.tryParse(item.createdAt));
    final kindLabel = _friendlyKindLabel(item.kind, l10n);
    // Non-kata trending (wisata/kuliner/karya): body server = label alasan,
    // nama entitas di subtitle -> nama tampil sebagai isi utama, bukan meta.
    final trendingNamed = item.isTrending && item.kind != FeedActivityKind.word;
    final subtitle = trendingNamed ? null : item.subtitle?.trim();
    final previewUrl = item.previewImageUrl?.trim();
    final hasImagePreview = previewUrl != null && previewUrl.isNotEmpty;
    final showInlineAudioChip = feedShowsInlineAudioChip(item);
    final showAudioThumb = feedShowsAudioThumb(item);
    const thumbSize = 72.0;

    /// #166 / #179: usulan kata baru pending. Verifikator buka sesi
    /// Setujui/Tolak untuk kontribusi itu (bukan antrean yang sering kosong).
    /// Tamu hanya dapat info: kata belum tayang di mana pun.
    final isPendingSubmission =
        item.kind == FeedActivityKind.contribution &&
        item.target?.status == 'pending_review';
    final canReview = canReviewQueue(auth?.role);
    final opensPendingReview = isPendingSubmission && canReview;
    final path = _navigatePath(item);
    // CTA "Lihat kata" untuk kata published; "Tinjau usulan" hanya verifikator
    // pada usulan pending. Pending+tamu: toast, tidak ada CTA label
    // (baris tetap bisa ditap).
    final wouldShowCta =
        switch (item.kind) {
          FeedActivityKind.contribution => !(isPendingSubmission && !canReview),
          _ => true,
        } &&
        showCta &&
        (path != null || opensPendingReview);
    final provisionalCta = wouldShowCta
        ? _ctaLabel(
            item.kind,
            l10n,
            pendingReview: isPendingSubmission && canReview,
          )
        : null;
    // "Jinye" + "Lihat Jinye" dobel: simpan label jenis di kiri, sembunyikan
    // CTA yang mengulang nama jenis. Tap baris tetap navigasi.
    final ctaRepeatsKind =
        kindLabel != null &&
        provisionalCta != null &&
        provisionalCta.toLowerCase().contains(kindLabel.toLowerCase());
    final ctaText = ctaRepeatsKind ? null : provisionalCta;
    final contextMeta = [
      ?kindLabel,
      if (subtitle != null && subtitle.isNotEmpty) subtitle,
      if (hasImagePreview && (item.previewImageCount ?? 0) > 1)
        l10n.discussionFeedPhotos(item.previewImageCount!),
    ].join(' · ');
    final rawBodyText = trendingNamed
        ? (item.subtitle ?? '')
        : item.kind == FeedActivityKind.jinye
        ? stripJinyeFeedPrefix(item.body)
        : item.body;
    final bodyText = isFeedAudioOnlyBodyText(rawBodyText)
        ? l10n.feedBodyAudioOnly
        : rawBodyText;

    // Avatar 40 + Gap 12: indent meta/CTA supaya sejajar teks, bukan avatar.
    // Meta+CTA di BAWAH baris thumb supaya lebar penuh - bila di dalam
    // Expanded sebelah thumb, CTA "Lihat …" menjorok ~84px ke kiri vs item
    // tanpa foto (thumb 72 + Gap 12).
    const leadingInset = 40.0 + 12.0;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.deferToChild,
              onTap: canOpenProfile
                  ? () => UserProfileRouter.open(context, item.actor!.username!)
                  : null,
              child: ActivityKindAvatar(
                kind: item.kind,
                imageUrl: item.actor?.avatarUrl,
                name: actorLabel,
                username: item.actor?.username,
                size: 40,
              ),
            ),
            const Gap(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Flexible(
                        // Align longgar: hit nama = teks+badge, bukan full Flexible.
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: PublicAccountName(
                            label: actorLabel,
                            isVerifier: item.actor?.isVerifier ?? false,
                            isSponsor: item.actor?.isSponsor ?? false,
                            sponsorTier: item.actor?.sponsorTier,
                            displayedRoleBadge: item.actor?.displayedRoleBadge,
                            onTap: canOpenProfile
                                ? () => UserProfileRouter.open(
                                    context,
                                    item.actor!.username!,
                                  )
                                : null,
                            style: theme.typography.body.sm.copyWith(
                              fontWeight: FontWeight.w700,
                              height: 1.25,
                              color: canOpenProfile
                                  ? theme.colors.primary
                                  : theme.colors.foreground,
                            ),
                          ),
                        ),
                      ),
                      if (dateLabel.isNotEmpty) ...[
                        const Gap(8),
                        Text(
                          dateLabel,
                          style: theme.typography.body.xs.copyWith(
                            color: theme.colors.mutedForeground,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (canOpenProfile)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        behavior: HitTestBehavior.deferToChild,
                        onTap: () => UserProfileRouter.open(
                          context,
                          item.actor!.username!,
                        ),
                        child: Text(
                          '@${item.actor!.username}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.typography.body.xs.copyWith(
                            color: theme.colors.mutedForeground,
                            fontWeight: FontWeight.w500,
                            height: 1.25,
                          ),
                        ),
                      ),
                    ),
                  if (showInlineAudioChip) ...[
                    const Gap(4),
                    FeedAudioChip(
                      label: l10n.feedBodyAudioOnly,
                      durationMs: item.previewAudioDurationMs,
                    ),
                  ] else if (bodyText.isNotEmpty) ...[
                    const Gap(4),
                    Text.rich(
                      TextSpan(
                        children: [
                          // Komentar/diskusi = teks bebas user; kutipannya bukan
                          // lemma, tapi `@username` di dalamnya ditebalkan.
                          if (switch (item.kind) {
                            FeedActivityKind.comment ||
                            FeedActivityKind.discussion ||
                            FeedActivityKind.pantun ||
                            FeedActivityKind.jinye ||
                            FeedActivityKind.bekesah ||
                            FeedActivityKind.karya => true,
                            _ => false,
                          })
                            buildThreadMentionTextSpan(
                              bodyText,
                              baseStyle: const TextStyle(),
                              mentionStyle: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: theme.colors.primary,
                              ),
                              hashtagStyle: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: theme.colors.primary,
                              ),
                              onHashtagTap: (tag) =>
                                  context.push('/hashtags/$tag'),
                            )
                          else
                            for (final (text, lemma) in splitQuotedLemma(
                              bodyText,
                            ))
                              TextSpan(
                                text: text,
                                style: lemma
                                    ? const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      )
                                    : null,
                              ),
                        ],
                      ),
                      maxLines: item.kind == FeedActivityKind.tujuman ? 3 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typography.body.sm.copyWith(
                        height: 1.35,
                        color: theme.colors.foreground,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (hasImagePreview) ...[
              const Gap(12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: ColoredBox(
                  color: theme.colors.secondary,
                  child: SizedBox(
                    width: thumbSize,
                    height: thumbSize,
                    child: CachedNetworkImageWithFallback(
                      // #524: kartu Tujuman 1:1 - URL asli dulu, wsrv/raw sebagai fallback.
                      imageUrl: item.kind == FeedActivityKind.tujuman ||
                              item.kind == FeedActivityKind.cardShare
                          ? previewUrl
                          : (displayImageUrl(previewUrl) ?? previewUrl),
                      fallbackUrl: item.kind == FeedActivityKind.tujuman ||
                              item.kind == FeedActivityKind.cardShare
                          ? (jsDelivrToRawGithubUrl(previewUrl) ??
                              displayImageUrl(previewUrl))
                          : null,
                      // Kartu share (Tujuman / lemma): contain supaya tidak terpotong.
                      fit: item.kind == FeedActivityKind.tujuman ||
                              item.kind == FeedActivityKind.cardShare
                          ? BoxFit.contain
                          : BoxFit.cover,
                      expand: false,
                    ),
                  ),
                ),
              ),
            ] else if (showAudioThumb) ...[
              const Gap(12),
              FeedAudioThumb(semanticsLabel: l10n.feedAudioPreviewSemantics),
            ],
          ],
        ),
        if (contextMeta.isNotEmpty || path != null) ...[
          const Gap(4),
          Padding(
            padding: const EdgeInsets.only(left: leadingInset),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    contextMeta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.typography.body.xs.copyWith(
                      color: theme.colors.mutedForeground,
                      height: 1.25,
                    ),
                  ),
                ),
                // CTA hanya label; tap ditangani InkWell baris (tujuan sama).
                // Sengaja muted: fokus visual tetap di lemma, bukan CTA.
                if (ctaText != null) ...[
                  const Gap(8),
                  Text(
                    ctaText,
                    style: theme.typography.body.xs.copyWith(
                      color: theme.colors.mutedForeground,
                      fontWeight: FontWeight.w500,
                      height: 1.25,
                    ),
                  ),
                  Icon(
                    FLucideIcons.chevronRight,
                    size: 14,
                    color: theme.colors.mutedForeground,
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );

    return Material(
      color: Colors.transparent,
      child: PressableRow(
        // #179: verifikator pada usulan pending → sesi Setujui/Tolak.
        // #166: tanpa akses review = tap toast (bukan dead row).
        // Baris tanpa tujuan = onTap null (tidak ada ripple menyesatkan).
        onTap: (path == null && !isPendingSubmission)
            ? null
            : () {
                FocusManager.instance.primaryFocus?.unfocus();
                if (isPendingSubmission && !canReview) {
                  showFToast(
                    context: context,
                    title: Text(l10n.feedPendingToast),
                  );
                  return;
                }
                if (opensPendingReview) {
                  final wordId = item.target?.id;
                  if (wordId != null && wordId.isNotEmpty) {
                    unawaited(openPendingWordReview(context, ref, wordId));
                  }
                  return;
                }
                if (item.reason != null) {
                  unawaited(
                    AnalyticsService.instance.logFypItemTap(
                      reason: item.reason!,
                      kind: item.kind.name,
                    ),
                  );
                }
                // #102: pengumuman bawa payload beku (detail tanpa fetch ulang).
                // Komentar: buka sheet komentar di halaman target (`?comments=1`).
                final dest = feedItemOpensComments(item)
                    ? pathWithOpenComments(path!)
                    : path!;
                context.push(dest, extra: item.announcement);
              },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 12, 0, 8),
          child: content,
        ),
      ),
    );
  }

  /// Label singkat non-teknis di meta (bukan entity_type mentah).
  static String? _friendlyKindLabel(
    FeedActivityKind kind,
    AppLocalizations l10n,
  ) {
    return switch (kind) {
      FeedActivityKind.word => l10n.feedKindWord,
      FeedActivityKind.comment => l10n.feedKindComment,
      FeedActivityKind.vote ||
      FeedActivityKind.voteUp ||
      FeedActivityKind.voteDown => l10n.feedKindVote,
      FeedActivityKind.discussion => l10n.feedKindDiscussion,
      FeedActivityKind.chat => l10n.feedKindChat,
      FeedActivityKind.pantun => l10n.feedKindPantun,
      FeedActivityKind.jinye => l10n.feedKindJinye,
      FeedActivityKind.bekesah => l10n.feedKindBekesah,
      FeedActivityKind.wordImage => l10n.feedKindImage,
      FeedActivityKind.wordAudio => l10n.feedKindAudio,
      FeedActivityKind.pronunciation => l10n.feedKindPronunciation,
      FeedActivityKind.example => l10n.feedKindExample,
      FeedActivityKind.searchMiss => l10n.feedKindSearchMiss,
      FeedActivityKind.welcome => l10n.feedKindWelcome,
      FeedActivityKind.cardShare => l10n.feedKindShare,
      FeedActivityKind.suggestion => l10n.feedKindSuggestion,
      FeedActivityKind.contribution => l10n.feedKindContribution,
      FeedActivityKind.verification => l10n.feedKindVerification,
      FeedActivityKind.announcement => l10n.feedKindAnnouncement,
      FeedActivityKind.placePhoto => l10n.feedKindPlacePhoto,
      FeedActivityKind.placeListing => l10n.feedKindPlace,
      FeedActivityKind.event => l10n.feedKindEvent,
      FeedActivityKind.usaha => l10n.feedKindUsaha,
      FeedActivityKind.layanan => l10n.feedKindLayanan,
      FeedActivityKind.culinary => l10n.feedKindCulinary,
      FeedActivityKind.article => l10n.feedKindArticle,
      FeedActivityKind.tuturAdat => l10n.feedKindTuturAdat,
      FeedActivityKind.karya => l10n.feedKindKarya,
      FeedActivityKind.leaderboardRank => l10n.feedKindLeaderboard,
      FeedActivityKind.tujuman => l10n.feedKindTujuman,
      FeedActivityKind.avatarUpdate => l10n.feedKindAvatarUpdate,
      FeedActivityKind.bejelujor => l10n.feedKindBejelujor,
    };
  }

  static String _ctaLabel(
    FeedActivityKind kind,
    AppLocalizations l10n, {
    bool pendingReview = false,
  }) {
    // #166: usulan pending → CTA tinjau, bukan buka detail.
    if (pendingReview && kind == FeedActivityKind.contribution) {
      return l10n.feedCtaReview;
    }
    return switch (kind) {
      FeedActivityKind.vote ||
      FeedActivityKind.voteUp ||
      FeedActivityKind.voteDown => l10n.feedCtaVote,
      FeedActivityKind.word => l10n.feedCtaSeeMeaning,
      FeedActivityKind.comment => l10n.feedCtaReply,
      FeedActivityKind.discussion => l10n.feedCtaDiscuss,
      FeedActivityKind.chat => l10n.feedCtaChat,
      FeedActivityKind.pantun => l10n.feedCtaSeePantun,
      FeedActivityKind.jinye => l10n.feedCtaSeeJinye,
      FeedActivityKind.bekesah => l10n.feedCtaSeeBekesah,
      FeedActivityKind.wordImage => l10n.feedCtaSeePhoto,
      FeedActivityKind.wordAudio => l10n.feedCtaListen,
      FeedActivityKind.pronunciation => l10n.feedCtaSeePronunciation,
      FeedActivityKind.example => l10n.feedCtaSeeExample,
      FeedActivityKind.searchMiss => l10n.feedCtaHelpFill,
      FeedActivityKind.welcome => l10n.feedCtaSeeWelcome,
      FeedActivityKind.avatarUpdate => l10n.feedCtaSeeProfile,
      FeedActivityKind.cardShare => l10n.feedCtaSeeCard,
      FeedActivityKind.suggestion => l10n.feedCtaSeeSuggestion,
      FeedActivityKind.contribution ||
      FeedActivityKind.verification => l10n.feedCtaSeeWord,
      FeedActivityKind.announcement => l10n.feedCtaReadAnnouncement,
      FeedActivityKind.placePhoto ||
      FeedActivityKind.placeListing => l10n.feedCtaSeePlace,
      FeedActivityKind.event => l10n.feedCtaSeeEvent,
      FeedActivityKind.usaha => l10n.feedCtaSeeUsaha,
      FeedActivityKind.layanan => l10n.feedCtaSeeLayanan,
      FeedActivityKind.culinary => l10n.feedCtaSeeCulinary,
      FeedActivityKind.article => l10n.feedCtaSeeArticle,
      FeedActivityKind.tuturAdat => l10n.feedCtaSeeTuturAdat,
      FeedActivityKind.karya => l10n.feedCtaSeeKarya,
      FeedActivityKind.leaderboardRank => l10n.feedCtaSeeLeaderboard,
      FeedActivityKind.tujuman => l10n.feedCtaPlayTujuman,
      FeedActivityKind.bejelujor => l10n.feedCtaSeeBejelujor,
    };
  }

  String? _navigatePath(FeedActivityItem item) {
    final target = item.target;
    if (target == null) return null;
    switch (target.type) {
      case 'word':
        // #179: usulan pending tidak punya path statis. Verifikator lookup
        // kontribusi lalu buka sesi; tamu toast. Detail publik 404.
        if (item.kind == FeedActivityKind.contribution &&
            target.status == 'pending_review') {
          return null;
        }
        // Lemma/makna baru dari feed: buka detail dengan makna menunggu
        // + panel vote jempol (include_unverified=1).
        return wordDetailPath(target.id, includeUnverified: true);
      case 'announcement':
        // #102: payload beku diteruskan via extra - detail tanpa fetch ulang.
        return ActivityRouter.announcementDetail.path.replaceFirst(
          ':id',
          target.id,
        );
      case 'chat':
        return DiscussionRouter.chat.path;
      case 'leaderboard':
        return BalehoBoard.weeklyLeaderboardPath;
      case 'tujuman':
        // #488/#512: share bergambar -> detail (id = ULID event, strip
        // prefix wire beranda `tujuman:`). Tanpa gambar -> game dari mode.
        if (item.previewImageUrl?.trim().isNotEmpty ?? false) {
          final eventId = tujumanShareEventId(target.id);
          // Legacy cache: target.id masih mode; pakai id item feed.
          final shareId = (eventId == 'daily' || eventId == 'practice')
              ? tujumanShareEventId(item.id)
              : eventId;
          return TujumanRouter.shareDetailPath(shareId);
        }
        final mode = target.mode ??
            (target.id == 'practice' || target.id == 'daily'
                ? target.id
                : 'daily');
        return mode == 'practice'
            ? TujumanRouter.practice.path
            : TujumanRouter.daily.path;
      case 'discussion':
        // Pantun dulu di-wire sebagai discussion (target.type discussion).
        // Response lama / cache L1: bedakan lewat body copy tetap API.
        if (item.body == 'Menulis pantun' || item.body == 'Membalas pantun') {
          return EntertainmentRouter.pantunDetailPath(target.id);
        }
        return DiscussionRouter.detailPath(target.id);
      case 'pantun':
        return EntertainmentRouter.pantunDetailPath(target.id);
      case 'jinye':
        return JinyeRouter.detailPath(target.id);
      case 'bekesah':
        return BekesahRouter.detailPath(target.id);
      case 'place':
        // #187: target = slug tempat (bukan ULID) - detail publik mobile.
        return ExploreRouter.place.path.replaceFirst(':slug', target.id);
      case 'event':
        // target = slug acara (bukan ULID) - detail publik mobile.
        return EventRouter.detail.path.replaceFirst(':slug', target.id);
      case 'usaha':
        // target = slug usaha (bukan ULID) - detail publik mobile.
        return UsahaRouter.detailPath(target.id);
      case 'layanan':
        return LayananRouter.detailPath(target.id);
      case 'culinary':
        // target = slug kuliner (bukan ULID) - detail publik mobile.
        return ExploreRouter.cuisineDetail.path.replaceFirst(
          ':slug',
          target.id,
        );
      case 'culinary_place':
        // Tempat sekarang adalah usaha
        return UsahaRouter.detailPath(target.id);
      case 'article':
        return EncyclopediaRouter.detailPath(target.id);
      case 'tutur_adat':
        return TuturAdatRouter.detailPath(target.id);
      case 'karya':
        return KaryaRouter.detailPath(target.id);
      case 'welcome':
        final welcomeUser = target.id.trim();
        if (welcomeUser.isEmpty || !isLinkablePublicUsername(welcomeUser)) {
          return null;
        }
        return ActivityRouter.welcomeDetailPath(welcomeUser);
      case 'user':
        // Tile welcome (`user_joined`): buka thread sapaan, bukan hanya profil.
        if (item.kind == FeedActivityKind.welcome) {
          final welcomeActor = item.actor?.username?.trim();
          if (welcomeActor == null ||
              welcomeActor.isEmpty ||
              !isLinkablePublicUsername(welcomeActor)) {
            return null;
          }
          return ActivityRouter.welcomeDetailPath(welcomeActor);
        }
        final username = item.actor?.username?.trim();
        if (username == null ||
            username.isEmpty ||
            !isLinkablePublicUsername(username)) {
          return null;
        }
        return UserProfileRouter.profile.path.replaceFirst(
          ':username',
          Uri.encodeComponent(username),
        );
      case 'search_miss':
        final term = _searchMissTerm(item);
        // #144: arah search-miss untuk memilih field prefill yang tepat di
        // form usul (direction 'translation' → kata Indonesia ke padanan).
        final searchIn = target.direction;
        final q = Uri(
          queryParameters: <String, String>{
            if (term != null && term.isNotEmpty) 'lemma': term,
            'search_in': ?searchIn,
            'miss_id': target.id,
          },
        ).query;
        return '${ContributionRouter.contribute.path}?$q';
      default:
        return null;
    }
  }

  String? _searchMissTerm(FeedActivityItem item) {
    // Baru: Mencari "term" - belum ada...
    // Lama: mencari term tapi tidak terdapat...
    final body = item.body;
    final quoted = RegExp(r'Mencari "([^"]+)"').firstMatch(body);
    if (quoted != null) return quoted.group(1)?.trim();
    const prefix = 'mencari ';
    const suffix = ' tapi tidak terdapat';
    if (!body.startsWith(prefix) || !body.contains(suffix)) return null;
    return body.substring(prefix.length, body.indexOf(suffix)).trim();
  }
}
