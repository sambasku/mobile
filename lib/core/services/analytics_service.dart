import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

import '../../flavors.dart';

/// Nama event kanonik .
abstract final class AnalyticsEvents {
  static const screenView = 'screen_view';
  static const searchSubmit = 'search_submit';

  /// Terapkan filter drawer di Cari Kata (kategori + kelengkapan).
  static const dictFilterApply = 'dict_filter_apply';
  static const wotdTap = 'wotd_tap';
  static const wordOpen = 'word_open';
  static const audioPlay = 'audio_play';
  static const contributeStart = 'contribute_start';
  static const contributeSubmit = 'contribute_submit';
  static const contributeSuccess = 'contribute_success';
  static const contributeFail = 'contribute_fail';
  static const exploreCategoryTap = 'explore_category_tap';
  static const mapOpen = 'map_open';
  static const mapFallbackShown = 'map_fallback_shown';
  static const mapBasemapChange = 'map_basemap_change';
  static const streetviewDrop = 'streetview_drop';
  static const streetviewOpen = 'streetview_open';
  static const streetviewPropose = 'streetview_propose';
  static const wilayahKecDetailOpen = 'wilayah_kec_detail_open';
  static const wilayahDesaDetailOpen = 'wilayah_desa_detail_open';
  static const wilayahDesaSelect = 'wilayah_desa_select';
  static const wilayahDesaDeselect = 'wilayah_desa_deselect';
  static const wilayahKecSelect = 'wilayah_kec_select';
  static const voteCast = 'vote_cast';
  static const voteDeckView = 'vote_deck_view';
  static const voteDeckSwipe = 'vote_deck_swipe';
  static const bookmarkToggle = 'bookmark_toggle';
  static const shareStart = 'share_start';
  static const shareComplete = 'share_complete';
  static const wordCardShareSheetOpen = 'word_card_share_sheet_open';
  static const wordCardShareConfirm = 'word_card_share_confirm';
  static const wordCardFeedShare = 'word_card_feed_share';
  static const wordCardJinyeShare = 'word_card_jinye_share';
  static const authLoginSuccess = 'auth_login_success';
  static const authLoginFail = 'auth_login_fail';
  static const authRegisterSuccess = 'auth_register_success';
  static const authLogout = 'auth_logout';
  static const searchMissTap = 'search_miss_tap';
  static const searchMissListOpen = 'search_miss_list_open';

  /// #193: pengguna ganti chip kategori feed beranda.
  static const feedFilter = 'feed_filter';
  static const backToTop = 'back_to_top';
  static const photoLoveToggle = 'photo_love_toggle';

  /// #472: tap item chip Rekomendasi (param `reason`, `kind`).
  static const fypItemTap = 'fyp_item_tap';

  /// Pengguna ganti chip Desa/Wisata/Usaha/Acara di sheet Wilayah.
  static const wilayahSheetTab = 'wilayah_sheet_tab';

  /// Toggle garis batas kecamatan di peta Wilayah.
  static const wilayahBordersToggle = 'wilayah_borders_toggle';

  /// Toggle pin wisata di peta Wilayah.
  static const wilayahWisataToggle = 'wilayah_wisata_toggle';

  /// Toggle pin usaha di peta Wilayah.
  static const wilayahUsahaToggle = 'wilayah_usaha_toggle';

  /// Chip Desa di profil kecamatan dibuka (daftar desa).
  static const wilayahVillageTabOpen = 'wilayah_village_tab_open';

  /// Tap baris desa di chip Desa kecamatan -> detail desa.
  static const wilayahVillageItemTap = 'wilayah_village_item_tap';

  /// Buka hub Data & Statistik dari Eksplorasi.
  static const exploreStatistikHubOpen = 'explore_statistik_hub_open';

  /// Ganti chip scope di hub (kabupaten / kecamatan / desa).
  static const exploreStatistikScopeSelect = 'explore_statistik_scope_select';

  static const exploreStatistikCategoryTap = 'explore_statistik_category_tap';

  /// Tap CTA buka data asli (origin_url) di detail statistik.
  static const exploreStatistikOriginTap = 'explore_statistik_origin_tap';

  /// Filter lokal di tabel output_kind table (setelah debounce; tanpa teks query).
  static const exploreStatistikTableSearch = 'explore_statistik_table_search';

  /// Ganti dimensi filter enum (drawer) di detail statistik.
  static const exploreStatistikFilterApply = 'explore_statistik_filter_apply';

  /// Ganti tampilan tabel vs kartu di detail output_kind table.
  static const exploreStatistikTableLayout = 'explore_statistik_table_layout';

  /// Tap baris tabel/kartu untuk lihat metadata di sheet.
  static const exploreStatistikTableRowOpen =
      'explore_statistik_table_row_open';

  /// Chip Statistik di profil kecamatan (list master enabled).
  static const wilayahStatisticTabOpen = 'wilayah_statistic_tab_open';

  /// Cari di tab Statistik (server-side, setelah debounce; tanpa teks query).
  static const wilayahStatisticSearch = 'wilayah_statistic_search';

  /// Tap item di list statistik → push halaman chart.
  static const wilayahStatisticItemTap = 'wilayah_statistic_item_tap';

  /// Chart statistik tampil setelah join ke kecamatan.
  static const wilayahStatisticChartShow = 'wilayah_statistic_chart_show';

  /// Ganti tampilan multi-chart cartesian (line / bar_*).
  static const wilayahStatisticChartView = 'wilayah_statistic_chart_view';

  /// Tap kredit provider Open Data di chart.
  static const wilayahStatisticProviderTap = 'wilayah_statistic_provider_tap';

  /// Buka sheet pilih kecamatan pembanding di chart statistik.
  static const wilayahStatisticCompareOpen = 'wilayah_statistic_compare_open';

  /// Pilih kecamatan pembanding (setelah sheet).
  static const wilayahStatisticCompareSelect =
      'wilayah_statistic_compare_select';

  /// Tombol Wikipedia di profil wilayah (langsung in-app browser).
  static const wilayahWikipediaOpen = 'wilayah_wikipedia_open';
  static const commentSubmit = 'comment_submit';

  /// Bukan `notification_open`: nama itu reserved Firebase (otomatis dari FCM).
  static const inboxOpen = 'inbox_open';
  static const achievementsView = 'achievements_view';
  static const achievementBadgeView = 'achievement_badge_view';
  static const notificationItemTap = 'notification_item_tap';

  /// Shortcut profil "Izinkan notifikasi".
  /// `result`: granted | denied | settings | dismissed. `source`: profile.
  static const notificationAllow = 'notification_allow';

  /// Pilih jenis usulan dari daftar. `category`: kode `SuggestCategory`.
  static const suggestEditCategoryPick = 'suggest_edit_category_pick';
  static const suggestEditSubmit = 'suggest_edit_submit';
  static const audioRecordStart = 'audio_record_start';
  static const audioRecordSubmit = 'audio_record_submit';
  static const reportWordSubmit = 'report_word_submit';
  static const imageViolenceReveal = 'image_violence_reveal';
  static const reportBugSubmit = 'report_bug_submit';
  static const contentReportSubmit = 'content_report_submit';
  static const onboardingComplete = 'onboarding_complete';
  static const themeChange = 'theme_change';
  static const localeChosen = 'locale_chosen';
  static const reviewApprove = 'review_approve';
  static const reviewReject = 'review_reject';
  static const reviewCorrect = 'review_correct';
  static const reviewSkip = 'review_skip';

  /// Verifikator Setujui dari badge makna di detail lemma (#478).
  static const wordVerifyFromDetail = 'word_verify_from_detail';
  static const verifierApplySubmit = 'verifier_apply_submit';
  static const poiOpen = 'poi_open';
  static const cuisineOpen = 'cuisine_open';

  /// Tap kartu tautan lintas fitur (`content_links` / Terkait).
  static const contentRelatedOpen = 'content_related_open';

  /// Detail usaha / acara / pantun dibuka.
  static const usahaOpen = 'usaha_open';
  static const eventOpen = 'event_open';
  static const pantunOpen = 'pantun_open';
  static const karyaAccessTap = 'karya_access_tap';

  /// Daftar usulan milik user dibuka (bukan form kontribusi).
  static const usulanWisataOpen = 'usulan_wisata_open';
  static const usulanUsahaOpen = 'usulan_usaha_open';
  static const usulanKulinerOpen = 'usulan_kuliner_open';
  static const usulanAcaraOpen = 'usulan_acara_open';

  /// Form kontribusi dibuka (sebelum kirim).
  static const wisataContributeOpen = 'wisata_contribute_open';
  static const usahaContributeOpen = 'usaha_contribute_open';
  static const kulinerContributeOpen = 'kuliner_contribute_open';
  static const acaraContributeOpen = 'acara_contribute_open';
  static const pantunComposeOpen = 'pantun_compose_open';

  /// Form kontribusi berhasil dikirim ke API.
  static const wisataContributeSubmit = 'wisata_contribute_submit';
  static const usahaContributeSubmit = 'usaha_contribute_submit';
  static const kulinerContributeSubmit = 'kuliner_contribute_submit';
  static const acaraContributeSubmit = 'acara_contribute_submit';
  static const pantunSubmit = 'pantun_submit';

  /// Aksi domain usaha / wisata / pantun di luar open+submit form.
  static const usahaClaimsOpen = 'usaha_claims_open';
  static const usahaClaimSubmit = 'usaha_claim_submit';
  static const usahaSayaOpen = 'usaha_saya_open';
  static const usahaReportSubmit = 'usaha_report_submit';
  static const placePhotosOpen = 'place_photos_open';
  static const pantunReportSubmit = 'pantun_report_submit';
  static const tujumanStart = 'tujuman_start';
  static const tujumanGuess = 'tujuman_guess';
  static const tujumanWin = 'tujuman_win';
  static const tujumanLose = 'tujuman_lose';
  static const tujumanShare = 'tujuman_share';
  static const tujumanFeedShare = 'tujuman_feed_share';
  static const tujumanShareSheetOpen = 'tujuman_share_sheet_open';
  static const tujumanShareConfirm = 'tujuman_share_confirm';
  static const tujumanShareDetailOpen = 'tujuman_share_detail_open';
  static const tujumanClueOpen = 'tujuman_clue_open';
  static const tujumanHowToOpen = 'tujuman_howto_open';
  static const tujumanPracticeDictOpen = 'tujuman_practice_dict_open';

  static const gameSoundToggle = 'game_sound_toggle';
  static const merangkaiOpen = 'merangkai_open';
  static const merangkaiWordFound = 'merangkai_word_found';
  static const merangkaiChallengeWin = 'merangkai_challenge_win';
  static const merangkaiChallengeLose = 'merangkai_challenge_lose';
  static const merangkaiHowtoOpen = 'merangkai_howto_open';
  static const merangkaiNotInDict = 'merangkai_not_in_dict';
  static const merangkaiDailyOpen = 'merangkai_daily_open';
  static const merangkaiDailyLeaderboardOpen =
      'merangkai_daily_leaderboard_open';

  static const pantunDelete = 'pantun_delete';

  /// Voice room (LiveKit) - analitik produk, bukan feed.
  static const voiceJoin = 'voice_join';
  static const voiceLeave = 'voice_leave';
  static const voiceDisconnect = 'voice_disconnect';
  static const voiceJoinFail = 'voice_join_fail';
  static const voiceStripExpand = 'voice_strip_expand';
  static const voiceStripCollapse = 'voice_strip_collapse';

  static const tuturAdatOpen = 'tutur_adat_open';
  static const tuturAdatListOpen = 'tutur_adat_list_open';
  static const tuturAdatContributeOpen = 'tutur_adat_contribute_open';
  static const tuturAdatContributeSubmit = 'tutur_adat_contribute_submit';
  static const tuturAdatReportSubmit = 'tutur_adat_report_submit';

  /// Timeline hashtag dibuka (#508).
  static const hashtagOpen = 'hashtag_open';

  /// Hub pencarian dibuka (#518).
  static const searchHubOpen = 'search_hub_open';

  /// Tap hashtag trending di empty hub (#518).
  static const hashtagTrendingTap = 'hashtag_trending_tap';

  /// Tap hasil hub pencarian (#518).
  static const searchHubResultTap = 'search_hub_result_tap';

  static const encyclopediaOpen = 'encyclopedia_open';
  static const encyclopediaListOpen = 'encyclopedia_list_open';
  static const encyclopediaContributeOpen = 'encyclopedia_contribute_open';
  static const encyclopediaContributeSubmit = 'encyclopedia_contribute_submit';

  static const layananOpen = 'layanan_open';
  static const layananListOpen = 'layanan_list_open';
  static const layananContributeOpen = 'layanan_contribute_open';
  static const layananContributeSubmit = 'layanan_contribute_submit';
  static const usulanLayananOpen = 'usulan_layanan_open';

  static const communityOpen = 'community_open';
  static const communityListOpen = 'community_list_open';
  static const communityFeaturedOpen = 'community_featured_open';
  static const communityContributeOpen = 'community_contribute_open';
  static const communityContributeSubmit = 'community_contribute_submit';
  static const usulanCommunityOpen = 'usulan_community_open';

  static const bejelujorHubOpen = 'bejelujor_hub_open';
  static const bejelujorTreeOpen = 'bejelujor_tree_open';
  static const bejelujorInviteAccept = 'bejelujor_invite_accept';
  static const bejelujorInviteUsername = 'bejelujor_invite_username';
  static const bejelujorInvitesOpen = 'bejelujor_invites_open';
  static const bejelujorInviteDecline = 'bejelujor_invite_decline';
  static const bejelujorPersonLink = 'bejelujor_person_link';
  static const bejelujorPersonUnlink = 'bejelujor_person_unlink';
  static const bejelujorPersonProfileOpen = 'bejelujor_person_profile_open';
  static const bejelujorChildReassignCouple = 'bejelujor_child_reassign_couple';
  static const bejelujorSiblingAutoParent = 'bejelujor_sibling_auto_parent';
  static const bejelujorSyncManual = 'bejelujor_sync_manual';
  static const bejelujorRemoteChangesSeen = 'bejelujor_remote_changes_seen';
  static const bejelujorRemoteReload = 'bejelujor_remote_reload';
  static const bejelujorTreesRehydrate = 'bejelujor_trees_rehydrate';

  /// Ganti judul silsilah. `storage_mode`: local | online. `entry`: hub | tree.
  static const bejelujorTreeRename = 'bejelujor_tree_rename';

  /// Cloud dari lokal. `entry`: hub | tree | create.
  static const bejelujorGoOnline = 'bejelujor_go_online';

  /// Lokal dari cloud (hard-delete server). `entry`: hub | tree.
  static const bejelujorGoOffline = 'bejelujor_go_offline';
  static const bejelujorOwnershipTransfer = 'bejelujor_ownership_transfer';

  static const karyaOpen = 'karya_open';
  static const karyaListOpen = 'karya_list_open';
  static const karyaContributeOpen = 'karya_contribute_open';
  static const karyaContributeSubmit = 'karya_contribute_submit';
  static const karyaAlbumPick = 'karya_album_pick';
  static const karyaCoverCtaTap = 'karya_cover_cta_tap';
  static const usulanKaryaOpen = 'usulan_karya_open';

  static const pantunFeedOpen = 'pantun_feed_open';
  static const permainanListOpen = 'permainan_list_open';
  static const bejanjangLokOpen = 'bejanjang_lok_open';
  static const bejanjangLokOnline = 'bejanjang_lok_online';
  static const bejanjangLokDownloadStart = 'bejanjang_lok_download_start';
  static const bejanjangLokDownloadDone = 'bejanjang_lok_download_done';
  static const bejanjangLokDownloadFail = 'bejanjang_lok_download_fail';
  static const placeListOpen = 'place_list_open';
  static const cuisineListOpen = 'cuisine_list_open';
  static const pinsOpen = 'pins_open';

  static const jinyeOpen = 'jinye_open';
  static const jinyeCreateOpen = 'jinye_create_open';
  static const jinyeCreateSubmit = 'jinye_create_submit';

  static const bekesahOpen = 'bekesah_open';
  static const bekesahComposeOpen = 'bekesah_compose_open';
  static const bekesahCreateSubmit = 'bekesah_create_submit';
  static const bekesahCommentSubmit = 'bekesah_comment_submit';
  static const bekesahReact = 'bekesah_react';
  static const bekesahRepost = 'bekesah_repost';
  static const jinyeAskSubmit = 'jinye_ask_submit';
  static const jinyeAskAnswerSubmit = 'jinye_ask_answer_submit';
  static const jinyeAskAnswerPromote = 'jinye_ask_answer_promote';

  /// Pilihan sheet sebelum kirim teks di Jinye tanya. `kind`: meaning | comment.
  /// `surface`: circle | detail. Tanpa teks komentar dan tanpa lemma.
  static const jinyeAskSendIntent = 'jinye_ask_send_intent';
  static const welcomeOpen = 'welcome_open';
  static const welcomeCommentSubmit = 'welcome_comment_submit';

  /// Foto ditambah di compose Jinye (kamera/galeri); param `count`.
  static const jinyeCreatePhotoAdd = 'jinye_create_photo_add';

  /// Tap tombol floating Aa / tambah teks saat foto sudah masuk (#513).
  static const jinyeComposeAddTextTap = 'jinye_compose_add_text_tap';

  /// User memilih saran @mention di compose Jinye (#513).
  static const jinyeComposeMentionInsert = 'jinye_compose_mention_insert';
  static const jinyeReact = 'jinye_react';
  static const pantunReact = 'pantun_react';
  static const commentReact = 'comment_react';
  static const commentUnreact = 'comment_unreact';

  /// Komentar dikirim dari footer circle viewer (bukan sheet detail).
  static const jinyeCircleCommentSubmit = 'jinye_circle_comment_submit';

  /// Tap penonton di sheet "Yang melihat" -> buka profil publik.
  static const jinyeViewerProfileOpen = 'jinye_viewer_profile_open';
  static const jinyeMute = 'jinye_mute';
  static const jinyeUnmute = 'jinye_unmute';

  static const discussionView = 'discussion_view';
  static const discussionRepliesOpen = 'discussion_replies_open';
  static const discussionCreateOpen = 'discussion_create_open';
  static const discussionCreateSubmit = 'discussion_create_submit';

  static const userProfileOpen = 'user_profile_open';

  /// #601: preview foto profil (avatar).
  static const profilePhotoPreview = 'profile_photo_preview';

  /// #601: preview cover profil / identitas.
  static const profileCoverPreview = 'profile_cover_preview';

  /// #601: preview CoverHero daftar.
  static const coverHeroPreview = 'cover_hero_preview';

  /// #562: chip filter aktivitas profil publik (`filter`: all|bekesah|kamus|explore).
  static const profileActivityFilterTap = 'profile_activity_filter_tap';

  /// #562: sub-chip eksplorasi profil (`subtype`: wire explore_type).
  static const profileExploreSubtypeTap = 'profile_explore_subtype_tap';
  static const userFollow = 'user_follow';
  static const userUnfollow = 'user_unfollow';

  /// Ubah saklar notifikasi Bekesah saat sedang mengikuti.
  static const userFollowNotifyToggle = 'user_follow_notify_toggle';
  static const hotTopicsOpen = 'hot_topics_open';
  static const announcementOpen = 'announcement_open';

  /// `source`: baleho | weekly.
  static const leaderboardView = 'leaderboard_view';
  static const balehoOpen = 'baleho_open';
  static const balehoCommunityInfoOpen = 'baleho_community_info_open';

  static const chatOpen = 'chat_open';
  static const chatSend = 'chat_send';
  static const chatReact = 'chat_react';
  static const chatUnreact = 'chat_unreact';
  static const chatSearchSubmit = 'chat_search_submit';
  static const chatSearchHitOpen = 'chat_search_hit_open';
}

/// Abstraksi Firebase Analytics. Page/notifier memanggil ini, bukan
/// `FirebaseAnalytics` langsung.
class AnalyticsService {
  AnalyticsService._({FirebaseAnalytics? analytics}) : _injected = analytics;

  static AnalyticsService? _instance;

  static AnalyticsService get instance => _instance ??= AnalyticsService._();

  /// Untuk tes: inject mock / reset singleton.
  @visibleForTesting
  static void debugReset([AnalyticsService? service]) {
    _instance = service;
  }

  /// Injected (tes) atau di-resolve lazy saat [init] - jangan sentuh
  /// `FirebaseAnalytics.instance` di konstruktor: widget test tidak
  /// menginisialisasi Firebase, sementara router/logout/contribute
  /// sudah memanggil [instance] sebelum `main()` sempat `init()`.
  final FirebaseAnalytics? _injected;
  FirebaseAnalytics? _resolved;
  bool _ready = false;

  FirebaseAnalytics get _analytics =>
      _injected ?? (_resolved ??= FirebaseAnalytics.instance);

  /// Panggil sekali setelah `Firebase.initializeApp()`.
  Future<void> init() async {
    if (_ready) return;
    try {
      await _analytics.setAnalyticsCollectionEnabled(true);
      await _analytics.setUserProperty(
        name: 'app_flavor',
        value: F.appFlavor.name,
      );
      _ready = true;
    } catch (e, st) {
      debugPrint('AnalyticsService.init failed: $e\n$st');
    }
  }

  Future<void> log(String name, {Map<String, Object>? params}) async {
    if (!_ready) return;
    try {
      final cleaned = params == null
          ? null
          : <String, Object>{
              for (final e in params.entries)
                if (e.value.toString().isNotEmpty) e.key: e.value,
            };
      await _analytics.logEvent(name: name, parameters: cleaned);
    } catch (e, st) {
      debugPrint('AnalyticsService.log($name) failed: $e\n$st');
    }
  }

  Future<void> logScreenView(String screenName) async {
    if (!_ready) return;
    try {
      await _analytics.logScreenView(screenName: screenName);
    } catch (e, st) {
      debugPrint('AnalyticsService.logScreenView failed: $e\n$st');
    }
  }

  Future<void> logSearchSubmit({
    required int queryLen,
    required String searchIn,
    required String qMatch,
    required bool hasResults,
  }) => log(
    AnalyticsEvents.searchSubmit,
    params: {
      'query_len': queryLen,
      'search_in': searchIn,
      'q_match': qMatch,
      'has_results': hasResults ? 1 : 0,
    },
  );

  Future<void> logDictFilterApply({
    required int categoryCount,
    required bool hasAudio,
    required bool hasImage,
    required bool hasExample,
    required bool hasPronunciation,
  }) => log(
    AnalyticsEvents.dictFilterApply,
    params: {
      'category_count': categoryCount,
      'has_audio': hasAudio ? 1 : 0,
      'has_image': hasImage ? 1 : 0,
      'has_example': hasExample ? 1 : 0,
      'has_pronunciation': hasPronunciation ? 1 : 0,
    },
  );

  Future<void> logWordOpen({required String wordId, required String source}) =>
      log(
        AnalyticsEvents.wordOpen,
        params: {'word_id': wordId, 'source': source},
      );

  /// Verifikator menyetujui dari badge makna di detail lemma (#478).
  /// [via]: `contribution` (approve antrean) atau `verify_meaning` (POST verify).
  Future<void> logWordVerifyFromDetail({
    required String wordId,
    required String meaningId,
    required String via,
  }) => log(
    AnalyticsEvents.wordVerifyFromDetail,
    params: {'word_id': wordId, 'meaning_id': meaningId, 'via': via},
  );

  Future<void> logContributeSubmit({required bool guest}) =>
      log(AnalyticsEvents.contributeSubmit, params: {'guest': guest ? 1 : 0});

  Future<void> logContributeSuccess({required bool guest, String? wordId}) =>
      log(
        AnalyticsEvents.contributeSuccess,
        params: {'guest': guest ? 1 : 0, 'word_id': ?wordId},
      );

  Future<void> logContributeFail({required bool guest, String? errorCode}) =>
      log(
        AnalyticsEvents.contributeFail,
        params: {'guest': guest ? 1 : 0, 'error_code': ?errorCode},
      );

  Future<void> logFypItemTap({required String reason, required String kind}) =>
      log(AnalyticsEvents.fypItemTap, params: {'reason': reason, 'kind': kind});

  Future<void> logExploreCategoryTap({
    required String categoryId,
    required bool comingSoon,
  }) => log(
    AnalyticsEvents.exploreCategoryTap,
    params: {'category_id': categoryId, 'coming_soon': comingSoon ? 1 : 0},
  );

  Future<void> logWilayahKecDetailOpen({required String slug}) =>
      log(AnalyticsEvents.wilayahKecDetailOpen, params: {'slug': slug});

  Future<void> logWilayahDesaDetailOpen({required String slug}) =>
      log(AnalyticsEvents.wilayahDesaDetailOpen, params: {'slug': slug});

  Future<void> logWilayahDesaSelect({required String desaId}) =>
      log(AnalyticsEvents.wilayahDesaSelect, params: {'desa_id': desaId});

  Future<void> logWilayahDesaDeselect({
    required String desaId,
    required String source,
  }) => log(
    AnalyticsEvents.wilayahDesaDeselect,
    params: {'desa_id': desaId, 'source': source},
  );

  Future<void> logWilayahKecSelect({required String kecId}) =>
      log(AnalyticsEvents.wilayahKecSelect, params: {'kec_id': kecId});

  Future<void> logWilayahSheetTab({required String tab}) =>
      log(AnalyticsEvents.wilayahSheetTab, params: {'tab': tab});

  Future<void> logWilayahBordersToggle({required bool show}) =>
      log(AnalyticsEvents.wilayahBordersToggle, params: {'show': show ? 1 : 0});

  Future<void> logWilayahWisataToggle({required bool show}) =>
      log(AnalyticsEvents.wilayahWisataToggle, params: {'show': show ? 1 : 0});

  Future<void> logWilayahUsahaToggle({required bool show}) =>
      log(AnalyticsEvents.wilayahUsahaToggle, params: {'show': show ? 1 : 0});

  Future<void> logWilayahVillageTabOpen({
    required String kecSlug,
    required int count,
  }) => log(
    AnalyticsEvents.wilayahVillageTabOpen,
    params: {'kec_slug': kecSlug, 'count': count},
  );

  Future<void> logWilayahVillageItemTap({
    required String kecSlug,
    required String desaCode,
  }) => log(
    AnalyticsEvents.wilayahVillageItemTap,
    params: {'kec_slug': kecSlug, 'desa_code': desaCode},
  );

  Future<void> logExploreStatistikHubOpen() =>
      log(AnalyticsEvents.exploreStatistikHubOpen);

  Future<void> logExploreStatistikScopeSelect({required String geoScope}) =>
      log(
        AnalyticsEvents.exploreStatistikScopeSelect,
        params: {'geo_scope': geoScope},
      );

  Future<void> logExploreStatistikCategoryTap({required String categorySlug}) =>
      log(
        AnalyticsEvents.exploreStatistikCategoryTap,
        params: {'category_slug': categorySlug},
      );

  Future<void> logExploreStatistikOriginTap({required String slug}) =>
      log(AnalyticsEvents.exploreStatistikOriginTap, params: {'slug': slug});

  Future<void> logExploreStatistikTableSearch({
    required String slug,
    required int resultCount,
    required int queryLength,
  }) => log(
    AnalyticsEvents.exploreStatistikTableSearch,
    params: {
      'slug': slug,
      'result_count': resultCount,
      'query_length': queryLength,
    },
  );

  Future<void> logExploreStatistikFilterApply({
    required String slug,
    required String field,
    required int valueLength,
  }) => log(
    AnalyticsEvents.exploreStatistikFilterApply,
    params: {'slug': slug, 'field': field, 'value_length': valueLength},
  );

  Future<void> logExploreStatistikTableLayout({
    required String slug,
    required String layout,
  }) => log(
    AnalyticsEvents.exploreStatistikTableLayout,
    params: {'slug': slug, 'layout': layout},
  );

  Future<void> logExploreStatistikTableRowOpen({required String slug}) =>
      log(AnalyticsEvents.exploreStatistikTableRowOpen, params: {'slug': slug});

  Future<void> logWilayahStatisticTabOpen({
    required String kecSlug,
    required int count,
  }) => log(
    AnalyticsEvents.wilayahStatisticTabOpen,
    params: {'kec_slug': kecSlug, 'count': count},
  );

  Future<void> logWilayahStatisticSearch({
    required String kecSlug,
    required int resultCount,
    required int queryLength,
  }) => log(
    AnalyticsEvents.wilayahStatisticSearch,
    params: {
      'kec_slug': kecSlug,
      'result_count': resultCount,
      'query_length': queryLength,
    },
  );

  Future<void> logWilayahStatisticItemTap({
    required String slug,
    required String kecSlug,
  }) => log(
    AnalyticsEvents.wilayahStatisticItemTap,
    params: {'slug': slug, 'kec_slug': kecSlug},
  );

  Future<void> logWilayahStatisticChartShow({
    required String slug,
    required String kecSlug,
  }) => log(
    AnalyticsEvents.wilayahStatisticChartShow,
    params: {'slug': slug, 'kec_slug': kecSlug},
  );

  Future<void> logWilayahStatisticChartView({
    required String slug,
    required String kecSlug,
    required String view,
  }) => log(
    AnalyticsEvents.wilayahStatisticChartView,
    params: {'slug': slug, 'kec_slug': kecSlug, 'view': view},
  );

  Future<void> logWilayahStatisticProviderTap({
    required String slug,
    required String provider,
  }) => log(
    AnalyticsEvents.wilayahStatisticProviderTap,
    params: {'slug': slug, 'provider': provider},
  );

  Future<void> logWilayahStatisticCompareOpen({
    required String slug,
    required String kecSlug,
  }) => log(
    AnalyticsEvents.wilayahStatisticCompareOpen,
    params: {'slug': slug, 'kec_slug': kecSlug},
  );

  Future<void> logWilayahStatisticCompareSelect({
    required String slug,
    required String kecSlug,
    required int compareCount,
    required String compareKecSlugs,
  }) => log(
    AnalyticsEvents.wilayahStatisticCompareSelect,
    params: {
      'slug': slug,
      'kec_slug': kecSlug,
      'compare_count': compareCount,
      'compare_kec_slugs': compareKecSlugs,
    },
  );

  Future<void> logWilayahWikipediaOpen({
    required String slug,
    required bool isKecamatan,
  }) => log(
    AnalyticsEvents.wilayahWikipediaOpen,
    params: {'slug': slug, 'region_type': isKecamatan ? 'kecamatan' : 'desa'},
  );

  Future<void> logMapOpen({required String entry, required String mode}) =>
      log(AnalyticsEvents.mapOpen, params: {'entry': entry, 'mode': mode});

  Future<void> logMapFallback({required String reason}) =>
      log(AnalyticsEvents.mapFallbackShown, params: {'reason': reason});

  Future<void> logMapBasemapChange({
    required String basemap,
    required String entry,
  }) => log(
    AnalyticsEvents.mapBasemapChange,
    params: {'basemap': basemap, 'entry': entry},
  );

  Future<void> logStreetviewDrop({
    required String entry,
    required bool snapped,
    int? snapDistanceM,
  }) => log(
    AnalyticsEvents.streetviewDrop,
    params: {
      'entry': entry,
      'snapped': snapped ? 1 : 0,
      'snap_distance_m': ?snapDistanceM,
    },
  );

  Future<void> logStreetviewOpen({
    required String entry,
    required bool snapped,
    required int snapDistanceM,
    required String target,
  }) => log(
    AnalyticsEvents.streetviewOpen,
    params: {
      'entry': entry,
      'snapped': snapped ? 1 : 0,
      'snap_distance_m': snapDistanceM,
      'target': target,
    },
  );

  Future<void> logStreetviewPropose({
    required String entry,
    required String kind,
  }) => log(
    AnalyticsEvents.streetviewPropose,
    params: {'entry': entry, 'kind': kind},
  );

  Future<void> logVoteCast({
    required String targetType,
    required int direction,
  }) => log(
    AnalyticsEvents.voteCast,
    params: {'target_type': targetType, 'direction': direction},
  );

  Future<void> logBackToTop() => log(AnalyticsEvents.backToTop);

  Future<void> logPhotoLoveToggle(bool loved) => log(
    AnalyticsEvents.photoLoveToggle,
    params: {'action': loved ? 'add' : 'remove'},
  );

  Future<void> logBookmarkToggle({
    required String wordId,
    required String action,
  }) => log(
    AnalyticsEvents.bookmarkToggle,
    params: {'word_id': wordId, 'action': action},
  );

  Future<void> logAuthSuccess({
    required String event,
    required String method,
  }) => log(event, params: {'method': method});

  /// ID internal akun (bukan email). Kosongkan saat logout.
  Future<void> setAnalyticsUserId(String? userId) async {
    if (!_ready) return;
    try {
      final id = userId?.trim();
      await _analytics.setUserId(id: id != null && id.isNotEmpty ? id : null);
    } catch (e, st) {
      debugPrint('AnalyticsService.setAnalyticsUserId failed: $e\n$st');
    }
  }

  /// Pin peta / kartu detail Place dibuka. `entry`: list | map | pin.
  Future<void> logPoiOpen({
    required String slug,
    required String category,
    required String entry,
  }) => log(
    AnalyticsEvents.poiOpen,
    params: {'slug': slug, 'category': category, 'entry': entry},
  );

  /// Detail cuisine dibuka dari kartu daftar. Param identitas: slug.
  Future<void> logCuisineOpen({required String slug}) =>
      log(AnalyticsEvents.cuisineOpen, params: {'slug': slug});

  Future<void> logUsahaOpen({required String slug}) =>
      log(AnalyticsEvents.usahaOpen, params: {'slug': slug});

  Future<void> logEventOpen({required String slug}) =>
      log(AnalyticsEvents.eventOpen, params: {'slug': slug});

  Future<void> logPantunOpen({required String pantunId}) =>
      log(AnalyticsEvents.pantunOpen, params: {'pantun_id': pantunId});

  Future<void> logKaryaAccessTap({
    required String slug,
    required String karyaKind,
    required String accessKind,
  }) => log(
    AnalyticsEvents.karyaAccessTap,
    params: {'slug': slug, 'karya_kind': karyaKind, 'access_kind': accessKind},
  );

  Future<void> logUsulanWisataOpen() => log(AnalyticsEvents.usulanWisataOpen);

  Future<void> logUsulanUsahaOpen() => log(AnalyticsEvents.usulanUsahaOpen);

  Future<void> logUsulanKulinerOpen() => log(AnalyticsEvents.usulanKulinerOpen);

  Future<void> logUsulanAcaraOpen() => log(AnalyticsEvents.usulanAcaraOpen);

  /// `mode`: create | edit | photo.
  Future<void> logWisataContributeOpen({required String mode}) =>
      log(AnalyticsEvents.wisataContributeOpen, params: {'mode': mode});

  Future<void> logUsahaContributeOpen() =>
      log(AnalyticsEvents.usahaContributeOpen);

  /// `mode`: cuisine | place | link.
  Future<void> logKulinerContributeOpen({required String mode}) =>
      log(AnalyticsEvents.kulinerContributeOpen, params: {'mode': mode});

  Future<void> logAcaraContributeOpen() =>
      log(AnalyticsEvents.acaraContributeOpen);

  Future<void> logPantunComposeOpen({required bool isReply}) => log(
    AnalyticsEvents.pantunComposeOpen,
    params: {'is_reply': isReply ? 1 : 0},
  );

  /// `mode`: create | edit | photo.
  Future<void> logWisataContributeSubmit({required String mode}) =>
      log(AnalyticsEvents.wisataContributeSubmit, params: {'mode': mode});

  Future<void> logUsahaContributeSubmit() =>
      log(AnalyticsEvents.usahaContributeSubmit);

  /// `mode`: cuisine | place | link.
  Future<void> logKulinerContributeSubmit({required String mode}) =>
      log(AnalyticsEvents.kulinerContributeSubmit, params: {'mode': mode});

  Future<void> logAcaraContributeSubmit() =>
      log(AnalyticsEvents.acaraContributeSubmit);

  Future<void> logPantunSubmit({required bool isReply}) =>
      log(AnalyticsEvents.pantunSubmit, params: {'is_reply': isReply ? 1 : 0});

  Future<void> logUsahaClaimsOpen() => log(AnalyticsEvents.usahaClaimsOpen);

  Future<void> logUsahaClaimSubmit({required String slug}) =>
      log(AnalyticsEvents.usahaClaimSubmit, params: {'slug': slug});

  Future<void> logUsahaSayaOpen() => log(AnalyticsEvents.usahaSayaOpen);

  Future<void> logUsahaReportSubmit({required String slug}) =>
      log(AnalyticsEvents.usahaReportSubmit, params: {'slug': slug});

  Future<void> logPlacePhotosOpen({required String slug}) =>
      log(AnalyticsEvents.placePhotosOpen, params: {'slug': slug});

  /// `target_type`: pantun | pantun_reply.
  Future<void> logPantunReportSubmit({required String targetType}) => log(
    AnalyticsEvents.pantunReportSubmit,
    params: {'target_type': targetType},
  );

  Future<void> logContentReportSubmit({
    required String targetType,
    required bool hasEvidence,
  }) => log(
    AnalyticsEvents.contentReportSubmit,
    params: {'target_type': targetType, 'has_evidence': hasEvidence ? 1 : 0},
  );

  Future<void> logVoiceJoin({required String room}) =>
      log(AnalyticsEvents.voiceJoin, params: {'room': room});

  Future<void> logVoiceLeave({required String room}) =>
      log(AnalyticsEvents.voiceLeave, params: {'room': room});

  Future<void> logVoiceDisconnect({required String room}) =>
      log(AnalyticsEvents.voiceDisconnect, params: {'room': room});

  Future<void> logVoiceJoinFail({String? errorCode}) => log(
    AnalyticsEvents.voiceJoinFail,
    params: {
      if (errorCode != null && errorCode.isNotEmpty) 'error_code': errorCode,
    },
  );

  Future<void> logVoiceStripExpand() => log(AnalyticsEvents.voiceStripExpand);

  Future<void> logVoiceStripCollapse() =>
      log(AnalyticsEvents.voiceStripCollapse);

  Future<void> logPantunDelete({required bool isReply}) =>
      log(AnalyticsEvents.pantunDelete, params: {'is_reply': isReply ? 1 : 0});

  /// Sub-tab pencapaian dibuka. `tab`: badge | border | pencapaian.
  Future<void> logAchievementsView({required String tab}) =>
      log(AnalyticsEvents.achievementsView, params: {'tab': tab});

  /// Satu lencana dilihat/diketuk. Param identitas: code.
  Future<void> logAchievementBadgeView({required String code}) =>
      log(AnalyticsEvents.achievementBadgeView, params: {'code': code});

  /// Sheet share kartu pencapaian dibuka.
  Future<void> logAchievementShareStart({
    required String code,
    required String rewardType,
  }) => log(
    AnalyticsEvents.shareStart,
    params: {'achievement_code': code, 'reward_type': rewardType},
  );

  /// User memilih tujuan share (bukan dismiss).
  Future<void> logAchievementShareComplete({
    required String code,
    required String rewardType,
  }) => log(
    AnalyticsEvents.shareComplete,
    params: {'achievement_code': code, 'reward_type': rewardType},
  );

  Future<void> logSearchMissListOpen({required String from}) =>
      log(AnalyticsEvents.searchMissListOpen, params: {'from': from});

  Future<void> logTuturAdatOpen({required String slug}) =>
      log(AnalyticsEvents.tuturAdatOpen, params: {'slug': slug});

  Future<void> logHashtagOpen({required String tag}) =>
      log(AnalyticsEvents.hashtagOpen, params: {'tag': tag});

  Future<void> logSearchHubOpen() => log(AnalyticsEvents.searchHubOpen);

  Future<void> logHashtagTrendingTap({required String tag}) =>
      log(AnalyticsEvents.hashtagTrendingTap, params: {'tag': tag});

  Future<void> logSearchHubResultTap({
    required String kind,
    String? id,
    String? tag,
  }) => log(
    AnalyticsEvents.searchHubResultTap,
    params: {
      'kind': kind,
      if (id != null && id.isNotEmpty) 'id': id,
      if (tag != null && tag.isNotEmpty) 'tag': tag,
    },
  );

  Future<void> logTuturAdatListOpen() => log(AnalyticsEvents.tuturAdatListOpen);

  Future<void> logTuturAdatContributeOpen() =>
      log(AnalyticsEvents.tuturAdatContributeOpen);

  Future<void> logTuturAdatContributeSubmit() =>
      log(AnalyticsEvents.tuturAdatContributeSubmit);

  Future<void> logTuturAdatReportSubmit() =>
      log(AnalyticsEvents.tuturAdatReportSubmit);

  Future<void> logContentRelatedOpen({
    String? fromKind,
    required String toKind,
    required String toId,
    String? toSlug,
  }) => log(
    AnalyticsEvents.contentRelatedOpen,
    params: {
      if (fromKind != null && fromKind.isNotEmpty) 'from_kind': fromKind,
      'to_kind': toKind,
      'to_id': toId,
      if (toSlug != null && toSlug.isNotEmpty) 'to_slug': toSlug,
    },
  );

  Future<void> logEncyclopediaOpen({required String slug}) =>
      log(AnalyticsEvents.encyclopediaOpen, params: {'slug': slug});

  Future<void> logEncyclopediaListOpen() =>
      log(AnalyticsEvents.encyclopediaListOpen);

  Future<void> logEncyclopediaContributeOpen() =>
      log(AnalyticsEvents.encyclopediaContributeOpen);

  Future<void> logEncyclopediaContributeSubmit() =>
      log(AnalyticsEvents.encyclopediaContributeSubmit);

  Future<void> logLayananOpen({required String slug}) =>
      log(AnalyticsEvents.layananOpen, params: {'slug': slug});

  Future<void> logLayananListOpen() => log(AnalyticsEvents.layananListOpen);

  Future<void> logLayananContributeOpen() =>
      log(AnalyticsEvents.layananContributeOpen);

  Future<void> logLayananContributeSubmit() =>
      log(AnalyticsEvents.layananContributeSubmit);

  Future<void> logUsulanLayananOpen() => log(AnalyticsEvents.usulanLayananOpen);

  Future<void> logCommunityOpen({required String slug}) =>
      log(AnalyticsEvents.communityOpen, params: {'slug': slug});

  Future<void> logCommunityListOpen() => log(AnalyticsEvents.communityListOpen);

  Future<void> logCommunityFeaturedOpen({required String kind}) =>
      log(AnalyticsEvents.communityFeaturedOpen, params: {'kind': kind});

  Future<void> logCommunityContributeOpen() =>
      log(AnalyticsEvents.communityContributeOpen);

  Future<void> logCommunityContributeSubmit() =>
      log(AnalyticsEvents.communityContributeSubmit);

  Future<void> logUsulanCommunityOpen() =>
      log(AnalyticsEvents.usulanCommunityOpen);

  Future<void> logBejelujorHubOpen() => log(AnalyticsEvents.bejelujorHubOpen);

  Future<void> logBejelujorTreeOpen({String? treeId}) => log(
    AnalyticsEvents.bejelujorTreeOpen,
    params: {if (treeId != null && treeId.isNotEmpty) 'tree_id': treeId},
  );

  Future<void> logBejelujorInviteAccept() =>
      log(AnalyticsEvents.bejelujorInviteAccept);

  Future<void> logBejelujorInviteUsername({required String treeId}) =>
      log(AnalyticsEvents.bejelujorInviteUsername, params: {'tree_id': treeId});

  Future<void> logBejelujorInvitesOpen() =>
      log(AnalyticsEvents.bejelujorInvitesOpen);

  Future<void> logBejelujorInviteDecline() =>
      log(AnalyticsEvents.bejelujorInviteDecline);

  Future<void> logBejelujorPersonLink({required String treeId}) =>
      log(AnalyticsEvents.bejelujorPersonLink, params: {'tree_id': treeId});

  Future<void> logBejelujorPersonUnlink({required String treeId}) =>
      log(AnalyticsEvents.bejelujorPersonUnlink, params: {'tree_id': treeId});

  Future<void> logBejelujorPersonProfileOpen({required String treeId}) => log(
    AnalyticsEvents.bejelujorPersonProfileOpen,
    params: {'tree_id': treeId},
  );

  Future<void> logBejelujorChildReassignCouple({required String treeId}) => log(
    AnalyticsEvents.bejelujorChildReassignCouple,
    params: {'tree_id': treeId},
  );

  Future<void> logBejelujorSiblingAutoParent({required String treeId}) => log(
    AnalyticsEvents.bejelujorSiblingAutoParent,
    params: {'tree_id': treeId},
  );

  Future<void> logBejelujorRemoteChangesSeen({required String treeId}) => log(
    AnalyticsEvents.bejelujorRemoteChangesSeen,
    params: {'tree_id': treeId},
  );

  Future<void> logBejelujorRemoteReload({required String treeId}) =>
      log(AnalyticsEvents.bejelujorRemoteReload, params: {'tree_id': treeId});

  Future<void> logBejelujorTreesRehydrate({required int restoredCount}) => log(
    AnalyticsEvents.bejelujorTreesRehydrate,
    params: {'restored_count': restoredCount},
  );

  Future<void> logBejelujorTreeRename({
    required String storageMode,
    required String entry,
  }) => log(
    AnalyticsEvents.bejelujorTreeRename,
    params: {'storage_mode': storageMode, 'entry': entry},
  );

  Future<void> logBejelujorGoOnline({required String entry}) =>
      log(AnalyticsEvents.bejelujorGoOnline, params: {'entry': entry});

  Future<void> logBejelujorGoOffline({required String entry}) =>
      log(AnalyticsEvents.bejelujorGoOffline, params: {'entry': entry});

  Future<void> logBejelujorOwnershipTransfer({
    required String treeId,
    required String entry,
  }) => log(
    AnalyticsEvents.bejelujorOwnershipTransfer,
    params: {'tree_id': treeId, 'entry': entry},
  );

  Future<void> logBejelujorSyncManual({
    required String treeId,
    required String source,
  }) => log(
    AnalyticsEvents.bejelujorSyncManual,
    params: {'tree_id': treeId, 'source': source},
  );

  Future<void> logKaryaOpen({required String slug}) =>
      log(AnalyticsEvents.karyaOpen, params: {'slug': slug});

  Future<void> logKaryaListOpen() => log(AnalyticsEvents.karyaListOpen);

  Future<void> logKaryaContributeOpen({String mode = 'full', String? kind}) =>
      log(
        AnalyticsEvents.karyaContributeOpen,
        params: {
          'mode': mode,
          if (kind != null && kind.isNotEmpty) 'kind': kind,
        },
      );

  Future<void> logKaryaContributeSubmit({
    String mode = 'full',
    String? kind,
    bool? hasAlbum,
  }) => log(
    AnalyticsEvents.karyaContributeSubmit,
    params: {
      'mode': mode,
      if (kind != null && kind.isNotEmpty) 'kind': kind,
      'has_album': ?(hasAlbum == null ? null : (hasAlbum ? 1 : 0)),
    },
  );

  /// Pilih album di form usul musik. [source]: `existing` | `new`.
  Future<void> logKaryaAlbumPick({required String source}) =>
      log(AnalyticsEvents.karyaAlbumPick, params: {'source': source});

  Future<void> logKaryaCoverCtaTap({required String slug}) =>
      log(AnalyticsEvents.karyaCoverCtaTap, params: {'slug': slug});

  Future<void> logUsulanKaryaOpen() => log(AnalyticsEvents.usulanKaryaOpen);

  Future<void> logPantunFeedOpen() => log(AnalyticsEvents.pantunFeedOpen);

  Future<void> logPermainanListOpen() => log(AnalyticsEvents.permainanListOpen);

  Future<void> logBejanjangLokOpen({required String city}) =>
      log(AnalyticsEvents.bejanjangLokOpen, params: {'city': city});

  Future<void> logBejanjangLokOnline({required String city}) =>
      log(AnalyticsEvents.bejanjangLokOnline, params: {'city': city});

  Future<void> logBejanjangLokDownloadStart({required String city}) =>
      log(AnalyticsEvents.bejanjangLokDownloadStart, params: {'city': city});

  Future<void> logBejanjangLokDownloadDone({required String city}) =>
      log(AnalyticsEvents.bejanjangLokDownloadDone, params: {'city': city});

  Future<void> logBejanjangLokDownloadFail({
    required String city,
    required String reason,
  }) => log(
    AnalyticsEvents.bejanjangLokDownloadFail,
    params: {'city': city, 'reason': reason},
  );

  Future<void> logGameSoundToggle({
    required String game,
    required bool enabled,
  }) => log(
    AnalyticsEvents.gameSoundToggle,
    params: {'game': game, 'enabled': enabled ? 1 : 0},
  );

  Future<void> logMerangkaiOpen({required String mode}) =>
      log(AnalyticsEvents.merangkaiOpen, params: {'mode': mode});

  Future<void> logMerangkaiWordFound({required int length}) =>
      log(AnalyticsEvents.merangkaiWordFound, params: {'length': length});

  Future<void> logMerangkaiChallengeWin() =>
      log(AnalyticsEvents.merangkaiChallengeWin);

  Future<void> logMerangkaiChallengeLose() =>
      log(AnalyticsEvents.merangkaiChallengeLose);

  Future<void> logMerangkaiHowtoOpen() =>
      log(AnalyticsEvents.merangkaiHowtoOpen);

  Future<void> logMerangkaiNotInDict({required int length}) =>
      log(AnalyticsEvents.merangkaiNotInDict, params: {'length': length});

  Future<void> logMerangkaiDailyOpen() =>
      log(AnalyticsEvents.merangkaiDailyOpen);

  Future<void> logMerangkaiDailyLeaderboardOpen({String? date}) => log(
    AnalyticsEvents.merangkaiDailyLeaderboardOpen,
    params: {
      ...?(date != null ? {'date': date} : null),
    },
  );

  Future<void> logPlaceListOpen() => log(AnalyticsEvents.placeListOpen);

  Future<void> logCuisineListOpen() => log(AnalyticsEvents.cuisineListOpen);

  Future<void> logPinsOpen() => log(AnalyticsEvents.pinsOpen);

  Future<void> logJinyeOpen({required String jinyeId}) =>
      log(AnalyticsEvents.jinyeOpen, params: {'jinye_id': jinyeId});

  Future<void> logBekesahOpen({String? bekesahId}) =>
      log(AnalyticsEvents.bekesahOpen, params: {'bekesah_id': ?bekesahId});

  Future<void> logBekesahComposeOpen() =>
      log(AnalyticsEvents.bekesahComposeOpen);

  /// [success] 1 setelah API OK, 0 kalau kirim gagal. Tanpa isi teks.
  Future<void> logBekesahCreateSubmit({
    required bool success,
    bool? hasLocation,
  }) => log(
    AnalyticsEvents.bekesahCreateSubmit,
    params: {
      'success': success ? 1 : 0,
      'has_location': ?(hasLocation == null ? null : (hasLocation ? 1 : 0)),
    },
  );

  Future<void> logBekesahCommentSubmit({required String bekesahId}) => log(
    AnalyticsEvents.bekesahCommentSubmit,
    params: {'bekesah_id': bekesahId},
  );

  /// Sukses PUT. [target] `post` atau `comment`. Bukan unreact.
  Future<void> logBekesahReact({
    required String bekesahId,
    required String kind,
    required String target,
  }) => log(
    AnalyticsEvents.bekesahReact,
    params: {'bekesah_id': bekesahId, 'kind': kind, 'target': target},
  );

  Future<void> logBekesahRepost({required String bekesahId}) =>
      log(AnalyticsEvents.bekesahRepost, params: {'bekesah_id': bekesahId});

  Future<void> logWelcomeOpen({required String username}) =>
      log(AnalyticsEvents.welcomeOpen, params: {'username': username});

  Future<void> logWelcomeCommentSubmit({required String username}) =>
      log(AnalyticsEvents.welcomeCommentSubmit, params: {'username': username});

  Future<void> logJinyeCreateOpen() => log(AnalyticsEvents.jinyeCreateOpen);

  Future<void> logJinyeCreateSubmit() => log(AnalyticsEvents.jinyeCreateSubmit);

  Future<void> logJinyeAskSubmit({required String jinyeId}) =>
      log(AnalyticsEvents.jinyeAskSubmit, params: {'jinye_id': jinyeId});

  Future<void> logJinyeAskAnswerSubmit({
    required String jinyeId,
    required bool verified,
  }) => log(
    AnalyticsEvents.jinyeAskAnswerSubmit,
    params: {'jinye_id': jinyeId, 'verified': verified ? 1 : 0},
  );

  Future<void> logJinyeAskAnswerPromote({
    required String jinyeId,
    required bool edited,
  }) => log(
    AnalyticsEvents.jinyeAskAnswerPromote,
    params: {'jinye_id': jinyeId, 'edited': edited ? 1 : 0},
  );

  Future<void> logJinyeAskSendIntent({
    required String jinyeId,
    required String kind,
    required String surface,
  }) => log(
    AnalyticsEvents.jinyeAskSendIntent,
    params: {'jinye_id': jinyeId, 'kind': kind, 'surface': surface},
  );

  Future<void> logJinyeCreatePhotoAdd({required int count}) =>
      log(AnalyticsEvents.jinyeCreatePhotoAdd, params: {'count': count});

  Future<void> logJinyeComposeAddTextTap() =>
      log(AnalyticsEvents.jinyeComposeAddTextTap);

  Future<void> logJinyeComposeMentionInsert() =>
      log(AnalyticsEvents.jinyeComposeMentionInsert);

  Future<void> logJinyeReact({required String jinyeId, required String kind}) =>
      log(
        AnalyticsEvents.jinyeReact,
        params: {'jinye_id': jinyeId, 'kind': kind},
      );

  Future<void> logPantunReact({
    required String pantunId,
    required String kind,
  }) => log(
    AnalyticsEvents.pantunReact,
    params: {'pantun_id': pantunId, 'kind': kind},
  );

  Future<void> logCommentReact({
    required String targetType,
    required String kind,
  }) => log(
    AnalyticsEvents.commentReact,
    params: {'target_type': targetType, 'kind': kind},
  );

  Future<void> logCommentUnreact({required String targetType}) =>
      log(AnalyticsEvents.commentUnreact, params: {'target_type': targetType});

  Future<void> logJinyeCircleCommentSubmit({required String jinyeId}) => log(
    AnalyticsEvents.jinyeCircleCommentSubmit,
    params: {'jinye_id': jinyeId},
  );

  Future<void> logJinyeViewerProfileOpen({required String jinyeId}) => log(
    AnalyticsEvents.jinyeViewerProfileOpen,
    params: {'jinye_id': jinyeId},
  );

  Future<void> logJinyeMute({required String userId}) =>
      log(AnalyticsEvents.jinyeMute, params: {'user_id': userId});

  Future<void> logJinyeUnmute({required String userId}) =>
      log(AnalyticsEvents.jinyeUnmute, params: {'user_id': userId});

  Future<void> logDiscussionView({String? discussionId}) => log(
    AnalyticsEvents.discussionView,
    params: {
      if (discussionId != null && discussionId.isNotEmpty)
        'discussion_id': discussionId,
    },
  );

  Future<void> logDiscussionRepliesOpen({required String discussionId}) => log(
    AnalyticsEvents.discussionRepliesOpen,
    params: {'discussion_id': discussionId},
  );

  Future<void> logDiscussionCreateOpen() =>
      log(AnalyticsEvents.discussionCreateOpen);

  Future<void> logDiscussionCreateSubmit() =>
      log(AnalyticsEvents.discussionCreateSubmit);

  Future<void> logUserProfileOpen({required String username}) =>
      log(AnalyticsEvents.userProfileOpen, params: {'username': username});

  Future<void> logProfilePhotoPreview() =>
      log(AnalyticsEvents.profilePhotoPreview);

  Future<void> logProfileCoverPreview() =>
      log(AnalyticsEvents.profileCoverPreview);

  Future<void> logCoverHeroPreview() => log(AnalyticsEvents.coverHeroPreview);

  Future<void> logProfileActivityFilterTap({required String filter}) =>
      log(AnalyticsEvents.profileActivityFilterTap, params: {'filter': filter});

  Future<void> logProfileExploreSubtypeTap({required String subtype}) => log(
    AnalyticsEvents.profileExploreSubtypeTap,
    params: {'subtype': subtype},
  );

  Future<void> logUserFollow({required String username}) =>
      log(AnalyticsEvents.userFollow, params: {'username': username});

  Future<void> logUserUnfollow({required String username}) =>
      log(AnalyticsEvents.userUnfollow, params: {'username': username});

  Future<void> logUserFollowNotifyToggle({
    required String username,
    required bool enabled,
  }) => log(
    AnalyticsEvents.userFollowNotifyToggle,
    params: {'username': username, 'enabled': enabled ? 1 : 0},
  );

  Future<void> logHotTopicsOpen() => log(AnalyticsEvents.hotTopicsOpen);

  Future<void> logAnnouncementOpen({required String announcementId}) => log(
    AnalyticsEvents.announcementOpen,
    params: {'announcement_id': announcementId},
  );

  Future<void> logLeaderboardView({required String source}) =>
      log(AnalyticsEvents.leaderboardView, params: {'source': source});

  Future<void> logBalehoOpen() => log(AnalyticsEvents.balehoOpen);

  Future<void> logBalehoCommunityInfoOpen() =>
      log(AnalyticsEvents.balehoCommunityInfoOpen);

  Future<void> logChatOpen() => log(AnalyticsEvents.chatOpen);

  Future<void> logChatSend() => log(AnalyticsEvents.chatSend);

  Future<void> logChatReact({
    required String messageId,
    required String kind,
  }) => log(
    AnalyticsEvents.chatReact,
    params: {'message_id': messageId, 'kind': kind},
  );

  Future<void> logChatUnreact() => log(AnalyticsEvents.chatUnreact);

  Future<void> logChatSearchSubmit({required int qLen}) =>
      log(AnalyticsEvents.chatSearchSubmit, params: {'q_len': qLen});

  Future<void> logChatSearchHitOpen() => log(AnalyticsEvents.chatSearchHitOpen);
}
