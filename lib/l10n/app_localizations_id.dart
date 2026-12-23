// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get onboardingLanguageTitle => 'Pilih bahasa';

  @override
  String get onboardingLanguageBody =>
      'Pilih bahasa antarmuka aplikasi. Kamu bisa mengubahnya kapan saja di Pengaturan.';

  @override
  String get onboardingContinue => 'Lanjut';

  @override
  String get onboardingWelcomeTitle => 'Selamat datang di SambasKu';

  @override
  String get onboardingWelcomeBody =>
      'Kamus digital Sambas-Indonesia. Temukan arti kata, kenali cara bicara warga Sambas, dan ikut menjaga warisan kata.';

  @override
  String get onboardingFeatureTitle => 'Cari, usulkan, simpan';

  @override
  String get onboardingFeatureBody =>
      'Cari kata dengan cepat, usulkan kata baru atau perbaikan, dan simpan kata favorit biar gampang dibaca ulang.';

  @override
  String get onboardingNotifTitle => 'Aktifkan notifikasi';

  @override
  String get onboardingNotifBody =>
      'Kamu dapat kabar saat usulanmu disetujui. Izinkan notifikasi biar tidak ketinggalan.';

  @override
  String get onboardingAllowNotif => 'Izinkan notifikasi';

  @override
  String get onboardingLater => 'Nanti';

  @override
  String get onboardingSpeakerTitle => 'Kamu penutur Sambas?';

  @override
  String get onboardingSpeakerBody =>
      'Biar sesama pengguna tahu: kamu penutur asli atau sedang belajar bahasa Sambas.';

  @override
  String get onboardingSpeakerNative => 'Penutur asli';

  @override
  String get onboardingSpeakerLearner => 'Sedang belajar';

  @override
  String get onboardingSpeakerPickRequired =>
      'Pilih dulu penutur asli atau sedang belajar.';

  @override
  String get profileSpeakerNative => 'Penutur asli';

  @override
  String get profileSpeakerLearner => 'Sedang belajar';

  @override
  String get profileSpeakerLabel => 'Status bahasa';

  @override
  String get profileSpeakerUnset => 'Belum dipilih';

  @override
  String get settingsTitle => 'Pengaturan';

  @override
  String get settingsGroupLanguage => 'Bahasa';

  @override
  String get settingsLanguageTile => 'Bahasa aplikasi';

  @override
  String get settingsLanguageSubtitle => 'Bahasa antarmuka aplikasi';

  @override
  String get settingsGroupAppearance => 'Tampilan';

  @override
  String get settingsGroupSupport => 'Dukungan';

  @override
  String get settingsReportBug => 'Laporkan Masalah';

  @override
  String get settingsGroupAbout => 'Tentang';

  @override
  String get settingsAboutApp => 'Tentang SambasKu';

  @override
  String get languagePickerTitle => 'Bahasa aplikasi';

  @override
  String get languagePickerNote =>
      'Mengubah bahasa antarmuka. Arah pencarian kamus tidak ikut berubah.';

  @override
  String get navHome => 'Home';

  @override
  String get navExplore => 'Eksplorasi';

  @override
  String get navBaleho => 'Baleho';

  @override
  String get balehoHeaderTitle => 'Baleho SambasKu';

  @override
  String get balehoPromoSlide => 'Promosi';

  @override
  String get balehoInternalSlide => 'Di aplikasi';

  @override
  String get balehoFooterPromoNote => 'Ruang publikasi dan promosi SambasKu';

  @override
  String get balehoSlidePromoCaption => 'Ingin tampil di sini?';

  @override
  String get balehoSlidePromoBody =>
      'Jadikan SambasKu ruang untuk memperkenalkan usaha, produk, acara, dan informasi kamu kepada masyarakat.';

  @override
  String balehoPricingUnitLine(String amount) {
    return 'Tarif: 1x1 / hari / slide = Rp $amount';
  }

  @override
  String get balehoPricingStartFrom => 'Mulai dari';

  @override
  String balehoPricingCurrencyValue(String amount) {
    return 'Rp $amount';
  }

  @override
  String get balehoPricingPerUnit => '/ sel 1x1 / hari / slide';

  @override
  String get balehoPricingPointSize =>
      'Pilih 1 sel atau tarik beberapa sel sesuai kebutuhan kamu';

  @override
  String balehoPricingPointExample(String amount) {
    return 'Contoh: 1x1 selama 7 hari = Rp $amount';
  }

  @override
  String get balehoPricingBadge => 'Tarif transparan';

  @override
  String get balehoPricingEstimateHeading => 'Simulasi 1 sel (1x1)';

  @override
  String balehoPricingDaysShort(int days) {
    return '$days hari';
  }

  @override
  String get balehoPricingPointReach =>
      'Pesanan akan ditayangkan setelah proses verifikasi dan pembayaran selesai.';

  @override
  String balehoQuoteEstimate(String amount, int cells, int days, int slides) {
    return 'Estimasi: Rp $amount ($cells sel × $days hari × $slides slide)';
  }

  @override
  String get balehoQuoteEstimateLoading => 'Menghitung estimasi…';

  @override
  String get balehoQuoteSectionTitle => 'Estimasi biaya';

  @override
  String get balehoQuoteUnitLabel => 'Tarif dasar';

  @override
  String balehoQuoteUnitValue(String amount) {
    return 'Rp $amount / sel / hari / slide';
  }

  @override
  String get balehoQuoteSizeLabel => 'Ukuran';

  @override
  String balehoQuoteSizeValue(String size, int cells) {
    return '$size ($cells sel)';
  }

  @override
  String get balehoQuoteDaysRowLabel => 'Durasi';

  @override
  String balehoQuoteDaysRowValue(int days) {
    return '$days hari';
  }

  @override
  String get balehoQuoteSlidesLabel => 'Slide';

  @override
  String balehoQuoteSlidesValue(int slides) {
    return '$slides slide';
  }

  @override
  String get balehoQuoteTotalLabel => 'Total estimasi';

  @override
  String balehoQuoteTotalValue(String amount) {
    return 'Rp $amount';
  }

  @override
  String get balehoQuoteFormulaHint =>
      'Biaya dihitung dari ukuran sel, durasi, dan jumlah slide';

  @override
  String balehoQuoteFooterTotal(String amount) {
    return 'Estimasi Rp $amount';
  }

  @override
  String balehoQuoteFooterBreakdown(int cells, int days, int slides) {
    return '$cells sel × $days hari × $slides slide';
  }

  @override
  String get balehoSlidePromoInfoSemantics => 'Info ingin tampil di sini';

  @override
  String get balehoSlideInternalCaption => 'Ruang komunitas';

  @override
  String get balehoSlideInternalBody =>
      'Ini ruang pengumuman komunitas di SambasKu. Isinya pintasan dan info untuk warga, disusun komunitas atau admin.';

  @override
  String get balehoSlideInternalInfoSemantics => 'Info ruang komunitas';

  @override
  String get balehoWeeklyLeaderboardTitle => 'Peringkat Mingguan';

  @override
  String get balehoWeeklyLeaderboardHeroSemantics =>
      'Ilustrasi warga di podium peringkat mingguan';

  @override
  String get balehoWeeklyLeaderboardCta =>
      'Siapa kontributor teratas minggu ini?';

  @override
  String get balehoWeeklyLeaderboardComingSoonBody =>
      'Fitur ini sedang disiapkan. Nanti kamu bisa lihat peringkat kontributor minggu ini di sini.';

  @override
  String get balehoKosakataTotal => 'Total kata';

  @override
  String get balehoKosakataVerified => 'Diverifikasi';

  @override
  String get balehoKosakataQueue => 'Antrian';

  @override
  String get balehoKosakataRejected => 'Ditolak';

  @override
  String get balehoKosakataTotalShort => 'Kata';

  @override
  String get balehoKosakataVerifiedShort => 'Verif';

  @override
  String get balehoKosakataQueueShort => 'Antri';

  @override
  String get balehoKosakataRejectedShort => 'Tolak';

  @override
  String get balehoKosakataStatsTitle => 'Kosakata';

  @override
  String get balehoLeaderboardTabCurrent => 'Minggu ini';

  @override
  String get balehoLeaderboardTabHistory => 'Riwayat';

  @override
  String get balehoLeaderboardPickWeek => 'Pilih minggu';

  @override
  String balehoLeaderboardWeekLabel(String weekId) {
    return 'Minggu $weekId';
  }

  @override
  String balehoLeaderboardResetsAt(String datetime) {
    return 'Reset $datetime';
  }

  @override
  String get balehoLeaderboardResetsSoon => 'Reset sebentar lagi';

  @override
  String balehoLeaderboardResetsInDaysHours(int days, int hours) {
    return 'Reset dalam $days hari $hours jam';
  }

  @override
  String balehoLeaderboardResetsInHoursMinutes(int hours, int minutes) {
    return 'Reset dalam $hours jam $minutes menit';
  }

  @override
  String balehoLeaderboardResetsInMinutes(int minutes) {
    return 'Reset dalam $minutes menit';
  }

  @override
  String balehoLeaderboardRank(int rank) {
    return '$rank';
  }

  @override
  String balehoLeaderboardScoreCombined(String score) {
    return '$score poin';
  }

  @override
  String balehoLeaderboardScoreBreakdown(
    String submitted,
    String approved,
    String verif,
  ) {
    return '+$submitted usul · +$approved acc · +$verif verif';
  }

  @override
  String get balehoLeaderboardEmpty => 'Belum ada peringkat minggu ini.';

  @override
  String get balehoLeaderboardLastWeekTitle => 'Peringkat minggu lalu';

  @override
  String get balehoLeaderboardLastWeekHint =>
      'Minggu ini masih jalan. Di bawah ini peringkat minggu sebelumnya.';

  @override
  String get balehoLeaderboardOpenWeek => 'Buka detail minggu';

  @override
  String get balehoLeaderboardHistoryEmpty =>
      'Data peringkat minggu ini belum tersimpan.';

  @override
  String get balehoLeaderboardLoadFailed => 'Gagal memuat peringkat.';

  @override
  String get balehoLeaderboardHistoryNoWeeks =>
      'Minggu ini masih berjalan, jadi riwayatnya masih kosong. Kembali lagi Senin depan ya.';

  @override
  String get balehoLeaderboardScoreLabel => 'Skor';

  @override
  String get balehoLeaderboardPodiumTitle => 'Podium minggu ini';

  @override
  String balehoLeaderboardPodiumPlace(int place) {
    return 'Peringkat $place';
  }

  @override
  String get balehoLeaderboardHistoryWeekHint =>
      'Pilih minggu untuk lihat peringkatnya';

  @override
  String get balehoLeaderboardHistoryLoadMore => 'Lihat minggu sebelumnya';

  @override
  String get balehoPointsGuideTitle => 'Cara dapat poin';

  @override
  String get balehoPointsGuideHeroTitle => 'Bantu kamus, kumpulkan poin';

  @override
  String get balehoPointsGuideHeroBody => 'Empat cara poin masuk tiap minggu.';

  @override
  String get balehoPointsGuideHeroSemantics =>
      'Ilustrasi warga mengumpulkan poin kontribusi';

  @override
  String get balehoPointsGuideEntrySubtitle =>
      'Lihat tabel poin dan aturan biar peringkat adil';

  @override
  String get balehoPointsGuideOpenSemantics => 'Buka cara dapat poin';

  @override
  String get balehoPointsGuideIntro =>
      'Semua kontributor dihitung dengan aturan yang sama. Ini rincian poin yang kamu kumpulkan tiap minggu.';

  @override
  String get balehoPointsGuideTableTitle => 'Tabel poin';

  @override
  String get balehoPointsGuideCreateTitle => 'Usul kata baru';

  @override
  String get balehoPointsGuideCreateWhen => 'Dihitung saat usulan dikirim';

  @override
  String get balehoPointsGuideEditTitle => 'Usul perbaikan kata';

  @override
  String get balehoPointsGuideEditWhen => 'Dihitung saat usulan dikirim';

  @override
  String get balehoPointsGuideApprovedTitle => 'Usulan kamu diterima';

  @override
  String get balehoPointsGuideApprovedWhen =>
      'Bonus saat usulan disetujui atau dikoreksi verifikator';

  @override
  String get balehoPointsGuideVerifyTitle => 'Verifikasi usul kata orang lain';

  @override
  String get balehoPointsGuideVerifyWhen =>
      'Khusus verifikator, dihitung tiap keputusan terima atau tolak';

  @override
  String balehoPointsGuidePoints(int points) {
    return '+$points';
  }

  @override
  String get balehoPointsGuideFairTitle => 'Biar adil';

  @override
  String get balehoPointsGuideRuleRejected =>
      'Usulan yang ditolak tidak dapat poin. Kalau usulan ditolak, poin usulnya ikut dicabut.';

  @override
  String get balehoPointsGuideRuleBonus =>
      'Bonus +2 cuma diberikan kalau usulan disetujui atau dikoreksi.';

  @override
  String get balehoPointsGuideRuleSelfVerify =>
      'Memverifikasi usulan sendiri tidak dapat poin.';

  @override
  String get balehoPointsGuideRuleExcluded =>
      'Akun sistem dan akun yang dikecualikan admin tidak ikut peringkat.';

  @override
  String get balehoPointsGuideRuleReset =>
      'Skor di-reset tiap Senin 00:00 WIB. Minggu yang sudah lewat dibekukan di tab Riwayat.';

  @override
  String get balehoPointsGuideRuleShare =>
      'Peringkat 1-25 bisa membagikan posisinya ke feed.';

  @override
  String get balehoPointsGuideExampleTitle => 'Contoh hitungan';

  @override
  String get balehoLeaderboardShareCta => 'Bagikan posisiku ke feed';

  @override
  String get balehoLeaderboardShareBusy => 'Membagikan...';

  @override
  String balehoLeaderboardShareSuccess(int rank) {
    return 'Posisi #$rank kamu sudah dibagikan ke feed';
  }

  @override
  String get balehoLeaderboardShareNotInTop =>
      'Posisi kamu belum masuk peringkat 1-25 minggu ini. Terus berkontribusi, lalu coba lagi.';

  @override
  String get balehoLeaderboardShareFailed =>
      'Gagal membagikan posisi. Coba lagi sebentar lagi.';

  @override
  String get balehoLeaderboardShareLoginRequired =>
      'Masuk dulu untuk membagikan posisimu ke feed.';

  @override
  String get balehoSlotAvailable => 'Tersedia';

  @override
  String get balehoSlotHeld => 'Dipesan';

  @override
  String get balehoSlotHeldInfoTitle => 'Area sedang dipesan';

  @override
  String get balehoSlotHeldInfoBody =>
      'Area ini sedang dipesan dan sedang dalam pengecekan. Pilih area lain yang masih kosong ya.';

  @override
  String get balehoBoardFullTitle => 'Area Baleho penuh';

  @override
  String get balehoBoardFullBody =>
      'Semua area sudah terisi. Coba lagi nanti jika ada yang kosong ya.';

  @override
  String get balehoPendingBadge => 'Menunggu';

  @override
  String get balehoPlacementSheetTitle => 'Konten Baleho';

  @override
  String get balehoPlacementOpen => 'Buka';

  @override
  String get balehoPlacementPendingHint =>
      'Pesananmu masih menunggu pengecekan. Belum bisa dibuka publik.';

  @override
  String get balehoContinueBook => 'Lanjut pesan';

  @override
  String get balehoCancelSelection => 'Batalkan';

  @override
  String get balehoEnterPickMode => 'Mulai Promosi';

  @override
  String get balehoSelectionHint => 'Ketuk atau seret sel kosong';

  @override
  String get balehoSizePickLabel => 'Ukuran area';

  @override
  String balehoSizeChip(int w, int h) {
    return '${w}x$h';
  }

  @override
  String balehoSelectionSummary(String size, int col, int row) {
    return '$size · kolom $col, baris $row';
  }

  @override
  String get balehoBookConfirmTitle => 'Pesanan Baleho';

  @override
  String balehoBookConfirmSubtitle(
    String size,
    String position,
    String referral,
  ) {
    return 'Ukuran $size di posisi $position. Referral: $referral';
  }

  @override
  String get balehoBookConfirmBody =>
      'Form unggah media dan aksi frame menyusul. Pesanan masuk antrean moderasi dulu ya.';

  @override
  String get balehoBookClose => 'Tutup';

  @override
  String get balehoLoadFailed => 'Gagal memuat papan Baleho';

  @override
  String get balehoBookPageTitle => 'Pesan area';

  @override
  String balehoSlotSummary(String size, int col, int row) {
    return 'Ukuran $size · kolom $col, baris $row';
  }

  @override
  String get balehoReferralLabel => 'Kode teman (opsional)';

  @override
  String get balehoReferralHint => 'Username yang mengajakmu';

  @override
  String get balehoReferralDescription =>
      'Orang yang mengajak kamu memakai SambasKu sebagai media promosi.';

  @override
  String get balehoReferralPickTitle => 'Cari username teman';

  @override
  String get balehoReferralSelectedHint => 'Ketuk untuk ganti';

  @override
  String get balehoReferralClearSemantics => 'Hapus kode teman';

  @override
  String get balehoReferralSearchTitle => 'Cari teman';

  @override
  String get balehoReferralSearchHint => 'Ketik username...';

  @override
  String get balehoReferralSearchPrompt =>
      'Ketik username orang yang mengajak kamu.';

  @override
  String get balehoReferralSearchEmpty => 'Username tidak ditemukan.';

  @override
  String get balehoReferralSearchFailed =>
      'Gagal memuat pencarian. Coba lagi ya.';

  @override
  String get balehoDaysLabel => 'Berapa hari tayang?';

  @override
  String get balehoDaysHint => '1 sampai 30';

  @override
  String balehoDaysChip(int days) {
    return '$days hari';
  }

  @override
  String get balehoDaysUnit => 'hari';

  @override
  String get balehoContentSection => 'Baleho';

  @override
  String balehoFrameLabel(int n) {
    return 'Slide $n';
  }

  @override
  String get balehoAddFrame => 'Tambah slide';

  @override
  String get balehoRemoveFrame => 'Hapus';

  @override
  String get balehoMediaKindLabel => 'Jenis tampilan';

  @override
  String get balehoMediaTextCta => 'Teks + tombol';

  @override
  String get balehoMediaImage => 'Gambar';

  @override
  String get balehoMediaVideo => 'Video';

  @override
  String get balehoMediaUrlLabel => 'Alamat media';

  @override
  String get balehoMediaUrlHint => 'https://…';

  @override
  String get balehoUploadImage => 'Pilih gambar';

  @override
  String get balehoReplaceImage => 'Ganti gambar';

  @override
  String get balehoUploading => 'Mengunggah…';

  @override
  String get balehoUploadOk => 'Gambar terunggah';

  @override
  String get balehoTitleLabel => 'Judul (opsional)';

  @override
  String get balehoBodyLabel => 'Teks body (opsional)';

  @override
  String get balehoBodyHint =>
      'Maksimal 320 karakter. Tampil di bawah judul di sheet.';

  @override
  String get balehoCtaLabel => 'Teks tombol (opsional)';

  @override
  String balehoFieldCharCount(int current, int max) {
    return '$current/$max';
  }

  @override
  String get balehoActionKindLabel => 'Saat diketuk buka';

  @override
  String get balehoActionInApp => 'Halaman di SambasKu';

  @override
  String get balehoActionExternal => 'Website luar';

  @override
  String get balehoActionPathLabel => 'Tujuan di app';

  @override
  String get balehoActionPathHint => '/usaha/nama-slug atau /explore';

  @override
  String get balehoActionUrlLabel => 'Alamat website';

  @override
  String get balehoActionUrlHint => 'https://…';

  @override
  String get balehoDeeplinkPickerTitle => 'Pilih halaman tujuan';

  @override
  String get balehoDeeplinkPickerSubtitle =>
      'Pilih dulu, lalu boleh dilengkapi slug di kolom bawah.';

  @override
  String get balehoDeeplinkPickCta => 'Pilih halaman';

  @override
  String get balehoDeeplinkEmpty => 'Belum dipilih';

  @override
  String get balehoEntitySearchUsahaTitle => 'Cari usaha';

  @override
  String get balehoEntitySearchAcaraTitle => 'Cari acara';

  @override
  String get balehoEntitySearchWisataTitle => 'Cari wisata';

  @override
  String get balehoEntitySearchKaryaTitle => 'Cari karya';

  @override
  String get balehoEntitySearchHint => 'Ketik nama…';

  @override
  String get balehoEntitySearchPrompt =>
      'Ketik minimal 2 huruf untuk mencari, atau biarkan kosong untuk melihat daftar.';

  @override
  String get balehoEntitySearchEmpty => 'Tidak ketemu. Coba kata lain ya.';

  @override
  String get balehoEntitySearchFailed => 'Gagal memuat daftar. Coba lagi ya.';

  @override
  String get balehoDeeplinkPickUsaha => 'Pilih usaha (cari)';

  @override
  String get balehoDeeplinkPickAcara => 'Pilih acara (cari)';

  @override
  String get balehoDeeplinkPickWisata => 'Pilih wisata (cari)';

  @override
  String get balehoDeeplinkPickKarya => 'Pilih karya (cari)';

  @override
  String get balehoDeeplinkPickUsahaDetail => 'Cari lalu pilih satu usaha';

  @override
  String get balehoDeeplinkPickAcaraDetail => 'Cari lalu pilih satu acara';

  @override
  String get balehoDeeplinkPickWisataDetail =>
      'Cari lalu pilih satu tempat wisata';

  @override
  String get balehoDeeplinkPickKaryaDetail => 'Cari lalu pilih satu karya';

  @override
  String get balehoDeeplinkHome => 'Beranda';

  @override
  String get balehoDeeplinkExplore => 'Eksplorasi';

  @override
  String get balehoDeeplinkUsahaList => 'Daftar usaha';

  @override
  String get balehoDeeplinkAcaraList => 'Daftar acara';

  @override
  String get balehoDeeplinkEncyclopedia => 'Ensiklopedia';

  @override
  String get balehoDeeplinkWords => 'Kamus';

  @override
  String get balehoDeeplinkBaleho => 'Baleho';

  @override
  String get balehoReactivateCta => 'Pakai konten lama';

  @override
  String get balehoReactivateHint => 'Lewati unggah - skip cek konten';

  @override
  String get balehoReactivateTitle => 'Pilih konten lama';

  @override
  String get balehoReactivateSubtitle =>
      'Yang sudah lolos cek bisa dipakai ulang di slot baru.';

  @override
  String get balehoReactivateEmpty =>
      'Belum ada konten yang lolos cek. Kirim pesanan baru dulu ya.';

  @override
  String get balehoReactivateUntitled => 'Konten tanpa judul';

  @override
  String get balehoReactivateClear => 'Batalkan - unggah baru';

  @override
  String get balehoReactivateUsingOld =>
      'Konten lama dipakai. Atur posisi dan hari tayang saja.';

  @override
  String balehoReactivateRefHint(String username) {
    return 'Referral: @$username';
  }

  @override
  String get balehoActionFailToast =>
      'Tautan tidak bisa dibuka. Coba lagi nanti ya.';

  @override
  String balehoSlideContentTitle(int n) {
    return 'Tampilan slide $n';
  }

  @override
  String get balehoSlideContentCta => 'Atur tampilan';

  @override
  String get balehoSlideContentFilled => 'Gambar siap - ketuk untuk ganti';

  @override
  String get balehoSlideContentEmpty => 'Belum diisi - ketuk untuk atur';

  @override
  String get balehoSlideContentDone => 'Selesai';

  @override
  String get balehoSubmit => 'Kirim pesanan';

  @override
  String get balehoSubmitting => 'Mengirim…';

  @override
  String get balehoSubmitOk => 'Pesanan masuk antrean cek';

  @override
  String get balehoErrorSlotTaken =>
      'Area ini baru saja terisi. Pilih yang lain ya.';

  @override
  String get balehoErrorActiveLimit =>
      'Kamu sudah punya 2 pesanan aktif. Tunggu selesai dulu ya.';

  @override
  String get balehoErrorFingerprintDup =>
      'Konten dan aksi ini sama dengan pesanan aktifmu. Ubah dulu ya.';

  @override
  String get balehoErrorUpload => 'Gagal mengunggah gambar. Coba lagi ya.';

  @override
  String get balehoErrorCreate => 'Gagal mengirim pesanan. Coba lagi ya.';

  @override
  String get balehoErrorRateLimited =>
      'Terlalu sering. Tunggu sebentar lalu coba lagi ya.';

  @override
  String get balehoHistoryTitle => 'Riwayat Baleho';

  @override
  String get balehoHistoryDetailTitle => 'Performa Pesanan';

  @override
  String get balehoHistoryDetailNotFound =>
      'Pesanan tidak ditemukan atau sudah dihapus. Tarik ke bawah untuk memuat ulang ya.';

  @override
  String get balehoHistoryDetailEnd => 'Berakhir';

  @override
  String get balehoHistoryDetailStatus => 'Status';

  @override
  String get balehoHistoryDetailPosition => 'Posisi';

  @override
  String get balehoHistoryDetailCreated => 'Dibuat';

  @override
  String balehoDurationMinutes(int minutes) {
    return '$minutes menit';
  }

  @override
  String balehoDurationHours(int hours) {
    return '$hours jam';
  }

  @override
  String balehoDurationDays(int days) {
    return '$days hari';
  }

  @override
  String balehoDurationDaysHours(int days, int hours) {
    return '$days hari $hours jam';
  }

  @override
  String get balehoHistoryLoginRequired =>
      'Masuk dulu untuk melihat riwayat pesananmu.';

  @override
  String get balehoHistoryEmpty =>
      'Belum ada pesanan. Mulai promosi di papan Baleho ya.';

  @override
  String get balehoHistoryLoadFailed => 'Gagal memuat riwayat. Coba lagi ya.';

  @override
  String get balehoHistoryUntitled => 'Tanpa judul';

  @override
  String balehoHistoryPosition(String size, int col, int row) {
    return '$size · kolom $col, baris $row';
  }

  @override
  String get balehoStatusPendingReview => 'Menunggu cek';

  @override
  String get balehoStatusAwaitingPayment => 'Menunggu bayar';

  @override
  String get balehoStatusLive => 'Tayang';

  @override
  String get balehoStatusPaused => 'Ditahan';

  @override
  String get balehoStatusRejected => 'Ditolak';

  @override
  String get balehoStatusCancelled => 'Dibatalkan';

  @override
  String get balehoStatusExpired => 'Selesai';

  @override
  String get balehoHistoryEndingSoonHint =>
      'Berakhir dalam 24 jam. Setelah selesai, pesan lagi dari sini ya.';

  @override
  String get balehoHistoryRebookCta => 'Pesan lagi';

  @override
  String get balehoHistoryRebookHint =>
      'Pilih area kosong di papan, lalu aktifkan ulang creative lama.';

  @override
  String get balehoHistoryPerfTitle => 'Performa';

  @override
  String get balehoHistoryStatsTitle => 'Biaya';

  @override
  String get balehoHistoryDailyTitle => '7 hari terakhir';

  @override
  String get balehoHistoryDailyEmpty => 'Belum ada data harian.';

  @override
  String get balehoHistoryCostEmpty =>
      'Belum ada ringkasan biaya untuk pesanan ini.';

  @override
  String get balehoHistoryStatImpressions => 'Dilihat';

  @override
  String get balehoHistoryStatTaps => 'Open';

  @override
  String get balehoHistoryStatActions => 'Tap CTA';

  @override
  String balehoHistoryStatCtr(String percent) {
    return 'CTR $percent%';
  }

  @override
  String balehoHistoryStatActionRate(String percent) {
    return 'Action-rate $percent%';
  }

  @override
  String balehoHistoryStatSuccessRate(String percent) {
    return 'Sukses CTA $percent%';
  }

  @override
  String balehoHistoryStatQuoted(String amount) {
    return 'Biaya Rp $amount';
  }

  @override
  String balehoHistoryStatCpc(String amount) {
    return 'CPC Rp $amount';
  }

  @override
  String get balehoValidationNeedFrame => 'Isi minimal satu slide Baleho';

  @override
  String get balehoValidationVideoSize =>
      'Video hanya untuk ukuran 4x2 atau 2x4';

  @override
  String get balehoValidationVideoMax => 'Maksimal satu video per pesanan';

  @override
  String get balehoValidationMediaUrl => 'Alamat media wajib diisi';

  @override
  String get balehoValidationAction => 'Isi tujuan saat Baleho diketuk';

  @override
  String get balehoValidationExternalUrl =>
      'Alamat website tidak valid (pakai http/https)';

  @override
  String get balehoValidationDays => 'Durasi harus 1 sampai 30 hari';

  @override
  String get balehoTosTitle => 'Tanggung jawab konten';

  @override
  String get balehoTosBody =>
      'Isi Baleho dan halaman tujuan tanggung jawabmu. SambasKu boleh menolak atau menurunkan tayangan. Ubah besar setelah lolos cek = ajukan ulang.';

  @override
  String get navContribute => 'Kontribusi';

  @override
  String get navProfile => 'Profil';

  @override
  String get profileSettingsTile => 'Pengaturan';

  @override
  String get profileSettingsSubtitle => 'Bahasa, tampilan, tentang';

  @override
  String get profileGroupActivity => 'Aktivitas saya';

  @override
  String get profileMyContributions => 'Kontribusi Saya';

  @override
  String get profileBookmarks => 'Bookmark';

  @override
  String get profileVotes => 'Vote';

  @override
  String get profileComments => 'Komentar';

  @override
  String get profileGroupRole => 'Peran';

  @override
  String get profileBecomeVerifier => 'Jadi verifikator';

  @override
  String get profileAnalytics => 'Analitik';

  @override
  String get profileGroupAccount => 'Akun';

  @override
  String get profileLinkedAccounts => 'Akun Terhubung';

  @override
  String get profileChangePassword => 'Ubah Password';

  @override
  String get profileCreatePassword => 'Buat Password';

  @override
  String get profileLogin => 'Masuk / Login';

  @override
  String get profileRegister => 'Daftar';

  @override
  String get profileGroupHelp => 'Bantuan';

  @override
  String get profileAllowNotif => 'Izinkan notifikasi';

  @override
  String get profileAllowNotifSubtitle => 'Kabar saat usulanmu disetujui';

  @override
  String get profileGroupLogout => 'Keluar & hapus akun';

  @override
  String get profileDeleteAccount => 'Hapus akun';

  @override
  String get profileLogout => 'Keluar';

  @override
  String get profileLoggingOut => 'Keluar...';

  @override
  String get profileEditSemantics => 'Edit profil';

  @override
  String get profileGuestName => 'Belum masuk';

  @override
  String get profileDefaultName => 'Pengguna';

  @override
  String get profileNotReadyToast => 'Profil belum siap, coba lagi';

  @override
  String get profileViewPublic => 'Lihat profil publik';

  @override
  String get profileJinyeComposeQuote => 'Agek mikerkan ape insanak';

  @override
  String get profileNotifications => 'Notifikasi';

  @override
  String get profileUnreadSuffix => 'belum dibaca';

  @override
  String get profileReviewArea => 'Area Verifikator';

  @override
  String get profileReviewPending => 'Ada usulan yang menunggu';

  @override
  String get appearanceThemeMode => 'Mode Tema';

  @override
  String get appearanceThemeSystem => 'Sistem';

  @override
  String get appearanceThemeLight => 'Terang';

  @override
  String get appearanceThemeDark => 'Gelap';

  @override
  String get appearancePalette => 'Warna Tema';

  @override
  String get appearanceFontScale => 'Ukuran Teks';

  @override
  String get appearanceScaleSmall => 'Kecil';

  @override
  String get appearanceScaleNormal => 'Normal';

  @override
  String get appearanceScaleLarge => 'Besar';

  @override
  String get appearanceScaleHuge => 'Sangat Besar';

  @override
  String get serverTileTitle => 'Server';

  @override
  String get serverAuto => 'Otomatis';

  @override
  String get serverPrimary => 'Server Utama';

  @override
  String get serverPickTitle => 'Pilih Server';

  @override
  String get serverPing => 'Ping';

  @override
  String get serverPinging => 'Ping...';

  @override
  String get serverPickHint =>
      'Pilih server yang paling cepat. Hasil uji hanya menunjukkan kondisi saat ini - Render tidur setelah ~15 menit menganggur dan bisa butuh sampai 60 detik untuk bangun.';

  @override
  String get serverAutoSubtitle =>
      'Pakai Cloudflare, pindah sendiri kalau gagal (disarankan)';

  @override
  String get serverLockedHint =>
      'Server terkunci: pindah otomatis ke server lain dimatikan sampai kamu pilih \"Otomatis\" lagi.';

  @override
  String get errorSheetTitle => 'Terjadi kesalahan';

  @override
  String get errorSheetOk => 'Mengerti';

  @override
  String get errorSheetClose => 'Tutup';

  @override
  String get errorSheetRetry => 'Coba lagi';

  @override
  String get offlineBanner =>
      'Kamu lagi offline. Kamus tetap bisa dipakai dari data lokal.';

  @override
  String get lemmaLocalModeChip => 'Mode offline';

  @override
  String get lemmaDatasetGroup => 'Kamus lokal';

  @override
  String lemmaDatasetVersion(int version) {
    return 'Versi kamus lokal v$version';
  }

  @override
  String get lemmaDatasetVersionUnknown => 'Versi kamus lokal belum terpasang';

  @override
  String get lemmaDatasetUpdate => 'Perbarui kamus';

  @override
  String get lemmaDatasetUpdating => 'Memperbarui…';

  @override
  String get lemmaDatasetUpdated => 'Kamus lokal diperbarui';

  @override
  String get lemmaDatasetAlreadyLatest => 'Kamus lokal sudah versi terbaru';

  @override
  String get lemmaDatasetNeedInternet =>
      'Butuh internet untuk memperbarui kamus';

  @override
  String get lemmaDatasetUpdateFailed =>
      'Gagal memperbarui kamus. Coba lagi nanti.';

  @override
  String get lemmaDatasetHashFailed =>
      'File kamus rusak atau tidak cocok. Versi lama tetap dipakai.';

  @override
  String get lemmaDatasetAppUpdateRequired =>
      'Perbarui aplikasi dulu supaya bisa pakai kamus ini';

  @override
  String get lemmaDatasetIncompatible =>
      'Skema kamus tidak didukung aplikasi ini';

  @override
  String get lemmaSocialNeedsInternet =>
      'Komentar tidak tersedia di mode offline';

  @override
  String routerNotFound(String error) {
    return 'Halaman tidak ditemukan: $error';
  }

  @override
  String get aboutTitle => 'Tentang';

  @override
  String get aboutTagline => 'Platform digital bahasa dan budaya Sambas';

  @override
  String aboutVersion(String version) {
    return 'Versi $version';
  }

  @override
  String get splashTagline => 'Rumah Digital Bahasa & Budaya Sambas';

  @override
  String get splashSupportedBy => 'Didukung oleh';

  @override
  String get aboutWhatTitle => 'Apa itu SambasKu?';

  @override
  String get aboutWhatBody =>
      'Platform digital untuk belajar bahasa dan budaya Sambas. Kamu bisa mengenal dan mengeksplorasi Sambas lewat kosakata, tempat, kuliner, acara, komunitas, dan konten yang dirawat bersama warga.';

  @override
  String get aboutSponsorTitle => 'Sponsor & Tim Kami';

  @override
  String get aboutSponsorBody =>
      'Para pendukung operasional dan orang-orang yang merawat platform ini.';

  @override
  String get aboutSponsorAction => 'Lihat Sponsor & Tim Kami';

  @override
  String get aboutSourceTitle => 'Kode Sumber & Organisasi';

  @override
  String get aboutSourceBody =>
      'SambasKu adalah proyek open source. Kode sumbernya dirilis dengan lisensi GPLv3, jadi kamu bebas mempelajari, mengubah, dan membagikannya sesuai ketentuan lisensi. Konten dan datanya dirilis dengan lisensi CC BY-SA 4.0, jadi wajib mencantumkan sumber dan membagikan hasilnya dengan lisensi yang sama. Di GitHub juga ada profil organisasi, cara ikut serta, info sponsor, dan saluran komunitas.';

  @override
  String get aboutSourceAction => 'Buka di GitHub';

  @override
  String get aboutOssTitle => 'Pustaka sumber terbuka';

  @override
  String get aboutOssBody =>
      'Daftar pustaka langsung di pubspec.yaml beserta lisensi sumber terbukanya.';

  @override
  String get aboutOssAction => 'Lihat daftar pustaka';

  @override
  String get aboutOssListTitle => 'Pustaka sumber terbuka';

  @override
  String get aboutOssEmpty => 'Daftar pustaka belum tersedia.';

  @override
  String get aboutOssLoading => 'Memuat daftar pustaka';

  @override
  String get aboutOssUnknown => 'Lisensi sumber terbuka';

  @override
  String get aboutSponsorshipTitle => 'Sponsor & Tim Kami';

  @override
  String get aboutTabSponsors => 'Sponsor & Mitra';

  @override
  String get aboutTabTeam => 'Tim Kami';

  @override
  String get aboutChipTeam => 'Tim';

  @override
  String get aboutChipVerifiers => 'Verifikator';

  @override
  String get aboutChipContributors => 'Warga';

  @override
  String get aboutTeamChipEmpty => 'Belum ada data di sini.';

  @override
  String get aboutTeamSectionBody =>
      'Anggota yang merawat SambasKu - produk, data, dan komunitas.';

  @override
  String get aboutVerifiersSectionBody =>
      'Memeriksa usulan warga supaya konten tetap akurat dan layak tayang.';

  @override
  String get aboutContributorsSectionBody =>
      'Mengusulkan kata, perbaikan, dan rekaman suara. Entri tayang setelah diverifikasi.';

  @override
  String get aboutSupportTitle => 'Ingin ikut mendukung?';

  @override
  String get aboutSupportBody =>
      'Dukungan bisa lewat GitHub Sponsors atau Saweria. Detail kerja sama ada di profil organisasi kami di GitHub.';

  @override
  String get aboutTogetherTitle => 'Bersama warga Sambas';

  @override
  String get aboutTogetherBody =>
      'Platform ini dirawat orang-orang yang mengusulkan konten, memeriksa entri, dan merekam pelafalan.';

  @override
  String get aboutContributorsTitle => 'Warga';

  @override
  String get aboutContributorsBody =>
      'Mengusulkan kata, perbaikan, dan merekam cara mengucapkan supaya bisa didengar. Entri tayang setelah verifikasi.';

  @override
  String get aboutVerifiersTitle => 'Verifikator';

  @override
  String get aboutVerifiersBody => 'Memeriksa usulan sebelum tayang.';

  @override
  String get aboutSponsorsSectionTitle => 'Sponsor & Mitra';

  @override
  String get aboutSponsorsTooltip =>
      'Sponsor: pemberi dana atau barang untuk biaya operasional (domain, server, honorarium). Mitra: rekan kerja sama yang berkontribusi dana, tenaga, materi, atau data. Nama semua pendukung kami cantumkan sebagai apresiasi atas dukungannya.';

  @override
  String get aboutSponsorsHeroSubtitle =>
      'Yang mendukung operasional SambasKu.';

  @override
  String get aboutSponsorsHeroSemantics =>
      'Ilustrasi sponsor dan mitra SambasKu';

  @override
  String get aboutSponsorsEmptyTitle => 'Belum ada sponsor untuk saat ini';

  @override
  String get aboutSponsorsCtaTitle => 'Ingin mendukung SambasKu?';

  @override
  String get aboutSponsorsCtaBody =>
      'Kenali peluang kerja sama dan berbagai bentuk dukungan yang bisa kamu berikan.';

  @override
  String get aboutSponsorsCtaAction => 'Lihat peluang kerja sama';

  @override
  String get aboutSponsorshipFormTitle => 'Sponsorship';

  @override
  String get aboutSponsorshipFormComingSoon =>
      'Konten akan segera hadir. Nanti di sini ada penawaran dan manfaat yang kamu dapat.';

  @override
  String get aboutTeamHeroSubtitle => 'Orang-orang yang merawat SambasKu.';

  @override
  String get aboutTeamHeroSemantics => 'Ilustrasi tim yang merawat SambasKu';

  @override
  String get aboutTeamCoreTitle => 'Inti Tim';

  @override
  String get aboutContributorsLoadMore => 'Muat lebih banyak';

  @override
  String get aboutOpenWebsiteFailed => 'Tidak bisa membuka website';

  @override
  String get aboutOpenWebsiteTooltip => 'Buka website';

  @override
  String get aboutOpenEmailFailed => 'Tidak bisa membuka aplikasi email';

  @override
  String get aboutContributeWhoTitle => 'Siapa yang bisa terlibat';

  @override
  String get aboutContributeWhoIntro =>
      'Kami terbuka untuk banyak keahlian. Kalau minatmu ada di daftar ini - atau dekat dengannya - ceritakan lewat email di bawah.';

  @override
  String get aboutContributeSectorCultureTitle => 'Penggiat budaya';

  @override
  String get aboutContributeSectorCultureBody =>
      'Adat, seni, sejarah lokal, dan praktik budaya Sambas.';

  @override
  String get aboutContributeSectorLanguageTitle => 'Bahasa';

  @override
  String get aboutContributeSectorLanguageBody =>
      'Penutur, peneliti, atau pengajar bahasa Sambas dan padanan.';

  @override
  String get aboutContributeSectorProgrammerTitle => 'Programmer';

  @override
  String get aboutContributeSectorProgrammerBody =>
      'Mobile, web, API, infrastruktur, dan tooling open source.';

  @override
  String get aboutContributeSectorDataTitle => 'Data analis';

  @override
  String get aboutContributeSectorDataBody =>
      'Kualitas data kamus, struktur entri, dan insight dari aktivitas warga.';

  @override
  String get aboutContributeSectorDesignTitle => 'Designer';

  @override
  String get aboutContributeSectorDesignBody =>
      'UI/UX, ilustrasi, identitas visual, dan aset share.';

  @override
  String get aboutContributeSectorWritingTitle => 'Penulis & editorial';

  @override
  String get aboutContributeSectorWritingBody =>
      'Salinan UI, ensiklopedia, panduan kontribusi, dan review teks.';

  @override
  String get aboutContributeSectorMediaTitle => 'Foto, audio & dokumentasi';

  @override
  String get aboutContributeSectorMediaBody =>
      'Foto lapangan, rekaman ucapan, video singkat, dan arsip visual.';

  @override
  String get aboutContributeSectorCommunityTitle => 'Komunitas & relawan';

  @override
  String get aboutContributeSectorCommunityBody =>
      'Fasilitasi warga, acara, kemitraan, dan penyebaran SambasKu.';

  @override
  String get aboutContributeSectorMapTitle => 'Pemetaan & tempat';

  @override
  String get aboutContributeSectorMapBody =>
      'Peta wisata, usaha, kuliner, dan data wilayah Sambas.';

  @override
  String get aboutContributeWhoEntryAction => 'Lihat peluang';

  @override
  String get aboutTeamCtaTitle => 'Tertarik untuk ikut berkontribusi?';

  @override
  String get aboutTeamCtaBody =>
      'Ceritakan sedikit tentang dirimu dan hal yang ingin kamu bagikan bersama kami.';

  @override
  String get aboutTeamCtaAction => 'Kirim email';

  @override
  String get aboutTeamCtaEmail => 'mail@sambasku.com';

  @override
  String get aboutVerifierCtaTitle => 'Mau jadi verifikator?';

  @override
  String get aboutVerifierCtaBody =>
      'Bantu periksa usulan warga supaya konten tetap akurat. Ajukan diri lewat formulir singkat.';

  @override
  String get aboutVerifierCtaAction => 'Ajukan diri';

  @override
  String updateAvailableTitle(String version) {
    return 'Versi $version sudah tersedia';
  }

  @override
  String get updateAvailableBody =>
      'Update biar dapat fitur terbaru dan perbaikan bug ya.';

  @override
  String get updateNow => 'Update sekarang';

  @override
  String get updateLater => 'Nanti';

  @override
  String get reportBugTitle => 'Laporkan Masalah';

  @override
  String get reportBugGuestAnonymous => 'Laporan kamu dikirim sebagai Anonim';

  @override
  String get reportBugGuestLoginHint =>
      'Login untuk bisa melampirkan screenshot';

  @override
  String get reportBugDescriptionLabel => 'Keterangan';

  @override
  String get reportBugDescriptionHint =>
      'Ceritakan apa yang terjadi, langkah reproduksi, dan yang kamu harapkan';

  @override
  String get reportBugAttachmentsLabel => 'Lampiran (opsional, maks 4)';

  @override
  String get reportBugSubmit => 'Kirim';

  @override
  String get reportBugSubmitting => 'Mengirim...';

  @override
  String get reportBugThanks => 'Terima kasih, laporan kamu sudah kami terima';

  @override
  String get reportBugWaitUpload => 'Tunggu upload gambar selesai';

  @override
  String get reportBugAllImagesFailedTitle => 'Semua gambar gagal';

  @override
  String get reportBugAllImagesFailedBody =>
      'Keterangan tetap bisa dikirim tanpa lampiran. Lanjutkan?';

  @override
  String get reportBugImagesUnavailableTitle => 'Gambar tidak bisa diunggah';

  @override
  String get reportBugImagesUnavailableBody =>
      'Penyimpanan gambar sedang tidak tersedia. Kirim laporan tanpa lampiran?';

  @override
  String get reportBugSendWithoutImages => 'Kirim tanpa gambar';

  @override
  String get reportBugCancel => 'Batal';

  @override
  String get reportBugGenericError => 'Terjadi kesalahan, coba lagi';

  @override
  String get reportBugTimeout =>
      'Server lama merespons. Coba lagi dalam beberapa saat.';

  @override
  String get reportBugConnectionError =>
      'Gagal terhubung ke server. Coba lagi dalam beberapa saat.';

  @override
  String reportBugRateLimited(String message, String seconds) {
    return '$message Coba lagi dalam $seconds detik.';
  }

  @override
  String get reportEntryTitle => 'Laporkan entri';

  @override
  String get reportPhotoTitle => 'Laporkan foto';

  @override
  String get reportMeaningTitle => 'Laporkan makna';

  @override
  String get reportEntryBody =>
      'Untuk entri yang tidak layak tayang. Perbaikan isi tetap lewat Usulkan perubahan.';

  @override
  String get reportPhotoBody =>
      'Laporkan foto ini ke tim Sambasku untuk ditinjau.';

  @override
  String get reportMeaningBody =>
      'Laporkan makna yang kurang sesuai. Tim verifikator akan meninjau.';

  @override
  String get reportReasonNotSambas => 'Bukan kosakata Sambas';

  @override
  String get reportReasonInaccurate => 'Arti atau ejaan salah';

  @override
  String get reportReasonDuplicate => 'Duplikat entri lain';

  @override
  String get reportReasonInappropriate => 'Tidak pantas';

  @override
  String get reportReasonVulgar => 'Kata kasar/vulgar';

  @override
  String get reportReasonSpam => 'Spam';

  @override
  String get reportReasonOther => 'Lainnya';

  @override
  String get reportImageViolence => 'Foto berisi kekerasan';

  @override
  String get reportImageSexual => 'Foto berisi konten seksual';

  @override
  String get reportImageInappropriate => 'Foto tidak pantas';

  @override
  String get reportNoteRequiredToast => 'Catatan wajib diisi untuk alasan ini';

  @override
  String reportNoteWithChip(String chip, String note) {
    return '$chip. Catatan: $note';
  }

  @override
  String get reportNoteLabelRequired => 'Catatan wajib';

  @override
  String get reportNoteLabelOptional => 'Catatan (opsional)';

  @override
  String get reportSubmit => 'Kirim laporan';

  @override
  String get reportSubmitting => 'Mengirim...';

  @override
  String get reportPantunAction => 'Laporkan';

  @override
  String get reportPantunTitle => 'Laporkan pantun';

  @override
  String get reportPantunSubtitle =>
      'Laporanmu ditinjau tim Sambasku. Pantun tetap tayang sampai diputuskan.';

  @override
  String get reportPantunInappropriate => 'Tidak pantas';

  @override
  String get reportPantunSexual => 'Konten seksual';

  @override
  String get reportPantunHarassment => 'Pelecehan atau perundungan';

  @override
  String get reportPantunHateSpeech => 'Ujaran kebencian';

  @override
  String get reportPantunSpam => 'Spam';

  @override
  String get reportPantunNotAPantun => 'Bukan pantun / rekaman acak';

  @override
  String get reportPantunOther => 'Lainnya';

  @override
  String get reportPantunSent => 'Terima kasih, laporanmu sudah kami terima';

  @override
  String get reportPantunLoginFirst => 'Masuk dulu ya untuk melaporkan pantun';

  @override
  String get searchMissTitle => 'Dicari warga';

  @override
  String get searchMissHint =>
      'Pilih kata yang warga cari tapi belum ada, nanti form usulannya terbuka.';

  @override
  String get searchMissHeroSubtitle =>
      'Kata-kata yang dicari warga tapi belum ada di kamus.';

  @override
  String get searchMissHeroSemantics =>
      'Ilustrasi anak bingung mencari kata di ponsel dan tidak ketemu';

  @override
  String get searchMissLoadFailed => 'Gagal memuat daftar pencarian';

  @override
  String get searchMissEmpty =>
      'Belum ada kata yang dicari warga. Coba lagi dalam beberapa saat, atau usulkan kata baru dari menu di atas.';

  @override
  String get searchMissDirectionIdToSbs => 'Indonesia → Sambas';

  @override
  String get searchMissDirectionSbsToId => 'Sambas → Indonesia';

  @override
  String searchMissHitCount(String count) {
    return '$count× dicari';
  }

  @override
  String get voteLoginPrompt => 'Masuk dulu untuk memberi vote';

  @override
  String get voteTrustProgressLabel => 'Menuju verifikasi warga';

  @override
  String get voteTrustProgressInfo =>
      'Bar kiri hijau (setuju) vs kanan merah (kurang setuju), saling merebut proporsi suara. Terverifikasi otomatis bila net minimal +5 dari sedikitnya 5 pemilih; ditolak otomatis bila net maksimal -5 dari sedikitnya 5 pemilih.';

  @override
  String get voteTrustProgressInfoSemantics => 'Info verifikasi warga';

  @override
  String get notificationTypeMeaningAutoVerified => 'Makna terverifikasi warga';

  @override
  String get notificationTypeMeaningNeedsReview => 'Makna perlu ditinjau';

  @override
  String get activityVoteDeckSuggestWord => 'Usul kata baru';

  @override
  String get voteDeckLoginPrompt => 'Masuk dulu untuk menilai kata';

  @override
  String get voteDeckLoginCta => 'Masuk';

  @override
  String get voteDeckHelper => 'Bantu nilai agar arti kata lebih akurat';

  @override
  String voteDeckRemaining(String count, String more) {
    return 'sisa\n$count$more';
  }

  @override
  String voteDeckRemainingInline(String count, String more) {
    return 'sisa $count$more';
  }

  @override
  String get voteDeckSubmitFailed => 'Gagal menyimpan penilaian';

  @override
  String get voteDeckSessionEnded => 'Sesi berakhir. Silakan masuk kembali.';

  @override
  String get voteDeckLoadFailed =>
      'Gagal memuat antrean penilaian. Ketuk refresh di atas untuk coba lagi.';

  @override
  String get voteDeckEmpty =>
      'Antrean kosakata voting saat ini sedang kosong. Terima kasih sudah membantu meningkatkan kualitas lemma di SambasKu.';

  @override
  String get voteDeckSavedFromDetail => 'Penilaian dari detail tersimpan';

  @override
  String get voteDeckOpenDetail => 'Buka detail lemma';

  @override
  String get voteDeckRewound => 'Kartu sebelumnya dikembalikan.';

  @override
  String get voteDeckFix => 'Perbaiki';

  @override
  String get voteDeckFixSemantics => 'Perbaiki kata ini';

  @override
  String get voteDeckProcessing => 'Memproses…';

  @override
  String get voteDeckRewindSemantics => 'Kembali ke kartu sebelumnya';

  @override
  String get voteDeckSkip => 'Lewati';

  @override
  String get voteDeckDisagree => 'Perlu dicek ulang';

  @override
  String get voteDeckAgree => 'Sudah pas';

  @override
  String get voteSemanticsUpvote => 'Upvote';

  @override
  String get voteSemanticsDownvote => 'Downvote';

  @override
  String get voteSeeVoters => 'Lihat';

  @override
  String get voteSeeVotersSemantics => 'Lihat yang menilai';

  @override
  String get voteVotersTitle => 'Yang menilai';

  @override
  String get voteVotersEmpty => 'Belum ada yang menilai.';

  @override
  String get voteVotersLoadFailed => 'Gagal memuat yang menilai. Coba lagi.';

  @override
  String get voteVotersRetry => 'Coba lagi';

  @override
  String get voteVotersLoadMore => 'Muat lagi';

  @override
  String voteMeaningOrder(int order, int count) {
    final intl.NumberFormat orderNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String orderString = orderNumberFormat.format(order);
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Makna ke-$orderString dari $countString';
  }

  @override
  String get voteEntryType => 'Jenis entri';

  @override
  String get voteDeckWordClass => 'Kelas kata';

  @override
  String get voteDeckWordClassUnset => 'Atur kelas';

  @override
  String get voteDeckWordClassReason => 'Ubah kelas kata';

  @override
  String get voteDeckWordClassLoadFailed => 'Gagal memuat kelas kata';

  @override
  String get voteDeckWordClassSubmitFailed =>
      'Gagal mengirim usulan kelas kata. Coba lagi dalam beberapa saat.';

  @override
  String get commentLoginPrompt => 'Masuk dulu untuk berkomentar';

  @override
  String get commentLoginComposerPrompt => 'Masuk untuk menulis komentar';

  @override
  String get commentSent => 'Komentar terkirim';

  @override
  String get commentAddPhoto => 'Foto';

  @override
  String get commentAddSticker => 'Stiker';

  @override
  String get commentRemoveSticker => 'Lepas stiker';

  @override
  String get commentPhotoPending => 'Foto menunggu pengecekan';

  @override
  String get commentPhotoCheckedNote => 'Foto sedang dicek tim kami';

  @override
  String get commentPhotoUploadFailed => 'Gagal mengunggah foto';

  @override
  String get commentPhotoUploading => 'Mengunggah foto…';

  @override
  String get commentRemovePhoto => 'Hapus foto';

  @override
  String get commentBodyOrPhotoRequired =>
      'Komentar, foto, atau stiker wajib diisi';

  @override
  String get commentRecordTitle => 'Rekam komentar suara';

  @override
  String get commentRecordBody =>
      'Maksimal 60 detik. Caption teks bisa ditambahkan di kolom sebelum merekam.';

  @override
  String get commentRecordSubmit => 'Kirim rekaman';

  @override
  String get commentDeleteTitle => 'Hapus komentar?';

  @override
  String get commentDeleteBody =>
      'Komentar akan ditandai sebagai dihapus oleh penulis.';

  @override
  String get commentDeleteConfirm => 'Hapus';

  @override
  String get commentDeleteCancel => 'Batal';

  @override
  String get commentDeleted => 'Komentar dihapus';

  @override
  String get commentEdited => 'Diedit';

  @override
  String get commentEdit => 'Sunting komentar';

  @override
  String get commentEditTitle => 'Sunting komentar';

  @override
  String get commentEditSave => 'Simpan';

  @override
  String get commentEditSuccess => 'Komentar diperbarui';

  @override
  String get commentEditEmpty => 'Komentar tidak boleh kosong';

  @override
  String get commentEditFailed => 'Gagal menyunting komentar';

  @override
  String get commentEditHistoryTitle => 'Riwayat sunting';

  @override
  String get commentEditHistoryFailed => 'Gagal memuat riwayat sunting';

  @override
  String get threadEditHistoryEmpty => 'Belum ada riwayat sunting.';

  @override
  String get threadEditHistoryUnknownTime => 'Waktu tidak diketahui';

  @override
  String get discussionReplyEditTitle => 'Sunting balasan';

  @override
  String get discussionReplyEditSave => 'Simpan';

  @override
  String get discussionReplyEditSuccess => 'Balasan diperbarui';

  @override
  String get discussionReplyEditEmpty => 'Balasan tidak boleh kosong';

  @override
  String get discussionReplyEditFailed => 'Gagal menyunting balasan';

  @override
  String get discussionReplyEditIncomplete => 'Data balasan tidak lengkap';

  @override
  String get discussionReplyEditHistoryTitle => 'Riwayat sunting balasan';

  @override
  String get discussionReplyEditHistoryFailed =>
      'Gagal memuat riwayat sunting balasan';

  @override
  String get discussionReplyEditHistoryIncomplete =>
      'Riwayat sunting tidak lengkap';

  @override
  String get pantunReplyEdit => 'Sunting balasan';

  @override
  String get pantunReplyEditTitle => 'Sunting balasan pantun';

  @override
  String get pantunReplyEditSave => 'Simpan';

  @override
  String get pantunReplyEditSuccess => 'Balasan pantun diperbarui';

  @override
  String get pantunReplyEditIncomplete => 'Data balasan tidak lengkap';

  @override
  String get pantunReplyEditHistoryTitle => 'Riwayat sunting balasan pantun';

  @override
  String get pantunReplyEditHistoryIncomplete =>
      'Riwayat sunting tidak lengkap';

  @override
  String get pantunReplyEditLine1 => 'Baris 1 (pembayang)';

  @override
  String get pantunReplyEditLine2 => 'Baris 2 (pembayang)';

  @override
  String get pantunReplyEditLine3 => 'Baris 3 (isi)';

  @override
  String get pantunReplyEditLine4 => 'Baris 4 (isi)';

  @override
  String commentSectionTitle(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Komentar ($countString)';
  }

  @override
  String get commentLoadFailed => 'Gagal memuat komentar';

  @override
  String get commentLoadRetry => 'Coba lagi untuk memuat komentar.';

  @override
  String get commentEmpty => 'Belum ada komentar.';

  @override
  String get commentTakenDownModerator => 'dihapus moderator';

  @override
  String get commentDeletedByAuthor => 'dihapus penulis';

  @override
  String get commentLoading => 'Memuat...';

  @override
  String get commentLoadMore => 'Muat lainnya';

  @override
  String get commentMentionSearching => 'Mencari pengguna...';

  @override
  String get commentSkeletonUsername => 'username';

  @override
  String get commentSkeletonName => 'Nama Pengguna';

  @override
  String get commentSkeletonBody => 'Cuplikan komentar contoh untuk skeleton.';

  @override
  String get commentSkeletonDate => 'baru saja';

  @override
  String get shareStockUnavailable =>
      'Latar stok tidak tersedia. Pakai tanpa latar, galeri, kamera, atau gambar kata.';

  @override
  String get sharePhoto => 'Foto';

  @override
  String get shareVideo => 'Video';

  @override
  String get shareCameraFailed => 'Gagal membuka kamera';

  @override
  String get shareGalleryPickFailed => 'Gagal memilih dari galeri';

  @override
  String get shareVideoFallbackShared =>
      'Video tidak bisa diekspor. Dibagikan sebagai foto.';

  @override
  String get shareVideoFallbackSaved =>
      'Video tidak bisa diekspor. Disimpan sebagai foto.';

  @override
  String shareFailed(String error) {
    return 'Gagal membagikan: $error';
  }

  @override
  String get shareSavedToGallery => 'Tersimpan di galeri';

  @override
  String shareSaveFailed(String error) {
    return 'Gagal menyimpan: $error';
  }

  @override
  String get shareSheetTitle => 'Bagikan kartu';

  @override
  String get shareAdjustPosition => 'Atur posisi';

  @override
  String get shareAdjustHintPannable => 'Geser teks atau crop gambar / video';

  @override
  String get shareAdjustHintFixed => 'Buka fullscreen untuk geser / putar teks';

  @override
  String get shareSectionBackdrop => 'Latar';

  @override
  String get shareChipNoBackdrop => 'Tanpa\nlatar';

  @override
  String get shareChipExplorer => 'Explorer';

  @override
  String get shareChipGallery => 'Galeri';

  @override
  String get shareChipCamera => 'Kamera';

  @override
  String get shareChipWord => 'Kata';

  @override
  String get shareThumbHint =>
      'Tahan thumb untuk preview fullscreen · Explorer untuk cari gambar atau video';

  @override
  String get shareSectionStyle => 'Gaya';

  @override
  String get shareSectionRatio => 'Rasio';

  @override
  String get shareSectionMeaning => 'Makna';

  @override
  String get shareMeaningAll => 'Semua';

  @override
  String shareMeaningNth(int n) {
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return 'Makna $nString';
  }

  @override
  String get shareSectionEditor => 'Editor';

  @override
  String get shareSectionFont => 'Font';

  @override
  String get shareLabelColor => 'Warna';

  @override
  String get shareLabelGradient => 'Gradasi';

  @override
  String get shareLemmaSize => 'Ukuran lemma';

  @override
  String get shareBodySize => 'Ukuran teks deskripsi';

  @override
  String get shareOverlayThickness => 'Ketebalan overlay';

  @override
  String get shareShowWordClass => 'Tampilkan kelas kata';

  @override
  String get shareShowTranslation => 'Tampilkan terjemahan';

  @override
  String get shareShowDefinition => 'Tampilkan definisi';

  @override
  String get shareShowExample => 'Tampilkan contoh kalimat';

  @override
  String get shareWatermarkRequired =>
      'Watermark SambasKu (wajib untuk foto Creative Commons)';

  @override
  String get shareWatermarkToggle => 'Tampilkan watermark SambasKu';

  @override
  String get shareSave => 'Simpan';

  @override
  String get shareShare => 'Bagikan';

  @override
  String get sharePreviewCardTitle => 'Preview kartu';

  @override
  String get shareLayoutEditorTitle => 'Atur posisi';

  @override
  String get shareCancel => 'Batal';

  @override
  String get shareDone => 'Selesai';

  @override
  String get shareLayoutHintPannable =>
      'Ketuk teks untuk menggesernya. Area kosong menggeser gambar. Garis putus-putus = tengah.';

  @override
  String get shareLayoutHintFixed =>
      'Ketuk teks berborder untuk menggeser. Garis putus-putus = tengah.';

  @override
  String shareRotateLabel(String label) {
    return 'Rotasi $label';
  }

  @override
  String get shareDragToCrop =>
      'Geser di kartu untuk mengatur crop gambar atau video';

  @override
  String get sharePickBackdropOrText =>
      'Pilih Latar untuk geser gambar, atau ketuk teks untuk rotasi';

  @override
  String get sharePickTextElement =>
      'Pilih elemen teks di kartu untuk mengatur rotasi';

  @override
  String get shareResetPosition => 'Reset posisi';

  @override
  String get shareExplorerTitle => 'Media Explorer';

  @override
  String get shareTabImages => 'Gambar';

  @override
  String get shareTabVideos => 'Video';

  @override
  String get shareSearchVideosHint => 'Cari video…';

  @override
  String get shareSearchImagesHint => 'Cari gambar…';

  @override
  String get shareSearchCta => 'Cari';

  @override
  String get sharePopular => 'Populer';

  @override
  String shareSearchResult(String query) {
    return 'Hasil: $query';
  }

  @override
  String get shareBackdropUnavailable =>
      'Latar tidak tersedia. Coba lagi dalam beberapa saat.';

  @override
  String get shareNoResults => 'Tidak ada hasil.';

  @override
  String shareVideoBadge(String provider) {
    return '$provider video';
  }

  @override
  String get shareSolidColorTitle => 'Warna polos';

  @override
  String get shareHexLabel => 'Hex';

  @override
  String get shareApply => 'Pakai';

  @override
  String get shareTemplateFull => 'Penuh';

  @override
  String get shareTemplateEditorial => 'Editorial';

  @override
  String get shareTemplatePoster => 'Poster';

  @override
  String get shareTemplateFrame => 'Bingkai';

  @override
  String get shareTemplateSide => 'Sisi';

  @override
  String get shareTemplateGlass => 'Kaca';

  @override
  String get shareTemplateQuote => 'Kutipan';

  @override
  String get shareTemplateCard => 'Kartu';

  @override
  String get shareFontClassic => 'Klasik';

  @override
  String get shareFontEditorial => 'Editorial';

  @override
  String get shareFontModern => 'Modern';

  @override
  String get shareElementLemma => 'Lemma';

  @override
  String get shareElementTranslation => 'Terjemahan';

  @override
  String get shareElementDefinition => 'Definisi';

  @override
  String get shareElementExample => 'Contoh';

  @override
  String get shareElementWordClass => 'Kelas kata';

  @override
  String get suggestCategoryChangeMeaning => 'Ubah makna';

  @override
  String get suggestCategoryChangeMeaningDesc =>
      'Perbaiki definisi atau terjemahan';

  @override
  String get suggestCategoryChangeWordClass => 'Ubah kelas kata';

  @override
  String get suggestCategoryChangeWordClassDesc =>
      'Nomina, verba, adjektiva, dsb.';

  @override
  String get suggestCategoryChangeWordType => 'Ubah jenis entri';

  @override
  String get suggestCategoryChangeWordTypeDesc =>
      'Kata, idiom, peribahasa, atau ungkapan';

  @override
  String get suggestWordTypeLabel => 'Jenis entri';

  @override
  String get suggestWordTypePicker => 'Pilih jenis entri';

  @override
  String get suggestCategoryAddMeaning => 'Tambah makna';

  @override
  String get suggestCategoryAddMeaningDesc => 'Arti lain dari kata ini';

  @override
  String get suggestCategoryAddExample => 'Tambah contoh';

  @override
  String get suggestCategoryAddExampleDesc => 'Contoh kalimat untuk satu makna';

  @override
  String get suggestCategoryAddPhoto => 'Tambah foto';

  @override
  String get suggestCategoryAddPhotoDesc => 'Foto yang menggambarkan kata ini';

  @override
  String get suggestCategoryChangePhoto => 'Ubah foto';

  @override
  String get suggestCategoryChangePhotoDesc =>
      'Hapus, ganti, atau pilih foto utama';

  @override
  String get suggestCategoryChangeExample => 'Ubah contoh';

  @override
  String get suggestCategoryChangeExampleDesc =>
      'Perbaiki typo atau arti contoh';

  @override
  String get suggestCategoryChangePronunciation => 'Ubah pelafalan';

  @override
  String get suggestCategoryChangePronunciationDesc => 'Perbaiki notasi IPA';

  @override
  String get suggestPickPronunciation => 'Pilih pelafalan yang mau diperbaiki';

  @override
  String get suggestPronunciationSelected => 'Pelafalan dipilih';

  @override
  String get suggestPronunciationFieldLabel => 'Pelafalan baru';

  @override
  String get dictLoginToChangePronunciation =>
      'Masuk dulu untuk mengusulkan perubahan pelafalan';

  @override
  String dictChangePronunciationSemantics(String value) {
    return 'Pelafalan $value. Ketuk untuk usulkan perubahan';
  }

  @override
  String get suggestPickExample => 'Pilih contoh yang mau diperbaiki';

  @override
  String get suggestExampleSelected => 'Contoh dipilih';

  @override
  String get suggestCategorySynonym => 'Sinonim';

  @override
  String get suggestCategorySynonymDesc => 'Kata lain yang artinya sama';

  @override
  String get suggestCategoryAntonym => 'Antonim';

  @override
  String get suggestCategoryAntonymDesc => 'Kata yang artinya berlawanan';

  @override
  String get suggestCategoryVariantOf => 'Variasi bentuk';

  @override
  String get suggestCategoryVariantOfDesc =>
      'Entri sendiri, variasi dari lemma lain';

  @override
  String get suggestCategoryNonstandardOf => 'Bentuk tidak baku';

  @override
  String get suggestCategoryNonstandardOfDesc =>
      'Entri sendiri, bentuk tidak baku dari lemma baku';

  @override
  String get suggestCategoryDerivedFrom => 'Kata turunan';

  @override
  String get suggestCategoryDerivedFromDesc => 'Diturunkan dari kata akar';

  @override
  String get suggestCategoryMeaningGroup => 'Kelompok makna';

  @override
  String get suggestCategoryMeaningGroupDesc =>
      'Kelompokkan kata yang bermakna sama';

  @override
  String get suggestCategorySpellingVariant => 'Variasi penulisan';

  @override
  String get suggestCategorySpellingVariantDesc =>
      'Ejaan lain, tetap di lemma ini';

  @override
  String get suggestCategoryChangeCategories => 'Ubah kategori';

  @override
  String get suggestCategoryChangeCategoriesDesc =>
      'Tambah atau hapus kategori topik';

  @override
  String get suggestCategoryChangeUsageLabels => 'Label register & peringatan';

  @override
  String get suggestCategoryChangeUsageLabelsDesc =>
      'Tandai kata kasar, seksual, atau diskriminatif. Memengaruhi beranda dan daftar A-Z.';

  @override
  String get suggestUsageLabelsSectionInfo =>
      'Pilih label yang sesuai. Kamu bisa menambah atau melepas penanda.';

  @override
  String get suggestCategoryPickHint => 'Pilih kategori topik';

  @override
  String get suggestCategoryNoneSelected => 'Belum ada kategori';

  @override
  String get suggestCategoryLemmaNotes => 'Lainnya';

  @override
  String get suggestCategoryLemmaNotesDesc => 'Ejaan lemma atau catatan';

  @override
  String get suggestEntryTileVerifierTitle => 'Perbaiki/lengkapi kata';

  @override
  String get suggestEntryTileVerifierSubtitle =>
      'Tambah makna, relasi, contoh, pelafalan - langsung terbit';

  @override
  String get suggestEntryTileContributorTitle => 'Usulkan perubahan';

  @override
  String get suggestEntryTileContributorSubtitle =>
      'Perbaikan kata yang sudah tayang menunggu persetujuan admin';

  @override
  String get suggestPreSubmitVerifierBanner =>
      'Ubah seperlunya. Perubahan langsung tayang.';

  @override
  String get suggestPreSubmitVerifierCta => 'Simpan perubahan';

  @override
  String get suggestPreSubmitVerifierCtaBusy => 'Menyimpan...';

  @override
  String get suggestPreSubmitContributorBanner =>
      'Ubah seperlunya. Admin meninjau sebelum tayang.';

  @override
  String get suggestPreSubmitContributorCta => 'Kirim Usulan';

  @override
  String get suggestPreSubmitContributorCtaBusy => 'Mengirim...';

  @override
  String get suggestSuccessThisWord => 'kata ini';

  @override
  String suggestSuccessApplied(String label) {
    return 'Perubahan langsung diterapkan pada \"$label\".';
  }

  @override
  String suggestSuccessQueued(String label) {
    return 'Usulan untuk \"$label\" masuk antrean. Isi yang sedang tayang belum berubah.';
  }

  @override
  String suggestSuccessPublishedPending(String label) {
    return 'Perubahan sudah tayang di \"$label\". Statusnya tetap menunggu pengecekan.';
  }

  @override
  String get suggestPickMeaning => 'Pilih makna';

  @override
  String get suggestUnexpectedError => 'Terjadi kesalahan';

  @override
  String suggestNothingChangedFor(String category) {
    return 'Belum ada yang diubah untuk $category.';
  }

  @override
  String get suggestNothingChanged => 'Belum ada perubahan';

  @override
  String get suggestExampleFirst => 'Contoh kalimatnya diisi dulu ya';

  @override
  String get suggestExamplePublishedToast => 'Contoh kalimat sudah tayang.';

  @override
  String get suggestExampleQueuedToast =>
      'Contoh kalimat masuk antrean pengecekan.';

  @override
  String get suggestSubmitFailed =>
      'Gagal mengirim usulan. Coba lagi dalam beberapa saat.';

  @override
  String get suggestReviewForm => 'Periksa lagi isian';

  @override
  String get suggestStillPendingTitle => 'Usulan masih menunggu';

  @override
  String get suggestSuggestChangeCta => 'Usulkan Perubahan';

  @override
  String get suggestLoginPrompt => 'Masuk dulu untuk mengusulkan';

  @override
  String get suggestSendExample => 'Kirim contoh';

  @override
  String get suggestWhatToChange => 'Apa yang ingin diubah?';

  @override
  String get suggestChangeTypeSemantics => 'Ketuk untuk ganti jenis usulan';

  @override
  String suggestEditingLemmaSemantics(String lemma) {
    return 'Mengubah kata $lemma';
  }

  @override
  String get suggestMeaningSection => 'Makna';

  @override
  String get suggestReasonLabel => 'Alasan (opsional)';

  @override
  String get suggestReasonHint => 'Contoh: sumber, penutur asli, atau KBBI';

  @override
  String suggestExampleSection(String lemma) {
    return 'Contoh kalimat ($lemma)';
  }

  @override
  String get suggestExampleLangHint => 'Kalimat dalam bahasa Sambas';

  @override
  String get suggestExampleTranslationLabel => 'Artinya (opsional)';

  @override
  String get suggestExampleTranslationHint => 'Terjemahan bahasa Indonesia';

  @override
  String get suggestExistingPhotos => 'Foto yang ada';

  @override
  String get suggestReplacementPhotos => 'Foto pengganti (opsional)';

  @override
  String get suggestReplacementPhotosHint =>
      'Tambahkan bila foto yang dihapus perlu diganti.';

  @override
  String get suggestDerivedFromLabel => 'akar kata';

  @override
  String get suggestReferenceLabel => 'kata rujukan';

  @override
  String suggestAddRelation(String category) {
    return 'Tambah $category';
  }

  @override
  String get suggestRelationPickHint =>
      'Cari lemma yang sudah ada lewat bottomsheet, atau pakai lemma baru dari hasil cari';

  @override
  String get lemmaSearchSheetTitle => 'Pilih lemma';

  @override
  String get lemmaSearchSheetIntro =>
      'Ketik minimal 2 huruf, lalu pilih dari daftar.';

  @override
  String get lemmaSearchSheetHint => 'Cari lemma…';

  @override
  String get lemmaSearchSheetPrompt =>
      'Mulai ketik untuk mencari lemma di kamus';

  @override
  String get lemmaSearchSheetEmpty =>
      'Tidak ada lemma yang cocok. Coba ejaan lain, atau pakai lemma baru di bawah.';

  @override
  String lemmaSearchSheetCount(int count) {
    return '$count hasil';
  }

  @override
  String lemmaSearchSheetUseNew(String lemma) {
    return 'Pakai \"$lemma\" sebagai lemma baru';
  }

  @override
  String get lemmaPickerPickButton => 'Pilih lemma';

  @override
  String get lemmaPickerAddAnother => 'Tambah lemma lain';

  @override
  String suggestDerivedHint(String target) {
    return 'Kata ini diturunkan dari $target di atas';
  }

  @override
  String get suggestVariantOfHint =>
      'Kata ini variasi/bentuk lain dari kata di atas';

  @override
  String get suggestNonstandardOfHint =>
      'Kata ini bentuk tidak baku dari kata baku di atas';

  @override
  String get suggestDerivedExample =>
      'Contoh: \"teijolor\" diturunkan dari \"jolor\".';

  @override
  String get suggestVariantExample =>
      'Contoh: \"tekpalat\" variasi dari \"taek palat\".';

  @override
  String get suggestNonstandardExample =>
      'Contoh: \"parrai\" bentuk tidak baku dari \"parai\".';

  @override
  String suggestRemoveRelation(String category) {
    return 'Hapus $category yang ada';
  }

  @override
  String get suggestNewGroupName => 'Nama kelompok baru';

  @override
  String get suggestNewGroupNameHint => 'Contoh: kenapa';

  @override
  String get suggestOtherMembers => 'Anggota lain';

  @override
  String get suggestGroupExplainer =>
      'Kelompok menghimpun kata bermakna sama. Kata ini otomatis jadi anggota.';

  @override
  String get suggestGroupExample =>
      'Contoh: \"ngape\", \"jape\", \"jope\" = kelompok \"kenapa\".';

  @override
  String get suggestGroupSeparateNote =>
      'Kata tetap jadi entri terpisah - kelompok hanya mengelompokkan.';

  @override
  String get suggestLeaveGroup => 'Keluar dari kelompok';

  @override
  String get suggestAddVariant => 'Tambah variasi';

  @override
  String get suggestAddVariantHint =>
      'Contoh: kate, katee (pisahkan dengan koma)';

  @override
  String get suggestRemoveVariant => 'Hapus variasi yang ada';

  @override
  String get suggestLemmaLabel => 'Lemma';

  @override
  String get suggestNotesLabel => 'Catatan';

  @override
  String get suggestNotesHint => 'Asal kata, pemakaian, atau keterangan lain';

  @override
  String get suggestTranslationField => 'Terjemahan Indonesia';

  @override
  String get suggestTranslationHint =>
      'Satu kata/frasa setara dengan lemma. Contoh: \"makan\". Beda dari definisi.';

  @override
  String get suggestTranslationSemanticsHint =>
      'Satu kata/frasa setara di Indonesia';

  @override
  String get suggestKbbiSemantics =>
      'Tekan ikon buku untuk mencari definisi di KBBI';

  @override
  String get kbbiSourceNoticeShort => 'Dari KBBI';

  @override
  String get kbbiSourceNotice =>
      'Definisi diambil dari KBBI pihak ketiga. Yang kamu pilih mengisi kolom definisi dan terjemahan - periksa sebelum kirim.';

  @override
  String get kbbiSourceNoticeInfoSemantics => 'Info sumber KBBI';

  @override
  String get suggestDefinitionLabel => 'Definisi';

  @override
  String get suggestDefinitionHint =>
      'Uraian makna berbahasa Indonesia - bukan terjemahan satu kata.';

  @override
  String get suggestDefinitionPlaceholder => 'Jelaskan makna kata ini';

  @override
  String get suggestWordClassLoadFailed => 'Gagal muat kelas kata - coba lagi';

  @override
  String get suggestWordClassLabel => 'Kelas kata (opsional)';

  @override
  String get suggestWordClassLabelShort => 'Kelas kata';

  @override
  String get suggestWordClassHint => 'Nomina, verba, adjektiva, dsb.';

  @override
  String get suggestWordClassPicker => 'Pilih kelas kata';

  @override
  String get suggestRemove => 'Hapus';

  @override
  String get suggestRemovePrimary => 'Hapus (utama)';

  @override
  String get suggestPrimaryMark => 'Utama ✓';

  @override
  String get suggestSetPrimary => 'Jadikan utama';

  @override
  String get historyTitle => 'Riwayat perubahan';

  @override
  String historyAdded(String items) {
    return 'Ditambah $items';
  }

  @override
  String historyRemoved(String items) {
    return 'Dihapus $items';
  }

  @override
  String historySetPrimary(String items) {
    return 'Dijadikan utama $items';
  }

  @override
  String get historyDuplicateConfirm => 'Konfirmasi duplikat';

  @override
  String get historyFromSuggestion => 'Dari usulan';

  @override
  String get historyDirectEdit => 'Edit langsung';

  @override
  String get historySystem => 'Sistem';

  @override
  String get historyWordNotFound => 'Kata tidak ditemukan';

  @override
  String get historyUnavailable => 'Riwayat tidak tersedia untuk entri ini.';

  @override
  String get historyLoadFailed => 'Gagal memuat riwayat';

  @override
  String get historyRetryHint => 'Coba lagi sebentar.';

  @override
  String get historyRetry => 'Coba lagi';

  @override
  String get historyEmpty => 'Belum ada riwayat';

  @override
  String get historyEmptyHint =>
      'Perubahan yang diterapkan ke kata ini akan muncul di sini.';

  @override
  String historyByActor(String actor) {
    return 'Oleh $actor';
  }

  @override
  String get historyReason => 'Alasan';

  @override
  String get historyReviewerNote => 'Catatan reviewer';

  @override
  String get historyChanges => 'Perubahan';

  @override
  String get historyNoDetail => 'Tidak ada detail perubahan.';

  @override
  String historyBefore(String value) {
    return 'Sebelum: $value';
  }

  @override
  String historyAfter(String value) {
    return 'Sesudah: $value';
  }

  @override
  String get historyClose => 'Tutup';

  @override
  String get historyFieldLemma => 'Lemma';

  @override
  String get historyFieldNotes => 'Catatan';

  @override
  String get historyFieldDefinition => 'Definisi';

  @override
  String get historyFieldTranslation => 'Terjemahan';

  @override
  String get historyFieldMeaning => 'Makna';

  @override
  String get historyFieldExample => 'Contoh';

  @override
  String get historyFieldVariant => 'Variasi';

  @override
  String get historyFieldCategory => 'Kategori';

  @override
  String get historyFieldRelation => 'Relasi';

  @override
  String get historyFieldImage => 'Gambar';

  @override
  String get historyFieldPronunciation => 'Pengucapan';

  @override
  String get historyFieldWordType => 'Jenis kata';

  @override
  String get historyFieldWordClass => 'Kelas kata';

  @override
  String get historyFieldLanguage => 'Bahasa';

  @override
  String get historyFieldVerificationStatus => 'Status verifikasi';

  @override
  String get historyFieldStatus => 'Status';

  @override
  String get historyFieldSupport => 'Dukungan';

  @override
  String get historyFieldReason => 'Alasan';

  @override
  String get historyFieldCorrected => 'Dikoreksi';

  @override
  String get historyFieldCommaSeparated => 'Pisah koma';

  @override
  String get historyFieldCreated => 'Dibuat';

  @override
  String get historyFieldMergedOnCreate => 'Digabung saat buat';

  @override
  String get historyFieldMergedOnEdit => 'Digabung saat edit';

  @override
  String get historyFieldSelfApplied => 'Terapkan sendiri';

  @override
  String get historyFieldSourceId => 'ID sumber';

  @override
  String get historyFieldSplitOriginId => 'ID asal pisah';

  @override
  String get historyFieldMeaningId => 'ID makna';

  @override
  String get historyFieldMergedWordId => 'ID kata digabung';

  @override
  String get commonCancel => 'Batal';

  @override
  String get commonBack => 'Kembali';

  @override
  String get commonBackToTop => 'Kembali ke atas';

  @override
  String get commonRetry => 'Coba lagi';

  @override
  String get commonSave => 'Simpan';

  @override
  String get commonReject => 'Tolak';

  @override
  String get commonApprove => 'Setujui';

  @override
  String get commonSkip => 'Lewati';

  @override
  String get commonDone => 'Selesai';

  @override
  String get commonClose => 'Tutup';

  @override
  String get commonDelete => 'Hapus';

  @override
  String get commonYes => 'Ya';

  @override
  String get commonNo => 'Tidak';

  @override
  String get commonPrimary => 'Utama';

  @override
  String get commonEmptyField => 'Belum diisi';

  @override
  String get commonNoDetail => 'Tidak ada detail.';

  @override
  String get commonLoadFailed => 'Gagal memuat detail';

  @override
  String get commonForbiddenBody => 'Kamu tidak berwenang meninjau usulan.';

  @override
  String get commonForbiddenRole =>
      'Role tidak diizinkan mengakses endpoint ini';

  @override
  String get commonVerifierArea => 'Area Verifikator';

  @override
  String get commonReason => 'Alasan';

  @override
  String get commonPaste => 'Tempel';

  @override
  String get commonClipboardEmpty => 'Clipboard kosong';

  @override
  String get reviewEntityWord => 'Kata';

  @override
  String get reviewEntityPronunciation => 'Pelafalan';

  @override
  String get reviewEntityWordImage => 'Gambar';

  @override
  String get reviewEntityWordAudio => 'Audio';

  @override
  String get reviewEntityExample => 'Contoh kalimat';

  @override
  String get reviewEntityMeaning => 'Makna';

  @override
  String get reviewEntityOther => 'Usulan';

  @override
  String get reviewStatusPending => 'Menunggu';

  @override
  String get reviewStatusApproved => 'Disetujui';

  @override
  String get reviewStatusRejected => 'Ditolak';

  @override
  String get reviewStatusCorrected => 'Dikoreksi';

  @override
  String get reviewStatusReopened => 'Dibuka ulang';

  @override
  String get reviewStatusAll => 'Semua';

  @override
  String get reviewContributorFallback => 'Kontributor';

  @override
  String get reviewHomeStart => 'Mulai tinjau';

  @override
  String get reviewHomeContributionTitle => 'Ada usulan yang menunggu';

  @override
  String get reviewHomeContributionSubtitle =>
      'Antrean kontribusi untuk ditinjau';

  @override
  String get reviewHomeCompleteWordTitle => 'Perbaiki/lengkapi kata';

  @override
  String get reviewHomeCompleteWordSubtitle =>
      'Tambah makna, relasi, variasi penulisan, contoh, dan rekam pelafalan';

  @override
  String get reviewHomeSuggestionTitle => 'Usulan edit';

  @override
  String get reviewHomeSuggestionWaiting => 'Ada usulan edit yang menunggu';

  @override
  String get reviewHomeSuggestionSubtitle => 'Antrean usulan perubahan kata';

  @override
  String get reviewHomeDiscussionTitle => 'Tinjauan Diskusi';

  @override
  String get reviewHomeDiscussionWaiting => 'Ada diskusi yang menunggu';

  @override
  String get reviewHomeDiscussionSubtitle =>
      'Antrean Ruang Diskusi untuk ditinjau';

  @override
  String get reviewHomeSearchMissTitle => 'Pencarian kosong';

  @override
  String get reviewHomeSearchMissSubtitle =>
      'Tayangkan ke publik atau usulkan sendiri';

  @override
  String get reviewHomeHistoryTitle => 'Riwayat tinjauan';

  @override
  String get reviewHomeHistorySubtitle => 'Keputusan yang sudah kamu berikan';

  @override
  String get reviewHomeUsahaTitle => 'Usulan usaha';

  @override
  String get reviewHomeUsahaSubtitle => 'Antrean usaha menunggu tinjauan';

  @override
  String get reviewHomeUsahaWaiting => 'Ada usulan usaha yang menunggu';

  @override
  String get reviewHomePlaceTitle => 'Usulan wisata';

  @override
  String get reviewHomePlaceSubtitle => 'Antrean wisata menunggu tinjauan';

  @override
  String get reviewHomePlaceWaiting => 'Ada usulan wisata yang menunggu';

  @override
  String get reviewHomeCulinaryTitle => 'Usulan kuliner';

  @override
  String get reviewHomeCulinarySubtitle => 'Antrean kuliner menunggu tinjauan';

  @override
  String get reviewHomeCulinaryWaiting => 'Ada usulan kuliner yang menunggu';

  @override
  String get reviewHomeEventTitle => 'Usulan acara';

  @override
  String get reviewHomeEventSubtitle => 'Antrean acara menunggu tinjauan';

  @override
  String get reviewHomeEventWaiting => 'Ada usulan acara yang menunggu';

  @override
  String get reviewHomeLayananTitle => 'Usulan layanan publik';

  @override
  String get reviewHomeLayananSubtitle =>
      'Antrean layanan publik menunggu tinjauan';

  @override
  String get reviewHomeLayananWaiting =>
      'Ada usulan layanan publik yang menunggu';

  @override
  String get reviewHomeExploreTitle => 'Eksplorasi';

  @override
  String get reviewHomeExploreSubtitle =>
      'Wisata, usaha, kuliner, acara, dan layanan publik';

  @override
  String get reviewHomeExploreWaiting => 'Ada usulan eksplorasi yang menunggu';

  @override
  String get reviewQueueLoadFailed => 'Gagal memuat antrean';

  @override
  String get reviewQueueEmpty => 'Tidak ada usulan yang menunggu';

  @override
  String get reviewQueueEmptyHint =>
      'Usulan baru dari kontributor akan muncul di sini.';

  @override
  String get reviewQueueStart => 'Mulai tinjau';

  @override
  String reviewQueueStartCount(String count) {
    return 'Mulai tinjau ($count)';
  }

  @override
  String reviewQueueStartMore(String count) {
    return 'Mulai tinjau ($count+)';
  }

  @override
  String get reviewSkeletonProposalTitle => 'Usulan kata contoh';

  @override
  String get reviewSkeletonProposalMeta =>
      'Kata · kontributor · 21 Sep 2026 00:00';

  @override
  String get reviewSkeletonLemma => 'Lemma contoh';

  @override
  String get reviewSuggestionsTitle => 'Usulan edit';

  @override
  String get reviewSuggestionsLoadFailed => 'Gagal memuat usulan edit';

  @override
  String get reviewSuggestionsEmpty => 'Tidak ada usulan edit menunggu';

  @override
  String get reviewSuggestionDetailTitle => 'Detail usulan edit';

  @override
  String get reviewSuggestionRejectTitle => 'Tolak usulan';

  @override
  String get reviewSuggestionRejectBody =>
      'Berikan alasan penolakan untuk kontributor.';

  @override
  String get reviewSuggestionRejectedToast => 'Usulan ditolak';

  @override
  String get reviewSuggestionApprovedToast => 'Usulan disetujui';

  @override
  String reviewSuggestionFrom(String contributor, String date) {
    return 'Dari $contributor · $date';
  }

  @override
  String reviewSuggestionReason(String reason) {
    return 'Alasan: $reason';
  }

  @override
  String get reviewSuggestionComparison => 'Perbandingan';

  @override
  String get reviewSuggestionNoDiff => 'Tidak ada diff ringkas';

  @override
  String get reviewSuggestionApproveNote =>
      'Setujui akan mempromosikan semua gambar staging (ImageKit) ke GitHub. Sensor/tolak per gambar bila perlu.';

  @override
  String reviewSuggestionStatus(String status) {
    return 'Status: $status';
  }

  @override
  String get reviewSuggestionCurrentEmpty => 'Sekarang: (kosong)';

  @override
  String get reviewSuggestionProposedEmpty => 'Usulan: (kosong)';

  @override
  String reviewSuggestionCurrent(String value) {
    return 'Sekarang: $value';
  }

  @override
  String reviewSuggestionProposed(String value) {
    return 'Usulan: $value';
  }

  @override
  String get reviewSuggestionEntryType => 'Jenis entri';

  @override
  String reviewSuggestionMeaningIndex(String index) {
    return 'Makna $index';
  }

  @override
  String get reviewSuggestionMeaningNew => 'Makna baru';

  @override
  String get reviewSuggestionExampleTranslation => 'Arti contoh';

  @override
  String reviewSuggestionAdded(String value) {
    return '+ $value';
  }

  @override
  String reviewSuggestionRemoved(String value) {
    return '- $value';
  }

  @override
  String reviewSuggestionDiffCount(String label, String count) {
    return '$label: $count perubahan';
  }

  @override
  String reviewSuggestionDiffValue(String label, String value) {
    return '$label: $value';
  }

  @override
  String get reviewChangeHintLemma => 'lemma';

  @override
  String get reviewChangeHintNotes => 'catatan';

  @override
  String reviewChangeHintMeanings(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'makna ($countString)';
  }

  @override
  String reviewChangeHintExamples(int count) {
    return 'contoh ($count)';
  }

  @override
  String reviewChangeHintImages(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'gambar ($countString)';
  }

  @override
  String get reviewChangeHintFallback => 'Perubahan usulan';

  @override
  String get reviewHistoryTitle => 'Riwayat verifikasi';

  @override
  String get reviewHistoryLoadFailed => 'Gagal memuat riwayat';

  @override
  String get reviewHistoryEmpty => 'Belum ada keputusan verifikasi';

  @override
  String get reviewHistoryEmptyFiltered =>
      'Tidak ada keputusan dengan status ini';

  @override
  String get reviewHistoryDetailTitle => 'Detail keputusan';

  @override
  String get reviewHistoryDecisions => 'Riwayat keputusan';

  @override
  String get reviewHistoryReopenedToast => 'Keputusan dibuka ulang';

  @override
  String get reviewHistoryUnverifiedToast => 'Verifikasi kata dicabut';

  @override
  String get reviewHistoryReopenedNote =>
      'Usulan ini sedang dibuka ulang. Lanjut tinjau untuk memberi keputusan baru.';

  @override
  String get reviewHistoryReopenedHold =>
      'Buka ulang menahan item dari antrean global sampai ada keputusan baru. Cabut verifikasi membalik status kata.';

  @override
  String get reviewHistoryContinue => 'Lanjut tinjau';

  @override
  String get reviewHistoryProcessing => 'Memproses...';

  @override
  String get reviewHistoryReopen => 'Buka ulang';

  @override
  String get reviewHistoryUnverify => 'Cabut verifikasi';

  @override
  String get reviewHistorySkeletonMeta => 'Disetujui · 21 Sep 2026 00:00';

  @override
  String get reviewSessionQueueDone => 'Antrean selesai';

  @override
  String get reviewSessionSkipped => 'Dilewati.';

  @override
  String get reviewSessionEntityMissingSkipped => 'Usulan tanpa isi dilewati.';

  @override
  String get reviewSessionEntityMissingFlood =>
      'Banyak usulan tanpa isi. Kembali ke antrean dulu.';

  @override
  String get reviewSessionApprovedToast => 'Usulan disetujui';

  @override
  String get reviewSessionRejectedToast => 'Usulan ditolak';

  @override
  String get reviewSessionAlreadyProcessed => 'Usulan ini sudah diproses.';

  @override
  String get reviewSessionAccessDenied => 'Akses ditolak';

  @override
  String get reviewSessionSaveFailed => 'Gagal menyimpan keputusan';

  @override
  String get reviewSessionRestoreFailed => 'Gagal mengembalikan kartu.';

  @override
  String get reviewSessionRestoredToast => 'Kartu sebelumnya dikembalikan';

  @override
  String get reviewSessionCorrectionSavedPending =>
      'Koreksi disimpan. Usulan tetap menunggu.';

  @override
  String get reviewSessionCorrectionSavedClosed =>
      'Koreksi disimpan dan usulan ditutup.';

  @override
  String reviewSessionCounter(int position, int total) {
    final intl.NumberFormat positionNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String positionString = positionNumberFormat.format(position);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'Tinjau · $positionString/$totalString';
  }

  @override
  String reviewSessionCounterCorrect(int position, int total) {
    final intl.NumberFormat positionNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String positionString = positionNumberFormat.format(position);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'Koreksi · $positionString/$totalString';
  }

  @override
  String get reviewSessionVerifiedSelf =>
      'Kata ini sudah terverifikasi. Tombol Tutup hanya menutup antrean.';

  @override
  String reviewSessionVerifiedBy(String verifier) {
    return 'Kata ini sudah terverifikasi oleh @$verifier. Tombol Tutup hanya menutup antrean.';
  }

  @override
  String get reviewSessionCloseQueue => 'Tutup antrean';

  @override
  String get reviewSessionCloseQueueButton => 'Tutup';

  @override
  String get reviewSessionQueueClosedToast => 'Antrean ditutup';

  @override
  String get reviewSessionVerifierNote => 'Catatan verifikator';

  @override
  String get reviewSessionProposalInfo => 'Detail usulan';

  @override
  String get reviewSessionInfoKind => 'Jenis usulan';

  @override
  String get reviewSessionInfoContributor => 'Pengusul';

  @override
  String get reviewSessionInfoSubmitted => 'Dikirim';

  @override
  String get reviewSessionSkeletonTitle => 'Judul usulan contoh';

  @override
  String get reviewSessionEntryType => 'Jenis entri';

  @override
  String get reviewSessionSkeletonDate => '21 Sep 2026 00:00';

  @override
  String get reviewSessionSkeletonSection => 'Judul bagian preview';

  @override
  String get reviewSessionSkeletonBody =>
      'Isi ringkas usulan agar kerangka kartu mendekati layout asli saat loading.';

  @override
  String get reviewSessionSkeletonMeta => 'Baris meta tambahan untuk shimmer.';

  @override
  String get reviewSessionCorrect => 'Koreksi';

  @override
  String get reviewSessionBack => 'Kembali ke kartu sebelumnya';

  @override
  String get reviewSwipeApprove => 'Setujui';

  @override
  String get reviewSwipeReject => 'Tolak';

  @override
  String get reviewSwipeSkip => 'Lewati';

  @override
  String get reviewRejectReasonInaccurate => 'Kurang akurat';

  @override
  String get reviewRejectReasonSpelling => 'Ejaan atau penulisan salah';

  @override
  String get reviewRejectReasonDuplicate => 'Duplikat entri yang sudah ada';

  @override
  String get reviewRejectReasonIrrelevant => 'Tidak relevan';

  @override
  String get reviewRejectReasonMedia => 'Media (gambar/audio) tidak sesuai';

  @override
  String get reviewRejectReasonInappropriate => 'Konten tidak pantas';

  @override
  String get reviewRejectReasonIncomplete => 'Informasi kurang lengkap';

  @override
  String get reviewRejectReasonOther => 'Lainnya';

  @override
  String get reviewRejectSheetTitle => 'Tolak usulan';

  @override
  String get reviewRejectSheetBody =>
      'Pilih alasan agar kontributor tahu apa yang perlu diperbaiki.';

  @override
  String get reviewRejectReasonLabel => 'Alasan penolakan';

  @override
  String get reviewRejectReasonHint => 'Jelaskan alasan penolakan';

  @override
  String get reviewDiscussionQueueTitle => 'Tinjauan Diskusi';

  @override
  String get reviewDiscussionQueueLoadFailed => 'Gagal memuat antrean diskusi';

  @override
  String get reviewDiscussionQueueEmpty =>
      'Tidak ada diskusi menunggu tinjauan';

  @override
  String get reviewDiscussionDetailTitle => 'Tinjau diskusi';

  @override
  String get reviewDiscussionHasLink => 'Ada tautan';

  @override
  String get reviewDiscussionNoText => '(tanpa teks)';

  @override
  String get reviewDiscussionSkeletonExcerpt => 'Cuplikan diskusi contoh';

  @override
  String get reviewDiscussionSkeletonMeta => 'Pengirim · baru saja';

  @override
  String get reviewDiscussionApprovedToast => 'Diskusi disetujui dan tayang';

  @override
  String get reviewDiscussionRejectedToast => 'Diskusi ditolak';

  @override
  String get reviewDiscussionPhotosSafe => 'Pastikan semua foto aman';

  @override
  String reviewDiscussionApprovePhotos(
    int approved,
    int censored,
    int flagged,
  ) {
    final intl.NumberFormat approvedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String approvedString = approvedNumberFormat.format(approved);
    final intl.NumberFormat censoredNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String censoredString = censoredNumberFormat.format(censored);
    final intl.NumberFormat flaggedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String flaggedString = flaggedNumberFormat.format(flagged);

    return 'Kamu menyetujui $approvedString foto ($censoredString tersensor · $flaggedString ber-flag kekerasan).';
  }

  @override
  String get reviewDiscussionPhotoChecklist =>
      'Pastikan foto bukan NSFW, aman ditayangkan publik, data sensitif sudah disensor bila perlu, dan flag kekerasan sudah ditempel bila perlu.';

  @override
  String get reviewDiscussionConfirmCheck => 'Saya sudah memeriksa, setujui';

  @override
  String get reviewDiscussionRejectTitle => 'Tolak diskusi';

  @override
  String get reviewDiscussionRejectReasonRequired =>
      'Berikan alasan penolakan (wajib).';

  @override
  String get reviewDiscussionInvalidLink => 'Tautan tidak valid';

  @override
  String get reviewDiscussionCannotOpenLink => 'Tidak bisa membuka tautan';

  @override
  String get reviewDiscussionStagingImageMissing =>
      'URL gambar staging tidak tersedia';

  @override
  String reviewDiscussionAttachmentCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Lampiran gambar ($countString)';
  }

  @override
  String get reviewDiscussionTapPhotoFull =>
      'Ketuk foto untuk melihat ukuran penuh';

  @override
  String get reviewDiscussionEditCensor => 'Edit sensor';

  @override
  String get reviewDiscussionCensor => 'Sensor';

  @override
  String reviewDiscussionForceViolence(int index) {
    final intl.NumberFormat indexNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String indexString = indexNumberFormat.format(index);

    return 'Gambar $indexString: berisi kekerasan';
  }

  @override
  String get reviewDiscussionForceViolenceHint =>
      'Centang jika foto menunjukkan kekerasan';

  @override
  String reviewDiscussionForceViolenceLabel(int index) {
    final intl.NumberFormat indexNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String indexString = indexNumberFormat.format(index);

    return 'Gambar $indexString berisi kekerasan';
  }

  @override
  String get reviewDiscussionApprovePublish => 'Setujui & tayangkan';

  @override
  String reviewDiscussionStatus(String status) {
    return 'Status: $status';
  }

  @override
  String get reviewCensorTitle => 'Sensor gambar';

  @override
  String get reviewCensorLoadFailed =>
      'Gagal memuat gambar. Coba lagi dalam beberapa saat.';

  @override
  String get reviewCensorReadFailed => 'Gagal baca piksel';

  @override
  String get reviewCensorEmptyBody => 'Body kosong';

  @override
  String get reviewCensorExportFailed => 'Export gagal';

  @override
  String get reviewCensorSaveFailed => 'Gagal menyimpan hasil sensor';

  @override
  String get reviewCensorHint =>
      'Geser jari untuk menyensor. Mode: pixelate, blur, atau blok.';

  @override
  String get reviewCensorModePixelate => 'Pixelate';

  @override
  String get reviewCensorModeBlur => 'Blur';

  @override
  String get reviewCensorModeBlock => 'Blok';

  @override
  String get reviewCensorBrushSize => 'Ukuran kuas';

  @override
  String get reviewCensorApply => 'Terapkan sensor';

  @override
  String get reviewSearchMissTitle => 'Pencarian kosong';

  @override
  String get reviewSearchMissLoadFailed => 'Gagal memuat pencarian kosong';

  @override
  String get reviewSearchMissEmpty =>
      'Belum ada pencarian kosong yang belum terjawab. Warga yang mencari kata belum ada akar yang cocok.';

  @override
  String get reviewSearchMissSwipeHint =>
      'Kanan tayang · kiri singkirkan · atas lewati - atau ketuk kartu untuk mengusulkan.';

  @override
  String get reviewSearchMissPublish => 'Tayang';

  @override
  String get reviewSearchMissDismiss => 'Singkirkan';

  @override
  String get reviewSearchMissDone =>
      'Selesai - semua pencarian kosong sudah ditangani.';

  @override
  String get reviewSearchMissReload => 'Muat ulang';

  @override
  String get reviewSearchMissCorrect => 'Koreksi term';

  @override
  String get reviewSearchMissCorrectHint =>
      'Perbaiki salah ketik warga sebelum ditayangkan.';

  @override
  String get reviewSearchMissTerm => 'Term';

  @override
  String reviewSearchMissCorrectedToast(String term) {
    return '\"$term\" dikoreksi';
  }

  @override
  String reviewSearchMissPublishedToast(String term) {
    return '\"$term\" tayang di beranda publik';
  }

  @override
  String reviewSearchMissSkippedToast(String term) {
    return '\"$term\" sudah tayang - dilewati';
  }

  @override
  String get reviewSearchMissDirectionIdSbs => 'Indonesia → Sambas';

  @override
  String get reviewSearchMissDirectionSbsId => 'Sambas → Indonesia';

  @override
  String reviewSearchMissDirectionHits(Object count, Object direction) {
    return '$direction · $count× dicari';
  }

  @override
  String reviewSearchMissHits(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString dicari';
  }

  @override
  String get reviewSearchMissNotPublished => 'belum tayang';

  @override
  String get reviewSearchMissTapToSuggest =>
      'Ketuk untuk mengusulkan kata ini.';

  @override
  String get reviewPreviewAudioProposal => 'Audio usulan';

  @override
  String get reviewPreviewTapToRead => 'Ketuk untuk baca selengkapnya';

  @override
  String get reviewPreviewNoMeaning => 'Tidak ada makna.';

  @override
  String get reviewPreviewProposedWord => 'Kata yang diusulkan';

  @override
  String get reviewPreviewCompleteness => 'Kelengkapan';

  @override
  String get reviewPreviewSynonyms => 'Sinonim';

  @override
  String get reviewPreviewAntonyms => 'Antonim';

  @override
  String get reviewPreviewVariants => 'Variasi';

  @override
  String reviewPreviewTranslation(String text) {
    return 'Terjemahan: $text';
  }

  @override
  String get reviewPreviewProposedImage => 'Gambar yang diusulkan';

  @override
  String reviewPreviewForWord(String lemma) {
    return 'Untuk kata “$lemma”';
  }

  @override
  String get reviewPreviewImageUrlMissing => 'URL gambar tidak tersedia.';

  @override
  String get reviewPreviewTapToEnlarge => 'Ketuk untuk perbesar';

  @override
  String get reviewPreviewAltText => 'Alt text';

  @override
  String get reviewPreviewAudioFileMissing => 'File audio tidak tersedia.';

  @override
  String get reviewPreviewDurasi => 'Durasi';

  @override
  String get reviewPreviewUkuran => 'Ukuran';

  @override
  String get reviewPreviewTipe => 'Tipe';

  @override
  String get reviewPreviewProposedPronunciation => 'Pelafalan yang diusulkan';

  @override
  String reviewPreviewNotation(String notation) {
    return 'Notasi: $notation';
  }

  @override
  String get reviewPreviewEntityMissing =>
      'Isi usulan tidak bisa dimuat. Lewati kartu ini atau coba lagi nanti.';

  @override
  String get reviewPreviewProposedMeaning => 'Makna yang diusulkan';

  @override
  String get reviewPreviewSourceOfMeaning => 'Sumber makna';

  @override
  String get reviewPreviewTranslationSection => 'Terjemahan';

  @override
  String get reviewPreviewTranslationEmptyDeliberate =>
      'Kontributor sengaja tidak mengisi terjemahan.';

  @override
  String get reviewPreviewTranslationMarkedEmpty =>
      'Ditandai ada terjemahan, tetapi belum diisi.';

  @override
  String get reviewPreviewTranslationNone => 'Belum ada terjemahan.';

  @override
  String get reviewPreviewProposedExample => 'Contoh kalimat yang diusulkan';

  @override
  String get reviewPreviewSambasSentence => 'Kalimat sambas';

  @override
  String get reviewPreviewTranslationSentence => 'Kalimat terjemahan';

  @override
  String get reviewPreviewSourceType => 'Jenis sumber';

  @override
  String get reviewPreviewProposalContent => 'Isi usulan';

  @override
  String get reviewPreviewDetailLabel => 'Detail';

  @override
  String get reviewPreviewPlayRecording => 'Putar rekaman';

  @override
  String get reviewPreviewPlayFailed => 'Gagal memutar - ketuk lagi';

  @override
  String get reviewPreviewPlaying => 'Sedang diputar';

  @override
  String get reviewPreviewTapToListen => 'Ketuk untuk mendengar';

  @override
  String get reviewPreviewFieldValue => 'Nilai';

  @override
  String get reviewPreviewFieldUrlAudio => 'URL audio';

  @override
  String get reviewPreviewFieldUrl => 'URL';

  @override
  String get reviewPreviewFieldSpeech => 'Penutur';

  @override
  String get reviewPreviewFieldAlt => 'Teks alternatif';

  @override
  String reviewPreviewDurationSec(int sec) {
    final intl.NumberFormat secNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String secString = secNumberFormat.format(sec);

    return '$secString dtk';
  }

  @override
  String reviewPreviewDurationMin(int min) {
    final intl.NumberFormat minNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String minString = minNumberFormat.format(min);

    return '$minString m';
  }

  @override
  String reviewPreviewDurationMinSec(int min, int rem) {
    final intl.NumberFormat minNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String minString = minNumberFormat.format(min);
    final intl.NumberFormat remNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String remString = remNumberFormat.format(rem);

    return '$minString m $remString dtk';
  }

  @override
  String reviewPreviewBytesB(int bytes) {
    final intl.NumberFormat bytesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String bytesString = bytesNumberFormat.format(bytes);

    return '$bytesString B';
  }

  @override
  String reviewPreviewBytesKb(String value) {
    return '$value KB';
  }

  @override
  String reviewPreviewBytesMb(String value) {
    return '$value MB';
  }

  @override
  String reviewMeaningNumber(int index) {
    final intl.NumberFormat indexNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String indexString = indexNumberFormat.format(index);

    return 'Makna $indexString';
  }

  @override
  String get reviewMeaningSwapDefinition => 'Tukar definisi dan terjemahan';

  @override
  String reviewMeaningDelete(int index) {
    final intl.NumberFormat indexNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String indexString = indexNumberFormat.format(index);

    return 'Hapus makna $indexString';
  }

  @override
  String get reviewMeaningWordClassRequired => 'Kelas kata wajib dipilih';

  @override
  String get reviewMeaningExampleSection => 'Contoh kalimat';

  @override
  String get reviewMeaningAddExample => 'Tambah contoh';

  @override
  String get reviewMeaningExampleSambas => 'Kalimat Sambas';

  @override
  String get reviewMeaningExampleTranslation => 'Terjemahan (opsional)';

  @override
  String get reviewMeaningDeleteExample => 'Hapus contoh';

  @override
  String get reviewMeaningPickWordClass => 'Pilih kelas kata';

  @override
  String get reviewExtrasSynonymsAntonyms => 'Sinonim & antonim';

  @override
  String get reviewExtrasSynonyms => 'Sinonim';

  @override
  String get reviewExtrasAntonyms => 'Antonim';

  @override
  String reviewExtrasTypeCount(String label, int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$label ($countString)';
  }

  @override
  String get reviewExtrasNoSynonym =>
      'Belum ada sinonim. Cari kata di bawah untuk menambah.';

  @override
  String get reviewExtrasNoAntonym =>
      'Belum ada antonim. Cari kata di bawah untuk menambah.';

  @override
  String reviewExtrasRemoveRelation(String lemma) {
    return 'Hapus $lemma';
  }

  @override
  String get reviewExtrasSearchWord => 'Cari kata yang sudah ada...';

  @override
  String get reviewExtrasMinChars => 'Ketik minimal 2 huruf.';

  @override
  String get reviewExtrasWordNotFound =>
      'Kata tidak ditemukan. Hanya kata yang sudah ada di kamus yang bisa dipilih.';

  @override
  String get reviewVariantTitle => 'Variasi penulisan';

  @override
  String reviewVariantHint(String lemma) {
    return 'Ejaan lain untuk \"$lemma\".';
  }

  @override
  String reviewVariantRemove(String form) {
    return 'Hapus $form';
  }

  @override
  String get reviewVariantAddHint => 'Tulis variasi, mis. klintiak';

  @override
  String get reviewVariantAdd => 'Tambah';

  @override
  String get reviewVariantSameAsLemma =>
      'Variasi tidak boleh sama dengan lemma';

  @override
  String get reviewVariantDuplicate => 'Variasi ini sudah ada';

  @override
  String reviewVariantMax(int max) {
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'Maksimal $maxString variasi';
  }

  @override
  String get reviewExtrasNoItems => 'Belum ada';

  @override
  String get reviewCorrectNotation => 'Notasi';

  @override
  String get reviewCorrectPronunciation => 'Pelafalan';

  @override
  String get reviewCorrectAudioUrl => 'URL audio';

  @override
  String get reviewCorrectSpeaker => 'Penutur';

  @override
  String get reviewCorrectImageUrl => 'URL gambar';

  @override
  String get reviewCorrectAltText => 'Teks alternatif';

  @override
  String get reviewCorrectSambasSentence => 'Kalimat sambas';

  @override
  String get reviewCorrectTranslationSentence => 'Kalimat terjemahan';

  @override
  String get reviewCorrectSourceType => 'Jenis sumber';

  @override
  String get reviewCorrectNotesOptional => 'Catatan (opsional)';

  @override
  String get reviewCorrectPublishVerify => 'Langsung terbitkan dan verifikasi';

  @override
  String get reviewCorrectProcessing => 'Memproses...';

  @override
  String get reviewCorrectSavePublish => 'Simpan dan terbitkan';

  @override
  String get reviewCorrectSavePending => 'Simpan, tetap menunggu';

  @override
  String get reviewCorrectCancel => 'Batal koreksi';

  @override
  String get reviewCorrectPolitenessConflict =>
      'Halus dan Kasar tidak bisa dipilih bersamaan';

  @override
  String get reviewCorrectRegister => 'Register';

  @override
  String get reviewCorrectRegisterHint =>
      'Gaya atau pantangan berbahasa. Halus dan Kasar tidak bisa bersamaan.';

  @override
  String get reviewCorrectWarning => 'Peringatan';

  @override
  String get reviewCorrectWarningHint => 'Sensitivitas isi makna.';

  @override
  String get reviewCorrectAddMeaning => 'Tambah makna';

  @override
  String get reviewCorrectAddPronunciation => 'Rekam pelafalan';

  @override
  String get reviewCorrectPronunciationAutoSave =>
      'Langsung tersimpan, tidak menunggu tombol Simpan';

  @override
  String reviewCorrectPronunciationRecorded(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString rekaman baru terkirim';
  }

  @override
  String reviewCorrectSynonymCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString sinonim';
  }

  @override
  String reviewCorrectAntonymCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString antonim';
  }

  @override
  String get reviewCorrectLanguageUnknown => 'Bahasa kata tidak diketahui';

  @override
  String get reviewCorrectWordClassLoadFailed => 'Gagal memuat kelas kata';

  @override
  String get reviewCorrectMeaningPayloadMissing =>
      'Payload makna tidak memuat definisi atau terjemahan.';

  @override
  String get reviewCorrectKbbiHint =>
      'Tekan icon buku untuk mencari definisi di KBBI';

  @override
  String reviewCorrectCarriedTranslations(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Terjemahan lain milik makna ini ($countString) ikut tersimpan tanpa diubah.';
  }

  @override
  String get reviewCorrectDefinitionFromKbbi => 'Definisi diisi dari KBBI';

  @override
  String get reviewCorrectWordType => 'Jenis entri';

  @override
  String get reviewWordTypeGeneral => 'Umum';

  @override
  String get reviewWordTypeWord => 'Kata';

  @override
  String get reviewWordTypeIdiom => 'Idiom';

  @override
  String get reviewWordTypeProverb => 'Peribahasa';

  @override
  String get reviewWordTypeExpression => 'Ungkapan';

  @override
  String get reviewInlineTypeLocked => 'Jenis tidak bisa diubah';

  @override
  String get reviewInlineTypeLockedHint =>
      'has_component hanya untuk entri idiom/peribahasa/ungkapan';

  @override
  String get reviewPendingNotFound =>
      'Tidak ada usulan yang menunggu untuk kata ini.';

  @override
  String get reviewRepoQueueLoadFailed => 'Gagal memuat antrean review';

  @override
  String get reviewRepoSuggestionDetailLoadFailed =>
      'Gagal memuat detail usulan';

  @override
  String get reviewRepoReopenFailed => 'Gagal membuka ulang keputusan';

  @override
  String get reviewRepoSkipFailed => 'Gagal melewati usulan';

  @override
  String get reviewRepoRestoreFailed => 'Gagal mengembalikan usulan';

  @override
  String get reviewRepoUnverifyFailed => 'Gagal mencabut verifikasi kata';

  @override
  String get reviewRepoVerifyMeaningFailed => 'Gagal memverifikasi makna';

  @override
  String get reviewRepoDecisionSaveFailed => 'Gagal menyimpan keputusan';

  @override
  String get reviewRepoSearchMissLoadFailed => 'Gagal memuat pencarian kosong';

  @override
  String get reviewRepoSearchMissPublishFailed => 'Gagal mengubah tayang';

  @override
  String get reviewRepoSearchMissCorrectFailed => 'Gagal mengoreksi term';

  @override
  String get reviewRepoSearchMissDismissFailed => 'Gagal menyingkirkan';

  @override
  String get reviewRepoSearchMissSkipFailed => 'Gagal melewati';

  @override
  String get reviewRepoSuggestionsLoadFailed =>
      'Gagal memuat antrean usulan edit';

  @override
  String get reviewRepoSuggestionLoadFailed =>
      'Gagal memuat detail usulan edit';

  @override
  String get reviewRepoSuggestionApproveFailed => 'Gagal menyetujui usulan';

  @override
  String get reviewRepoSuggestionRejectFailed => 'Gagal menolak usulan';

  @override
  String get reviewSuggestionCorrectButton => 'Koreksi';

  @override
  String get reviewSuggestionCorrectCta => 'Simpan koreksi';

  @override
  String get reviewSuggestionCorrectedToast =>
      'Koreksi disimpan dan diterapkan';

  @override
  String get reviewRepoSuggestionCorrectFailed =>
      'Gagal menyimpan koreksi usulan';

  @override
  String get reviewExploreLoadFailed => 'Gagal memuat usulan eksplorasi';

  @override
  String get reviewExploreApproveFailed => 'Gagal menyetujui usulan eksplorasi';

  @override
  String get reviewExploreRejectFailed => 'Gagal menolak usulan eksplorasi';

  @override
  String get reviewExploreRevisionFailed => 'Gagal meminta revisi usulan';

  @override
  String get reviewExploreRevisionUnsupported =>
      'Usulan ini tidak mendukung minta revisi';

  @override
  String get reviewExploreUsahaListTitle => 'Usulan usaha';

  @override
  String get reviewExplorePlaceListTitle => 'Usulan wisata';

  @override
  String get reviewExploreCulinaryListTitle => 'Usulan kuliner';

  @override
  String get reviewExploreEventListTitle => 'Usulan acara';

  @override
  String get reviewExploreEventSearchHint => 'Cari nama atau lokasi';

  @override
  String get reviewExploreEventTabPeriksa => 'Periksa';

  @override
  String get reviewExploreEventTabRiwayat => 'Riwayat';

  @override
  String get reviewExploreLayananListTitle => 'Usulan layanan publik';

  @override
  String get reviewExploreEmpty => 'Tidak ada usulan menunggu';

  @override
  String get reviewExploreDetailTitle => 'Detail usulan';

  @override
  String get reviewExploreApprovedToast => 'Usulan disetujui';

  @override
  String get reviewExploreRejectedToast => 'Usulan ditolak';

  @override
  String get reviewExploreRevisionToast => 'Revisi diminta';

  @override
  String get reviewExploreRequestRevision => 'Minta revisi';

  @override
  String get reviewExploreRevisionSheetTitle => 'Minta revisi';

  @override
  String get reviewExploreRevisionSheetBody =>
      'Tulis catatan untuk pengusul supaya bisa diperbaiki.';

  @override
  String get reviewExploreRevisionNoteLabel => 'Catatan revisi';

  @override
  String get reviewExploreRevisionNoteHint => 'Minimal 3 karakter';

  @override
  String get reviewExploreRevisionSubmit => 'Kirim permintaan';

  @override
  String get reviewExploreRejectSheetTitle => 'Tolak usulan';

  @override
  String get reviewExploreRejectSheetBody =>
      'Pilih alasan penolakan untuk pengusul.';

  @override
  String get reviewExploreRejectOtherNoteLabel => 'Alasan lain';

  @override
  String get reviewExploreRejectOtherNoteHint => 'Jelaskan singkat';

  @override
  String get reviewExploreRejectOther => 'Alasan lain';

  @override
  String get reviewExploreRejectUsahaDuplicate =>
      'Usaha serupa sudah terdaftar';

  @override
  String get reviewExploreRejectUsahaIncomplete => 'Informasi belum lengkap';

  @override
  String get reviewExploreRejectUsahaInvalid => 'Data tidak valid';

  @override
  String get reviewExploreRejectUsahaNotOwner => 'Bukan pengelola sah';

  @override
  String get reviewExploreRejectUsahaStale =>
      'Data sudah berubah, perlu ajukan ulang';

  @override
  String get reviewExploreRejectUsahaViolation => 'Melanggar ketentuan';

  @override
  String get reviewExploreRejectPlaceNotSuitable =>
      'Tidak layak sebagai tempat wisata';

  @override
  String get reviewExploreRejectPlaceDuplicate =>
      'Sama dengan tempat yang sudah terdaftar';

  @override
  String get reviewExploreRejectPlaceInaccurate =>
      'Data atau lokasi tidak akurat';

  @override
  String get reviewExploreRejectEventNotSuitable => 'Tidak layak sebagai acara';

  @override
  String get reviewExploreRejectEventDuplicate =>
      'Sama dengan acara yang sudah terdaftar';

  @override
  String get reviewExploreRejectEventInaccurate =>
      'Data atau jadwal tidak akurat';

  @override
  String get reviewExploreRejectEventPast => 'Acara sudah lewat';

  @override
  String get reviewExploreRejectCulinaryDuplicate =>
      'Kuliner atau tempat serupa sudah terdaftar';

  @override
  String get reviewExploreRejectCulinaryIncomplete => 'Informasi belum lengkap';

  @override
  String get reviewExploreRejectCulinaryInvalid => 'Data tidak valid';

  @override
  String get reviewExploreRejectCulinaryUnverifiable =>
      'Belum bisa diverifikasi';

  @override
  String get reviewExploreRejectCulinaryAttribution =>
      'Atribusi gambar belum lengkap';

  @override
  String get reviewExploreRejectCulinaryStale =>
      'Data sudah berubah, perlu ajukan ulang';

  @override
  String get reviewExploreRejectCulinaryViolation => 'Melanggar ketentuan';

  @override
  String get reviewExploreRejectLayananInvalidPhone =>
      'Nomor telepon tidak valid';

  @override
  String get reviewExploreRejectLayananWrongRegion => 'Wilayah tidak sesuai';

  @override
  String get reviewExploreRejectLayananDuplicate =>
      'Layanan serupa sudah terdaftar';

  @override
  String get reviewExploreKindGeneric => 'Usulan';

  @override
  String get reviewExploreUsahaKindNew => 'Usulan usaha baru';

  @override
  String get reviewExploreUsahaKindProfile => 'Perubahan profil';

  @override
  String get reviewExploreUsahaKindItemAdd => 'Tambah item katalog';

  @override
  String get reviewExploreUsahaKindItemEdit => 'Ubah item katalog';

  @override
  String get reviewExploreUsahaKindItemDelete => 'Hapus item katalog';

  @override
  String get reviewExploreUsahaKindOperational => 'Status operasional';

  @override
  String get reviewExploreUsahaKindArchive => 'Minta arsip';

  @override
  String get reviewExploreUsahaKindRestore => 'Minta tayang lagi';

  @override
  String get reviewExploreCulinaryKindNewCuisine => 'Usulan kuliner baru';

  @override
  String get reviewExploreCulinaryKindNewPlace => 'Usulan usaha baru';

  @override
  String get reviewExploreCulinaryKindLink => 'Hubungan kuliner-tempat';

  @override
  String get reviewExploreCulinaryKindCuisineEdit => 'Perbaikan data kuliner';

  @override
  String get reviewExploreCulinaryKindPlaceEdit => 'Perbaikan data usaha';

  @override
  String get reviewExploreCulinaryKindLinkEdit => 'Ubah ketersediaan relasi';

  @override
  String get reviewExploreCulinaryKindPlaceOperational =>
      'Status operasional usaha';

  @override
  String get reviewExploreCulinaryKindArchive => 'Minta arsip';

  @override
  String get reviewExploreCulinaryKindRestore => 'Minta tayang lagi';

  @override
  String get reviewExplorePlaceKindNew => 'Usulan wisata baru';

  @override
  String get reviewExploreEventKindNew => 'Usulan acara baru';

  @override
  String get reviewExploreLayananKindNew => 'Usulan layanan baru';

  @override
  String get reviewExploreLayananKindEdit => 'Perbaikan data layanan';

  @override
  String reviewExploreMetaKindDate(String kind, String date) {
    return '$kind · $date';
  }

  @override
  String get reviewExploreWantsClaim => 'Pengusul ingin klaim kepemilikan';

  @override
  String get reviewExploreFieldsLabel => 'Field diubah';

  @override
  String get reviewExplorePayloadSection => 'Isi usulan';

  @override
  String get reviewExploreImagesSection => 'Gambar';

  @override
  String get reviewExploreProcessing => 'Memproses…';

  @override
  String get reviewCorrectKindLabel => 'Ubah jenis atau kelas kata';

  @override
  String reviewSearchMissHitsText(String value) {
    return '$value dicari';
  }

  @override
  String get reviewSearchMissVisibleSuffix => 'tayang';

  @override
  String reviewSearchMissDirectionHitsFull(
    String direction,
    int count,
    String status,
  ) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$direction · $countString× dicari · $status';
  }

  @override
  String get dictUsageKasar => 'Kasar';

  @override
  String get dictUsageTabu => 'Tabu';

  @override
  String get dictUsageInformal => 'Informal';

  @override
  String get dictUsageHalus => 'Halus';

  @override
  String get dictUsageSeksual => 'Seksual';

  @override
  String get dictUsageDiskriminatif => 'Diskriminatif';

  @override
  String get dictWordTypeWord => 'Kata';

  @override
  String get dictWordTypeIdiom => 'Idiom';

  @override
  String get dictWordTypeProverb => 'Peribahasa';

  @override
  String get dictWordTypeExpression => 'Ungkapan';

  @override
  String get dictRelationSynonym => 'Sinonim';

  @override
  String get dictRelationAntonym => 'Antonim';

  @override
  String get dictRelationComponent => 'Komponen';

  @override
  String get dictRelationSeeAlso => 'Lihat juga';

  @override
  String get dictRelationDerivedFrom => 'Diturunkan dari';

  @override
  String get dictRelationVariantOf => 'Variasi dari';

  @override
  String get dictRelationNonstandardOf => 'Bentuk tidak baku dari';

  @override
  String get dictAppearsDerivedFrom => 'Kata turunan';

  @override
  String get dictAppearsVariantOf => 'Variasi bentuk';

  @override
  String get dictAppearsNonstandardOf => 'Bentuk tidak baku';

  @override
  String get dictAppearsHasComponent => 'Muncul dalam';

  @override
  String get dictVariantAlternative => 'Variasi penulisan';

  @override
  String get dictVariantInflection => 'Fleksi';

  @override
  String get dictVariantDerivation => 'Derivasi';

  @override
  String get dictVariantReduplication => 'Reduplikasi';

  @override
  String dictAttributionCreatedBy(String name) {
    return 'Diusulkan oleh $name';
  }

  @override
  String dictAttributionVerifiedBy(String name) {
    return 'Diverifikasi oleh $name';
  }

  @override
  String dictAttributionCreatedAndVerifiedBy(String name) {
    return 'Diusulkan dan diverifikasi oleh $name';
  }

  @override
  String get dictSpeakerAnonymous => 'Anonim';

  @override
  String get dictCopiedWord => 'Teks kata disalin';

  @override
  String get dictCopiedMeaning => 'Makna disalin';

  @override
  String get dictSearchHint => 'Cari kata Sambas...';

  @override
  String get dictSearchChip => 'Cari\nKata';

  @override
  String get dictAZ => 'Indeks\nA-Z';

  @override
  String get dictProposeChip => 'Tambah\nKata';

  @override
  String get dictDiscussionChip => 'Ruang\nDiskusi';

  @override
  String get dictDiscussionUnreadSemantics => 'Diskusi, ada chat baru';

  @override
  String dictDiscussionMentionSemantics(int count) {
    return 'Diskusi, $count pesan untukmu';
  }

  @override
  String get dictProposeWord => 'Usul kata baru';

  @override
  String get dictDiscussion => 'Ruang Diskusi';

  @override
  String get dictDiscussionSubtitle =>
      'Tanya arti atau bahas kata Sambas bareng warga';

  @override
  String get dictRecentActivity => 'Aktivitas terbaru';

  @override
  String get dictNoActivity => 'Belum ada aktivitas.';

  @override
  String get dictActivitySkeletonLine => 'aktivitas singkat satu baris';

  @override
  String get dictCitizenFallback => 'Warga Sambas';

  @override
  String dictLetterTitle(String letter) {
    return 'Huruf $letter';
  }

  @override
  String dictLetterSubtitle(String letter) {
    return 'Kata yang dimulai dengan huruf $letter.';
  }

  @override
  String dictLetterEmpty(String letter) {
    return 'Belum ada kata untuk huruf $letter.';
  }

  @override
  String get dictSeeAllWords => 'Lihat semua kata';

  @override
  String get dictSkeletonWord => 'kata Sambas contoh';

  @override
  String get dictLoading => 'Memuat...';

  @override
  String get dictMicPermissionTooltip =>
      'Izin mikrofon diperlukan untuk merekam pelafalan';

  @override
  String get dictMicPermissionTitle => 'Izin mikrofon';

  @override
  String get dictMicHeroTitle => 'Rekam pelafalan butuh akses mikrofon';

  @override
  String get dictMicHeroBody =>
      'Sebelum merekam, SambasKu meminta izin mikrofon. Ini hanya dipakai untuk fitur pelafalan - bukan untuk menyadap atau merekam di latar belakang.';

  @override
  String get dictMicFactsTitle => 'Yang perlu kamu tahu';

  @override
  String get dictMicFactRequiredTitle => 'Izin mikrofon wajib';

  @override
  String get dictMicFactRequiredBody =>
      'Tanpa izin, tombol rekam tidak bisa mulai. Kamu bisa mencabut izin kapan saja di Pengaturan perangkat.';

  @override
  String get dictMicFactDurationTitle => 'Maksimal 60 detik';

  @override
  String get dictMicFactDurationBody =>
      'Cukup untuk lemma atau contoh kalimat. Format suara AAC/m4a - tanpa video.';

  @override
  String get dictMicFactReviewTitle => 'Ditinjau sebelum tayang';

  @override
  String get dictMicFactReviewBody =>
      'Rekaman dikirim ke server SambasKu dan masuk antrean review. Nama penutur opsional - boleh kirim tanpa nama.';

  @override
  String get dictMicFactOnlyRecordTitle => 'Hanya saat kamu merekam';

  @override
  String get dictMicFactOnlyRecordBody =>
      'Mikrofon aktif hanya selama sesi rekam di layar ini. Tidak merekam diam-diam.';

  @override
  String get dictMicRequesting => 'Meminta izin...';

  @override
  String get dictMicGrant => 'Lanjutkan & izinkan mikrofon';

  @override
  String get dictMicLater => 'Nanti saja';

  @override
  String get dictCompleteTitle => 'Lengkapi kata';

  @override
  String get dictCompleteSubtitle =>
      'Pilih kata untuk ditambah maknanya, sinonim atau antonimnya, variasi penulisannya, contoh kalimatnya, tulis pelafalannya, atau rekam pelafalannya.';

  @override
  String get dictCompleteHint => 'Cari kata Sambas...';

  @override
  String get dictCompleteMinChars =>
      'Ketik minimal 2 huruf untuk mencari kata.';

  @override
  String dictCompleteNoMatch(String query) {
    return 'Tidak ada kata yang cocok dengan \"$query\".';
  }

  @override
  String get dictDetailTitle => 'Detail kata';

  @override
  String get dictChangeHistory => 'Riwayat perubahan';

  @override
  String get dictWordNotFound => 'Kata tidak ditemukan';

  @override
  String get dictPendingCheck => 'Menunggu pengecekan';

  @override
  String get dictUnverifiedWarning =>
      'Kata ini belum dicek tim SambasKu, jadi makna atau terjemahannya bisa saja kurang pas';

  @override
  String get dictReview => 'Tinjau';

  @override
  String get dictImageUnderReview => 'Gambar sedang dalam peninjauan.';

  @override
  String get dictLoginToReportPhoto => 'Masuk dulu untuk melaporkan foto';

  @override
  String get dictPhotoReportSent =>
      'Laporan terkirim. Foto tetap tayang sampai ditinjau.';

  @override
  String get dictSeeVerifiers => 'Lihat verifikator';

  @override
  String get dictLemmaTrustVerified => 'Terverifikasi';

  @override
  String get dictLemmaTrustPartial => 'Sebagian dicek';

  @override
  String get dictMeaningVerified => 'Makna terverifikasi';

  @override
  String get dictMeaningPendingCheck => 'Makna menunggu pengecekan';

  @override
  String dictPronunciationLine(String notation, String value) {
    return '$notation $value';
  }

  @override
  String get dictVariantsTitle => 'Variasi penulisan';

  @override
  String get dictVariantsAndDerived => 'Variasi & bentuk turunan';

  @override
  String get dictAppearsIn => 'Muncul dalam';

  @override
  String get dictRelatedMeanings => 'Makna terkait';

  @override
  String get dictImagePendingReview => 'Gambar menunggu tinjauan';

  @override
  String get dictViolenceImage =>
      'Foto berisi kekerasan, ketuk untuk menampilkan';

  @override
  String get dictImagePreview => 'Pratinjau gambar';

  @override
  String dictImageCounter(int index, int total) {
    final intl.NumberFormat indexNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String indexString = indexNumberFormat.format(index);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$indexString/$totalString';
  }

  @override
  String get dictLoginToSave => 'Masuk dulu untuk menyimpan kata';

  @override
  String get dictShareLink => 'Bagikan tautan';

  @override
  String get dictShareLinkSubtitle =>
      'Kirim link detail kata ke WhatsApp, grup, dan aplikasi lain';

  @override
  String get dictShareCard => 'Bagikan kartu';

  @override
  String get dictShareCardSubtitle =>
      'Buat kartu untuk cerita IG, WhatsApp, dan lainnya';

  @override
  String get dictActionShare => 'Bagikan';

  @override
  String get dictActionSuggest => 'Usulkan';

  @override
  String get dictActionReport => 'Lapor';

  @override
  String get dictActionMore => 'Lainnya';

  @override
  String get dictWordActionsTitle => 'Aksi';

  @override
  String get dictSuggestEditSubtitle =>
      'Usulkan perbaikan lemma, makna, atau contoh';

  @override
  String dictPhotoCountBadge(int count) {
    return '$count';
  }

  @override
  String get dictLoginToSuggest => 'Masuk dulu untuk mengusulkan perubahan';

  @override
  String get dictReportEntry => 'Laporkan entri';

  @override
  String get dictReportEntrySubtitle =>
      'Untuk entri yang tidak layak tayang, bukan perbaikan isi';

  @override
  String get dictLoginToReportEntry => 'Masuk dulu untuk melaporkan entri';

  @override
  String get dictEntryReportSent =>
      'Laporan terkirim. Entri tetap tayang sampai ditinjau.';

  @override
  String get dictReportPhoto => 'Laporkan foto';

  @override
  String get dictReportPhotoSubtitle =>
      'Foto bermasalah ditandai agar orang lain harus ketuk dulu sebelum melihat';

  @override
  String get dictPhotoReportThanks => 'Laporan foto terkirim. Terima kasih.';

  @override
  String get dictMostSupported => 'Paling didukung';

  @override
  String get dictTopSupportedChip => 'Top';

  @override
  String dictContributionBy(String name) {
    return 'oleh $name';
  }

  @override
  String get dictNoTranslation => 'Belum ada terjemahan';

  @override
  String get dictExampleAudio => 'Audio contoh';

  @override
  String get dictCopyMeaning => 'Salin makna';

  @override
  String get dictSuggestMeaning => 'Usulkan perubahan';

  @override
  String get dictSuggestMeaningSubtitle =>
      'Makna ini langsung terpilih di form usulan';

  @override
  String get dictMeaningActionsTitle => 'Aksi makna';

  @override
  String get dictReportMeaning => 'Laporkan makna';

  @override
  String get dictReportMeaningSubtitle => 'Kirim ke antrean verifikator';

  @override
  String get dictDeleteMeaning => 'Hapus makna';

  @override
  String get dictDeleteMeaningSubtitle =>
      'Langsung hilangkan makna ini dari entri';

  @override
  String get dictDeleteMeaningConfirmTitle => 'Hapus makna ini?';

  @override
  String get dictDeleteMeaningConfirmBody =>
      'Makna akan dihapus dari entri. Tindakan ini untuk makna yang kurang sesuai.';

  @override
  String get dictDeleteMeaningConfirm => 'Hapus';

  @override
  String get dictDeleteMeaningCancel => 'Batal';

  @override
  String get dictDeleteMeaningSuccess => 'Makna dihapus';

  @override
  String get dictDeleteMeaningLastBlocked =>
      'Tidak bisa menghapus makna terakhir. Tarik entri atau usulkan perbaikan.';

  @override
  String get dictLoginToReportMeaning => 'Masuk dulu untuk melaporkan makna';

  @override
  String get dictMeaningReportSent =>
      'Laporan makna terkirim. Makna tetap tayang sampai ditinjau.';

  @override
  String get reviewHomeMeaningReportTitle => 'Laporan makna';

  @override
  String get reviewHomeMeaningReportSubtitle =>
      'Tinjau makna yang dilaporkan user';

  @override
  String get reviewHomeMeaningReportWaiting => 'Ada laporan menunggu';

  @override
  String get reviewMeaningReportQueueTitle => 'Laporan makna';

  @override
  String get reviewMeaningReportQueueEmpty => 'Belum ada laporan makna terbuka';

  @override
  String get reviewMeaningReportQueueLoadFailed => 'Gagal memuat laporan makna';

  @override
  String get reviewMeaningReportDetailTitle => 'Detail laporan makna';

  @override
  String get reviewMeaningReportRemove => 'Hapus makna';

  @override
  String get reviewMeaningReportDismiss => 'Tolak laporan';

  @override
  String get reviewMeaningReportRemovedToast =>
      'Makna dihapus, laporan ditutup';

  @override
  String get reviewMeaningReportDismissedToast => 'Laporan ditolak';

  @override
  String get dictSkeletonLemma => 'lemma contoh kata';

  @override
  String get dictSkeletonWordClass => 'Nomina';

  @override
  String get dictSkeletonComment =>
      'isi komentar skeleton beberapa kata di sini';

  @override
  String get dictSkeletonDefinition =>
      'Definisi makna singkat untuk skeleton layout';

  @override
  String get dictSkeletonExampleTranslation => 'terjemahan contoh';

  @override
  String get dictSkeletonUsername => 'nama pengguna';

  @override
  String dictRoleVerifier(String label) {
    return '$label, Verifikator';
  }

  @override
  String get dictAttribution => 'Atribusi';

  @override
  String get dictSeeProfile => 'Lihat profil';

  @override
  String dictProfileOf(String username) {
    return 'Profil $username';
  }

  @override
  String get dictListTitle => 'Daftar Kata A-Z';

  @override
  String get dictLangSambas => 'Sambas';

  @override
  String get dictLangIndonesia => 'Indonesia';

  @override
  String get dictSearchDirectionToIndonesia => 'Sambas → Indonesia';

  @override
  String get dictSearchDirectionToSambas => 'Indonesia → Sambas';

  @override
  String get dictSearchDirectionToIndonesiaShort => 'SBS → IDN';

  @override
  String get dictSearchDirectionToSambasShort => 'IDN → SBS';

  @override
  String get dictSearchDirectionToggleSemanticsToIndonesia =>
      'Arah pencarian Sambas. Ketuk untuk cari makna bahasa Indonesia.';

  @override
  String get dictSearchDirectionToggleSemanticsToSambas =>
      'Arah pencarian Indonesia. Ketuk untuk cari lemma bahasa Sambas.';

  @override
  String get dictSearchIndonesianHint => 'Cari kata Indonesia...';

  @override
  String get dictSearchSambasHint => 'Cari kata Sambas...';

  @override
  String get dictSearchCommitHint =>
      'Tekan Enter atau Cari untuk mencatat kata yang belum ada.';

  @override
  String get dictCategory => 'Kategori';

  @override
  String get dictWordListHeaderTitle => 'Cari kata';

  @override
  String get dictCategoryDrawerTitle => 'Kategori';

  @override
  String get dictFilterDrawerTitle => 'Filter';

  @override
  String get dictSearchMatchSection => 'Mode pencarian';

  @override
  String get dictSearchMatchContainsTitle => 'Teks utuh';

  @override
  String get dictSearchMatchContainsSubtitle =>
      'Cari lemma yang memuat tulisan kamu berurutan.';

  @override
  String get dictSearchMatchTokensAnyTitle => 'Salah satu kata';

  @override
  String get dictSearchMatchTokensAnySubtitle =>
      'Cocok kalau ada kata yang kamu ketik (boleh tidak berurutan).';

  @override
  String get dictFilterCategorySheetTitle => 'Pilih kategori';

  @override
  String get dictFilterCategoryAll => 'Semua kategori';

  @override
  String dictFilterCategoryCount(int count) {
    return '$count dipilih';
  }

  @override
  String get dictFilterEnrichmentSection => 'Kelengkapan';

  @override
  String get dictFilterHasAudio => 'Ada rekaman suara';

  @override
  String get dictFilterHasImage => 'Ada gambar';

  @override
  String get dictFilterHasExample => 'Ada contoh';

  @override
  String get dictFilterHasPronunciation => 'Ada pelafalan (teks)';

  @override
  String get dictFilterReset => 'Reset';

  @override
  String get dictCategoryDrawerAll => 'Semua kategori';

  @override
  String get dictCategoryFilterOpen => 'Filter kata';

  @override
  String get dictCategoryDrawerApply => 'Terapkan';

  @override
  String get dictSearchIndonesianEmpty =>
      'Ketik kata Indonesia untuk mencari terjemahannya di Sambas.';

  @override
  String get dictNoPublishedWord => 'Belum ada kata terbit.';

  @override
  String dictNoMatchFor(String query) {
    return 'Tidak ada kata untuk \"$query\"';
  }

  @override
  String get dictNotInDictionary =>
      'Belum ada di kamus. Usulkan supaya bisa dicari orang lain.';

  @override
  String get dictProposeThisWord => 'Usul kata ini';

  @override
  String get hotTopicsTitle => 'Sorotan hari ini';

  @override
  String get hotTopicsTabSearched => 'Dicari warga';

  @override
  String get hotTopicsTabProposed => 'Usulan';

  @override
  String get hotTopicsTabNearThreshold => 'Terpopuler';

  @override
  String get hotTopicsTabEmpty => 'Belum ada data';

  @override
  String get hotTopicsTabEmptySearchedBody =>
      'Belum ada kata yang dicari warga tapi belum ada di kamus.';

  @override
  String get hotTopicsTabEmptyProposedBody =>
      'Belum ada usulan kata yang menunggu peninjauan.';

  @override
  String get hotTopicsTabEmptyNearBody =>
      'Belum ada kata terpopuler dalam 2 hari terakhir.';

  @override
  String get hotTopicsTabCheck => 'Perlu dicek';

  @override
  String get hotTopicsTabHits => 'Terpopuler';

  @override
  String get hotTopicsTabHitsBlurb =>
      'Halaman kata yang paling sering dibuka warga';

  @override
  String get hotTopicsTabEmptyViewedBody =>
      'Belum ada kata terpopuler dalam 2 hari terakhir.';

  @override
  String get hotTopicsTabProposedBlurb => 'Usulan kata menunggu peninjauan';

  @override
  String get hotTopicsTabSearchedBlurb => 'Dicari warga dan belum ada di kamus';

  @override
  String get hotTopicsTabCheckBlurb => 'Makna yang dapat downvote dari warga';

  @override
  String get hotTopicsTabVerified => 'Baru';

  @override
  String get hotTopicsTabVerifiedBlurb => 'Baru diverifikasi - 10 terbaru';

  @override
  String get hotTopicsTabEmptyVerifiedBody =>
      'Belum ada kata yang baru diverifikasi.';

  @override
  String get hotTopicsTabCommented => 'Dikomentari';

  @override
  String get hotTopicsTabCommentedBlurb => 'Lemma yang baru dikomentari';

  @override
  String get hotTopicsTabEmptyCommentedBody =>
      'Belum ada lemma yang baru dikomentari.';

  @override
  String hotTopicsVerifiedMeta(String when) {
    return 'diverifikasi $when';
  }

  @override
  String hotTopicsCommentedMeta(String count, String when) {
    return '$count komentar · $when';
  }

  @override
  String get hotTopicsTabEmptyCheckBody =>
      'Belum ada makna yang dapat downvote dari warga.';

  @override
  String get hotTopicsBackfillHint => 'Sebagian dari 7 hari terakhir.';

  @override
  String get hotTopicsTitleShort => 'Sorotan';

  @override
  String get hotTopicsTitleWindow24h => 'Sorotan 24 jam terakhir';

  @override
  String get hotTopicsTitleWindow7d => 'Sorotan 7 hari terakhir';

  @override
  String get hotTopicsTitleWindow30d => 'Sorotan 30 hari terakhir';

  @override
  String get hotTopicsOpenFullList => 'Lihat semua sorotan';

  @override
  String get hotTopicsSettingsTitle => 'Atur tampilan';

  @override
  String get hotTopicsSettingsWindow => 'Jendela waktu';

  @override
  String get hotTopicsSettingsWindow24h => '24 jam terakhir';

  @override
  String get hotTopicsSettingsWindow7d => '7 hari terakhir';

  @override
  String get hotTopicsSettingsWindow30d => '30 hari terakhir';

  @override
  String get hotTopicsSettingsLimit => 'Jumlah baris';

  @override
  String hotTopicsSettingsLimitCount(int count) {
    return '$count baris';
  }

  @override
  String hotTopicsBackfillHintDays(int days) {
    return 'Sebagian dari $days hari terakhir.';
  }

  @override
  String hotTopicsMetaSummary(int inWindow, int shown) {
    return '$inWindow dalam jendela · $shown ditampilkan';
  }

  @override
  String get hotTopicsOutsideWindow => 'Luar jendela';

  @override
  String get hotTopicsViewedDayFootnote =>
      'Hit Terpopuler pakai hari kalender WIB, bukan jam.';

  @override
  String get hotTopicsProposedSubtitle => 'Usulan baru';

  @override
  String get hotTopicsEmptySlot => '-';

  @override
  String hotTopicsViewCount(String count) {
    return '$count× dibuka';
  }

  @override
  String hotTopicsDownvoteCount(String count) {
    return '$count× perlu di cek';
  }

  @override
  String get dictCorrectSpellingCta => 'Koreksi ejaan';

  @override
  String get contributeSpellCorrectTitle => 'Koreksi ejaan';

  @override
  String contributeSpellTypedLabel(String term) {
    return 'Yang kamu ketik: $term';
  }

  @override
  String get contributeSpellCorrectHint => 'Ejaan yang benar';

  @override
  String dictRelatedMeaningSubtitle(String subtitle) {
    return 'Makna terkait · $subtitle';
  }

  @override
  String get dictSearchHistory => 'Riwayat pencarian';

  @override
  String get dictRemove => 'Hapus';

  @override
  String dictAudioPlay(String meta) {
    return 'Putar audio $meta';
  }

  @override
  String dictAudioPause(String meta) {
    return 'Jeda audio $meta';
  }

  @override
  String dictAudioResume(String meta) {
    return 'Lanjutkan audio $meta';
  }

  @override
  String dictAudioLoading(String meta) {
    return 'Memuat audio $meta';
  }

  @override
  String dictAudioError(String meta) {
    return 'Gagal memutar $meta, ketuk untuk coba lagi';
  }

  @override
  String get dictAudioErrorRetry =>
      'Gagal memutar audio. Coba lagi dalam beberapa saat.';

  @override
  String get dictAudioProgress => 'Progres pemutaran';

  @override
  String dictAudioProgressPercent(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return '$percentString persen';
  }

  @override
  String get dictPronunciationSection => 'Pelafalan';

  @override
  String get dictNoPronunciationAudio => 'Belum ada audio pelafalan kata';

  @override
  String get dictRecordExampleAudio => 'Rekam audio contoh';

  @override
  String get dictRecordPronunciation => 'Rekam pelafalan';

  @override
  String get dictLoginToRecord => 'Masuk dulu untuk rekam pelafalan';

  @override
  String get dictAddPronunciation => 'Tambah pelafalan';

  @override
  String get dictAddPronunciationTitle => 'Tambah pelafalan';

  @override
  String get dictAddPronunciationBody =>
      'Tempel teks IPA dari kamus atau generator. Disimpan tanpa garis miring; di layar tetap tampil /.../.';

  @override
  String get dictAddPronunciationHint => 'Contoh: sa.dap atau /sa.dap/';

  @override
  String get dictAddPronunciationPaste => 'Tempel';

  @override
  String get dictAddPronunciationSubmit => 'Simpan';

  @override
  String get dictAddPronunciationSaving => 'Menyimpan...';

  @override
  String get dictAddPronunciationEmpty => 'Pelafalan tidak boleh kosong';

  @override
  String get dictAddPronunciationSuccess => 'Pelafalan disimpan';

  @override
  String get dictAddPronunciationFailed => 'Gagal menyimpan pelafalan';

  @override
  String get dictLoginToAddPronunciation =>
      'Masuk dulu untuk menambah pelafalan';

  @override
  String get dictPronunciationClipboardEmpty => 'Clipboard kosong';

  @override
  String get dictRecMicPermissionTitle =>
      'Izin mikrofon diperlukan untuk rekam pelafalan';

  @override
  String get dictRecMicUnavailable => 'Mikrofon tidak tersedia';

  @override
  String get dictRecSaveFailed => 'Rekaman gagal disimpan';

  @override
  String get dictRecStoppedInactive =>
      'Rekaman dihentikan karena aplikasi tidak aktif';

  @override
  String get dictRecTooShort =>
      'Rekaman terlalu singkat - coba ucapkan sekali lagi dengan jelas';

  @override
  String get dictRecTooQuiet =>
      'Suara terdengar pelan - dekatkan mikrofon lalu rekam ulang';

  @override
  String dictRecClipTooShort(String min) {
    return 'Potongan terlalu pendek (min $min dtk)';
  }

  @override
  String get dictRecPreviewFailed =>
      'Gagal memutar pratinjau. Coba rekam ulang atau potong ulang.';

  @override
  String get dictRecLicenseTitle => 'Publikasi & Lisensi Rekaman';

  @override
  String get dictRecLicenseBody =>
      'Suara penutur akan dipublikasikan di SambasKu (situs dan aplikasi) di bawah lisensi CC BY-SA 4.0, dan bisa didengar siapa saja.\n\nPastikan penutur yang bersuara tahu dan setuju rekamannya dipakai. Penutur tidak harus punya aplikasi, cukup setuju saat kamu merekam. Rekaman bisa diminta dihapus kapan saja lewat mail@sambasku.com.';

  @override
  String get dictRecAgree => 'Saya setuju';

  @override
  String get dictRecNoRecording =>
      'Belum ada rekaman. Rekam dulu sebelum mengirim.';

  @override
  String get dictRecNoDisplayName =>
      'Nama tampilan tidak tersedia. Matikan opsi nama, atau perbarui profil dulu.';

  @override
  String get dictRecTrimFailed =>
      'Gagal memotong audio. Sesuaikan rentang lalu coba kirim lagi.';

  @override
  String get dictRecTooMany => 'Terlalu banyak, coba lagi nanti';

  @override
  String get dictRecThanks => 'Terima kasih, rekaman menunggu pengecekan';

  @override
  String get dictRecDialectOptional => 'Dialek (opsional)';

  @override
  String dictRecMaxSecondsHint(int max) {
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'Maksimal $maxString detik · cukup 1-2 kali baca kalimat';
  }

  @override
  String dictRecMaxSecondsHintSpeak(int max) {
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'Maksimal $maxString detik · cukup 1-2 kali ucapan';
  }

  @override
  String get dictRecWaitUpload => 'Tunggu hingga pengiriman selesai';

  @override
  String get dictRecFinishOrCancel => 'Selesaikan atau batalkan rekaman dulu';

  @override
  String get dictRecSay => 'Ucapkan';

  @override
  String get dictRecIncludeName => 'Cantumkan nama saya sebagai penutur';

  @override
  String get dictRecNoDisplayNameShort => 'Nama tampilan belum ada di profil';

  @override
  String get dictRecAnonymous => 'Tanpa nama (Anonim)';

  @override
  String get dictRecFollowProfileName => 'Mengikuti nama tampilan di profilmu';

  @override
  String get dictRecHoldHint =>
      'Tahan untuk rekam, lepas untuk stop · ketuk singkat untuk kunci';

  @override
  String dictRecRecording(int elapsed, int max) {
    final intl.NumberFormat elapsedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String elapsedString = elapsedNumberFormat.format(elapsed);
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'Merekam... ${elapsedString}s / ${maxString}s';
  }

  @override
  String get dictRecReleaseToStop => 'Lepas untuk stop';

  @override
  String get dictRecStop => 'Stop';

  @override
  String get dictRecStart => 'Mulai rekam';

  @override
  String get dictRecMicLevel => 'Level mikrofon · ketuk tombol untuk stop';

  @override
  String get dictRecTrim => 'Potong rekaman';

  @override
  String get dictRecPreparingEditor => 'Menyiapkan editor...';

  @override
  String dictRecTrimRange(String selection, String total) {
    return 'Geser rentang ($selection dari $total).';
  }

  @override
  String get dictRecTrimSelectionLabel => 'Bagian terpilih yang akan dikirim.';

  @override
  String get dictRecWaveformUnavailable =>
      'Waveform tidak tersedia - geser slider untuk memotong';

  @override
  String get dictRecPause => 'Jeda';

  @override
  String get dictRecPreview => 'Pratinjau';

  @override
  String get dictRecAgreeBeforeSend =>
      'Tekan Kirim untuk setuju soal publikasi & lisensi rekaman';

  @override
  String get dictRecRerecord => 'Rekam ulang';

  @override
  String get dictRecSending => 'Mengirim...';

  @override
  String get dictRecSend => 'Kirim';

  @override
  String get dictRecLevelSemantic => 'Level mikrofon';

  @override
  String get dictWordOfDay => 'Kata hari ini';

  @override
  String get dictWordOfDayShownToday =>
      'Ditampilkan hari ini · baru minggu ini';

  @override
  String get dictWordOfDayRotates =>
      'Ditampilkan hari ini, berganti setiap hari';

  @override
  String get dictSkeletonLemmaShort => 'lemma contoh';

  @override
  String get dictSkeletonGloss => 'arti pertama satu baris';

  @override
  String get authSignInCanceled => 'Masuk dibatalkan';

  @override
  String get authRegisterFirst =>
      'Daftar dulu ya supaya bisa setujui ketentuan';

  @override
  String get authReloginTitle => 'Masuk kembali';

  @override
  String get authReloginBody =>
      'Masuk dengan akunmu agar peran Verifikator aktif.';

  @override
  String get authIdentifierLabel => 'Email atau Username';

  @override
  String get authIdentifierHint => 'email@contoh.com / username';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authForgotPasswordQuestion => 'Lupa password?';

  @override
  String get authSubmitting => 'Memproses...';

  @override
  String get authLoginAction => 'Masuk';

  @override
  String get authNoAccountPrefix => 'Belum punya akun? ';

  @override
  String get authRegisterAction => 'Daftar';

  @override
  String get authContinueAnonymous => 'Lanjut tanpa akun (Anonim)';

  @override
  String get authReportIssue => 'Laporkan masalah';

  @override
  String get authEmailUnverifiedTitle => 'Email belum diverifikasi';

  @override
  String get authEmailUnverifiedBody =>
      'Cek email kamu untuk kode OTP 6 karakter 0-9A-Z, verifikasi dulu sebelum masuk.';

  @override
  String get authVerifyNow => 'Verifikasi sekarang';

  @override
  String get authLater => 'Nanti saja';

  @override
  String get authRateLimitedFallback => 'Coba lagi dalam beberapa saat';

  @override
  String get authForgotTitle => 'Lupa password';

  @override
  String get authResetTitle => 'Atur ulang password';

  @override
  String get authForgotBody =>
      'Tulis email akunmu. Kalau terdaftar, kami kirim kode 6 karakter 0-9A-Z ke email.';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authSendCode => 'Kirim kode reset';

  @override
  String get authSending => 'Mengirim...';

  @override
  String get authOauthAccountTitle => 'Akun OAuth';

  @override
  String get authRegisterTitle => 'Daftar';

  @override
  String get authRegisterHeadline => 'Buat akun Kontributor';

  @override
  String get authRegisterBody =>
      'Kami kirim kode 6 karakter 0-9A-Z ke emailmu. Verifikasi dulu sebelum masuk ya.';

  @override
  String get authNameLabel => 'Nama';

  @override
  String get authPhoneOptionalLabel => 'No. HP (opsional)';

  @override
  String get authPasswordHint => 'Minimal 8 karakter, huruf + angka';

  @override
  String get authConfirmPasswordLabel => 'Konfirmasi Password';

  @override
  String get authAgreeTerms => 'Saya setuju Syarat dan Ketentuan';

  @override
  String get authReadFullDoc => 'Baca dokumen lengkap di SambasKu';

  @override
  String get authRegisterWithGoogle => 'Daftar dengan Google';

  @override
  String get authRegisterWithGithub => 'Daftar dengan GitHub';

  @override
  String get authHaveAccount => 'Sudah punya akun? Masuk';

  @override
  String get authRegisterCanceled => 'Daftar dibatalkan';

  @override
  String get authLegalLoadFailed => 'Gagal memuat dokumen legal';

  @override
  String get authResetCodeSent => 'Kode baru dikirim ke email';

  @override
  String get authResetSuccess => 'Password berhasil direset';

  @override
  String get authNewPasswordTitle => 'Password baru';

  @override
  String get authResetLinkBody =>
      'Tautan diterima. Buat password baru (minimal 8 karakter, huruf + angka).';

  @override
  String authResetCodeBody(String email) {
    return 'Masukkan kode 6 karakter 0-9A-Z yang dikirim ke $email (berlaku 10 menit), lalu password baru.';
  }

  @override
  String get authResetAskCode =>
      'Minta kodenya dulu di halaman lupa password ya.';

  @override
  String get authResetCodeLabel => 'Kode Reset Password';

  @override
  String get authConfirmNewPassword => 'Konfirmasi password baru';

  @override
  String get authSavePassword => 'Simpan password';

  @override
  String get authResendCode => 'Kirim ulang kode';

  @override
  String authResendCodeCountdown(String time) {
    return 'Kirim ulang kode ($time)';
  }

  @override
  String get authPasswordMismatch => 'Konfirmasi password tidak sama';

  @override
  String get authVerifyTitle => 'Verifikasi email';

  @override
  String get authEnterCode => 'Masukkan kode 6 karakter';

  @override
  String get authEmailMissing =>
      'Emailnya tidak ada. Balik ke daftar atau masuk lagi ya.';

  @override
  String authCodeSentTo(String email) {
    return 'Kode dikirim ke $email (berlaku 10 menit).';
  }

  @override
  String get authOtpLabel => 'Kode OTP';

  @override
  String get authVerifyAction => 'Verifikasi';

  @override
  String get authResendOk => 'Kalau email terdaftar, kode baru sudah dikirim.';

  @override
  String get authLegalSheetTitle => 'Syarat dan Kebijakan Privasi';

  @override
  String get authLegalSheetBody =>
      'Kamu masuk lewat Google, GitHub, atau Facebook, jadi kami belum punya catatan persetujuanmu. Silakan baca dulu dokumen di bawah ini, ya.';

  @override
  String authTermsTileSubtitle(String version) {
    return 'Ketentuan pemakaian layanan. Versi $version.';
  }

  @override
  String authPrivacyTileSubtitle(String version) {
    return 'Data apa yang kami simpan dan bagaimana kami menjaganya. Versi $version.';
  }

  @override
  String get authReadTerms => 'Baca Syarat dan Ketentuan';

  @override
  String get authReadPrivacy => 'Baca Kebijakan Privasi';

  @override
  String get authDocsUnavailableTitle => 'Dokumennya belum ke-load';

  @override
  String get authDocsUnavailableBody =>
      'Koneksinya mungkin sedang kurang bagus. Coba muat lagi ya.';

  @override
  String get authLegalNotReady =>
      'Dokumennya belum siap di server. Coba sebentar lagi ya.';

  @override
  String get authReload => 'Coba muat lagi';

  @override
  String get authStopAnytime =>
      'Belum siap setuju? Kamu bisa keluar dulu, kapan saja.';

  @override
  String get authAcceptAndContinue => 'Setuju, lanjut';

  @override
  String get authSaving => 'Menyimpan...';

  @override
  String get authExit => 'Keluar dulu';

  @override
  String get authConsentSaveFailed =>
      'Gagal menyimpan persetujuan. Coba lagi ya.';

  @override
  String get authSignInWithGoogle => 'Masuk dengan Google';

  @override
  String get authSignInWithGithub => 'Masuk dengan GitHub';

  @override
  String get authGoogleUnavailable =>
      'Masuk dengan Google belum siap di perangkat ini. Coba lagi dalam beberapa saat.';

  @override
  String get authGoogleFailed => 'Tidak bisa masuk dengan Google. Coba lagi.';

  @override
  String get authGithubUnavailable =>
      'Masuk dengan GitHub belum siap di perangkat ini. Coba lagi dalam beberapa saat.';

  @override
  String get authGithubFailed => 'Tidak bisa masuk dengan GitHub. Coba lagi.';

  @override
  String get authSignInWithApple => 'Masuk dengan Apple';

  @override
  String get authRegisterWithApple => 'Daftar dengan Apple';

  @override
  String get authAppleUnavailable =>
      'Masuk dengan Apple belum siap di perangkat ini.';

  @override
  String get authAppleFailed => 'Tidak bisa masuk dengan Apple. Coba lagi.';

  @override
  String get authTermsTitle => 'Syarat dan Ketentuan';

  @override
  String get authPrivacyTitle => 'Kebijakan Privasi';

  @override
  String get authRegisterFailed => 'Registrasi gagal';

  @override
  String get authLoginFailed => 'Login gagal';

  @override
  String get authVerifyFailed => 'Verifikasi gagal';

  @override
  String get authResetDone => 'Password berhasil direset';

  @override
  String get authServerUnreachable =>
      'Gagal terhubung ke server. Coba lagi dalam beberapa saat.';

  @override
  String get feedCategoryAll => 'Semua';

  @override
  String get feedCategorySearchMiss => 'Pencarian warga';

  @override
  String get feedCategoryCorrection => 'Perbaikan';

  @override
  String get feedCategoryExplore => 'Eksplorasi';

  @override
  String get feedCategoryJinye => 'Jinye';

  @override
  String get feedCategoryAnnouncement => 'Pengumuman';

  @override
  String get feedCategoryJoined => 'Warga';

  @override
  String get feedCategoryForYou => 'Rekomendasi';

  @override
  String get feedCategoryTrending => 'Trending';

  @override
  String get feedHashtagTrendingError =>
      'Gagal memuat tag yang sedang dibicarakan';

  @override
  String get feedReasonViewed => 'Ramai dilihat';

  @override
  String get feedReasonCommented => 'Ramai dibahas';

  @override
  String get feedReasonGeneric => 'Ramai';

  @override
  String get feedReasonGoing => 'Banyak yang mau datang';

  @override
  String get feedReasonReacted => 'Banyak yang bereaksi';

  @override
  String get feedReasonSearched => 'Ramai dicari';

  @override
  String get feedKindWord => 'Kata';

  @override
  String get feedKindComment => 'Komentar';

  @override
  String get feedKindVote => 'Penilaian';

  @override
  String get feedKindDiscussion => 'Diskusi';

  @override
  String get feedKindImage => 'Foto';

  @override
  String get feedKindAudio => 'Rekaman suara';

  @override
  String get feedBodyAudioOnly => 'Rekaman suara';

  @override
  String get feedAudioPreviewSemantics => 'Pratinjau rekaman suara';

  @override
  String get feedKindPronunciation => 'Cara baca';

  @override
  String get feedKindExample => 'Contoh';

  @override
  String get feedKindSearchMiss => 'Kata tidak ditemukan';

  @override
  String get feedKindWelcome => 'Bergabung';

  @override
  String get feedKindShare => 'Bagikan';

  @override
  String get feedKindSuggestion => 'Usulan';

  @override
  String get feedKindContribution => 'Usulan kata baru';

  @override
  String get feedKindVerification => 'Verifikasi';

  @override
  String get feedKindAnnouncement => 'Pengumuman';

  @override
  String get feedKindPlacePhoto => 'Foto wisata';

  @override
  String get feedKindPlace => 'Wisata';

  @override
  String get feedKindEvent => 'Acara';

  @override
  String get feedKindKarya => 'Karya';

  @override
  String get feedKindUsaha => 'Usaha';

  @override
  String get feedKindLayanan => 'Layanan';

  @override
  String get feedKindCulinary => 'Kuliner';

  @override
  String get feedKindPantun => 'Pantun';

  @override
  String get feedKindJinye => 'Jinye';

  @override
  String get feedKindBekesah => 'Bekesah';

  @override
  String get feedKindArticle => 'Artikel';

  @override
  String get feedCtaReview => 'Tinjau usulan';

  @override
  String get feedCtaVote => 'Ikut menilai';

  @override
  String get feedCtaSeeMeaning => 'Lihat arti';

  @override
  String get feedCtaReply => 'Balas';

  @override
  String get feedCtaDiscuss => 'Ikut diskusi';

  @override
  String get feedCtaSeePantun => 'Lihat pantun';

  @override
  String get feedCtaSeeJinye => 'Lihat Jinye';

  @override
  String get feedCtaSeeBekesah => 'Lihat Bekesah';

  @override
  String get feedCtaSeePhoto => 'Lihat foto';

  @override
  String get feedCtaListen => 'Dengarkan';

  @override
  String get feedCtaSeePronunciation => 'Lihat cara baca';

  @override
  String get feedCtaSeeExample => 'Lihat contoh';

  @override
  String get feedCtaHelpFill => 'Bantu isi';

  @override
  String get feedCtaSeeWelcome => 'Sapa';

  @override
  String get welcomeDetailTitle => 'Sapaan';

  @override
  String get welcomeDetailHint =>
      'Tulis sapaan singkat buat warga yang baru bergabung.';

  @override
  String get welcomeDetailLoadFailed =>
      'Profil tidak bisa dimuat. Coba lagi ya.';

  @override
  String get welcomeCommentsTitle => 'Sapaan';

  @override
  String get welcomeCommentsEmpty => 'Belum ada sapaan. Jadi yang pertama yuk.';

  @override
  String get welcomeCommentHint => 'Tulis sapaan...';

  @override
  String get feedCtaSeeProfile => 'Lihat profil';

  @override
  String get feedCtaSeeCard => 'Lihat kartu';

  @override
  String get feedKindLeaderboard => 'Peringkat';

  @override
  String get feedCtaSeeLeaderboard => 'Lihat peringkat';

  @override
  String get feedCtaSeeSuggestion => 'Lihat usulan';

  @override
  String get feedCtaSeeWord => 'Lihat kata';

  @override
  String get feedCtaReadAnnouncement => 'Baca pengumuman';

  @override
  String get feedCtaSeePlace => 'Lihat tempat';

  @override
  String get feedCtaSeeEvent => 'Lihat acara';

  @override
  String get feedCtaSeeKarya => 'Lihat karya';

  @override
  String get feedCtaSeeUsaha => 'Lihat usaha';

  @override
  String get feedCtaSeeLayanan => 'Lihat layanan';

  @override
  String get feedCtaSeeCulinary => 'Lihat kuliner';

  @override
  String get feedCtaSeeArticle => 'Lihat artikel';

  @override
  String get feedActorFallback => 'Warga';

  @override
  String get feedPendingToast => 'Kata ini masih menunggu tinjauan verifikator';

  @override
  String get feedLoadFailed => 'Gagal memuat aktivitas.';

  @override
  String get announcementTitle => 'Pengumuman';

  @override
  String get announcementGone => 'Pengumuman tidak lagi tersedia.';

  @override
  String get announcementPinnedTitle => 'Pengumuman Prioritas';

  @override
  String get announcementPinnedEmpty => 'Tidak ada pengumuman yang dipin';

  @override
  String get announcementPinnedLoadFailed => 'Gagal memuat pengumuman';

  @override
  String get announcementPinnedBadge => 'Dipin';

  @override
  String get announcementExpiredBadge => 'Berakhir';

  @override
  String get announcementExpiredNote =>
      'Pengumuman ini sudah berakhir, tapi tetap bisa dibaca.';

  @override
  String get announcementOpenLink => 'Buka tautan';

  @override
  String announcementSemantics(String title) {
    return 'Pengumuman: $title';
  }

  @override
  String announcementSemanticsExpired(String title) {
    return 'Pengumuman: $title, sudah berakhir';
  }

  @override
  String announcementInAppHost(String host) {
    return '$host · buka di aplikasi';
  }

  @override
  String get announcementSkeletonTitle => 'Judul Pengumuman';

  @override
  String get announcementSkeletonBody =>
      'Isi pengumuman singkat untuk skeleton';

  @override
  String get announcementBannerSemantics => 'Judul pengumuman prioritas';

  @override
  String get announcementBannerPreview => 'cuplikan isi pengumuman';

  @override
  String get feedContributeMenu => 'Menu kontribusi';

  @override
  String get feedContributeNewWord => 'Usul kata baru';

  @override
  String get feedContributeNewWordSubtitle =>
      'Kata Sambas belum ada di kamus? Tambahkan sendiri';

  @override
  String get feedContributeWritePronunciation => 'Tulis pelafalan';

  @override
  String get feedContributeWritePronunciationSubtitle =>
      'Tambah notasi IPA untuk kata di kartu nilai saat ini';

  @override
  String get feedContributeRecordPronunciation => 'Rekam pelafalan';

  @override
  String get feedContributeRecordPronunciationSubtitle =>
      'Rekam suara lemma untuk kata di kartu nilai saat ini';

  @override
  String get voteDeckPronunciationNoCard =>
      'Belum ada kartu nilai. Cari kata lewat Lengkapi kata dulu.';

  @override
  String get feedContributeSearchMiss => 'Dicari warga';

  @override
  String get feedContributePeriksaKata => 'Periksa kata';

  @override
  String get periksaKataHeroSubtitle =>
      'Bantu pastikan makna di kamus sudah tepat.';

  @override
  String get feedPeriksaKataStubBody =>
      'Halaman Periksa Kata segera tersedia. Sementara ini kamu masih bisa nilai kata di kartu di bawah.';

  @override
  String get periksaKataLoginPrompt => 'Masuk dulu untuk memeriksa kata';

  @override
  String get periksaKataSearchHint => 'Cari lemma…';

  @override
  String get periksaKataEmpty => 'Belum ada makna menunggu pengecekan';

  @override
  String get periksaKataSearchEmpty => 'Tidak ketemu lemma itu';

  @override
  String get periksaKataAgree => 'Sudah pas';

  @override
  String get periksaKataDisagree => 'Perlu dicek ulang';

  @override
  String get periksaKataVotedAgree => 'Voting kamu sudah tercatat';

  @override
  String get periksaKataVotedDisagree => 'Voting kamu sudah tercatat';

  @override
  String get periksaKataSkip => 'Lewati';

  @override
  String get periksaKataSkipSemantics => 'Lewati, saya tidak tahu';

  @override
  String get periksaKataSkipSwipeHint => 'Geser kiri untuk lewati';

  @override
  String get periksaKataHistoryTitle => 'Riwayat pemeriksaan';

  @override
  String get periksaKataHistoryEmpty => 'Belum ada riwayat pemeriksaan';

  @override
  String get periksaKataFilterAll => 'Semua';

  @override
  String get periksaKataFilterPending => 'Menunggu';

  @override
  String get periksaKataFilterVerified => 'Terverifikasi';

  @override
  String get periksaKataFilterRejected => 'Ditolak';

  @override
  String get feedContributeSearchMissSubtitle =>
      'Kata yang dicari warga tapi belum ketemu. Bantu isi artinya';

  @override
  String get feedContributeDiscussion => 'Ruang diskusi';

  @override
  String get feedContributeDiscussionSubtitle =>
      'Tanya arti atau bahas kata Sambas bareng warga';

  @override
  String get feedVoteDeckHint => 'Bantu nilai agar arti kata lebih akurat';

  @override
  String get feedGuideTitle => 'Kartu bisa digeser untuk menilai';

  @override
  String get feedGuideBody =>
      'Gunakan jari untuk menggeser kartu kata:\n• Geser kanan → \"Sudah pas\" (arti sudah benar)\n• Geser kiri → \"Perlu dicek ulang\" (arti kurang tepat)\n• Geser ke atas → \"Lewati\" (ragu / belum yakin)';

  @override
  String get feedGuideBarrier => 'Panduan kontribusi';

  @override
  String get profileActivityFilterAll => 'Semua';

  @override
  String get profileActivityFilterBekesah => 'Bekesah';

  @override
  String get profileActivityFilterSosial => 'Sosial';

  @override
  String get profileActivityFilterKamus => 'Kamus';

  @override
  String get profileActivityFilterExplore => 'Eksplorasi';

  @override
  String get profileExploreSubtypeAll => 'Semua eksplorasi';

  @override
  String get profileExploreSubtypePlace => 'Wisata';

  @override
  String get profileExploreSubtypeUsaha => 'Usaha';

  @override
  String get profileExploreSubtypeCuisine => 'Kuliner';

  @override
  String get profileExploreSubtypeEvent => 'Acara';

  @override
  String get profileExploreSubtypeKarya => 'Karya';

  @override
  String get profileExploreSubtypeArticle => 'Ensiklopedia';

  @override
  String get profileExploreSubtypeTuturAdat => 'Tutur adat';

  @override
  String get profileExploreSubtypeCommunity => 'Komunitas';

  @override
  String get profileExploreSubtypePantun => 'Pantun';

  @override
  String get profileExploreSubtypeLayanan => 'Layanan';

  @override
  String get profileExploreSubtypeBejelujor => 'Bejelujor';

  @override
  String get profileActivityEmpty => 'Belum ada aktivitas publik.';

  @override
  String profileActivityEmptyFiltered(String filter) {
    return 'Belum ada aktivitas $filter.';
  }

  @override
  String get profileActivityLoadFailed => 'Gagal memuat aktivitas';

  @override
  String get profileActivityRecent => 'Aktivitas terbaru';

  @override
  String get profileCropTitle => 'Atur foto profil';

  @override
  String get profileCropUse => 'Pakai';

  @override
  String get profilePhotoUploadFailed => 'Gagal mengunggah foto profil';

  @override
  String get profilePhotoDeleteFailed => 'Gagal menghapus foto profil';

  @override
  String get profilePhotoPickerFailed => 'Gagal membuka pemotong foto';

  @override
  String get profilePhotoUpdated => 'Foto profil diperbarui';

  @override
  String get profileChangePhoto => 'Ganti foto profil';

  @override
  String get profileChangeFrame => 'Ubah bingkai profil';

  @override
  String get profileAllowNotifGranted => 'Notifikasi diizinkan';

  @override
  String get profileAllowNotifPending => 'Notifikasi belum diizinkan';

  @override
  String get profileAllowNotifOffTitle => 'Notifikasi dimatikan';

  @override
  String get profileAllowNotifOffBody =>
      'Aktifkan notifikasi SambasKu di Pengaturan perangkat agar kabar usulan tetap sampai.';

  @override
  String get profileOpenSettings => 'Pengaturan';

  @override
  String get profileEditTitle => 'Edit profil';

  @override
  String get profileUsernameLabel => 'Username';

  @override
  String get profileUsernameHint =>
      'a-z, A-Z, 0-9, titik, underscore (6-30; tanpa beruntun)';

  @override
  String get profileUsernameChecking => 'Memeriksa ketersediaan…';

  @override
  String get profileUsernameAvailable => 'Username tersedia';

  @override
  String get profileUsernameTaken => 'Username sudah dipakai';

  @override
  String get profileUsernameReserved => 'Username tidak bisa dipakai';

  @override
  String get profileUsernameInvalid =>
      'Username belum memenuhi aturan (6-30, a-z/A-Z/0-9/titik/underscore, tanpa beruntun)';

  @override
  String get profileUsernameCheckFailed => 'Gagal memeriksa username';

  @override
  String get profileUsernameReclaimable =>
      'Username lama masih bisa dikembalikan';

  @override
  String profileUsernameCooldown(String when) {
    return 'Username baru bisa diganti lagi setelah $when';
  }

  @override
  String get profileUsernameHistoryAction => 'Riwayat username';

  @override
  String get profileUsernameHistoryTitle => 'Riwayat username';

  @override
  String get profileUsernameHistorySubtitle =>
      'Hanya kamu yang melihat daftar ini';

  @override
  String get profileUsernameHistoryEmpty => 'Belum ada perubahan username';

  @override
  String profileUsernameHistoryRow(String oldUsername, String newUsername) {
    return '$oldUsername jadi $newUsername';
  }

  @override
  String get profileUsernameHistoryCanReclaim => 'Masih bisa dikembalikan';

  @override
  String get profileUsernameReclaimAction => 'Kembalikan';

  @override
  String get profileUsernameHistoryLoadFailed =>
      'Gagal memuat riwayat username';

  @override
  String get profileDisplayNameLabel => 'Nama tampilan';

  @override
  String get profileDisplayNameHint => 'Nama yang tampil di profil publik';

  @override
  String get profileBioLabel => 'Bio';

  @override
  String get profileBioHint => 'Ceritakan singkat tentangmu (opsional)';

  @override
  String get profileDistrictLabel => 'Kecamatan';

  @override
  String get profileVillageLabel => 'Desa';

  @override
  String get profileRegionLoading => 'Memuat wilayah...';

  @override
  String get profileRegionNotLoaded => 'Wilayah belum termuat';

  @override
  String get profileNotFilled => 'Tidak diisi';

  @override
  String get profileSaveSuccess => 'Profil berhasil disimpan.';

  @override
  String get profileViewTitle => 'Profil';

  @override
  String get profileEditAction => 'Edit';

  @override
  String get profileUserNotFound => 'Pengguna tidak ditemukan';

  @override
  String get profileLoadFailed => 'Gagal memuat profil';

  @override
  String get passwordChangeTitle => 'Ubah Password';

  @override
  String get passwordChangeSuccess => 'Password berhasil diubah';

  @override
  String get passwordRelogin => 'Login ulang';

  @override
  String get passwordOldLabel => 'Password Lama';

  @override
  String get passwordNewLabel => 'Password Baru';

  @override
  String get passwordConfirmNewLabel => 'Konfirmasi Password Baru';

  @override
  String get passwordSave => 'Simpan Password';

  @override
  String get passwordChangeNote =>
      'Setelah password diganti, semua sesi (termasuk yang ini) diakhiri dan kamu diminta login ulang dengan password baru.';

  @override
  String get passwordCreateTitle => 'Buat Password';

  @override
  String get passwordCreated => 'Password dibuat';

  @override
  String passwordCreatedBody(String provider) {
    return 'Masuk dengan $provider dan password baru.';
  }

  @override
  String passwordCreateHint(String username) {
    return 'Username kamu: $username. Setelah password tersimpan, masuk manual menggunakan username atau email yang ditampilkan.';
  }

  @override
  String get passwordVerifyAccount => 'Buktikan akun';

  @override
  String get passwordProviderUnknown => 'Provider tidak dikenal.';

  @override
  String passwordProviderNotReady(String provider) {
    return 'Masuk dengan $provider belum siap di perangkat ini.';
  }

  @override
  String get deleteAccountConfirmWord => 'HAPUS';

  @override
  String get deleteAccountTitle => 'Hapus akun';

  @override
  String get deleteAccountBody =>
      'Nama, email, nomor HP, kata sandi, foto profil, sesi, dan token notifikasi akan kami hapus. Kata yang sudah tayang tetap ada, tapi tanpa namamu.';

  @override
  String get deleteAccountPasswordLabel => 'Kata sandi';

  @override
  String get deleteAccountPasswordHint =>
      'Kosongkan jika akun masuk lewat Google';

  @override
  String get deleteAccountTypeToConfirm => 'Ketik HAPUS';

  @override
  String get deleteAccountDeleting => 'Menghapus...';

  @override
  String get deleteAccountDone => 'Akun dihapus';

  @override
  String get deleteAccountAppleReauthRequired =>
      'Konfirmasi Sign in with Apple dulu sebelum menghapus akun.';

  @override
  String get deleteAccountAppleReauthCanceled =>
      'Penghapusan dibatalkan. Sign in with Apple dibutuhkan untuk akun ini.';

  @override
  String get linkedAccountsTitle => 'Akun Terhubung';

  @override
  String get linkedAccountsSignInWith => 'Masuk dengan';

  @override
  String linkedAccountsUnlinkTitle(String provider) {
    return 'Lepas $provider?';
  }

  @override
  String get linkedAccountsUnlinkBody =>
      'Kamu tetap bisa masuk dengan email dan password atau provider lain.';

  @override
  String get linkedAccountsUnlink => 'Lepas';

  @override
  String linkedAccountsLinkedSince(String date) {
    return 'Terhubung sejak $date';
  }

  @override
  String get linkedAccountsLinkedHint => 'Terhubung - bisa dipakai untuk masuk';

  @override
  String get linkedAccountsNotLinked => 'Belum terhubung';

  @override
  String get linkedAccountsLinked => 'Terhubung';

  @override
  String get linkedAccountsAdded => 'Berhasil ditambahkan ke akun terhubung.';

  @override
  String get notificationTitle => 'Notifikasi';

  @override
  String get notificationLoginRequired => 'Masuk dulu untuk melihat notifikasi';

  @override
  String notificationBellUnreadSemantics(int count) {
    return 'Notifikasi, $count belum dibaca';
  }

  @override
  String get notificationLoadFailed => 'Gagal memuat notifikasi';

  @override
  String get notificationEmpty => 'Belum ada notifikasi';

  @override
  String get notificationEmptyBody =>
      'Status usulan yang sudah direview akan muncul di sini.';

  @override
  String get notificationMarking => 'Menandai...';

  @override
  String get notificationMarkAllRead => 'Tandai semua telah dibaca';

  @override
  String get notificationViewImage => 'Lihat gambar';

  @override
  String get notificationTapImage => 'Ketuk untuk melihat gambar';

  @override
  String get notificationOpen => 'Buka';

  @override
  String get notificationCopyLink => 'Salin tautan';

  @override
  String get notificationLinkCopied => 'Tautan disalin';

  @override
  String get notificationAnnouncementMissing => 'Pengumuman tidak ditemukan';

  @override
  String get myCommentsTitle => 'Komentar';

  @override
  String get myCommentsLoginRequired =>
      'Masuk dulu untuk melihat komentar kamu';

  @override
  String get myCommentsLoadFailed => 'Gagal memuat komentar';

  @override
  String get myCommentsEmpty => 'Belum ada komentar';

  @override
  String get myCommentsEmptyFiltered => 'Tidak ada komentar dengan status ini';

  @override
  String get myContributionsTitle => 'Kontribusi Saya';

  @override
  String get myContributionsLoginRequired =>
      'Masuk dulu untuk melihat usulanmu';

  @override
  String get myContributionsLoadFailed => 'Gagal memuat kontribusi';

  @override
  String get myContributionsEmpty => 'Belum ada usulan';

  @override
  String get myContributionsEmptyBody =>
      'Usul kata baru atau perubahan akan muncul di sini.';

  @override
  String get myContributionPending => 'Menunggu pengecekan';

  @override
  String get myContributionNotFound => 'Usulan tidak ditemukan';

  @override
  String get myContributionOpenWord => 'Buka kata';

  @override
  String get myContributionStatus => 'Status';

  @override
  String get myContributionKind => 'Jenis';

  @override
  String get myContributionSubmitted => 'Dikirim';

  @override
  String get myContributionReviewed => 'Ditinjau';

  @override
  String get myContributionAction => 'Aksi';

  @override
  String get myContributionReasonCode => 'Kode alasan';

  @override
  String get myContributionChangeReason => 'Alasan perubahan';

  @override
  String get myContributionReviewerNote => 'Catatan reviewer';

  @override
  String get myContributionsSkeletonLemma => 'lemma contoh usulan';

  @override
  String get myContributionsSkeletonMeta =>
      'Usul kata baru · Menunggu pengecekan · 21 Sep 2026 00:00';

  @override
  String get myVotesTitle => 'Vote';

  @override
  String get myVotesLoginRequired => 'Masuk dulu untuk melihat vote kamu';

  @override
  String get myVotesLoadFailed => 'Gagal memuat vote';

  @override
  String get myVotesEmpty => 'Belum ada vote';

  @override
  String get myVotesSkeletonMeta => 'Upvote · Kata · 21 Sep 2026 10:00';

  @override
  String get bookmarkTitle => 'Bookmark';

  @override
  String get bookmarkLoginRequired => 'Masuk dulu untuk melihat kata tersimpan';

  @override
  String get bookmarkLoadFailed => 'Gagal memuat bookmark';

  @override
  String get bookmarkEmpty => 'Belum ada kata tersimpan.';

  @override
  String get bookmarkEmptyHint => 'Tekan ikon bookmark di halaman detail kata.';

  @override
  String get bookmarkEntryGone => 'Entri tidak lagi tersedia';

  @override
  String get bookmarkRemove => 'Lepas kata dari bookmark';

  @override
  String get bookmarkAdd => 'Simpan kata ke bookmark';

  @override
  String get commonLoginRequiredShort => 'Masuk';

  @override
  String get commonSkeletonLemma => 'lemma contoh';

  @override
  String get providerGoogle => 'Google';

  @override
  String get providerApple => 'Apple';

  @override
  String get providerFacebook => 'Facebook';

  @override
  String get providerGithub => 'GitHub';

  @override
  String get notificationTypeApproved => 'Disetujui';

  @override
  String get notificationTypeRejected => 'Ditolak';

  @override
  String get notificationTypeCorrected => 'Dikoreksi';

  @override
  String get notificationTypeTakenDown => 'Ditarik';

  @override
  String get notificationTypeDiscussionPending => 'Diskusi menunggu';

  @override
  String get notificationTypeDiscussionApproved => 'Diskusi disetujui';

  @override
  String get notificationTypeDiscussionRejected => 'Diskusi ditolak';

  @override
  String get notificationTypeDiscussionTakenDown => 'Diskusi diturunkan';

  @override
  String get notificationTypeDiscussionReply => 'Balasan diskusi';

  @override
  String get notificationTypeDiscussionMention => 'Sebutan diskusi';

  @override
  String get notificationTypeWelcomeComment => 'Sapaan';

  @override
  String get notificationTypeJinyeComment => 'Balasan Jinye';

  @override
  String get notificationTypeJinyeReact => 'Reaksi Jinye';

  @override
  String get notificationTypeJinyeMention => 'Disebut di Jinye';

  @override
  String get notificationTypeChatMention => 'Sebutan di chat';

  @override
  String get notificationTypePantunReply => 'Balasan pantun';

  @override
  String get notificationTypePantunMention => 'Sebutan pantun';

  @override
  String get notificationTypeCampaign => 'Pengumuman';

  @override
  String get notificationTypeComment => 'Komentar';

  @override
  String get notificationTypeVote => 'Vote';

  @override
  String get notificationTypeClap => 'Clap';

  @override
  String get notificationTypePhotoLove => 'Suka foto';

  @override
  String get notificationTypeExample => 'Contoh';

  @override
  String get notificationTypeAudio => 'Pelafalan';

  @override
  String get notificationTypePlaceApproved => 'Wisata disetujui';

  @override
  String get notificationTypePlaceRejected => 'Wisata ditolak';

  @override
  String get notificationTypeEventApproved => 'Acara disetujui';

  @override
  String get notificationTypeEventRejected => 'Acara ditolak';

  @override
  String get notificationTypeEventNeedsRevision => 'Acara perlu revisi';

  @override
  String get notificationTypeBalehoApproved => 'Baleho disetujui';

  @override
  String get notificationTypeBalehoRejected => 'Baleho ditolak';

  @override
  String get notificationTypeBalehoEndingSoon => 'Baleho hampir berakhir';

  @override
  String get notificationTypeUpdate => 'Pembaruan';

  @override
  String get notificationSkeletonTitle => 'Usulan disetujui contoh';

  @override
  String get notificationSkeletonMeta =>
      'Disetujui · 21 Sep 2026 00:00 · Usulan kata Anda';

  @override
  String get myCommentsSkeletonMeta => 'Tayang · cuplikan · 21 Sep 2026';

  @override
  String get myCommentsWordGone => 'Kata tidak tersedia';

  @override
  String get myCommentsFilterAll => 'Semua';

  @override
  String get myCommentsFilterPublished => 'Tayang';

  @override
  String get myCommentsFilterTakenDown => 'Diturunkan';

  @override
  String get myCommentsFilterDeleted => 'Dihapus';

  @override
  String get mySubmissionKindMeaning => 'Usul makna';

  @override
  String get mySubmissionKindPronunciation => 'Usul pengucapan';

  @override
  String get mySubmissionKindImage => 'Usul gambar';

  @override
  String get mySubmissionKindAudio => 'Usul audio';

  @override
  String get mySubmissionKindExample => 'Usul contoh';

  @override
  String get mySubmissionKindChange => 'Usul perubahan';

  @override
  String get mySubmissionKindNewWord => 'Usul kata baru';

  @override
  String get myVoteTargetWord => 'Kata';

  @override
  String get myVoteTargetMeaning => 'Arti';

  @override
  String get myVoteTargetExample => 'Contoh';

  @override
  String get myVoteTargetPronunciation => 'Pelafalan';

  @override
  String get myVoteTargetImage => 'Gambar';

  @override
  String get myVoteTargetComment => 'Komentar';

  @override
  String get myVoteTargetDiscussionReply => 'Balasan diskusi';

  @override
  String get myVoteTargetDiscussion => 'Pertanyaan diskusi';

  @override
  String get myVoteTargetPantun => 'Pantun';

  @override
  String get myVoteTargetPantunReply => 'Balasan pantun';

  @override
  String get myVoteWordGone => 'Kata sudah dihapus';

  @override
  String get notificationUnreadCountFailed => 'Gagal memuat jumlah notifikasi';

  @override
  String get notificationMarkReadFailed => 'Gagal menandai notifikasi';

  @override
  String get notificationMarkAllReadFailed => 'Gagal menandai semua notifikasi';

  @override
  String get myContributionDetailLoadFailed => 'Gagal memuat detail usulan';

  @override
  String get bookmarkToggleFailed => 'Gagal mengubah bookmark';

  @override
  String get bookmarkStatusLoadFailed => 'Gagal memuat status bookmark';

  @override
  String get bookmarkWordGone => 'Kata tidak ditemukan atau sudah dihapus';

  @override
  String get commonRateLimited =>
      'Terlalu banyak permintaan. Coba lagi dalam beberapa saat.';

  @override
  String get commonSessionExpired => 'Sesi berakhir, silakan masuk kembali';

  @override
  String get commonServerError =>
      'Server sedang gangguan. Coba lagi dalam beberapa saat.';

  @override
  String get usahaOperationalUnknown => 'Belum ada info buka';

  @override
  String get usahaOperationalOpen => 'Buka';

  @override
  String get usahaOperationalTemporarilyClosed => 'Tutup sementara';

  @override
  String get usahaOperationalPermanentlyClosed => 'Tutup permanen';

  @override
  String get usahaKindProduct => 'Produk';

  @override
  String get usahaKindService => 'Jasa';

  @override
  String get usahaKindBoth => 'Produk dan jasa';

  @override
  String get usahaStatusApproved => 'Disetujui';

  @override
  String get usahaStatusRejected => 'Ditolak';

  @override
  String get usahaStatusNeedsRevision => 'Perlu revisi';

  @override
  String get usahaStatusPending => 'Menunggu';

  @override
  String get usahaClaimStatusCancelled => 'Dibatalkan';

  @override
  String get usahaKindNew => 'Usulan baru';

  @override
  String get usahaKindProfile => 'Perubahan profil';

  @override
  String get usahaKindItemAdd => 'Tambah item';

  @override
  String get usahaKindItemEdit => 'Ubah item';

  @override
  String get usahaKindItemDelete => 'Hapus item';

  @override
  String get usahaKindOperational => 'Status buka';

  @override
  String get usahaKindArchive => 'Minta arsip';

  @override
  String get usahaKindRestore => 'Minta tayang';

  @override
  String get usahaReportClosed => 'Usaha sudah tutup';

  @override
  String get usahaReportWrongLocation => 'Lokasi salah';

  @override
  String get usahaReportInvalidContact => 'Kontak tidak valid';

  @override
  String get usahaReportMisleading => 'Info menyesatkan';

  @override
  String get usahaReportDuplicate => 'Duplikat';

  @override
  String get usahaReportAbuse => 'Penyalahgunaan';

  @override
  String get usahaRejectDuplicate => 'Usaha serupa sudah terdaftar';

  @override
  String get usahaRejectIncomplete => 'Informasi belum lengkap';

  @override
  String get usahaRejectInvalid => 'Data tidak valid';

  @override
  String get usahaRejectNotOwner => 'Bukan pengelola sah';

  @override
  String get usahaRejectStale => 'Data sudah berubah';

  @override
  String get usahaRejectViolation => 'Melanggar ketentuan';

  @override
  String get usahaRejectOther => 'Alasan lain';

  @override
  String get usahaRejectEvidenceInsufficient => 'Bukti belum cukup';

  @override
  String get usahaRejectClaimConflict => 'Usaha sudah diklaim orang lain';

  @override
  String get usahaRejectDefault => 'Ditolak';

  @override
  String get usahaUploadImageFailed => 'Unggah foto gagal';

  @override
  String get usahaSaveFailed => 'Gagal menyimpan. Coba lagi ya.';

  @override
  String get usahaTitle => 'Usaha';

  @override
  String get usahaListSubtitle => 'UMKM dan jasa lokal di Sambas';

  @override
  String get usahaHeroSemantics =>
      'Ilustrasi warga berbelanja di pasar kuliner desa tropis';

  @override
  String get usahaSearchHint => 'Cari usaha atau jasa';

  @override
  String get usahaFilterAll => 'Semua';

  @override
  String get usahaFilterOpen => 'Filter';

  @override
  String get usahaFilterTitle => 'Filter usaha';

  @override
  String get usahaFilterKecamatan => 'Kecamatan';

  @override
  String get usahaFilterAllKecamatan => 'Semua kecamatan';

  @override
  String get usahaFilterClear => 'Hapus filter';

  @override
  String get usahaFilterApply => 'Terapkan';

  @override
  String usahaFilterRegionChip(String name) {
    return 'Kecamatan: $name';
  }

  @override
  String get usahaFilterLoadFailed => 'Gagal memuat wilayah';

  @override
  String get usahaListEmptyQuery => 'Belum ada usaha yang cocok';

  @override
  String get usahaListEmptyRegistered => 'Belum ada usaha terdaftar';

  @override
  String get usahaListEmptyQueryHint => 'Coba kata lain ya.';

  @override
  String get usahaListEmptyHint =>
      'Punya usaha atau tahu usaha di sekitarmu? Boleh kamu usulkan.';

  @override
  String get usahaContributeAction => 'Usulkan usaha';

  @override
  String get usahaLoadFailed => 'Gagal memuat usaha';

  @override
  String get usahaLoadFailedBody =>
      'Periksa koneksi internetmu lalu coba lagi ya.';

  @override
  String get usahaClaimsTitle => 'Klaim saya';

  @override
  String get usahaClaimsLoadFailed =>
      'Gagal memuat klaim. Periksa koneksi lalu coba lagi.';

  @override
  String get usahaClaimsLoadFailedTitle => 'Gagal memuat klaim';

  @override
  String get usahaClaimCancelTitle => 'Batalkan klaim?';

  @override
  String get usahaClaimCancelBody => 'Kamu bisa ajukan klaim baru kapan saja.';

  @override
  String get usahaCancelAction => 'Batalkan';

  @override
  String get usahaLeaveForNow => 'Biarkan dulu';

  @override
  String get usahaNevermind => 'Tidak jadi';

  @override
  String get usahaClaimCancelFailed => 'Gagal membatalkan';

  @override
  String get usahaClaimsLoginGate => 'Masuk dulu untuk melihat klaim kamu';

  @override
  String get usahaClaimsEmpty => 'Belum ada klaim';

  @override
  String get usahaClaimsEmptyHint =>
      'Buka detail usaha lalu pilih \"Ini usaha saya\" untuk mengajukan klaim.';

  @override
  String usahaSubmittedAt(String date) {
    return 'Diajukan $date';
  }

  @override
  String get usahaFormIncompleteTitle => 'Lengkapi dulu ya';

  @override
  String get usahaFormPickCategory => 'Pilih kategori usaha';

  @override
  String get usahaFormSearchCategory => 'Cari kategori';

  @override
  String get usahaFormKind => 'Jenis usaha';

  @override
  String get usahaFormPickDistrict => 'Pilih kecamatan';

  @override
  String get usahaFormSearchDistrict => 'Cari kecamatan';

  @override
  String get usahaFormPickVillage => 'Pilih desa';

  @override
  String get usahaFormSearchVillage => 'Cari desa';

  @override
  String get usahaFormDistrictRequired => 'Pilih kecamatan dulu ya.';

  @override
  String get usahaFormNameTooShort => 'Nama usaha minimal 3 huruf ya.';

  @override
  String get usahaFormDistrictMissing => 'Pilih kecamatan lokasi usaha dulu.';

  @override
  String get usahaFormWaitUpload => 'Tunggu upload foto selesai';

  @override
  String get usahaFormRemoveFailedPhoto =>
      'Hapus foto yang gagal diunggah dulu';

  @override
  String get usahaProposalSent => 'Usulan terkirim';

  @override
  String get usahaProposalSentBody =>
      'Admin akan meninjau dulu. Statusnya bisa kamu pantau di Usulan saya.';

  @override
  String get usahaSeeProposals => 'Lihat usulan saya';

  @override
  String get usahaBackToList => 'Kembali ke daftar usaha';

  @override
  String get usahaProposalFailed => 'Usulan gagal';

  @override
  String get usahaSubmitProposal => 'Kirim usulan';

  @override
  String get usahaFormIntro =>
      'Isi yang kamu tahu saja. Nama dan kecamatan wajib, sisanya boleh menyusul - admin bisa melengkapi.';

  @override
  String get usahaFormName => 'Nama usaha';

  @override
  String get usahaFormNameHint => 'Nama usaha atau jasa';

  @override
  String get usahaFormDescription => 'Deskripsi (opsional)';

  @override
  String get usahaFormDescriptionHint =>
      'Apa yang dijual atau jasa yang ditawarkan';

  @override
  String get usahaFormCategory => 'Kategori';

  @override
  String get usahaFormNotSelected => 'Belum dipilih';

  @override
  String get usahaFormKindLabel => 'Jenis';

  @override
  String get usahaFormDistrict => 'Kecamatan';

  @override
  String get usahaFormRequired => 'Wajib dipilih';

  @override
  String get usahaFormVillage => 'Desa (opsional)';

  @override
  String get usahaFormAddress => 'Alamat atau petunjuk lokasi (opsional)';

  @override
  String get usahaFormAddressHint => 'Jalan, nomor, atau patokan';

  @override
  String get usahaFormMapPin => 'Tandai di peta (opsional)';

  @override
  String get usahaFormMapPinHint => 'Bantu pengunjung menemukan lokasi';

  @override
  String get usahaFormContactSection => 'Kontak (opsional)';

  @override
  String get usahaFormPhone => 'No. HP';

  @override
  String get usahaFormWebsite => 'Website';

  @override
  String get usahaFormSocial => 'Media sosial';

  @override
  String get usahaFormWebsiteHint => 'kompas.com atau https://...';

  @override
  String get usahaFormSocialHint => 'instagram.com/... atau https://...';

  @override
  String get usahaFormUrlInvalid =>
      'Alamat website/sosial tidak valid. Coba domain seperti kompas.com';

  @override
  String get usahaFormClaim => 'Ini usaha saya';

  @override
  String get usahaFormClaimBody =>
      'Setelah usaha terbit, kamu bisa klaim pengelolaan lewat detail usaha dengan bukti gambar.';

  @override
  String get usahaLoginFirstTitle => 'Masuk dulu ya';

  @override
  String get usahaClaimLoginBody =>
      'Klaim pengelolaan butuh akun, supaya admin bisa hubungi kamu.';

  @override
  String get usahaClaimSent => 'Klaim terkirim';

  @override
  String get usahaClaimSentBody =>
      'Admin akan memeriksa buktimu. Hasilnya muncul di halaman klaim.';

  @override
  String get usahaSeeClaims => 'Lihat klaim saya';

  @override
  String get usahaClaimFailed => 'Klaim gagal';

  @override
  String get usahaReportLoginBody =>
      'Laporan butuh akun supaya kami bisa tindak lanjuti.';

  @override
  String get usahaReportTitle => 'Laporkan masalah';

  @override
  String get usahaReportSubtitle => 'Apa yang salah dengan info usaha ini?';

  @override
  String get usahaReportSent => 'Laporan terkirim';

  @override
  String get usahaReportSentBody =>
      'Terima kasih. Admin akan memeriksa info usaha ini.';

  @override
  String get usahaReportFailed => 'Gagal melapor';

  @override
  String get usahaManagedByOwner => 'Dikelola pemilik';

  @override
  String get usahaManagedByLabel => 'Dikelola oleh';

  @override
  String get usahaClosedPermanentlyTitle => 'Usaha ini sudah tutup permanen';

  @override
  String get usahaClosedPermanentlyBody =>
      'Info tetap kami simpan sebagai catatan sejarah.';

  @override
  String get usahaCatalog => 'Katalog';

  @override
  String get usahaManageClaimBody => 'Ajukan klaim pengelolaan ke admin';

  @override
  String get usahaContactPhone => 'Telepon';

  @override
  String get usahaContactWhatsapp => 'WhatsApp';

  @override
  String get usahaContactWebsite => 'Website';

  @override
  String get usahaContactSocial => 'Media sosial';

  @override
  String get usahaContactMap => 'Peta';

  @override
  String get usahaContactEmpty => 'Kontak belum dicantumkan.';

  @override
  String get usahaLocationDistrict => 'Kecamatan';

  @override
  String get usahaLocationVillage => 'Desa';

  @override
  String get usahaLocationAddress => 'Alamat';

  @override
  String get usahaActionViewOnMap => 'Lihat di peta';

  @override
  String get usahaActionAddPhoto => 'Tambah foto';

  @override
  String get usahaActionSection => 'Aksi';

  @override
  String get usahaNoCoordinatesTitle => 'Lokasi usaha ini belum tersedia';

  @override
  String get usahaNoCoordinatesBody =>
      'Kami belum punya koordinatnya, jadi belum bisa dibuka di peta.';

  @override
  String get usahaActionMarkOnMap => 'Tandai lokasi di peta';

  @override
  String get usahaActionMarkOnMapBody =>
      'Usaha ini belum punya titik. Bantu tandai koordinatnya.';

  @override
  String get usahaContributorProposedBy => 'Diusulkan oleh';

  @override
  String get usahaPhotosTitle => 'Foto usaha';

  @override
  String get usahaPhotosEmpty =>
      'Belum ada foto dari pengunjung. Jadi yang pertama yuk.';

  @override
  String usahaMorePhotos(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lihat lainnya ($count foto)',
    );
    return '$_temp0';
  }

  @override
  String get usahaAllPhotos => 'Lihat semua foto & unggah';

  @override
  String get usahaClaimSheetTitle => 'Klaim usaha ini';

  @override
  String get usahaClaimSheetBody =>
      'Unggah bukti kepemilikan atau pengelolaan. Boleh foto toko, tangkapan layar WhatsApp, atau tangkapan layar media sosial (1 sampai 5 gambar).';

  @override
  String get usahaClaimEvidence => 'Bukti gambar';

  @override
  String get usahaClaimEvidenceHint => 'Foto toko, SS WA, atau SS sosmed';

  @override
  String get usahaClaimEvidenceShortTitle => 'Bukti kurang';

  @override
  String get usahaClaimEvidenceShort => 'Unggah minimal 1 bukti gambar ya.';

  @override
  String get usahaClaimSubmit => 'Kirim klaim';

  @override
  String get usahaActionSuggestEdit => 'Usulkan perubahan';

  @override
  String get usahaSuggestEditTitle => 'Usulkan perubahan';

  @override
  String get usahaSuggestEditIntro =>
      'Ubah yang perlu saja. Data di bawah sudah terisi dari usaha yang tayang. Admin meninjau sebelum diterapkan.';

  @override
  String get usahaSuggestEditSubmit => 'Kirim usulan';

  @override
  String get usahaSuggestEditSubmitting => 'Mengirim...';

  @override
  String get usahaSuggestEditSent => 'Usulan perubahan terkirim';

  @override
  String get usahaSuggestEditSentBody =>
      'Admin akan meninjau dulu. Statusnya bisa kamu pantau di Usulan saya.';

  @override
  String get usahaSuggestEditFailed => 'Usulan gagal';

  @override
  String get usahaSuggestEditLoginBody =>
      'Usulan perubahan butuh akun, supaya admin bisa hubungi kamu.';

  @override
  String get usahaNotFound => 'Usaha ini tidak ditemukan';

  @override
  String get usahaSeeList => 'Lihat daftar usaha';

  @override
  String get usahaProposalsTitle => 'Usulan usaha';

  @override
  String get usahaProposalsLoadFailed =>
      'Gagal memuat usulan. Periksa koneksi lalu coba lagi.';

  @override
  String get usahaProposalsLoadFailedTitle => 'Gagal memuat usulan';

  @override
  String get usahaProposalCancelTitle => 'Batalkan usulan?';

  @override
  String get usahaProposalCancelBody =>
      'Usulan yang dibatalkan tidak bisa dikembalikan.';

  @override
  String get usahaProposalsLoginGate => 'Masuk dulu untuk melihat usulan kamu';

  @override
  String get usahaProposalsEmpty => 'Belum ada usulan';

  @override
  String get usahaProposalsEmptyHint =>
      'Status usulan yang sudah ditinjau akan muncul di sini.';

  @override
  String get usahaSayaTitle => 'Usaha saya';

  @override
  String get usahaSayaLoadFailed =>
      'Gagal memuat usaha kamu. Periksa koneksi lalu coba lagi.';

  @override
  String usahaPendingChanges(String count) {
    return '$count perubahan menunggu';
  }

  @override
  String get usahaManage => 'Kelola';

  @override
  String get usahaManagePickChange =>
      'Pilih perubahan yang mau diajukan ke admin';

  @override
  String get usahaManageOperational => 'Ubah status buka';

  @override
  String get usahaManageItemAdd => 'Tambah item katalog';

  @override
  String get usahaManageCatalog => 'Kelola katalog';

  @override
  String get usahaManageCatalogBody => 'Ubah atau hapus item yang sudah ada';

  @override
  String get usahaManageRestore => 'Minta tayang lagi';

  @override
  String get usahaManageArchive => 'Minta arsipkan';

  @override
  String get usahaManageArchiveBody => 'Usaha disembunyikan dari daftar publik';

  @override
  String get usahaCatalogPick => 'Pilih item untuk diubah atau dihapus';

  @override
  String get usahaCatalogEmpty => 'Katalog masih kosong';

  @override
  String get usahaChangeSent => 'Pengajuan terkirim';

  @override
  String get usahaChangeSentBody =>
      'Admin akan meninjau dulu. Statusnya muncul di Usulan saya.';

  @override
  String get usahaChangeFailed => 'Gagal mengajukan';

  @override
  String get usahaItemName => 'Nama item';

  @override
  String get usahaItemNameHint => 'Nama item atau layanan';

  @override
  String get usahaItemDescription => 'Keterangan (opsional)';

  @override
  String get usahaItemPrice => 'Harga (opsional)';

  @override
  String get usahaItemPriceHint => 'Mis. Rp 15.000 / mulai Rp 50.000';

  @override
  String get usahaItemNameShortTitle => 'Nama kurang';

  @override
  String get usahaItemNameShort => 'Nama item minimal 2 huruf ya.';

  @override
  String get usahaItemSubmit => 'Kirim ke admin';

  @override
  String get usahaSayaLoginGate => 'Masuk dulu untuk mengelola usaha kamu';

  @override
  String get usahaSayaEmpty => 'Belum ada usaha yang kamu kelola';

  @override
  String get usahaSayaEmptyHint =>
      'Ajukan klaim di halaman detail usaha. Setelah disetujui admin, usahamu muncul di sini.';

  @override
  String get usahaPriceUnlisted => 'Harga belum dicantumkan';

  @override
  String get culinaryProposalsTitle => 'Usulan kuliner';

  @override
  String get culinaryPlacesTitle => 'Tempat kuliner';

  @override
  String get culinaryProposalsLoadFailed =>
      'Gagal memuat usulan. Periksa koneksi lalu coba lagi.';

  @override
  String get culinaryProposalsLoadFailedTitle => 'Gagal memuat usulan';

  @override
  String get culinaryProposalsLoginGate =>
      'Masuk dulu untuk melihat usulan kamu';

  @override
  String get culinaryProposalsEmpty => 'Belum ada usulan';

  @override
  String get culinaryProposalsEmptyHint =>
      'Status usulan yang sudah ditinjau akan muncul di sini.';

  @override
  String get culinaryProposalsEmptyCta => 'Usul kuliner baru';

  @override
  String get culinaryProposalsCancelTitle => 'Batalkan usulan?';

  @override
  String get culinaryProposalsCancelBody =>
      'Usulan yang dibatalkan tidak dikirim ke peninjau.';

  @override
  String get culinaryProposalsCancelFailed => 'Gagal membatalkan';

  @override
  String get culinaryCancelAction => 'Batalkan';

  @override
  String get culinaryKindNewCuisine => 'Usulan kuliner baru';

  @override
  String get culinaryKindNewPlace => 'Usulan usaha baru';

  @override
  String get culinaryKindCuisineEdit => 'Perbaikan data kuliner';

  @override
  String get culinaryKindPlaceEdit => 'Perbaikan data usaha';

  @override
  String get culinaryKindLink => 'Relasi kuliner-tempat';

  @override
  String get culinaryKindOperational => 'Status operasional usaha';

  @override
  String get culinaryKindArchive => 'Minta arsip';

  @override
  String get culinaryKindRestore => 'Minta tayang';

  @override
  String get culinaryRejectDuplicate => 'Sudah ada yang mirip';

  @override
  String get culinaryRejectIncomplete => 'Data belum lengkap';

  @override
  String get culinaryRejectInvalid => 'Data tidak valid';

  @override
  String get culinaryRejectUnverifiable => 'Belum bisa diverifikasi';

  @override
  String get culinaryRejectAttribution => 'Atribusi gambar belum lengkap';

  @override
  String get culinaryRejectViolation => 'Melanggar ketentuan';

  @override
  String get culinaryRejectStale => 'Data dasar sudah berubah';

  @override
  String get culinaryRejectOther => 'Alasan lain';

  @override
  String get exploreHubTitle => 'Eksplorasi';

  @override
  String get exploreComingSoon => 'Segera hadir';

  @override
  String get exploreCategoryFallbackTitle => 'Kategori';

  @override
  String get exploreCategoryUnavailable => 'Kategori ini belum tersedia.';

  @override
  String get exploreCategoryUnavailableBody =>
      'Kami sedang menyiapkan kontennya. Balik lagi nanti ya.';

  @override
  String get exploreShowComingSoon => 'Lihat yang segera hadir';

  @override
  String get exploreHideComingSoon => 'Sembunyikan yang segera hadir';

  @override
  String get exploreCategoryWilayah => 'Wilayah';

  @override
  String get exploreCategoryWilayahSubtitle => 'Kecamatan dan desa di Sambas';

  @override
  String get exploreCategoryWisata => 'Wisata';

  @override
  String get exploreCategoryWisataSubtitle => 'Destinasi di Sambas';

  @override
  String get placeListSubtitle => 'Destinasi dan tempat menarik di Sambas';

  @override
  String get placeHeroSemantics =>
      'Ilustrasi keluarga menjelajah Istana Alwatzikhoebillah di tepi sungai';

  @override
  String get exploreCategoryKuliner => 'Kuliner';

  @override
  String get exploreCategoryKulinerSubtitle => 'Makanan khas Sambas';

  @override
  String get exploreCategoryUsahaSubtitle => 'UMKM dan jasa lokal';

  @override
  String get exploreCategoryLayanan => 'Layanan Publik';

  @override
  String get exploreCategoryLayananSubtitle =>
      'Nomor ambulans dan pemadam per kecamatan';

  @override
  String get layananTitle => 'Layanan Publik';

  @override
  String get layananListSubtitle =>
      'Nomor darurat dan layanan publik di Sambas';

  @override
  String get layananHeroSemantics =>
      'Ilustrasi petugas ambulans dan pemadam membantu warga';

  @override
  String get layananFilterTitle => 'Filter layanan';

  @override
  String get layananPickKecamatan => 'Pilih kecamatan';

  @override
  String get layananEmpty => 'Belum ada nomor layanan';

  @override
  String get layananEmptyHint =>
      'Tahu nomor ambulans atau pemadam di sekitarmu? Boleh kamu usulkan.';

  @override
  String get layananEmptyFilter => 'Belum ada nomor yang cocok';

  @override
  String get layananEmptyFilterHint =>
      'Coba ubah filter atau usulkan nomor baru ya.';

  @override
  String get layananCategoryEmpty => 'Belum ada nomor';

  @override
  String get layananPropose => 'Usulkan';

  @override
  String get layananProposeEdit => 'Usulkan perbaikan';

  @override
  String get layananCall => 'Telepon';

  @override
  String layananCheckedOn(String date) {
    return 'Dicek $date';
  }

  @override
  String get layananLoadFailed => 'Gagal memuat layanan';

  @override
  String get layananNotFound => 'Layanan tidak ditemukan';

  @override
  String get layananPhone => 'Nomor telepon';

  @override
  String get layananPhoneNote => 'Keterangan nomor (opsional)';

  @override
  String get layananPhoneNoteHint => 'Misal shift malam atau pos A';

  @override
  String get layananAddPhone => 'Tambah nomor lainnya';

  @override
  String get layananRemovePhone => 'Hapus nomor';

  @override
  String get layananPhones => 'Nomor telepon';

  @override
  String layananPhoneCount(int count) {
    return '$count nomor';
  }

  @override
  String get layananPickPhone => 'Pilih nomor';

  @override
  String get layananLogo => 'Logo (opsional)';

  @override
  String get layananPickCategory => 'Pilih kategori';

  @override
  String get layananWaitUpload => 'Tunggu upload logo selesai';

  @override
  String get layananRemoveFailedLogo => 'Hapus logo yang gagal diunggah dulu';

  @override
  String get layananUploadImageFailed => 'Gagal mengunggah logo';

  @override
  String get layananKecamatan => 'Kecamatan';

  @override
  String get layananAddress => 'Alamat (opsional)';

  @override
  String get layananNote => 'Catatan (opsional)';

  @override
  String get layananWhatsapp => 'WhatsApp';

  @override
  String get layananMap => 'Buka peta';

  @override
  String get layananName => 'Nama instansi';

  @override
  String get layananCategory => 'Kategori';

  @override
  String get layananCategoriesFailed =>
      'Kategori belum bisa dimuat. Coba buka lagi nanti.';

  @override
  String get layananFormInvalid =>
      'Kategori, nama, minimal satu nomor, dan kecamatan wajib diisi';

  @override
  String get layananSending => 'Mengirim...';

  @override
  String get layananSubmit => 'Kirim usulan';

  @override
  String get layananMyProposals => 'Usulan saya';

  @override
  String get layananProposalsEmpty => 'Kamu belum punya usulan';

  @override
  String get layananStatusPending => 'Menunggu tinjauan';

  @override
  String get layananStatusRevision => 'Perlu perbaikan';

  @override
  String get layananStatusApproved => 'Sudah tayang';

  @override
  String get layananStatusRejected => 'Ditolak';

  @override
  String get exploreCategoryKarya => 'Karya';

  @override
  String get exploreCategoryKaryaSubtitle => 'Musik dan film berbau Sambas';

  @override
  String get karyaTitle => 'Karya';

  @override
  String get karyaListSubtitle => 'Musik, film, dan buku dari Sambas';

  @override
  String get karyaHeroSemantics =>
      'Ilustrasi warga berkarya musik, film, dan digital di rumah tradisional';

  @override
  String get karyaLoadFailed => 'Gagal memuat karya';

  @override
  String get karyaNotFound => 'Karya tidak ditemukan';

  @override
  String get karyaEmpty => 'Belum ada karya';

  @override
  String get karyaEmptyHint =>
      'Tahu lagu, film, atau buku Sambas? Kamu bisa usulkan.';

  @override
  String get karyaEmptyFilter => 'Belum ada karya yang cocok';

  @override
  String get karyaEmptyFilterHint =>
      'Coba ubah filter atau cari dengan kata lain ya.';

  @override
  String get karyaSearchPlaceholder => 'Cari judul karya...';

  @override
  String get karyaKindMusic => 'Musik';

  @override
  String get karyaKindFilm => 'Film';

  @override
  String get karyaKindBook => 'Buku';

  @override
  String get karyaYear => 'Tahun';

  @override
  String karyaYearLabel(int year) {
    return 'Tahun $year';
  }

  @override
  String get karyaCredits => 'Kredit';

  @override
  String get karyaAccess => 'Akses karya';

  @override
  String get karyaAccessEmpty => 'Belum ada tautan akses';

  @override
  String get karyaAccessKindListen => 'Dengarkan';

  @override
  String get karyaAccessKindWatch => 'Tonton';

  @override
  String get karyaAccessKindTrailer => 'Trailer';

  @override
  String get karyaAccessKindBuy => 'Beli';

  @override
  String get karyaAccessKindRead => 'Baca';

  @override
  String get karyaAccessKindStream => 'Streaming';

  @override
  String get karyaAccessKindOfficial => 'Situs resmi';

  @override
  String get karyaAccessKindOther => 'Lainnya';

  @override
  String get karyaContribute => 'Usulkan karya';

  @override
  String get karyaContributeMusic => 'Usul lagu';

  @override
  String get karyaContributeFilm => 'Usul film';

  @override
  String get karyaContributeBook => 'Usul buku';

  @override
  String get karyaContributePickTitle => 'Usulkan karya apa?';

  @override
  String get karyaContributePickSubtitle =>
      'Pilih musik, film, atau buku. Tahun dan kaitan Sambas dilengkapi saat tinjauan.';

  @override
  String get karyaFormQuickHint =>
      'Unggah cover kalau ada, isi judul, pilih nama kreator, lalu tautan dengar, tonton, atau baca kalau kamu punya. Tim melengkapi sisanya sebelum tayang.';

  @override
  String get karyaFormEditHint =>
      'Ubah data yang salah atau kurang. Tim meninjau usulanmu sebelum perubahan tayang di katalog.';

  @override
  String get karyaFormUploadCoverMusic => 'Tambah cover';

  @override
  String get karyaFormUploadCoverFilm => 'Tambah poster';

  @override
  String get karyaCoverCtaAddMusic => 'Tambah cover';

  @override
  String get karyaCoverCtaAddFilm => 'Tambah poster';

  @override
  String get karyaCoverCtaAddBook => 'Tambah cover';

  @override
  String get karyaCoverPageTitle => 'Usulkan sampul';

  @override
  String get karyaCoverPageHint =>
      'Pilih gambar dulu, lalu kirim usulan. Verifikator akan meninjau sebelum tayang.';

  @override
  String get karyaCoverSubmitNeedImage => 'Pilih cover atau poster dulu ya';

  @override
  String get karyaFormAccessSectionHint =>
      'Link tempat orang dengar, tonton, atau beli karya ini (https).';

  @override
  String get karyaFormSambasSectionHint =>
      'Opsional - hubungan karya dengan bahasa, tempat, atau budaya Sambas.';

  @override
  String get karyaSambasSectionOptional => 'Kaitan dengan Sambas (opsional)';

  @override
  String get karyaFormTitleHintMusic => 'Judul lagu';

  @override
  String get karyaFormTitleHintFilm => 'Judul film';

  @override
  String get karyaFormTitleHintBook => 'Judul buku';

  @override
  String get karyaFormCreditNameMusic => 'Nama penyanyi';

  @override
  String get karyaFormCreditNameFilm => 'Rumah produksi / channel';

  @override
  String get karyaFormCreditNameBook => 'Nama penulis';

  @override
  String get karyaFormCreditNameHintMusic =>
      'Pilih dari daftar, atau buat nama baru di sheet';

  @override
  String get karyaFormCreditNameHintFilm =>
      'Channel, rumah produksi, pembuat, atau nama orang - pilih dari daftar atau buat baru';

  @override
  String get karyaFormCreditNameRequired => 'Nama kreator minimal 2 karakter';

  @override
  String get karyaFormKreatorSuggestPick => 'Pilih kreator ini';

  @override
  String get karyaKreatorSheetTitle => 'Pilih kreator';

  @override
  String get karyaKreatorSheetIntro =>
      'Pilih dari daftar, atau ketik nama baru.';

  @override
  String get karyaKreatorSheetHint => 'Cari kreator…';

  @override
  String get karyaKreatorSheetEmpty => 'Tidak ada kreator yang cocok.';

  @override
  String get karyaKreatorSheetError =>
      'Gagal memuat daftar kreator. Coba lagi.';

  @override
  String karyaKreatorSheetCount(int count) {
    return '$count kreator';
  }

  @override
  String karyaKreatorSheetUseNew(String name) {
    return 'Pakai \"$name\" sebagai kreator baru';
  }

  @override
  String get karyaKreatorFieldPick => 'Pilih nama';

  @override
  String get karyaFormAlbum => 'Album';

  @override
  String get karyaFormAlbumPick => 'Pilih album (opsional)';

  @override
  String get karyaAlbumSheetTitle => 'Pilih album';

  @override
  String get karyaAlbumSheetIntro =>
      'Pilih dari album kreator yang terlibat, atau ketik judul baru.';

  @override
  String get karyaAlbumSheetHint => 'Cari atau ketik judul album';

  @override
  String get karyaAlbumSheetEmpty =>
      'Belum ada album dari kreator ini. Ketik judul untuk membuat album baru.';

  @override
  String get karyaAlbumSheetError =>
      'Gagal memuat album. Kamu tetap bisa mengetik judul baru.';

  @override
  String karyaAlbumSheetUseNew(String title) {
    return 'Buat album \"$title\"';
  }

  @override
  String get karyaAlbumSheetClear => 'Hapus album';

  @override
  String karyaMusicAlbumMeta(String title) {
    return 'Album $title';
  }

  @override
  String kreatorAlbumHeading(String title) {
    return 'Album: $title';
  }

  @override
  String get karyaKreatorFieldChange => 'Ganti';

  @override
  String get karyaContributeSubmit => 'Kirim usulan';

  @override
  String get karyaContributeBusy => 'Mengirim...';

  @override
  String get karyaProposeSuccess => 'Usulan karya kamu sudah dikirim';

  @override
  String get karyaProposeEdit => 'Usulkan perbaikan';

  @override
  String get karyaProposeAccessLink => 'Usulkan tautan akses';

  @override
  String get karyaProposalsTitle => 'Usulan karya saya';

  @override
  String get karyaProposalsEmpty => 'Kamu belum punya usulan karya';

  @override
  String get karyaProposalKindNew => 'Usulan karya baru';

  @override
  String get karyaProposalKindEdit => 'Perbaikan data karya';

  @override
  String get karyaProposalKindExcerpt => 'Usulan cuplikan';

  @override
  String get karyaStatusPending => 'Menunggu tinjauan';

  @override
  String get karyaStatusRevision => 'Perlu perbaikan';

  @override
  String get karyaStatusApproved => 'Sudah tayang';

  @override
  String get karyaStatusRejected => 'Ditolak';

  @override
  String get karyaSambasSection => 'Kaitan dengan Sambas';

  @override
  String get karyaSambasEmpty => 'Belum ada catatan kaitan';

  @override
  String get karyaSambasType => 'Jenis kaitan';

  @override
  String get karyaSambasNote => 'Catatan kaitan';

  @override
  String get karyaSambasNoteHint =>
      'Singkat saja, misal asal kreator atau temanya';

  @override
  String get karyaSambasTypeCreatorOrigin => 'Asal kreator';

  @override
  String get karyaSambasTypeLanguage => 'Bahasa';

  @override
  String get karyaSambasTypeLocation => 'Lokasi';

  @override
  String get karyaSambasTypeTheme => 'Tema';

  @override
  String get karyaSambasTypeOther => 'Lainnya';

  @override
  String get karyaFilterTitle => 'Filter karya';

  @override
  String get karyaFilterApply => 'Terapkan';

  @override
  String get karyaFilterReset => 'Atur ulang';

  @override
  String get karyaFilterYear => 'Tahun';

  @override
  String get karyaFilterYearHint => 'Contoh 2019';

  @override
  String get karyaFilterLanguage => 'Bahasa';

  @override
  String get karyaFilterLanguageHint => 'Contoh sbs atau id';

  @override
  String get karyaFilterSambasType => 'Jenis kaitan Sambas';

  @override
  String get karyaFilterSambasAll => 'Semua kaitan';

  @override
  String get karyaRelatedSection => 'Terkait';

  @override
  String get karyaRelatedKindPlace => 'Tempat';

  @override
  String get karyaRelatedKindWord => 'Kata';

  @override
  String get karyaRelatedKindArticle => 'Artikel';

  @override
  String get karyaRelatedKindEvent => 'Acara';

  @override
  String get karyaRelatedKindUsaha => 'Usaha';

  @override
  String get karyaRelatedKindKreator => 'Kreator';

  @override
  String get karyaRelatedKindKarya => 'Karya';

  @override
  String get karyaExcerptSection => 'Cuplikan';

  @override
  String get karyaExcerptEmpty => 'Belum ada cuplikan yang tayang';

  @override
  String get karyaExcerptEndLabel => 'Label akhir (opsional)';

  @override
  String get karyaExcerptEndLabelHint => 'Misal bait 2 atau menit 01:35';

  @override
  String get karyaExcerptFairQuoteTooLong =>
      'Cuplikan wajar maksimal 4 baris atau 500 karakter. Kurangi teks atau pilih status hak yang cocok.';

  @override
  String get karyaExcerptFullRequiresA2 =>
      'Teks sepanjang ini hanya boleh dengan status ada izin, berlisensi, atau domain publik';

  @override
  String get karyaExcerptHint =>
      'Cuplikan fair quote maksimal 4 baris atau 500 karakter. Teks lebih panjang hanya kalau haknya jelas (izin, lisensi, atau domain publik) plus catatan hak.';

  @override
  String get karyaExcerptKind => 'Jenis cuplikan';

  @override
  String get karyaExcerptKindBookQuote => 'Kutipan buku';

  @override
  String get karyaExcerptKindDialogue => 'Dialog';

  @override
  String get karyaExcerptKindLyrics => 'Lirik';

  @override
  String get karyaExcerptKindOther => 'Lainnya';

  @override
  String get karyaExcerptRights => 'Status hak';

  @override
  String get karyaExcerptRightsFairQuote => 'Cuplikan wajar';

  @override
  String get karyaExcerptRightsLicensed => 'Berlisensi';

  @override
  String get karyaExcerptRightsNote => 'Catatan hak (opsional)';

  @override
  String get karyaExcerptRightsNoteHint =>
      'Opsional - jelaskan izin atau sumber lisensinya';

  @override
  String get karyaExcerptRightsNoteRequired =>
      'Catatan hak wajib diisi untuk teks berizin/lisensi/domain publik';

  @override
  String get karyaExcerptRightsPermission => 'Ada izin';

  @override
  String get karyaExcerptRightsPublicDomain => 'Domain publik';

  @override
  String get karyaExcerptRightsUnknown => 'Pilih status hak yang jelas dulu';

  @override
  String get karyaExcerptSourceUrl => 'URL sumber (opsional)';

  @override
  String get karyaExcerptSourceUrlHint => 'Tautan sumber asli (https)';

  @override
  String get karyaExcerptSourceUrlInvalid =>
      'URL sumber tidak valid. Pakai https yang lengkap ya.';

  @override
  String get karyaExcerptStartLabel => 'Label awal (opsional)';

  @override
  String get karyaExcerptStartLabelHint => 'Misal bait 1 atau menit 01:20';

  @override
  String get karyaExcerptText => 'Teks cuplikan';

  @override
  String get karyaExcerptTextHint =>
      'Tempel lirik atau dialog yang mau diusulkan';

  @override
  String get karyaExcerptTextRequired => 'Teks cuplikan wajib diisi';

  @override
  String get karyaProposeExcerpt => 'Usulkan cuplikan';

  @override
  String get karyaAppearsInWordTitle => 'Muncul di karya';

  @override
  String get karyaLemmaLinkAction => 'Tautkan lemma';

  @override
  String get karyaLemmaLinkSuccess => 'Lemma ditautkan';

  @override
  String get karyaLemmaLinkFailed => 'Gagal menautkan lemma';

  @override
  String get karyaLemmaLinkNotFoundInText =>
      'Lemma tidak ditemukan di teks cuplikan';

  @override
  String get karyaLemmaLinkLoginFirst => 'Masuk dulu untuk menautkan lemma';

  @override
  String get karyaFormInvalid => 'Judul dan nama kreator wajib diisi';

  @override
  String get karyaFormKindRequired => 'Pilih jenis karya dulu';

  @override
  String get karyaFormTitleRequired => 'Judul karya minimal 2 karakter';

  @override
  String get karyaFormYearInvalid => 'Isi tahun rilis yang valid (1800-2100)';

  @override
  String get karyaFormSambasRequired =>
      'Minimal satu kaitan dengan Sambas wajib diisi';

  @override
  String get karyaFormCreditRequired =>
      'Minimal satu kredit (nama + peran) wajib diisi';

  @override
  String get karyaFormCreditVocalRequired =>
      'Untuk musik, minimal satu kredit dengan peran Penyanyi';

  @override
  String get karyaFormCreditFilmRequired =>
      'Untuk film, minimal satu kredit wajib diisi';

  @override
  String get karyaFormCreditHintMusic =>
      'Pilih penyanyi utama. Kamu bisa tambah musisi lain.';

  @override
  String get karyaFormCreditHintFilm =>
      'Tambah sutradara, pemain, atau tim produksi yang relevan.';

  @override
  String get karyaFormCreditHintBook =>
      'Tambah penulis, penerjemah, atau penerbit yang relevan.';

  @override
  String get karyaCreditRoleAuthor => 'Penulis';

  @override
  String get karyaCreditRoleTranslator => 'Penerjemah';

  @override
  String get karyaCreditRoleEditor => 'Editor';

  @override
  String get karyaCreditRoleIllustrator => 'Ilustrator';

  @override
  String get karyaCreditRolePublisher => 'Penerbit';

  @override
  String get kreatorTitle => 'Kreator';

  @override
  String get kreatorLoadFailed => 'Gagal memuat profil kreator';

  @override
  String get kreatorNotFound => 'Profil kreator tidak ditemukan';

  @override
  String get kreatorKindPerson => 'Orang';

  @override
  String get kreatorKindGroup => 'Grup';

  @override
  String get kreatorBioEmpty => 'Bio belum diisi. Data bisa dilengkapi nanti.';

  @override
  String get kreatorLinks => 'Tautan';

  @override
  String get kreatorKaryaSection => 'Karya';

  @override
  String get kreatorKaryaEmpty =>
      'Belum ada karya yang terhubung ke profil ini';

  @override
  String get kreatorProposeKarya => 'Usulkan karya';

  @override
  String get kreatorClaimAction => 'Klaim profil ini';

  @override
  String get kreatorClaimActionHint =>
      'Kalau ini kamu atau grupmu, kirim bukti singkat';

  @override
  String get kreatorClaimTitle => 'Klaim profil kreator';

  @override
  String get kreatorClaimSubtitle =>
      'Tim akan meninjau dulu. Bukti tidak ditampilkan ke publik.';

  @override
  String get kreatorClaimProof => 'Catatan bukti';

  @override
  String get kreatorClaimProofHint =>
      'Misal akun resmi, tautan, atau penjelasan singkat';

  @override
  String get kreatorClaimProofShort => 'Catatan bukti minimal 8 karakter';

  @override
  String get kreatorClaimSubmit => 'Kirim klaim';

  @override
  String get kreatorClaimSuccess => 'Klaim kamu sudah dikirim';

  @override
  String get karyaFormKind => 'Jenis karya';

  @override
  String get karyaFormPickKind => 'Pilih jenis';

  @override
  String get karyaFormTitle => 'Judul';

  @override
  String get karyaFormTitleHint => 'Judul lagu atau film';

  @override
  String get karyaFormYearHint => 'Contoh 2019';

  @override
  String get karyaFormRemoveSambas => 'Hapus kaitan Sambas';

  @override
  String get karyaFormRemoveCredit => 'Hapus kredit';

  @override
  String get karyaFormRemoveAccess => 'Hapus tautan akses';

  @override
  String get karyaFormAddSambas => 'Tambah kaitan Sambas';

  @override
  String get karyaFormCreditRole => 'Peran';

  @override
  String get karyaFormCreditName => 'Nama';

  @override
  String get karyaFormCreditNameHint => 'Nama orang atau grup';

  @override
  String get karyaFormAddCredit => 'Tambah kredit';

  @override
  String get karyaFormAccessKind => 'Jenis tautan';

  @override
  String get karyaFormAccessLabel => 'Label tombol';

  @override
  String get karyaFormAccessLabelHint => 'Misal Dengarkan di Spotify';

  @override
  String get karyaFormAccessUrl => 'URL';

  @override
  String get karyaFormAccessUrlHint => 'Tautan sumber asli (https)';

  @override
  String get karyaFormCoverMusic => 'Cover lagu';

  @override
  String get karyaFormCoverFilm => 'Poster film';

  @override
  String get karyaFormCoverHintMusic =>
      'Opsional - kotak 1:1, tampil di daftar dan detail lagu';

  @override
  String get karyaFormCoverHintFilm =>
      'Opsional - poster 2:3, tampil di daftar dan detail film';

  @override
  String get karyaFormCoverHintBook =>
      'Opsional - cover 2:3, tampil di daftar dan detail buku';

  @override
  String get karyaFormTrailerUrl => 'URL trailer';

  @override
  String get karyaFormTrailerUrlHint =>
      'Opsional - tautan https trailer (YouTube, dll)';

  @override
  String get karyaFormListenUrl => 'Tautan dengar';

  @override
  String get karyaFormListenUrlHint =>
      'Opsional - tautan https tempat mendengar (Spotify, YouTube, dll)';

  @override
  String get karyaFormWatchUrl => 'Tautan tonton';

  @override
  String get karyaFormWatchUrlHint =>
      'Opsional - tautan https tempat menonton, bukan trailer';

  @override
  String get karyaFormReadUrl => 'Tautan baca';

  @override
  String get karyaFormReadUrlHint =>
      'Opsional - tautan https tempat membaca (perpustakaan digital, dll)';

  @override
  String get karyaFormBuyUrl => 'Tautan beli';

  @override
  String get karyaFormBuyUrlHint =>
      'Opsional - tautan https toko atau marketplace';

  @override
  String get karyaFormBookAccessKind => 'Jenis tautan';

  @override
  String get karyaFormAccessUrlInvalid =>
      'Tautan tidak valid. Coba domain seperti youtube.com';

  @override
  String get karyaFormWaitUpload => 'Tunggu upload cover selesai';

  @override
  String get karyaFormRemoveFailedPhoto =>
      'Hapus cover yang gagal diunggah dulu';

  @override
  String get karyaFormAddAccess => 'Tambah tautan akses';

  @override
  String get karyaCreditRoleVocal => 'Penyanyi';

  @override
  String get karyaCreditRoleFeat => 'Feat';

  @override
  String get karyaCreditRoleSongwriter => 'Penulis lagu';

  @override
  String get karyaCreditRoleComposer => 'Komposer';

  @override
  String get karyaCreditRoleProducer => 'Produser';

  @override
  String get karyaCreditRoleArranger => 'Aransemen';

  @override
  String get karyaCreditRoleBandMember => 'Anggota band';

  @override
  String get karyaCreditRoleDirector => 'Sutradara';

  @override
  String get karyaCreditRoleCast => 'Pemeran';

  @override
  String get karyaCreditRoleWriter => 'Penulis skenario';

  @override
  String get karyaCreditRoleCinematographer => 'Sinema';

  @override
  String get karyaCreditRoleOther => 'Lainnya';

  @override
  String get karyaMusicReleaseSingle => 'Single';

  @override
  String get karyaMusicReleaseAlbumTrack => 'Lagu album';

  @override
  String get karyaMusicReleaseOther => 'Lainnya';

  @override
  String get karyaMusicIsCoverBadge => 'Cover';

  @override
  String get karyaMusicListenEmpty => 'Belum ada tautan dengar';

  @override
  String get karyaFormFilmType => 'Jenis film';

  @override
  String get karyaFormFilmTypePick => 'Pilih jenis film';

  @override
  String get karyaFilmTypeFeature => 'Film';

  @override
  String get karyaFilmTypeShort => 'Film pendek';

  @override
  String get karyaFilmTypeDocumentary => 'Dokumenter';

  @override
  String get karyaFilmTypeOther => 'Lainnya';

  @override
  String karyaFilmRuntimeMinutes(int minutes) {
    return '$minutes mnt';
  }

  @override
  String get karyaFilmWatchEmpty => 'Belum ada tautan tonton';

  @override
  String get karyaFormBookType => 'Jenis buku';

  @override
  String get karyaFormBookTypePick => 'Pilih jenis buku';

  @override
  String get karyaBookTypeNovel => 'Novel';

  @override
  String get karyaBookTypePoetry => 'Puisi';

  @override
  String get karyaBookTypeShortStory => 'Cerpen';

  @override
  String get karyaBookTypeNonfiction => 'Nonfiksi';

  @override
  String get karyaBookTypeOther => 'Lainnya';

  @override
  String get karyaBookAccessEmpty => 'Belum ada tautan baca atau beli';

  @override
  String get exploreCategoryAcara => 'Acara';

  @override
  String get exploreCategoryAcaraSubtitle => 'Festival, pameran, dan kegiatan';

  @override
  String get exploreCategoryPantun => 'Pantun';

  @override
  String get exploreCategoryPantunSubtitle =>
      'Berbalas pantun bersama warga Sambas';

  @override
  String get exploreCategoryPermainan => 'Permainan';

  @override
  String get exploreCategoryPermainanSubtitle =>
      'Teka-teki dan permainan Sambas';

  @override
  String get exploreCategoryEnsiklopedia => 'Ensiklopedia';

  @override
  String get exploreCategoryEnsiklopediaSubtitle =>
      'Sejarah, kisah, karya, dan tradisi';

  @override
  String get tujumanTitle => 'Tujuman';

  @override
  String get tujumanListSubtitle => 'Tebak kata Melayu Sambas hari ini';

  @override
  String get tujumanTagline => 'Isi petak, tebak kata hari ini.';

  @override
  String get tujumanPracticeTitle => 'Latihan';

  @override
  String get tujumanClueLabel => 'Petunjuk';

  @override
  String get tujumanClueSheetTitle => 'Petunjuk';

  @override
  String get tujumanClueOpenSemantics => 'Lihat petunjuk lengkap';

  @override
  String get tujumanClueKindTranslation => 'Terjemahan';

  @override
  String get tujumanClueKindDefinition => 'Definisi';

  @override
  String get tujumanClueMoreTitle => 'Makna lain';

  @override
  String get tujumanPadBackspaceSemantics => 'Hapus huruf';

  @override
  String get tujumanHowToCta => 'Cara main';

  @override
  String get tujumanPracticeSearchCta => 'Cari';

  @override
  String get tujumanPracticeSearchDictionarySemantics =>
      'Cari di kamus, Indonesia ke Sambas';

  @override
  String get tujumanHowToTitle => 'Cara bermain';

  @override
  String get tujumanHowToStepClue =>
      'Baca petunjuk, lalu tebak kata Melayu Sambas yang dimaksud.';

  @override
  String get tujumanHowToStepTiles =>
      'Jumlah petak sama dengan jumlah huruf jawaban.';

  @override
  String get tujumanHowToStepType =>
      'Ketik huruf di pad, lalu tekan Kirim tebakan.';

  @override
  String get tujumanHowToStepLives =>
      'Kamu punya 6 nyawa. Tebakan salah yang valid memakan 1 nyawa. Kata di luar kamus, panjang tidak cocok, atau tebakan ulang tidak memakan nyawa.';

  @override
  String get tujumanHowToStepDaily =>
      'Kata harian ganti tiap hari dan tiap pemain bisa dapat kata yang berbeda. Mode latihan tidak memengaruhi streak.';

  @override
  String get tujumanHowToColorsTitle => 'Arti warna';

  @override
  String get tujumanHowToColorCorrect =>
      'Hijau: huruf benar dan posisinya tepat.';

  @override
  String get tujumanHowToColorPresent =>
      'Kuning: huruf ada di kata, tapi posisinya belum tepat.';

  @override
  String get tujumanHowToColorAbsent => 'Abu: huruf tidak ada di kata.';

  @override
  String get tujumanHowToPadNote =>
      'Warna yang sama juga muncul di tombol pad.';

  @override
  String get tujumanHowToExampleTitle => 'Contoh';

  @override
  String get tujumanHowToExampleCaption => 'Jawaban BATU, tebakan BUKA.';

  @override
  String get tujumanHowToClose => 'Mengerti';

  @override
  String get tujumanGuessHint => 'Tebak kata kamus';

  @override
  String get tujumanSubmitCta => 'Kirim tebakan';

  @override
  String get tujumanSubmitting => 'Mengirim...';

  @override
  String tujumanLivesRemaining(int count) {
    return 'Sisa nyawa: $count';
  }

  @override
  String tujumanStreakLabel(int count) {
    return 'Streak: $count hari';
  }

  @override
  String get tujumanToastNotInDict => 'Kata belum ada di kamus';

  @override
  String get tujumanToastWrongLength => 'Panjang huruf tidak cocok';

  @override
  String get tujumanToastAlreadyGuessed => 'Kamu sudah pernah menebak kata itu';

  @override
  String tujumanToastVariantOf(String lemma) {
    return 'Kurang tepat, kamu bisa coba $lemma?';
  }

  @override
  String get tujumanEmptyToday =>
      'Puzzle hari ini belum tersedia. Coba lagi nanti ya.';

  @override
  String get tujumanEmptyPractice =>
      'Puzzle latihan belum tersedia. Coba lagi nanti ya.';

  @override
  String get tujumanErrorConnection =>
      'Koneksi lagi bermasalah. Cek internet kamu, lalu coba lagi ya.';

  @override
  String get tujumanWinTitle => 'Pas. Kata hari ini kebuka.';

  @override
  String get tujumanWinTitlePractice => 'Pas. Kata latihannya kebuka.';

  @override
  String tujumanWinSubtitle(int tries) {
    return 'Terbuka dalam $tries tebakan';
  }

  @override
  String get tujumanLoseTitle => 'Nyawa habis';

  @override
  String get tujumanLoseSubtitle =>
      'Besok ada puzzle baru. Kamu masih bisa latihan.';

  @override
  String get tujumanLoseSubtitlePractice => 'Main lagi buat coba kata lain.';

  @override
  String get tujumanSolutionLabel => 'Jawaban';

  @override
  String get tujumanLearnWord => 'Pelajari kata';

  @override
  String get tujumanLearnShort => 'Pelajari';

  @override
  String get tujumanShare => 'Bagikan';

  @override
  String get tujumanShareFeed => 'Linimasa';

  @override
  String get tujumanShareFeedBusy => 'Mengirim...';

  @override
  String get tujumanShareFeedDone => 'Sudah masuk linimasa';

  @override
  String get tujumanShareFeedFailed =>
      'Gagal membagikan ke linimasa. Coba lagi.';

  @override
  String get tujumanShareSheetTitle => 'Bagikan kemenanganmu';

  @override
  String get tujumanShareTargetLinimasaSubtitle =>
      'Tampil di beranda dan profilmu, orang lain bisa berkomentar';

  @override
  String get tujumanShareTargetJinye => 'Jinye';

  @override
  String get tujumanShareTargetJinyeSubtitle =>
      'Jadi status Jinye berisi gambar tebakanmu';

  @override
  String get tujumanShareTargetSystem => 'Bagikan ke aplikasi lain';

  @override
  String get tujumanShareTargetSystemSubtitle =>
      'Kirim teks emoji lewat WhatsApp dan aplikasi lain';

  @override
  String get tujumanShareConfirmLinimasaTitle => 'Bagikan ke linimasa?';

  @override
  String get tujumanShareConfirmLinimasaBody =>
      'Gambar tebakanmu tampil publik di linimasa dan profilmu. Satu puzzle hanya sekali.';

  @override
  String get tujumanShareConfirmJinyeTitle => 'Bagikan ke Jinye?';

  @override
  String get tujumanShareConfirmJinyeBody =>
      'Gambar tebakanmu jadi status Jinye yang bisa dilihat semua orang. Jinye dibatasi per jam.';

  @override
  String get tujumanShareConfirmSend => 'Bagikan';

  @override
  String get tujumanShareCaptionHint => 'Caption tambahan (opsional)';

  @override
  String get tujumanShareConfirmSystemTitle => 'Bagikan ke aplikasi lain?';

  @override
  String get tujumanShareConfirmSystemBody =>
      'Teks tebakan dan tautan siap dibagikan. Kamu bisa menambah catatan singkat.';

  @override
  String get tujumanShareCaptionTooLong => 'Caption terlalu panjang';

  @override
  String get tujumanShareTemplateLabel => 'Pratinjau teks';

  @override
  String get tujumanShareJinyeDone => 'Sudah jadi Jinye';

  @override
  String get tujumanShareJinyeFailed => 'Gagal membagikan ke Jinye. Coba lagi.';

  @override
  String tujumanShareJinyeCaptionDaily(int tries) {
    return 'Menyelesaikan Tujuman harian dalam $tries tebakan';
  }

  @override
  String tujumanShareJinyeCaptionPractice(int tries) {
    return 'Menyelesaikan latihan Tujuman dalam $tries tebakan';
  }

  @override
  String get tujumanShareDetailTitle => 'Tujuman';

  @override
  String get tujumanShareDetailPlay => 'Main Tujuman';

  @override
  String get tujumanShareDetailNotFound =>
      'Share Tujuman ini sudah tidak tersedia.';

  @override
  String get tujumanShareDetailLoadFailed =>
      'Gagal memuat share Tujuman. Coba lagi ya.';

  @override
  String get wordCardShareSheetTitle => 'Bagikan kartu';

  @override
  String get wordCardShareTargetLinimasaSubtitle =>
      'Tampil di beranda dan profilmu dengan gambar kartu';

  @override
  String get wordCardShareTargetJinyeSubtitle =>
      'Jadi status Jinye berisi gambar kartu';

  @override
  String get wordCardShareConfirmLinimasaTitle => 'Bagikan ke linimasa?';

  @override
  String get wordCardShareConfirmLinimasaBody =>
      'Gambar kartumu tampil publik di linimasa dan profilmu. Satu kata maksimal sekali per hari.';

  @override
  String get wordCardShareConfirmJinyeTitle => 'Bagikan ke Jinye?';

  @override
  String get wordCardShareConfirmJinyeBody =>
      'Gambar kartumu jadi status Jinye yang bisa dilihat semua orang.';

  @override
  String get wordCardShareConfirmSystemTitle => 'Bagikan ke aplikasi lain?';

  @override
  String get wordCardShareConfirmSystemBody =>
      'Gambar dan teks kartu siap dibagikan. Kamu bisa menambah catatan singkat.';

  @override
  String get wordCardShareFeedDone => 'Sudah masuk linimasa';

  @override
  String get wordCardShareJinyeDone => 'Sudah jadi Jinye';

  @override
  String get wordCardShareFeedFailed =>
      'Gagal membagikan ke linimasa. Coba lagi.';

  @override
  String get wordCardShareJinyeFailed =>
      'Gagal membagikan ke Jinye. Coba lagi.';

  @override
  String wordCardShareJinyeTemplate(String lemma) {
    return 'Membagikan kartu · \"$lemma\"';
  }

  @override
  String get tujumanPractice => 'Latihan';

  @override
  String get tujumanPlayAgain => 'Main lagi';

  @override
  String get gameSoundOnSemantics => 'Nyalakan suara permainan';

  @override
  String get gameSoundOffSemantics => 'Matikan suara permainan';

  @override
  String get merangkaiTitle => 'Merangkai';

  @override
  String get merangkaiListSubtitle => 'Rangkai huruf, temukan kata Sambas';

  @override
  String get merangkaiTagline => 'Sambung huruf, rangkai kata.';

  @override
  String get merangkaiModeFree => 'Bebas';

  @override
  String get merangkaiModeFreeSubtitle => 'Eksplorasi tanpa batas waktu';

  @override
  String get merangkaiModeChallenge => 'Tantangan';

  @override
  String get merangkaiModeChallengeSubtitle => '5 kata dalam 90 detik';

  @override
  String get merangkaiPlayTitleFree => 'Merangkai Bebas';

  @override
  String get merangkaiPlayTitleChallenge => 'Merangkai Tantangan';

  @override
  String merangkaiProgressChallenge(int found, int target) {
    return '$found dari $target kata ditemukan';
  }

  @override
  String merangkaiProgressFree(int count) {
    return '$count kata ditemukan';
  }

  @override
  String get merangkaiPreviewEmpty => 'Sambungkan huruf jadi kata';

  @override
  String get merangkaiPreviewHint =>
      'Geser jari ke huruf di sebelahnya, minimal 3 huruf';

  @override
  String get merangkaiCheckingWord => 'Ngecek kamus...';

  @override
  String get merangkaiHowToCta => 'Cara main';

  @override
  String get merangkaiHowToTitle => 'Cara bermain Merangkai';

  @override
  String get merangkaiHowToStepDrag =>
      'Geser jari dari satu huruf ke huruf di sebelahnya. Boleh ke segala arah, asal kotaknya menempel.';

  @override
  String get merangkaiHowToStepMin =>
      'Lepas jari untuk kirim. Minimal 3 huruf jadi satu kata.';

  @override
  String get merangkaiHowToStepDict =>
      'Hanya kata di kamus Sambas yang dihitung.';

  @override
  String get merangkaiHowToStepChallenge =>
      'Mode tantangan: temukan 5 kata dalam 90 detik.';

  @override
  String get merangkaiHowToStepDaily =>
      'Tantangan harian: grid sama untuk semua pemain (WIB). Skor masuk papan peringkat harian.';

  @override
  String get merangkaiHowToExampleTitle => 'Contoh';

  @override
  String get merangkaiHowToExampleCaption =>
      'Geser jari lewat A-R-A, lalu lepas.';

  @override
  String get merangkaiHowToHighlightTitle => 'Arti highlight';

  @override
  String get merangkaiHowToHighlightChain =>
      'Biru/teal: huruf yang sedang kamu pilih.';

  @override
  String get merangkaiHowToHighlightOk =>
      'Flash hijau: kata valid dan masuk daftar kamu.';

  @override
  String get merangkaiHowToHighlightMiss =>
      'Flash merah: bukan kata, sudah ketemu, atau jalur tidak valid.';

  @override
  String get merangkaiHowToMaxLenNote =>
      'Satu kata maksimal 8 huruf. Mode bebas tidak ada timer.';

  @override
  String get merangkaiHowToClose => 'Mengerti';

  @override
  String get merangkaiToastNotInDict => 'Kata belum ada di kamus';

  @override
  String get merangkaiToastTooShort => 'Minimal 3 huruf ya';

  @override
  String get merangkaiToastAlreadyFound => 'Kata itu sudah kamu temukan';

  @override
  String merangkaiToastVariant(String lemma) {
    return 'Kurang tepat, coba kata dasar $lemma';
  }

  @override
  String get merangkaiToastTooLong => 'Maksimal 8 huruf per kata';

  @override
  String get merangkaiToastBadPath => 'Hurufnya harus bersebelahan ya';

  @override
  String get merangkaiToastSubmitThrottled =>
      'Terlalu banyak submit di sesi ini. Istirahat dulu ya.';

  @override
  String get merangkaiErrorGeneric => 'Gagal memuat. Coba lagi ya.';

  @override
  String get merangkaiErrorConnection =>
      'Koneksi lagi bermasalah. Cek internet kamu, lalu coba lagi ya.';

  @override
  String get merangkaiErrorValidation =>
      'Hurufnya belum tersambung. Geser jari ke huruf yang bersebelahan ya.';

  @override
  String get merangkaiErrorSessionGone =>
      'Sesi sudah berakhir. Mulai lagi dari hub Permainan.';

  @override
  String get merangkaiWinTitle => 'Tantangan berhasil!';

  @override
  String merangkaiWinSubtitle(int found, int seconds) {
    return '$found kata ketemu, sisa waktu $seconds detik';
  }

  @override
  String get merangkaiLoseTitle => 'Waktu habis';

  @override
  String merangkaiLoseSubtitle(int found, int target) {
    return 'Kamu menemukan $found dari $target kata. Coba lagi yuk.';
  }

  @override
  String get merangkaiLoadFailed => 'Gagal memuat permainan. Coba lagi ya.';

  @override
  String merangkaiToastCombo(int seconds) {
    return '+$seconds detik bonus combo';
  }

  @override
  String get merangkaiPlayAgainCta => 'Main lagi';

  @override
  String get merangkaiBackToModesCta => 'Pilih mode';

  @override
  String get merangkaiModeChallengeDaily => 'Tantangan harian';

  @override
  String get merangkaiModeChallengeDailySubtitle =>
      '5 kata dalam 90 detik - board hari ini sama untuk semua';

  @override
  String get merangkaiPlayTitleChallengeDaily => 'Merangkai Tantangan harian';

  @override
  String get merangkaiDailyLeaderboardTitle => 'Papan peringkat harian';

  @override
  String get merangkaiDailyLeaderboardHubSubtitle =>
      'Lihat peringkat tantangan hari ini';

  @override
  String get merangkaiDailyLeaderboardEmpty =>
      'Belum ada skor hari ini. Main tantangan harian dulu ya.';

  @override
  String merangkaiDailyLeaderboardDate(String date) {
    return 'Tanggal $date';
  }

  @override
  String merangkaiDailyLeaderboardRow(int rank, String name) {
    return '#$rank $name';
  }

  @override
  String merangkaiDailyLeaderboardScore(int found, int seconds) {
    return '$found kata · ${seconds}s tersisa';
  }

  @override
  String get merangkaiDailyLeaderboardAnonymous => 'Pemain';

  @override
  String get permainanEmptyTitle => 'Belum ada permainan';

  @override
  String get permainanEmptySubtitle =>
      'Game Sambas sedang disiapkan. Cek lagi nanti ya.';

  @override
  String get encyclopediaTitle => 'Ensiklopedia';

  @override
  String get encyclopediaChip => 'Ensik.';

  @override
  String get encyclopediaSubtitle =>
      'Artikel sejarah, budaya, tokoh, dan tradisi Sambas';

  @override
  String get encyclopediaHeroSemantics =>
      'Ilustrasi anak-anak belajar budaya di perpustakaan';

  @override
  String get encyclopediaSearchPlaceholder => 'Cari artikel ensiklopedia...';

  @override
  String get encyclopediaFilterAll => 'Semua';

  @override
  String get encyclopediaEmptyTitle => 'Belum ada artikel';

  @override
  String get encyclopediaEmptyBody =>
      'Artikel untuk kategori ini belum tersedia.';

  @override
  String get encyclopediaLoadFailed => 'Gagal memuat ensiklopedia';

  @override
  String get encyclopediaRetry => 'Coba lagi';

  @override
  String get encyclopediaDetailTitle => 'Detail Artikel';

  @override
  String get encyclopediaAuthorBy => 'Oleh';

  @override
  String get encyclopediaPublishedAt => 'Diterbitkan';

  @override
  String get encyclopediaReferencesTitle => 'Referensi & Sumber';

  @override
  String get encyclopediaViewOriginalSource => 'Lihat sumber asli';

  @override
  String get contentRelatedSection => 'Terkait';

  @override
  String get contentRelatedArticlesSection => 'Artikel terkait';

  @override
  String get contentRelatedFormHint =>
      'Opsional - tautkan lemma, artikel, atau konten lain (maks 12)';

  @override
  String get contentRelatedAdd => 'Tambah tautan';

  @override
  String get contentRelatedPickKindTitle => 'Jenis tautan';

  @override
  String get contentRelatedPickKindSubtitle =>
      'Pilih jenis konten yang mau ditautkan';

  @override
  String contentRelatedSearchTitle(String kind) {
    return 'Cari $kind';
  }

  @override
  String get contentRelatedSearchHint => 'Cari atau gulir daftar…';

  @override
  String get contentRelatedSearchEmpty => 'Tidak ada hasil. Coba kata lain.';

  @override
  String get contentRelatedKindCuisine => 'Kuliner';

  @override
  String get contentRelatedKindLayanan => 'Layanan';

  @override
  String get encyclopediaCommentsTitle => 'Komentar';

  @override
  String get encyclopediaCommentPlaceholder => 'Tulis komentar kamu...';

  @override
  String get encyclopediaCommentSubmit => 'Kirim Komentar';

  @override
  String get encyclopediaCommentEmpty =>
      'Belum ada komentar. Jadilah yang pertama berkomentar!';

  @override
  String get encyclopediaBookmarkAdded => 'Artikel disimpan ke bookmark';

  @override
  String get encyclopediaBookmarkRemoved => 'Artikel dihapus dari bookmark';

  @override
  String get encyclopediaContributeTitle => 'Usulkan Artikel';

  @override
  String get encyclopediaContributeEditTitle => 'Usul Perbaikan Artikel';

  @override
  String get encyclopediaProposeEdit => 'Usulkan perbaikan';

  @override
  String get encyclopediaHistoryBody =>
      'Lihat apa saja yang berubah di artikel ini.';

  @override
  String get encyclopediaContributeIntro =>
      'Bantu melengkapi khazanah Sambas dengan menulis artikel atau mengusulkan perbaikan.';

  @override
  String get encyclopediaFieldTitle => 'Judul Artikel';

  @override
  String get encyclopediaFieldTitlePlaceholder =>
      'Contoh: Sejarah Istana Alwatzikoebillah';

  @override
  String get encyclopediaFieldCategory => 'Kategori';

  @override
  String get encyclopediaFieldCategoryPlaceholder => 'Pilih kategori';

  @override
  String get encyclopediaFieldExcerpt => 'Ringkasan Singkat';

  @override
  String get encyclopediaFieldExcerptPlaceholder =>
      'Tulis 1-2 kalimat ringkasan artikel...';

  @override
  String get encyclopediaFieldTags => 'Tag (pisahkan koma)';

  @override
  String get encyclopediaFieldTagsPlaceholder => 'sejarah, istana, budaya';

  @override
  String get encyclopediaFieldSourceUrl => 'Link sumber';

  @override
  String get encyclopediaFieldSourceUrlHint =>
      'kompas.com atau https://... (opsional)';

  @override
  String get encyclopediaSourceUrlPaste => 'Tempel';

  @override
  String get encyclopediaSourceUrlClipboardEmpty => 'Clipboard kosong';

  @override
  String get encyclopediaFieldSourceUrlHttpsRequired =>
      'Link sumber tidak valid. Coba domain seperti kompas.com';

  @override
  String get encyclopediaStatusNeedsRevision => 'Perlu revisi';

  @override
  String get encyclopediaContributeUpdateTitle => 'Ubah Usulan';

  @override
  String get encyclopediaUpdateButton => 'Simpan Perubahan';

  @override
  String get encyclopediaUpdateFailed => 'Gagal menyimpan perubahan usulan';

  @override
  String get encyclopediaEditContributionMissing =>
      'Data usulan belum termuat. Tarik untuk refresh lalu coba lagi.';

  @override
  String get encyclopediaFieldBody => 'Isi Artikel (Markdown)';

  @override
  String get encyclopediaFieldBodyPlaceholder =>
      'Tulis isi artikel kamu di sini...';

  @override
  String get encyclopediaFieldChangeNote => 'Catatan Perubahan';

  @override
  String get encyclopediaFieldChangeNotePlaceholder =>
      'Jelaskan apa yang kamu ubah...';

  @override
  String get encyclopediaFieldRequired => 'Semua kolom wajib diisi';

  @override
  String get encyclopediaSubmitButton => 'Kirim Usulan';

  @override
  String get encyclopediaSubmitSuccessTitle => 'Usulan Terkirim!';

  @override
  String get encyclopediaSubmitSuccessBody =>
      'Terima kasih atas kontribusi kamu. Usulan akan ditinjau oleh tim kurator.';

  @override
  String get encyclopediaMyContributionsTitle => 'Riwayat Usulan Ensiklopedia';

  @override
  String get encyclopediaMyContributionsEmpty =>
      'Kamu belum pernah mengirim usulan artikel ensiklopedia.';

  @override
  String get encyclopediaStatusPending => 'Menunggu Review';

  @override
  String get encyclopediaStatusApproved => 'Disetujui';

  @override
  String get encyclopediaStatusRejected => 'Ditolak';

  @override
  String get encyclopediaBookmarkFailed => 'Gagal memperbarui bookmark';

  @override
  String get encyclopediaCommentFailed => 'Gagal mengirim komentar';

  @override
  String get encyclopediaSubmitFailed => 'Gagal mengirim usulan';

  @override
  String get encyclopediaEditArticleMissing =>
      'Data artikel belum termuat. Tutup lalu buka usulan perbaikan lagi.';

  @override
  String get encyclopediaProposalKindNew => 'Usulan artikel baru';

  @override
  String get encyclopediaProposalKindEdit => 'Usulan perbaikan';

  @override
  String get encyclopediaBodyEmpty => 'Belum ada isi.';

  @override
  String get encyclopediaCoverSemantics => 'Gambar sampul artikel';

  @override
  String get encyclopediaDetailActions => 'Aksi';

  @override
  String get encyclopediaClapLoginBody =>
      'Masuk dulu untuk memberi apresiasi pada artikel ini.';

  @override
  String encyclopediaClapSemantics(String total, String mine) {
    return 'Apresiasi artikel: $total clap, kamu memberi $mine';
  }

  @override
  String encyclopediaClapYours(String count) {
    return '($count dari kamu)';
  }

  @override
  String get encyclopediaBookmarkToggleSemantics => 'Bookmark artikel';

  @override
  String get encyclopediaBookmarkTileAdd => 'Simpan ke bookmark';

  @override
  String get encyclopediaBookmarkTileRemove => 'Lepas dari bookmark';

  @override
  String get encyclopediaFieldCover => 'Gambar sampul';

  @override
  String get encyclopediaFieldCoverHint =>
      'Opsional - tampil sebagai hero di detail artikel';

  @override
  String get encyclopediaCoverWaitUpload => 'Tunggu upload sampul selesai';

  @override
  String get encyclopediaCoverRemoveFailed =>
      'Hapus sampul yang gagal diunggah dulu';

  @override
  String get markdownLinkChip => 'Tautan';

  @override
  String get markdownLinkChipSemantics => 'Buka tautan';

  @override
  String get markdownLinkSheetTitle => 'Tautan';

  @override
  String get markdownLinkOpenBrowser => 'Buka di browser';

  @override
  String get markdownLinkShowFullSemantics => 'Lihat tautan lengkap';

  @override
  String get markdownLinkFullUrlTitle => 'Tautan lengkap';

  @override
  String get markdownLinkCopySemantics => 'Salin tautan';

  @override
  String get markdownLinkOpenBrowserSemantics => 'Buka di browser';

  @override
  String get encyclopediaLoginFirstTitle => 'Masuk dulu ya';

  @override
  String get encyclopediaLoginBookmarkBody =>
      'Masuk dulu untuk menyimpan artikel ke bookmark.';

  @override
  String get encyclopediaLoginCommentBody =>
      'Masuk dulu untuk menulis komentar di artikel.';

  @override
  String get encyclopediaLoginContributeBody =>
      'Masuk dulu untuk mengusulkan artikel ensiklopedia.';

  @override
  String get encyclopediaLoginMyContributionsBody =>
      'Masuk dulu untuk melihat riwayat usulan artikel kamu.';

  @override
  String get encyclopediaCategoryEmpty => 'Pilih kategori artikel';

  @override
  String get encyclopediaBodyTapToEdit => 'Tulis isi artikel';

  @override
  String get encyclopediaBodyTapHint =>
      'Ketuk untuk menulis dengan format Markdown dan sisip gambar';

  @override
  String get encyclopediaBodyHasContentHint =>
      'Ketuk untuk lanjut menulis atau ubah isi';

  @override
  String get mdEditorTitle => 'Tulis isi';

  @override
  String get mdEditorDone => 'Selesai';

  @override
  String get mdEditorPreview => 'Pratinjau';

  @override
  String get mdEditorWrite => 'Tulis';

  @override
  String get mdEditorBold => 'Tebal';

  @override
  String get mdEditorItalic => 'Miring';

  @override
  String get mdEditorHeading => 'Judul bagian';

  @override
  String get mdEditorHeadingPick => 'Pilih tingkat judul';

  @override
  String get mdEditorHeading1 => 'Judul besar (H1)';

  @override
  String get mdEditorHeading2 => 'Judul bagian (H2)';

  @override
  String get mdEditorHeading3 => 'Subjudul (H3)';

  @override
  String get mdEditorLink => 'Tautan';

  @override
  String get mdEditorLinkSheetTitle => 'Sisip tautan';

  @override
  String get mdEditorLinkLabel => 'Teks tautan';

  @override
  String get mdEditorLinkLabelHint => 'Kata yang diketuk pembaca';

  @override
  String get mdEditorLinkUrl => 'Alamat';

  @override
  String get mdEditorLinkUrlHint => 'kompas.com atau https://...';

  @override
  String get mdEditorLinkInsert => 'Sisipkan';

  @override
  String get mdEditorLinkEditTitle => 'Edit tautan';

  @override
  String get mdEditorLinkSave => 'Simpan tautan';

  @override
  String get mdEditorLinkRemove => 'Hapus tautan';

  @override
  String get mdEditorLinkEdit => 'Edit tautan';

  @override
  String get mdEditorLinkInvalid =>
      'Alamat web tidak valid. Coba domain seperti kompas.com';

  @override
  String get mdEditorList => 'Daftar';

  @override
  String get mdEditorListPick => 'Jenis daftar';

  @override
  String get mdEditorListBullet => 'Daftar poin';

  @override
  String get mdEditorListOrdered => 'Daftar bernomor';

  @override
  String get mdEditorTable => 'Tabel';

  @override
  String get mdEditorTableCol1 => 'Kolom 1';

  @override
  String get mdEditorTableCol2 => 'Kolom 2';

  @override
  String get mdEditorTableAddRow => 'Tambah baris';

  @override
  String get mdEditorTableAddCol => 'Tambah kolom';

  @override
  String get mdEditorTableRemoveRow => 'Hapus baris akhir';

  @override
  String get mdEditorTableRemoveCol => 'Hapus kolom akhir';

  @override
  String get mdEditorTableApply => 'Simpan tabel';

  @override
  String get mdEditorTableEdit => 'Edit tabel';

  @override
  String get mdEditorTableRemove => 'Hapus tabel';

  @override
  String get mdEditorTableRows => 'Baris';

  @override
  String get mdEditorTableColumns => 'Kolom';

  @override
  String mdEditorTableSize(int rows, int cols) {
    return '$rows × $cols';
  }

  @override
  String get mdEditorQuote => 'Kutipan';

  @override
  String get mdEditorCode => 'Kode';

  @override
  String get mdEditorStrike => 'Coret';

  @override
  String get mdEditorHr => 'Garis pemisah';

  @override
  String get mdEditorImage => 'Sisip gambar';

  @override
  String get mdEditorUploadFailed => 'Gagal mengunggah gambar. Coba lagi ya';

  @override
  String get mdEditorImageAlt => 'gambar';

  @override
  String get mdEditorImageEditTitle => 'Edit gambar';

  @override
  String get mdEditorImageAltLabel => 'Teks alt';

  @override
  String get mdEditorImageSaveAlt => 'Simpan alt';

  @override
  String get mdEditorImageReplace => 'Ganti gambar';

  @override
  String get mdEditorImageRemove => 'Hapus gambar';

  @override
  String get mdEditorImageEdit => 'Edit gambar';

  @override
  String get mdEditorEmptyPreview => 'Belum ada isi untuk dipratinjau';

  @override
  String get mdEditorHint =>
      'Tulis Markdown di sini. Pakai toolbar untuk format, tautan, dan gambar.';

  @override
  String get mdEditorUndo => 'Urungkan';

  @override
  String get mdEditorRedo => 'Ulangi';

  @override
  String get mdEditorExitConfirmTitle => 'Keluar dari editor?';

  @override
  String get mdEditorExitConfirmBody =>
      'Isi yang kamu tulis disimpan sebagai draf.';

  @override
  String get mdEditorExitSave => 'Keluar dan simpan draf';

  @override
  String get mdEditorExitStay => 'Tetap di editor';

  @override
  String get exploreCategoryKomunitas => 'Komunitas';

  @override
  String get exploreCategoryKomunitasSubtitle =>
      'Grup warga dan kegiatan bersama';

  @override
  String get exploreCategoryBejelujor => 'Bejelujor';

  @override
  String get exploreCategoryBejelujorSubtitle =>
      'Catat silsilah keluarga di perangkatmu';

  @override
  String get exploreCategoryDataStatistik => 'Data & Statistik';

  @override
  String get exploreCategoryDataStatistikSubtitle =>
      'Angka dan data kabupaten, kecamatan, dan desa';

  @override
  String get exploreStatistikKabupatenLabel => 'Kabupaten';

  @override
  String get exploreStatistikScopeKecamatan => 'Kecamatan';

  @override
  String get exploreStatistikScopeDesa => 'Desa';

  @override
  String get exploreStatistikScopeSemua => 'Semua';

  @override
  String get exploreStatistikOpenPayloadLink => 'Buka tautan';

  @override
  String get exploreStatistikUrlSnippetTapHint =>
      'Ketuk cuplikan untuk buka halaman penuh di app.';

  @override
  String get exploreStatistikOpenInApp => 'Buka di app';

  @override
  String get exploreStatistikOpenOrigin => 'Sumber data';

  @override
  String get exploreStatistikOriginSheetBody =>
      'Ini halaman dataset asli di portal penyedia, bukan file JSON mentah.';

  @override
  String get exploreStatistikOpenProviderSite => 'Homepage';

  @override
  String get exploreStatistikPickerKecamatanTitle => 'Pilih kecamatan';

  @override
  String get exploreStatistikPickerDesaTitle => 'Pilih desa';

  @override
  String get exploreStatistikPickerSearchHint => 'Cari nama wilayah';

  @override
  String get exploreStatistikPickerEmpty =>
      'Wilayah tidak ketemu. Coba kata lain ya.';

  @override
  String get exploreCategoryBekesah => 'Bekesah';

  @override
  String get exploreCategoryBekesahSubtitle => 'Berbagi cerita sesama warga';

  @override
  String get bejelujorHubTitle => 'Bejelujor';

  @override
  String get bejelujorHeroSemantics =>
      'Ilustrasi keluarga mencatat silsilah di rumah Melayu';

  @override
  String get bejelujorEmptyTrees => 'Belum ada silsilah. Buat yang pertama ya.';

  @override
  String bejelujorHubRehydratedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count silsilah online dipulihkan ke perangkat ini',
      one: '1 silsilah online dipulihkan ke perangkat ini',
    );
    return '$_temp0';
  }

  @override
  String bejelujorTreeMeta(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orang',
      one: '1 orang',
      zero: 'belum ada orang',
    );
    return 'Diperbarui $date · $_temp0';
  }

  @override
  String get bejelujorTreeSkeletonTitle => 'Nama silsilah';

  @override
  String get bejelujorTreeSkeletonMeta => 'Diperbarui 1 Jan 2026 · 8 orang';

  @override
  String get bejelujorNewTree => 'Silsilah baru';

  @override
  String get bejelujorTreeTitleHint => 'Nama silsilah';

  @override
  String get bejelujorFirstPersonHint => 'Nama orang pertama';

  @override
  String get bejelujorFirstPersonNameTooLong => 'Nama maksimal 200 huruf ya.';

  @override
  String get bejelujorCreateTree => 'Buat';

  @override
  String get bejelujorDeleteTreeTitle => 'Hapus silsilah?';

  @override
  String get bejelujorDeleteTreeBody =>
      'Semua orang di silsilah ini ikut terhapus dari perangkat.';

  @override
  String get bejelujorDeleteTreeConfirm => 'Hapus';

  @override
  String get bejelujorDeleteTreeDone => 'Silsilah dihapus.';

  @override
  String get bejelujorCancel => 'Batal';

  @override
  String get bejelujorPersonUnknown => 'Tidak diketahui';

  @override
  String get bejelujorTabCanvas => 'Silsilah';

  @override
  String get bejelujorPedigreeCanvasPreparing =>
      'Tampilan silsilah baru sedang disiapkan. Kelola anggota lewat tab Anggota Keluarga dulu ya.';

  @override
  String get bejelujorTabList => 'Anggota Keluarga';

  @override
  String get bejelujorSearchPersonTitle => 'Cari anggota';

  @override
  String get bejelujorSearchPersonHint => 'Ketik nama anggota...';

  @override
  String get bejelujorSearchPersonEmpty => 'Tidak ada anggota yang cocok.';

  @override
  String get bejelujorSetFocalPerson => 'Jadikan fokus silsilah';

  @override
  String bejelujorFocalPersonChip(String name) {
    return 'Fokus: $name';
  }

  @override
  String bejelujorPedigreeCollapsedParents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ada $count orang tua di fokus silsilah lain.',
      one: 'Ada 1 orang tua di fokus silsilah lain.',
    );
    return '$_temp0';
  }

  @override
  String bejelujorPedigreeHiddenRelatives(int count) {
    return '$count kerabat lain dilipat. Ketuk untuk buka cabangnya.';
  }

  @override
  String get bejelujorExportGedcom => 'Export GEDCOM';

  @override
  String get bejelujorExportSuccess => 'File GEDCOM sudah siap dibagikan';

  @override
  String get bejelujorExportLivingTitle => 'Ekspor dan privasi';

  @override
  String get bejelujorExportLivingSkip =>
      'Jangan sertakan orang yang masih hidup';

  @override
  String get bejelujorExportLivingInclude => 'Sertakan orang yang masih hidup';

  @override
  String get bejelujorExportLivingHint =>
      'Default aman: orang yang masih hidup tidak ikut diekspor.';

  @override
  String get bejelujorExportLivingEmpty =>
      'Tidak ada orang yang bisa diekspor dengan filter ini. Coba sertakan orang yang masih hidup.';

  @override
  String get bejelujorImportGedcom => 'Impor GEDCOM';

  @override
  String bejelujorImportAdded(int count) {
    return '$count orang ditambahkan.';
  }

  @override
  String bejelujorImportMerged(int count) {
    return '$count orang digabung karena nama dan tanggal lahirnya sama.';
  }

  @override
  String bejelujorImportSkipped(int count) {
    return '$count relasi dilewati karena bentrok di silsilah.';
  }

  @override
  String get bejelujorImportEmpty => 'File ini tidak berisi orang.';

  @override
  String get bejelujorImportCharset =>
      'File ini bukan UTF-8. Simpan ulang sebagai UTF-8, lalu impor lagi.';

  @override
  String get bejelujorImportTooLarge =>
      'File ini terlalu besar. Maksimal 2.000 orang.';

  @override
  String get bejelujorImportReadFailed =>
      'File tidak bisa dibaca. Pilih file .ged berformat UTF-8.';

  @override
  String bejelujorImportProgressTitle(String name) {
    return 'Mengimpor $name';
  }

  @override
  String get bejelujorImportProgressRead => 'Membaca file.';

  @override
  String bejelujorImportProgressSave(int done, int total) {
    return 'Menyimpan $done dari $total orang.';
  }

  @override
  String get bejelujorImportCreatedNew =>
      'Ini silsilah baru, bukan tambahan di silsilah yang lama.';

  @override
  String get bejelujorImportDone => 'Selesai';

  @override
  String bejelujorImportDuplicateTitle(String name) {
    return '$name sudah ada';
  }

  @override
  String get bejelujorImportDuplicateBody =>
      'Silsilah dengan nama ini sudah diimpor. Gabungkan supaya tidak dobel, atau buat salinan baru.';

  @override
  String get bejelujorImportDuplicateMerge => 'Gabungkan';

  @override
  String get bejelujorImportDuplicateCopy => 'Buat salinan baru';

  @override
  String get bejelujorImportAgainTitle => 'Impor lagi ke silsilah ini?';

  @override
  String get bejelujorImportAgainBody =>
      'Orang yang nama dan tanggal lahirnya sama digabung. Yang tanggal lahirnya kosong akan ditambahkan lagi.';

  @override
  String get bejelujorImportAgainConfirm => 'Tetap impor';

  @override
  String get bejelujorTreeLoading =>
      'Menyiapkan silsilah. Kalau orangnya banyak, tunggu sebentar ya.';

  @override
  String get bejelujorTransferFormatImportTitle => 'Pilih format impor';

  @override
  String get bejelujorTransferFormatExportTitle => 'Pilih format ekspor';

  @override
  String get bejelujorTransferFormatNote =>
      'Pilih format. Tidak ada pilihan bawaan.';

  @override
  String get bejelujorTransferFormatImportNote =>
      'Pilih format impor. GEDCOM 5.5.1 dan 7.0 tersedia; GEDCOM-X segera hadir.';

  @override
  String get bejelujorTransferFormatExportNote =>
      'Pilih format ekspor. Tidak ada pilihan bawaan - kamu wajib pilih salah satu.';

  @override
  String get bejelujorTransferFormatGedcom551 => 'GEDCOM 5.5.1 (.ged)';

  @override
  String get bejelujorTransferFormatGedcom551Desc =>
      'Standar umum aplikasi silsilah';

  @override
  String get bejelujorTransferFormatGedcom7 => 'GEDCOM 7.0 (.ged)';

  @override
  String get bejelujorTransferFormatGedcom7Desc =>
      'GEDCOM 7 + gelar, marga, dan media terunggah';

  @override
  String get bejelujorTransferFormatGedjson => 'GEDCOM X (.json)';

  @override
  String get bejelujorTransferFormatGedjsonDesc =>
      'JSON GEDCOM-X + ekstensi SambasKu';

  @override
  String get bejelujorTransferFormatSoon => 'Segera hadir';

  @override
  String get bejelujorStorageModeTitle => 'Simpan silsilah di mana?';

  @override
  String get bejelujorStorageModeLocal => 'Mode Lokal';

  @override
  String get bejelujorStorageModeLocalDesc =>
      'Hanya tersimpan di perangkat ini.';

  @override
  String get bejelujorStorageModeOnline => 'Mode Cloud';

  @override
  String get bejelujorStorageModeSoon => 'Segera hadir';

  @override
  String get bejelujorStorageModeOnlineDesc =>
      'Bisa dibuka dan diubah dari akun ini di HP lain.';

  @override
  String get bejelujorStorageModeLoginRequired =>
      'Login dulu untuk membuat silsilah online.';

  @override
  String get bejelujorGoOnlineTooltip => 'Jadikan online';

  @override
  String get bejelujorGoOnlineTitle => 'Jadikan online?';

  @override
  String get bejelujorGoOnlineBody =>
      'Seluruh isi silsilah dikirim ke server. Setelah itu, perubahan tersinkron otomatis ke akun ini.';

  @override
  String get bejelujorGoOnlineConfirm => 'Jadikan online';

  @override
  String get bejelujorGoOnlineDone => 'Silsilah sekarang online.';

  @override
  String get bejelujorGoOnlineErrorNetwork =>
      'Tidak ada koneksi. Silsilah tetap lokal, coba lagi saat online.';

  @override
  String get bejelujorGoOnlineErrorTooLarge =>
      'Silsilah terlalu besar untuk diunggah (maks 2.000 orang). Silsilah tetap lokal.';

  @override
  String get bejelujorGoOnlineErrorGeneric =>
      'Gagal menjadikan online. Silsilah tetap lokal dan utuh. Coba lagi nanti.';

  @override
  String get bejelujorGoOfflineTooltip => 'Jadikan lokal';

  @override
  String get bejelujorGoOfflineTitle => 'Jadikan lokal?';

  @override
  String get bejelujorGoOfflineBody =>
      'Salinan di server dihapus permanen. Anggota lain kehilangan akses cloud. Data di HP ini tetap ada sebagai Mode Lokal.';

  @override
  String bejelujorGoOfflineBodyWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count anggota lain kehilangan akses cloud. Undangan aktif ikut hilang. Salinan server dihapus permanen. Data di HP ini tetap Mode Lokal.',
      one: '1 anggota lain kehilangan akses cloud. Undangan aktif ikut hilang. Salinan server dihapus permanen. Data di HP ini tetap Mode Lokal.',
      zero: 'Tidak ada anggota lain di cloud. Undangan aktif ikut hilang. Salinan server dihapus permanen. Data di HP ini tetap Mode Lokal.',
    );
    return '$_temp0';
  }

  @override
  String get bejelujorGoOfflineAck =>
      'Saya paham anggota dan undangan kehilangan akses cloud';

  @override
  String get bejelujorGoOfflineConfirm => 'Jadikan lokal';

  @override
  String get bejelujorGoOfflineDone => 'Silsilah sekarang Mode Lokal.';

  @override
  String get bejelujorGoOfflineErrorNetwork =>
      'Tidak ada koneksi. Mode Cloud belum diubah.';

  @override
  String get bejelujorGoOfflineErrorForbidden =>
      'Hanya pemilik yang bisa menjadikan silsilah lokal.';

  @override
  String get bejelujorGoOfflineErrorGeneric =>
      'Gagal menjadikan lokal. Mode Cloud belum diubah.';

  @override
  String get bejelujorTransferOwnershipAction => 'Serahkan pemilik';

  @override
  String get bejelujorTransferOwnershipTitle => 'Serahkan pemilik silsilah?';

  @override
  String bejelujorTransferOwnershipBody(String recipient) {
    return 'Kamu menyerahkan pemilik ke $recipient. Setelah itu kamu jadi editor dan tidak bisa kelola anggota atau undangan.';
  }

  @override
  String get bejelujorTransferOwnershipPickTitle => 'Pilih pemilik baru';

  @override
  String get bejelujorTransferOwnershipPickEmpty =>
      'Undang anggota dulu sebelum menyerahkan pemilik.';

  @override
  String get bejelujorTransferOwnershipMembersHint =>
      'Ketuk anggota untuk aksi, atau tahan untuk langsung serahkan pemilik.';

  @override
  String get bejelujorMembersMakeOwnerAction => 'Jadikan pemilik';

  @override
  String get bejelujorTransferOwnershipConfirm => 'Serahkan pemilik';

  @override
  String get bejelujorTransferOwnershipDone =>
      'Pemilik silsilah sudah diserahkan.';

  @override
  String get bejelujorTransferOwnershipErrorCredentials =>
      'Kata sandi salah. Coba lagi.';

  @override
  String get bejelujorTransferOwnershipErrorGeneric =>
      'Gagal menyerahkan pemilik. Coba lagi nanti.';

  @override
  String get bejelujorForkTooltip => 'Gandakan';

  @override
  String get bejelujorForkTitle => 'Gandakan silsilah?';

  @override
  String get bejelujorForkBody =>
      'Salinan mandiri dibuat dengan kamu sebagai pemilik. Relasi dan teks ikut; foto cloud tidak disalin.';

  @override
  String get bejelujorForkConfirm => 'Gandakan';

  @override
  String get bejelujorForkBusy => 'Menggandakan...';

  @override
  String get bejelujorForkDone => 'Salinan silsilah siap.';

  @override
  String get bejelujorForkErrorNetwork =>
      'Tidak ada koneksi. Silsilah belum digandakan.';

  @override
  String get bejelujorForkErrorGeneric =>
      'Gagal menggandakan silsilah. Coba lagi nanti.';

  @override
  String get bejelujorHistoryTitle => 'Riwayat edit';

  @override
  String get bejelujorHistoryEmpty => 'Belum ada riwayat untuk orang ini.';

  @override
  String get bejelujorHistoryLoadFailed => 'Riwayat gagal dimuat. Coba lagi.';

  @override
  String get bejelujorHistoryOpCreate => 'Ditambahkan';

  @override
  String get bejelujorHistoryOpUpdate => 'Diubah';

  @override
  String get bejelujorHistoryOpDelete => 'Dihapus';

  @override
  String get bejelujorHistoryRestoreAction => 'Kembalikan';

  @override
  String get bejelujorHistoryRestoreTitle => 'Kembalikan versi ini?';

  @override
  String get bejelujorHistoryRestoreBody =>
      'Perubahan dikirim sebagai edit baru lewat sync. Versi sekarang diganti dengan isi sebelumnya.';

  @override
  String get bejelujorHistoryRestoreConfirm => 'Kembalikan';

  @override
  String get bejelujorHistoryRestoreDone => 'Versi sebelumnya dikembalikan.';

  @override
  String get bejelujorHistoryRestoreFailed =>
      'Gagal mengembalikan versi. Coba lagi.';

  @override
  String bejelujorConflictBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bidang perlu kamu cek',
      one: '1 bidang perlu kamu cek',
    );
    return '$_temp0';
  }

  @override
  String get bejelujorConflictBannerHint =>
      'Server sudah punya versi lebih baru. Ketuk untuk pilih mana yang dipakai.';

  @override
  String get bejelujorConflictDiffTitle => 'Pilih versi data';

  @override
  String get bejelujorConflictDiffIntro =>
      'Per bidang di bawah, ketuk salah satu isi yang mau dipakai. Awalnya semua mengikuti server.';

  @override
  String get bejelujorDiffMine => 'Yang kamu kirim';

  @override
  String get bejelujorDiffTheirs => 'Versi server';

  @override
  String get bejelujorDiffPickMineAll => 'Semua dari HP';

  @override
  String get bejelujorDiffPickTheirsAll => 'Semua dari server';

  @override
  String get bejelujorDiffChosen => 'Dipilih';

  @override
  String get bejelujorDiffApply => 'Simpan pilihan';

  @override
  String get bejelujorSyncErrorValidation =>
      'Data yang dikirim tidak lolos validasi. Coba pilih ulang di layar konflik ya.';

  @override
  String get bejelujorSyncErrorRevConflict =>
      'Silsilah sedang diubah dari tempat lain. Tunggu sebentar lalu sinkronkan lagi ya.';

  @override
  String get bejelujorSyncErrorForbiddenRole =>
      'Akunmu cuma bisa lihat silsilah ini, tidak bisa mengedit.';

  @override
  String get bejelujorSyncFieldEmpty => '(kosong)';

  @override
  String get bejelujorSyncFieldTitle => 'Judul silsilah';

  @override
  String get bejelujorSyncFieldName => 'Nama tampilan';

  @override
  String get bejelujorSyncFieldGiven => 'Nama depan';

  @override
  String get bejelujorSyncFieldSurname => 'Nama belakang / marga';

  @override
  String get bejelujorSyncFieldPrefix => 'Gelar depan';

  @override
  String get bejelujorSyncFieldSuffix => 'Gelar belakang';

  @override
  String get bejelujorSyncFieldNickname => 'Nama panggilan';

  @override
  String get bejelujorSyncFieldSex => 'Jenis kelamin';

  @override
  String get bejelujorSyncFieldIsLiving => 'Masih hidup';

  @override
  String get bejelujorSyncFieldLivingYes => 'Ya';

  @override
  String get bejelujorSyncFieldLivingNo => 'Tidak / sudah wafat';

  @override
  String get bejelujorSyncFieldNotes => 'Catatan';

  @override
  String get bejelujorSyncFieldPartner1 => 'Pasangan 1';

  @override
  String get bejelujorSyncFieldPartner2 => 'Pasangan 2';

  @override
  String get bejelujorSyncFieldRelationStatus => 'Status hubungan';

  @override
  String get bejelujorSyncFieldMarriageKind => 'Jenis perkawinan';

  @override
  String get bejelujorSyncFieldPedigree => 'Hubungan anak';

  @override
  String get bejelujorSyncFieldSortOrder => 'Urutan';

  @override
  String get bejelujorSyncFieldPersonId => 'Orang terkait';

  @override
  String get bejelujorSyncFieldFamilyId => 'Keluarga terkait';

  @override
  String get bejelujorSyncFieldEventType => 'Jenis peristiwa';

  @override
  String get bejelujorSyncFieldDateText => 'Tanggal (teks)';

  @override
  String get bejelujorSyncFieldDateKind => 'Jenis tanggal';

  @override
  String get bejelujorSyncFieldDateFrom => 'Tanggal awal';

  @override
  String get bejelujorSyncFieldDateTo => 'Tanggal akhir';

  @override
  String get bejelujorSyncFieldPlace => 'Tempat';

  @override
  String get bejelujorSyncFieldValue => 'Nilai';

  @override
  String get bejelujorSyncFieldGrantedBy => 'Diberikan oleh';

  @override
  String get bejelujorSyncFieldNote => 'Catatan gelar';

  @override
  String get bejelujorSyncFieldClanId => 'Marga';

  @override
  String get bejelujorSyncFieldAcquiredKind => 'Cara memperoleh marga';

  @override
  String get bejelujorMergeAction => 'Gabungkan duplikat';

  @override
  String get bejelujorMergeCandidatesTitle => 'Kemungkinan duplikat';

  @override
  String get bejelujorMergeCandidatesHint =>
      'Skor dari nama, tahun lahir, dan orang tua. Gabungan menempel data ke orang yang dipertahankan.';

  @override
  String get bejelujorMergeCandidatesEmpty =>
      'Tidak ada pasangan mirip (skor ≥ 70) untuk orang ini.';

  @override
  String bejelujorMergeScore(int score) {
    return 'Skor $score';
  }

  @override
  String get bejelujorMergeDiffTitle => 'Pilih data yang dipertahankan';

  @override
  String get bejelujorMergeConfirmTitle => 'Gabungkan orang ini?';

  @override
  String bejelujorMergeConfirmBody(String keep, String discard) {
    return '$keep tetap ada. $discard dihapus; keluarga, peristiwa, dan foto dipindahkan ke $keep.';
  }

  @override
  String get bejelujorMergeConfirmAction => 'Gabungkan';

  @override
  String get bejelujorMergeDone => 'Orang digabung.';

  @override
  String get bejelujorMergeFailed => 'Gagal menggabungkan. Coba lagi.';

  @override
  String get bejelujorPublicShareAction => 'Bagikan Publik';

  @override
  String get bejelujorPublicShareHint =>
      'Siapa pun dapat melihat melalui tautan publik.';

  @override
  String get bejelujorPublicShareCreated => 'Tautan publik siap dibagikan';

  @override
  String get bejelujorPublicShareFailed =>
      'Gagal membuat tautan publik. Coba lagi.';

  @override
  String get bejelujorDeleteTreeOnlineBody =>
      'Salinan cloud ikut dihapus untuk semua anggota. Data di perangkat ini juga ikut terhapus.';

  @override
  String get bejelujorMembersTitle => 'Anggota silsilah';

  @override
  String get bejelujorMembersInviteSection => 'Undang keluarga';

  @override
  String get bejelujorMembersInviteByUsername => 'Undang lewat username';

  @override
  String get bejelujorMembersInviteUsernameHint =>
      'Username SambasKu (tanpa @)';

  @override
  String get bejelujorMembersInviteUsernameEmpty => 'Pilih pengguna dulu ya.';

  @override
  String get bejelujorMembersInviteUsernameDone =>
      'Undangan terkirim ke akun itu';

  @override
  String bejelujorMembersInviteUsernameDoneCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Undangan terkirim ke $count akun',
      one: 'Undangan terkirim ke 1 akun',
    );
    return '$_temp0';
  }

  @override
  String get bejelujorMembersInvitePickAction => 'Cari & pilih pengguna';

  @override
  String get bejelujorMembersInvitePickTitle => 'Pilih pengguna';

  @override
  String get bejelujorMembersInvitePickHint => 'Ketik username...';

  @override
  String get bejelujorMembersInvitePickPrompt =>
      'Ketik minimal 2 huruf untuk mencari.';

  @override
  String get bejelujorMembersInvitePickEmpty => 'Username tidak ditemukan.';

  @override
  String get bejelujorMembersInvitePickFailed =>
      'Gagal memuat pencarian. Coba lagi ya.';

  @override
  String bejelujorMembersInvitePickConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pilih $count orang',
      one: 'Pilih 1 orang',
      zero: 'Pilih pengguna',
    );
    return '$_temp0';
  }

  @override
  String get bejelujorMembersInvitePickClear => 'Hapus pilihan';

  @override
  String get bejelujorMembersInviteLinkSection => 'Atau bagikan tautan';

  @override
  String get bejelujorMembersInviteEditor => 'Editor';

  @override
  String get bejelujorMembersInviteEditorHint =>
      'Dapat melihat dan mengubah data.';

  @override
  String get bejelujorMembersInviteViewer => 'Pembaca';

  @override
  String get bejelujorMembersInviteViewerHint => 'Hanya dapat melihat data.';

  @override
  String get bejelujorMembersInviteLinkEditor => 'Buat tautan Editor';

  @override
  String get bejelujorMembersInviteLinkViewer => 'Buat tautan Pembaca';

  @override
  String get bejelujorMembersInviteCreated => 'Link undangan siap dibagikan';

  @override
  String get bejelujorMembersListSection => 'Anggota';

  @override
  String bejelujorMembersJoinedAt(String date) {
    return 'Akses sejak $date';
  }

  @override
  String get bejelujorMembersRoleOwner => 'Pemilik';

  @override
  String get bejelujorMembersRoleEditor => 'Editor';

  @override
  String get bejelujorMembersRoleViewer => 'Pembaca';

  @override
  String get bejelujorPendingInvitesTitle => 'Undangan silsilah';

  @override
  String get bejelujorPendingInvitesEmpty => 'Tidak ada undangan menunggu.';

  @override
  String get bejelujorPendingInvitesHubEntry => 'Undangan';

  @override
  String get bejelujorPendingInvitesAccept => 'Terima';

  @override
  String get bejelujorPendingInvitesDecline => 'Tolak';

  @override
  String get bejelujorPendingInvitesDeclined => 'Undangan ditolak';

  @override
  String bejelujorPendingInvitesInvitedBy(String name) {
    return 'Dari $name';
  }

  @override
  String bejelujorPendingInvitesExpires(String date) {
    return 'Berlaku sampai $date';
  }

  @override
  String get bejelujorMembersRevokeTitle => 'Cabut akses?';

  @override
  String get bejelujorMembersRevokeBody =>
      'Orang ini tidak bisa sync silsilah lagi dari akunnya.';

  @override
  String get bejelujorMembersRevokeConfirm => 'Cabut';

  @override
  String get bejelujorMembersOfflineOnly =>
      'Anggota hanya untuk silsilah Mode Cloud.';

  @override
  String get bejelujorPersonProfileSection => 'Profil SambasKu';

  @override
  String bejelujorPersonProfileLinked(String username) {
    return '@$username';
  }

  @override
  String get bejelujorPersonProfileOpen => 'Buka profil';

  @override
  String get bejelujorPersonProfileLink => 'Kaitkan ke anggota';

  @override
  String get bejelujorPersonProfileUnlink => 'Lepas kaitan';

  @override
  String get bejelujorPersonProfilePickTitle => 'Pilih anggota';

  @override
  String get bejelujorPersonProfileEmptyMembers =>
      'Belum ada anggota lain yang bisa dikaitkan.';

  @override
  String get bejelujorPersonProfileLinkDone => 'Profil sudah dikaitkan';

  @override
  String get bejelujorPersonProfileUnlinkDone => 'Kaitan profil dilepas';

  @override
  String get bejelujorPersonProfileError =>
      'Gagal mengkaitkan profil. Coba lagi nanti ya.';

  @override
  String get bejelujorMembersErrorGeneric =>
      'Gagal memuat anggota. Coba lagi nanti ya.';

  @override
  String get bejelujorMembersErrorForbidden =>
      'Hanya pemilik yang bisa mengelola undangan.';

  @override
  String get bejelujorMembersInviteExpired =>
      'Undangan sudah kedaluwarsa. Minta link baru ya.';

  @override
  String get bejelujorMembersInviteMissing =>
      'Undangan tidak ditemukan atau sudah dicabut.';

  @override
  String get bejelujorMembersInviteNotForYou =>
      'Undangan ini ditujukan ke akun lain.';

  @override
  String get bejelujorMembersInviteLocalCollision =>
      'Silsilah ini sudah ada di HP untuk akun lain. Login akun itu, atau terima undangan di perangkat lain.';

  @override
  String get bejelujorMembersLoginRequired =>
      'Login dulu untuk menerima undangan.';

  @override
  String get bejelujorMembersAcceptTitle => 'Terima undangan';

  @override
  String get bejelujorMembersAcceptBody =>
      'Kamu diundang bergabung ke silsilah keluarga. Setelah diterima, silsilah muncul di daftar kamu.';

  @override
  String get bejelujorMembersAcceptAction => 'Terima undangan';

  @override
  String get bejelujorMembersAcceptBusy => 'Menerima...';

  @override
  String get bejelujorMembersAcceptDone => 'Kamu sudah bergabung.';

  @override
  String get bejelujorMembersAlreadyOwner => 'Kamu sudah pemilik silsilah ini.';

  @override
  String get bejelujorSyncSyncing => 'Menyinkronkan';

  @override
  String bejelujorSyncPending(int count) {
    return '$count perubahan belum terkirim';
  }

  @override
  String get bejelujorTreeAccessLost =>
      'Kamu sudah tidak punya akses ke silsilah ini.';

  @override
  String get bejelujorSyncNowAction => 'Sinkronkan sekarang';

  @override
  String get bejelujorSyncTapHint => 'Ketuk untuk kirim perubahan ke server';

  @override
  String get bejelujorSyncErrorGeneric =>
      'Gagal menyinkronkan silsilah. Coba lagi nanti ya.';

  @override
  String get bejelujorLogoutPendingTitle => 'Ada perubahan belum terkirim';

  @override
  String bejelujorLogoutPendingBody(int count) {
    return '$count perubahan silsilah belum terkirim. Perubahan itu tetap tersimpan di HP ini dan terkirim saat kamu login lagi dengan akun ini, lalu membuka silsilahnya.';
  }

  @override
  String get bejelujorLogoutPendingConfirm => 'Tetap logout';

  @override
  String get bejelujorRenameTreeTitle => 'Ganti nama silsilah';

  @override
  String get bejelujorRenameTreeSave => 'Simpan';

  @override
  String get bejelujorRenameTreeTooLong => 'Nama maksimal 120 huruf ya.';

  @override
  String get bejelujorAddRelation => 'Tambah relasi';

  @override
  String get bejelujorChildPickPartner => 'Anak ini dari pasangan yang mana?';

  @override
  String get bejelujorRelationSpouse => 'Pasangan';

  @override
  String get bejelujorRelationHusband => 'Suami';

  @override
  String get bejelujorRelationWife => 'Istri';

  @override
  String get bejelujorRelationSon => 'Anak laki-laki';

  @override
  String get bejelujorRelationDaughter => 'Anak perempuan';

  @override
  String get bejelujorRelationChild => 'Anak';

  @override
  String get bejelujorRelationBrother => 'Saudara laki-laki';

  @override
  String get bejelujorRelationSister => 'Saudara perempuan';

  @override
  String get bejelujorRelationFather => 'Ayah';

  @override
  String get bejelujorRelationMother => 'Ibu';

  @override
  String get bejelujorRelationParent => 'Orang tua';

  @override
  String get bejelujorNewPerson => 'Buat baru';

  @override
  String get bejelujorPickExisting => 'Pilih yang sudah ada';

  @override
  String get bejelujorPersonNameHint => 'Nama (opsional)';

  @override
  String get bejelujorPersonNamePartsShow => 'Lihat bagian nama';

  @override
  String get bejelujorPersonNamePartsHide => 'Sembunyikan bagian nama';

  @override
  String get bejelujorPersonPrefixHint => 'Awalan (Pak Haji, Datuk)';

  @override
  String get bejelujorPersonGivenHint => 'Nama depan / given';

  @override
  String get bejelujorPersonSurnameHint => 'Nama belakang / marga';

  @override
  String get bejelujorPersonSuffixHint => 'Akhiran (Jr., III)';

  @override
  String get bejelujorPersonNicknameHint => 'Nama panggilan / julukan';

  @override
  String get bejelujorSexLabel => 'Jenis kelamin';

  @override
  String get bejelujorSexMale => 'Laki-laki';

  @override
  String get bejelujorSexFemale => 'Perempuan';

  @override
  String get bejelujorSexUnknown => 'Tidak diketahui';

  @override
  String get bejelujorContactSection => 'Kontak';

  @override
  String get bejelujorContactManualHint =>
      'Ketik manual. Aplikasi tidak membaca buku telepon.';

  @override
  String get bejelujorContactAdd => 'Tambah kontak';

  @override
  String get bejelujorContactValueHint => 'Nomor, email, atau tautan';

  @override
  String get bejelujorContactRemove => 'Hapus kontak';

  @override
  String get bejelujorContactPhone => 'Telepon';

  @override
  String get bejelujorContactEmail => 'Email';

  @override
  String get bejelujorContactWhatsapp => 'WhatsApp';

  @override
  String get bejelujorContactInstagram => 'Instagram';

  @override
  String get bejelujorContactFacebook => 'Facebook';

  @override
  String get bejelujorContactTiktok => 'TikTok';

  @override
  String get bejelujorContactYoutube => 'YouTube';

  @override
  String get bejelujorContactWebsite => 'Situs';

  @override
  String get bejelujorContactOther => 'Lainnya';

  @override
  String get bejelujorAppellationsSection => 'Panggilan';

  @override
  String get bejelujorAppellationsHint =>
      'Petuturan kekerabatan khas Sambas, contoh: Paklong, Maklong, Pakngah. Boleh lebih dari satu.';

  @override
  String get bejelujorAppellationsValueHint => 'Panggilan (mis. Paklong)';

  @override
  String get bejelujorAppellationsAdd => 'Tambah panggilan';

  @override
  String get bejelujorAppellationsRemove => 'Hapus panggilan';

  @override
  String get bejelujorPersonTitlesSection => 'Gelar adat';

  @override
  String get bejelujorPersonTitlesHint =>
      'Gelar adat yang pernah kamu terima, misalnya panglima, datuk. Boleh lebih dari satu, boleh isi tanggal.';

  @override
  String get bejelujorPersonTitlesTitleHint => 'Nama gelar';

  @override
  String get bejelujorPersonTitlesGrantedByHint => 'Diberikan oleh (opsional)';

  @override
  String get bejelujorPersonTitlesNoteHint => 'Catatan (opsional)';

  @override
  String get bejelujorPersonTitlesAdd => 'Tambah gelar';

  @override
  String get bejelujorPersonTitlesRemove => 'Hapus gelar';

  @override
  String get bejelujorClansSection => 'Marga / suku';

  @override
  String get bejelujorClansHint =>
      'Marga atau suku yang kamu miliki. Boleh lebih dari satu, misalnya dari lahir dan dari kawin.';

  @override
  String get bejelujorClansAdd => 'Tambah marga';

  @override
  String get bejelujorClansRemove => 'Hapus dari orang ini';

  @override
  String get bejelujorClanNameHint => 'Nama marga';

  @override
  String get bejelujorClanCreate => 'Buat marga baru';

  @override
  String get bejelujorClanAcquiredBirth => 'Dari lahir';

  @override
  String get bejelujorClanAcquiredMarriage => 'Dari kawin';

  @override
  String get bejelujorClanAcquiredAdoption => 'Dari angkat';

  @override
  String get bejelujorClanPickTitle => 'Pilih marga';

  @override
  String get bejelujorClanAcquiredTitle => 'Cara memperoleh';

  @override
  String get bejelujorSave => 'Simpan';

  @override
  String get bejelujorErrorCycle =>
      'Relasi ini bikin silsilah berputar. Coba orang lain.';

  @override
  String get bejelujorErrorSelfLink =>
      'Orang tidak bisa dihubungkan ke dirinya sendiri.';

  @override
  String get bejelujorErrorNoParentsForSibling =>
      'Orang ini belum punya orang tua di silsilah. Tambah ayah atau ibu dulu baru saudara.';

  @override
  String get bejelujorErrorParentChildMarriage =>
      'Orang tua dan anak tidak bisa dijadikan pasangan. Pakai relasi ayah/ibu atau anak.';

  @override
  String get bejelujorErrorChildOtherMarriage =>
      'Orang ini sudah anak di pasangan lain. Pilih pasangan yang sama.';

  @override
  String get bejelujorErrorSexRoleMismatch =>
      'Jenis kelamin orang ini tidak cocok dengan peran relasi (misalnya ibu tapi tercatat laki-laki). Ubah jenis kelamin di profil orang dulu.';

  @override
  String get bejelujorParentCoupleSectionTitle => 'Pasangan ortu';

  @override
  String get bejelujorParentCoupleSectionHint =>
      'Anak dicatat di bawah pasangan ini di pohon.';

  @override
  String get bejelujorParentCoupleChange => 'Ganti';

  @override
  String get bejelujorParentCoupleCurrent => 'Aktif';

  @override
  String bejelujorParentCoupleLabel(String parent1, String parent2) {
    return '$parent1 · $parent2';
  }

  @override
  String get bejelujorReassignChildCoupleTitle => 'Pindahkan ke pasangan ini?';

  @override
  String bejelujorReassignChildCoupleBody(String coupleLabel) {
    return 'Anak akan dicatat di bawah $coupleLabel. Relasi ke pasangan ortu sebelumnya dilepas.';
  }

  @override
  String get bejelujorReassignChildCoupleConfirm => 'Pindahkan';

  @override
  String get bejelujorDeletePersonTitle => 'Hapus orang ini?';

  @override
  String get bejelujorDeletePersonBody => 'Relasi ke orang ini akan dilepas.';

  @override
  String bejelujorDeletePersonsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hapus $count orang?',
      one: 'Hapus 1 orang?',
    );
    return '$_temp0';
  }

  @override
  String get bejelujorDeletePersonsBody =>
      'Relasi mereka dilepas. Orang yang tidak dipilih tetap ada.';

  @override
  String bejelujorDeletePersonsAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hapus $count orang',
      one: 'Hapus 1 orang',
    );
    return '$_temp0';
  }

  @override
  String get bejelujorDeletePersonsBusy => 'Menghapus...';

  @override
  String bejelujorDeletePersonsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orang dihapus.',
      one: '1 orang dihapus.',
    );
    return '$_temp0';
  }

  @override
  String get bejelujorDeletePersonsFailed => 'Orang belum terhapus. Coba lagi.';

  @override
  String get bejelujorListSelectAll => 'Pilih semua';

  @override
  String get bejelujorDataLocalNotice =>
      'Data silsilah tersimpan di perangkat ini sampai kamu export atau sync nanti.';

  @override
  String get bejelujorPrimaryPhoto => 'Foto utama';

  @override
  String get bejelujorChangePrimaryPhoto => 'Ganti foto utama';

  @override
  String get bejelujorLivingStatus => 'Masih hidup';

  @override
  String get bejelujorDivorced => 'Bercerai';

  @override
  String get bejelujorSpouseStatusTitle => 'Status perkawinan';

  @override
  String get bejelujorSpouseStatusMarried => 'Menikah';

  @override
  String get bejelujorMarriageKindTitle => 'Cara kawin';

  @override
  String get bejelujorMarriageKindUnset => 'Belum diisi';

  @override
  String get bejelujorMarriageKindResmi => 'Resmi';

  @override
  String get bejelujorMarriageKindAdat => 'Adat';

  @override
  String get bejelujorMarriageKindSiri => 'Siri';

  @override
  String get bejelujorMarriageKindKawinLari => 'Kawin lari';

  @override
  String get bejelujorMarriageKindTidakTercatat => 'Tidak tercatat';

  @override
  String get bejelujorEventMarriage => 'Menikah';

  @override
  String get bejelujorAlbumSection => 'Album foto';

  @override
  String get bejelujorAlbumAdd => 'Tambah foto';

  @override
  String get bejelujorAlbumSetPrimary => 'Jadikan foto utama';

  @override
  String get bejelujorAlbumDelete => 'Hapus foto';

  @override
  String get bejelujorAlbumDeleteTitle => 'Hapus foto ini?';

  @override
  String get bejelujorAlbumDeleteBody =>
      'Foto dihapus dari album. Tindakan ini tidak bisa dibatalkan.';

  @override
  String get bejelujorAlbumDeleteConfirm => 'Hapus';

  @override
  String get bejelujorMediaMetaAction => 'Edit info foto';

  @override
  String get bejelujorMediaMetaTitle => 'Info foto';

  @override
  String get bejelujorMediaMetaSave => 'Simpan info';

  @override
  String get bejelujorMediaCaptionLabel => 'Keterangan';

  @override
  String get bejelujorMediaCaptionHint => 'Misal: resepsi di rumah nenek';

  @override
  String get bejelujorMediaSourceLabel => 'Sumber';

  @override
  String get bejelujorMediaSourceHint => 'Misal: koleksi keluarga, studio Udin';

  @override
  String get bejelujorMediaPlaceLabel => 'Tempat ambil';

  @override
  String get bejelujorMediaPlaceHint => 'Kota atau desa (teks bebas)';

  @override
  String get bejelujorMediaTakenHint => 'Tanggal ambil (opsional)';

  @override
  String get bejelujorMediaTagsAction => 'Tag orang di foto';

  @override
  String get bejelujorMediaTagsTitle => 'Siapa di foto ini?';

  @override
  String get bejelujorMediaTagsSave => 'Simpan tag';

  @override
  String get bejelujorGalleryTitle => 'Galeri foto';

  @override
  String get bejelujorGalleryEmpty =>
      'Belum ada foto di silsilah ini. Tambah dari album orang dulu ya.';

  @override
  String get bejelujorGalleryPhotoSemantics => 'Foto silsilah';

  @override
  String get bejelujorKinshipAction => 'Hubungan dengan…';

  @override
  String get bejelujorKinshipPickTitle => 'Pilih orang kedua';

  @override
  String get bejelujorKinshipResultTitle => 'Hubungan';

  @override
  String get bejelujorKinshipSelf => 'Orang yang sama';

  @override
  String bejelujorKinshipAncestor(String nameA, String nameB, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count generasi',
      one: '1 generasi',
    );
    return '$nameA leluhur $nameB ($_temp0 ke atas)';
  }

  @override
  String bejelujorKinshipDescendant(String nameA, String nameB, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count generasi',
      one: '1 generasi',
    );
    return '$nameA keturunan $nameB ($_temp0 ke bawah)';
  }

  @override
  String get bejelujorKinshipSibling => 'Saudara kandung';

  @override
  String get bejelujorKinshipHalfSibling => 'Saudara seayah atau seibu';

  @override
  String bejelujorKinshipCousin(int degree, String removed) {
    return 'Sepupu ${degree}x$removed';
  }

  @override
  String bejelujorKinshipCousinRemoved(int count) {
    return ', ${count}x dihilangkan';
  }

  @override
  String get bejelujorKinshipCousinMisanHint => ' (misan)';

  @override
  String get bejelujorKinshipCousinMindoanHint => ' (mindoan)';

  @override
  String get bejelujorKinshipUnrelated => 'Belum ada hubungan di silsilah ini';

  @override
  String get bejelujorDescendantBookAction => 'Buku keturunan';

  @override
  String get bejelujorDescendantBookShareFailed =>
      'Gagal membuat buku keturunan';

  @override
  String get bejelujorFanChartAction => 'Bagan leluhur';

  @override
  String get bejelujorFanChartTitle => 'Bagan leluhur';

  @override
  String bejelujorFanChartGenerations(int count) {
    return '$count gen';
  }

  @override
  String get bejelujorFanChartMissingFocal =>
      'Orang fokus tidak ada di silsilah ini';

  @override
  String get bejelujorFanChartEmpty => 'Belum ada data untuk digambar';

  @override
  String get bejelujorTimelineSection => 'Linimasa';

  @override
  String get bejelujorTimelineEmpty => 'Belum ada peristiwa bertanggal';

  @override
  String get bejelujorTimelinePhoto => 'Foto';

  @override
  String bejelujorTimelineAgeAt(int years) {
    return 'usia $years tahun';
  }

  @override
  String get bejelujorPdfShareAction => 'Bagikan PDF';

  @override
  String get bejelujorPdfShareFailed => 'Gagal membuat PDF';

  @override
  String get bejelujorPdfBrandTagline =>
      'Rumah Digital untuk Bahasa dan Budaya Sambas';

  @override
  String get bejelujorPersonProfilePdfAction => 'Cetak data personal';

  @override
  String get bejelujorPdfSectionIdentity => 'Identitas';

  @override
  String get bejelujorPdfSectionParents => 'Orang tua';

  @override
  String get bejelujorPdfSectionSpouses => 'Pasangan';

  @override
  String get bejelujorPdfSectionChildren => 'Anak';

  @override
  String get bejelujorPdfSectionEvents => 'Peristiwa';

  @override
  String get bejelujorPdfSectionContacts => 'Kontak';

  @override
  String get bejelujorPdfSectionAppellations => 'Panggilan';

  @override
  String get bejelujorPdfSectionGallery => 'Galeri';

  @override
  String get bejelujorPdfFieldSex => 'Jenis kelamin';

  @override
  String get bejelujorPdfFieldLiving => 'Status hidup';

  @override
  String get bejelujorPdfEmptySection => 'Tidak ada data';

  @override
  String get bejelujorPdfDeceased => 'Meninggal dunia';

  @override
  String bejelujorPdfMarriageWith(String name) {
    return 'Menikah dengan $name';
  }

  @override
  String bejelujorKinSpouse(String name) {
    return 'Pasangan: $name';
  }

  @override
  String bejelujorKinSpouseGoPov(String name) {
    return 'Lihat silsilah $name';
  }

  @override
  String get bejelujorEventBirth => 'Lahir';

  @override
  String get bejelujorEventDeath => 'Meninggal';

  @override
  String get bejelujorLifeEventsSection => 'Peristiwa';

  @override
  String get bejelujorLifeEventsHint =>
      'Catat lulus, kerja, penghargaan, atau peristiwa lain.';

  @override
  String get bejelujorEventGraduation => 'Lulus sekolah / kuliah';

  @override
  String get bejelujorEventOccupation => 'Mulai kerja';

  @override
  String get bejelujorEventAward => 'Mendapat penghargaan';

  @override
  String get bejelujorEventOther => 'Lainnya';

  @override
  String get bejelujorLifeEventTitleHintGrad =>
      'Nama sekolah / kampus (opsional)';

  @override
  String get bejelujorLifeEventTitleHintOccu => 'Nama pekerjaan (opsional)';

  @override
  String get bejelujorLifeEventTitleHintEven => 'Jenis peristiwa (wajib)';

  @override
  String get bejelujorLifeEventTitleRequired => 'Isi judul peristiwa dulu.';

  @override
  String get bejelujorLifeEventsAdd => 'Tambah peristiwa';

  @override
  String get bejelujorLifeEventsRemove => 'Hapus';

  @override
  String get bejelujorLifeEventsPickType => 'Pilih jenis peristiwa';

  @override
  String get bejelujorEventDateHint => 'Tanggal (opsional)';

  @override
  String get bejelujorPlaceSearchAction => 'Cari di peta';

  @override
  String get bejelujorPlaceSearchTitle => 'Cari tempat';

  @override
  String get bejelujorPlaceSearchHint => 'Kota, desa, atau daerah';

  @override
  String get bejelujorPlaceSearchEmpty =>
      'Ketik minimal 3 huruf untuk mencari.';

  @override
  String get bejelujorPlaceSearchFailed =>
      'Pencarian gagal. Coba lagi atau ketik manual.';

  @override
  String get bejelujorPlaceOsmAttribution =>
      'Data peta © OpenStreetMap contributors';

  @override
  String get bejelujorPlaceGeocoded => 'Terhubung ke peta';

  @override
  String get bejelujorPlaceClearGeocode => 'Lepas tautan peta';

  @override
  String get bejelujorPlaceSaveFailed => 'Tempat tidak tersimpan. Coba lagi.';

  @override
  String get bejelujorDateKindLabel => 'Cara tulis tanggal';

  @override
  String get bejelujorDateKindExact => 'Tepat';

  @override
  String get bejelujorDateKindAbout => 'Sekitar';

  @override
  String get bejelujorDateKindBefore => 'Sebelum';

  @override
  String get bejelujorDateKindAfter => 'Sesudah';

  @override
  String get bejelujorDateKindBetween => 'Antara';

  @override
  String get bejelujorDateKindRange => 'Rentang';

  @override
  String get bejelujorDateKindEstimated => 'Perkiraan';

  @override
  String get bejelujorDateKindCalculated => 'Dihitung';

  @override
  String get bejelujorDateFromHint => 'Dari tanggal';

  @override
  String get bejelujorDateToHint => 'Sampai tanggal';

  @override
  String get bejelujorDateNoteShow => 'Catatan tanggal mentah';

  @override
  String get bejelujorDateNoteHide => 'Sembunyikan catatan';

  @override
  String get bejelujorDateNoteHint => 'Mis. sebelum perang Jepang';

  @override
  String bejelujorEventDateFromFile(String date) {
    return 'Dari file: $date';
  }

  @override
  String bejelujorAgeToday(int age) {
    return 'Umur hari ini: $age tahun';
  }

  @override
  String get bejelujorEventPlaceHint => 'Tempat (opsional)';

  @override
  String get bejelujorSaveEvents => 'Simpan peristiwa';

  @override
  String get bejelujorDeletePerson => 'Hapus orang';

  @override
  String get bejelujorPersonMoreActions => 'Lainnya';

  @override
  String get bejelujorTreeMoreActions => 'Lainnya';

  @override
  String bejelujorDataHealthChip(int score) {
    return 'Skor $score';
  }

  @override
  String get bejelujorDataHealthTitle => 'Kesehatan data silsilah';

  @override
  String bejelujorDataHealthTotal(int score) {
    return 'Skor keseluruhan: $score dari 100';
  }

  @override
  String get bejelujorDataHealthDimName => 'Kelengkapan nama';

  @override
  String get bejelujorDataHealthDimNameHint =>
      'Orang dengan nama depan dan nama keluarga';

  @override
  String get bejelujorDataHealthDimDates => 'Kelengkapan tanggal';

  @override
  String get bejelujorDataHealthDimDatesHint =>
      'Event lahir/wafat/nikah yang punya tanggal';

  @override
  String get bejelujorDataHealthDimAge => 'Konsistensi usia';

  @override
  String get bejelujorDataHealthDimAgeHint =>
      'Tidak ada tanggal bentrok atau umur tidak masuk akal';

  @override
  String get bejelujorDataHealthDimConnectivity => 'Keterhubungan';

  @override
  String get bejelujorDataHealthDimConnectivityHint =>
      'Orang yang terhubung ke keluarga';

  @override
  String get bejelujorDataHealthDimPrivacy => 'Status hidup jelas';

  @override
  String get bejelujorDataHealthDimPrivacyHint =>
      'Masih hidup atau meninggal dunia sudah terdeteksi';

  @override
  String get bejelujorOpenPersonProfile => 'Lihat profil';

  @override
  String get bejelujorPersonMenuEdit => 'Edit data personal';

  @override
  String bejelujorDeletePersonWithDescendantsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Keturunan $count orang di bawahnya ikut terhapus dari perangkat.',
      one: 'Keturunan 1 orang di bawahnya ikut terhapus dari perangkat.',
    );
    return '$_temp0';
  }

  @override
  String get bejelujorCanvasBirthLabel => 'Lahir';

  @override
  String get bejelujorCanvasDeathLabel => 'Wafat';

  @override
  String get bejelujorCanvasLongPressHint =>
      'Tekan lama kartu untuk menambah kerabat.';

  @override
  String bejelujorCanvasAgeShort(int age) {
    return '$age th';
  }

  @override
  String get bejelujorSheetMoreBelow => 'Gulir ke bawah';

  @override
  String bejelujorCanvasDobAge(String dob, int age) {
    return '$dob · $age th';
  }

  @override
  String get exploreMapHeroTitle => 'Jelajahi Sambas';

  @override
  String get exploreMapHeroBody =>
      'Ketuk untuk buka peta wilayah Kabupaten Sambas.';

  @override
  String get exploreMapHeroSemantics =>
      'Ilustrasi keluarga menjelajah Istana Alwatzikhoebillah di tepi sungai';

  @override
  String get exploreMapPosterTitle => 'Peta Sambas';

  @override
  String get exploreMapPosterOpen => 'Ketuk untuk membuka peta interaktif.';

  @override
  String get exploreMapPosterFailed =>
      'Peta tidak bisa dimuat. Periksa jaringan lalu coba lagi.';

  @override
  String get exploreMapLoadingSemantics => 'Memuat peta';

  @override
  String get exploreMapLoading => 'Memuat peta...';

  @override
  String get exploreMapStyleTitle => 'Gaya peta';

  @override
  String get exploreMapStyleFree => 'Gratis, tanpa API key';

  @override
  String get exploreMapStyleStreet => 'Jalan';

  @override
  String get exploreMapStyleSatellite => 'Satelit';

  @override
  String get exploreMapStyleTerrain => 'Terain';

  @override
  String regionKecamatanTitle(String name) {
    return 'Kecamatan $name';
  }

  @override
  String regionDesaTitle(String name) {
    return 'Desa $name';
  }

  @override
  String regionVillageCount(String count) {
    return '$count desa';
  }

  @override
  String regionVillageListHeader(String count) {
    return '$count Desa';
  }

  @override
  String get regionDesaComingSoon =>
      'Tim kami sedang menyiapkan konten desa agar menjadi sumber info yang lebih lengkap buat kamu.';

  @override
  String get regionKecamatanComingSoon =>
      'Tim kami sedang menyiapkan konten kecamatan agar menjadi sumber info yang lebih lengkap buat kamu.';

  @override
  String regionAgendaDesa(String name) {
    return 'Agenda di Desa $name';
  }

  @override
  String get regionTabProfil => 'Profil';

  @override
  String get regionTabDesa => 'Desa';

  @override
  String get regionVillageEmpty => 'Belum ada data desa untuk kecamatan ini.';

  @override
  String regionVillageItemSemantics(String name) {
    return 'Buka detail desa $name';
  }

  @override
  String get regionTabStatistik => 'Data & statistik';

  @override
  String get regionStatisticEmpty =>
      'Belum ada statistik aktif untuk wilayah ini.';

  @override
  String get regionStatisticSearchHint => 'Cari statistik';

  @override
  String get regionStatisticSearchEmpty =>
      'Tidak ada statistik yang cocok. Coba kata kunci lain ya.';

  @override
  String get regionStatisticTableSearchHint => 'Cari nama atau alamat';

  @override
  String get regionStatisticTableSearchEmpty =>
      'Tidak ada baris yang cocok. Coba kata kunci lain ya.';

  @override
  String get regionStatisticTableScrollHint =>
      'Geser ke samping untuk lihat kolom lain';

  @override
  String get exploreStatistikTableLayoutTable => 'Tabel';

  @override
  String get exploreStatistikTableLayoutCards => 'Daftar';

  @override
  String get regionStatisticFilterDrawerTitle => 'Filter';

  @override
  String get regionStatisticFilterDrawerSemantics => 'Buka filter statistik';

  @override
  String regionStatisticFilterSearchHint(String label) {
    return 'Cari $label';
  }

  @override
  String get exploreStatistikTableRowDetailTitle => 'Detail baris';

  @override
  String get regionStatisticLoadError =>
      'Statistik gagal dimuat. Coba buka lagi nanti ya.';

  @override
  String get regionStatisticLoadErrorTitle => 'Gagal memuat statistik';

  @override
  String get regionStatisticUnavailable =>
      'Statistik ini sedang tidak bisa ditampilkan.';

  @override
  String get regionStatisticUnavailableTitle => 'Statistik tidak tersedia';

  @override
  String get regionStatisticUpstreamDownTitle =>
      'Sumber data sedang bermasalah';

  @override
  String get regionStatisticUpstreamDownBody =>
      'Penyedia data tidak merespons dengan baik. Coba lagi sebentar ya.';

  @override
  String get regionStatisticContractBrokenTitle => 'Data sumber belum cocok';

  @override
  String get regionStatisticContractBrokenBody =>
      'Isi dari penyedia data tidak sesuai yang diharapkan app. Coba lagi nanti ya.';

  @override
  String get regionStatisticRetry => 'Coba lagi';

  @override
  String get regionStatisticChartUnsupportedBadge => 'Belum didukung';

  @override
  String get regionStatisticChartUnsupportedTitle =>
      'Tampilan chart belum siap';

  @override
  String regionStatisticChartUnsupportedBody(String chartType) {
    return 'Jenis chart \"$chartType\" belum bisa digambar di app. Data sumber tetap ada; coba lagi setelah update ya.';
  }

  @override
  String get regionStatisticChartUnsupportedHint =>
      'Sementara kamu masih bisa buka sumber data lewat kredit di bawah, kalau ada.';

  @override
  String get regionStatisticJoinEmptyTitle => 'Data untuk kecamatan ini kosong';

  @override
  String get regionStatisticJoinEmptyBody =>
      'Chart tidak bisa disusun dari data yang ada. Coba kecamatan lain atau cek lagi nanti ya.';

  @override
  String regionStatisticCredit(String name) {
    return '$name';
  }

  @override
  String get regionStatisticSourceLabel => 'Sumber';

  @override
  String get regionStatisticSourceSheetBody =>
      'Data diambil dari penyedia ini. Kamu bisa buka situsnya di browser dalam aplikasi.';

  @override
  String regionStatisticSelectedAxis(String xLabel, String value) {
    return '$xLabel $value';
  }

  @override
  String regionStatisticTapHint(String xLabel) {
    return 'Tap chart untuk ganti $xLabel';
  }

  @override
  String get regionStatisticChartHScrollSemantics =>
      'Chart bisa digeser ke kiri dan kanan. Dibuka di data terbaru.';

  @override
  String regionStatisticPieYearHint(String xLabel) {
    return 'Pilih $xLabel, lalu tap potongan pie';
  }

  @override
  String get regionStatisticPieTotal => 'Total';

  @override
  String get regionStatisticChartTypeLine => 'Garis';

  @override
  String get regionStatisticChartTypeBarVertical => 'Vertikal Bar';

  @override
  String get regionStatisticChartTypeBarHorizontal => 'Horizontal Bar';

  @override
  String get regionStatisticChartTypePie => 'Lingkaran';

  @override
  String get regionStatisticChartTypeTable => 'Tabel';

  @override
  String regionStatisticTableAxisColumn(String xLabel) {
    return '$xLabel';
  }

  @override
  String get regionStatisticCompareCta => 'Bandingkan dengan kecamatan lain';

  @override
  String regionStatisticCompareChangeCount(int count) {
    return 'Ubah pembanding ($count)';
  }

  @override
  String get regionStatisticCompareClear => 'Hapus semua pembanding';

  @override
  String get regionStatisticCompareSheetTitle => 'Pilih kecamatan pembanding';

  @override
  String regionStatisticCompareSheetHint(int max) {
    return 'Bisa pilih sampai $max kecamatan. Chart digabung dalam satu tampilan.';
  }

  @override
  String get regionStatisticCompareOverlayHint =>
      'Nilai digabung dalam satu chart. Legend: kecamatan · seri.';

  @override
  String get regionStatisticCompareApply => 'Terapkan';

  @override
  String regionStatisticCompareHeading(String name) {
    return 'Pembanding: $name';
  }

  @override
  String get regionStatisticCompareEmpty =>
      'Chart pembanding tidak bisa disusun untuk kecamatan ini.';

  @override
  String regionStatisticComparePickSemantics(String name) {
    return 'Pilih $name sebagai pembanding';
  }

  @override
  String regionStatisticCompareMaxToast(int max) {
    return 'Maksimal $max kecamatan untuk dibanding.';
  }

  @override
  String get regionStatisticTapPanelCollapse => 'Sembunyikan ringkasan nilai';

  @override
  String get regionStatisticTapPanelExpand => 'Tampilkan ringkasan nilai';

  @override
  String regionStatisticListItemSemantics(String title) {
    return 'Buka statistik $title';
  }

  @override
  String get regionWikipediaButton => 'Baca di Wikipedia';

  @override
  String get regionWikipediaSheetTitle => 'Wikipedia';

  @override
  String regionWikipediaSheetBody(String name) {
    return 'Baca halaman Wikipedia tentang $name. Dibuka di browser dalam aplikasi.';
  }

  @override
  String get placeNoCoordinatesTitle => 'Lokasi tempat ini belum tersedia';

  @override
  String get placeNoCoordinatesBody =>
      'Kami belum punya koordinatnya, jadi belum bisa dibuka di peta.';

  @override
  String get placeBookmarkSoonTitle => 'Bookmark tempat belum bisa dipakai';

  @override
  String get placeBookmarkSoonBody =>
      'Kami sedang berusaha membuatnya jadi lebih baik.';

  @override
  String get placeTypeSejarah => 'Sejarah';

  @override
  String get placeTypeAlam => 'Alam';

  @override
  String get placeTypeReligi => 'Religi';

  @override
  String get placeTypeTirta => 'Tirta';

  @override
  String get placeTypeAgro => 'Agro';

  @override
  String get placeTypeBahari => 'Bahari';

  @override
  String get placeTypeBudaya => 'Budaya';

  @override
  String get placeTypeWisata => 'Wisata';

  @override
  String get placeCategoryKuliner => 'Kuliner';

  @override
  String get culinaryStatusOperating => 'Buka';

  @override
  String get culinaryStatusTemporarilyClosed => 'Tutup sementara';

  @override
  String get culinaryStatusPermanentlyClosed => 'Tutup permanen';

  @override
  String get culinaryStatusUnknown => 'Belum diketahui';

  @override
  String get culinaryPlacesContribute => 'Usulkan usaha';

  @override
  String get culinaryPlacesSearchHint => 'Cari penjual atau usaha...';

  @override
  String get culinaryPlacesEmpty => 'Belum ada usaha yang cocok.';

  @override
  String get culinaryLoginTitle => 'Masuk dulu ya';

  @override
  String get culinaryPlacesLoginBody =>
      'Klaim, usul status, dan laporan butuh akun supaya bisa ditindak lanjuti.';

  @override
  String get culinaryClaimPlace => 'Klaim usaha ini';

  @override
  String get culinaryClaimPlaceBody => 'Kamu pemilik atau pengelola sah?';

  @override
  String get culinarySuggestEdit => 'Usul perbaikan data';

  @override
  String get culinarySuggestEditPlaceBody =>
      'Nama, deskripsi, atau alamat salah?';

  @override
  String get culinarySuggestOperational => 'Usulkan status buka/tutup';

  @override
  String get culinaryClaimManageTitle => 'Klaim pengelolaan';

  @override
  String get culinaryClaimEvidenceHint =>
      'Nomor WhatsApp atau akun media sosial pengelola';

  @override
  String get culinaryEvidenceShortTitle => 'Bukti kurang';

  @override
  String get culinaryEvidenceShortBody => 'Tulis bukti minimal 5 karakter ya.';

  @override
  String get culinaryClaimSent => 'Klaim terkirim';

  @override
  String get culinaryClaimPlaceSentBody =>
      'Admin akan memeriksa buktinya dulu. Kamu bisa pantau statusnya nanti.';

  @override
  String get culinaryClaimFailed => 'Klaim gagal';

  @override
  String get culinaryOperationalSent => 'Usulan terkirim';

  @override
  String get culinaryOperationalSentBody =>
      'Status baru akan tayang setelah admin setujui.';

  @override
  String get culinaryProposalFailed => 'Usulan gagal';

  @override
  String get culinaryPlaceReportSentBody =>
      'Terima kasih. Admin akan memeriksa usaha ini.';

  @override
  String get culinaryReportFailed => 'Gagal melapor';

  @override
  String get culinaryReportReasonTitle => 'Apa yang salah?';

  @override
  String get culinaryClaimEvidenceBody =>
      'Tulis bukti bahwa kamu pemilik atau pengelola sah.';

  @override
  String get culinaryClaimSubmit => 'Kirim klaim';

  @override
  String get culinaryReasonClosed => 'Tempat sudah tutup';

  @override
  String get culinaryReasonWrongLocation => 'Lokasi tidak sesuai';

  @override
  String get culinaryReasonInvalidContact => 'Kontak tidak valid';

  @override
  String get culinaryReasonMisleading => 'Informasi menyesatkan';

  @override
  String get culinaryReasonDuplicate => 'Dugaan duplikat';

  @override
  String get culinaryReasonAbuse => 'Dugaan pelanggaran';

  @override
  String get culinaryLoadFailed => 'Gagal memuat';

  @override
  String get culinaryConnectionFailed =>
      'Gagal terhubung ke server. Coba lagi dalam beberapa saat.';

  @override
  String get exploreActionsLoginBody =>
      'Usul perbaikan dan laporan butuh akun supaya bisa ditindak lanjuti.';

  @override
  String get exploreReasonSheetPlaceSubtitle =>
      'Apa yang salah dengan info tempat ini?';

  @override
  String get exploreReasonSheetCuisineSubtitle =>
      'Apa yang salah dengan info kuliner ini?';

  @override
  String get exploreEditNoChangeTitle => 'Belum ada perubahan';

  @override
  String get exploreEditNoChangeBody => 'Ubah minimal satu isian dulu ya.';

  @override
  String get exploreEditSent => 'Usulan terkirim';

  @override
  String get exploreEditSentBody =>
      'Admin akan meninjau dulu. Perubahan tayang setelah disetujui.';

  @override
  String get exploreEditFailed => 'Usulan gagal';

  @override
  String get exploreEditPlaceTitle => 'Usul perbaikan data tempat';

  @override
  String get exploreEditCuisineTitle => 'Usul perbaikan data kuliner';

  @override
  String get exploreEditIntro =>
      'Isi yang kamu tahu saja. Tim admin yang memutuskan.';

  @override
  String get exploreEditPlaceNameLabel => 'Nama tempat';

  @override
  String get exploreEditCuisineNameLabel => 'Nama kuliner';

  @override
  String get exploreEditDescriptionLabel => 'Deskripsi';

  @override
  String get exploreEditAddressLabel => 'Alamat';

  @override
  String get exploreEditIngredientsLabel => 'Bahan';

  @override
  String get exploreEditIngredientsHint => 'Pisahkan dengan koma';

  @override
  String get exploreEditSubmit => 'Kirim usulan';

  @override
  String get exploreNotFoundTitle => 'Konten tidak ditemukan';

  @override
  String get exploreNotFoundBody =>
      'Datanya mungkin belum terpasang atau jaringanmu sedang bermasalah.';

  @override
  String get placeCreditAuthor => 'Penulis';

  @override
  String get placeSectionActions => 'Aksi';

  @override
  String get placeActionViewOnMap => 'Lihat di peta';

  @override
  String get placeActionMarkOnMap => 'Tandai lokasi di peta';

  @override
  String get placeActionMarkOnMapBody =>
      'Tempat ini belum punya titik. Bantu tandai koordinatnya.';

  @override
  String get placeActionSuggestEdit => 'Usulkan perubahan';

  @override
  String get placeActionAddPhoto => 'Tambah foto';

  @override
  String get placeAddPhotoLoginGate => 'Masuk dulu untuk ikut mengisi';

  @override
  String get placeActionBookmark => 'Bookmark';

  @override
  String get placeInfoHours => 'Jam buka';

  @override
  String get placeInfoEmail => 'Email';

  @override
  String get placeInfoContactNote => 'Kontak';

  @override
  String get placePhotoSection => 'Foto';

  @override
  String get placeSourceSection => 'Sumber';

  @override
  String placeMorePhotos(String count) {
    return 'Lihat $count foto lainnya';
  }

  @override
  String get placeOtherWisataInKecamatan => 'Wisata lain di kecamatan ini';

  @override
  String placeOtherWisataInRegion(String region) {
    return 'Wisata lain di $region';
  }

  @override
  String placeAgendaTitle(String name) {
    return 'Agenda di $name';
  }

  @override
  String get exploreMapToggleLight => 'Peta mode terang';

  @override
  String get exploreMapToggleDark => 'Peta mode gelap';

  @override
  String get exploreMapReload => 'Muat ulang peta';

  @override
  String get exploreMapsOpenFailedTitle => 'Google Maps tidak bisa dibuka';

  @override
  String get exploreMapsOpenFailedBody => 'Coba lagi sebentar, ya.';

  @override
  String get exploreOpenInGoogleMaps => 'Lihat di Google Maps';

  @override
  String get explorePinsEmptyTitle => 'Belum ada tempat di peta';

  @override
  String get explorePinsEmptyBody =>
      'Daftar tempat masih kosong, atau datanya gagal dimuat.';

  @override
  String get exploreMapLoadFailedTitle => 'Peta tidak bisa dimuat';

  @override
  String get exploreFilterAll => 'Semua';

  @override
  String get exploreEmptyDestinations => 'Belum ada destinasi yang cocok.';

  @override
  String get placeSearchHint => 'Cari destinasi...';

  @override
  String get placeEmptyTitle => 'Belum ada destinasi';

  @override
  String get placeEmptyBody =>
      'Konten wisata dan kuliner sedang disiapkan. Balik lagi nanti ya.';

  @override
  String get cuisineListTitle => 'Kuliner';

  @override
  String get cuisineListSubtitle => 'Makanan khas Sambas untuk dicoba bersama';

  @override
  String get cuisineHeroSemantics =>
      'Ilustrasi keluarga menyantap makanan khas di tepi sungai';

  @override
  String get cuisineListSearchHint => 'Cari kuliner...';

  @override
  String get cuisineListNoMatch => 'Belum ada kuliner yang cocok.';

  @override
  String get cuisineListEmptyTitle => 'Belum ada kuliner';

  @override
  String get cuisineListEmptyBody =>
      'Konten kuliner khas Sambas sedang disiapkan. Balik lagi nanti ya.';

  @override
  String get cuisinePropose => 'Usulkan kuliner';

  @override
  String get cuisineDetailReportSentBody =>
      'Terima kasih. Admin akan memeriksa kuliner ini.';

  @override
  String get cuisineDetailIngredients => 'Bahan';

  @override
  String get cuisineDetailServing => 'Cara menyajikan';

  @override
  String get cuisineDetailSource => 'Sumber';

  @override
  String get cuisineDetailHelpTitle => 'Bantu lengkapi';

  @override
  String get cuisineDetailSuggestEditBody =>
      'Salah nama, deskripsi, atau bahan?';

  @override
  String get cuisineDetailReportBody => 'Data menyesatkan atau duplikat';

  @override
  String get cuisineActionAddPhoto => 'Tambah foto';

  @override
  String get cuisineAddPhotoBody => 'Kirim foto kuliner yang sudah terbit';

  @override
  String get cuisineAddPhotoIntro =>
      'Pilih hingga 5 foto. Foto langsung tayang setelah terkirim.';

  @override
  String get cuisineAddPhotoRequired => 'Pilih minimal satu foto dulu ya.';

  @override
  String get cuisineAddPhotoSentTitle => 'Foto terkirim';

  @override
  String get cuisineAddPhotoSentBody =>
      'Terima kasih. Foto kuliner sudah ditambahkan.';

  @override
  String get placePhotosNotFoundTitle => 'Foto tidak ditemukan';

  @override
  String get placePhotosNotFoundBody =>
      'Tempat ini belum punya foto, atau datanya gagal dimuat.';

  @override
  String get placePhotosEmpty => 'Belum ada foto untuk tempat ini.';

  @override
  String get placePhotosUpload => 'Unggah foto';

  @override
  String get placePinPickerTitle => 'Pilih titik';

  @override
  String get placePinPickerSearchHint => 'Cari nama atau tempel tautan Maps';

  @override
  String get placePinPickerTooShort => 'Ketik minimal 3 huruf.';

  @override
  String get placePinPickerSearching => 'Mencari...';

  @override
  String get placePinPickerNotFound => 'Tidak ketemu di Kabupaten Sambas.';

  @override
  String get placePinPickerOutOfBounds =>
      'Titik harus di dalam Kabupaten Sambas.';

  @override
  String get placePinPickerRemove => 'Hapus koordinat';

  @override
  String get placePinPickerUsePoint => 'Pakai titik ini';

  @override
  String get placePinPickerFallbackLabel => 'Titik di Sambas';

  @override
  String get placePinPickerOpenMaps => 'Buka Google Maps';

  @override
  String get placePinPickerResolvingUrl => 'Membaca tautan Maps...';

  @override
  String get placePinPickerFromMaps => 'Titik dari Google Maps';

  @override
  String get placePinPickerMapsUrlInvalid =>
      'Tautan itu bukan Google Maps yang kami kenali. Tempel tautan share dari Maps ya.';

  @override
  String get placePinPickerMapsUrlNoCoords =>
      'Tautan Maps tidak punya titik. Di Maps, share pin lokasinya lalu tempel lagi.';

  @override
  String get placePinPickerMapsUrlOutOfBounds =>
      'Titik di tautan di luar Kabupaten Sambas. Pilih lokasi di dalam Sambas ya.';

  @override
  String get placePinPickerMapsUrlFailed =>
      'Gagal membaca tautan Maps. Coba lagi sebentar ya.';

  @override
  String get placePinPickerClearField => 'Hapus teks';

  @override
  String get placePinPickerPaste => 'Tempel';

  @override
  String get placePinPickerClipboardEmpty => 'Clipboard kosong';

  @override
  String get placeProposalsTitle => 'Usulan wisata';

  @override
  String get placeProposalsCancelTitle => 'Batalkan usulan?';

  @override
  String get placeProposalsCancelBody =>
      'Usulan yang dibatalkan tidak dikirim ke peninjau.';

  @override
  String get placeProposalsCancelAction => 'Batalkan';

  @override
  String get placeProposalsLoginGate => 'Masuk dulu untuk melihat usulan kamu';

  @override
  String get placeProposalsLoadFailedTitle => 'Gagal memuat usulan';

  @override
  String get placeProposalsLoadFailedBody =>
      'Gagal memuat usulan. Periksa koneksi lalu coba lagi.';

  @override
  String get placeProposalsEmptyTitle => 'Belum ada usulan';

  @override
  String get placeProposalsEmptyBody =>
      'Status usulan yang sudah direview akan muncul di sini.';

  @override
  String get placeProposalsKindNew => 'Tempat baru';

  @override
  String get placeProposalsKindEdit => 'Suntingan';

  @override
  String placeProposalsRejectReason(String reason) {
    return 'Alasan: $reason';
  }

  @override
  String get culinaryFormTitleCuisine => 'Usul kuliner';

  @override
  String get culinaryFormTitlePlace => 'Usul usaha';

  @override
  String get culinaryFormTitleLink => 'Tandai penjual';

  @override
  String get culinaryFormPickBoth => 'Pilih kuliner dan tempatnya dulu ya.';

  @override
  String get culinaryFormNameTooShort => 'Nama minimal 3 huruf ya.';

  @override
  String get culinaryFormNameTooLong => 'Nama maksimal 120 huruf ya.';

  @override
  String get culinaryFormIngredientTooLong =>
      'Satu bahan maksimal 120 huruf. Pendekkan atau pecah dengan koma.';

  @override
  String get culinaryFormLinkIntro =>
      'Bantu hubungkan kuliner dengan tempat yang menjualnya. Wajib masuk dulu.';

  @override
  String get culinaryFormIntro =>
      'Isi yang kamu tahu saja. Nama wajib, sisanya boleh menyusul - admin bisa melengkapi.';

  @override
  String get culinaryFormFieldCuisine => 'Kuliner';

  @override
  String get culinaryFormSearchCuisine => 'Cari kuliner';

  @override
  String get culinaryFormFieldPlace => 'Usaha/penjual';

  @override
  String get culinaryFormSearchPlace => 'Cari usaha';

  @override
  String get culinaryFormNameCuisineLabel => 'Nama kuliner';

  @override
  String get culinaryFormNamePlaceLabel => 'Nama usaha';

  @override
  String get culinaryFormNamePlaceHint => 'Nama usaha atau penjual';

  @override
  String get culinaryFormIngredientsOptional => 'Bahan (opsional)';

  @override
  String get culinaryFormAddressOptional => 'Alamat (opsional)';

  @override
  String get culinaryFormAddressHint => 'Jalan, nomor, patokan';

  @override
  String get culinaryFormLocationHintOptional => 'Patokan lokasi (opsional)';

  @override
  String get culinaryFormLocationHintHint => 'Depan pasar, sebelah masjid';

  @override
  String culinaryFormPhotoAttribution(String license) {
    return 'Foto akan diatribusikan ke namamu dengan lisensi $license.';
  }

  @override
  String get culinaryFormSentBody =>
      'Admin akan meninjau dulu. Terima kasih sudah bantu lengkapi data kuliner Sambas.';

  @override
  String get placeFormTitleCreate => 'Usulkan wisata';

  @override
  String get placeFormPickType => 'Pilih kategori wisata';

  @override
  String get placeFormNameRequired => 'Nama wajib diisi.';

  @override
  String get placeFormEditPlaceMissing =>
      'Data tempat belum termuat. Tutup lalu buka usulan perubahan lagi.';

  @override
  String get placeFormNameInvalid => 'Nama perlu mengandung huruf atau angka.';

  @override
  String get placeFormPointOutside => 'Titik harus di dalam Kabupaten Sambas.';

  @override
  String get placeFormPhotoToast => 'Foto langsung tampil';

  @override
  String get placeFormPhotoBody =>
      'Nama kamu tercantum sebagai kredit. Foto ke tempat yang sudah terbit langsung tampil.';

  @override
  String get placeFormProposalThanks =>
      'Terima kasih sudah ikut berkontribusi!';

  @override
  String get placeFormProposalBody =>
      'Nama kamu akan dicantumkan sebagai kontributor setelah usulan ditinjau dan disetujui.';

  @override
  String placeFormStepOf(int step, int total, String label) {
    final intl.NumberFormat stepNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String stepString = stepNumberFormat.format(step);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'Langkah $stepString dari $totalString: $label';
  }

  @override
  String get placeFormNext => 'Lanjut';

  @override
  String get placeFormSending => 'Mengirim...';

  @override
  String get placeFormName => 'Nama';

  @override
  String get placeFormNameHint => 'Nama tempat';

  @override
  String get placeFormCategory => 'Kategori';

  @override
  String get placeFormPickCategory => 'Pilih kategori';

  @override
  String get placeFormDescription => 'Deskripsi';

  @override
  String get placeFormDescriptionHint => 'Opsional - ceritakan tempat ini';

  @override
  String get placeFormMapHint =>
      'Ketuk peta untuk memilih koordinat. Opsional.';

  @override
  String get placeFormContactHint => 'Nomor, email, atau catatan';

  @override
  String get placeFormHoursHint => 'Opsional';

  @override
  String get placeFormHoursOpen => 'Buka';

  @override
  String get placeFormHoursClose => 'Tutup';

  @override
  String get placeFormHoursPick => 'Pilih jam';

  @override
  String get placeFormHoursClear => 'Hapus jam buka';

  @override
  String placeFormHoursLegacy(String hours) {
    return 'Catatan lama: $hours. Pilih jam baru kalau mau menggantinya.';
  }

  @override
  String get placeFormLoginGate =>
      'Masuk dulu untuk mengusulkan tempat. Nama kamu tercantum sebagai kredit.';

  @override
  String get placeFormStepInfo => 'Informasi umum';

  @override
  String get placeFormStepLocation => 'Lokasi';

  @override
  String get placeFormStepContact => 'Kontak';

  @override
  String get placeFormStepPhoto => 'Foto';

  @override
  String get placeFormSubmitPhoto => 'Kirim foto';

  @override
  String get wilayahTapKecamatan => 'Ketuk area kecamatan';

  @override
  String get wilayahTapKecamatanHint =>
      'Ketuk salah satu area kecamatan untuk melihat desa di dalamnya.';

  @override
  String get wilayahClearSelection => 'Batalkan pilihan';

  @override
  String get wilayahToggleBordersHide => 'Sembunyikan batas kecamatan';

  @override
  String get wilayahToggleBordersShow => 'Tampilkan batas kecamatan';

  @override
  String get wilayahToggleWisataHide => 'Sembunyikan pin wisata';

  @override
  String get wilayahToggleWisataShow => 'Tampilkan pin wisata';

  @override
  String get wilayahToggleUsahaHide => 'Sembunyikan pin usaha';

  @override
  String get wilayahToggleUsahaShow => 'Tampilkan pin usaha';

  @override
  String get wilayahSearchVillageHint => 'Cari desa...';

  @override
  String wilayahDesaCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString desa';
  }

  @override
  String wilayahWisataCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString wisata';
  }

  @override
  String get wilayahUsahaInKecamatan => 'Usaha di kecamatan ini';

  @override
  String get wilayahAcaraInKecamatan => 'Acara di kecamatan ini';

  @override
  String get wilayahVillageListFailed =>
      'Daftar desa belum bisa dimuat. Coba lagi dalam beberapa saat.';

  @override
  String get wilayahReload => 'Muat ulang';

  @override
  String get wilayahNoWisata => 'Belum ada wisata di kecamatan ini.';

  @override
  String get wilayahNoUsaha => 'Belum ada usaha di kecamatan ini.';

  @override
  String get wilayahNoAcara => 'Belum ada acara di kecamatan ini.';

  @override
  String get wilayahLoadingUsaha => 'Memuat daftar usaha...';

  @override
  String get wilayahLoadingAcara => 'Memuat acara...';

  @override
  String get wilayahLoadingVillage => 'Memuat desa...';

  @override
  String get wilayahLoadingVillageList => 'Memuat daftar desa...';

  @override
  String get wilayahSearchVillageCta => 'Cari desa';

  @override
  String get wilayahSeeArea => 'Lihat area';

  @override
  String get wilayahKecamatanProfile => 'Profil Kecamatan';

  @override
  String get wilayahBackToKecamatan => 'Kembali ke kecamatan';

  @override
  String get wilayahDesaProfile => 'Profil Desa';

  @override
  String wilayahDesaInKecamatan(String name) {
    return 'Kec. $name';
  }

  @override
  String get wilayahScrollDown => 'Gulir ke bawah';

  @override
  String get exploreUploadImageFailed => 'Unggah foto gagal';

  @override
  String get exploreSubmitFailed => 'Gagal mengirim. Coba lagi ya.';

  @override
  String get placeSaveFailed => 'Gagal menyimpan. Coba lagi ya.';

  @override
  String get nominatimSearchFailed => 'Pencarian gagal. Coba lagi sebentar.';

  @override
  String get placeFormPhotoRequired => 'Pilih minimal satu foto.';

  @override
  String get contributeTitle => 'Usulkan';

  @override
  String get contributeCheckFieldsTitle =>
      'Periksa kembali isian yang ditandai merah';

  @override
  String get contributeSubmitting => 'Mengirim...';

  @override
  String get contributeSubmitCta => 'Kirim Usulan';

  @override
  String get contributeSentPending =>
      'Setiap kosakata yang diajukan akan melalui proses voting warga untuk ditinjau dan divalidasi bersama, demi menjaga kualitas data komunitas.';

  @override
  String get contributeSentGuest =>
      'Dikirim sebagai tamu. Katanya sudah tayang, menunggu pengecekan warga.';

  @override
  String get contributeBulkTitle => 'Usulkan banyak sekaligus';

  @override
  String get contributeBulkSubtitle =>
      'Isi beberapa kata dan terjemahan dalam satu layar';

  @override
  String get contributeHowToFill => 'Cara mengisi';

  @override
  String get contributeMultiClassHint =>
      'Kata bisa punya lebih dari satu kelas (mis. kata benda sekaligus kata kerja)? Aktifkan mode Lengkap, lalu Tambah makna.';

  @override
  String get contributeLemmaLabel => 'Kata / ungkapan Sambas *';

  @override
  String get contributeLemmaHint => 'Isi kata, peribahasa, atau ungkapan';

  @override
  String get contributePronunciationLabel => 'Pelafalan (opsional)';

  @override
  String get contributePronunciationHint =>
      'Opsional. Tempel teks IPA dari kamus atau generator. Disimpan tanpa garis miring.';

  @override
  String get contributePronunciationFieldHint => 'Contoh: sa.dap atau /sa.dap/';

  @override
  String get contributeTranslationLabel => 'Terjemahan Indonesia *';

  @override
  String get contributeTranslationHint => 'Satu kata/frasa setara di Indonesia';

  @override
  String get contributeKbbiHint =>
      'Tekan icon buku untuk mencari definisi di KBBI';

  @override
  String get contributeDefinitionLabel => 'Penjelasan arti';

  @override
  String get contributeDefinitionHint =>
      'Muncul setelah satu makna dipilih dari KBBI. Tetap jika terjemahan dikosongkan; hilang jika terjemahan diganti kata lain.';

  @override
  String get contributeKindLabel => 'Jenis';

  @override
  String get contributeKindHint =>
      'Opsional. Pilih Idiom/Peribahasa/Ungkapan bila usulan berupa frasa; kata tunggal tidak perlu dipilih.';

  @override
  String get contributeCategoryLabel => 'Kategori';

  @override
  String get contributeCategoryHint =>
      'Opsional. Tag topik lemma (hewan, budaya, buah-buahan). Satu kata boleh lebih dari satu.';

  @override
  String get contributeCategoryPick => 'Pilih kategori';

  @override
  String get contributeCategorySheetTitle => 'Pilih kategori';

  @override
  String get contributeCategorySheetSubtitle =>
      'Boleh lebih dari satu. Chip muncul di atas detail kata.';

  @override
  String get contributeCategorySheetDone => 'Simpan';

  @override
  String get contributeCategorySearchHint => 'Cari kategori';

  @override
  String get contributeCategoryEmpty => 'Tidak ada kategori yang cocok';

  @override
  String get contributeCategoryLoadFailed => 'Gagal memuat kategori';

  @override
  String get contributeRegisterLabel => 'Register';

  @override
  String get contributeRegisterHint =>
      'Opsional. Gaya atau pantangan berbahasa. Halus dan Kasar tidak bisa dipilih bersamaan.';

  @override
  String get contributeWarningLabel => 'Peringatan';

  @override
  String get contributeWarningHint => 'Opsional. Sensitivitas isi makna.';

  @override
  String get contributeDialectLabel => 'Dialek';

  @override
  String get contributeDialectLoadFailed => 'Gagal muat dialek';

  @override
  String get contributeDialectPick => 'Pilih dialek…';

  @override
  String get contributeMeaningLabel => 'Makna *';

  @override
  String get contributeMeaningGuide =>
      'Satu kata bisa punya beberapa arti.\n\nTiap blok: centang Penjelasan arti dan/atau Terjemahan, isi kelas kata.\n\nKelas kata mengikuti tiap makna - kata bisa jadi kata benda di makna pertama, kata kerja di makna kedua. Pakai Tambah makna.';

  @override
  String get contributeAddMeaning => 'Tambah makna';

  @override
  String contributeMaxMeanings(int max) {
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'Maksimal $maxString makna per usulan.';
  }

  @override
  String get contributeCompletenessLabel => 'Kelengkapan';

  @override
  String get contributeCompletenessHint =>
      'Opsional: variasi ejaan, sinonim, antonim. Dibuka di bottomsheet.';

  @override
  String get contributeCompletenessHintField =>
      'Tambah variasi, sinonim, antonim…';

  @override
  String get contributeImagesLabel => 'Gambar';

  @override
  String get contributeImagesHint =>
      'Opsional. Media Explorer tanpa login; kamera/galeri perlu masuk. Maks 3.';

  @override
  String get contributeRegisterConflict =>
      'Halus dan Kasar tidak bisa dipilih bersamaan';

  @override
  String contributeKbbiFilled(String parts) {
    return '$parts diisi dari KBBI - silakan review';
  }

  @override
  String get contributeTranslationMissingTitle =>
      'Isi terjemahan bahasa Indonesia';

  @override
  String contributeMeaningIncomplete(int index) {
    final intl.NumberFormat indexNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String indexString = indexNumberFormat.format(index);

    return 'Makna $indexString: centang dulu Penjelasan arti dan/atau Terjemahan';
  }

  @override
  String get contributeWaitUpload => 'Tunggu upload gambar selesai';

  @override
  String get contributeRemoveFailedImage =>
      'Hapus gambar yang gagal diunggah dulu';

  @override
  String get contributeHistoryRecorded => 'Tercatat di riwayat';

  @override
  String get contributeSeeHistory => 'Lihat riwayat';

  @override
  String get contributeSentTitle => 'Usulan terkirim';

  @override
  String contributeSentPublishedBody(String lemma) {
    return '\"$lemma\" sudah tayang dengan label Menunggu pengecekan. Tim kami cek kemudian.';
  }

  @override
  String get contributeSentPublishedNoLemma =>
      'Kata sudah tayang dengan label Menunggu pengecekan. Tim kami cek kemudian.';

  @override
  String get contributeAddAnother => 'Tambah lagi';

  @override
  String get contributeSeeProposals => 'Lihat usulan';

  @override
  String get contributeGoHome => 'Ke beranda';

  @override
  String get contributeChecking => 'Memeriksa ketersediaan kata...';

  @override
  String get contributeDuplicateExists =>
      'Kata ini sudah ada di kamus. Kamu tetap boleh kirim usulan untuk menambah makna baru.';

  @override
  String get contributeLemmaAvailable =>
      'Kata belum terdaftar di kamus. Silakan lanjut kirim usulan.';

  @override
  String contributeMeaningN(int index) {
    final intl.NumberFormat indexNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String indexString = indexNumberFormat.format(index);

    return 'Makna $indexString';
  }

  @override
  String get contributeRemove => 'Hapus';

  @override
  String get contributeWhatYouKnow => 'Apa yang kamu ketahui? *';

  @override
  String get contributeWhatYouKnowGuide =>
      'Centang yang kamu tahu (boleh keduanya).\n\n• Penjelasan arti - uraian makna berbahasa Indonesia.\n• Terjemahan - satu kata/frasa setara.\n\nForm di bawah muncul sesuai centangan.';

  @override
  String get contributeTranslationSbsLabel => 'Terjemahan Sambas *';

  @override
  String get contributeTranslationSbsHint =>
      'Satu kata/frasa Sambas yang setara - bukan uraian panjang.';

  @override
  String get contributeTranslationIdnGuide =>
      'Satu kata/frasa Indonesia yang setara dengan kata Sambas.\n\nContoh: “makan”. Beda dari penjelasan arti (“aktivitas memasukkan makanan ke mulut”).';

  @override
  String get contributeTranslationSbsHintField =>
      'Terjemahan dalam bahasa Sambas';

  @override
  String get contributeWordClassLoadFailed => 'Gagal muat kelas kata';

  @override
  String get contributeWordClassLabel => 'Kelas kata *';

  @override
  String get contributeWordClassHint =>
      'Nomina, verba, adjektiva, dsb. Bisa dibantu isi lewat ikon buku di kolom terjemahan.';

  @override
  String get contributeWordClassPick => 'Pilih kelas kata…';

  @override
  String get contributeDefinitionFieldLabel => 'Penjelasan arti *';

  @override
  String get contributeDefinitionGuide =>
      'Uraian makna berbahasa Indonesia - bukan terjemahan satu kata.\n\nContoh: “aktivitas memasukkan makanan ke mulut”.';

  @override
  String get contributeDefinitionHintField => 'Jelaskan arti kata ini';

  @override
  String get contributeDialectLoading => 'Memuat dialek';

  @override
  String get contributeRetry => 'Ulangi';

  @override
  String get contributeModeSimple => 'Sederhana';

  @override
  String get contributeModeComplete => 'Lengkap';

  @override
  String get contributeBulkSentTitle => 'Usulan terkirim';

  @override
  String get contributeBulkPartialTitle => 'Sebagian terkirim';

  @override
  String get contributeBulkSentOne => '1 kata berhasil dikirim.';

  @override
  String contributeBulkSentMany(int sent) {
    final intl.NumberFormat sentNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String sentString = sentNumberFormat.format(sent);

    return '$sentString kata berhasil dikirim.';
  }

  @override
  String contributeBulkPartialBody(int sent, int failed) {
    final intl.NumberFormat sentNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String sentString = sentNumberFormat.format(sent);
    final intl.NumberFormat failedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String failedString = failedNumberFormat.format(failed);

    return '$sentString terkirim, $failedString gagal. Perbaiki baris yang gagal lalu kirim ulang.';
  }

  @override
  String get contributeBulkFix => 'Perbaiki';

  @override
  String contributeBulkProgress(int done, int total) {
    final intl.NumberFormat doneNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String doneString = doneNumberFormat.format(done);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'Mengirim $doneString/$totalString...';
  }

  @override
  String get contributeBulkResendPending => 'Kirim ulang yang belum terkirim';

  @override
  String get contributeBulkSendAll => 'Kirim semua';

  @override
  String get contributeBulkHeader => 'Usulkan banyak';

  @override
  String get contributeBulkSentPending =>
      'Setiap kosakata yang diajukan akan melalui proses voting warga untuk ditinjau dan divalidasi bersama, demi menjaga kualitas data komunitas.';

  @override
  String get contributeBulkSentGuest =>
      'Dikirim sebagai tamu. Kata sudah tayang, menunggu pengecekan warga.';

  @override
  String contributeBulkMaxRowsHint(int max) {
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'Maksimal $maxString kata. Isi kata Sambas dan terjemahan Indonesia.';
  }

  @override
  String get contributeBulkAddRow => 'Tambah baris';

  @override
  String contributeBulkMaxRows(int max) {
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'Maksimal $maxString baris per sesi.';
  }

  @override
  String get contributeBulkColumnSambas => 'Sambas';

  @override
  String get contributeBulkColumnIndonesia => 'Indonesia';

  @override
  String contributeBulkLemmaField(int n) {
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return 'Kata Sambas baris $nString';
  }

  @override
  String contributeBulkLemmaExists(int n) {
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return 'Kata Sambas baris $nString, sudah ada di kamus';
  }

  @override
  String contributeBulkTranslationField(int n) {
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return 'Terjemahan Indonesia baris $nString';
  }

  @override
  String get contributeBulkRowSent => 'Terkirim';

  @override
  String contributeBulkRemoveRow(int index) {
    final intl.NumberFormat indexNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String indexString = indexNumberFormat.format(index);

    return 'Hapus baris $indexString';
  }

  @override
  String contributeRelationsSummaryVariants(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString variasi';
  }

  @override
  String contributeRelationsSummarySynonyms(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString sinonim';
  }

  @override
  String contributeRelationsSummaryAntonyms(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString antonim';
  }

  @override
  String get contributeRelationsSummaryNotes => 'catatan';

  @override
  String get contributeRelationsEmptySummary => 'Belum ada';

  @override
  String contributeRelationsMaxItems(int max, String label) {
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'Maksimal $maxString $label';
  }

  @override
  String contributeRelationsDuplicateLemma(String item) {
    return '\"$item\" sama dengan kata yang diusulkan';
  }

  @override
  String contributeRelationsDuplicateItem(String item) {
    return '\"$item\" tertulis lebih dari sekali';
  }

  @override
  String get contributeRelationsLabelVariants => 'variasi';

  @override
  String get contributeRelationsLabelSynonyms => 'sinonim';

  @override
  String get contributeRelationsLabelAntonyms => 'antonim';

  @override
  String get contributeRelationsRelatedMax =>
      'Sinonim + antonim maksimal 5 total';

  @override
  String contributeRelationsSynAntonymConflict(String item) {
    return '\"$item\" tidak boleh sinonim dan antonim sekaligus';
  }

  @override
  String get contributeRelationsSheetTitle => 'Kelengkapan opsional';

  @override
  String get contributeRelationsSheetIntro =>
      'Beberapa item: pisahkan dengan koma. Contoh: ketex, kettek, kete\'';

  @override
  String get contributeRelationsVariantsLabel => 'Variasi penulisan';

  @override
  String get contributeRelationsVariantsHint =>
      'ketex, kettek, kete\' - dipisah koma';

  @override
  String get contributeRelationsSynonymsLabel => 'Sinonim';

  @override
  String get contributeRelationsAntonymsLabel => 'Antonim';

  @override
  String get contributeRelationsListHint => 'kata1, kata2 - dipisah koma';

  @override
  String get contributeRelationsNotesLabel => 'Catatan';

  @override
  String get contributeRelationsNotesHint =>
      'Contoh pemakaian, etimologi, dll.';

  @override
  String get contributeRelationsSave => 'Simpan';

  @override
  String get contributeImagesGuestHint =>
      'Masuk untuk lampirkan gambar (opsional).';

  @override
  String get contributeImagesStockHint =>
      'Pilih foto stock lewat Media Explorer (opsional).';

  @override
  String contributeImagesAltText(String name, String provider) {
    return 'Foto: $name / $provider';
  }

  @override
  String get contributeDialectSheetTitle => 'Pilih dialek';

  @override
  String get contributeDialectSheetAuto => 'Default otomatis · bisa diganti';

  @override
  String get contributeDialectSheetEmpty => 'Tidak ada dialek';

  @override
  String get contributeDuplicateSheetTitle => 'Kata ini sudah ditemukan';

  @override
  String contributeDuplicateSheetBody(String lemma) {
    return 'Pilih dukunganmu agar tercatat di riwayat perubahan $lemma.';
  }

  @override
  String get contributeDuplicateSheetGuestBody =>
      'Masuk dulu untuk mendukung atau menolak makna yang sudah ada.';

  @override
  String get contributeDuplicateSheetLoginCta => 'Masuk untuk mendukung';

  @override
  String get contributeDuplicateSheetSupport => 'Dukung makna ini';

  @override
  String get contributeDuplicateSheetOppose => 'Tidak mendukung';

  @override
  String get contributeKbbiSheetTitle => 'Ambil definisi dari KBBI';

  @override
  String get contributeKbbiSheetIntro =>
      'Ketik kata Indonesia - hasil muncul otomatis. Pilih satu untuk mengisi form.';

  @override
  String get contributeKbbiSheetSearchHint => 'mis. makan, rumah';

  @override
  String contributeKbbiSheetCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString definisi - gulir untuk melihat semua';
  }

  @override
  String get contributeKbbiSheetPrompt => 'Ketik kata untuk mencari di KBBI';

  @override
  String get contributeKbbiSheetEmpty => 'Tidak ditemukan di KBBI';

  @override
  String contributeKbbiSheetSense(int homonym, int sense) {
    final intl.NumberFormat homonymNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String homonymString = homonymNumberFormat.format(homonym);
    final intl.NumberFormat senseNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String senseString = senseNumberFormat.format(sense);

    return 'makna $homonymString.$senseString';
  }

  @override
  String get contributeKbbiSheetLoadFailed => 'Gagal mengambil definisi KBBI';

  @override
  String get contributeKbbiSheetSessionExpired =>
      'Sesi berakhir - masuk lagi untuk memakai KBBI';

  @override
  String get contributeKnowledgeToggleTranslation => 'Terjemahan';

  @override
  String get contributeKnowledgeToggleDefinition => 'Penjelasan arti';

  @override
  String get contributeKnowledgeHintBothMissing =>
      'Centang Penjelasan arti dan/atau Terjemahan. Form makna muncul setelah itu.';

  @override
  String get contributeKnowledgeHintBoth =>
      'Isi terjemahan dan penjelasan arti.';

  @override
  String get contributeKnowledgeHintDefinition =>
      'Isi uraian makna. Terjemahan bisa dilengkapi nanti.';

  @override
  String get contributeKnowledgeHintTranslation =>
      'Isi terjemahan saja. Penjelasan arti bisa dilengkapi nanti.';

  @override
  String get contributeWordClassSheetTitle => 'Pilih kelas kata';

  @override
  String contributeWordClassSheetCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString pilihan - ketuk untuk memilih';
  }

  @override
  String get contributeWordClassSheetEmpty => 'Tidak ada kelas kata';

  @override
  String get contributeWordClassFallbackWork => 'kata kerja';

  @override
  String get contributeWordClassFallbackAdj => 'kata sifat';

  @override
  String get contributeWordClassFallbackNoun => 'kata benda';

  @override
  String get meaningSourceFromKbbi => 'Dari KBBI';

  @override
  String get meaningSourceFromKbbiEdited => 'Dari KBBI (diubah)';

  @override
  String get meaningSourceManual => 'Ketik manual';

  @override
  String get contributeSubmitFailed => 'Gagal mengirim usulan kata';

  @override
  String get contributeSubmitNoWordId =>
      'Server tidak mengembalikan word_id, coba lagi nanti';

  @override
  String get contributeConfirmFailed => 'Gagal mencatat dukungan';

  @override
  String get contributeConfirmThanks =>
      'Terima kasih. Kamu tercatat di riwayat perubahan.';

  @override
  String get contributeServerOutdated =>
      'Server lama merespons. Coba lagi dalam beberapa saat.';

  @override
  String get contributeConnectionFailed =>
      'Gagal terhubung ke server. Coba lagi dalam beberapa saat.';

  @override
  String get contributeRateLimited =>
      'Terlalu banyak usulan dikirim. Coba lagi dalam beberapa saat.';

  @override
  String get contributeValidationFailed =>
      'Periksa kembali isianmu (beberapa kolom perlu diperbaiki).';

  @override
  String get contributeServerTrouble =>
      'Server sedang gangguan. Coba lagi dalam beberapa saat.';

  @override
  String get contributeGenericFailed =>
      'Terjadi kesalahan saat mengirim usulan, coba lagi';

  @override
  String get contributeUploadTokenFailed => 'Gagal mendapat token upload';

  @override
  String get contributeStorageUnavailable =>
      'Penyimpanan gambar belum tersedia';

  @override
  String get contributeImageUploadFailed =>
      'Gagal mengunggah gambar, coba lagi';

  @override
  String get contributeImageKitEmpty => 'Respons ImageKit kosong';

  @override
  String get contributeImageKitIncomplete => 'Respons ImageKit tidak lengkap';

  @override
  String get discussionLoginFirst => 'Masuk dulu ya sebelum mulai diskusi';

  @override
  String get discussionClipboardEmpty => 'Clipboard kosong';

  @override
  String get discussionRecordSheetTitle => 'Rekam untuk diskusi';

  @override
  String get discussionRecordSheetSubtitle =>
      'Maksimal 60 detik. Rekaman dilampirkan setelah deskripsi dikirim.';

  @override
  String get discussionRecordSheetUse => 'Pakai rekaman';

  @override
  String get discussionWaitUpload => 'Tunggu upload gambar selesai';

  @override
  String get discussionBodyRequired =>
      'Tulis dulu pertanyaan atau cerita kamu ya';

  @override
  String get discussionLinkHttpsRequired =>
      'Tautan tidak valid. Coba domain seperti kompas.com';

  @override
  String get discussionAllImagesFailed => 'Semua gambar gagal';

  @override
  String get discussionAllImagesFailedBody =>
      'Teks tetap bisa dikirim tanpa lampiran. Lanjutkan?';

  @override
  String get discussionSendWithoutImages => 'Kirim tanpa gambar';

  @override
  String get discussionSentAudioFailed =>
      'Diskusi terkirim; rekaman gagal dilampirkan';

  @override
  String get discussionSentPending =>
      'Permintaan terkirim, menunggu pengecekan';

  @override
  String get discussionSentPublished => 'Diskusi tayang';

  @override
  String get discussionStorageUnavailable =>
      'Penyimpanan gambar belum tersedia';

  @override
  String get discussionGenericError => 'Terjadi kesalahan, coba lagi';

  @override
  String get discussionCreateTitle => 'Mulai diskusi';

  @override
  String get discussionCreateLoginCta => 'Masuk';

  @override
  String get discussionCreateBodyLabel => 'Deskripsi';

  @override
  String get discussionCreateBodyHint =>
      'Tulis pertanyaan atau cerita kamu di sini. Semakin jelas konteksnya, semakin mudah warga membantu.';

  @override
  String get discussionCreatePaste => 'Tempel';

  @override
  String discussionCreateCharCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString/1.000';
  }

  @override
  String get discussionCreateShareLink => 'Sertakan link dari sosial media';

  @override
  String get discussionCreateLinkLabel => 'Tautan';

  @override
  String get discussionCreateLinkHint =>
      'Tempel link Instagram, TikTok, YouTube, dll. Harus diawali https://';

  @override
  String get discussionCreateAudioLabel => 'Rekam suara (opsional)';

  @override
  String discussionCreateAudioReady(int sec) {
    final intl.NumberFormat secNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String secString = secNumberFormat.format(sec);

    return 'Rekaman siap · ${secString}s';
  }

  @override
  String get discussionCreateRerecord => 'Ulangi';

  @override
  String get discussionCreateRecordCta => 'Rekam suara';

  @override
  String get discussionCreatePhotoLabel => 'Foto (opsional, maks 4)';

  @override
  String get discussionCreatePhotoLoginHint => 'Masuk untuk lampirkan foto.';

  @override
  String get discussionImageUploadFailed => 'Satu gambar gagal diunggah';

  @override
  String get discussionSending => 'Mengirim...';

  @override
  String get discussionSendCta => 'Kirim';

  @override
  String discussionRetryAfter(String message, String retry) {
    return '$message Coba lagi dalam $retry detik.';
  }

  @override
  String get discussionServerOutdated =>
      'Server lama merespons. Coba lagi dalam beberapa saat.';

  @override
  String get discussionConnectionFailed =>
      'Gagal terhubung ke server. Coba lagi dalam beberapa saat.';

  @override
  String get discussionUploadCredsIncomplete =>
      'Kredensial upload tidak lengkap';

  @override
  String get discussionResponseIncomplete => 'Response diskusi tidak lengkap';

  @override
  String get discussionAudioSendFailed => 'Gagal mengirim rekaman suara';

  @override
  String get discussionFeedLoadFailed => 'Gagal memuat diskusi';

  @override
  String get discussionHistoryLoadFailed => 'Gagal memuat riwayat diskusi';

  @override
  String get discussionDetailIncomplete => 'Detail diskusi tidak lengkap';

  @override
  String get discussionDetailLoadFailed => 'Gagal memuat detail diskusi';

  @override
  String get discussionReplyIncomplete => 'Balasan tidak lengkap';

  @override
  String get discussionReplySendFailed => 'Gagal mengirim balasan';

  @override
  String get discussionReplyAudioIncomplete => 'Balasan suara tidak lengkap';

  @override
  String get discussionReplyDeleteFailed => 'Gagal menghapus balasan';

  @override
  String get discussionQueueLoadFailed => 'Gagal memuat antrean diskusi';

  @override
  String get discussionApproveResponseIncomplete =>
      'Respons approve tidak lengkap';

  @override
  String get discussionApproveFailed => 'Gagal menyetujui diskusi';

  @override
  String get discussionRejectResponseIncomplete =>
      'Respons reject tidak lengkap';

  @override
  String get discussionRejectFailed => 'Gagal menolak diskusi';

  @override
  String get discussionLoginToReply => 'Masuk dulu untuk membalas';

  @override
  String get discussionLoginToVote => 'Masuk dulu untuk memberi vote';

  @override
  String get discussionReplySent => 'Balasan terkirim';

  @override
  String get discussionReplyDeleteTitle => 'Hapus balasan?';

  @override
  String get discussionReplyDeleteBody => 'Balasan akan dihapus dari thread.';

  @override
  String get discussionReplyDeleted => 'Balasan dihapus';

  @override
  String get discussionHelpDetailTitle => 'Detail Bantuan';

  @override
  String get discussionRetry => 'Coba lagi';

  @override
  String get discussionAlsoCurious => 'Saya juga ingin tahu';

  @override
  String get discussionRepliesLabel => 'Balasan';

  @override
  String discussionRepliesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Balasan · $countString';
  }

  @override
  String get discussionRepliesPendingLocked =>
      'Balasan dibuka setelah permintaan ditayangkan.';

  @override
  String get discussionRepliesUnavailable =>
      'Thread balasan tidak tersedia untuk status ini.';

  @override
  String get discussionRepliesEmpty =>
      'Belum ada balasan. Jadilah yang pertama membantu.';

  @override
  String get discussionRepliesRemovedModerator => 'Balasan dihapus moderator';

  @override
  String get discussionRepliesRemovedAuthor => 'Balasan dihapus penulis';

  @override
  String get discussionPinned => 'Disematkan';

  @override
  String get discussionHelpfulQuestion => 'Jawaban membantu?';

  @override
  String get discussionReplyLoginCta => 'Masuk untuk membalas';

  @override
  String get discussionReplyHint => 'Tulis balasan… Tap kata untuk taut lemma.';

  @override
  String get discussionPhotoTapHintMany =>
      'Ketuk foto untuk melihat ukuran penuh · geser untuk foto lain';

  @override
  String get discussionPhotoTapHintOne =>
      'Ketuk foto untuk melihat ukuran penuh';

  @override
  String get discussionFeedTitle => 'Ruang Diskusi';

  @override
  String get discussionFeedRetry => 'Coba lagi';

  @override
  String get discussionFeedEmpty => 'Belum ada diskusi yang tayang';

  @override
  String get discussionFeedEmptyBody =>
      'Kirim foto atau teks yang sulit diterjemahkan supaya warga bisa membantu.';

  @override
  String get discussionFeedNewThread => 'Mulai thread baru…';

  @override
  String discussionFeedPhotos(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString foto';
  }

  @override
  String get discussionFeedAudio => 'Rekaman suara';

  @override
  String get discussionFeedSortNewest => 'Terbaru';

  @override
  String get discussionFeedSortPopular => 'Populer';

  @override
  String get discussionFeedSortByUpvote => 'Menurut upvote';

  @override
  String get discussionFeedSortByTime => 'Menurut waktu';

  @override
  String get discussionFeedSortCreated => 'Dibuat';

  @override
  String get discussionFeedSortActivity => 'Dibalas';

  @override
  String get discussionFeedSortVotes => 'Vote';

  @override
  String get discussionFeedSortReplies => 'Balasan';

  @override
  String get discussionFeedSortAsc => 'Urutan naik';

  @override
  String get discussionFeedSortDesc => 'Urutan turun';

  @override
  String get discussionFeedSortAscShort => 'Naik';

  @override
  String get discussionFeedSortDescShort => 'Turun';

  @override
  String get discussionStatusAll => 'Semua';

  @override
  String get discussionStatusPending => 'Menunggu';

  @override
  String get discussionStatusPublished => 'Tayang';

  @override
  String get discussionStatusRejected => 'Ditolak';

  @override
  String get discussionStatusTakenDown => 'Diturunkan';

  @override
  String get discussionMyTitle => 'Bantuan Saya';

  @override
  String get discussionMyLoginFirst =>
      'Masuk dulu untuk melihat riwayat diskusi kamu';

  @override
  String get discussionMyHistoryLoadFailed => 'Gagal memuat riwayat';

  @override
  String get discussionMyEmpty => 'Belum ada diskusi';

  @override
  String get discussionMyEmptyBody =>
      'Kirim teks atau foto yang sulit diterjemahkan.';

  @override
  String get discussionMyStartCta => 'Mulai diskusi';

  @override
  String get discussionMyNoText => 'Tanpa teks';

  @override
  String get discussionReplyRecordTitle => 'Rekam balasan suara';

  @override
  String get discussionReplyRecordSubtitle =>
      'Maksimal 60 detik. Caption teks bisa ditambahkan di kolom balasan sebelum merekam.';

  @override
  String get discussionReplyRecordSubmit => 'Kirim rekaman';

  @override
  String get discussionImageCensored =>
      'Gambar disensor. Ketuk untuk menampilkan.';

  @override
  String get discussionImageViolenceTap => 'Kekerasan · ketuk untuk lihat';

  @override
  String get discussionImageViolence => 'Konten kekerasan';

  @override
  String get discussionNotReady => 'Belum siap';

  @override
  String get discussionQuestionPending => 'Pertanyaan belum tayang';

  @override
  String get discussionReplyMinLength => 'Balasan minimal 1 karakter';

  @override
  String get eventPickDate => 'Pilih tanggal';

  @override
  String get eventPickTime => 'Pilih jam';

  @override
  String get eventFormIncomplete => 'Lengkapi dulu ya';

  @override
  String get eventFormNameRequired => 'Nama acara wajib diisi.';

  @override
  String get eventFormDescRequired => 'Ceritakan singkat acaranya.';

  @override
  String get eventFormCategoryRequired => 'Pilih kategori acara dulu.';

  @override
  String get eventFormStartRequired => 'Tentukan tanggal mulai.';

  @override
  String get eventFormEndRequired => 'Tentukan waktu selesai.';

  @override
  String get eventFormEndBeforeStart =>
      'Waktu selesai tidak boleh sebelum waktu mulai.';

  @override
  String get eventFormLocationRequired => 'Tuliskan lokasi acaranya.';

  @override
  String get eventFormLinkHttpsRequired =>
      'Link sumber tidak valid. Coba domain seperti kompas.com';

  @override
  String get eventFormWaitUpload => 'Tunggu upload poster selesai.';

  @override
  String get eventFormRemoveFailedPoster =>
      'Hapus poster yang gagal diunggah dulu.';

  @override
  String get eventContributeTitle => 'Usulkan acara';

  @override
  String get eventSubmitting => 'Mengirim...';

  @override
  String get eventSubmitCta => 'Kirim usulan';

  @override
  String get eventFormIntro =>
      'Isi nama, kategori, dan tanggal mulai. Yang lain boleh dikosongkan. Usulan ditinjau dulu sebelum tayang.';

  @override
  String get eventFormNameLabel => 'Nama acara';

  @override
  String get eventFormDescLabel => 'Deskripsi';

  @override
  String get eventFormDescHint => 'Opsional - ceritakan singkat acaranya';

  @override
  String get eventFormScheduleLabel => 'Jadwal';

  @override
  String get eventFormStartDateLabel => 'Tanggal mulai';

  @override
  String get eventFormStartTimeLabel => 'Jam mulai (opsional)';

  @override
  String get eventFormEndDateLabel => 'Tanggal selesai (opsional)';

  @override
  String get eventFormEndTimeLabel => 'Jam selesai (opsional)';

  @override
  String eventScheduleRange(String start, String end) {
    return '$start - $end';
  }

  @override
  String eventFormSchedulePreview(String schedule) {
    return 'Pratinjau: $schedule';
  }

  @override
  String get eventFormEndTimePlaceholderThroughEndDate =>
      'Opsional - sampai tanggal selesai';

  @override
  String get eventFormLocationLabel => 'Lokasi';

  @override
  String get eventFormLocationHint => 'Opsional - nama tempat atau alamat';

  @override
  String get eventFormMapHint =>
      'Ketuk peta untuk memilih koordinat. Opsional.';

  @override
  String eventFormCoords(String lat, String lng) {
    return '$lat, $lng';
  }

  @override
  String get eventFormClearCoords => 'Hapus koordinat';

  @override
  String get eventFormPosterLabel => 'Poster acara';

  @override
  String get eventFormPosterHint =>
      'Bisa lebih dari satu foto. Gambar pertama jadi sampul.';

  @override
  String get eventFormOrganizerLabel => 'Penyelenggara';

  @override
  String get eventFormSourceLabel => 'Sumber resmi';

  @override
  String get eventFormSourceHint =>
      'Kalau acaranya ada di Facebook, Instagram, atau website, tempel link-nya di sini.';

  @override
  String get eventFormSourceLinkLabel => 'Link sumber';

  @override
  String get eventFormSourceLinkHint =>
      'kompas.com atau https://... (opsional)';

  @override
  String get eventFormCreditLabel => 'Kredit penerbit';

  @override
  String get eventFormCreditHint => 'Opsional, mis. nama panitia';

  @override
  String get eventProposalTitle => 'Usulan acara';

  @override
  String get eventProposalSent => 'Usulan kamu sudah terkirim';

  @override
  String get eventProposalSentBody =>
      'Tim kami akan meninjaunya dulu. Kalau lolos, acaranya tayang di daftar acara.';

  @override
  String get eventProposalBack => 'Kembali';

  @override
  String get eventCategoryLabel => 'Kategori';

  @override
  String get eventCategoryPickerTitle => 'Pilih kategori acara';

  @override
  String get eventCategoryPickerHint => 'Pilih kategori';

  @override
  String get eventSourcePlatformLabel => 'Platform sumber';

  @override
  String get eventSourcePlatformPicker => 'Pilih platform (opsional)';

  @override
  String get eventSourcePlatformNone => 'Tidak ada';

  @override
  String get eventSourcePlatformNoneDesc => 'Acara tanpa tautan asal';

  @override
  String get eventProposalsTitle => 'Usulan acara';

  @override
  String get eventProposalsLoadFailed =>
      'Gagal memuat usulan. Periksa koneksi lalu coba lagi.';

  @override
  String get eventProposalCancelTitle => 'Batalkan usulan?';

  @override
  String get eventProposalCancelBody =>
      'Usulan yang dibatalkan tidak dikirim ke peninjau.';

  @override
  String get eventProposalCancelCta => 'Batalkan';

  @override
  String get eventProposalStatusApproved => 'Disetujui';

  @override
  String get eventProposalStatusRejected => 'Ditolak';

  @override
  String get eventProposalStatusRevision => 'Perlu revisi';

  @override
  String get eventProposalStatusPending => 'Menunggu';

  @override
  String get eventProposalsLoginGate => 'Masuk dulu untuk melihat usulan kamu';

  @override
  String get eventProposalsEmpty => 'Belum ada usulan';

  @override
  String get eventProposalsEmptyHint =>
      'Status usulan yang sudah direview akan muncul di sini.';

  @override
  String get eventProposalsLoadFailedShort => 'Gagal memuat usulan';

  @override
  String eventDaySheetTitle(String date) {
    return 'Acara $date';
  }

  @override
  String get eventDaySheetEmpty => 'Belum ada acara di tanggal ini';

  @override
  String get eventCalendarDayHasEventsSemantics => 'Ada acara';

  @override
  String get eventCalendarShow => 'Tampilkan kalender acara';

  @override
  String get eventCalendarHide => 'Sembunyikan kalender';

  @override
  String get eventListTitle => 'Acara';

  @override
  String get eventListSubtitle => 'Festival, pameran, dan kegiatan di Sambas';

  @override
  String get eventHeroSemantics =>
      'Ilustrasi keluarga menonton festival budaya di tepi sungai';

  @override
  String get eventListSearch => 'Cari acara';

  @override
  String get eventListRetry => 'Coba lagi';

  @override
  String get eventListFilterAll => 'Semua';

  @override
  String get eventListEmptyFiltered => 'Belum ada acara yang cocok';

  @override
  String get eventListEmpty => 'Belum ada acara';

  @override
  String get eventListEmptySearchHint => 'Coba kata lain ya.';

  @override
  String get eventListEmptyHint =>
      'Kalau ada acara di sekitarmu, bisa kamu usulkan sendiri.';

  @override
  String get eventListProposeCta => 'Usulkan acara';

  @override
  String get eventListLoadFailed => 'Gagal memuat acara';

  @override
  String get eventListLoadFailedBody =>
      'Periksa koneksi internetmu lalu coba lagi ya.';

  @override
  String get eventStatusUpcoming => 'Akan datang';

  @override
  String get eventStatusOngoing => 'Sedang berlangsung';

  @override
  String get eventStatusEnded => 'Sudah selesai';

  @override
  String get eventStatusCancelled => 'Dibatalkan';

  @override
  String get eventPlatformFacebook => 'Facebook';

  @override
  String get eventPlatformInstagram => 'Instagram';

  @override
  String get eventPlatformWebsite => 'Website';

  @override
  String get eventPlatformTiktok => 'TikTok';

  @override
  String get eventPlatformYoutube => 'YouTube';

  @override
  String get eventPlatformWhatsapp => 'WhatsApp';

  @override
  String get eventPlatformOther => 'Lainnya';

  @override
  String get eventDetailTitle => 'Acara';

  @override
  String get eventDetailRelatedPlaces => 'Wisata terkait';

  @override
  String get eventDetailOfficialSource => 'Sumber resmi';

  @override
  String eventDetailPosterCounter(int current, int total) {
    final intl.NumberFormat currentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String currentString = currentNumberFormat.format(current);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$currentString/$totalString';
  }

  @override
  String eventDetailVillage(String name) {
    return 'Desa $name';
  }

  @override
  String eventDetailOrganizer(String name) {
    return 'Diselenggarakan oleh $name';
  }

  @override
  String get eventDetailNotFound => 'Acara ini tidak ditemukan';

  @override
  String get eventDetailSeeList => 'Lihat daftar acara';

  @override
  String get eventDetailLoadFailed => 'Gagal memuat acara';

  @override
  String get eventChipUpcoming => 'Akan datang';

  @override
  String get eventChipOngoing => 'Berlangsung';

  @override
  String get eventChipEnded => 'Selesai';

  @override
  String get eventChipCancelled => 'Dibatalkan';

  @override
  String eventDateRange(String start, String end) {
    return '$start - $end';
  }

  @override
  String get eventPosterUploadFailed => 'Unggah poster gagal';

  @override
  String get eventSaveFailed => 'Gagal menyimpan. Coba lagi.';

  @override
  String get eventFormOrganizerHint => 'Opsional';

  @override
  String get analyticsTitle => 'Analitik';

  @override
  String get analyticsForbiddenTitle => 'Akses terbatas';

  @override
  String get analyticsForbiddenBody =>
      'Hanya admin dan root yang boleh membuka analitik.';

  @override
  String get analyticsStatsLoadFailed => 'Statistik gagal dimuat';

  @override
  String get analyticsStatsLoadFailedHint =>
      'Gagal terhubung ke server. Coba lagi dalam beberapa saat.';

  @override
  String get analyticsSeriesContributions => 'Kontribusi';

  @override
  String get analyticsSeriesVotes => 'Vote';

  @override
  String get analyticsSeriesComments => 'Komentar';

  @override
  String get analyticsSeriesUsers => 'User baru';

  @override
  String get analyticsSeriesUsersShort => 'User';

  @override
  String get analyticsSeriesSearches => 'Cari';

  @override
  String get analyticsKpiWords => 'Kata';

  @override
  String get analyticsKpiWordsFallback => 'Total entri kamus';

  @override
  String analyticsKpiVerified(String count) {
    return 'Verif $count';
  }

  @override
  String analyticsKpiPublished(String count) {
    return 'Tayang $count';
  }

  @override
  String analyticsKpiPendingReview(String count) {
    return '$count menunggu review';
  }

  @override
  String get analyticsKpiUsers => 'Pengguna';

  @override
  String analyticsKpiOnline(String count) {
    return 'Online 15 mnt $count';
  }

  @override
  String get analyticsKpiAuditTitle => 'Mutasi 7 hari';

  @override
  String get analyticsKpiAuditSubtitle => 'Entri audit log';

  @override
  String get analyticsVoteUp => 'Vote naik';

  @override
  String get analyticsVoteDown => 'Vote turun';

  @override
  String get analyticsDiscussionEmptyBody => '(diskusi tanpa teks)';

  @override
  String analyticsSearchMissTerm(String term) {
    return 'mencari $term tapi tidak terdapat. Bantu isi.';
  }

  @override
  String get analyticsAttentionTitle => 'Perlu tindakan';

  @override
  String get analyticsNoQueue => 'Tidak ada antrean.';

  @override
  String get analyticsTodayHeading => 'Hari ini';

  @override
  String get analyticsAttentionReview => 'Review kata';

  @override
  String get analyticsAttentionReports => 'Laporan';

  @override
  String get analyticsAttentionVerifier => 'Verifikator';

  @override
  String get analyticsEngagementTitle => 'Pemakaian aplikasi';

  @override
  String get analyticsEngagementNotConfigured =>
      'GA4 mobile belum terhubung di server.';

  @override
  String get analyticsEngagementEmpty =>
      'Belum ada data pemakaian di rentang ini.';

  @override
  String get analyticsEngagementLoadFailed =>
      'Statistik pemakaian app gagal dimuat.';

  @override
  String get analyticsEngagementSourceGa4 =>
      'Sumber: Google Analytics (zona property).';

  @override
  String get analyticsEngagementTopUsersTitle =>
      'Paling sering buka app (login)';

  @override
  String get analyticsEngagementTopUsersSource =>
      'Sumber: data sesi internal (WIB), bukan GA4.';

  @override
  String get analyticsEngagementMau => 'Pengguna aktif (28 hari)';

  @override
  String get analyticsEngagementAvgDau => 'Rata-rata DAU/hari';

  @override
  String get analyticsEngagementSessions => 'Sesi';

  @override
  String get analyticsEngagementAvgDuration => 'Durasi rata-rata/sesi';

  @override
  String get analyticsEngagementStickiness => 'Stickiness';

  @override
  String analyticsChartTitle(int days) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String daysString = daysNumberFormat.format(days);

    return 'Aktivitas $daysString hari';
  }

  @override
  String get analyticsChartEmpty => 'Belum ada data.';

  @override
  String get analyticsFeedTitle => 'Aktivitas terbaru';

  @override
  String get analyticsFeedError => 'Gagal memuat aktivitas.';

  @override
  String get analyticsFeedEmpty => 'Belum ada aktivitas.';

  @override
  String get analyticsStatusHeading => 'Status';

  @override
  String get analyticsTabProblems => 'Masalah';

  @override
  String get analyticsWordPendingReview => 'Menunggu review';

  @override
  String get analyticsWordDraft => 'Draft (tidak tayang)';

  @override
  String get analyticsWordPublished => 'Tayang';

  @override
  String get analyticsWordRejected => 'Ditolak';

  @override
  String get analyticsProblemClosed => 'Selesai';

  @override
  String get analyticsProblemBug => 'Laporan bug';

  @override
  String get analyticsProblemWord => 'Laporan kata';

  @override
  String get analyticsVerifierPending => 'Menunggu';

  @override
  String get analyticsVerifierApproved => 'Disetujui';

  @override
  String get analyticsVerifierRejected => 'Ditolak';

  @override
  String get pantunTitle => 'Pantun';

  @override
  String get pantunSend => 'Kirim';

  @override
  String get pantunSending => 'Mengirim...';

  @override
  String get pantunComposeModeText => 'Tulis pantun';

  @override
  String get pantunComposeModeVoice => 'Rekam suara';

  @override
  String get pantunComposeTextHint => 'Empat baris dengan pola rima.';

  @override
  String get pantunComposeVoiceHint =>
      'Bacaan 7,5 sampai 60 detik, tanpa menulis baris.';

  @override
  String get pantunRecordAudio => 'Rekam';

  @override
  String get pantunRecordAudioTitle => 'Rekam bacaan pantun';

  @override
  String get pantunRecordAudioSubtitle =>
      'Minimal 7,5 detik, maksimal 60 detik.';

  @override
  String pantunRecordAudioAttached(int seconds) {
    return 'Bacaan $seconds detik siap dikirim';
  }

  @override
  String get pantunRecordAudioRemove => 'Batalkan';

  @override
  String get threadAudioPlay => 'Putar rekaman';

  @override
  String get threadAudioPause => 'Jeda rekaman';

  @override
  String get threadAudioRetry => 'Gagal memutar, ketuk untuk coba lagi';

  @override
  String get threadAudioPlaying => 'Sedang diputar';

  @override
  String get threadAudioLoading => 'Memuat rekaman';

  @override
  String get threadAudioIdle => 'Ketuk untuk putar';

  @override
  String get pantunWrite => 'Buat pantun';

  @override
  String get pantunReply => 'Balas pantun';

  @override
  String get pantunDelete => 'Hapus pantun';

  @override
  String get pantunDeleteConfirm => 'Hapus';

  @override
  String get pantunCancel => 'Batal';

  @override
  String get pantunDeletedToast => 'Pantun dihapus';

  @override
  String get pantunReplyDeletedToast => 'Balasan dihapus';

  @override
  String get pantunLoadFailed => 'Gagal memuat pantun. Coba lagi ya.';

  @override
  String get pantunLoadFailedShort => 'Gagal memuat pantun';

  @override
  String get pantunSearchFailed => 'Gagal mencari pantun';

  @override
  String get pantunSendFailed =>
      'Gagal mengirim pantun. Coba lagi sebentar ya.';

  @override
  String get pantunDeleteFailed => 'Gagal menghapus pantun. Coba lagi ya.';

  @override
  String get pantunRequestFailed => 'Gagal memproses permintaan. Coba lagi ya.';

  @override
  String get pantunComposeIncomplete => 'Lengkapi keempat baris dulu ya.';

  @override
  String get pantunComposeLine1Hint => 'Baris 1 (pembayang)';

  @override
  String get pantunComposeLine2Hint => 'Baris 2 (pembayang)';

  @override
  String get pantunComposeLine3Hint => 'Baris 3 (isi)';

  @override
  String get pantunComposeLine4Hint => 'Baris 4 (isi)';

  @override
  String get pantunComposeReplying => 'Membalas';

  @override
  String pantunComposeReplyingAuthor(String author) {
    return 'Membalas $author';
  }

  @override
  String get pantunComposeDiscardDraft => 'Buang draf';

  @override
  String get pantunComposeDiscardDraftTitle => 'Buang draf pantun?';

  @override
  String get pantunComposeDiscardDraftBody =>
      'Baris yang sudah kamu tulis di perangkat ini akan dihapus.';

  @override
  String get pantunComposeDiscardDraftConfirm => 'Buang';

  @override
  String get contributeFormResetTooltip => 'Kosongkan form';

  @override
  String get contributeFormResetTitle => 'Kosongkan form usulan?';

  @override
  String get contributeFormResetBody =>
      'Isi yang sudah kamu ketik hilang. Draft halaman lain tidak ikut terhapus.';

  @override
  String get contributeFormResetConfirm => 'Kosongkan';

  @override
  String get pantunComposeRhymeOk => 'Pola rima cocok';

  @override
  String pantunComposeRhymeOkScheme(String scheme) {
    return 'Pola rima $scheme cocok';
  }

  @override
  String pantunComposeRhymeMismatchPair(int a, int b) {
    final intl.NumberFormat aNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String aString = aNumberFormat.format(a);
    final intl.NumberFormat bNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String bString = bNumberFormat.format(b);

    return 'Baris $aString & $bString belum berima';
  }

  @override
  String pantunComposeRhymeLastWordUndetected(int line) {
    final intl.NumberFormat lineNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String lineString = lineNumberFormat.format(line);

    return 'Kata akhir baris $lineString tidak terdeteksi. Perbaiki ya.';
  }

  @override
  String get pantunReplyAction => 'Balas';

  @override
  String get pantunComposeDraftSaved => 'Draf tersimpan';

  @override
  String get pantunComposeQuoteMissing =>
      'Balasan sudah tidak ada. Cuplikan diganti ke pantun induk.';

  @override
  String get pantunWriteLoginRequired =>
      'Login dulu ya sebelum menulis pantun.';

  @override
  String get pantunVoteLoginRequired => 'Masuk dulu untuk memberi vote';

  @override
  String get permainanTitle => 'Permainan';

  @override
  String get permainanComingSoon => 'Segera';

  @override
  String get permainanHeroSubtitle =>
      'Asah kosakata Melayu Sambas lewat tebak kata dan teka-teki.';

  @override
  String get permainanHeroSemantics =>
      'Ilustrasi dua anak bermain puzzle kata di kampung Sambas';

  @override
  String get pantunReplyLoginRequired =>
      'Login dulu ya sebelum membalas pantun.';

  @override
  String get pantunDeleteConfirmTitle => 'Hapus pantun?';

  @override
  String get pantunDeleteConfirmBody =>
      'Pantun dan seluruh balasannya akan hilang dari feed.';

  @override
  String get pantunDeleteReplyConfirm => 'Hapus balasan?';

  @override
  String get pantunDeleteReplyConfirmBody =>
      'Balasan akan dihapus dari thread pantun.';

  @override
  String get pantunReplies => 'Balasan';

  @override
  String pantunRepliesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Balasan · $countString';
  }

  @override
  String get pantunNoReplies => 'Belum ada balasan. Balas dulu, yuk.';

  @override
  String get pantunDeleteFeedConfirmBody =>
      'Pantun akan hilang dari feed. Tindakan ini tidak bisa dibatalkan.';

  @override
  String get pantunSearchHint => 'Cari pantun atau balasan...';

  @override
  String get pantunEmptyTitle => 'Belum ada pantun';

  @override
  String get pantunEmptyBody =>
      'Jadi yang pertama menulis pantun Sambas di sini ya.';

  @override
  String get pantunSearchEmptyTitle => 'Tidak ada pantun yang cocok';

  @override
  String get pantunSearchEmptyBody =>
      'Coba kata lain, mis. nama tempat atau binatang.';

  @override
  String get reviewDiscussionBadgeCensored => 'S';

  @override
  String get reviewDiscussionBadgeViolence => 'K';

  @override
  String eventProposalRejectBody(String reason) {
    return 'Kamu menolak usulan ini. Alasan: $reason';
  }

  @override
  String get eventProposalRejectTitle => 'Tolak usulan';

  @override
  String get eventProposalConfirmBody => 'Yakin ingin membatalkan usulan ini?';

  @override
  String get eventProposalConfirmTitle => 'Batal usulan';

  @override
  String get eventProposalSubmitTitle => 'Masuk dulu untuk memberi usulan';

  @override
  String get eventListAll => 'Semua';

  @override
  String get eventProposalEmptyBody => 'Belum ada usulan acara.';

  @override
  String get eventProposalEmptyBodyAlt => 'Belum ada usulan acara yang cocok';

  @override
  String get eventSearchEmptyTitle => 'Tidak ada acara yang cocok';

  @override
  String get eventSearchEmptyBody =>
      'Coba kata lain, mis. nama tempat atau binatang.';

  @override
  String get eventSearchMissTitle => 'Tidak ada acara';

  @override
  String get eventSearchMissBody => 'Acara ini tidak ditemukan. Bantu usahakan';

  @override
  String get eventSwipeApprove => 'Disetujui geser kanan';

  @override
  String get eventSwipeReject => 'Ditolak geser kiri';

  @override
  String get eventSwipeSkip => 'Lewati geser ke atas';

  @override
  String get eventStart => 'Mulai';

  @override
  String get eventEnd => 'Selesai';

  @override
  String get eventDetailNoPoster => 'Belum ada poster';

  @override
  String get eventProposalEmptyHint =>
      'Usulan acara yang kamu kirim akan tampil di sini.';

  @override
  String get eventProposalLoadFailedHint =>
      'Periksa koneksi internetmu lalu coba lagi ya.';

  @override
  String get eventListEmptyNoQuery => 'Belum ada acara';

  @override
  String get eventListEmptyQuery => 'Belum ada acara yang cocok';

  @override
  String get eventListEmptyTryOther => 'Coba kata lain ya.';

  @override
  String get eventListEmptyProposePrompt =>
      'Kalau ada acara di sekitarmu, bisa kamu usulkan sendiri.';

  @override
  String get eventListProposeAction => 'Usulkan acara';

  @override
  String get eventListLoadFailedSub =>
      'Periksa koneksi internetmu lalu coba lagi ya.';

  @override
  String get eventListSearchHint => 'Cari acara';

  @override
  String get eventProposalLoadFailedDefault =>
      'Gagal memuat usulan. Periksa koneksi lalu coba lagi.';

  @override
  String get eventProposalCancelConfirmTitle => 'Batalkan usulan?';

  @override
  String get eventProposalCancelConfirmDesc =>
      'Usulan yang dibatalkan tidak dikirim ke peninjau.';

  @override
  String get eventProposalCancelAction => 'Batalkan';

  @override
  String get eventProposalLoginPrompt => 'Masuk dulu untuk melihat usulan kamu';

  @override
  String get eventProposalEmptyTitle => 'Belum ada usulan';

  @override
  String get eventProposalEmptyReviewedHint =>
      'Status usulan yang sudah direview akan muncul di sini.';

  @override
  String get eventProposalLoadFailedTitle => 'Gagal memuat usulan';

  @override
  String get commonGenericError => 'Terjadi kesalahan, coba lagi';

  @override
  String get commonOk => 'OK';

  @override
  String get commonSettings => 'Pengaturan';

  @override
  String get verifierApplicationTitle => 'Jadi verifikator';

  @override
  String get verifierApplicationRoleTitle => 'Peran verifikator';

  @override
  String get verifierApplicationRoleIntro =>
      'Baca ringkas apa itu verifikator dan apa saja yang dilakukan sebelum mengajukan diri.';

  @override
  String get verifierApplicationWhatIsTitle => 'Apa itu verifikator';

  @override
  String get verifierApplicationWhatIsBody =>
      'Verifikator adalah anggota komunitas yang memeriksa usulan kata warga sebelum entri dianggap terverifikasi di kamus. Peran ini menjaga arti, contoh, dan terjemahan tetap akurat.';

  @override
  String get verifierApplicationWhatDoTitle => 'Apa yang dilakukan';

  @override
  String get verifierApplicationWhatDoBody =>
      'Meninjau antrean kontribusi: menyetujui usulan yang tepat, menolak dengan alasan jika kurang layak, atau mengoreksi isi agar entri siap tayang. Keputusan itu menentukan apakah kata tampil sebagai Terverifikasi.';

  @override
  String get verifierApplicationUnchangedTitle => 'Yang tidak berubah';

  @override
  String get verifierApplicationUnchangedBody =>
      'Kamu tetap bisa mengusulkan kata seperti biasa. Data kontak dan bukti sosial pada pengajuan tidak tampil di profil publik.';

  @override
  String get verifierApplicationDataTitle => 'Data yang diminta saat ajukan';

  @override
  String get verifierApplicationDataBody =>
      'Nomor HP dan alamat dipakai admin untuk menghubungi dan memastikan pemohon orang nyata dari komunitas. Username media sosial plus tangkapan layar membuktikan akun itu milik pemohon, bukan tautan kosong.';

  @override
  String get verifierApplicationAfterTitle => 'Setelah disetujui';

  @override
  String get verifierApplicationAfterBody =>
      'Masuk ulang agar peran Verifikator aktif di aplikasi. Antrean tinjau kemudian muncul di Profil. Kamu akan mendapat notifikasi saat pengajuan diputuskan.';

  @override
  String get verifierApplicationApprovedTitle => 'Pengajuan disetujui';

  @override
  String get verifierApplicationApprovedBody =>
      'Selamat, kamu resmi jadi verifikator. Login ulang biar perannya aktif di aplikasi.';

  @override
  String get verifierApplicationReLoginCta => 'Masuk ulang';

  @override
  String get verifierApplicationOpeningLogin => 'Membuka halaman masuk...';

  @override
  String get verifierApplicationPendingTitle => 'Pengajuan sedang ditinjau';

  @override
  String get verifierApplicationPendingBody =>
      'Tim admin masih meninjau pengajuanmu. Nanti kamu dapat notifikasi begitu ada keputusan.';

  @override
  String get verifierApplicationLearnTitle => 'Pelajari peran verifikator';

  @override
  String get verifierApplicationLearnSubtitle =>
      'Apa itu verifikator dan apa saja yang dilakukan';

  @override
  String get verifierApplicationNeedsRevisionTitle => 'Perlu perbaikan';

  @override
  String get verifierApplicationRejectedTitle => 'Pengajuan ditolak';

  @override
  String get verifierApplicationRejectedBody =>
      'Data kurang lengkap. Perbaiki lalu kirim ulang.';

  @override
  String get verifierApplicationCannotSendTitle =>
      'Pengajuan belum bisa dikirim';

  @override
  String get verifierApplicationPhoneRequired => 'Nomor HP wajib diisi.';

  @override
  String get verifierApplicationPhoneInvalid =>
      'Nomor HP tidak valid. Contoh: 81234567890.';

  @override
  String get verifierApplicationAddressMin => 'Alamat minimal 10 karakter.';

  @override
  String get verifierApplicationSocialMin =>
      'Tambahkan minimal satu akun media sosial.';

  @override
  String get verifierApplicationAccountFirst => 'akun pertama';

  @override
  String verifierApplicationAccountNth(int n) {
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return 'akun ke-$nString';
  }

  @override
  String verifierApplicationPickPlatformFor(String label) {
    return 'Pilih platform untuk $label.';
  }

  @override
  String verifierApplicationUsernameMinFor(String label) {
    return 'Nama atau username $label minimal 2 karakter.';
  }

  @override
  String verifierApplicationWaitUploadFor(String label) {
    return 'Tunggu screenshot $label selesai diunggah.';
  }

  @override
  String verifierApplicationUploadFailedFor(String label) {
    return 'Screenshot $label gagal diunggah. Coba lagi.';
  }

  @override
  String verifierApplicationUploadRequiredFor(String label) {
    return 'Unggah screenshot profil $label.';
  }

  @override
  String get verifierApplicationFullNameLabel => 'Nama lengkap';

  @override
  String get verifierApplicationFullNameHint => 'Nama sesuai identitas';

  @override
  String get verifierApplicationFullNameMin =>
      'Nama lengkap minimal 2 karakter.';

  @override
  String get verifierApplicationPhoneLabel => 'Nomor HP';

  @override
  String get verifierApplicationPhoneHint => '81234567890';

  @override
  String get verifierApplicationAddressLabel => 'Alamat';

  @override
  String get verifierApplicationAddressHint =>
      'Alamat lengkap tempat tinggal/domisili';

  @override
  String get verifierApplicationSocialSection => 'Media sosial (minimal 1)';

  @override
  String get verifierApplicationAddSocial => 'Tambah lainnya';

  @override
  String get verifierApplicationSubmit => 'Kirim pengajuan';

  @override
  String get verifierApplicationResubmit => 'Kirim ulang';

  @override
  String get verifierApplicationSubmitting => 'Mengirim...';

  @override
  String get verifierApplicationDialectLabel => 'Dialek yang dikuasai';

  @override
  String get verifierApplicationDialectPick => 'Pilih dialek';

  @override
  String get verifierApplicationDialectUmum => 'Umum';

  @override
  String get verifierApplicationDialectKota => 'Sambas Kota';

  @override
  String get verifierApplicationDialectPesisir => 'Sambas Pesisir';

  @override
  String get verifierApplicationDialectLainnya => 'Lainnya';

  @override
  String get verifierApplicationDialectRequired =>
      'Pilih dialek yang kamu kuasai.';

  @override
  String get verifierApplicationDialectNoteLabel => 'Catatan dialek';

  @override
  String get verifierApplicationDialectNoteHint =>
      'Sebutkan dialek atau wilayahnya';

  @override
  String get verifierApplicationDialectNoteMin =>
      'Catatan dialek minimal 10 karakter.';

  @override
  String get verifierApplicationReasonLabel => 'Alasan';

  @override
  String get verifierApplicationReasonHint =>
      'Bahasa atau dialek mana yang kamu kuasai, dan kenapa kamu mau meninjau kata orang lain?';

  @override
  String get verifierApplicationReasonMin => 'Alasan minimal 10 karakter.';

  @override
  String get verifierApplicationPhotoLabel => 'Foto diri (opsional)';

  @override
  String get verifierApplicationPhotoHint => 'Wajah jelas. Boleh dikosongkan.';

  @override
  String get verifierApplicationPhotoUploading =>
      'Tunggu foto diri selesai diunggah.';

  @override
  String get verifierApplicationPhotoFailed =>
      'Foto diri gagal diunggah. Coba lagi.';

  @override
  String get verifierApplicationPhotoRemove => 'Hapus foto';

  @override
  String get verifierApplicationContributionHint =>
      'Pengajuan butuh minimal 5 pengajuan yang sudah dikirim (disetujui atau ditolak sama saja).';

  @override
  String get verifierApplicationSubmissionsTooLow =>
      'Kamu perlu minimal 5 pengajuan yang sudah dikirim sebelum mengajukan verifikator.';

  @override
  String get verifierApplicationRequirementTitle => 'Syarat mengajukan';

  @override
  String get verifierApplicationRequirementBody =>
      'Minimal 5 pengajuan yang sudah dikirim (usul kata/kontribusi). Disetujui atau ditolak sama saja. Setelah itu isi formulir; admin yang memutuskan.';

  @override
  String get verifierApplicationBenefitTitle => 'Manfaat jadi verifikator';

  @override
  String get verifierApplicationBenefitBody =>
      'Badge verifikator di profil, akses antrean tinjau usulan warga, dan keputusanmu membuat entri tampil sebagai Terverifikasi. Meninjau juga menambah poin Ketelitian di leveling.';

  @override
  String get verifierApplicationPrivacyNote =>
      'Nomor HP, alamat, dan foto diri hanya untuk admin, tidak tampil di profil publik.';

  @override
  String get verifierApplicationPickPlatform => 'Pilih platform';

  @override
  String get verifierApplicationPlatformLabel => 'Platform';

  @override
  String verifierApplicationPlatformNth(int n) {
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return 'Platform $nString';
  }

  @override
  String get verifierApplicationUsernameLabel => 'Nama / username';

  @override
  String get verifierApplicationUsernameHintSite => 'nama situs atau akun';

  @override
  String get verifierApplicationUsernameHintUser => 'nama atau username';

  @override
  String get verifierApplicationScreenshotLabel => 'Screenshot profil';

  @override
  String get verifierApplicationRemoveAccount => 'Hapus akun';

  @override
  String get verifierApplicationCameraGallery => 'Kamera / galeri';

  @override
  String verifierApplicationImageTooLarge(int mb) {
    final intl.NumberFormat mbNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String mbString = mbNumberFormat.format(mb);

    return 'Gambar melebihi $mbString MB';
  }

  @override
  String get verifierApplicationImageProcessFailed => 'Gagal memproses gambar';

  @override
  String get verifierApplicationLoadFailed => 'Gagal memuat pengajuan';

  @override
  String get verifierApplicationSendFailed => 'Gagal mengirim pengajuan';

  @override
  String get verifierApplicationNotFound =>
      'Pengajuan verifikator tidak ditemukan';

  @override
  String get verifierApplicationSuccessResubmit =>
      'Pengajuan dikirim ulang. Menunggu review.';

  @override
  String get verifierApplicationSuccessSubmit =>
      'Pengajuan terkirim. Menunggu review.';

  @override
  String get achievementTitle => 'Pencapaian';

  @override
  String get achievementSeeAll => 'Lihat semua pencapaian';

  @override
  String get achievementSeeMore => 'Lihat lainnya';

  @override
  String get profileAchievementBadgesSection => 'Lencana';

  @override
  String get profileCoverLevelLabel => 'Level';

  @override
  String profileCoverStreakSemantics(int days) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String daysString = daysNumberFormat.format(days);

    return 'Streak $daysString hari';
  }

  @override
  String achievementRepeatCount(int count) {
    return '×$count';
  }

  @override
  String get achievementBorderUpdated => 'Bingkai profil diperbarui';

  @override
  String get achievementBorderPickerSubtitle =>
      'Pilih bingkai yang sudah kamu miliki';

  @override
  String get achievementBorderEmpty =>
      'Kamu belum punya bingkai. Ikuti program berikutnya untuk mendapatkannya.';

  @override
  String get achievementBorderLoadFailed => 'Gagal memuat bingkai';

  @override
  String get achievementLoadFailed => 'Gagal memuat pencapaian';

  @override
  String get achievementBorderSaveFailed => 'Gagal menyimpan bingkai profil';

  @override
  String get achievementEmpty => 'Belum ada pencapaian';

  @override
  String get achievementLocked => 'Belum dibuka';

  @override
  String achievementProgress(int current, int target) {
    final intl.NumberFormat currentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String currentString = currentNumberFormat.format(current);
    final intl.NumberFormat targetNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String targetString = targetNumberFormat.format(target);

    return '$currentString/$targetString';
  }

  @override
  String get achievementOwned => 'Sudah kamu miliki';

  @override
  String achievementDetailOwned(String description) {
    return '$description\n\nSudah kamu miliki';
  }

  @override
  String achievementDetailLocked(String description) {
    return '$description\n\nBelum dibuka';
  }

  @override
  String achievementDetailLockedProgress(
    String description,
    int current,
    int target,
  ) {
    final intl.NumberFormat currentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String currentString = currentNumberFormat.format(current);
    final intl.NumberFormat targetNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String targetString = targetNumberFormat.format(target);

    return '$description\n\nProgres: $currentString/$targetString';
  }

  @override
  String get achievementOpenBadges => 'Lencana terbuka';

  @override
  String get achievementCatalogSection => 'Semua pencapaian';

  @override
  String get achievementOwnedSection => 'Dimiliki';

  @override
  String get achievementLockedSection => 'Belum dibuka';

  @override
  String achievementUnlockSummary(int unlocked, int total) {
    return '$unlocked dari $total dibuka';
  }

  @override
  String get achievementShareCta => 'Bagikan kartu';

  @override
  String get achievementShareSheetTitle => 'Kartu pencapaian';

  @override
  String get achievementShareAction => 'Bagikan';

  @override
  String achievementShareCaption(String title) {
    return 'Aku baru membuka pencapaian \"$title\" di SambasKu.';
  }

  @override
  String get achievementCategoryKohort => 'Kohort';

  @override
  String get achievementCategoryKontribusi => 'Kontribusi';

  @override
  String get achievementCategoryKomunitas => 'Komunitas';

  @override
  String get achievementCategoryKualitas => 'Kualitas';

  @override
  String get achievementCategoryMomen => 'Momen';

  @override
  String get achievementCatalogEmpty => 'Belum ada pencapaian tersedia.';

  @override
  String get commentSendFailed => 'Gagal mengirim komentar';

  @override
  String get commentDeleteFailed => 'Gagal menghapus komentar';

  @override
  String get commentVoiceFailed => 'Gagal mengirim rekaman suara';

  @override
  String get commentRateLimited =>
      'Terlalu banyak komentar. Coba lagi dalam beberapa saat.';

  @override
  String get voteToggleFailed => 'Gagal mengubah vote';

  @override
  String get voteCountLoadFailed => 'Gagal memuat jumlah vote';

  @override
  String get voteMineLoadFailed => 'Gagal memuat vote kamu';

  @override
  String get voteRateLimited =>
      'Terlalu banyak vote. Coba lagi dalam beberapa saat.';

  @override
  String get voteGenericError =>
      'Terjadi kesalahan saat memuat vote, coba lagi';

  @override
  String get voteFixAction => 'Perbaiki';

  @override
  String get voteWordTypeLabel => 'jenis kata';

  @override
  String get linkedAccountsLoadFailed => 'Gagal memuat status akun';

  @override
  String get linkedAccountsLinkFailed => 'Gagal menambahkan ke akun terhubung';

  @override
  String get linkedAccountsUnlinkFailed => 'Gagal melepas dari akun terhubung';

  @override
  String get linkedAccountsUnlinkSuccess =>
      'Berhasil dilepas dari akun terhubung.';

  @override
  String get userProfileMentionFailed => 'Gagal memuat saran mention';

  @override
  String get userProfileGenericError =>
      'Terjadi kesalahan saat memuat profil, coba lagi';

  @override
  String get searchMissPopularLoadFailed =>
      'Gagal memuat daftar pencarian populer';

  @override
  String searchMissSkeletonLemma(int n) {
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return 'kata dicari contoh $nString';
  }

  @override
  String get searchMissSkeletonMeta => 'Sambas → Indonesia · 12× dicari';

  @override
  String get dictCategoryLoadFailed => 'Gagal memuat kategori';

  @override
  String get dictWordOfDayLoadFailed => 'Gagal memuat kata hari ini';

  @override
  String get dictAudioUploadFailed => 'Gagal mengunggah audio';

  @override
  String get dictAudioUploadFailedRetry =>
      'Gagal mengunggah audio. Coba lagi dalam beberapa saat.';

  @override
  String get editProfileSaveFailed => 'Gagal menyimpan profil';

  @override
  String get editProfileSaveSuccess => 'Profil berhasil disimpan.';

  @override
  String get pantunListSubtitle => 'Berbalas pantun bersama warga sambas';

  @override
  String get pantunHeroSemantics =>
      'Ilustrasi warga berbalas pantun di tepi sungai';

  @override
  String get pantunComingSoon => 'Segera';

  @override
  String get pantunRateLimited =>
      'Terlalu banyak permintaan. Coba lagi sebentar.';

  @override
  String get pantunServerError =>
      'Server sedang gangguan. Coba lagi sebentar ya.';

  @override
  String get reportBugUploadCredsIncomplete =>
      'Kredensial upload tidak lengkap';

  @override
  String get reportBugResponseIncomplete => 'Response laporan tidak lengkap';

  @override
  String get paletteNeutral => 'Netral';

  @override
  String get paletteZinc => 'Zinc';

  @override
  String get paletteSlate => 'Slate';

  @override
  String get paletteBlue => 'Biru';

  @override
  String get paletteGreen => 'Hijau';

  @override
  String get paletteOrange => 'Oranye';

  @override
  String get paletteRed => 'Merah';

  @override
  String get paletteRose => 'Rose';

  @override
  String get paletteViolet => 'Violet';

  @override
  String get imageSheetCamera => 'Kamera';

  @override
  String get imageSheetGallery => 'Galeri';

  @override
  String get imageSheetFile => 'File';

  @override
  String get permissionDeniedTitle => 'Izin Ditolak';

  @override
  String get permissionGalleryDeniedBody =>
      'Biar fitur ini jalan, izinkan akses ke galeri atau kamera dari pengaturan aplikasi.';

  @override
  String get wordTypeKata => 'Kata';

  @override
  String get wordTypeIdiom => 'Idiom';

  @override
  String get wordTypePeribahasa => 'Peribahasa';

  @override
  String get wordTypeUngkapan => 'Ungkapan';

  @override
  String get wordImagePendingReview => 'Menunggu tinjauan';

  @override
  String get wordImageCensoredHint =>
      'Gambar disensor. Ketuk untuk menampilkan.';

  @override
  String get wordImageNotYet => 'Jangan dulu';

  @override
  String get wordImageShow => 'Tampilkan';

  @override
  String get recordMicPermissionTitle =>
      'Izin mikrofon diperlukan untuk merekam';

  @override
  String get recordDone => 'Selesai rekam';

  @override
  String get recordRetry => 'Ulangi';

  @override
  String get recordSheetUseRecording => 'Pakai rekaman';

  @override
  String get threadRecordVoice => 'Rekam suara';

  @override
  String get threadAddPhoto => 'Lampirkan foto ke komentar';

  @override
  String get threadSend => 'Kirim';

  @override
  String get threadReply => 'Balas';

  @override
  String threadReplyingTo(String username) {
    return 'Membalas @$username';
  }

  @override
  String get threadReplyDismiss => 'Batal balas';

  @override
  String get cropAspectFree => 'Bebas';

  @override
  String get cropSkip => 'Lewati';

  @override
  String get profileStatWords => 'usul kata';

  @override
  String get profileStatCorrections => 'perbaikan';

  @override
  String get infoSheetTitle => 'Informasi';

  @override
  String get infoSheetUnderstood => 'Mengerti';

  @override
  String get phoneCountrySearchHint => 'Cari nama atau kode';

  @override
  String publicAccountViewProfile(String label) {
    return 'Lihat profil $label';
  }

  @override
  String get imageCreditBy => 'Foto oleh ';

  @override
  String get presenceOnline => 'Sedang online';

  @override
  String profilePhotoSemantics(String name) {
    return 'Foto profil $name';
  }

  @override
  String get pendingCheckTitle => 'Menunggu pengecekan';

  @override
  String get adminAnalyticsSkeletonKata => 'kata';

  @override
  String get achievementBorderNone => 'Tanpa bingkai';

  @override
  String get achievementBorderNoneSubtitle => 'Tampilkan foto profil polos';

  @override
  String get paletteYellow => 'Kuning';

  @override
  String get wordTypeKataDetail => 'Satu lema. Bukan frasa.';

  @override
  String get wordTypeIdiomDetail =>
      'Frasa yang artinya tidak sama dengan arti tiap katanya. Contoh: tangan besi.';

  @override
  String get wordTypePeribahasaDetail =>
      'Kalimat kiasan atau nasihat yang sudah lazim.';

  @override
  String get wordTypeUngkapanDetail =>
      'Kelompok kata yang sudah lazim dipakai bersama.';

  @override
  String get dictActivitySkeletonSubtitle => 'lading';

  @override
  String get pendingCheckWordBody =>
      'Kata ini belum diperiksa tim Sambasku. Makna atau terjemahannya bisa saja kurang tepat.';

  @override
  String get pendingCheckAudioBody =>
      'Audio ini belum diperiksa tim Sambasku. Pelafalannya bisa saja kurang tepat.';

  @override
  String get cropPhotoTitle => 'Potong foto';

  @override
  String get cropPhotoPanHint => 'Geser foto untuk mengatur posisi di bingkai.';

  @override
  String get cropPhotoFreeHint => 'Geser atau ubah ukuran kotak potongan.';

  @override
  String get commonSaving => 'Menyimpan...';

  @override
  String get imageSheetExplorer => 'Explorer';

  @override
  String get imageSheetReset => 'Reset';

  @override
  String get imageSheetCameraOpenFailed => 'Gagal membuka kamera';

  @override
  String get imageSheetGalleryPickFailed => 'Gagal memilih dari galeri';

  @override
  String get imageSheetGalleryMultiFallback =>
      'Pilih banyak gagal - coba satu foto dulu ya';

  @override
  String get imageSheetFilePickFailed => 'Gagal memilih file';

  @override
  String get permissionMicRequiredTitle => 'Izin mikrofon diperlukan';

  @override
  String get permissionMicRequiredBody =>
      'Akses mikrofon dimatikan untuk SambasKu. Aktifkan di Pengaturan perangkat agar bisa merekam pelafalan kata.';

  @override
  String get notificationOpenLinkFailed => 'Tidak bisa membuka tautan';

  @override
  String get verifiedBadgeSemantics => 'Verifikator, ketuk untuk info';

  @override
  String get verifiedBadgeTitle => 'Verifikator';

  @override
  String get sponsorBadgeSemantics => 'Sponsor, ketuk untuk info';

  @override
  String get sponsorBadgeTitle => 'Sponsor';

  @override
  String get sponsorBadgeBody =>
      'Lencana handshake menandai akun sponsor yang mendukung SambasKu.';

  @override
  String get sponsorBadgeTitlePerak => 'Sponsor Perak';

  @override
  String get sponsorBadgeBodyPerak =>
      'Lencana Perak menandai sponsor tingkat Perak yang mendukung SambasKu.';

  @override
  String get sponsorBadgeTitleEmas => 'Sponsor Emas';

  @override
  String get sponsorBadgeBodyEmas =>
      'Lencana Emas menandai sponsor tingkat Emas yang mendukung SambasKu.';

  @override
  String get sponsorBadgeTitleIntan => 'Sponsor Intan';

  @override
  String get sponsorBadgeBodyIntan =>
      'Lencana Intan menandai sponsor tingkat Intan yang mendukung SambasKu.';

  @override
  String get sponsorBadgeTitleMustika => 'Sponsor Mustika';

  @override
  String get sponsorBadgeBodyMustika =>
      'Lencana Mustika menandai sponsor tingkat Mustika yang mendukung SambasKu.';

  @override
  String get profileRoleBadgeTitle => 'Lencana di nama';

  @override
  String get profileRoleBadgeOptionSponsor => 'Sponsor';

  @override
  String get profileRoleBadgeOptionSponsorHint =>
      'Ikon handshake berwarna tier sponsor';

  @override
  String get profileRoleBadgeOptionVerifier => 'Verifikator';

  @override
  String get profileRoleBadgeOptionVerifierHint =>
      'Ikon centang biru verifikator';

  @override
  String get recordStart => 'Mulai rekam';

  @override
  String attachmentMaxImages(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Maksimal $countString gambar';
  }

  @override
  String get attachmentLoginRequired =>
      'Masuk untuk lampirkan dari kamera atau galeri';

  @override
  String attachmentImageTooLarge(int mb) {
    final intl.NumberFormat mbNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String mbString = mbNumberFormat.format(mb);

    return 'Gambar melebihi $mbString MB';
  }

  @override
  String get attachmentProcessFailed => 'Gagal memproses gambar';

  @override
  String get devToolOtherUi => 'Tool UI lainnya';

  @override
  String get levelingTitlePeninjau => 'Peninjau';

  @override
  String get levelingTitlePencatat => 'Pencatat';

  @override
  String get levelingTitlePenyumbang => 'Penyumbang';

  @override
  String get levelingTitlePengumpul => 'Pengumpul';

  @override
  String get levelingTitlePenggiat => 'Penggiat';

  @override
  String get levelingTitlePenjagaJejak => 'Penjaga Jejak';

  @override
  String get levelingTitlePenghubung => 'Penghubung';

  @override
  String get levelingTitlePewaris => 'Pewaris';

  @override
  String get levelingTitlePenjagaWarisan => 'Penjaga Warisan';

  @override
  String get levelingTitleSesepuh => 'Sesepuh';

  @override
  String get levelingTitleTetua => 'Tetua';

  @override
  String get levelingTitlePengayom => 'Pengayom';

  @override
  String get levelingTitlePelestari => 'Pelestari';

  @override
  String get levelingTitleEmpu => 'Empu';

  @override
  String get levelingTitleLegenda => 'Legenda';

  @override
  String levelingChipLabel(int level, String title) {
    final intl.NumberFormat levelNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String levelString = levelNumberFormat.format(level);

    return 'Level $levelString - $title';
  }

  @override
  String get levelingCircleCaption => 'Lv';

  @override
  String levelingLevelShort(int level) {
    final intl.NumberFormat levelNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String levelString = levelNumberFormat.format(level);

    return 'Lv $levelString';
  }

  @override
  String levelingProgress(int points, int next) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);
    final intl.NumberFormat nextNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nextString = nextNumberFormat.format(next);

    return '$pointsString / $nextString';
  }

  @override
  String get levelingMaxReached => 'Level tertinggi sudah tercapai';

  @override
  String levelingSheetTitle(int level, String title) {
    final intl.NumberFormat levelNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String levelString = levelNumberFormat.format(level);

    return 'Level $levelString - $title';
  }

  @override
  String get levelingSheetHint =>
      'Poin dihitung dari karya yang sudah disetujui. Kalau karya dicabut, poin bisa turun.';

  @override
  String levelingStreakDays(int days) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String daysString = daysNumberFormat.format(days);

    return 'Streak $daysString hari';
  }

  @override
  String levelingStreakBadge(int days) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String daysString = daysNumberFormat.format(days);

    return 'streak $daysString';
  }

  @override
  String get levelingStreakWindowHint =>
      'Streak dihitung dari aktivitas 90 hari terakhir (WIB), dengan 1 hari grace.';

  @override
  String get settingsGroupNotifications => 'Notifikasi';

  @override
  String get settingsNotifyStreak => 'Pengingat streak';

  @override
  String get settingsNotifyStreakHint =>
      'Ingatkan kalau kamu lama tidak aktif.';

  @override
  String get settingsNotifyLevelUp => 'Naik level';

  @override
  String get settingsNotifyLevelUpHint => 'Kabari saat level kamu naik.';

  @override
  String get settingsNotifySaved => 'Preferensi notifikasi disimpan';

  @override
  String get discussionEditTitle => 'Sunting diskusi';

  @override
  String get discussionEditSave => 'Kirim tinjauan';

  @override
  String get discussionEditEmpty => 'Deskripsi tidak boleh kosong';

  @override
  String get discussionEditFailed => 'Gagal menyunting diskusi';

  @override
  String get discussionEditIncomplete => 'Data diskusi tidak lengkap';

  @override
  String get discussionEditQueued =>
      'Suntingan dikirim - menunggu tinjauan lagi';

  @override
  String get discussionEditPublished =>
      'Suntingan tersimpan - diskusi tetap tayang';

  @override
  String get discussionEditHistoryTitle => 'Riwayat sunting diskusi';

  @override
  String get discussionEditHistoryFailed =>
      'Gagal memuat riwayat sunting diskusi';

  @override
  String get discussionEditHistoryIncomplete => 'Riwayat sunting tidak lengkap';

  @override
  String get discussionWithdrawTitle => 'Batalkan penayangan?';

  @override
  String get discussionWithdrawBody =>
      'Diskusi hilang dari feed publik. Balasan tetap tersimpan di riwayatmu.';

  @override
  String get discussionWithdrawConfirm => 'Batalkan penayangan';

  @override
  String get discussionWithdrawFailed => 'Gagal membatalkan penayangan';

  @override
  String get discussionWithdrawn => 'Penayangan dibatalkan';

  @override
  String get discussionStatusWithdrawn => 'Dibatalkan';

  @override
  String get jinyeCreateTitle => 'Jiku';

  @override
  String get jinyeCreateDockPhotoSemantics => 'Tambah foto';

  @override
  String get jinyeCreatePhotoStripRemove => 'Hapus foto';

  @override
  String get jinyeCreateDockColorSemantics => 'Ganti warna latar';

  @override
  String get jinyeCreateColorSheetTitle => 'Warna latar';

  @override
  String get jinyeCreateColorSheetSubtitle =>
      'Pilih warna di balik teks. Foto menutupi area atas.';

  @override
  String get jinyeCreateStyleSheetTitle => 'Warna Jiku';

  @override
  String get jinyeCreateStyleSheetSubtitle =>
      'Preset cepat atau pilih warna bebas untuk latar dan teks.';

  @override
  String get jinyeCreateStyleSheetDone => 'Selesai';

  @override
  String get jinyeCreateColorTabCanvas => 'Latar';

  @override
  String get jinyeCreateColorTabText => 'Teks';

  @override
  String get jinyeCreatePhotoCaptionHint => 'Ketuk untuk menulis teks di foto';

  @override
  String jinyeCreateColorSwatchSemantics(int index, int total) {
    return 'Warna $index dari $total';
  }

  @override
  String get jinyeCreateDockAudioSemantics => 'Rekam suara';

  @override
  String get jinyeCreateDockCaptionSemantics => 'Edit caption';

  @override
  String get jinyeComposeAddText => 'Tambah teks';

  @override
  String get jinyeCreateBodyLabel => 'Status kamu';

  @override
  String get jinyeCreateBodyHint =>
      'Tulis sampai 500 karakter, atau rekam suara / tambah foto.';

  @override
  String get jinyeCreateTapPreviewToEdit =>
      'Ketuk pratinjau untuk mengedit teks';

  @override
  String jinyeCreateBodyCharCount(int current, int max) {
    return '$current/$max';
  }

  @override
  String get jinyeCreateSubmit => 'Kirim';

  @override
  String get jinyeCreateSubmitting => 'Mengirim…';

  @override
  String get jinyeCreateSuccess => 'Jimu sudah tayang';

  @override
  String get jinyeCreateFailed => 'Gagal mengirim Jinye';

  @override
  String get jinyeCreateRateLimited =>
      'Kamu sudah membuat Jinye dalam 5 menit terakhir. Coba lagi nanti ya.';

  @override
  String jinyeCreateRateLimitedUntil(String time) {
    return 'Kamu sudah membuat Jinye dalam 5 menit terakhir. Bisa lagi pukul $time.';
  }

  @override
  String get jinyeCreateQuotaTitle => 'Jeda buat Jinye baru';

  @override
  String jinyeCreateQuotaCountdown(String minutes, String seconds) {
    return '$minutes:$seconds';
  }

  @override
  String get jinyeCreateQuotaHint =>
      'Supaya feed tidak banjir, kamu hanya bisa kirim 1 Jinye baru tiap 5 menit. Quote dengan teks sendiri juga ikut aturan ini. Repost polos tidak dihitung. Timer turun sendiri sampai form bisa dipakai lagi.';

  @override
  String get jinyeCreateQuotaReady => 'Sudah bisa buat Jinye lagi';

  @override
  String jinyeCreateQuotaSemantics(String clock) {
    return 'Bisa buat Jinye lagi dalam $clock';
  }

  @override
  String get jinyeLoginFirst => 'Masuk dulu untuk membuat Jinye';

  @override
  String get jinyeResponseIncomplete => 'Data Jinye tidak lengkap';

  @override
  String get jinyeDetailTitle => 'Jinye';

  @override
  String get jinyeAskAnsweredOnePending =>
      'Kamu sudah menjawab, dan sudah masuk antrian voting warga';

  @override
  String get jinyeAskAnsweredOneVerified =>
      'Kamu sudah menjawab, dan sudah masuk antrian voting warga';

  @override
  String get jinyeAskAnsweredOneRejected =>
      'Kamu sudah menjawab, dan sudah masuk antrian voting warga';

  @override
  String jinyeAskAnsweredAllPending(int count) {
    return 'Kamu sudah menjawab $count kali. Semuanya menunggu pengecekan.';
  }

  @override
  String jinyeAskAnsweredAllVerified(int count) {
    return 'Kamu sudah menjawab $count kali. Semuanya sudah terverifikasi.';
  }

  @override
  String jinyeAskAnsweredAllRejected(int count) {
    return 'Kamu sudah menjawab $count kali. Semuanya tidak dipakai.';
  }

  @override
  String jinyeAskAnsweredMany(int count, String detail) {
    return 'Kamu sudah menjawab $count kali. $detail.';
  }

  @override
  String jinyeAskAnsweredVerifiedPart(int count) {
    return '$count terverifikasi';
  }

  @override
  String jinyeAskAnsweredPendingPart(int count) {
    return '$count menunggu pengecekan';
  }

  @override
  String get jinyeAskMode => 'Tanya arti';

  @override
  String get jinyeAskModeHint => 'Tulis kosakata sambas';

  @override
  String get jinyeAskModeActiveHint => 'Ini akan aktif pada mode bertanya.';

  @override
  String get jinyeAskQuestion => 'Apa artinya?';

  @override
  String get jinyeAskPrompt => 'Nak betanyak, ape ratinye';

  @override
  String get jinyeAskPromptAnon => 'Nak betanyak, ape ratinye';

  @override
  String get jinyeAskPreviewMissing => 'Belum ada di kamus.';

  @override
  String get jinyeAskPreviewFound => 'Sudah ada di kamus.';

  @override
  String get jinyeAskAnswerCta => 'Jawab arti (Bahasa Indonesia)';

  @override
  String get jinyeAskCommentCta => 'Komentar';

  @override
  String jinyeAskSendIntentTitle(String lemma) {
    return 'Ini makna \"$lemma\", atau komentar biasa?';
  }

  @override
  String get jinyeAskSendIntentMeaning => 'Ini maknanya';

  @override
  String get jinyeAskSendIntentComment => 'Komentar biasa';

  @override
  String get jinyeAskAnswerHint => 'Tulis artinya dalam Bahasa Indonesia';

  @override
  String get jinyeAskAnswerPending => 'Menunggu pengecekan';

  @override
  String get jinyeAskAnswerVerified => 'Sudah terverifikasi';

  @override
  String get jinyeAskAnswerRejected => 'Tidak dipakai';

  @override
  String jinyeAskAnsweredRejectedPart(int count) {
    return '$count tidak dipakai';
  }

  @override
  String get jinyeCircleHeading => 'Jinye biak';

  @override
  String get jinyeCircleAddBadgeSemantics => 'Buat Jinye';

  @override
  String get jinyeCircleViewJinye => 'Lihat Jinye';

  @override
  String get jinyeCircleCreateNew => 'Baru';

  @override
  String get jinyeCircleComment => 'Komentar';

  @override
  String get jinyeCircleCommentHint => 'Tulis komentar…';

  @override
  String get jinyeCircleViewersTitle => 'Yang melihat';

  @override
  String get jinyeCircleViewersEmpty => 'Belum ada yang melihat';

  @override
  String get jinyeReactionLoginFirst => 'Masuk dulu untuk bereaksi';

  @override
  String get jinyeReactionLongPressHint =>
      'Tahan untuk bereaksi pada Jinye ini';

  @override
  String get jinyeReactionRowHint =>
      'Tahan ❤️ atau isi Jinye untuk pilih emoji lain';

  @override
  String get jinyeReactionLoveSemantics =>
      'Bereaksi cinta, tahan untuk emoji lain';

  @override
  String get jinyeReactionReactorsTitle => 'Yang bereaksi';

  @override
  String get jinyeReactionReactorsEmpty => 'Belum ada reaksi';

  @override
  String get jinyeReactionFailed => 'Reaksi belum tersimpan, coba lagi';

  @override
  String jinyeViewerCountSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orang melihat',
      zero: 'Belum ada yang melihat',
    );
    return '$_temp0';
  }

  @override
  String get jinyeCircleLastReleaseToClose => 'Lepas untuk keluar';

  @override
  String get jinyeDetailLoadFailed => 'Gagal memuat Jinye';

  @override
  String get jinyeProfilePreviewSemantics => 'Jinye, ketuk untuk baca lengkap';

  @override
  String get jinyePreviewVoiceOnly => 'Rekaman suara';

  @override
  String get jinyePreviewPhotoOnly => 'Foto';

  @override
  String get jinyePreviewEmpty => 'Jinye';

  @override
  String get jinyeProfileJikuLabel => 'Jiku';

  @override
  String get jinyeProfileJikuActionsSemantics => 'Jiku, ketuk untuk opsi';

  @override
  String get jinyeSheetViewJiku => 'Lihat jiku';

  @override
  String get jinyeSheetEditJiku => 'Edit jiku';

  @override
  String get jinyeSheetReply => 'Balas';

  @override
  String get jinyeSheetViewDiscussion => 'Lihat diskusi';

  @override
  String get jinyeSheetCreateNew => 'Jiku baru';

  @override
  String get jinyeSheetClear => 'Kosongkan jiku';

  @override
  String get jinyeSheetClearConfirmTitle => 'Kosongkan jiku?';

  @override
  String get jinyeSheetClearConfirmBody =>
      'Jiku di profil kamu hilang. Jinye tetap tersimpan di arsip.';

  @override
  String get jinyeSheetClearConfirmAction => 'Kosongkan';

  @override
  String get jinyeClearedSuccess => 'Jiku dikosongkan';

  @override
  String get jinyeDiscussionEmpty =>
      'Belum ada balasan. Komen dan reply menyusul di pembaruan berikutnya.';

  @override
  String get jinyeComposeEntryTooltip => 'Buat Jinye';

  @override
  String get jinyeCreateAudioLabel => 'Rekaman suara (opsional)';

  @override
  String get jinyeCreateRecordCta => 'Rekam suara';

  @override
  String get jinyeCreateRerecord => 'Rekam ulang';

  @override
  String jinyeCreateAudioReady(int seconds) {
    return 'Rekaman siap · $seconds dtk';
  }

  @override
  String get jinyeCreatePhotoLabel => 'Foto (opsional, maks 4)';

  @override
  String get jinyeCreatePhotoLoginHint => 'Masuk dulu untuk menambah foto';

  @override
  String get jinyeRecordSheetTitle => 'Rekam Jinye';

  @override
  String get jinyeRecordSheetSubtitle =>
      'Maksimal 60 detik. Caption teks bisa ditambahkan di form.';

  @override
  String get jinyeRecordSheetUse => 'Pakai rekaman';

  @override
  String get jinyeWaitUpload => 'Tunggu foto selesai diunggah dulu ya';

  @override
  String get jinyeComposeNeedContent =>
      'Isi teks, rekam suara, atau tambah foto dulu ya';

  @override
  String get jinyeAllImagesFailed => 'Semua foto gagal diunggah';

  @override
  String get jinyeAllImagesFailedBody =>
      'Kirim tanpa foto, atau coba unggah ulang.';

  @override
  String get jinyeSendWithoutImages => 'Kirim tanpa foto';

  @override
  String get jinyeStorageUnavailable =>
      'Penyimpanan foto sedang tidak tersedia';

  @override
  String get jinyeImageUploadFailed => 'Gagal mengunggah foto';

  @override
  String get jinyeSentAudioFailed =>
      'Jinye terkirim, tapi rekaman suara gagal dilampirkan';

  @override
  String get jinyePhotosPendingReview =>
      'Foto masih dicek sebelum tayang publik';

  @override
  String get jinyeCommentsTitle => 'Diskusi';

  @override
  String get jinyeCommentsLoadFailed => 'Gagal memuat balasan';

  @override
  String get jinyeCommentHint =>
      'Tulis balasan… Tap kata setelah kirim untuk taut lemma.';

  @override
  String get jinyeCommentSend => 'Kirim';

  @override
  String get jinyeCommentSending => 'Mengirim…';

  @override
  String get jinyeCommentSent => 'Balasan terkirim';

  @override
  String get jinyeCommentFailed => 'Gagal mengirim balasan';

  @override
  String jinyeReplyingTo(String name) {
    return 'Membalas $name';
  }

  @override
  String get reportJinyeAction => 'Laporkan';

  @override
  String get reportJinyeTitle => 'Laporkan Jinye';

  @override
  String get reportJinyeSubtitle =>
      'Laporanmu ditinjau tim Sambasku. Jinye tetap tayang sampai diputuskan.';

  @override
  String get reportJinyeInappropriate => 'Tidak pantas';

  @override
  String get reportJinyeSexual => 'Konten seksual';

  @override
  String get reportJinyeHarassment => 'Pelecehan atau perundungan';

  @override
  String get reportJinyeHateSpeech => 'Ujaran kebencian';

  @override
  String get reportJinyeSpam => 'Spam';

  @override
  String get reportJinyeOther => 'Lainnya';

  @override
  String get reportJinyeSent => 'Terima kasih, laporanmu sudah kami terima';

  @override
  String get reportJinyeLoginFirst => 'Masuk dulu ya untuk melaporkan Jinye';

  @override
  String get jinyeReportFailed => 'Gagal mengirim laporan';

  @override
  String get jinyeArchivedTitle => 'Arsip Jinye';

  @override
  String get jinyeArchivedEmpty => 'Belum ada Jinye di arsip';

  @override
  String get jinyeArchivedLoadFailed => 'Gagal memuat arsip Jinye';

  @override
  String get jinyePinAction => 'Sematkan di profil';

  @override
  String get jinyeUnpinAction => 'Lepas dari profil';

  @override
  String get jinyeArchiveAction => 'Arsipkan';

  @override
  String get jinyeUnarchiveAction => 'Pulihkan';

  @override
  String get jinyePinSuccess => 'Jinye disematkan di profil';

  @override
  String get jinyeUnpinSuccess => 'Pin Jinye dilepas';

  @override
  String get jinyeArchiveSuccess => 'Jinye diarsipkan';

  @override
  String get jinyeUnarchiveSuccess => 'Jinye dipulihkan';

  @override
  String get jinyeUnarchiveFailed => 'Gagal memulihkan Jinye';

  @override
  String get jinyeOwnerActionFailed => 'Gagal mengubah Jinye';

  @override
  String get jinyeLemmaLinkAction => 'Tautkan lemma';

  @override
  String get jinyeLemmaSelectSpanTitle => 'Pilih teks';

  @override
  String get jinyeLemmaSelectSpanHint =>
      'Ketuk kata. Ketuk lagi di kata lain untuk rentang.';

  @override
  String get jinyeLemmaSelectSpanEmpty => 'Tidak ada teks yang bisa ditautkan';

  @override
  String get jinyeLemmaSelectSpanContinue => 'Pilih lemma';

  @override
  String get jinyeLemmaPickWordTitle => 'Pilih lemma';

  @override
  String get jinyeLemmaPickWordIntro =>
      'Ketik kata Sambas yang sudah terverifikasi - hasil muncul otomatis.';

  @override
  String get jinyeLemmaPickWordHint => 'Cari kata Sambas…';

  @override
  String get jinyeLemmaPickWordEmptyHint => 'Ketik lemma untuk mencari';

  @override
  String get jinyeLemmaPickWordNoResult =>
      'Tidak ada kata terverifikasi yang cocok';

  @override
  String jinyeLemmaPickWordCount(int count) {
    return '$count hasil';
  }

  @override
  String get jinyeLemmaLinkSuccess => 'Lemma ditautkan';

  @override
  String get jinyeLemmaLinkFailed => 'Gagal menautkan lemma';

  @override
  String get jinyeLemmaOpenWord => 'Buka arti';

  @override
  String get jinyeLemmaProposeCorrection => 'Usulkan koreksi';

  @override
  String get jinyeLemmaDeleteLink => 'Hapus tautan';

  @override
  String get jinyeLemmaApproveCorrection => 'Setujui koreksi';

  @override
  String get jinyeLemmaRejectCorrection => 'Tolak koreksi';

  @override
  String get jinyeLemmaPendingCorrection => 'Koreksi menunggu tinjauan';

  @override
  String get jinyeLemmaCorrectionSuccess => 'Usulan koreksi terkirim';

  @override
  String get jinyeLemmaCorrectionFailed => 'Gagal mengusulkan koreksi';

  @override
  String get jinyeLemmaResolveSuccess => 'Koreksi diproses';

  @override
  String get jinyeLemmaResolveFailed => 'Gagal memproses koreksi';

  @override
  String get jinyeLemmaDeleteSuccess => 'Tautan lemma dihapus';

  @override
  String get jinyeLemmaDeleteFailed => 'Gagal menghapus tautan';

  @override
  String get jinyeWordMeaningLookupLabel => 'Arti (Sambas → Indonesia)';

  @override
  String get jinyeWordMeaningEmpty => 'Belum ada di kamus';

  @override
  String get jinyeWordMeaningLoadFailed => 'Gagal memuat makna';

  @override
  String get jinyeWordMeaningLinkAction => 'Hubungkan ke lemma';

  @override
  String get jinyeWordMeaningOpenLemma => 'Buka lemma';

  @override
  String get jinyeWordMeaningLoginFirst =>
      'Masuk dulu untuk mengusulkan atau menghubungkan lemma';

  @override
  String get jinyePromoteExampleAction => 'Jadikan contoh lemma';

  @override
  String get jinyePromoteWithAudio => 'Sertakan rekaman suara';

  @override
  String get jinyePromoteTextOnly => 'Teks saja';

  @override
  String get jinyePromoteSuccess => 'Usulan contoh terkirim';

  @override
  String get jinyePromoteFailed => 'Gagal mengajukan jadi contoh';

  @override
  String get jinyePromoteImageAction => 'Jadikan foto lemma';

  @override
  String get jinyePromoteImagePickTitle => 'Pilih foto';

  @override
  String get jinyePromoteImagePickConfirm => 'Lanjut pilih lemma';

  @override
  String get jinyePromoteImagePending =>
      'Foto terkirim, menunggu dicek verifikator ya';

  @override
  String get jinyePromoteImageDone => 'Foto sudah jadi foto lemma';

  @override
  String get jinyePromoteImageFailed => 'Gagal mengajukan jadi foto lemma';

  @override
  String get jinyePromoteImageSourceLabel => 'Foto dari Jinye';

  @override
  String get jinyeTranslateAction => 'Usul terjemahan';

  @override
  String get jinyeTranslateTitle => 'Terjemahan Indonesia';

  @override
  String get jinyeTranslateHint => 'Tulis arti dalam bahasa Indonesia…';

  @override
  String get jinyeTranslateSubmit => 'Kirim usulan';

  @override
  String get jinyeTranslateSuccess => 'Usulan terjemahan terkirim';

  @override
  String get jinyeTranslateFailed => 'Gagal mengusulkan terjemahan';

  @override
  String get jinyeTranslateReviewAction => 'Tinjau usulan terjemahan';

  @override
  String get jinyeTranslateReviewTitle => 'Usulan terjemahan';

  @override
  String get jinyeTranslateReviewEmpty => 'Belum ada usulan di filter ini';

  @override
  String get jinyeTranslateReviewLoadFailed => 'Gagal memuat usulan terjemahan';

  @override
  String jinyeTranslateReviewSourceId(String id) {
    return 'Jinye $id';
  }

  @override
  String get jinyeTranslateReviewSourceLabel => 'Teks sumber';

  @override
  String get jinyeTranslateReviewBodyLabel => 'Terjemahan';

  @override
  String get jinyeTranslatePendingSection => 'Menunggu tinjauan';

  @override
  String get jinyeTranslateApproveAction => 'Terima';

  @override
  String get jinyeTranslateRejectAction => 'Tolak';

  @override
  String get jinyeTranslateResolveApproved => 'Terjemahan diterima';

  @override
  String get jinyeTranslateResolveRejected => 'Terjemahan ditolak';

  @override
  String get jinyeTranslateResolveFailed => 'Gagal memproses terjemahan';

  @override
  String get jinyeTranslateStatusPending => 'Menunggu';

  @override
  String get jinyeTranslateStatusAccepted => 'Diterima';

  @override
  String get jinyeTranslateStatusRejected => 'Ditolak';

  @override
  String get jinyeEditAction => 'Sunting';

  @override
  String get jinyeEditTitle => 'Sunting Jinye';

  @override
  String get jinyeEditSave => 'Simpan';

  @override
  String get jinyeEditSuccess => 'Jinye diperbarui';

  @override
  String get jinyeEditFailed => 'Gagal menyunting Jinye';

  @override
  String get jinyeEditHistoryTitle => 'Riwayat sunting';

  @override
  String get jinyeEditHistoryFailed => 'Gagal memuat riwayat sunting';

  @override
  String get jinyeRepostAction => 'Bagikan ulang';

  @override
  String get jinyeUnrepostAction => 'Batalkan bagikan ulang';

  @override
  String get jinyeRepostSuccess => 'Jinye dibagikan ulang';

  @override
  String get jinyeUnrepostSuccess => 'Bagikan ulang dibatalkan';

  @override
  String get jinyeRepostFailed => 'Gagal membagikan ulang';

  @override
  String get jinyeQuoteAction => 'Kutip';

  @override
  String get jinyeQuoteTitle => 'Kutip Jinye';

  @override
  String get jinyeQuoteHint => 'Tulis kutipanmu…';

  @override
  String get jinyeQuoteSubmit => 'Kirim kutipan';

  @override
  String get jinyeQuoteSuccess => 'Kutipan terkirim';

  @override
  String get jinyeQuoteFailed => 'Gagal mengutip Jinye';

  @override
  String get jinyeRepostLabel => 'Membagikan ulang';

  @override
  String get jinyeOpenOriginal => 'Buka Jinye asli';

  @override
  String get jinyeUsedInWordTitle => 'Dipakai di Jinye';

  @override
  String get jinyeCreateChipAudio => 'Suara';

  @override
  String jinyeCreateChipAudioReady(int seconds) {
    return 'Suara · $seconds dtk';
  }

  @override
  String get jinyeCreateChipPhoto => 'Foto';

  @override
  String jinyeCreateChipPhotoCount(int count) {
    return 'Foto · $count';
  }

  @override
  String get eventAllPhotos => 'Lihat semua foto & unggah';

  @override
  String get eventDetailAddressLabel => 'Alamat';

  @override
  String get eventDetailOrganizerLabel => 'Penyelenggara';

  @override
  String get eventGoingActionPlan => 'Berencana hadir';

  @override
  String get eventGoingCancelPlan => 'Batal rencana';

  @override
  String eventGoingCountPlan(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString orang berencana hadir';
  }

  @override
  String get eventGoingActionAttend => 'Hadir';

  @override
  String get eventGoingCancelAttend => 'Batal hadir';

  @override
  String eventGoingCountAttend(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString orang hadir';
  }

  @override
  String get placeVisitAction => 'Pernah singgah';

  @override
  String get placeVisitCancel => 'Batal singgah';

  @override
  String placeVisitCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString orang pernah singgah';
  }

  @override
  String get usahaVisitAction => 'Pernah bertransaksi';

  @override
  String get usahaVisitCancel => 'Batal transaksi';

  @override
  String usahaVisitCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString orang pernah bertransaksi';
  }

  @override
  String get placeCommentsTitle => 'Komentar';

  @override
  String get placeCommentsEmpty => 'Belum ada komentar. Jadi yang pertama ya.';

  @override
  String get placeCommentHint => 'Tulis komentar tentang tempat ini';

  @override
  String get usahaCommentsTitle => 'Komentar';

  @override
  String get usahaCommentsEmpty => 'Belum ada komentar. Jadi yang pertama ya.';

  @override
  String get usahaCommentHint => 'Tulis komentar tentang usaha ini';

  @override
  String get cuisineCommentsTitle => 'Komentar';

  @override
  String get cuisineCommentsEmpty =>
      'Belum ada komentar. Jadi yang pertama ya.';

  @override
  String get cuisineCommentHint => 'Tulis komentar tentang kuliner ini';

  @override
  String get eventCommentsTitle => 'Komentar';

  @override
  String get eventCommentsEmpty => 'Belum ada komentar. Jadi yang pertama ya.';

  @override
  String get eventCommentHint => 'Tulis komentar tentang acara ini';

  @override
  String get karyaCommentsTitle => 'Komentar';

  @override
  String get karyaCommentsEmpty => 'Belum ada komentar. Jadi yang pertama ya.';

  @override
  String get karyaCommentHint => 'Tulis komentar';

  @override
  String get photoCommentsTitle => 'Komentar foto';

  @override
  String get photoCommentsEmpty =>
      'Belum ada komentar di foto ini. Jadi yang pertama ya.';

  @override
  String get photoCommentHint => 'Tulis komentar tentang foto ini';

  @override
  String get photoCommentsOpen => 'Buka komentar foto';

  @override
  String get photoCommentsAction => 'Komentari';

  @override
  String photoCommentsCount(String count) {
    return '$count komentar';
  }

  @override
  String get photoLoveLoginTitle => 'Masuk dulu ya';

  @override
  String get photoLoveLoginBody => 'Masuk dulu untuk menyukai foto ini.';

  @override
  String get photoLoveToggleFailed => 'Gagal memperbarui suka. Coba lagi ya.';

  @override
  String get photoLoveAction => 'Suka';

  @override
  String photoLoveCount(String count) {
    return '$count suka';
  }

  @override
  String photoLoveSemantics(String count, String loved) {
    return 'Suka foto: $count, kamu menyukai: $loved';
  }

  @override
  String eventMorePhotos(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Lihat lainnya ($countString foto)';
  }

  @override
  String get eventPhotoSection => 'Foto';

  @override
  String get eventPhotoUploadFailed => 'Unggah foto gagal. Coba lagi.';

  @override
  String get eventPhotosAddTitle => 'Tambah Foto Acara';

  @override
  String get eventPhotosEmpty => 'Belum ada foto untuk acara ini.';

  @override
  String eventPhotosMaxInfo(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Maksimal $countString foto per kiriman.';
  }

  @override
  String get eventPhotosSubmit => 'Kirim';

  @override
  String get eventPhotosSubmitting => 'Mengirim...';

  @override
  String get eventPhotosTitle => 'Foto Acara';

  @override
  String get eventPhotosUpload => 'Unggah foto';

  @override
  String get layananSearchPlaceholder => 'Cari nama layanan atau kecamatan';

  @override
  String get eventPhotosSuccess => 'Foto acara berhasil ditambahkan.';

  @override
  String get discussionHubTitle => 'Diskusi';

  @override
  String get discussionTabRooms => 'Ruang Diskusi';

  @override
  String get discussionTabChat => 'Chat';

  @override
  String discussionTabChatWithCount(int count) {
    return 'Chat ($count)';
  }

  @override
  String get chatLoadFailed => 'Gagal memuat chat';

  @override
  String get chatRetry => 'Coba lagi';

  @override
  String get chatEmpty => 'Belum ada pesan';

  @override
  String get chatEmptyBody => 'Jadi yang pertama menyapa warga di sini.';

  @override
  String chatComposerCharCount(int current, int max) {
    return '$current/$max';
  }

  @override
  String get chatComposerHint => 'Tulis pesan…';

  @override
  String get chatSend => 'Kirim';

  @override
  String get chatPrivacyWarningTitle => 'Peringatan Privasi';

  @override
  String get chatPrivacyWarningBody =>
      'Ruang chat ini bersifat publik dan tidak dilengkapi enkripsi atau pengamanan khusus. Pastikan kamu tidak mengirimkan informasi pribadi, data sensitif, atau informasi penting lainnya.';

  @override
  String get chatPrivacyWarningDismiss => 'Tutup peringatan privasi';

  @override
  String get chatPrivacyWarningHint =>
      'Chat ini publik. Jangan kirim data pribadi.';

  @override
  String get chatLoginToSend => 'Masuk dulu untuk ikut chat ya.';

  @override
  String get chatTombstone => 'Pesan dihapus';

  @override
  String get chatEdited => 'disunting';

  @override
  String get chatScrollToLatest => 'Ke pesan terakhir';

  @override
  String get chatSearchTitle => 'Cari pesan';

  @override
  String get chatSearchHint => 'Ketik minimal 2 huruf…';

  @override
  String get chatSearchPrompt => 'Cari teks di chat publik. Minimal 2 huruf.';

  @override
  String get chatSearchEmpty => 'Tidak ada pesan yang cocok.';

  @override
  String get chatSearchLoadMore => 'Muat lagi';

  @override
  String get chatSearchAction => 'Cari pesan chat';

  @override
  String get chatSearchJumpFailed =>
      'Pesan itu tidak bisa dibuka sekarang. Coba lagi ya.';

  @override
  String chatNewMessages(int count) {
    return '$count chat baru';
  }

  @override
  String chatReplyBar(String username) {
    return 'Membalas @$username';
  }

  @override
  String get chatReplyCancelSemantics => 'Batalkan balasan';

  @override
  String get chatReplyJumpSemantics => 'Lihat pesan yang dibalas';

  @override
  String get chatReplyTargetMissing =>
      'Pesan itu belum ada di daftar. Gulir ke atas dulu.';

  @override
  String get chatDeleteConfirmTitle => 'Hapus pesan?';

  @override
  String get chatDeleteConfirmBody =>
      'Pesan akan diganti jadi \"Pesan dihapus\".';

  @override
  String get chatDeleteAction => 'Hapus';

  @override
  String get chatDeleteFailed => 'Gagal menghapus pesan';

  @override
  String get chatLongPressEdit => 'Sunting';

  @override
  String get chatLongPressEditHistory => 'Riwayat suntingan';

  @override
  String get chatEditBarTitle => 'Menyunting pesan';

  @override
  String get chatEditCancelSemantics => 'Batalkan sunting';

  @override
  String get chatEditSave => 'Simpan perubahan';

  @override
  String get chatEditSaved => 'Pesan disunting';

  @override
  String get chatEditFailed => 'Gagal menyunting pesan';

  @override
  String get chatEditHistoryTitle => 'Riwayat suntingan';

  @override
  String get chatEditHistoryFailed => 'Gagal memuat riwayat suntingan';

  @override
  String get chatSendFailed => 'Gagal mengirim pesan';

  @override
  String get chatVoiceSendFailed => 'Gagal mengirim voice note';

  @override
  String get chatRecordSheetTitle => 'Rekam voice note';

  @override
  String get chatRecordSheetSubtitle => 'Maksimal 60 detik.';

  @override
  String get chatRecordSheetSubmit => 'Kirim voice note';

  @override
  String get chatStickerSheetTitle => 'Pilih stiker';

  @override
  String get chatStickerSemantics => 'Stiker';

  @override
  String get stickerTabAll => 'Semua';

  @override
  String get stickerSearchHint => 'Cari id stiker';

  @override
  String get stickerSearchEmpty => 'Tidak ada stiker yang cocok';

  @override
  String get chatMicSemantics => 'Rekam suara';

  @override
  String get chatSending => 'Mengirim…';

  @override
  String get chatReplySnippetSticker => '[stiker]';

  @override
  String get chatReplySnippetVoice => '[voice note]';

  @override
  String get chatReplySnippetSystem => '[sistem]';

  @override
  String get chatLongPressReply => 'Balas';

  @override
  String get chatLongPressDelete => 'Hapus';

  @override
  String get chatLongPressCopy => 'Salin';

  @override
  String get chatMessageCopied => 'Pesan disalin';

  @override
  String get chatReactionLoginFirst => 'Masuk dulu untuk bereaksi';

  @override
  String get chatReactionFailed => 'Reaksi belum tersimpan, coba lagi';

  @override
  String get chatConnectionFailed => 'Koneksi terputus. Coba lagi ya.';

  @override
  String get chatServerTimeout => 'Server lambat merespons. Coba lagi ya.';

  @override
  String get settingsGroupExperiments => 'Eksperimen';

  @override
  String get settingsVoiceRoomOptIn => 'Voice room';

  @override
  String get settingsVoiceRoomOptInSubtitle =>
      'Gabung obrolan suara di tab Chat (experimental).';

  @override
  String voiceStripWatching(int count) {
    return '$count orang di voice room';
  }

  @override
  String get chatSwipeReplyHint => 'Geser untuk membalas';

  @override
  String get feedKindChat => 'Chat publik';

  @override
  String get feedCtaChat => 'Buka chat';

  @override
  String get voiceStripTitle => 'Voice room';

  @override
  String get voiceStripOptInHint =>
      'Voice room tersedia. Aktifkan di Pengaturan dulu.';

  @override
  String get voiceStripOpenSettings => 'Pengaturan';

  @override
  String voiceStripInRoom(int count) {
    return '$count di room';
  }

  @override
  String voiceStripHearing(String name) {
    return 'Suara: $name';
  }

  @override
  String get voiceStripMicSending => 'Mic mengirim';

  @override
  String get voiceStripIncomingHint => 'Ada suara masuk';

  @override
  String get voiceJoin => 'Gabung';

  @override
  String get voiceJoining => 'Menghubungkan…';

  @override
  String get voiceLeave => 'Keluar';

  @override
  String get voiceMute => 'Bisukan';

  @override
  String get voiceUnmute => 'Bunyikan';

  @override
  String get voiceJoinFailed => 'Gagal masuk voice room';

  @override
  String get voiceRoomDisabled => 'Voice room sedang dimatikan.';

  @override
  String get voiceUnavailable => 'Voice room belum siap. Coba lagi nanti ya.';

  @override
  String get voiceMicDenied => 'Izin mikrofon dibutuhkan untuk voice room.';

  @override
  String get voiceMuteToggleFailed =>
      'Mic tidak bisa diubah. Coba lagi sebentar ya.';

  @override
  String get voiceMiniBarOpenChat => 'Ketuk untuk buka Chat';

  @override
  String voiceParticipantsTitle(int count) {
    return 'Peserta voice ($count)';
  }

  @override
  String get voiceParticipantsEmpty => 'Belum ada peserta di room.';

  @override
  String voiceParticipantYou(String name) {
    return '$name (kamu)';
  }

  @override
  String get voiceParticipantSpeaking => 'Sedang bicara';

  @override
  String get voiceParticipantMuted => 'Mikrofon dimatikan';

  @override
  String get voiceParticipantListening => 'Mendengarkan';

  @override
  String get voiceShowParticipants => 'Lihat peserta';

  @override
  String get voiceStripExpand => 'Tampilkan semua peserta voice';

  @override
  String get voiceStripCollapse => 'Sembunyikan daftar peserta voice';

  @override
  String voiceAvatarSpeaking(String name) {
    return '$name sedang bicara';
  }

  @override
  String voiceAvatarJoined(String name) {
    return '$name baru bergabung';
  }

  @override
  String voiceAvatarMuted(String name) {
    return '$name, mikrofon dimatikan';
  }

  @override
  String voiceAvatarOpenProfile(String name) {
    return 'Buka profil $name';
  }

  @override
  String voiceAvatarOverflow(int count) {
    return '$count peserta lain di voice room';
  }

  @override
  String chatPresenceCount(int count) {
    return '$count orang di chat';
  }

  @override
  String get chatPresenceGuestName => 'Tamu';

  @override
  String get chatPingAction => 'Ping';

  @override
  String chatPingCooldown(String minutes, String seconds) {
    return '$minutes:$seconds';
  }

  @override
  String get chatPingSent => 'Ping terkirim';

  @override
  String get voiceRoomFull =>
      'Voice room penuh (maks 15 orang). Coba lagi nanti ya.';

  @override
  String get voiceAlreadyJoinedOtherDevice =>
      'Akun ini sudah gabung voice di device lain. Keluar dulu di device itu ya.';

  @override
  String get voiceDisconnected =>
      'Koneksi voice putus. Server lagi bermasalah - coba gabung lagi nanti ya.';

  @override
  String get voiceReconnecting => 'Menyambungkan ulang…';

  @override
  String get voiceConnectTimeout =>
      'Gagal terhubung ke voice server. Coba lagi nanti ya.';

  @override
  String get voiceWsFailed =>
      'Voice server tidak menerima koneksi WebSocket. Cek proxy/Cloudflare (Upgrade) di homelab.';

  @override
  String get chatPingCooldownTitle => 'Ping sedang cooldown';

  @override
  String chatPingCooldownBody(String clock) {
    return 'Ping baru saja dipakai. Coba lagi dalam $clock.';
  }

  @override
  String get chatPingCooldownSheetHint =>
      'Ping baru saja dipakai. Tunggu timer habis, lalu coba lagi.';

  @override
  String get chatPingCooldownReady => 'Ping siap dipakai lagi';

  @override
  String get chatPingCooldownBodyGeneric =>
      'Ping baru saja dipakai. Tunggu sebentar lalu coba lagi ya.';

  @override
  String chatPingCooldownSemantics(String clock) {
    return 'Ping cooldown $clock';
  }

  @override
  String get chatSystemVoiceJoinAction => 'bergabung';

  @override
  String get chatSystemVoiceLeaveAction => 'keluar';

  @override
  String chatPingSystemLine(String name) {
    return '$name : PING!!!';
  }

  @override
  String chatTypingOne(String name) {
    return '$name mengetik…';
  }

  @override
  String chatTypingTwo(String a, String b) {
    return '$a dan $b mengetik…';
  }

  @override
  String chatTypingMany(int count) {
    return '$count mengetik…';
  }

  @override
  String get usahaSponsorBadge => 'Sponsor';

  @override
  String usahaSponsorBadgeTier(String tier) {
    return 'Sponsor $tier';
  }

  @override
  String get usahaSponsorTierPerak => 'Perak';

  @override
  String get usahaSponsorTierEmas => 'Emas';

  @override
  String get usahaSponsorTierIntan => 'Intan';

  @override
  String get usahaSponsorTierMustika => 'Mustika';

  @override
  String get periksaKataVoted => 'Voting kamu sudah tercatat';

  @override
  String voteTrustProgressDetailNeedUp(
    int need,
    String netLabel,
    int unique,
    int threshold,
  ) {
    return 'Butuh +$need poin lagi · net $netLabel · $unique/$threshold pemilih';
  }

  @override
  String voteTrustProgressDetailNeedDown(
    int need,
    String netLabel,
    int unique,
    int threshold,
  ) {
    return 'Butuh -$need poin lagi ke penolakan · net $netLabel · $unique/$threshold pemilih';
  }

  @override
  String voteTrustProgressDetailNeedVoters(
    int need,
    int unique,
    int threshold,
  ) {
    return 'Net sudah cukup · butuh $need pemilih lagi ($unique/$threshold)';
  }

  @override
  String get dictCommunityVoteFooterTitle => 'Bantu periksa makna kata ini';

  @override
  String get periksaKataUnvoteTitle => 'Batalkan vote?';

  @override
  String get periksaKataUnvoteBody =>
      'Vote kamu akan dihapus dari riwayat pemeriksaan untuk kata ini.';

  @override
  String get periksaKataUnvoteConfirm => 'Batalkan vote';

  @override
  String get periksaKataVoteLockedMeta =>
      'Tidak bisa diubah - makna sudah selesai dicek';

  @override
  String get periksaKataVoteLockedTitle => 'Vote tidak bisa diubah';

  @override
  String get periksaKataVoteLockedBody =>
      'Makna ini sudah terverifikasi atau ditolak. Vote lama kamu tetap tercatat dan tidak bisa dibatalkan atau diganti.';

  @override
  String get periksaKataPriorVoteMeta =>
      'Vote sebelumnya masih aktif - tap tombol yang sama untuk batal';

  @override
  String get periksaKataUnvoteDone => 'Vote dibatalkan';

  @override
  String get dictCommunityVoteOpenPeriksa => 'Buka Periksa Kata';

  @override
  String get dictCommunityVoteNoPendingBody =>
      'Makna menunggu tidak tampil di sini. Lanjut di Periksa Kata untuk vote.';

  @override
  String get expHistoryTitle => 'Riwayat EXP';

  @override
  String get expHistorySubtitle =>
      'Pergerakan poin mingguan dan snapshot EXP akun.';

  @override
  String get expHistoryEmpty => 'Belum ada riwayat mingguan yang tercatat.';

  @override
  String expHistoryWeeklyPoints(String points) {
    return '+$points poin minggu ini';
  }

  @override
  String expHistoryWeekEndXp(int xp) {
    return 'EXP akumulasi: $xp';
  }

  @override
  String expHistoryBreakdown(int submitted, int approved, int verif) {
    return '+$submitted usul · +$approved acc · +$verif verif';
  }

  @override
  String get expHistoryViewAll => 'Lihat Riwayat EXP';

  @override
  String get balehoBookPhoneLabel => 'No. HP / WhatsApp';

  @override
  String get balehoBookPhoneHint => 'Untuk konfirmasi pembayaran';

  @override
  String get balehoValidationPhone =>
      'Isi nomor HP/WA format internasional 62… atau 60…';

  @override
  String get balehoStartDateLabel => 'Tanggal mulai tayang';

  @override
  String get balehoEndDateLabel => 'Tanggal berakhir tayang';

  @override
  String balehoDurationDaysCount(int days) {
    return 'Durasi: $days hari';
  }

  @override
  String get jinyeCommentLemmaHint =>
      'Setelah kirim, tap kata di komentar untuk tautkan ke kamus.';

  @override
  String get discussionReplyLemmaHint =>
      'Tap kata di balasan untuk tautkan ke kamus.';

  @override
  String get communityCategoryAll => 'Semua';

  @override
  String get communityCategorySeni => 'Seni & Budaya';

  @override
  String get communityCategoryBahasa => 'Bahasa';

  @override
  String get communityCategoryPendidikan => 'Pendidikan';

  @override
  String get communityCategoryUkm => 'UKM';

  @override
  String get communityCategoryLain => 'Lainnya';

  @override
  String get communitySearchHint => 'Cari nama komunitas…';

  @override
  String get communityOrgEmpty => 'Belum ada komunitas terdaftar';

  @override
  String get communityOrgEmptyHint =>
      'Punya komunitas atau tahu komunitas di Sambas? Boleh kamu usulkan.';

  @override
  String get communityOrgEmptyQuery => 'Belum ada komunitas yang cocok';

  @override
  String get communityOrgEmptyQueryHint => 'Coba kata atau kategori lain ya.';

  @override
  String get communityLoadFailedBody => 'Periksa koneksi lalu coba lagi.';

  @override
  String get communityOrgContact => 'Hubungi';

  @override
  String get communityContributeTitle => 'Usul Komunitas';

  @override
  String get communityContributeName => 'Nama Komunitas';

  @override
  String get communityContributeNameHint => 'cth: Komunitas Melayu Sambas';

  @override
  String get communityContributeNameRequired =>
      'Nama komunitas minimal 2 huruf ya';

  @override
  String get communityContributeLogoHint => 'Logo (opsional, menyusul)';

  @override
  String get communityContributeNote =>
      'Usulanmu akan ditinjau tim sebelum tampil di daftar komunitas.';

  @override
  String get communityContributeSubmit => 'Kirim Usulan';

  @override
  String get communityProposalsTitle => 'Usulan Saya';

  @override
  String get communityProposalsLoginGate =>
      'Masuk dulu untuk lihat usulan komunitasmu';

  @override
  String get communityProposalsEmpty => 'Belum ada usulan komunitas';

  @override
  String get communityProposalsEmptyHint =>
      'Usulan yang kamu kirim akan tampil di sini setelah ditinjau.';

  @override
  String get communityProposalsEmptyCta => 'Usul Komunitas';

  @override
  String get communityContributeSuccess => 'Usulan terkirim, terima kasih!';

  @override
  String get communityBadgeOfficialPartner => 'Mitra Resmi';

  @override
  String get communityDetailCategory => 'Kategori';

  @override
  String get communityDetailDistrict => 'Kecamatan';

  @override
  String get communityListSubtitle =>
      'Komunitas, organisasi, dan perkumpulan di Sambas';

  @override
  String get communityHeroSemantics =>
      'Ilustrasi warga berkumpul di komunitas Sambas';

  @override
  String get communityFeaturedSection => 'Sorotan';

  @override
  String get communityContributeCategory => 'Kategori';

  @override
  String get communityContributeDesc => 'Deskripsi';

  @override
  String get communityContributeDescHint =>
      'Ceritakan singkat tentang komunitas ini';

  @override
  String get communityContributeDescRequired => 'Deskripsi minimal 10 huruf ya';

  @override
  String get communityContributePickLogo => 'Ganti Logo';

  @override
  String get communityLoadFailed => 'Komunitas belum bisa dimuat. Coba lagi ya';

  @override
  String get communitySaveFailed =>
      'Usulan komunitas belum bisa disimpan. Coba lagi ya';

  @override
  String get communityUploadLogoFailed =>
      'Logo belum bisa diunggah. Coba pilih gambar lain ya';

  @override
  String get communityContributeFailed => 'Usulan belum terkirim';

  @override
  String get communityContributeSubmitting => 'Mengirim usulan';

  @override
  String get communityContributeLoginGate =>
      'Masuk dulu untuk mengusulkan komunitas';

  @override
  String get communityProposalsLoadFailed =>
      'Usulan komunitasmu belum bisa dimuat. Coba lagi ya';

  @override
  String get communityProposalCancelTitle => 'Batalkan usulan ini?';

  @override
  String get communityProposalCancelBody =>
      'Usulan yang dibatalkan tidak akan masuk antrean tinjauan tim.';

  @override
  String get communityProposalCancelAction => 'Batalkan';

  @override
  String get communityProposalCancelKeepTitle => 'Biarkan tetap antre';

  @override
  String get communityProposalCancelKeepAction => 'Tidak jadi';

  @override
  String get communityProposalCancelFailed => 'Usulan belum bisa dibatalkan';

  @override
  String get communityProposalStatusPending => 'Menunggu';

  @override
  String get communityProposalStatusApproved => 'Disetujui';

  @override
  String get communityProposalStatusRejected => 'Ditolak';

  @override
  String get communityProposalStatusCancelled => 'Dibatalkan';

  @override
  String get balehoPointsGuideExampleIntro =>
      'Ini simulasi sederhana: kamu bantu lengkapi kamus selama satu minggu.';

  @override
  String get balehoPointsGuideExampleLine1 => 'Kamu mengusulkan 1 kata baru';

  @override
  String get balehoPointsGuideExampleLine1Detail =>
      'Begitu dikirim, poin usul langsung masuk.';

  @override
  String get balehoPointsGuideExampleLine2 =>
      'Usulan kata itu disetujui verifikator';

  @override
  String get balehoPointsGuideExampleLine2Detail =>
      'Kamu dapat bonus karena usulan kamu lolos.';

  @override
  String get balehoPointsGuideExampleLine3 =>
      'Kamu mengusulkan 1 perbaikan makna kata';

  @override
  String get balehoPointsGuideExampleLine3Detail =>
      'Poin usul perbaikan masuk saat dikirim.';

  @override
  String get balehoPointsGuideExampleLine4 =>
      'Kamu memverifikasi 2 usulan orang lain';

  @override
  String get balehoPointsGuideExampleLine4Detail =>
      'Setiap keputusan verifikasi = 2 poin (bukan usulan sendiri).';

  @override
  String balehoPointsGuideExampleSubtotalWords(String subtotal) {
    return 'Dari usul kamu (kata baru, bonus, perbaikan): $subtotal poin';
  }

  @override
  String balehoPointsGuideExampleSubtotalVerify(String subtotal, int count) {
    return 'Dari verifikasi: $subtotal poin ($count × 2)';
  }

  @override
  String get balehoPointsGuideExampleTotalLabel => 'Total poin minggu ini';

  @override
  String balehoPointsGuideExampleTotal(String total) {
    return '$total poin';
  }

  @override
  String get lemmaMergeCancel => 'Batal';

  @override
  String get lemmaMergeContinue => 'Lanjut';

  @override
  String lemmaMergeSelectedCount(int count) {
    return '$count terpilih';
  }

  @override
  String get lemmaMergeSheetTitle => 'Gabung kata';

  @override
  String get lemmaMergePickPrimary =>
      'Pilih lemma utama. Sisanya jadi variasi penulisan.';

  @override
  String get lemmaMergeReasonHint => 'Kenapa ini satu kata?';

  @override
  String get lemmaMergeReasonTooShort => 'Alasan min 10 karakter';

  @override
  String get lemmaMergeSubmit => 'Kirim';

  @override
  String get lemmaMergeSubmitting => 'Mengirim...';

  @override
  String get lemmaMergeNeedLogin => 'Login dulu untuk gabung kata.';

  @override
  String lemmaMergeHoldHint(String lemma) {
    return 'Tahan untuk gabung: $lemma';
  }

  @override
  String get stickerTabFavorites => 'Favorit';

  @override
  String get stickerTabMine => 'Milikku';

  @override
  String get stickerFavoritesEmpty =>
      'Belum ada stiker favorit. Ketuk stiker di chat atau komentar untuk menambahkannya.';

  @override
  String get stickerFavoritesLoginHint =>
      'Masuk dulu untuk menyimpan dan melihat stiker favorit kamu.';

  @override
  String get stickerMineEmpty =>
      'Belum ada stiker buatan kamu. Buat stiker sendiri dari galeri.';

  @override
  String get stickerMineLoginHint =>
      'Masuk dulu untuk membuat dan mengelola stiker buatan kamu.';

  @override
  String get stickerAddToFavorites => 'Tambah ke favorit';

  @override
  String get stickerRemoveFromFavorites => 'Hapus dari favorit';

  @override
  String get stickerAddedToFavorites => 'Stiker ditambahkan ke favorit';

  @override
  String get stickerRemovedFromFavorites => 'Stiker dihapus dari favorit';

  @override
  String get stickerFavoriteLimitReached =>
      'Favorit stiker kamu sudah penuh (maksimal 50). Hapus beberapa dulu ya.';

  @override
  String get stickerFavoriteActionFailed =>
      'Gagal memperbarui favorit stiker. Coba lagi ya.';

  @override
  String get stickerSendNow => 'Kirim stiker ini';

  @override
  String get stickerCreateButton => 'Buat stiker';

  @override
  String get stickerCreateTitle => 'Buat stiker sendiri';

  @override
  String get stickerCreateSubtitle =>
      'Hanya tampil di deck kamu. Pengguna lain bisa memfavoritkannya saat kamu kirim.';

  @override
  String get stickerCreatePickImage => 'Pilih gambar atau GIF';

  @override
  String get stickerCreateChangeImage => 'Ganti gambar';

  @override
  String get stickerCreateNameLabel => 'Nama stiker (opsional)';

  @override
  String get stickerCreateNameHint => 'Contoh: Kopi pagi';

  @override
  String get stickerCreateSubmit => 'Simpan stiker';

  @override
  String get stickerCreateSubmitting => 'Menyimpan...';

  @override
  String get stickerCreateSuccess => 'Stiker kamu berhasil dibuat';

  @override
  String get stickerCreateImageRequired => 'Pilih gambar atau GIF dulu ya';

  @override
  String get stickerCreateGifTooLarge => 'Ukuran GIF maksimal 2 MB';

  @override
  String get stickerTextButton => 'Tambahkan teks';

  @override
  String get stickerTextEditorTitle => 'Tambahkan teks';

  @override
  String get stickerTextTopLabel => 'Teks atas';

  @override
  String get stickerTextBottomLabel => 'Teks bawah';

  @override
  String get stickerTextTabTop => 'Atas';

  @override
  String get stickerTextTabBottom => 'Bawah';

  @override
  String get stickerTextAlignLeft => 'Rata kiri';

  @override
  String get stickerTextAlignCenter => 'Rata tengah';

  @override
  String get stickerTextAlignRight => 'Rata kanan';

  @override
  String get stickerTextInputHint => 'Kosongkan kalau tidak perlu';

  @override
  String get stickerTextApply => 'Pakai teks';

  @override
  String get stickerTextColorLabel => 'Warna teks';

  @override
  String get stickerTextBorderColorLabel => 'Warna border';

  @override
  String get stickerTextColorWhite => 'Putih';

  @override
  String get stickerTextColorBlack => 'Hitam';

  @override
  String get stickerTextColorYellow => 'Kuning';

  @override
  String get stickerTextColorRed => 'Merah';

  @override
  String get stickerTextColorBlue => 'Biru';

  @override
  String get stickerTextColorCustom => 'Warna lain';

  @override
  String get stickerTextColorPickerArea => 'Saturasi dan kecerahan';

  @override
  String get stickerTextColorPickerHue => 'Corak warna';

  @override
  String get stickerTextFontSizeLabel => 'Ukuran huruf';

  @override
  String get stickerTextVerticalPositionLabel => 'Posisi vertikal';

  @override
  String get stickerCreateLimitReached =>
      'Custom stiker kamu sudah penuh (maksimal 20). Hapus stiker lama dulu ya.';

  @override
  String get stickerCreateFailed => 'Gagal membuat stiker. Coba lagi ya.';

  @override
  String get stickerDeleteMineTitle => 'Hapus stiker ini?';

  @override
  String get stickerDeleteMineBody =>
      'Stiker akan dihapus dari deck kamu dan tidak bisa dikirim lagi.';

  @override
  String get stickerDeleteMineConfirm => 'Hapus stiker';

  @override
  String get stickerDeleteMineSuccess => 'Stiker berhasil dihapus';

  @override
  String get stickerDeleteMineFailed => 'Gagal menghapus stiker. Coba lagi ya.';

  @override
  String get stickerCustomBadge => 'Custom';

  @override
  String get stickerLoginAction => 'Masuk';

  @override
  String get dictAddMeaningCta => 'Usulkan makna baru';

  @override
  String get dictMeaningsSection => 'Makna';

  @override
  String dictMeaningsSectionCount(int count) {
    return 'Makna ($count)';
  }

  @override
  String get historyLoadMore => 'Muat lebih banyak';

  @override
  String historyShowMoreChanges(int count) {
    return 'Lihat $count perubahan lain';
  }

  @override
  String get historyShowLess => 'Tampilkan lebih sedikit';

  @override
  String historySuggestedBy(String name) {
    return 'Usulan dari $name';
  }

  @override
  String historyReasonLine(String reason) {
    return 'Alasan: $reason';
  }

  @override
  String historyReviewerNoteLine(String note) {
    return 'Catatan reviewer: $note';
  }

  @override
  String get historyEntityNotFound => 'Data tidak ditemukan';

  @override
  String get historyEmptyHintEntity =>
      'Perubahan yang terjadi mulai sekarang akan muncul di sini.';

  @override
  String get historyLabelBefore => 'Sebelum';

  @override
  String get historyLabelAfter => 'Sesudah';

  @override
  String get historyBadgeAdded => 'Ditambahkan';

  @override
  String get historyBadgeRemoved => 'Dihapus';

  @override
  String get historyFieldUsageLabels => 'Label penggunaan';

  @override
  String get historyFieldGroups => 'Kelompok makna';

  @override
  String get historyFieldCreatedWords => 'Kata baru';

  @override
  String get historyExpandText => 'Selengkapnya';

  @override
  String get historyCollapseText => 'Ringkas';

  @override
  String get placeHistoryBody =>
      'Lihat apa saja yang berubah di data wisata ini.';

  @override
  String get cuisineHistoryBody =>
      'Lihat apa saja yang berubah di data kuliner ini.';

  @override
  String get usahaHistoryBody =>
      'Lihat apa saja yang berubah di data usaha ini.';

  @override
  String get eventHistoryBody =>
      'Lihat apa saja yang berubah di data acara ini.';

  @override
  String get karyaHistoryBody =>
      'Lihat apa saja yang berubah di data karya ini.';

  @override
  String get layananHistoryBody =>
      'Lihat apa saja yang berubah di data layanan ini.';

  @override
  String get communityHistoryBody =>
      'Lihat apa saja yang berubah di data komunitas ini.';

  @override
  String get periksaKataGuideOpenTooltip => 'Panduan Periksa Kata';

  @override
  String get periksaKataGuideTitle => 'Cara kerja Periksa Kata';

  @override
  String get periksaKataGuideHeroTitle => 'Jaga mutu kamus bersama';

  @override
  String get periksaKataGuideHeroBody =>
      'Cara kerja Periksa Kata dan simulasi Voting Warga.';

  @override
  String get periksaKataGuideHeroSemantics =>
      'Ilustrasi warga memeriksa makna bersama';

  @override
  String get periksaKataGuideStepsTitle => 'Cara memeriksa kata';

  @override
  String get periksaKataGuideStep1Title => 'Baca makna secara utuh';

  @override
  String get periksaKataGuideStep1Body =>
      'Cek lemma, terjemahan, dan definisinya. Ketuk kartu untuk melihat detail kata.';

  @override
  String get periksaKataGuideStep2Title => 'Beri voting';

  @override
  String get periksaKataGuideStep2Body =>
      'Pilih Sudah pas atau Perlu dicek ulang. Satu akun satu voting - ketuk lagi untuk batal.';

  @override
  String get periksaKataGuideStep3Title => 'Lewati jika ragu';

  @override
  String get periksaKataGuideStep3Body =>
      'Geser kartu ke kiri untuk melewati tanpa memilih.';

  @override
  String get periksaKataGuideRulesTitle => 'Aturan keputusan';

  @override
  String get periksaKataGuideRuleVerifyTitle => 'Terverifikasi otomatis';

  @override
  String get periksaKataGuideRuleVerifyBody =>
      'Selisih voting Sudah pas minimal +5 dari sedikitnya 5 pemilih.';

  @override
  String get periksaKataGuideRuleRejectTitle => 'Ditolak otomatis';

  @override
  String get periksaKataGuideRuleRejectBody =>
      'Selisih voting Perlu dicek ulang minimal -5 dari sedikitnya 5 pemilih.';

  @override
  String get periksaKataGuideRuleWaitTitle => 'Tetap menunggu';

  @override
  String get periksaKataGuideRuleWaitBody =>
      'Pemilih < 5 atau selisih -4 sampai +4. Voting terbanyak tampil teratas agar cepat selesai.';

  @override
  String get periksaKataGuideSimTitle => 'Simulasi Voting Warga';

  @override
  String get periksaKataGuideSimBody =>
      'Ketuk kartu atau tombol di bawah untuk lihat perubahan status di ambang +5 / -5. Tidak mengubah data asli.';

  @override
  String get periksaKataGuideSimAgree => '+1 Sudah pas';

  @override
  String get periksaKataGuideSimDisagree => '+1 Perlu dicek ulang';

  @override
  String get periksaKataGuideSimReset => 'Ulangi simulasi';

  @override
  String get periksaKataGuideSimVerified => 'Terverifikasi otomatis';

  @override
  String get periksaKataGuideSimRejected => 'Ditolak otomatis';

  @override
  String periksaKataGuideSimWaiting(int voters, int threshold, int net) {
    return 'Masih menunggu. $voters pemilih, selisih $net. Ambang +$threshold atau -$threshold.';
  }

  @override
  String get periksaKataGuideBannerText =>
      'Pahami cara kerja & coba simulasi voting';

  @override
  String get periksaKataGuideBannerAction => 'Lihat panduan';

  @override
  String get periksaKataGuideBannerDismiss => 'Tutup';

  @override
  String get periksaKataGuideSampleLemma => 'lestari';

  @override
  String get periksaKataGuideSampleTranslation => 'sustainable';

  @override
  String get periksaKataGuideSampleDefinition =>
      'tetap terjaga dan bisa bertahan lama';

  @override
  String get periksaKataGuideIntro =>
      'Setiap kosakata atau makna dari usulan warga akan masuk ke area voting terlebih dahulu sebelum terverifikasi. Lewat voting bersama, makna yang tepat segera disahkan dan yang keliru cepat tersaring.';

  @override
  String get exploreFeedbackCtaTitle => 'Punya kritik atau saran?';

  @override
  String get exploreFeedbackCtaSubtitle =>
      'Bantu kami membuat pengalaman menggunakan SambasKu jadi lebih nyaman untukmu!';

  @override
  String get feedbackTitle => 'Kritik & Saran';

  @override
  String get feedbackHeroSemantics =>
      'Ilustrasi kirim kritik dan saran untuk SambasKu';

  @override
  String get feedbackIntro =>
      'Punya ide fitur, masukan, atau hal yang kurang pas? Ceritakan di sini ya.';

  @override
  String get feedbackGuestAnonymous => 'Masukan kamu dikirim sebagai Anonim';

  @override
  String get feedbackGuestLoginHint =>
      'Login kalau mau melampirkan gambar pendukung';

  @override
  String get feedbackDescriptionLabel => 'Kritik atau saran';

  @override
  String get feedbackDescriptionHint =>
      'Tulis ide, saran perbaikan, atau hal yang kamu harapkan di SambasKu';

  @override
  String get feedbackSubmit => 'Kirim Masukan';

  @override
  String get feedbackSubmitting => 'Mengirim...';

  @override
  String get feedbackThanks => 'Terima kasih, masukan kamu sudah kami terima';

  @override
  String get feedKindTujuman => 'Tujuman';

  @override
  String get feedCtaPlayTujuman => 'Lihat Tujuman';

  @override
  String get feedKindBejelujor => 'Silsilah';

  @override
  String get feedCtaSeeBejelujor => 'Lihat silsilah';

  @override
  String get feedKindAvatarUpdate => 'Foto profil';

  @override
  String get profileAvatarVisibilitySheetTitle => 'Tampilkan di feed publik?';

  @override
  String get profileAvatarVisibilitySheetSubtitle =>
      'Jika dimatikan, riwayat ubah foto profil ini hanya terlihat olehmu.';

  @override
  String get profileAvatarVisibilityPublicSwitch => 'Tampilkan di feed publik';

  @override
  String get profileAvatarVisibilitySaveCta => 'Simpan foto';

  @override
  String get profileAvatarVisibilityOwnerOnlyBadge => 'Hanya saya';

  @override
  String get profileAvatarVisibilityActionTitle =>
      'Visibilitas riwayat foto profil';

  @override
  String get profileAvatarVisibilityHideAction => 'Sembunyikan dari publik';

  @override
  String get profileAvatarVisibilityShowAction => 'Tampilkan ke publik';

  @override
  String get profileAvatarVisibilityUpdatedPublic =>
      'Riwayat foto profil ditampilkan ke publik';

  @override
  String get profileAvatarVisibilityUpdatedPrivate =>
      'Riwayat foto profil disembunyikan dari publik';

  @override
  String get profileAvatarVisibilityUpdateFailed =>
      'Gagal mengubah visibilitas. Coba lagi ya.';

  @override
  String get layananFormDescription => 'Deskripsi lengkap (opsional)';

  @override
  String get layananFormDescriptionHint =>
      'Tulis informasi lengkap layanan, jam operasional, atau syarat layanan';

  @override
  String get karyaFormDescription => 'Deskripsi (opsional)';

  @override
  String get karyaFormDescriptionHint =>
      'Ceritakan latar belakang, sinopsis, atau catatan karya ini';

  @override
  String get culinaryFormIngredientsMdHint =>
      'Tulis daftar bahan dalam format Markdown (mis. - Ketan)';

  @override
  String get contentReportTitle => 'Laporkan konten';

  @override
  String get contentReportSubtitle =>
      'Laporanmu ditinjau tim Sambasku. Konten tetap tayang sampai diputuskan.';

  @override
  String get contentReportInappropriate => 'Tidak pantas';

  @override
  String get contentReportSexual => 'Konten seksual';

  @override
  String get contentReportHarassment => 'Pelecehan atau perundungan';

  @override
  String get contentReportHateSpeech => 'Ujaran kebencian';

  @override
  String get contentReportSpam => 'Spam';

  @override
  String get contentReportOther => 'Lainnya';

  @override
  String get contentReportSent => 'Terima kasih, laporanmu sudah kami terima';

  @override
  String get contentReportLoginFirst => 'Masuk dulu ya untuk melaporkan konten';

  @override
  String get contentReportFailed => 'Gagal mengirim laporan';

  @override
  String get contentReportAction => 'Laporkan';

  @override
  String get profileSafetyMenuSemantics => 'Laporkan, blokir, dan lainnya';

  @override
  String get userBlockConfirmTitle => 'Blokir pengguna?';

  @override
  String userBlockConfirmBody(String name) {
    return '$name tidak lagi muncul di feed dan notifikasi kamu. Mereka tidak diberi tahu.';
  }

  @override
  String get userBlockConfirmAction => 'Blokir';

  @override
  String get userBlockSent => 'Pengguna diblokir';

  @override
  String get userBlockLoginFirst => 'Masuk dulu ya untuk memblokir pengguna';

  @override
  String get userBlockSelfDenied => 'Kamu tidak bisa memblokir akun sendiri';

  @override
  String get userBlockFailed => 'Gagal memblokir pengguna';

  @override
  String get userUnblockFailed => 'Gagal membuka blokir';

  @override
  String get userBlockListFailed => 'Gagal memuat daftar blokir';

  @override
  String get userBlockAction => 'Blokir';

  @override
  String get settingsBlockedUsers => 'Pengguna diblokir';

  @override
  String get settingsBlockedUsersTitle => 'Pengguna diblokir';

  @override
  String get settingsBlockedUsersEmpty => 'Belum ada pengguna yang kamu blokir';

  @override
  String get settingsBlockedUsersUnblock => 'Buka blokir';

  @override
  String get settingsBlockedUsersUnblocked => 'Blokir dibuka';

  @override
  String get settingsGroupSafety => 'Keamanan';

  @override
  String get blockedAuthorPlaceholder =>
      'Konten dari pengguna yang kamu blokir';

  @override
  String get voiceKickedDenied =>
      'Kamu baru saja dikeluarkan dari voice. Coba lagi nanti ya.';

  @override
  String get voiceModMuteAction => 'Bisukan mic';

  @override
  String get voiceModKickAction => 'Keluarkan';

  @override
  String get voiceModKickConfirmTitle => 'Keluarkan dari voice?';

  @override
  String voiceModKickConfirmBody(String name) {
    return '$name keluar dari room dan tidak bisa gabung lagi sekitar 15 menit.';
  }

  @override
  String get voiceModKickConfirm => 'Keluarkan';

  @override
  String get voiceModKickSent => 'Peserta dikeluarkan';

  @override
  String get voiceModMuteSent => 'Mic peserta dibisukan';

  @override
  String get voiceModSelfDenied => 'Kamu tidak bisa memoderasi diri sendiri';

  @override
  String get voiceModModeratorDenied =>
      'Sesama moderator tidak bisa di-kick atau di-mute';

  @override
  String get voiceModNoAudio =>
      'Peserta belum menyalakan mic, atau sudah keluar';

  @override
  String get voiceModForbidden =>
      'Hanya verifikator yang bisa memoderasi voice';

  @override
  String get voiceModUserMissing => 'Pengguna tidak ditemukan';

  @override
  String get voiceModFailed => 'Gagal memoderasi peserta voice';

  @override
  String get voiceModBusy => 'Sedang memproses...';

  @override
  String get voiceParticipantActionsTitle => 'Peserta';

  @override
  String get tuturAdatChip => 'Tutur Adat';

  @override
  String get tuturAdatTitle => 'Tutur Adat';

  @override
  String get tuturAdatSearchPlaceholder => 'Cari tutur adat...';

  @override
  String get tuturAdatFilterAll => 'Semua';

  @override
  String get tuturAdatEmptyTitle => 'Belum ada entri';

  @override
  String get tuturAdatEmptyBody =>
      'Belum ada Tutur Adat di kategori ini. Kamu bisa mengusulkan yang pertama.';

  @override
  String get tuturAdatLoadFailed => 'Gagal memuat Tutur Adat';

  @override
  String get tuturAdatRetry => 'Coba lagi';

  @override
  String get tuturAdatDetailTitle => 'Detail Tutur Adat';

  @override
  String get tuturAdatDetailActions => 'Aksi';

  @override
  String get tuturAdatProposeEdit => 'Usulkan perbaikan';

  @override
  String get tuturAdatBodyEmpty => 'Isi belum tersedia';

  @override
  String get tuturAdatCommentsTitle => 'Komentar';

  @override
  String get tuturAdatCommentPlaceholder => 'Tulis komentar kamu...';

  @override
  String get tuturAdatCommentEmpty =>
      'Belum ada komentar. Jadilah yang pertama berkomentar!';

  @override
  String get tuturAdatContributeTitle => 'Usulkan Tutur Adat';

  @override
  String get tuturAdatContributeEditTitle => 'Usul Perbaikan Tutur Adat';

  @override
  String get tuturAdatContributeUpdateTitle => 'Ubah Usulan';

  @override
  String get tuturAdatFieldTitle => 'Judul';

  @override
  String get tuturAdatFieldTitlePlaceholder => 'Contoh: Serapah membuka majlis';

  @override
  String get tuturAdatFieldCategory => 'Kategori';

  @override
  String get tuturAdatFieldCategoryPlaceholder => 'Pilih kategori';

  @override
  String get tuturAdatFieldTags => 'Tag (pisahkan koma)';

  @override
  String get tuturAdatFieldTagsPlaceholder => 'adat, majlis, serapah';

  @override
  String get tuturAdatFieldBody => 'Isi';

  @override
  String get tuturAdatBodyTapHint => 'Ketuk untuk menulis isi...';

  @override
  String get tuturAdatBodyHasContentHint =>
      'Isi sudah tersimpan di draft lokal';

  @override
  String get tuturAdatFieldRequired => 'Judul, kategori, dan isi wajib diisi';

  @override
  String get tuturAdatCategoryEmpty => 'Pilih kategori dulu';

  @override
  String get tuturAdatSubmitButton => 'Kirim Usulan';

  @override
  String get tuturAdatUpdateButton => 'Simpan Perubahan';

  @override
  String get tuturAdatSubmitFailed => 'Gagal mengirim usulan Tutur Adat';

  @override
  String get tuturAdatUpdateFailed => 'Gagal menyimpan perubahan usulan';

  @override
  String get tuturAdatEditEntryMissing =>
      'Data entri belum termuat. Tarik untuk refresh lalu coba lagi.';

  @override
  String get tuturAdatMyContributionsTitle => 'Usulan Tutur Adat Saya';

  @override
  String get tuturAdatMyContributionsEmpty =>
      'Kamu belum pernah mengirim usulan Tutur Adat.';

  @override
  String get tuturAdatProposalKindNew => 'Entri baru';

  @override
  String get tuturAdatProposalKindEdit => 'Perbaikan';

  @override
  String get tuturAdatStatusApproved => 'Disetujui';

  @override
  String get tuturAdatStatusRejected => 'Ditolak';

  @override
  String get tuturAdatStatusNeedsRevision => 'Perlu revisi';

  @override
  String get tuturAdatStatusPending => 'Menunggu';

  @override
  String get tuturAdatLoginFirstTitle => 'Masuk dulu';

  @override
  String get tuturAdatLoginContributeBody =>
      'Masuk dulu untuk mengusulkan Tutur Adat.';

  @override
  String get tuturAdatLoginMyContributionsBody =>
      'Masuk dulu untuk melihat usulan Tutur Adat kamu.';

  @override
  String get tuturAdatClapLoginBody =>
      'Masuk dulu untuk memberi apresiasi pada entri ini.';

  @override
  String tuturAdatClapSemantics(String total, String mine) {
    return 'Apresiasi Tutur Adat: $total clap, kamu memberi $mine';
  }

  @override
  String tuturAdatClapYours(String count) {
    return '($count dari kamu)';
  }

  @override
  String get tuturAdatReportTitle => 'Laporkan Tutur Adat';

  @override
  String get tuturAdatReportBody => 'Pilih alasan laporan. Kami akan meninjau.';

  @override
  String get tuturAdatReportMisinformation => 'Informasi keliru';

  @override
  String get feedKindTuturAdat => 'Tutur Adat';

  @override
  String get feedCtaSeeTuturAdat => 'Lihat Tutur Adat';

  @override
  String get tuturAdatHeroSubtitle =>
      'Catatan adat, peribahasa, dan idiom Melayu Sambas.';

  @override
  String get tuturAdatHeroSemantics =>
      'Ilustrasi warga menjaga tutur adat Melayu Sambas';

  @override
  String get tuturAdatChipCatatanBaru => 'Tambah\nTuturan';

  @override
  String get tuturAdatChipPeribahasa => 'Peri-\nBahasa';

  @override
  String get tuturAdatChipPantangLarang => 'Pantang\nLarang';

  @override
  String get tuturAdatChipPepatah => 'Pepatah';

  @override
  String get tuturAdatChipSoon => 'Soon';

  @override
  String tuturAdatPhraseSearchPlaceholder(String type) {
    return 'Cari $type...';
  }

  @override
  String get tuturAdatPhraseLoadFailed => 'Gagal memuat daftar';

  @override
  String tuturAdatPhraseEmptyTitle(String type) {
    return 'Belum ada $type';
  }

  @override
  String tuturAdatPhraseEmptyBody(String type) {
    return 'Belum ada $type di sini. Kamu bisa mengusulkan yang pertama.';
  }

  @override
  String get tuturAdatPhraseLoginContributeBody =>
      'Masuk dulu untuk mengusulkan entri ini.';

  @override
  String tuturAdatPhraseContributeTitle(String type) {
    return 'Usulkan $type';
  }

  @override
  String tuturAdatPhraseEntryPlaceholder(String type) {
    return 'Tulis $type di sini';
  }

  @override
  String get tuturAdatPhraseMaknaLabel => 'Makna';

  @override
  String get tuturAdatPhraseMaknaPlaceholder => 'Arti atau penjelasan singkat';

  @override
  String get tuturAdatPhraseFieldRequired => 'Teks entri dan makna wajib diisi';

  @override
  String get tuturAdatPhraseSubmitting => 'Mengirim...';

  @override
  String get tuturAdatPhraseSubmitSuccess =>
      'Usulan terkirim. Menunggu tinjauan.';

  @override
  String get tuturAdatPhraseSubmitFailed =>
      'Gagal mengirim usulan. Coba lagi ya.';

  @override
  String get jinyeMuteConfirmTitle => 'Bisukan Jinye?';

  @override
  String jinyeMuteConfirmBody(String name) {
    return 'Jinye dari $name tidak muncul di list, circle, dan activity Jinye kamu. Chat tetap ada. Mereka tidak diberi tahu.';
  }

  @override
  String get jinyeMuteConfirmAction => 'Bisukan Jinye';

  @override
  String get jinyeMuteSent => 'Jinye author dibisukan';

  @override
  String get jinyeMuteLoginFirst => 'Masuk dulu ya untuk membisukan Jinye';

  @override
  String get jinyeMuteSelfDenied => 'Kamu tidak bisa membisukan akun sendiri';

  @override
  String get jinyeMuteFailed => 'Gagal membisukan Jinye';

  @override
  String get jinyeUnmuteFailed => 'Gagal membuka bisu Jinye';

  @override
  String get jinyeMuteListFailed => 'Gagal memuat daftar bisu Jinye';

  @override
  String get jinyeMuteAction => 'Bisukan Jinye';

  @override
  String get settingsMutedJinyeUsers => 'Jinye dibisukan';

  @override
  String get settingsMutedJinyeUsersTitle => 'Jinye dibisukan';

  @override
  String get settingsMutedJinyeUsersEmpty =>
      'Belum ada author Jinye yang kamu bisukan';

  @override
  String get settingsMutedJinyeUsersUnmute => 'Buka bisu';

  @override
  String get settingsMutedJinyeUsersUnmuted => 'Bisu Jinye dibuka';

  @override
  String get pantunReactionLoginFirst => 'Masuk dulu untuk bereaksi';

  @override
  String get pantunReactionLongPressHint =>
      'Tahan untuk bereaksi pada pantun ini';

  @override
  String get pantunReactionRowHint => 'Tahan ❤️ untuk pilih emoji lain';

  @override
  String get pantunReactionLoveSemantics =>
      'Bereaksi cinta, tahan untuk emoji lain';

  @override
  String get pantunReactionFailed => 'Reaksi belum tersimpan, coba lagi';

  @override
  String get commentReactionLoginFirst => 'Masuk dulu untuk bereaksi';

  @override
  String get commentReactionLoveSemantics =>
      'Bereaksi cinta, tahan untuk emoji lain';

  @override
  String get commentReactionFailed => 'Reaksi belum tersimpan, coba lagi';

  @override
  String get bejelujorRemoteChangesBanner => 'Ada perubahan dari anggota lain';

  @override
  String get bejelujorRemoteChangesHint =>
      'Ketuk Muat ulang untuk menarik perubahan terbaru.';

  @override
  String get bejelujorRemoteChangesReload => 'Muat ulang';

  @override
  String get shellMoreActions => 'Aksi lainnya';

  @override
  String get shellActionRefresh => 'Muat ulang';

  @override
  String get shellActionThemeToLight => 'Mode terang';

  @override
  String get shellActionThemeToDark => 'Mode gelap';

  @override
  String get shellActionSearch => 'Cari';

  @override
  String get searchHubTitle => 'Cari';

  @override
  String get searchHeaderSemantics => 'Cari';

  @override
  String get searchHubHint => 'Cari tag, orang, kata, sosial, atau eksplorasi';

  @override
  String get searchHubChipAll => 'Semua';

  @override
  String get searchHubChipHashtag => 'Hashtag';

  @override
  String get searchHubChipPeople => 'Warga';

  @override
  String get searchHubChipWord => 'Kamus';

  @override
  String get searchHubChipContent => 'Sosial';

  @override
  String get searchHubChipExplore => 'Eksplorasi';

  @override
  String get searchHubFilterDrawerTitle => 'Filter';

  @override
  String get searchHubFilterKindSection => 'Hasil pencarian untuk:';

  @override
  String get searchHubFilterOpen => 'Filter jenis pencarian';

  @override
  String searchHubFilterActiveLabel(String kind) {
    return 'Filter: $kind';
  }

  @override
  String get searchHubSectionHashtag => 'Hashtag';

  @override
  String get searchHubSectionPeople => 'Warga';

  @override
  String get searchHubSectionWord => 'Kamus';

  @override
  String get searchHubSectionContent => 'Sosial';

  @override
  String get searchHubSectionExplore => 'Eksplorasi';

  @override
  String get searchHubExploreFallback => 'Eksplorasi';

  @override
  String get searchHubTrendingTitle => 'Sedang dibicarakan';

  @override
  String get searchHubEmptyTrending =>
      'Belum ada hal menarik yang dibahas warga';

  @override
  String get searchHubEmptyResults => 'Tidak ketemu. Coba kata lain.';

  @override
  String get searchHubError => 'Pencarian gagal dimuat. Coba lagi sebentar.';

  @override
  String get searchHubRetry => 'Coba lagi';

  @override
  String get searchHubSeeAll => 'Lihat semua';

  @override
  String searchHubTrendingAuthors(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString warga baru-baru ini';
  }

  @override
  String get searchHubContentFallback => 'Konten';

  @override
  String get exploreStreetViewTooltip => 'Seret ke peta untuk Street View';

  @override
  String get exploreStreetViewHint =>
      'Tahan lalu seret ke jalan di peta, lepas untuk buka Street View.';

  @override
  String get exploreStreetViewSheetTitle => 'Lihat sekitar';

  @override
  String get exploreStreetViewMapsLabel => 'Google Maps';

  @override
  String get exploreStreetViewOpen => 'Street View';

  @override
  String get exploreStreetViewOpenMap => 'Maps';

  @override
  String get exploreStreetViewOpenRoute => 'Rute';

  @override
  String get exploreStreetViewProposeLabel => 'Usulkan dari titik ini';

  @override
  String get exploreStreetViewProposePlace => 'Wisata';

  @override
  String get exploreStreetViewProposeUsaha => 'Usaha';

  @override
  String get exploreStreetViewOsmCredit =>
      'Data jalan: (c) kontributor OpenStreetMap';

  @override
  String get exploreStreetViewLoadFailed =>
      'Data jalan gagal dimuat. Coba lagi sebentar.';

  @override
  String get exploreStreetViewOpenFailed =>
      'Google Maps tidak bisa dibuka. Coba lagi nanti.';

  @override
  String exploreStreetViewSheetBody(int meters) {
    final intl.NumberFormat metersNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String metersString = metersNumberFormat.format(meters);

    return 'Street View dibuka di jalan terdekat, sekitar $metersString m dari titik ini.';
  }

  @override
  String exploreStreetViewSheetFarBody(int meters) {
    final intl.NumberFormat metersNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String metersString = metersNumberFormat.format(meters);

    return 'Lokasi ini berjarak sekitar $metersString m dari jalan terdekat.';
  }

  @override
  String get wilayahDesaBoundaryLoading => 'Memuat batas desa';

  @override
  String hashtagTimelineTitle(String tag) {
    return '#$tag';
  }

  @override
  String get hashtagTimelineEmpty => 'Belum ada unggahan dengan tag ini.';

  @override
  String get hashtagTimelineError =>
      'Timeline gagal dimuat. Coba lagi sebentar.';

  @override
  String get hashtagTimelineRetry => 'Coba lagi';

  @override
  String get hashtagTimelineKindJinye => 'Jinye';

  @override
  String get hashtagTimelineKindChat => 'Obrolan';

  @override
  String get hashtagTimelineKindComment => 'Komentar';

  @override
  String get hashtagTimelineKindPantun => 'Pantun';

  @override
  String get hashtagTimelineKindPantunReply => 'Balasan pantun';

  @override
  String get hashtagTimelineKindDiscussion => 'Diskusi';

  @override
  String get hashtagTimelineKindDiscussionReply => 'Balasan diskusi';

  @override
  String get hashtagTimelineKindBekesah => 'Bekesah';

  @override
  String get profileFollowAction => 'Ikuti';

  @override
  String get profileFollowingAction => 'Mengikuti';

  @override
  String get profileFollowersLabel => 'pengikut';

  @override
  String get profileFollowingLabel => 'mengikuti';

  @override
  String get profileUnfollowConfirmTitle => 'Berhenti mengikuti?';

  @override
  String profileUnfollowConfirmBody(String name) {
    return 'Kamu tidak akan lagi mengikuti $name.';
  }

  @override
  String get profileUnfollowConfirmAction => 'Berhenti mengikuti';

  @override
  String get profileFollowNotifyTitle => 'Notifikasi Bekesah';

  @override
  String get profileFollowNotifySubtitle => 'Kabari saat ada Bekesah baru';

  @override
  String get profileFollowNotifyAppBarSemantics =>
      'Atur notifikasi dari profil ini';

  @override
  String get profileFollowLoginFirst => 'Masuk dulu ya untuk mengikuti';

  @override
  String get profileFollowFailed => 'Gagal mengikuti. Coba lagi.';

  @override
  String get profileUnfollowFailed => 'Gagal berhenti mengikuti. Coba lagi.';

  @override
  String get profileFollowNotifyFailed =>
      'Gagal mengubah notifikasi Bekesah. Coba lagi.';

  @override
  String get bekesahTitle => 'Bekesah';

  @override
  String get bekesahComposeTitle => 'Tulis Bekesah';

  @override
  String get bekesahEmptyFollowing =>
      'Ikuti seseorang dulu supaya Bekesah-nya muncul di sini';

  @override
  String get bekesahLoginRequired =>
      'Masuk dulu untuk melihat Bekesah dari orang yang kamu ikuti';

  @override
  String get bekesahComposeCta => 'Kirim';

  @override
  String get bekesahSending => 'Mengirim...';

  @override
  String get bekesahComposeHint => 'Tulis di sini. Pakai #tag dan **tebal**.';

  @override
  String get bekesahLocationAdd => 'Tambah lokasi';

  @override
  String get bekesahLocationOptional => 'Opsional';

  @override
  String get bekesahLocationPinned => 'Lokasi dipilih';

  @override
  String get bekesahLocationLabel => 'Nama tempat';

  @override
  String get bekesahLocationLabelHint => 'Opsional, mis. nama pasar';

  @override
  String get bekesahLocationChangePin => 'Ubah pin';

  @override
  String get bekesahLocationEditLabel => 'Edit label';

  @override
  String get bekesahLocationRemovePin => 'Hapus pin';

  @override
  String get bekesahHasImage => 'Ada gambar';

  @override
  String get bekesahDeleteTitle => 'Hapus Bekesah ini?';

  @override
  String get bekesahDeleteBody => 'Bekesah ini tidak akan tampil lagi.';

  @override
  String get bekesahDeleted => 'Bekesah dihapus.';

  @override
  String get bekesahDeleteFailed => 'Bekesah belum terhapus. Coba lagi ya.';

  @override
  String get bekesahLoadFailed => 'Bekesah belum bisa dimuat. Coba lagi ya.';

  @override
  String get bekesahSendFailed => 'Bekesah belum terkirim. Coba lagi ya.';

  @override
  String get bekesahResponseIncomplete => 'Respons Bekesah tidak lengkap.';

  @override
  String get bekesahConnectionFailed => 'Koneksi gagal. Coba lagi ya.';

  @override
  String get bekesahRetry => 'Coba lagi';

  @override
  String get bekesahOpenMap => 'Buka lokasi di peta';

  @override
  String get bekesahValidationBodyMax => 'Teks maksimal 4000 karakter.';

  @override
  String get bekesahValidationLabelMax => 'Label lokasi maksimal 80 karakter.';

  @override
  String get bekesahValidationPair =>
      'Latitude dan longitude harus diisi bersamaan.';

  @override
  String get bekesahValidationCoords => 'Koordinat lokasi tidak valid.';

  @override
  String get bekesahValidationLabelNeedsPin =>
      'Label lokasi butuh pin di peta.';

  @override
  String get bekesahValidationHtml =>
      'HTML dan skrip tidak boleh dipakai di Bekesah.';

  @override
  String get bekesahValidationHeading =>
      'Judul dan tabel belum bisa dipakai di Bekesah.';

  @override
  String get bekesahValidationImageHost =>
      'Ada URL gambar yang tidak didukung.';

  @override
  String get bekesahValidationEmpty =>
      'Isi teks, gambar, atau pin lokasi dulu ya.';

  @override
  String bekesahCommentsEntry(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Komentar ($count)',
      zero: 'Komentar',
    );
    return '$_temp0';
  }

  @override
  String get bekesahCommentsEmpty => 'Belum ada komentar.';

  @override
  String get bekesahCommentHint => 'Tulis komentar';

  @override
  String get bekesahCommentEmpty => 'Isi komentar dulu ya.';

  @override
  String get bekesahCommentTooLong => 'Komentar maksimal 500 karakter.';

  @override
  String get bekesahCommentFailed => 'Komentar belum terkirim. Coba lagi ya.';

  @override
  String get bekesahReactionLogin => 'Masuk dulu untuk bereaksi.';

  @override
  String get bekesahReactionFailed => 'Reaksi belum tersimpan. Coba lagi ya.';

  @override
  String get bekesahReactionLove => 'Suka';

  @override
  String get bekesahReactionHint => 'Tahan untuk pilih reaksi';

  @override
  String get bekesahRepost => 'Bagikan ulang';

  @override
  String get bekesahUnrepost => 'Batalkan bagikan ulang';

  @override
  String get bekesahReposted => 'Bekesah dibagikan ulang.';

  @override
  String get bekesahUnreposted => 'Bagikan ulang dibatalkan.';

  @override
  String get bekesahRepostFailed =>
      'Belum bisa membagikan ulang. Coba lagi ya.';

  @override
  String get bekesahAlreadyReposted =>
      'Kamu sudah membagikan ulang Bekesah ini.';

  @override
  String get bekesahIsRepost => 'Membagikan ulang';

  @override
  String get bekesahOpenOriginal => 'Lihat Bekesah asli';

  @override
  String get notificationTypeBekesah => 'Bekesah baru';

  @override
  String get notificationTypeUserFollowed => 'Pengikut baru';
}

/// The translations for Indonesian (`id_SBS`).
class AppLocalizationsIdSbs extends AppLocalizationsId {
  AppLocalizationsIdSbs() : super('id_SBS');

  @override
  String get onboardingLanguageTitle => 'Pilih bahasa';

  @override
  String get onboardingLanguageBody =>
      'Pilih bahasa antarmuka aplikasi. Kamu bisa mengubahnya kapan saja di Pengaturan.';

  @override
  String get onboardingContinue => 'Lanjut';

  @override
  String get onboardingWelcomeTitle => 'Selamat datang di SambasKu';

  @override
  String get onboardingWelcomeBody =>
      'Kamus digital Sambas-Indonesia. Temukan arti kata, kenali cara bicara warga Sambas, dan ikut menjaga warisan kata.';

  @override
  String get onboardingFeatureTitle => 'Cari, usulkan, simpan';

  @override
  String get onboardingFeatureBody =>
      'Cari kata dengan cepat, usulkan kata baru atau perbaikan, dan simpan kata favorit biar gampang dibaca ulang.';

  @override
  String get onboardingNotifTitle => 'Aktifkan notifikasi';

  @override
  String get onboardingNotifBody =>
      'Kamu dapat kabar saat usulanmu disetujui. Izinkan notifikasi biar tidak ketinggalan.';

  @override
  String get onboardingAllowNotif => 'Izinkan notifikasi';

  @override
  String get onboardingLater => 'Nanti';

  @override
  String get onboardingSpeakerTitle => 'Kamu penutur Sambas?';

  @override
  String get onboardingSpeakerBody =>
      'Biar sesama pengguna tahu: kamu penutur asli atau sedang belajar bahasa Sambas.';

  @override
  String get onboardingSpeakerNative => 'Penutur asli';

  @override
  String get onboardingSpeakerLearner => 'Sedang belajar';

  @override
  String get onboardingSpeakerPickRequired =>
      'Pilih dulu penutur asli atau sedang belajar.';

  @override
  String get profileSpeakerNative => 'Penutur asli';

  @override
  String get profileSpeakerLearner => 'Sedang belajar';

  @override
  String get profileSpeakerLabel => 'Status bahasa';

  @override
  String get profileSpeakerUnset => 'Belum dipilih';

  @override
  String get settingsTitle => 'Pengaturan';

  @override
  String get settingsGroupLanguage => 'Bahasa';

  @override
  String get settingsLanguageTile => 'Bahasa aplikasi';

  @override
  String get settingsLanguageSubtitle => 'Bahasa antarmuka aplikasi';

  @override
  String get settingsGroupAppearance => 'Tampilan';

  @override
  String get settingsGroupSupport => 'Dukungan';

  @override
  String get settingsReportBug => 'Laporkan Masalah';

  @override
  String get settingsGroupAbout => 'Tentang';

  @override
  String get settingsAboutApp => 'Tentang SambasKu';

  @override
  String get languagePickerTitle => 'Bahasa aplikasi';

  @override
  String get languagePickerNote =>
      'Mengubah bahasa antarmuka. Arah pencarian kamus tidak ikut berubah.';

  @override
  String get navHome => 'Home';

  @override
  String get navExplore => 'Eksplorasi';

  @override
  String get navBaleho => 'Baleho';

  @override
  String get balehoHeaderTitle => 'Baleho SambasKu';

  @override
  String get balehoPromoSlide => 'Promosi';

  @override
  String get balehoInternalSlide => 'Di aplikasi';

  @override
  String get balehoFooterPromoNote => 'Ruang publikasi dan promosi SambasKu';

  @override
  String get balehoSlidePromoCaption => 'Ingin tampil di sini?';

  @override
  String get balehoSlidePromoBody =>
      'Jadikan SambasKu ruang untuk memperkenalkan usaha, produk, acara, dan informasi kamu kepada masyarakat.';

  @override
  String balehoPricingUnitLine(String amount) {
    return 'Tarif: 1x1 / hari / slide = Rp $amount';
  }

  @override
  String get balehoPricingStartFrom => 'Mulai dari';

  @override
  String balehoPricingCurrencyValue(String amount) {
    return 'Rp $amount';
  }

  @override
  String get balehoPricingPerUnit => '/ sel 1x1 / hari / slide';

  @override
  String get balehoPricingPointSize =>
      'Pilih 1 sel atau tarik beberapa sel sesuai kebutuhan kamu';

  @override
  String balehoPricingPointExample(String amount) {
    return 'Contoh: 1x1 selama 7 hari = Rp $amount';
  }

  @override
  String get balehoPricingBadge => 'Tarif transparan';

  @override
  String get balehoPricingEstimateHeading => 'Simulasi 1 sel (1x1)';

  @override
  String balehoPricingDaysShort(int days) {
    return '$days hari';
  }

  @override
  String get balehoPricingPointReach =>
      'Pesanan akan ditayangkan setelah proses verifikasi dan pembayaran selesai.';

  @override
  String balehoQuoteEstimate(String amount, int cells, int days, int slides) {
    return 'Estimasi: Rp $amount ($cells sel × $days hari × $slides slide)';
  }

  @override
  String get balehoQuoteEstimateLoading => 'Menghitung estimasi…';

  @override
  String get balehoQuoteSectionTitle => 'Estimasi biaya';

  @override
  String get balehoQuoteUnitLabel => 'Tarif dasar';

  @override
  String balehoQuoteUnitValue(String amount) {
    return 'Rp $amount / sel / hari / slide';
  }

  @override
  String get balehoQuoteSizeLabel => 'Ukuran';

  @override
  String balehoQuoteSizeValue(String size, int cells) {
    return '$size ($cells sel)';
  }

  @override
  String get balehoQuoteDaysRowLabel => 'Durasi';

  @override
  String balehoQuoteDaysRowValue(int days) {
    return '$days hari';
  }

  @override
  String get balehoQuoteSlidesLabel => 'Slide';

  @override
  String balehoQuoteSlidesValue(int slides) {
    return '$slides slide';
  }

  @override
  String get balehoQuoteTotalLabel => 'Total estimasi';

  @override
  String balehoQuoteTotalValue(String amount) {
    return 'Rp $amount';
  }

  @override
  String get balehoQuoteFormulaHint =>
      'Biaya dihitung dari ukuran sel, durasi, dan jumlah slide';

  @override
  String balehoQuoteFooterTotal(String amount) {
    return 'Estimasi Rp $amount';
  }

  @override
  String balehoQuoteFooterBreakdown(int cells, int days, int slides) {
    return '$cells sel × $days hari × $slides slide';
  }

  @override
  String get balehoSlidePromoInfoSemantics => 'Info ingin tampil di sini';

  @override
  String get balehoSlideInternalCaption => 'Ruang komunitas';

  @override
  String get balehoSlideInternalBody =>
      'Ini ruang pengumuman komunitas di SambasKu. Isinya pintasan dan info untuk warga, disusun komunitas atau admin.';

  @override
  String get balehoSlideInternalInfoSemantics => 'Info ruang komunitas';

  @override
  String get balehoWeeklyLeaderboardTitle => 'Peringkat Mingguan';

  @override
  String get balehoWeeklyLeaderboardHeroSemantics =>
      'Ilustrasi warga di podium peringkat mingguan';

  @override
  String get balehoWeeklyLeaderboardCta =>
      'Siapa kontributor teratas minggu ini?';

  @override
  String get balehoWeeklyLeaderboardComingSoonBody =>
      'Fitur ini sedang disiapkan. Nanti kamu bisa lihat peringkat kontributor minggu ini di sini.';

  @override
  String get balehoKosakataTotal => 'Total kata';

  @override
  String get balehoKosakataVerified => 'Diverifikasi';

  @override
  String get balehoKosakataQueue => 'Antrian';

  @override
  String get balehoKosakataRejected => 'Ditolak';

  @override
  String get balehoKosakataTotalShort => 'Kata';

  @override
  String get balehoKosakataVerifiedShort => 'Verif';

  @override
  String get balehoKosakataQueueShort => 'Antri';

  @override
  String get balehoKosakataRejectedShort => 'Tolak';

  @override
  String get balehoKosakataStatsTitle => 'Kosakata';

  @override
  String get balehoLeaderboardTabCurrent => 'Minggu ini';

  @override
  String get balehoLeaderboardTabHistory => 'Riwayat';

  @override
  String get balehoLeaderboardPickWeek => 'Pilih minggu';

  @override
  String balehoLeaderboardWeekLabel(String weekId) {
    return 'Minggu $weekId';
  }

  @override
  String balehoLeaderboardResetsAt(String datetime) {
    return 'Reset $datetime';
  }

  @override
  String get balehoLeaderboardResetsSoon => 'Reset sebentar lagi';

  @override
  String balehoLeaderboardResetsInDaysHours(int days, int hours) {
    return 'Reset dalam $days hari $hours jam';
  }

  @override
  String balehoLeaderboardResetsInHoursMinutes(int hours, int minutes) {
    return 'Reset dalam $hours jam $minutes menit';
  }

  @override
  String balehoLeaderboardResetsInMinutes(int minutes) {
    return 'Reset dalam $minutes menit';
  }

  @override
  String balehoLeaderboardRank(int rank) {
    return '$rank';
  }

  @override
  String balehoLeaderboardScoreCombined(String score) {
    return '$score poin';
  }

  @override
  String balehoLeaderboardScoreBreakdown(
    String submitted,
    String approved,
    String verif,
  ) {
    return '+$submitted usul · +$approved acc · +$verif verif';
  }

  @override
  String get balehoLeaderboardEmpty => 'Belum ada peringkat minggu ini.';

  @override
  String get balehoLeaderboardLastWeekTitle => 'Peringkat minggu lalu';

  @override
  String get balehoLeaderboardLastWeekHint =>
      'Minggu ini masih jalan. Di bawah ini peringkat minggu sebelumnya.';

  @override
  String get balehoLeaderboardOpenWeek => 'Buka detail minggu';

  @override
  String get balehoLeaderboardHistoryEmpty =>
      'Data peringkat minggu ini belum tersimpan.';

  @override
  String get balehoLeaderboardLoadFailed => 'Gagal memuat peringkat.';

  @override
  String get balehoLeaderboardHistoryNoWeeks =>
      'Minggu ini masih berjalan, jadi riwayatnya masih kosong. Kembali lagi Senin depan ya.';

  @override
  String get balehoLeaderboardScoreLabel => 'Skor';

  @override
  String get balehoLeaderboardPodiumTitle => 'Podium minggu ini';

  @override
  String balehoLeaderboardPodiumPlace(int place) {
    return 'Peringkat $place';
  }

  @override
  String get balehoLeaderboardHistoryWeekHint =>
      'Pilih minggu untuk lihat peringkatnya';

  @override
  String get balehoLeaderboardHistoryLoadMore => 'Lihat minggu sebelumnya';

  @override
  String get balehoPointsGuideTitle => 'Cara dapat poin';

  @override
  String get balehoPointsGuideHeroTitle => 'Bantu kamus, kumpulkan poin';

  @override
  String get balehoPointsGuideHeroBody => 'Empat cara poin masuk tiap minggu.';

  @override
  String get balehoPointsGuideHeroSemantics =>
      'Ilustrasi warga mengumpulkan poin kontribusi';

  @override
  String get balehoPointsGuideEntrySubtitle =>
      'Lihat tabel poin dan aturan biar peringkat adil';

  @override
  String get balehoPointsGuideOpenSemantics => 'Buka cara dapat poin';

  @override
  String get balehoPointsGuideIntro =>
      'Semua kontributor dihitung dengan aturan yang sama. Ini rincian poin yang kamu kumpulkan tiap minggu.';

  @override
  String get balehoPointsGuideTableTitle => 'Tabel poin';

  @override
  String get balehoPointsGuideCreateTitle => 'Usul kata baru';

  @override
  String get balehoPointsGuideCreateWhen => 'Dihitung saat usulan dikirim';

  @override
  String get balehoPointsGuideEditTitle => 'Usul perbaikan kata';

  @override
  String get balehoPointsGuideEditWhen => 'Dihitung saat usulan dikirim';

  @override
  String get balehoPointsGuideApprovedTitle => 'Usulan kamu diterima';

  @override
  String get balehoPointsGuideApprovedWhen =>
      'Bonus saat usulan disetujui atau dikoreksi verifikator';

  @override
  String get balehoPointsGuideVerifyTitle => 'Verifikasi usul kata orang lain';

  @override
  String get balehoPointsGuideVerifyWhen =>
      'Khusus verifikator, dihitung tiap keputusan terima atau tolak';

  @override
  String balehoPointsGuidePoints(int points) {
    return '+$points';
  }

  @override
  String get balehoPointsGuideFairTitle => 'Biar adil';

  @override
  String get balehoPointsGuideRuleRejected =>
      'Usulan yang ditolak tidak dapat poin. Kalau usulan ditolak, poin usulnya ikut dicabut.';

  @override
  String get balehoPointsGuideRuleBonus =>
      'Bonus +2 cuma diberikan kalau usulan disetujui atau dikoreksi.';

  @override
  String get balehoPointsGuideRuleSelfVerify =>
      'Memverifikasi usulan sendiri tidak dapat poin.';

  @override
  String get balehoPointsGuideRuleExcluded =>
      'Akun sistem dan akun yang dikecualikan admin tidak ikut peringkat.';

  @override
  String get balehoPointsGuideRuleReset =>
      'Skor di-reset tiap Senin 00:00 WIB. Minggu yang sudah lewat dibekukan di tab Riwayat.';

  @override
  String get balehoPointsGuideRuleShare =>
      'Peringkat 1-25 bisa membagikan posisinya ke feed.';

  @override
  String get balehoPointsGuideExampleTitle => 'Contoh hitungan';

  @override
  String get balehoLeaderboardShareCta => 'Bagikan posisiku ke feed';

  @override
  String get balehoLeaderboardShareBusy => 'Membagikan...';

  @override
  String balehoLeaderboardShareSuccess(int rank) {
    return 'Posisi #$rank kamu sudah dibagikan ke feed';
  }

  @override
  String get balehoLeaderboardShareNotInTop =>
      'Posisi kamu belum masuk peringkat 1-25 minggu ini. Terus berkontribusi, lalu coba lagi.';

  @override
  String get balehoLeaderboardShareFailed =>
      'Gagal membagikan posisi. Coba lagi sebentar lagi.';

  @override
  String get balehoLeaderboardShareLoginRequired =>
      'Masuk dulu untuk membagikan posisimu ke feed.';

  @override
  String get balehoSlotAvailable => 'Tersedia';

  @override
  String get balehoSlotHeld => 'Dipesan';

  @override
  String get balehoSlotHeldInfoTitle => 'Area sedang dipesan';

  @override
  String get balehoSlotHeldInfoBody =>
      'Area ini sedang dipesan dan sedang dalam pengecekan. Pilih area lain yang masih kosong ya.';

  @override
  String get balehoBoardFullTitle => 'Area Baleho penuh';

  @override
  String get balehoBoardFullBody =>
      'Semua area sudah terisi. Coba lagi nanti jika ada yang kosong ya.';

  @override
  String get balehoPendingBadge => 'Menunggu';

  @override
  String get balehoPlacementSheetTitle => 'Konten Baleho';

  @override
  String get balehoPlacementOpen => 'Buka';

  @override
  String get balehoPlacementPendingHint =>
      'Pesananmu masih menunggu pengecekan. Belum bisa dibuka publik.';

  @override
  String get balehoContinueBook => 'Lanjut pesan';

  @override
  String get balehoCancelSelection => 'Batalkan';

  @override
  String get balehoEnterPickMode => 'Mulai Promosi';

  @override
  String get balehoSelectionHint => 'Ketuk atau seret sel kosong';

  @override
  String get balehoSizePickLabel => 'Ukuran area';

  @override
  String balehoSizeChip(int w, int h) {
    return '${w}x$h';
  }

  @override
  String balehoSelectionSummary(String size, int col, int row) {
    return '$size · kolom $col, baris $row';
  }

  @override
  String get balehoBookConfirmTitle => 'Pesanan Baleho';

  @override
  String balehoBookConfirmSubtitle(
    String size,
    String position,
    String referral,
  ) {
    return 'Ukuran $size di posisi $position. Referral: $referral';
  }

  @override
  String get balehoBookConfirmBody =>
      'Form unggah media dan aksi frame menyusul. Pesanan masuk antrean moderasi dulu ya.';

  @override
  String get balehoBookClose => 'Tutup';

  @override
  String get balehoLoadFailed => 'Gagal memuat papan Baleho';

  @override
  String get balehoBookPageTitle => 'Pesan area';

  @override
  String balehoSlotSummary(String size, int col, int row) {
    return 'Ukuran $size · kolom $col, baris $row';
  }

  @override
  String get balehoReferralLabel => 'Kode teman (opsional)';

  @override
  String get balehoReferralHint => 'Username yang mengajakmu';

  @override
  String get balehoReferralDescription =>
      'Orang yang mengajak kamu memakai SambasKu sebagai media promosi.';

  @override
  String get balehoReferralPickTitle => 'Cari username teman';

  @override
  String get balehoReferralSelectedHint => 'Ketuk untuk ganti';

  @override
  String get balehoReferralClearSemantics => 'Hapus kode teman';

  @override
  String get balehoReferralSearchTitle => 'Cari teman';

  @override
  String get balehoReferralSearchHint => 'Ketik username...';

  @override
  String get balehoReferralSearchPrompt =>
      'Ketik username orang yang mengajak kamu.';

  @override
  String get balehoReferralSearchEmpty => 'Username tidak ditemukan.';

  @override
  String get balehoReferralSearchFailed =>
      'Gagal memuat pencarian. Coba lagi ya.';

  @override
  String get balehoDaysLabel => 'Berapa hari tayang?';

  @override
  String get balehoDaysHint => '1 sampai 30';

  @override
  String balehoDaysChip(int days) {
    return '$days hari';
  }

  @override
  String get balehoDaysUnit => 'hari';

  @override
  String get balehoContentSection => 'Baleho';

  @override
  String balehoFrameLabel(int n) {
    return 'Slide $n';
  }

  @override
  String get balehoAddFrame => 'Tambah slide';

  @override
  String get balehoRemoveFrame => 'Hapus';

  @override
  String get balehoMediaKindLabel => 'Jenis tampilan';

  @override
  String get balehoMediaTextCta => 'Teks + tombol';

  @override
  String get balehoMediaImage => 'Gambar';

  @override
  String get balehoMediaVideo => 'Video';

  @override
  String get balehoMediaUrlLabel => 'Alamat media';

  @override
  String get balehoMediaUrlHint => 'https://…';

  @override
  String get balehoUploadImage => 'Pilih gambar';

  @override
  String get balehoReplaceImage => 'Ganti gambar';

  @override
  String get balehoUploading => 'Mengunggah…';

  @override
  String get balehoUploadOk => 'Gambar terunggah';

  @override
  String get balehoTitleLabel => 'Judul (opsional)';

  @override
  String get balehoBodyLabel => 'Teks body (opsional)';

  @override
  String get balehoBodyHint =>
      'Maksimal 320 karakter. Tampil di bawah judul di sheet.';

  @override
  String get balehoCtaLabel => 'Teks tombol (opsional)';

  @override
  String balehoFieldCharCount(int current, int max) {
    return '$current/$max';
  }

  @override
  String get balehoActionKindLabel => 'Saat diketuk buka';

  @override
  String get balehoActionInApp => 'Halaman di SambasKu';

  @override
  String get balehoActionExternal => 'Website luar';

  @override
  String get balehoActionPathLabel => 'Tujuan di app';

  @override
  String get balehoActionPathHint => '/usaha/nama-slug atau /explore';

  @override
  String get balehoActionUrlLabel => 'Alamat website';

  @override
  String get balehoActionUrlHint => 'https://…';

  @override
  String get balehoDeeplinkPickerTitle => 'Pilih halaman tujuan';

  @override
  String get balehoDeeplinkPickerSubtitle =>
      'Pilih dulu, lalu boleh dilengkapi slug di kolom bawah.';

  @override
  String get balehoDeeplinkPickCta => 'Pilih halaman';

  @override
  String get balehoDeeplinkEmpty => 'Belum dipilih';

  @override
  String get balehoEntitySearchUsahaTitle => 'Cari usaha';

  @override
  String get balehoEntitySearchAcaraTitle => 'Cari acara';

  @override
  String get balehoEntitySearchWisataTitle => 'Cari wisata';

  @override
  String get balehoEntitySearchKaryaTitle => 'Cari karya';

  @override
  String get balehoEntitySearchHint => 'Ketik nama…';

  @override
  String get balehoEntitySearchPrompt =>
      'Ketik minimal 2 huruf untuk mencari, atau biarkan kosong untuk melihat daftar.';

  @override
  String get balehoEntitySearchEmpty => 'Tidak ketemu. Coba kata lain ya.';

  @override
  String get balehoEntitySearchFailed => 'Gagal memuat daftar. Coba lagi ya.';

  @override
  String get balehoDeeplinkPickUsaha => 'Pilih usaha (cari)';

  @override
  String get balehoDeeplinkPickAcara => 'Pilih acara (cari)';

  @override
  String get balehoDeeplinkPickWisata => 'Pilih wisata (cari)';

  @override
  String get balehoDeeplinkPickKarya => 'Pilih karya (cari)';

  @override
  String get balehoDeeplinkPickUsahaDetail => 'Cari lalu pilih satu usaha';

  @override
  String get balehoDeeplinkPickAcaraDetail => 'Cari lalu pilih satu acara';

  @override
  String get balehoDeeplinkPickWisataDetail =>
      'Cari lalu pilih satu tempat wisata';

  @override
  String get balehoDeeplinkPickKaryaDetail => 'Cari lalu pilih satu karya';

  @override
  String get balehoDeeplinkHome => 'Beranda';

  @override
  String get balehoDeeplinkExplore => 'Eksplorasi';

  @override
  String get balehoDeeplinkUsahaList => 'Daftar usaha';

  @override
  String get balehoDeeplinkAcaraList => 'Daftar acara';

  @override
  String get balehoDeeplinkEncyclopedia => 'Ensiklopedia';

  @override
  String get balehoDeeplinkWords => 'Kamus';

  @override
  String get balehoDeeplinkBaleho => 'Baleho';

  @override
  String get balehoReactivateCta => 'Pakai konten lama';

  @override
  String get balehoReactivateHint => 'Lewati unggah - skip cek konten';

  @override
  String get balehoReactivateTitle => 'Pilih konten lama';

  @override
  String get balehoReactivateSubtitle =>
      'Yang sudah lolos cek bisa dipakai ulang di slot baru.';

  @override
  String get balehoReactivateEmpty =>
      'Belum ada konten yang lolos cek. Kirim pesanan baru dulu ya.';

  @override
  String get balehoReactivateUntitled => 'Konten tanpa judul';

  @override
  String get balehoReactivateClear => 'Batalkan - unggah baru';

  @override
  String get balehoReactivateUsingOld =>
      'Konten lama dipakai. Atur posisi dan hari tayang saja.';

  @override
  String balehoReactivateRefHint(String username) {
    return 'Referral: @$username';
  }

  @override
  String get balehoActionFailToast =>
      'Tautan tidak bisa dibuka. Coba lagi nanti ya.';

  @override
  String balehoSlideContentTitle(int n) {
    return 'Tampilan slide $n';
  }

  @override
  String get balehoSlideContentCta => 'Atur tampilan';

  @override
  String get balehoSlideContentFilled => 'Gambar siap - ketuk untuk ganti';

  @override
  String get balehoSlideContentEmpty => 'Belum diisi - ketuk untuk atur';

  @override
  String get balehoSlideContentDone => 'Selesai';

  @override
  String get balehoSubmit => 'Kirim pesanan';

  @override
  String get balehoSubmitting => 'Mengirim…';

  @override
  String get balehoSubmitOk => 'Pesanan masuk antrean cek';

  @override
  String get balehoErrorSlotTaken =>
      'Area ini baru saja terisi. Pilih yang lain ya.';

  @override
  String get balehoErrorActiveLimit =>
      'Kamu sudah punya 2 pesanan aktif. Tunggu selesai dulu ya.';

  @override
  String get balehoErrorFingerprintDup =>
      'Konten dan aksi ini sama dengan pesanan aktifmu. Ubah dulu ya.';

  @override
  String get balehoErrorUpload => 'Gagal mengunggah gambar. Coba lagi ya.';

  @override
  String get balehoErrorCreate => 'Gagal mengirim pesanan. Coba lagi ya.';

  @override
  String get balehoErrorRateLimited =>
      'Terlalu sering. Tunggu sebentar lalu coba lagi ya.';

  @override
  String get balehoHistoryTitle => 'Riwayat Baleho';

  @override
  String get balehoHistoryDetailTitle => 'Performa Pesanan';

  @override
  String get balehoHistoryDetailNotFound =>
      'Pesanan tidak ditemukan atau sudah dihapus. Tarik ke bawah untuk memuat ulang ya.';

  @override
  String get balehoHistoryDetailEnd => 'Berakhir';

  @override
  String get balehoHistoryDetailStatus => 'Status';

  @override
  String get balehoHistoryDetailPosition => 'Posisi';

  @override
  String get balehoHistoryDetailCreated => 'Dibuat';

  @override
  String balehoDurationMinutes(int minutes) {
    return '$minutes menit';
  }

  @override
  String balehoDurationHours(int hours) {
    return '$hours jam';
  }

  @override
  String balehoDurationDays(int days) {
    return '$days hari';
  }

  @override
  String balehoDurationDaysHours(int days, int hours) {
    return '$days hari $hours jam';
  }

  @override
  String get balehoHistoryLoginRequired =>
      'Masuk dulu untuk melihat riwayat pesananmu.';

  @override
  String get balehoHistoryEmpty =>
      'Belum ada pesanan. Mulai promosi di papan Baleho ya.';

  @override
  String get balehoHistoryLoadFailed => 'Gagal memuat riwayat. Coba lagi ya.';

  @override
  String get balehoHistoryUntitled => 'Tanpa judul';

  @override
  String balehoHistoryPosition(String size, int col, int row) {
    return '$size · kolom $col, baris $row';
  }

  @override
  String get balehoStatusPendingReview => 'Menunggu cek';

  @override
  String get balehoStatusAwaitingPayment => 'Menunggu bayar';

  @override
  String get balehoStatusLive => 'Tayang';

  @override
  String get balehoStatusPaused => 'Ditahan';

  @override
  String get balehoStatusRejected => 'Ditolak';

  @override
  String get balehoStatusCancelled => 'Dibatalkan';

  @override
  String get balehoStatusExpired => 'Selesai';

  @override
  String get balehoHistoryEndingSoonHint =>
      'Berakhir dalam 24 jam. Setelah selesai, pesan lagi dari sini ya.';

  @override
  String get balehoHistoryRebookCta => 'Pesan lagi';

  @override
  String get balehoHistoryRebookHint =>
      'Pilih area kosong di papan, lalu aktifkan ulang creative lama.';

  @override
  String get balehoHistoryPerfTitle => 'Performa';

  @override
  String get balehoHistoryStatsTitle => 'Biaya';

  @override
  String get balehoHistoryDailyTitle => '7 hari terakhir';

  @override
  String get balehoHistoryDailyEmpty => 'Belum ada data harian.';

  @override
  String get balehoHistoryCostEmpty =>
      'Belum ada ringkasan biaya untuk pesanan ini.';

  @override
  String get balehoHistoryStatImpressions => 'Dilihat';

  @override
  String get balehoHistoryStatTaps => 'Open';

  @override
  String get balehoHistoryStatActions => 'Tap CTA';

  @override
  String balehoHistoryStatCtr(String percent) {
    return 'CTR $percent%';
  }

  @override
  String balehoHistoryStatActionRate(String percent) {
    return 'Action-rate $percent%';
  }

  @override
  String balehoHistoryStatSuccessRate(String percent) {
    return 'Sukses CTA $percent%';
  }

  @override
  String balehoHistoryStatQuoted(String amount) {
    return 'Biaya Rp $amount';
  }

  @override
  String balehoHistoryStatCpc(String amount) {
    return 'CPC Rp $amount';
  }

  @override
  String get balehoValidationNeedFrame => 'Isi minimal satu slide Baleho';

  @override
  String get balehoValidationVideoSize =>
      'Video hanya untuk ukuran 4x2 atau 2x4';

  @override
  String get balehoValidationVideoMax => 'Maksimal satu video per pesanan';

  @override
  String get balehoValidationMediaUrl => 'Alamat media wajib diisi';

  @override
  String get balehoValidationAction => 'Isi tujuan saat Baleho diketuk';

  @override
  String get balehoValidationExternalUrl =>
      'Alamat website tidak valid (pakai http/https)';

  @override
  String get balehoValidationDays => 'Durasi harus 1 sampai 30 hari';

  @override
  String get balehoTosTitle => 'Tanggung jawab konten';

  @override
  String get balehoTosBody =>
      'Isi Baleho dan halaman tujuan tanggung jawabmu. SambasKu boleh menolak atau menurunkan tayangan. Ubah besar setelah lolos cek = ajukan ulang.';

  @override
  String get navContribute => 'Kontribusi';

  @override
  String get navProfile => 'Profil';

  @override
  String get profileSettingsTile => 'Pengaturan';

  @override
  String get profileSettingsSubtitle => 'Bahasa, tampilan, tentang';

  @override
  String get profileGroupActivity => 'Aktivitas saya';

  @override
  String get profileMyContributions => 'Kontribusi Saya';

  @override
  String get profileBookmarks => 'Bookmark';

  @override
  String get profileVotes => 'Vote';

  @override
  String get profileComments => 'Komentar';

  @override
  String get profileGroupRole => 'Peran';

  @override
  String get profileBecomeVerifier => 'Jadi verifikator';

  @override
  String get profileAnalytics => 'Analitik';

  @override
  String get profileGroupAccount => 'Akun';

  @override
  String get profileLinkedAccounts => 'Akun Terhubung';

  @override
  String get profileChangePassword => 'Ubah Password';

  @override
  String get profileCreatePassword => 'Buat Password';

  @override
  String get profileLogin => 'Masuk / Login';

  @override
  String get profileRegister => 'Daftar';

  @override
  String get profileGroupHelp => 'Bantuan';

  @override
  String get profileAllowNotif => 'Izinkan notifikasi';

  @override
  String get profileAllowNotifSubtitle => 'Kabar saat usulanmu disetujui';

  @override
  String get profileGroupLogout => 'Keluar & hapus akun';

  @override
  String get profileDeleteAccount => 'Hapus akun';

  @override
  String get profileLogout => 'Keluar';

  @override
  String get profileLoggingOut => 'Keluar...';

  @override
  String get profileEditSemantics => 'Edit profil';

  @override
  String get profileGuestName => 'Belum masuk';

  @override
  String get profileDefaultName => 'Pengguna';

  @override
  String get profileNotReadyToast => 'Profil belum siap, coba lagi';

  @override
  String get profileViewPublic => 'Lihat profil publik';

  @override
  String get profileJinyeComposeQuote => 'Agek mikerkan ape insanak';

  @override
  String get profileNotifications => 'Notifikasi';

  @override
  String get profileUnreadSuffix => 'belum dibaca';

  @override
  String get profileReviewArea => 'Area Verifikator';

  @override
  String get profileReviewPending => 'Ada usulan yang menunggu';

  @override
  String get appearanceThemeMode => 'Mode Tema';

  @override
  String get appearanceThemeSystem => 'Sistem';

  @override
  String get appearanceThemeLight => 'Terang';

  @override
  String get appearanceThemeDark => 'Gelap';

  @override
  String get appearancePalette => 'Warna Tema';

  @override
  String get appearanceFontScale => 'Ukuran Teks';

  @override
  String get appearanceScaleSmall => 'Kecil';

  @override
  String get appearanceScaleNormal => 'Normal';

  @override
  String get appearanceScaleLarge => 'Besar';

  @override
  String get appearanceScaleHuge => 'Sangat Besar';

  @override
  String get serverTileTitle => 'Server';

  @override
  String get serverAuto => 'Otomatis';

  @override
  String get serverPrimary => 'Server Utama';

  @override
  String get serverPickTitle => 'Pilih Server';

  @override
  String get serverPing => 'Ping';

  @override
  String get serverPinging => 'Ping...';

  @override
  String get serverPickHint =>
      'Pilih server yang paling cepat. Hasil uji hanya menunjukkan kondisi saat ini - Render tidur setelah ~15 menit menganggur dan bisa butuh sampai 60 detik untuk bangun.';

  @override
  String get serverAutoSubtitle =>
      'Pakai Cloudflare, pindah sendiri kalau gagal (disarankan)';

  @override
  String get serverLockedHint =>
      'Server terkunci: pindah otomatis ke server lain dimatikan sampai kamu pilih \"Otomatis\" lagi.';

  @override
  String get errorSheetTitle => 'Terjadi kesalahan';

  @override
  String get errorSheetOk => 'Mengerti';

  @override
  String get errorSheetClose => 'Tutup';

  @override
  String get errorSheetRetry => 'Coba lagi';

  @override
  String get offlineBanner =>
      'Kamu lagi offline. Kamus tetap bisa dipakai dari data lokal.';

  @override
  String get lemmaLocalModeChip => 'Mode offline';

  @override
  String get lemmaDatasetGroup => 'Kamus lokal';

  @override
  String lemmaDatasetVersion(int version) {
    return 'Versi kamus lokal v$version';
  }

  @override
  String get lemmaDatasetVersionUnknown => 'Versi kamus lokal belum terpasang';

  @override
  String get lemmaDatasetUpdate => 'Perbarui kamus';

  @override
  String get lemmaDatasetUpdating => 'Memperbarui…';

  @override
  String get lemmaDatasetUpdated => 'Kamus lokal diperbarui';

  @override
  String get lemmaDatasetAlreadyLatest => 'Kamus lokal sudah versi terbaru';

  @override
  String get lemmaDatasetNeedInternet =>
      'Butuh internet untuk memperbarui kamus';

  @override
  String get lemmaDatasetUpdateFailed =>
      'Gagal memperbarui kamus. Coba lagi nanti.';

  @override
  String get lemmaDatasetHashFailed =>
      'File kamus rusak atau tidak cocok. Versi lama tetap dipakai.';

  @override
  String get lemmaDatasetAppUpdateRequired =>
      'Perbarui aplikasi dulu supaya bisa pakai kamus ini';

  @override
  String get lemmaDatasetIncompatible =>
      'Skema kamus tidak didukung aplikasi ini';

  @override
  String get lemmaSocialNeedsInternet =>
      'Komentar tidak tersedia di mode offline';

  @override
  String routerNotFound(String error) {
    return 'Halaman tidak ditemukan: $error';
  }

  @override
  String get aboutTitle => 'Tentang';

  @override
  String get aboutTagline => 'Platform digital bahasa dan budaya Sambas';

  @override
  String aboutVersion(String version) {
    return 'Versi $version';
  }

  @override
  String get splashTagline => 'Rumah Digital Bahasa & Budaya Sambas';

  @override
  String get splashSupportedBy => 'Didukung oleh';

  @override
  String get aboutWhatTitle => 'Apa itu SambasKu?';

  @override
  String get aboutWhatBody =>
      'Platform digital untuk belajar bahasa dan budaya Sambas. Kamu bisa mengenal dan mengeksplorasi Sambas lewat kosakata, tempat, kuliner, acara, komunitas, dan konten yang dirawat bersama warga.';

  @override
  String get aboutSponsorTitle => 'Sponsor & Tim Kami';

  @override
  String get aboutSponsorBody =>
      'Para pendukung operasional dan orang-orang yang merawat platform ini.';

  @override
  String get aboutSponsorAction => 'Lihat Sponsor & Tim Kami';

  @override
  String get aboutSourceTitle => 'Kode Sumber & Organisasi';

  @override
  String get aboutSourceBody =>
      'SambasKu adalah proyek open source. Kode sumbernya dirilis dengan lisensi GPLv3, jadi kamu bebas mempelajari, mengubah, dan membagikannya sesuai ketentuan lisensi. Konten dan datanya dirilis dengan lisensi CC BY-SA 4.0, jadi wajib mencantumkan sumber dan membagikan hasilnya dengan lisensi yang sama. Di GitHub juga ada profil organisasi, cara ikut serta, info sponsor, dan saluran komunitas.';

  @override
  String get aboutSourceAction => 'Buka di GitHub';

  @override
  String get aboutOssTitle => 'Pustaka sumber terbuka';

  @override
  String get aboutOssBody =>
      'Daftar pustaka langsung di pubspec.yaml beserta lisensi sumber terbukanya.';

  @override
  String get aboutOssAction => 'Lihat daftar pustaka';

  @override
  String get aboutOssListTitle => 'Pustaka sumber terbuka';

  @override
  String get aboutOssEmpty => 'Daftar pustaka belum tersedia.';

  @override
  String get aboutOssLoading => 'Memuat daftar pustaka';

  @override
  String get aboutOssUnknown => 'Lisensi sumber terbuka';

  @override
  String get aboutSponsorshipTitle => 'Sponsor & Tim Kami';

  @override
  String get aboutTabSponsors => 'Sponsor & Mitra';

  @override
  String get aboutTabTeam => 'Tim Kami';

  @override
  String get aboutChipTeam => 'Tim';

  @override
  String get aboutChipVerifiers => 'Verifikator';

  @override
  String get aboutChipContributors => 'Warga';

  @override
  String get aboutTeamChipEmpty => 'Belum ada data di sini.';

  @override
  String get aboutTeamSectionBody =>
      'Anggota yang merawat SambasKu - produk, data, dan komunitas.';

  @override
  String get aboutVerifiersSectionBody =>
      'Memeriksa usulan warga supaya konten tetap akurat dan layak tayang.';

  @override
  String get aboutContributorsSectionBody =>
      'Mengusulkan kata, perbaikan, dan rekaman suara. Entri tayang setelah diverifikasi.';

  @override
  String get aboutSupportTitle => 'Ingin ikut mendukung?';

  @override
  String get aboutSupportBody =>
      'Dukungan bisa lewat GitHub Sponsors atau Saweria. Detail kerja sama ada di profil organisasi kami di GitHub.';

  @override
  String get aboutTogetherTitle => 'Bersama warga Sambas';

  @override
  String get aboutTogetherBody =>
      'Platform ini dirawat orang-orang yang mengusulkan konten, memeriksa entri, dan merekam pelafalan.';

  @override
  String get aboutContributorsTitle => 'Warga';

  @override
  String get aboutContributorsBody =>
      'Mengusulkan kata, perbaikan, dan merekam cara mengucapkan supaya bisa didengar. Entri tayang setelah verifikasi.';

  @override
  String get aboutVerifiersTitle => 'Verifikator';

  @override
  String get aboutVerifiersBody => 'Memeriksa usulan sebelum tayang.';

  @override
  String get aboutSponsorsSectionTitle => 'Sponsor & Mitra';

  @override
  String get aboutSponsorsTooltip =>
      'Sponsor: pemberi dana atau barang untuk biaya operasional (domain, server, honorarium). Mitra: rekan kerja sama yang berkontribusi dana, tenaga, materi, atau data. Nama semua pendukung kami cantumkan sebagai apresiasi atas dukungannya.';

  @override
  String get aboutSponsorsHeroSubtitle =>
      'Yang mendukung operasional SambasKu.';

  @override
  String get aboutSponsorsHeroSemantics =>
      'Ilustrasi sponsor dan mitra SambasKu';

  @override
  String get aboutSponsorsEmptyTitle => 'Belum ada sponsor untuk saat ini';

  @override
  String get aboutSponsorsCtaTitle => 'Ingin mendukung SambasKu?';

  @override
  String get aboutSponsorsCtaBody =>
      'Kenali peluang kerja sama dan berbagai bentuk dukungan yang bisa kamu berikan.';

  @override
  String get aboutSponsorsCtaAction => 'Lihat peluang kerja sama';

  @override
  String get aboutSponsorshipFormTitle => 'Sponsorship';

  @override
  String get aboutSponsorshipFormComingSoon =>
      'Konten akan segera hadir. Nanti di sini ada penawaran dan manfaat yang kamu dapat.';

  @override
  String get aboutTeamHeroSubtitle => 'Orang-orang yang merawat SambasKu.';

  @override
  String get aboutTeamHeroSemantics => 'Ilustrasi tim yang merawat SambasKu';

  @override
  String get aboutTeamCoreTitle => 'Inti Tim';

  @override
  String get aboutContributorsLoadMore => 'Muat lebih banyak';

  @override
  String get aboutOpenWebsiteFailed => 'Tidak bisa membuka website';

  @override
  String get aboutOpenWebsiteTooltip => 'Buka website';

  @override
  String get aboutOpenEmailFailed => 'Tidak bisa membuka aplikasi email';

  @override
  String get aboutContributeWhoTitle => 'Siapa yang bisa terlibat';

  @override
  String get aboutContributeWhoIntro =>
      'Kami terbuka untuk banyak keahlian. Kalau minatmu ada di daftar ini - atau dekat dengannya - ceritakan lewat email di bawah.';

  @override
  String get aboutContributeSectorCultureTitle => 'Penggiat budaya';

  @override
  String get aboutContributeSectorCultureBody =>
      'Adat, seni, sejarah lokal, dan praktik budaya Sambas.';

  @override
  String get aboutContributeSectorLanguageTitle => 'Bahasa';

  @override
  String get aboutContributeSectorLanguageBody =>
      'Penutur, peneliti, atau pengajar bahasa Sambas dan padanan.';

  @override
  String get aboutContributeSectorProgrammerTitle => 'Programmer';

  @override
  String get aboutContributeSectorProgrammerBody =>
      'Mobile, web, API, infrastruktur, dan tooling open source.';

  @override
  String get aboutContributeSectorDataTitle => 'Data analis';

  @override
  String get aboutContributeSectorDataBody =>
      'Kualitas data kamus, struktur entri, dan insight dari aktivitas warga.';

  @override
  String get aboutContributeSectorDesignTitle => 'Designer';

  @override
  String get aboutContributeSectorDesignBody =>
      'UI/UX, ilustrasi, identitas visual, dan aset share.';

  @override
  String get aboutContributeSectorWritingTitle => 'Penulis & editorial';

  @override
  String get aboutContributeSectorWritingBody =>
      'Salinan UI, ensiklopedia, panduan kontribusi, dan review teks.';

  @override
  String get aboutContributeSectorMediaTitle => 'Foto, audio & dokumentasi';

  @override
  String get aboutContributeSectorMediaBody =>
      'Foto lapangan, rekaman ucapan, video singkat, dan arsip visual.';

  @override
  String get aboutContributeSectorCommunityTitle => 'Komunitas & relawan';

  @override
  String get aboutContributeSectorCommunityBody =>
      'Fasilitasi warga, acare, kemitraan, dan penyebaran SambasKu.';

  @override
  String get aboutContributeSectorMapTitle => 'Pemetaan & tempat';

  @override
  String get aboutContributeSectorMapBody =>
      'Peta wisata, usaha, kuliner, dan data wilayah Sambas.';

  @override
  String get aboutContributeWhoEntryAction => 'Lihat peluang';

  @override
  String get aboutTeamCtaTitle => 'Tertarik untuk ikut berkontribusi?';

  @override
  String get aboutTeamCtaBody =>
      'Ceritakan sedikit tentang dirimu dan hal yang ingin kamu bagikan bersama kami.';

  @override
  String get aboutTeamCtaAction => 'Kirim email';

  @override
  String get aboutTeamCtaEmail => 'mail@sambasku.com';

  @override
  String get aboutVerifierCtaTitle => 'Mau jadi verifikator?';

  @override
  String get aboutVerifierCtaBody =>
      'Bantu periksa usulan warga supaya konten tetap akurat. Ajukan diri lewat formulir singkat.';

  @override
  String get aboutVerifierCtaAction => 'Ajukan diri';

  @override
  String updateAvailableTitle(String version) {
    return 'Versi $version sudah tersedia';
  }

  @override
  String get updateAvailableBody =>
      'Update biar dapat fitur terbaru dan perbaikan bug ya.';

  @override
  String get updateNow => 'Update sekarang';

  @override
  String get updateLater => 'Nanti';

  @override
  String get reportBugTitle => 'Laporkan Masalah';

  @override
  String get reportBugGuestAnonymous => 'Laporan kamu dikirim sebagai Anonim';

  @override
  String get reportBugGuestLoginHint =>
      'Login untuk bisa melampirkan screenshot';

  @override
  String get reportBugDescriptionLabel => 'Keterangan';

  @override
  String get reportBugDescriptionHint =>
      'Ceritakan apa yang terjadi, langkah reproduksi, dan yang kamu harapkan';

  @override
  String get reportBugAttachmentsLabel => 'Lampiran (opsional, maks 4)';

  @override
  String get reportBugSubmit => 'Kirim';

  @override
  String get reportBugSubmitting => 'Mengirim...';

  @override
  String get reportBugThanks => 'Terima kasih, laporan kamu sudah kami terima';

  @override
  String get reportBugWaitUpload => 'Tunggu upload gambar selesai';

  @override
  String get reportBugAllImagesFailedTitle => 'Semua gambar gagal';

  @override
  String get reportBugAllImagesFailedBody =>
      'Keterangan tetap bisa dikirim tanpa lampiran. Lanjutkan?';

  @override
  String get reportBugImagesUnavailableTitle => 'Gambar tidak bisa diunggah';

  @override
  String get reportBugImagesUnavailableBody =>
      'Penyimpanan gambar sedang tidak tersedia. Kirim laporan tanpa lampiran?';

  @override
  String get reportBugSendWithoutImages => 'Kirim tanpa gambar';

  @override
  String get reportBugCancel => 'Batal';

  @override
  String get reportBugGenericError => 'Terjadi kesalahan, coba lagi';

  @override
  String get reportBugTimeout =>
      'Server lama merespons. Coba lagi dalam beberapa saat.';

  @override
  String get reportBugConnectionError =>
      'Gagal terhubung ke server. Coba lagi dalam beberapa saat.';

  @override
  String reportBugRateLimited(String message, String seconds) {
    return '$message Coba lagi dalam $seconds detik.';
  }

  @override
  String get reportEntryTitle => 'Laporkan entri';

  @override
  String get reportPhotoTitle => 'Laporkan foto';

  @override
  String get reportMeaningTitle => 'Laporkan makna';

  @override
  String get reportEntryBody =>
      'Untuk entri yang tidak layak tayang. Perbaikan isi tetap lewat Usulkan perubahan.';

  @override
  String get reportPhotoBody =>
      'Laporkan foto ini ke tim Sambasku untuk ditinjau.';

  @override
  String get reportMeaningBody =>
      'Laporkan makna yang kurang sesuai. Tim verifikator akan meninjau.';

  @override
  String get reportReasonNotSambas => 'Bukan kosakata Sambas';

  @override
  String get reportReasonInaccurate => 'Arti atau ejaan salah';

  @override
  String get reportReasonDuplicate => 'Duplikat entri lain';

  @override
  String get reportReasonInappropriate => 'Tidak pantas';

  @override
  String get reportReasonVulgar => 'Kata kasar/vulgar';

  @override
  String get reportReasonSpam => 'Spam';

  @override
  String get reportReasonOther => 'Lainnya';

  @override
  String get reportImageViolence => 'Foto berisi kekerasan';

  @override
  String get reportImageSexual => 'Foto berisi konten seksual';

  @override
  String get reportImageInappropriate => 'Foto tidak pantas';

  @override
  String get reportNoteRequiredToast => 'Catatan wajib diisi untuk alasan ini';

  @override
  String reportNoteWithChip(String chip, String note) {
    return '$chip. Catatan: $note';
  }

  @override
  String get reportNoteLabelRequired => 'Catatan wajib';

  @override
  String get reportNoteLabelOptional => 'Catatan (opsional)';

  @override
  String get reportSubmit => 'Kirim laporan';

  @override
  String get reportSubmitting => 'Mengirim...';

  @override
  String get reportPantunAction => 'Laporke';

  @override
  String get reportPantunTitle => 'Laporke pantun';

  @override
  String get reportPantunSubtitle =>
      'Laporanmu ditinjau tim Sambasku. Pantun tetap tayang sampai diputuskan.';

  @override
  String get reportPantunInappropriate => 'Tidak pantas';

  @override
  String get reportPantunSexual => 'Konten seksual';

  @override
  String get reportPantunHarassment => 'Pelecehan atau perundungan';

  @override
  String get reportPantunHateSpeech => 'Ujaran kebencian';

  @override
  String get reportPantunSpam => 'Spam';

  @override
  String get reportPantunNotAPantun => 'Bukan pantun / rekaman acak';

  @override
  String get reportPantunOther => 'Lainnya';

  @override
  String get reportPantunSent => 'Terima kasih, laporanmu sudah kami terima';

  @override
  String get reportPantunLoginFirst => 'Masuk dulu ya untuk melaporkan pantun';

  @override
  String get searchMissTitle => 'Dicari warga';

  @override
  String get searchMissHint =>
      'Pilih kata yang warga cari tapi belum ada, nanti form usulannya terbuka.';

  @override
  String get searchMissHeroSubtitle =>
      'Kata-kata yang dicari warga tapi belum ada di kamus.';

  @override
  String get searchMissHeroSemantics =>
      'Ilustrasi anak bingung mencari kata di ponsel dan tidak ketemu';

  @override
  String get searchMissLoadFailed => 'Gagal memuat daftar pencarian';

  @override
  String get searchMissEmpty =>
      'Belum ada kata yang dicari warga. Coba lagi dalam beberapa saat, atau usulkan kata baru dari menu di atas.';

  @override
  String get searchMissDirectionIdToSbs => 'Indonesia → Sambas';

  @override
  String get searchMissDirectionSbsToId => 'Sambas → Indonesia';

  @override
  String searchMissHitCount(String count) {
    return '$count× dicari';
  }

  @override
  String get voteLoginPrompt => 'Masuk dulu untuk memberi vote';

  @override
  String get voteTrustProgressLabel => 'Menuju verifikasi warga';

  @override
  String get voteTrustProgressInfo =>
      'Bar kiri hijau (setuju) vs kanan merah (kurang setuju), saling merebut proporsi suara. Terverifikasi otomatis bila net minimal +5 dari sedikitnya 5 pemilih; ditolak otomatis bila net maksimal -5 dari sedikitnya 5 pemilih.';

  @override
  String get voteTrustProgressInfoSemantics => 'Info verifikasi warga';

  @override
  String get notificationTypeMeaningAutoVerified => 'Makna terverifikasi warga';

  @override
  String get notificationTypeMeaningNeedsReview => 'Makna perlu ditinjau';

  @override
  String get activityVoteDeckSuggestWord => 'Usul kata baru';

  @override
  String get voteDeckLoginPrompt => 'Masuk dulu untuk menilai kata';

  @override
  String get voteDeckLoginCta => 'Masuk';

  @override
  String get voteDeckHelper => 'Bantu nilai agar arti kata lebih akurat';

  @override
  String voteDeckRemaining(String count, String more) {
    return 'sisa\n$count$more';
  }

  @override
  String voteDeckRemainingInline(String count, String more) {
    return 'sisa $count$more';
  }

  @override
  String get voteDeckSubmitFailed => 'Gagal menyimpan penilaian';

  @override
  String get voteDeckSessionEnded => 'Sesi berakhir. Silakan masuk kembali.';

  @override
  String get voteDeckLoadFailed =>
      'Gagal memuat antrean penilaian. Ketuk refresh di atas untuk coba lagi.';

  @override
  String get voteDeckEmpty =>
      'Antrean kosakata voting saat ini sedang kosong. Terima kasih sudah membantu meningkatkan kualitas lemma di SambasKu.';

  @override
  String get voteDeckSavedFromDetail => 'Penilaian dari detail tersimpan';

  @override
  String get voteDeckOpenDetail => 'Buka detail lemma';

  @override
  String get voteDeckRewound => 'Kartu sebelumnya dikembalikan.';

  @override
  String get voteDeckFix => 'Perbaiki';

  @override
  String get voteDeckFixSemantics => 'Perbaiki kata ini';

  @override
  String get voteDeckProcessing => 'Memproses…';

  @override
  String get voteDeckRewindSemantics => 'Kembali ke kartu sebelumnya';

  @override
  String get voteDeckSkip => 'Lewati';

  @override
  String get voteDeckDisagree => 'Perlu dicek ulang';

  @override
  String get voteDeckAgree => 'Sudah pas';

  @override
  String get voteSemanticsUpvote => 'Upvote';

  @override
  String get voteSemanticsDownvote => 'Downvote';

  @override
  String get voteSeeVoters => 'Lihat';

  @override
  String get voteSeeVotersSemantics => 'Lihat yang menilai';

  @override
  String get voteVotersTitle => 'Yang menilai';

  @override
  String get voteVotersEmpty => 'Belum ada yang menilai.';

  @override
  String get voteVotersLoadFailed => 'Gagal memuat yang menilai. Coba lagi.';

  @override
  String get voteVotersRetry => 'Coba lagi';

  @override
  String get voteVotersLoadMore => 'Muat lagi';

  @override
  String voteMeaningOrder(int order, int count) {
    final intl.NumberFormat orderNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String orderString = orderNumberFormat.format(order);
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Makna ke-$orderString dari $countString';
  }

  @override
  String get voteEntryType => 'Jenis entri';

  @override
  String get voteDeckWordClass => 'Kelas kata';

  @override
  String get voteDeckWordClassUnset => 'Atur kelas';

  @override
  String get voteDeckWordClassReason => 'Ubah kelas kata';

  @override
  String get voteDeckWordClassLoadFailed => 'Gagal memuat kelas kata';

  @override
  String get voteDeckWordClassSubmitFailed =>
      'Gagal mengirim usulan kelas kata. Coba lagi dalam beberapa saat.';

  @override
  String get commentLoginPrompt => 'Masuk dulu untuk berkomentar';

  @override
  String get commentLoginComposerPrompt => 'Masuk untuk menulis komentar';

  @override
  String get commentSent => 'Komentar terkirim';

  @override
  String get commentAddPhoto => 'Foto';

  @override
  String get commentAddSticker => 'Stiker';

  @override
  String get commentRemoveSticker => 'Lepas stiker';

  @override
  String get commentPhotoPending => 'Foto menunggu pengecekan';

  @override
  String get commentPhotoCheckedNote => 'Foto sedang dicek tim kami';

  @override
  String get commentPhotoUploadFailed => 'Gagal mengunggah foto';

  @override
  String get commentPhotoUploading => 'Mengunggah foto…';

  @override
  String get commentRemovePhoto => 'Hapus foto';

  @override
  String get commentBodyOrPhotoRequired =>
      'Komentar, foto, atau stiker wajib diisi';

  @override
  String get commentRecordTitle => 'Rekam komentar suara';

  @override
  String get commentRecordBody =>
      'Maksimal 60 detik. Caption teks bisa ditambahkan di kolom sebelum merekam.';

  @override
  String get commentRecordSubmit => 'Kirim rekaman';

  @override
  String get commentDeleteTitle => 'Hapus komentar?';

  @override
  String get commentDeleteBody =>
      'Komentar akan ditandai sebagai dihapus oleh penulis.';

  @override
  String get commentDeleteConfirm => 'Hapus';

  @override
  String get commentDeleteCancel => 'Batal';

  @override
  String get commentDeleted => 'Komentar dihapus';

  @override
  String get commentEdited => 'Diedit';

  @override
  String get commentEdit => 'Sunting komentar';

  @override
  String get commentEditTitle => 'Sunting komentar';

  @override
  String get commentEditSave => 'Simpan';

  @override
  String get commentEditSuccess => 'Komentar diperbarui';

  @override
  String get commentEditEmpty => 'Komentar tidak boleh kosong';

  @override
  String get commentEditFailed => 'Gagal menyunting komentar';

  @override
  String get commentEditHistoryTitle => 'Riwayat sunting';

  @override
  String get commentEditHistoryFailed => 'Gagal memuat riwayat sunting';

  @override
  String get threadEditHistoryEmpty => 'Belum ada riwayat sunting.';

  @override
  String get threadEditHistoryUnknownTime => 'Waktu tidak diketahui';

  @override
  String get discussionReplyEditTitle => 'Sunting balasan';

  @override
  String get discussionReplyEditSave => 'Simpan';

  @override
  String get discussionReplyEditSuccess => 'Balasan diperbarui';

  @override
  String get discussionReplyEditEmpty => 'Balasan tidak boleh kosong';

  @override
  String get discussionReplyEditFailed => 'Gagal menyunting balasan';

  @override
  String get discussionReplyEditIncomplete => 'Data balasan tidak lengkap';

  @override
  String get discussionReplyEditHistoryTitle => 'Riwayat sunting balasan';

  @override
  String get discussionReplyEditHistoryFailed =>
      'Gagal memuat riwayat sunting balasan';

  @override
  String get discussionReplyEditHistoryIncomplete =>
      'Riwayat sunting tidak lengkap';

  @override
  String get pantunReplyEdit => 'Sunting balasan';

  @override
  String get pantunReplyEditTitle => 'Sunting balasan pantun';

  @override
  String get pantunReplyEditSave => 'Simpan';

  @override
  String get pantunReplyEditSuccess => 'Balasan pantun diperbarui';

  @override
  String get pantunReplyEditIncomplete => 'Data balasan tidak lengkap';

  @override
  String get pantunReplyEditHistoryTitle => 'Riwayat sunting balasan pantun';

  @override
  String get pantunReplyEditHistoryIncomplete =>
      'Riwayat sunting tidak lengkap';

  @override
  String get pantunReplyEditLine1 => 'Baris 1 (pembayang)';

  @override
  String get pantunReplyEditLine2 => 'Baris 2 (pembayang)';

  @override
  String get pantunReplyEditLine3 => 'Baris 3 (isi)';

  @override
  String get pantunReplyEditLine4 => 'Baris 4 (isi)';

  @override
  String commentSectionTitle(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Komentar ($countString)';
  }

  @override
  String get commentLoadFailed => 'Gagal memuat komentar';

  @override
  String get commentLoadRetry => 'Coba lagi untuk memuat komentar.';

  @override
  String get commentEmpty => 'Belum ada komentar.';

  @override
  String get commentTakenDownModerator => 'dihapus moderator';

  @override
  String get commentDeletedByAuthor => 'dihapus penulis';

  @override
  String get commentLoading => 'Memuat...';

  @override
  String get commentLoadMore => 'Muat lainnya';

  @override
  String get commentMentionSearching => 'Mencari pengguna...';

  @override
  String get commentSkeletonUsername => 'username';

  @override
  String get commentSkeletonName => 'Nama Pengguna';

  @override
  String get commentSkeletonBody => 'Cuplikan komentar contoh untuk skeleton.';

  @override
  String get commentSkeletonDate => 'baru saja';

  @override
  String get shareStockUnavailable =>
      'Latar stok tidak tersedia. Pakai tanpa latar, galeri, kamera, atau gambar kata.';

  @override
  String get sharePhoto => 'Foto';

  @override
  String get shareVideo => 'Video';

  @override
  String get shareCameraFailed => 'Gagal membuka kamera';

  @override
  String get shareGalleryPickFailed => 'Gagal memilih dari galeri';

  @override
  String get shareVideoFallbackShared =>
      'Video tidak bisa diekspor. Dibagikan sebagai foto.';

  @override
  String get shareVideoFallbackSaved =>
      'Video tidak bisa diekspor. Disimpan sebagai foto.';

  @override
  String shareFailed(String error) {
    return 'Gagal membagikan: $error';
  }

  @override
  String get shareSavedToGallery => 'Tersimpan di galeri';

  @override
  String shareSaveFailed(String error) {
    return 'Gagal menyimpan: $error';
  }

  @override
  String get shareSheetTitle => 'Bagikan kartu';

  @override
  String get shareAdjustPosition => 'Atur posisi';

  @override
  String get shareAdjustHintPannable => 'Geser teks atau crop gambar / video';

  @override
  String get shareAdjustHintFixed => 'Buka fullscreen untuk geser / putar teks';

  @override
  String get shareSectionBackdrop => 'Latar';

  @override
  String get shareChipNoBackdrop => 'Tanpa\nlatar';

  @override
  String get shareChipExplorer => 'Explorer';

  @override
  String get shareChipGallery => 'Galeri';

  @override
  String get shareChipCamera => 'Kamera';

  @override
  String get shareChipWord => 'Kata';

  @override
  String get shareThumbHint =>
      'Tahan thumb untuk preview fullscreen · Explorer untuk cari gambar atau video';

  @override
  String get shareSectionStyle => 'Gaya';

  @override
  String get shareSectionRatio => 'Rasio';

  @override
  String get shareSectionMeaning => 'Makna';

  @override
  String get shareMeaningAll => 'Semua';

  @override
  String shareMeaningNth(int n) {
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return 'Makna $nString';
  }

  @override
  String get shareSectionEditor => 'Editor';

  @override
  String get shareSectionFont => 'Font';

  @override
  String get shareLabelColor => 'Warna';

  @override
  String get shareLabelGradient => 'Gradasi';

  @override
  String get shareLemmaSize => 'Ukuran lemma';

  @override
  String get shareBodySize => 'Ukuran teks deskripsi';

  @override
  String get shareOverlayThickness => 'Ketebalan overlay';

  @override
  String get shareShowWordClass => 'Tampilkan kelas kata';

  @override
  String get shareShowTranslation => 'Tampilkan terjemahan';

  @override
  String get shareShowDefinition => 'Tampilkan definisi';

  @override
  String get shareShowExample => 'Tampilkan contoh kalimat';

  @override
  String get shareWatermarkRequired =>
      'Watermark SambasKu (wajib untuk foto Creative Commons)';

  @override
  String get shareWatermarkToggle => 'Tampilkan watermark SambasKu';

  @override
  String get shareSave => 'Simpan';

  @override
  String get shareShare => 'Bagikan';

  @override
  String get sharePreviewCardTitle => 'Preview kartu';

  @override
  String get shareLayoutEditorTitle => 'Atur posisi';

  @override
  String get shareCancel => 'Batal';

  @override
  String get shareDone => 'Selesai';

  @override
  String get shareLayoutHintPannable =>
      'Ketuk teks untuk menggesernya. Area kosong menggeser gambar. Garis putus-putus = tengah.';

  @override
  String get shareLayoutHintFixed =>
      'Ketuk teks berborder untuk menggeser. Garis putus-putus = tengah.';

  @override
  String shareRotateLabel(String label) {
    return 'Rotasi $label';
  }

  @override
  String get shareDragToCrop =>
      'Geser di kartu untuk mengatur crop gambar atau video';

  @override
  String get sharePickBackdropOrText =>
      'Pilih Latar untuk geser gambar, atau ketuk teks untuk rotasi';

  @override
  String get sharePickTextElement =>
      'Pilih elemen teks di kartu untuk mengatur rotasi';

  @override
  String get shareResetPosition => 'Reset posisi';

  @override
  String get shareExplorerTitle => 'Media Explorer';

  @override
  String get shareTabImages => 'Gambar';

  @override
  String get shareTabVideos => 'Video';

  @override
  String get shareSearchVideosHint => 'Cari video…';

  @override
  String get shareSearchImagesHint => 'Cari gambar…';

  @override
  String get shareSearchCta => 'Cari';

  @override
  String get sharePopular => 'Populer';

  @override
  String shareSearchResult(String query) {
    return 'Hasil: $query';
  }

  @override
  String get shareBackdropUnavailable =>
      'Latar tidak tersedia. Coba lagi dalam beberapa saat.';

  @override
  String get shareNoResults => 'Tidak ada hasil.';

  @override
  String shareVideoBadge(String provider) {
    return '$provider video';
  }

  @override
  String get shareSolidColorTitle => 'Warna polos';

  @override
  String get shareHexLabel => 'Hex';

  @override
  String get shareApply => 'Pakai';

  @override
  String get shareTemplateFull => 'Penuh';

  @override
  String get shareTemplateEditorial => 'Editorial';

  @override
  String get shareTemplatePoster => 'Poster';

  @override
  String get shareTemplateFrame => 'Bingkai';

  @override
  String get shareTemplateSide => 'Sisi';

  @override
  String get shareTemplateGlass => 'Kaca';

  @override
  String get shareTemplateQuote => 'Kutipan';

  @override
  String get shareTemplateCard => 'Kartu';

  @override
  String get shareFontClassic => 'Klasik';

  @override
  String get shareFontEditorial => 'Editorial';

  @override
  String get shareFontModern => 'Modern';

  @override
  String get shareElementLemma => 'Lemma';

  @override
  String get shareElementTranslation => 'Terjemahan';

  @override
  String get shareElementDefinition => 'Definisi';

  @override
  String get shareElementExample => 'Contoh';

  @override
  String get shareElementWordClass => 'Kelas kata';

  @override
  String get suggestCategoryChangeMeaning => 'Ubah makna';

  @override
  String get suggestCategoryChangeMeaningDesc =>
      'Perbaiki definisi atau terjemahan';

  @override
  String get suggestCategoryChangeWordClass => 'Ubah kelas kata';

  @override
  String get suggestCategoryChangeWordClassDesc =>
      'Nomina, verba, adjektiva, dsb.';

  @override
  String get suggestCategoryChangeWordType => 'Ubah jenis entri';

  @override
  String get suggestCategoryChangeWordTypeDesc =>
      'Kata, idiom, peribahasa, atau ungkapan';

  @override
  String get suggestWordTypeLabel => 'Jenis entri';

  @override
  String get suggestWordTypePicker => 'Pilih jenis entri';

  @override
  String get suggestCategoryAddMeaning => 'Tambah makna';

  @override
  String get suggestCategoryAddMeaningDesc => 'Arti lain dari kata ini';

  @override
  String get suggestCategoryAddExample => 'Tambah contoh';

  @override
  String get suggestCategoryAddExampleDesc => 'Contoh kalimat untuk satu makna';

  @override
  String get suggestCategoryAddPhoto => 'Tambah foto';

  @override
  String get suggestCategoryAddPhotoDesc => 'Foto yang menggambarkan kata ini';

  @override
  String get suggestCategoryChangePhoto => 'Ubah foto';

  @override
  String get suggestCategoryChangePhotoDesc =>
      'Hapus, ganti, atau pilih foto utama';

  @override
  String get suggestCategoryChangeExample => 'Ubah contoh';

  @override
  String get suggestCategoryChangeExampleDesc =>
      'Perbaiki typo atau arti contoh';

  @override
  String get suggestCategoryChangePronunciation => 'Ubah pelafalan';

  @override
  String get suggestCategoryChangePronunciationDesc => 'Perbaiki notasi IPA';

  @override
  String get suggestPickPronunciation => 'Pilih pelafalan yang mau diperbaiki';

  @override
  String get suggestPronunciationSelected => 'Pelafalan dipilih';

  @override
  String get suggestPronunciationFieldLabel => 'Pelafalan baru';

  @override
  String get dictLoginToChangePronunciation =>
      'Masuk dulu untuk mengusulkan perubahan pelafalan';

  @override
  String dictChangePronunciationSemantics(String value) {
    return 'Pelafalan $value. Ketuk untuk usulkan perubahan';
  }

  @override
  String get suggestPickExample => 'Pilih contoh yang mau diperbaiki';

  @override
  String get suggestExampleSelected => 'Contoh dipilih';

  @override
  String get suggestCategorySynonym => 'Sinonim';

  @override
  String get suggestCategorySynonymDesc => 'Kata lain yang artinya sama';

  @override
  String get suggestCategoryAntonym => 'Antonim';

  @override
  String get suggestCategoryAntonymDesc => 'Kata yang artinya berlawanan';

  @override
  String get suggestCategoryVariantOf => 'Variasi bentuk';

  @override
  String get suggestCategoryVariantOfDesc =>
      'Entri sendiri, variasi dari lemma lain';

  @override
  String get suggestCategoryNonstandardOf => 'Bentuk tidak baku';

  @override
  String get suggestCategoryNonstandardOfDesc =>
      'Entri sendiri, bentuk tidak baku dari lemma baku';

  @override
  String get suggestCategoryDerivedFrom => 'Kata turunan';

  @override
  String get suggestCategoryDerivedFromDesc => 'Diturunkan dari kata akar';

  @override
  String get suggestCategoryMeaningGroup => 'Kelompok makna';

  @override
  String get suggestCategoryMeaningGroupDesc =>
      'Kelompokkan kata yang bermakna sama';

  @override
  String get suggestCategorySpellingVariant => 'Variasi penulisan';

  @override
  String get suggestCategorySpellingVariantDesc =>
      'Ejaan lain, tetap di lemma ini';

  @override
  String get suggestCategoryChangeCategories => 'Ubah kategori';

  @override
  String get suggestCategoryChangeCategoriesDesc =>
      'Tambah atau hapus kategori topik';

  @override
  String get suggestCategoryChangeUsageLabels => 'Label register & peringatan';

  @override
  String get suggestCategoryChangeUsageLabelsDesc =>
      'Tandai kata kasar, seksual, atau diskriminatif. Memengaruhi beranda dan daftar A-Z.';

  @override
  String get suggestUsageLabelsSectionInfo =>
      'Pilih label yang sesuai. Kamu bisa menambah atau melepas penanda.';

  @override
  String get suggestCategoryPickHint => 'Pilih kategori topik';

  @override
  String get suggestCategoryNoneSelected => 'Belum ada kategori';

  @override
  String get suggestCategoryLemmaNotes => 'Lainnya';

  @override
  String get suggestCategoryLemmaNotesDesc => 'Ejaan lemma atau catatan';

  @override
  String get suggestEntryTileVerifierTitle => 'Perbaiki/lengkapi kata';

  @override
  String get suggestEntryTileVerifierSubtitle =>
      'Tambah makna, relasi, contoh, pelafalan - langsung terbit';

  @override
  String get suggestEntryTileContributorTitle => 'Usulkan perubahan';

  @override
  String get suggestEntryTileContributorSubtitle =>
      'Perbaikan kata yang sudah tayang menunggu persetujuan admin';

  @override
  String get suggestPreSubmitVerifierBanner =>
      'Ubah seperlunya. Perubahan langsung tayang.';

  @override
  String get suggestPreSubmitVerifierCta => 'Simpan perubahan';

  @override
  String get suggestPreSubmitVerifierCtaBusy => 'Menyimpan...';

  @override
  String get suggestPreSubmitContributorBanner =>
      'Ubah seperlunya. Admin meninjau sebelum tayang.';

  @override
  String get suggestPreSubmitContributorCta => 'Kirim Usulan';

  @override
  String get suggestPreSubmitContributorCtaBusy => 'Mengirim...';

  @override
  String get suggestSuccessThisWord => 'kata ini';

  @override
  String suggestSuccessApplied(String label) {
    return 'Perubahan langsung diterapkan pada \"$label\".';
  }

  @override
  String suggestSuccessQueued(String label) {
    return 'Usulan untuk \"$label\" masuk antrean. Isi yang sedang tayang belum berubah.';
  }

  @override
  String suggestSuccessPublishedPending(String label) {
    return 'Perubahan sudah tayang di \"$label\". Statusnya tetap menunggu pengecekan.';
  }

  @override
  String get suggestPickMeaning => 'Pilih makna';

  @override
  String get suggestUnexpectedError => 'Terjadi kesalahan';

  @override
  String suggestNothingChangedFor(String category) {
    return 'Belum ada yang diubah untuk $category.';
  }

  @override
  String get suggestNothingChanged => 'Belum ada perubahan';

  @override
  String get suggestExampleFirst => 'Contoh kalimatnya diisi dulu ya';

  @override
  String get suggestExamplePublishedToast => 'Contoh kalimat sudah tayang.';

  @override
  String get suggestExampleQueuedToast =>
      'Contoh kalimat masuk antrean pengecekan.';

  @override
  String get suggestSubmitFailed =>
      'Gagal mengirim usulan. Coba lagi dalam beberapa saat.';

  @override
  String get suggestReviewForm => 'Periksa lagi isian';

  @override
  String get suggestStillPendingTitle => 'Usulan masih menunggu';

  @override
  String get suggestSuggestChangeCta => 'Usulkan Perubahan';

  @override
  String get suggestLoginPrompt => 'Masuk dulu untuk mengusulkan';

  @override
  String get suggestSendExample => 'Kirim contoh';

  @override
  String get suggestWhatToChange => 'Apa yang ingin diubah?';

  @override
  String get suggestChangeTypeSemantics => 'Ketuk untuk ganti jenis usulan';

  @override
  String suggestEditingLemmaSemantics(String lemma) {
    return 'Mengubah kata $lemma';
  }

  @override
  String get suggestMeaningSection => 'Makna';

  @override
  String get suggestReasonLabel => 'Alasan (opsional)';

  @override
  String get suggestReasonHint => 'Contoh: sumber, penutur asli, atau KBBI';

  @override
  String suggestExampleSection(String lemma) {
    return 'Contoh kalimat ($lemma)';
  }

  @override
  String get suggestExampleLangHint => 'Kalimat dalam bahasa Sambas';

  @override
  String get suggestExampleTranslationLabel => 'Artinya (opsional)';

  @override
  String get suggestExampleTranslationHint => 'Terjemahan bahasa Indonesia';

  @override
  String get suggestExistingPhotos => 'Foto yang ada';

  @override
  String get suggestReplacementPhotos => 'Foto pengganti (opsional)';

  @override
  String get suggestReplacementPhotosHint =>
      'Tambahkan bila foto yang dihapus perlu diganti.';

  @override
  String get suggestDerivedFromLabel => 'akar kata';

  @override
  String get suggestReferenceLabel => 'kata rujukan';

  @override
  String suggestAddRelation(String category) {
    return 'Tambah $category';
  }

  @override
  String get suggestRelationPickHint =>
      'Cari lemma yang sudah ada lewat bottomsheet, atau pakai lemma baru dari hasil cari';

  @override
  String get lemmaSearchSheetTitle => 'Pilih lemma';

  @override
  String get lemmaSearchSheetIntro =>
      'Ketik minimal 2 huruf, lalu pilih dari daftar.';

  @override
  String get lemmaSearchSheetHint => 'Cari lemma…';

  @override
  String get lemmaSearchSheetPrompt =>
      'Mulai ketik untuk mencari lemma di kamus';

  @override
  String get lemmaSearchSheetEmpty =>
      'Tidak ada lemma yang cocok. Coba ejaan lain, atau pakai lemma baru di bawah.';

  @override
  String lemmaSearchSheetCount(int count) {
    return '$count hasil';
  }

  @override
  String lemmaSearchSheetUseNew(String lemma) {
    return 'Pakai \"$lemma\" sebagai lemma baru';
  }

  @override
  String get lemmaPickerPickButton => 'Pilih lemma';

  @override
  String get lemmaPickerAddAnother => 'Tambah lemma lain';

  @override
  String suggestDerivedHint(String target) {
    return 'Kata ini diturunkan dari $target di atas';
  }

  @override
  String get suggestVariantOfHint =>
      'Kata ini variasi/bentuk lain dari kata di atas';

  @override
  String get suggestNonstandardOfHint =>
      'Kata ini bentuk tidak baku dari kata baku di atas';

  @override
  String get suggestDerivedExample =>
      'Contoh: \"teijolor\" diturunkan dari \"jolor\".';

  @override
  String get suggestVariantExample =>
      'Contoh: \"tekpalat\" variasi dari \"taek palat\".';

  @override
  String get suggestNonstandardExample =>
      'Contoh: \"parrai\" bentuk tidak baku dari \"parai\".';

  @override
  String suggestRemoveRelation(String category) {
    return 'Hapus $category yang ada';
  }

  @override
  String get suggestNewGroupName => 'Nama kelompok baru';

  @override
  String get suggestNewGroupNameHint => 'Contoh: kenapa';

  @override
  String get suggestOtherMembers => 'Anggota lain';

  @override
  String get suggestGroupExplainer =>
      'Kelompok menghimpun kata bermakna sama. Kata ini otomatis jadi anggota.';

  @override
  String get suggestGroupExample =>
      'Contoh: \"ngape\", \"jape\", \"jope\" = kelompok \"kenapa\".';

  @override
  String get suggestGroupSeparateNote =>
      'Kata tetap jadi entri terpisah - kelompok hanya mengelompokkan.';

  @override
  String get suggestLeaveGroup => 'Keluar dari kelompok';

  @override
  String get suggestAddVariant => 'Tambah variasi';

  @override
  String get suggestAddVariantHint =>
      'Contoh: kate, katee (pisahkan dengan koma)';

  @override
  String get suggestRemoveVariant => 'Hapus variasi yang ada';

  @override
  String get suggestLemmaLabel => 'Lemma';

  @override
  String get suggestNotesLabel => 'Catatan';

  @override
  String get suggestNotesHint => 'Asal kata, pemakaian, atau keterangan lain';

  @override
  String get suggestTranslationField => 'Terjemahan Indonesia';

  @override
  String get suggestTranslationHint =>
      'Satu kata/frasa setara dengan lemma. Contoh: \"makan\". Beda dari definisi.';

  @override
  String get suggestTranslationSemanticsHint =>
      'Satu kata/frasa setara di Indonesia';

  @override
  String get suggestKbbiSemantics =>
      'Tekan ikon buku untuk mencari definisi di KBBI';

  @override
  String get kbbiSourceNoticeShort => 'Dari KBBI';

  @override
  String get kbbiSourceNotice =>
      'Definisi diambil dari KBBI pihak ketiga. Yang kamu pilih mengisi kolom definisi dan terjemahan - periksa sebelum kirim.';

  @override
  String get kbbiSourceNoticeInfoSemantics => 'Info sumber KBBI';

  @override
  String get suggestDefinitionLabel => 'Definisi';

  @override
  String get suggestDefinitionHint =>
      'Uraian makna berbahasa Indonesia - bukan terjemahan satu kata.';

  @override
  String get suggestDefinitionPlaceholder => 'Jelaskan makna kata ini';

  @override
  String get suggestWordClassLoadFailed => 'Gagal muat kelas kata - coba lagi';

  @override
  String get suggestWordClassLabel => 'Kelas kata (opsional)';

  @override
  String get suggestWordClassLabelShort => 'Kelas kata';

  @override
  String get suggestWordClassHint => 'Nomina, verba, adjektiva, dsb.';

  @override
  String get suggestWordClassPicker => 'Pilih kelas kata';

  @override
  String get suggestRemove => 'Hapus';

  @override
  String get suggestRemovePrimary => 'Hapus (utama)';

  @override
  String get suggestPrimaryMark => 'Utama ✓';

  @override
  String get suggestSetPrimary => 'Jadikan utama';

  @override
  String get historyTitle => 'Riwayat perubahan';

  @override
  String historyAdded(String items) {
    return 'Ditambah $items';
  }

  @override
  String historyRemoved(String items) {
    return 'Dihapus $items';
  }

  @override
  String historySetPrimary(String items) {
    return 'Dijadikan utama $items';
  }

  @override
  String get historyDuplicateConfirm => 'Konfirmasi duplikat';

  @override
  String get historyFromSuggestion => 'Dari usulan';

  @override
  String get historyDirectEdit => 'Edit langsung';

  @override
  String get historySystem => 'Sistem';

  @override
  String get historyWordNotFound => 'Kata tidak ditemukan';

  @override
  String get historyUnavailable => 'Riwayat tidak tersedia untuk entri ini.';

  @override
  String get historyLoadFailed => 'Gagal memuat riwayat';

  @override
  String get historyRetryHint => 'Coba lagi sebentar.';

  @override
  String get historyRetry => 'Coba lagi';

  @override
  String get historyEmpty => 'Belum ada riwayat';

  @override
  String get historyEmptyHint =>
      'Perubahan yang diterapkan ke kata ini akan muncul di sini.';

  @override
  String historyByActor(String actor) {
    return 'Oleh $actor';
  }

  @override
  String get historyReason => 'Alasan';

  @override
  String get historyReviewerNote => 'Catatan reviewer';

  @override
  String get historyChanges => 'Perubahan';

  @override
  String get historyNoDetail => 'Tidak ada detail perubahan.';

  @override
  String historyBefore(String value) {
    return 'Sebelum: $value';
  }

  @override
  String historyAfter(String value) {
    return 'Sesudah: $value';
  }

  @override
  String get historyClose => 'Tutup';

  @override
  String get historyFieldLemma => 'Lemma';

  @override
  String get historyFieldNotes => 'Catatan';

  @override
  String get historyFieldDefinition => 'Definisi';

  @override
  String get historyFieldTranslation => 'Terjemahan';

  @override
  String get historyFieldMeaning => 'Makna';

  @override
  String get historyFieldExample => 'Contoh';

  @override
  String get historyFieldVariant => 'Variasi';

  @override
  String get historyFieldCategory => 'Kategori';

  @override
  String get historyFieldRelation => 'Relasi';

  @override
  String get historyFieldImage => 'Gambar';

  @override
  String get historyFieldPronunciation => 'Pengucapan';

  @override
  String get historyFieldWordType => 'Jenis kata';

  @override
  String get historyFieldWordClass => 'Kelas kata';

  @override
  String get historyFieldLanguage => 'Bahasa';

  @override
  String get historyFieldVerificationStatus => 'Status verifikasi';

  @override
  String get historyFieldStatus => 'Status';

  @override
  String get historyFieldSupport => 'Dukungan';

  @override
  String get historyFieldReason => 'Alasan';

  @override
  String get historyFieldCorrected => 'Dikoreksi';

  @override
  String get historyFieldCommaSeparated => 'Pisah koma';

  @override
  String get historyFieldCreated => 'Dibuat';

  @override
  String get historyFieldMergedOnCreate => 'Digabung saat buat';

  @override
  String get historyFieldMergedOnEdit => 'Digabung saat edit';

  @override
  String get historyFieldSelfApplied => 'Terapkan sendiri';

  @override
  String get historyFieldSourceId => 'ID sumber';

  @override
  String get historyFieldSplitOriginId => 'ID asal pisah';

  @override
  String get historyFieldMeaningId => 'ID makna';

  @override
  String get historyFieldMergedWordId => 'ID kata digabung';

  @override
  String get commonCancel => 'Batal';

  @override
  String get commonBack => 'Kembali';

  @override
  String get commonBackToTop => 'Kembali ke atas';

  @override
  String get commonRetry => 'Coba lagi';

  @override
  String get commonSave => 'Simpan';

  @override
  String get commonReject => 'Tolak';

  @override
  String get commonApprove => 'Setujui';

  @override
  String get commonSkip => 'Lewati';

  @override
  String get commonDone => 'Selesai';

  @override
  String get commonClose => 'Tutup';

  @override
  String get commonDelete => 'Hapus';

  @override
  String get commonYes => 'Ya';

  @override
  String get commonNo => 'Tidak';

  @override
  String get commonPrimary => 'Utama';

  @override
  String get commonEmptyField => 'Belum diisi';

  @override
  String get commonNoDetail => 'Tidak ada detail.';

  @override
  String get commonLoadFailed => 'Gagal memuat detail';

  @override
  String get commonForbiddenBody => 'Kamu tidak berwenang meninjau usulan.';

  @override
  String get commonForbiddenRole =>
      'Role tidak diizinkan mengakses endpoint ini';

  @override
  String get commonVerifierArea => 'Area Verifikator';

  @override
  String get commonReason => 'Alasan';

  @override
  String get commonPaste => 'Tempel';

  @override
  String get commonClipboardEmpty => 'Clipboard kosong';

  @override
  String get reviewEntityWord => 'Kata';

  @override
  String get reviewEntityPronunciation => 'Pelafalan';

  @override
  String get reviewEntityWordImage => 'Gambar';

  @override
  String get reviewEntityWordAudio => 'Audio';

  @override
  String get reviewEntityExample => 'Contoh kalimat';

  @override
  String get reviewEntityMeaning => 'Makna';

  @override
  String get reviewEntityOther => 'Usulan';

  @override
  String get reviewStatusPending => 'Menunggu';

  @override
  String get reviewStatusApproved => 'Disetujui';

  @override
  String get reviewStatusRejected => 'Ditolak';

  @override
  String get reviewStatusCorrected => 'Dikoreksi';

  @override
  String get reviewStatusReopened => 'Dibuka ulang';

  @override
  String get reviewStatusAll => 'Semua';

  @override
  String get reviewContributorFallback => 'Kontributor';

  @override
  String get reviewHomeStart => 'Mulai tinjau';

  @override
  String get reviewHomeContributionTitle => 'Ada usulan yang menunggu';

  @override
  String get reviewHomeContributionSubtitle =>
      'Antrean kontribusi untuk ditinjau';

  @override
  String get reviewHomeCompleteWordTitle => 'Perbaiki/lengkapi kata';

  @override
  String get reviewHomeCompleteWordSubtitle =>
      'Tambah makna, relasi, variasi penulisan, contoh, dan rekam pelafalan';

  @override
  String get reviewHomeSuggestionTitle => 'Usulan edit';

  @override
  String get reviewHomeSuggestionWaiting => 'Ada usulan edit yang menunggu';

  @override
  String get reviewHomeSuggestionSubtitle => 'Antrean usulan perubahan kata';

  @override
  String get reviewHomeDiscussionTitle => 'Tinjauan Diskusi';

  @override
  String get reviewHomeDiscussionWaiting => 'Ada diskusi yang menunggu';

  @override
  String get reviewHomeDiscussionSubtitle =>
      'Antrean Ruang Diskusi untuk ditinjau';

  @override
  String get reviewHomeSearchMissTitle => 'Pencarian kosong';

  @override
  String get reviewHomeSearchMissSubtitle =>
      'Tayangkan ke publik atau usulkan sendiri';

  @override
  String get reviewHomeHistoryTitle => 'Riwayat tinjauan';

  @override
  String get reviewHomeHistorySubtitle => 'Keputusan yang sudah kamu berikan';

  @override
  String get reviewHomeUsahaTitle => 'Usulan usaha';

  @override
  String get reviewHomeUsahaSubtitle => 'Antrean usaha menunggu tinjauan';

  @override
  String get reviewHomeUsahaWaiting => 'Ada usulan usaha yang menunggu';

  @override
  String get reviewHomePlaceTitle => 'Usulan wisata';

  @override
  String get reviewHomePlaceSubtitle => 'Antrean wisata menunggu tinjauan';

  @override
  String get reviewHomePlaceWaiting => 'Ada usulan wisata yang menunggu';

  @override
  String get reviewHomeCulinaryTitle => 'Usulan kuliner';

  @override
  String get reviewHomeCulinarySubtitle => 'Antrean kuliner menunggu tinjauan';

  @override
  String get reviewHomeCulinaryWaiting => 'Ada usulan kuliner yang menunggu';

  @override
  String get reviewHomeEventTitle => 'Usulan acara';

  @override
  String get reviewHomeEventSubtitle => 'Antrean acara menunggu tinjauan';

  @override
  String get reviewHomeEventWaiting => 'Ada usulan acara yang menunggu';

  @override
  String get reviewHomeLayananTitle => 'Usulan layanan publik';

  @override
  String get reviewHomeLayananSubtitle =>
      'Antrean layanan publik menunggu tinjauan';

  @override
  String get reviewHomeLayananWaiting =>
      'Ada usulan layanan publik yang menunggu';

  @override
  String get reviewHomeExploreTitle => 'Eksplorasi';

  @override
  String get reviewHomeExploreSubtitle =>
      'Wisata, usaha, kuliner, acara, dan layanan publik';

  @override
  String get reviewHomeExploreWaiting => 'Ada usulan eksplorasi yang menunggu';

  @override
  String get reviewQueueLoadFailed => 'Gagal memuat antrean';

  @override
  String get reviewQueueEmpty => 'Tidak ada usulan yang menunggu';

  @override
  String get reviewQueueEmptyHint =>
      'Usulan baru dari kontributor akan muncul di sini.';

  @override
  String get reviewQueueStart => 'Mulai tinjau';

  @override
  String reviewQueueStartCount(String count) {
    return 'Mulai tinjau ($count)';
  }

  @override
  String reviewQueueStartMore(String count) {
    return 'Mulai tinjau ($count+)';
  }

  @override
  String get reviewSkeletonProposalTitle => 'Usulan kata contoh';

  @override
  String get reviewSkeletonProposalMeta =>
      'Kata · kontributor · 21 Sep 2026 00:00';

  @override
  String get reviewSkeletonLemma => 'Lemma contoh';

  @override
  String get reviewSuggestionsTitle => 'Usulan edit';

  @override
  String get reviewSuggestionsLoadFailed => 'Gagal memuat usulan edit';

  @override
  String get reviewSuggestionsEmpty => 'Tidak ada usulan edit menunggu';

  @override
  String get reviewSuggestionDetailTitle => 'Detail usulan edit';

  @override
  String get reviewSuggestionRejectTitle => 'Tolak usulan';

  @override
  String get reviewSuggestionRejectBody =>
      'Berikan alasan penolakan untuk kontributor.';

  @override
  String get reviewSuggestionRejectedToast => 'Usulan ditolak';

  @override
  String get reviewSuggestionApprovedToast => 'Usulan disetujui';

  @override
  String reviewSuggestionFrom(String contributor, String date) {
    return 'Dari $contributor · $date';
  }

  @override
  String reviewSuggestionReason(String reason) {
    return 'Alasan: $reason';
  }

  @override
  String get reviewSuggestionComparison => 'Perbandingan';

  @override
  String get reviewSuggestionNoDiff => 'Tidak ada diff ringkas';

  @override
  String get reviewSuggestionApproveNote =>
      'Setujui akan mempromosikan semua gambar staging (ImageKit) ke GitHub. Sensor/tolak per gambar bila perlu.';

  @override
  String reviewSuggestionStatus(String status) {
    return 'Status: $status';
  }

  @override
  String get reviewSuggestionCurrentEmpty => 'Sekarang: (kosong)';

  @override
  String get reviewSuggestionProposedEmpty => 'Usulan: (kosong)';

  @override
  String reviewSuggestionCurrent(String value) {
    return 'Sekarang: $value';
  }

  @override
  String reviewSuggestionProposed(String value) {
    return 'Usulan: $value';
  }

  @override
  String get reviewSuggestionEntryType => 'Jenis entri';

  @override
  String reviewSuggestionMeaningIndex(String index) {
    return 'Makna $index';
  }

  @override
  String get reviewSuggestionMeaningNew => 'Makna baru';

  @override
  String get reviewSuggestionExampleTranslation => 'Arti contoh';

  @override
  String reviewSuggestionAdded(String value) {
    return '+ $value';
  }

  @override
  String reviewSuggestionRemoved(String value) {
    return '- $value';
  }

  @override
  String reviewSuggestionDiffCount(String label, String count) {
    return '$label: $count perubahan';
  }

  @override
  String reviewSuggestionDiffValue(String label, String value) {
    return '$label: $value';
  }

  @override
  String get reviewChangeHintLemma => 'lemma';

  @override
  String get reviewChangeHintNotes => 'catatan';

  @override
  String reviewChangeHintMeanings(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'makna ($countString)';
  }

  @override
  String reviewChangeHintExamples(int count) {
    return 'contoh ($count)';
  }

  @override
  String reviewChangeHintImages(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'gambar ($countString)';
  }

  @override
  String get reviewChangeHintFallback => 'Perubahan usulan';

  @override
  String get reviewHistoryTitle => 'Riwayat verifikasi';

  @override
  String get reviewHistoryLoadFailed => 'Gagal memuat riwayat';

  @override
  String get reviewHistoryEmpty => 'Belum ada keputusan verifikasi';

  @override
  String get reviewHistoryEmptyFiltered =>
      'Tidak ada keputusan dengan status ini';

  @override
  String get reviewHistoryDetailTitle => 'Detail keputusan';

  @override
  String get reviewHistoryDecisions => 'Riwayat keputusan';

  @override
  String get reviewHistoryReopenedToast => 'Keputusan dibuka ulang';

  @override
  String get reviewHistoryUnverifiedToast => 'Verifikasi kata dicabut';

  @override
  String get reviewHistoryReopenedNote =>
      'Usulan ini sedang dibuka ulang. Lanjut tinjau untuk memberi keputusan baru.';

  @override
  String get reviewHistoryReopenedHold =>
      'Buka ulang menahan item dari antrean global sampai ada keputusan baru. Cabut verifikasi membalik status kata.';

  @override
  String get reviewHistoryContinue => 'Lanjut tinjau';

  @override
  String get reviewHistoryProcessing => 'Memproses...';

  @override
  String get reviewHistoryReopen => 'Buka ulang';

  @override
  String get reviewHistoryUnverify => 'Cabut verifikasi';

  @override
  String get reviewHistorySkeletonMeta => 'Disetujui · 21 Sep 2026 00:00';

  @override
  String get reviewSessionQueueDone => 'Antrean selesai';

  @override
  String get reviewSessionSkipped => 'Dilewati.';

  @override
  String get reviewSessionEntityMissingSkipped => 'Usulan tanpa isi dilewati.';

  @override
  String get reviewSessionEntityMissingFlood =>
      'Banyak usulan tanpa isi. Kembali ke antrean dulu.';

  @override
  String get reviewSessionApprovedToast => 'Usulan disetujui';

  @override
  String get reviewSessionRejectedToast => 'Usulan ditolak';

  @override
  String get reviewSessionAlreadyProcessed => 'Usulan ini sudah diproses.';

  @override
  String get reviewSessionAccessDenied => 'Akses ditolak';

  @override
  String get reviewSessionSaveFailed => 'Gagal menyimpan keputusan';

  @override
  String get reviewSessionRestoreFailed => 'Gagal mengembalikan kartu.';

  @override
  String get reviewSessionRestoredToast => 'Kartu sebelumnya dikembalikan';

  @override
  String get reviewSessionCorrectionSavedPending =>
      'Koreksi disimpan. Usulan tetap menunggu.';

  @override
  String get reviewSessionCorrectionSavedClosed =>
      'Koreksi disimpan dan usulan ditutup.';

  @override
  String reviewSessionCounter(int position, int total) {
    final intl.NumberFormat positionNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String positionString = positionNumberFormat.format(position);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'Tinjau · $positionString/$totalString';
  }

  @override
  String reviewSessionCounterCorrect(int position, int total) {
    final intl.NumberFormat positionNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String positionString = positionNumberFormat.format(position);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'Koreksi · $positionString/$totalString';
  }

  @override
  String get reviewSessionVerifiedSelf =>
      'Kata ini sudah terverifikasi. Tombol Tutup hanya menutup antrean.';

  @override
  String reviewSessionVerifiedBy(String verifier) {
    return 'Kata ini sudah terverifikasi oleh @$verifier. Tombol Tutup hanya menutup antrean.';
  }

  @override
  String get reviewSessionCloseQueue => 'Tutup antrean';

  @override
  String get reviewSessionCloseQueueButton => 'Tutup';

  @override
  String get reviewSessionQueueClosedToast => 'Antrean ditutup';

  @override
  String get reviewSessionVerifierNote => 'Catatan verifikator';

  @override
  String get reviewSessionProposalInfo => 'Detail usulan';

  @override
  String get reviewSessionInfoKind => 'Jenis usulan';

  @override
  String get reviewSessionInfoContributor => 'Pengusul';

  @override
  String get reviewSessionInfoSubmitted => 'Dikirim';

  @override
  String get reviewSessionSkeletonTitle => 'Judul usulan contoh';

  @override
  String get reviewSessionEntryType => 'Jenis entri';

  @override
  String get reviewSessionSkeletonDate => '21 Sep 2026 00:00';

  @override
  String get reviewSessionSkeletonSection => 'Judul bagian preview';

  @override
  String get reviewSessionSkeletonBody =>
      'Isi ringkas usulan agar kerangka kartu mendekati layout asli saat loading.';

  @override
  String get reviewSessionSkeletonMeta => 'Baris meta tambahan untuk shimmer.';

  @override
  String get reviewSessionCorrect => 'Koreksi';

  @override
  String get reviewSessionBack => 'Kembali ke kartu sebelumnya';

  @override
  String get reviewSwipeApprove => 'Setujui';

  @override
  String get reviewSwipeReject => 'Tolak';

  @override
  String get reviewSwipeSkip => 'Lewati';

  @override
  String get reviewRejectReasonInaccurate => 'Kurang akurat';

  @override
  String get reviewRejectReasonSpelling => 'Ejaan atau penulisan salah';

  @override
  String get reviewRejectReasonDuplicate => 'Duplikat entri yang sudah ada';

  @override
  String get reviewRejectReasonIrrelevant => 'Tidak relevan';

  @override
  String get reviewRejectReasonMedia => 'Media (gambar/audio) tidak sesuai';

  @override
  String get reviewRejectReasonInappropriate => 'Konten tidak pantas';

  @override
  String get reviewRejectReasonIncomplete => 'Informasi kurang lengkap';

  @override
  String get reviewRejectReasonOther => 'Lainnya';

  @override
  String get reviewRejectSheetTitle => 'Tolak usulan';

  @override
  String get reviewRejectSheetBody =>
      'Pilih alasan agar kontributor tahu apa yang perlu diperbaiki.';

  @override
  String get reviewRejectReasonLabel => 'Alasan penolakan';

  @override
  String get reviewRejectReasonHint => 'Jelaskan alasan penolakan';

  @override
  String get reviewDiscussionQueueTitle => 'Tinjauan Diskusi';

  @override
  String get reviewDiscussionQueueLoadFailed => 'Gagal memuat antrean diskusi';

  @override
  String get reviewDiscussionQueueEmpty =>
      'Tidak ada diskusi menunggu tinjauan';

  @override
  String get reviewDiscussionDetailTitle => 'Tinjau diskusi';

  @override
  String get reviewDiscussionHasLink => 'Ada tautan';

  @override
  String get reviewDiscussionNoText => '(tanpa teks)';

  @override
  String get reviewDiscussionSkeletonExcerpt => 'Cuplikan diskusi contoh';

  @override
  String get reviewDiscussionSkeletonMeta => 'Pengirim · baru saja';

  @override
  String get reviewDiscussionApprovedToast => 'Diskusi disetujui dan tayang';

  @override
  String get reviewDiscussionRejectedToast => 'Diskusi ditolak';

  @override
  String get reviewDiscussionPhotosSafe => 'Pastikan semua foto aman';

  @override
  String reviewDiscussionApprovePhotos(
    int approved,
    int censored,
    int flagged,
  ) {
    final intl.NumberFormat approvedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String approvedString = approvedNumberFormat.format(approved);
    final intl.NumberFormat censoredNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String censoredString = censoredNumberFormat.format(censored);
    final intl.NumberFormat flaggedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String flaggedString = flaggedNumberFormat.format(flagged);

    return 'Kamu menyetujui $approvedString foto ($censoredString tersensor · $flaggedString ber-flag kekerasan).';
  }

  @override
  String get reviewDiscussionPhotoChecklist =>
      'Pastikan foto bukan NSFW, aman ditayangkan publik, data sensitif sudah disensor bila perlu, dan flag kekerasan sudah ditempel bila perlu.';

  @override
  String get reviewDiscussionConfirmCheck => 'Saya sudah memeriksa, setujui';

  @override
  String get reviewDiscussionRejectTitle => 'Tolak diskusi';

  @override
  String get reviewDiscussionRejectReasonRequired =>
      'Berikan alasan penolakan (wajib).';

  @override
  String get reviewDiscussionInvalidLink => 'Tautan tidak valid';

  @override
  String get reviewDiscussionCannotOpenLink => 'Tidak bisa membuka tautan';

  @override
  String get reviewDiscussionStagingImageMissing =>
      'URL gambar staging tidak tersedia';

  @override
  String reviewDiscussionAttachmentCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Lampiran gambar ($countString)';
  }

  @override
  String get reviewDiscussionTapPhotoFull =>
      'Ketuk foto untuk melihat ukuran penuh';

  @override
  String get reviewDiscussionEditCensor => 'Edit sensor';

  @override
  String get reviewDiscussionCensor => 'Sensor';

  @override
  String reviewDiscussionForceViolence(int index) {
    final intl.NumberFormat indexNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String indexString = indexNumberFormat.format(index);

    return 'Gambar $indexString: berisi kekerasan';
  }

  @override
  String get reviewDiscussionForceViolenceHint =>
      'Centang jika foto menunjukkan kekerasan';

  @override
  String reviewDiscussionForceViolenceLabel(int index) {
    final intl.NumberFormat indexNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String indexString = indexNumberFormat.format(index);

    return 'Gambar $indexString berisi kekerasan';
  }

  @override
  String get reviewDiscussionApprovePublish => 'Setujui & tayangkan';

  @override
  String reviewDiscussionStatus(String status) {
    return 'Status: $status';
  }

  @override
  String get reviewCensorTitle => 'Sensor gambar';

  @override
  String get reviewCensorLoadFailed =>
      'Gagal memuat gambar. Coba lagi dalam beberapa saat.';

  @override
  String get reviewCensorReadFailed => 'Gagal baca piksel';

  @override
  String get reviewCensorEmptyBody => 'Body kosong';

  @override
  String get reviewCensorExportFailed => 'Export gagal';

  @override
  String get reviewCensorSaveFailed => 'Gagal menyimpan hasil sensor';

  @override
  String get reviewCensorHint =>
      'Geser jari untuk menyensor. Mode: pixelate, blur, atau blok.';

  @override
  String get reviewCensorModePixelate => 'Pixelate';

  @override
  String get reviewCensorModeBlur => 'Blur';

  @override
  String get reviewCensorModeBlock => 'Blok';

  @override
  String get reviewCensorBrushSize => 'Ukuran kuas';

  @override
  String get reviewCensorApply => 'Terapkan sensor';

  @override
  String get reviewSearchMissTitle => 'Pencarian kosong';

  @override
  String get reviewSearchMissLoadFailed => 'Gagal memuat pencarian kosong';

  @override
  String get reviewSearchMissEmpty =>
      'Belum ada pencarian kosong yang belum terjawab. Warga yang mencari kata belum ada akar yang cocok.';

  @override
  String get reviewSearchMissSwipeHint =>
      'Kanan tayang · kiri singkirkan · atas lewati - atau ketuk kartu untuk mengusulkan.';

  @override
  String get reviewSearchMissPublish => 'Tayang';

  @override
  String get reviewSearchMissDismiss => 'Singkirkan';

  @override
  String get reviewSearchMissDone =>
      'Selesai - semua pencarian kosong sudah ditangani.';

  @override
  String get reviewSearchMissReload => 'Muat ulang';

  @override
  String get reviewSearchMissCorrect => 'Koreksi term';

  @override
  String get reviewSearchMissCorrectHint =>
      'Perbaiki salah ketik warga sebelum ditayangkan.';

  @override
  String get reviewSearchMissTerm => 'Term';

  @override
  String reviewSearchMissCorrectedToast(String term) {
    return '\"$term\" dikoreksi';
  }

  @override
  String reviewSearchMissPublishedToast(String term) {
    return '\"$term\" tayang di beranda publik';
  }

  @override
  String reviewSearchMissSkippedToast(String term) {
    return '\"$term\" sudah tayang - dilewati';
  }

  @override
  String get reviewSearchMissDirectionIdSbs => 'Indonesia → Sambas';

  @override
  String get reviewSearchMissDirectionSbsId => 'Sambas → Indonesia';

  @override
  String reviewSearchMissDirectionHits(Object count, Object direction) {
    return '$direction · $count× dicari';
  }

  @override
  String reviewSearchMissHits(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString dicari';
  }

  @override
  String get reviewSearchMissNotPublished => 'belum tayang';

  @override
  String get reviewSearchMissTapToSuggest =>
      'Ketuk untuk mengusulkan kata ini.';

  @override
  String get reviewPreviewAudioProposal => 'Audio usulan';

  @override
  String get reviewPreviewTapToRead => 'Ketuk untuk baca selengkapnya';

  @override
  String get reviewPreviewNoMeaning => 'Tidak ada makna.';

  @override
  String get reviewPreviewProposedWord => 'Kata yang diusulkan';

  @override
  String get reviewPreviewCompleteness => 'Kelengkapan';

  @override
  String get reviewPreviewSynonyms => 'Sinonim';

  @override
  String get reviewPreviewAntonyms => 'Antonim';

  @override
  String get reviewPreviewVariants => 'Variasi';

  @override
  String reviewPreviewTranslation(String text) {
    return 'Terjemahan: $text';
  }

  @override
  String get reviewPreviewProposedImage => 'Gambar yang diusulkan';

  @override
  String reviewPreviewForWord(String lemma) {
    return 'Untuk kata “$lemma”';
  }

  @override
  String get reviewPreviewImageUrlMissing => 'URL gambar tidak tersedia.';

  @override
  String get reviewPreviewTapToEnlarge => 'Ketuk untuk perbesar';

  @override
  String get reviewPreviewAltText => 'Alt text';

  @override
  String get reviewPreviewAudioFileMissing => 'File audio tidak tersedia.';

  @override
  String get reviewPreviewDurasi => 'Durasi';

  @override
  String get reviewPreviewUkuran => 'Ukuran';

  @override
  String get reviewPreviewTipe => 'Tipe';

  @override
  String get reviewPreviewProposedPronunciation => 'Pelafalan yang diusulkan';

  @override
  String reviewPreviewNotation(String notation) {
    return 'Notasi: $notation';
  }

  @override
  String get reviewPreviewEntityMissing =>
      'Isi usulan tidak bisa dimuat. Lewati kartu ini atau coba lagi nanti.';

  @override
  String get reviewPreviewProposedMeaning => 'Makna yang diusulkan';

  @override
  String get reviewPreviewSourceOfMeaning => 'Sumber makna';

  @override
  String get reviewPreviewTranslationSection => 'Terjemahan';

  @override
  String get reviewPreviewTranslationEmptyDeliberate =>
      'Kontributor sengaja tidak mengisi terjemahan.';

  @override
  String get reviewPreviewTranslationMarkedEmpty =>
      'Ditandai ada terjemahan, tetapi belum diisi.';

  @override
  String get reviewPreviewTranslationNone => 'Belum ada terjemahan.';

  @override
  String get reviewPreviewProposedExample => 'Contoh kalimat yang diusulkan';

  @override
  String get reviewPreviewSambasSentence => 'Kalimat sambas';

  @override
  String get reviewPreviewTranslationSentence => 'Kalimat terjemahan';

  @override
  String get reviewPreviewSourceType => 'Jenis sumber';

  @override
  String get reviewPreviewProposalContent => 'Isi usulan';

  @override
  String get reviewPreviewDetailLabel => 'Detail';

  @override
  String get reviewPreviewPlayRecording => 'Putar rekaman';

  @override
  String get reviewPreviewPlayFailed => 'Gagal memutar - ketuk lagi';

  @override
  String get reviewPreviewPlaying => 'Sedang diputar';

  @override
  String get reviewPreviewTapToListen => 'Ketuk untuk mendengar';

  @override
  String get reviewPreviewFieldValue => 'Nilai';

  @override
  String get reviewPreviewFieldUrlAudio => 'URL audio';

  @override
  String get reviewPreviewFieldUrl => 'URL';

  @override
  String get reviewPreviewFieldSpeech => 'Penutur';

  @override
  String get reviewPreviewFieldAlt => 'Teks alternatif';

  @override
  String reviewPreviewDurationSec(int sec) {
    final intl.NumberFormat secNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String secString = secNumberFormat.format(sec);

    return '$secString dtk';
  }

  @override
  String reviewPreviewDurationMin(int min) {
    final intl.NumberFormat minNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String minString = minNumberFormat.format(min);

    return '$minString m';
  }

  @override
  String reviewPreviewDurationMinSec(int min, int rem) {
    final intl.NumberFormat minNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String minString = minNumberFormat.format(min);
    final intl.NumberFormat remNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String remString = remNumberFormat.format(rem);

    return '$minString m $remString dtk';
  }

  @override
  String reviewPreviewBytesB(int bytes) {
    final intl.NumberFormat bytesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String bytesString = bytesNumberFormat.format(bytes);

    return '$bytesString B';
  }

  @override
  String reviewPreviewBytesKb(String value) {
    return '$value KB';
  }

  @override
  String reviewPreviewBytesMb(String value) {
    return '$value MB';
  }

  @override
  String reviewMeaningNumber(int index) {
    final intl.NumberFormat indexNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String indexString = indexNumberFormat.format(index);

    return 'Makna $indexString';
  }

  @override
  String get reviewMeaningSwapDefinition => 'Tukar definisi dan terjemahan';

  @override
  String reviewMeaningDelete(int index) {
    final intl.NumberFormat indexNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String indexString = indexNumberFormat.format(index);

    return 'Hapus makna $indexString';
  }

  @override
  String get reviewMeaningWordClassRequired => 'Kelas kata wajib dipilih';

  @override
  String get reviewMeaningExampleSection => 'Contoh kalimat';

  @override
  String get reviewMeaningAddExample => 'Tambah contoh';

  @override
  String get reviewMeaningExampleSambas => 'Kalimat Sambas';

  @override
  String get reviewMeaningExampleTranslation => 'Terjemahan (opsional)';

  @override
  String get reviewMeaningDeleteExample => 'Hapus contoh';

  @override
  String get reviewMeaningPickWordClass => 'Pilih kelas kata';

  @override
  String get reviewExtrasSynonymsAntonyms => 'Sinonim & antonim';

  @override
  String get reviewExtrasSynonyms => 'Sinonim';

  @override
  String get reviewExtrasAntonyms => 'Antonim';

  @override
  String reviewExtrasTypeCount(String label, int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$label ($countString)';
  }

  @override
  String get reviewExtrasNoSynonym =>
      'Belum ada sinonim. Cari kata di bawah untuk menambah.';

  @override
  String get reviewExtrasNoAntonym =>
      'Belum ada antonim. Cari kata di bawah untuk menambah.';

  @override
  String reviewExtrasRemoveRelation(String lemma) {
    return 'Hapus $lemma';
  }

  @override
  String get reviewExtrasSearchWord => 'Cari kata yang sudah ada...';

  @override
  String get reviewExtrasMinChars => 'Ketik minimal 2 huruf.';

  @override
  String get reviewExtrasWordNotFound =>
      'Kata tidak ditemukan. Hanya kata yang sudah ada di kamus yang bisa dipilih.';

  @override
  String get reviewVariantTitle => 'Variasi penulisan';

  @override
  String reviewVariantHint(String lemma) {
    return 'Ejaan lain untuk \"$lemma\".';
  }

  @override
  String reviewVariantRemove(String form) {
    return 'Hapus $form';
  }

  @override
  String get reviewVariantAddHint => 'Tulis variasi, mis. klintiak';

  @override
  String get reviewVariantAdd => 'Tambah';

  @override
  String get reviewVariantSameAsLemma =>
      'Variasi tidak boleh sama dengan lemma';

  @override
  String get reviewVariantDuplicate => 'Variasi ini sudah ada';

  @override
  String reviewVariantMax(int max) {
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'Maksimal $maxString variasi';
  }

  @override
  String get reviewExtrasNoItems => 'Belum ada';

  @override
  String get reviewCorrectNotation => 'Notasi';

  @override
  String get reviewCorrectPronunciation => 'Pelafalan';

  @override
  String get reviewCorrectAudioUrl => 'URL audio';

  @override
  String get reviewCorrectSpeaker => 'Penutur';

  @override
  String get reviewCorrectImageUrl => 'URL gambar';

  @override
  String get reviewCorrectAltText => 'Teks alternatif';

  @override
  String get reviewCorrectSambasSentence => 'Kalimat sambas';

  @override
  String get reviewCorrectTranslationSentence => 'Kalimat terjemahan';

  @override
  String get reviewCorrectSourceType => 'Jenis sumber';

  @override
  String get reviewCorrectNotesOptional => 'Catatan (opsional)';

  @override
  String get reviewCorrectPublishVerify => 'Langsung terbitkan dan verifikasi';

  @override
  String get reviewCorrectProcessing => 'Memproses...';

  @override
  String get reviewCorrectSavePublish => 'Simpan dan terbitkan';

  @override
  String get reviewCorrectSavePending => 'Simpan, tetap menunggu';

  @override
  String get reviewCorrectCancel => 'Batal koreksi';

  @override
  String get reviewCorrectPolitenessConflict =>
      'Halus dan Kasar tidak bisa dipilih bersamaan';

  @override
  String get reviewCorrectRegister => 'Register';

  @override
  String get reviewCorrectRegisterHint =>
      'Gaya atau pantangan berbahasa. Halus dan Kasar tidak bisa bersamaan.';

  @override
  String get reviewCorrectWarning => 'Peringatan';

  @override
  String get reviewCorrectWarningHint => 'Sensitivitas isi makna.';

  @override
  String get reviewCorrectAddMeaning => 'Tambah makna';

  @override
  String get reviewCorrectAddPronunciation => 'Rekam pelafalan';

  @override
  String get reviewCorrectPronunciationAutoSave =>
      'Langsung tersimpan, tidak menunggu tombol Simpan';

  @override
  String reviewCorrectPronunciationRecorded(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString rekaman baru terkirim';
  }

  @override
  String reviewCorrectSynonymCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString sinonim';
  }

  @override
  String reviewCorrectAntonymCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString antonim';
  }

  @override
  String get reviewCorrectLanguageUnknown => 'Bahasa kata tidak diketahui';

  @override
  String get reviewCorrectWordClassLoadFailed => 'Gagal memuat kelas kata';

  @override
  String get reviewCorrectMeaningPayloadMissing =>
      'Payload makna tidak memuat definisi atau terjemahan.';

  @override
  String get reviewCorrectKbbiHint =>
      'Tekan icon buku untuk mencari definisi di KBBI';

  @override
  String reviewCorrectCarriedTranslations(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Terjemahan lain milik makna ini ($countString) ikut tersimpan tanpa diubah.';
  }

  @override
  String get reviewCorrectDefinitionFromKbbi => 'Definisi diisi dari KBBI';

  @override
  String get reviewCorrectWordType => 'Jenis entri';

  @override
  String get reviewWordTypeGeneral => 'Umum';

  @override
  String get reviewWordTypeWord => 'Kata';

  @override
  String get reviewWordTypeIdiom => 'Idiom';

  @override
  String get reviewWordTypeProverb => 'Peribahasa';

  @override
  String get reviewWordTypeExpression => 'Ungkapan';

  @override
  String get reviewInlineTypeLocked => 'Jenis tidak bisa diubah';

  @override
  String get reviewInlineTypeLockedHint =>
      'has_component hanya untuk entri idiom/peribahasa/ungkapan';

  @override
  String get reviewPendingNotFound =>
      'Tidak ada usulan yang menunggu untuk kata ini.';

  @override
  String get reviewRepoQueueLoadFailed => 'Gagal memuat antrean review';

  @override
  String get reviewRepoSuggestionDetailLoadFailed =>
      'Gagal memuat detail usulan';

  @override
  String get reviewRepoReopenFailed => 'Gagal membuka ulang keputusan';

  @override
  String get reviewRepoSkipFailed => 'Gagal melewati usulan';

  @override
  String get reviewRepoRestoreFailed => 'Gagal mengembalikan usulan';

  @override
  String get reviewRepoUnverifyFailed => 'Gagal mencabut verifikasi kata';

  @override
  String get reviewRepoVerifyMeaningFailed => 'Gagal memverifikasi makna';

  @override
  String get reviewRepoDecisionSaveFailed => 'Gagal menyimpan keputusan';

  @override
  String get reviewRepoSearchMissLoadFailed => 'Gagal memuat pencarian kosong';

  @override
  String get reviewRepoSearchMissPublishFailed => 'Gagal mengubah tayang';

  @override
  String get reviewRepoSearchMissCorrectFailed => 'Gagal mengoreksi term';

  @override
  String get reviewRepoSearchMissDismissFailed => 'Gagal menyingkirkan';

  @override
  String get reviewRepoSearchMissSkipFailed => 'Gagal melewati';

  @override
  String get reviewRepoSuggestionsLoadFailed =>
      'Gagal memuat antrean usulan edit';

  @override
  String get reviewRepoSuggestionLoadFailed =>
      'Gagal memuat detail usulan edit';

  @override
  String get reviewRepoSuggestionApproveFailed => 'Gagal menyetujui usulan';

  @override
  String get reviewRepoSuggestionRejectFailed => 'Gagal menolak usulan';

  @override
  String get reviewSuggestionCorrectButton => 'Koreksi';

  @override
  String get reviewSuggestionCorrectCta => 'Simpan koreksi';

  @override
  String get reviewSuggestionCorrectedToast =>
      'Koreksi disimpan dan diterapkan';

  @override
  String get reviewRepoSuggestionCorrectFailed =>
      'Gagal menyimpan koreksi usulan';

  @override
  String get reviewExploreLoadFailed => 'Gagal memuat usulan eksplorasi';

  @override
  String get reviewExploreApproveFailed => 'Gagal menyetujui usulan eksplorasi';

  @override
  String get reviewExploreRejectFailed => 'Gagal menolak usulan eksplorasi';

  @override
  String get reviewExploreRevisionFailed => 'Gagal meminta revisi usulan';

  @override
  String get reviewExploreRevisionUnsupported =>
      'Usulan ini tidak mendukung minta revisi';

  @override
  String get reviewExploreUsahaListTitle => 'Usulan usaha';

  @override
  String get reviewExplorePlaceListTitle => 'Usulan wisata';

  @override
  String get reviewExploreCulinaryListTitle => 'Usulan kuliner';

  @override
  String get reviewExploreEventListTitle => 'Usulan acara';

  @override
  String get reviewExploreEventSearchHint => 'Cari nama atau lokasi';

  @override
  String get reviewExploreEventTabPeriksa => 'Periksa';

  @override
  String get reviewExploreEventTabRiwayat => 'Riwayat';

  @override
  String get reviewExploreLayananListTitle => 'Usulan layanan publik';

  @override
  String get reviewExploreEmpty => 'Tidak ada usulan menunggu';

  @override
  String get reviewExploreDetailTitle => 'Detail usulan';

  @override
  String get reviewExploreApprovedToast => 'Usulan disetujui';

  @override
  String get reviewExploreRejectedToast => 'Usulan ditolak';

  @override
  String get reviewExploreRevisionToast => 'Revisi diminta';

  @override
  String get reviewExploreRequestRevision => 'Minta revisi';

  @override
  String get reviewExploreRevisionSheetTitle => 'Minta revisi';

  @override
  String get reviewExploreRevisionSheetBody =>
      'Tulis catatan untuk pengusul supaya bisa diperbaiki.';

  @override
  String get reviewExploreRevisionNoteLabel => 'Catatan revisi';

  @override
  String get reviewExploreRevisionNoteHint => 'Minimal 3 karakter';

  @override
  String get reviewExploreRevisionSubmit => 'Kirim permintaan';

  @override
  String get reviewExploreRejectSheetTitle => 'Tolak usulan';

  @override
  String get reviewExploreRejectSheetBody =>
      'Pilih alasan penolakan untuk pengusul.';

  @override
  String get reviewExploreRejectOtherNoteLabel => 'Alasan lain';

  @override
  String get reviewExploreRejectOtherNoteHint => 'Jelaskan singkat';

  @override
  String get reviewExploreRejectOther => 'Alasan lain';

  @override
  String get reviewExploreRejectUsahaDuplicate =>
      'Usaha serupa sudah terdaftar';

  @override
  String get reviewExploreRejectUsahaIncomplete => 'Informasi belum lengkap';

  @override
  String get reviewExploreRejectUsahaInvalid => 'Data tidak valid';

  @override
  String get reviewExploreRejectUsahaNotOwner => 'Bukan pengelola sah';

  @override
  String get reviewExploreRejectUsahaStale =>
      'Data sudah berubah, perlu ajukan ulang';

  @override
  String get reviewExploreRejectUsahaViolation => 'Melanggar ketentuan';

  @override
  String get reviewExploreRejectPlaceNotSuitable =>
      'Tidak layak sebagai tempat wisata';

  @override
  String get reviewExploreRejectPlaceDuplicate =>
      'Sama dengan tempat yang sudah terdaftar';

  @override
  String get reviewExploreRejectPlaceInaccurate =>
      'Data atau lokasi tidak akurat';

  @override
  String get reviewExploreRejectEventNotSuitable => 'Tidak layak sebagai acara';

  @override
  String get reviewExploreRejectEventDuplicate =>
      'Sama dengan acara yang sudah terdaftar';

  @override
  String get reviewExploreRejectEventInaccurate =>
      'Data atau jadwal tidak akurat';

  @override
  String get reviewExploreRejectEventPast => 'Acara sudah lewat';

  @override
  String get reviewExploreRejectCulinaryDuplicate =>
      'Kuliner atau tempat serupa sudah terdaftar';

  @override
  String get reviewExploreRejectCulinaryIncomplete => 'Informasi belum lengkap';

  @override
  String get reviewExploreRejectCulinaryInvalid => 'Data tidak valid';

  @override
  String get reviewExploreRejectCulinaryUnverifiable =>
      'Belum bisa diverifikasi';

  @override
  String get reviewExploreRejectCulinaryAttribution =>
      'Atribusi gambar belum lengkap';

  @override
  String get reviewExploreRejectCulinaryStale =>
      'Data sudah berubah, perlu ajukan ulang';

  @override
  String get reviewExploreRejectCulinaryViolation => 'Melanggar ketentuan';

  @override
  String get reviewExploreRejectLayananInvalidPhone =>
      'Nomor telepon tidak valid';

  @override
  String get reviewExploreRejectLayananWrongRegion => 'Wilayah tidak sesuai';

  @override
  String get reviewExploreRejectLayananDuplicate =>
      'Layanan serupa sudah terdaftar';

  @override
  String get reviewExploreKindGeneric => 'Usulan';

  @override
  String get reviewExploreUsahaKindNew => 'Usulan usaha baru';

  @override
  String get reviewExploreUsahaKindProfile => 'Perubahan profil';

  @override
  String get reviewExploreUsahaKindItemAdd => 'Tambah item katalog';

  @override
  String get reviewExploreUsahaKindItemEdit => 'Ubah item katalog';

  @override
  String get reviewExploreUsahaKindItemDelete => 'Hapus item katalog';

  @override
  String get reviewExploreUsahaKindOperational => 'Status operasional';

  @override
  String get reviewExploreUsahaKindArchive => 'Minta arsip';

  @override
  String get reviewExploreUsahaKindRestore => 'Minta tayang lagi';

  @override
  String get reviewExploreCulinaryKindNewCuisine => 'Usulan kuliner baru';

  @override
  String get reviewExploreCulinaryKindNewPlace => 'Usulan usaha baru';

  @override
  String get reviewExploreCulinaryKindLink => 'Hubungan kuliner-tempat';

  @override
  String get reviewExploreCulinaryKindCuisineEdit => 'Perbaikan data kuliner';

  @override
  String get reviewExploreCulinaryKindPlaceEdit => 'Perbaikan data usaha';

  @override
  String get reviewExploreCulinaryKindLinkEdit => 'Ubah ketersediaan relasi';

  @override
  String get reviewExploreCulinaryKindPlaceOperational =>
      'Status operasional usaha';

  @override
  String get reviewExploreCulinaryKindArchive => 'Minta arsip';

  @override
  String get reviewExploreCulinaryKindRestore => 'Minta tayang lagi';

  @override
  String get reviewExplorePlaceKindNew => 'Usulan wisata baru';

  @override
  String get reviewExploreEventKindNew => 'Usulan acara baru';

  @override
  String get reviewExploreLayananKindNew => 'Usulan layanan baru';

  @override
  String get reviewExploreLayananKindEdit => 'Perbaikan data layanan';

  @override
  String reviewExploreMetaKindDate(String kind, String date) {
    return '$kind · $date';
  }

  @override
  String get reviewExploreWantsClaim => 'Pengusul ingin klaim kepemilikan';

  @override
  String get reviewExploreFieldsLabel => 'Field diubah';

  @override
  String get reviewExplorePayloadSection => 'Isi usulan';

  @override
  String get reviewExploreImagesSection => 'Gambar';

  @override
  String get reviewExploreProcessing => 'Memproses…';

  @override
  String get reviewCorrectKindLabel => 'Ubah jenis atau kelas kata';

  @override
  String reviewSearchMissHitsText(String value) {
    return '$value dicari';
  }

  @override
  String get reviewSearchMissVisibleSuffix => 'tayang';

  @override
  String reviewSearchMissDirectionHitsFull(
    String direction,
    int count,
    String status,
  ) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$direction · $countString× dicari · $status';
  }

  @override
  String get dictUsageKasar => 'Kasar';

  @override
  String get dictUsageTabu => 'Tabu';

  @override
  String get dictUsageInformal => 'Informal';

  @override
  String get dictUsageHalus => 'Halus';

  @override
  String get dictUsageSeksual => 'Seksual';

  @override
  String get dictUsageDiskriminatif => 'Diskriminatif';

  @override
  String get dictWordTypeWord => 'Kata';

  @override
  String get dictWordTypeIdiom => 'Idiom';

  @override
  String get dictWordTypeProverb => 'Peribahasa';

  @override
  String get dictWordTypeExpression => 'Ungkapan';

  @override
  String get dictRelationSynonym => 'Sinonim';

  @override
  String get dictRelationAntonym => 'Antonim';

  @override
  String get dictRelationComponent => 'Komponen';

  @override
  String get dictRelationSeeAlso => 'Lihat juga';

  @override
  String get dictRelationDerivedFrom => 'Diturunkan dari';

  @override
  String get dictRelationVariantOf => 'Variasi dari';

  @override
  String get dictRelationNonstandardOf => 'Bentuk tidak baku dari';

  @override
  String get dictAppearsDerivedFrom => 'Kata turunan';

  @override
  String get dictAppearsVariantOf => 'Variasi bentuk';

  @override
  String get dictAppearsNonstandardOf => 'Bentuk tidak baku';

  @override
  String get dictAppearsHasComponent => 'Muncul dalam';

  @override
  String get dictVariantAlternative => 'Variasi penulisan';

  @override
  String get dictVariantInflection => 'Fleksi';

  @override
  String get dictVariantDerivation => 'Derivasi';

  @override
  String get dictVariantReduplication => 'Reduplikasi';

  @override
  String dictAttributionCreatedBy(String name) {
    return 'Diusulkan oleh $name';
  }

  @override
  String dictAttributionVerifiedBy(String name) {
    return 'Diverifikasi oleh $name';
  }

  @override
  String dictAttributionCreatedAndVerifiedBy(String name) {
    return 'Diusulkan dan diverifikasi oleh $name';
  }

  @override
  String get dictSpeakerAnonymous => 'Anonim';

  @override
  String get dictCopiedWord => 'Teks kata disalin';

  @override
  String get dictCopiedMeaning => 'Makna disalin';

  @override
  String get dictSearchHint => 'Cari kata Sambas...';

  @override
  String get dictSearchChip => 'Cari\nKata';

  @override
  String get dictAZ => 'Indeks\nA-Z';

  @override
  String get dictProposeChip => 'Tambah\nKata';

  @override
  String get dictDiscussionChip => 'Ruang\nDiskusi';

  @override
  String get dictDiscussionUnreadSemantics => 'Diskusi, ada chat baru';

  @override
  String dictDiscussionMentionSemantics(int count) {
    return 'Diskusi, $count pesan untukmu';
  }

  @override
  String get dictProposeWord => 'Usul kata baru';

  @override
  String get dictDiscussion => 'Ruang Diskusi';

  @override
  String get dictDiscussionSubtitle =>
      'Tanya arti atau bahas kata Sambas bareng warga';

  @override
  String get dictRecentActivity => 'Aktivitas terbaru';

  @override
  String get dictNoActivity => 'Belum ada aktivitas.';

  @override
  String get dictActivitySkeletonLine => 'aktivitas singkat satu baris';

  @override
  String get dictCitizenFallback => 'Warga Sambas';

  @override
  String dictLetterTitle(String letter) {
    return 'Huruf $letter';
  }

  @override
  String dictLetterSubtitle(String letter) {
    return 'Kata yang dimulai dengan huruf $letter.';
  }

  @override
  String dictLetterEmpty(String letter) {
    return 'Belum ada kata untuk huruf $letter.';
  }

  @override
  String get dictSeeAllWords => 'Lihat semua kata';

  @override
  String get dictSkeletonWord => 'kata Sambas contoh';

  @override
  String get dictLoading => 'Memuat...';

  @override
  String get dictMicPermissionTooltip =>
      'Izin mikrofon diperlukan untuk merekam pelafalan';

  @override
  String get dictMicPermissionTitle => 'Izin mikrofon';

  @override
  String get dictMicHeroTitle => 'Rekam pelafalan butuh akses mikrofon';

  @override
  String get dictMicHeroBody =>
      'Sebelum merekam, SambasKu meminta izin mikrofon. Ini hanya dipakai untuk fitur pelafalan - bukan untuk menyadap atau merekam di latar belakang.';

  @override
  String get dictMicFactsTitle => 'Yang perlu kamu tahu';

  @override
  String get dictMicFactRequiredTitle => 'Izin mikrofon wajib';

  @override
  String get dictMicFactRequiredBody =>
      'Tanpa izin, tombol rekam tidak bisa mulai. Kamu bisa mencabut izin kapan saja di Pengaturan perangkat.';

  @override
  String get dictMicFactDurationTitle => 'Maksimal 60 detik';

  @override
  String get dictMicFactDurationBody =>
      'Cukup untuk lemma atau contoh kalimat. Format suara AAC/m4a - tanpa video.';

  @override
  String get dictMicFactReviewTitle => 'Ditinjau sebelum tayang';

  @override
  String get dictMicFactReviewBody =>
      'Rekaman dikirim ke server SambasKu dan masuk antrean review. Nama penutur opsional - boleh kirim tanpa nama.';

  @override
  String get dictMicFactOnlyRecordTitle => 'Hanya saat kamu merekam';

  @override
  String get dictMicFactOnlyRecordBody =>
      'Mikrofon aktif hanya selama sesi rekam di layar ini. Tidak merekam diam-diam.';

  @override
  String get dictMicRequesting => 'Meminta izin...';

  @override
  String get dictMicGrant => 'Lanjutkan & izinkan mikrofon';

  @override
  String get dictMicLater => 'Nanti saja';

  @override
  String get dictCompleteTitle => 'Lengkapi kata';

  @override
  String get dictCompleteSubtitle =>
      'Pilih kata untuk ditambah maknanya, sinonim atau antonimnya, variasi penulisannya, contoh kalimatnya, tulis pelafalannya, atau rekam pelafalannya.';

  @override
  String get dictCompleteHint => 'Cari kata Sambas...';

  @override
  String get dictCompleteMinChars =>
      'Ketik minimal 2 huruf untuk mencari kata.';

  @override
  String dictCompleteNoMatch(String query) {
    return 'Tidak ada kata yang cocok dengan \"$query\".';
  }

  @override
  String get dictDetailTitle => 'Detail kata';

  @override
  String get dictChangeHistory => 'Riwayat perubahan';

  @override
  String get dictWordNotFound => 'Kata tidak ditemukan';

  @override
  String get dictPendingCheck => 'Menunggu pengecekan';

  @override
  String get dictUnverifiedWarning =>
      'Kata ini belum dicek tim SambasKu, jadi makna atau terjemahannya bisa saja kurang pas';

  @override
  String get dictReview => 'Tinjau';

  @override
  String get dictImageUnderReview => 'Gambar sedang dalam peninjauan.';

  @override
  String get dictLoginToReportPhoto => 'Masuk dulu untuk melaporkan foto';

  @override
  String get dictPhotoReportSent =>
      'Laporan terkirim. Foto tetap tayang sampai ditinjau.';

  @override
  String get dictSeeVerifiers => 'Lihat verifikator';

  @override
  String get dictLemmaTrustVerified => 'Terverifikasi';

  @override
  String get dictLemmaTrustPartial => 'Sebagian dicek';

  @override
  String get dictMeaningVerified => 'Makna terverifikasi';

  @override
  String get dictMeaningPendingCheck => 'Makna menunggu pengecekan';

  @override
  String dictPronunciationLine(String notation, String value) {
    return '$notation $value';
  }

  @override
  String get dictVariantsTitle => 'Variasi penulisan';

  @override
  String get dictVariantsAndDerived => 'Variasi & bentuk turunan';

  @override
  String get dictAppearsIn => 'Muncul dalam';

  @override
  String get dictRelatedMeanings => 'Makna terkait';

  @override
  String get dictImagePendingReview => 'Gambar menunggu tinjauan';

  @override
  String get dictViolenceImage =>
      'Foto berisi kekerasan, ketuk untuk menampilkan';

  @override
  String get dictImagePreview => 'Pratinjau gambar';

  @override
  String dictImageCounter(int index, int total) {
    final intl.NumberFormat indexNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String indexString = indexNumberFormat.format(index);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$indexString/$totalString';
  }

  @override
  String get dictLoginToSave => 'Masuk dulu untuk menyimpan kata';

  @override
  String get dictShareLink => 'Bagikan tautan';

  @override
  String get dictShareLinkSubtitle =>
      'Kirim link detail kata ke WhatsApp, grup, dan aplikasi lain';

  @override
  String get dictShareCard => 'Bagikan kartu';

  @override
  String get dictShareCardSubtitle =>
      'Buat kartu untuk cerita IG, WhatsApp, dan lainnya';

  @override
  String get dictActionShare => 'Bagikan';

  @override
  String get dictActionSuggest => 'Usulkan';

  @override
  String get dictActionReport => 'Lapor';

  @override
  String get dictActionMore => 'Lainnya';

  @override
  String get dictWordActionsTitle => 'Aksi';

  @override
  String get dictSuggestEditSubtitle =>
      'Usulkan perbaikan lemma, makna, atau contoh';

  @override
  String dictPhotoCountBadge(int count) {
    return '$count';
  }

  @override
  String get dictLoginToSuggest => 'Masuk dulu untuk mengusulkan perubahan';

  @override
  String get dictReportEntry => 'Laporkan entri';

  @override
  String get dictReportEntrySubtitle =>
      'Untuk entri yang tidak layak tayang, bukan perbaikan isi';

  @override
  String get dictLoginToReportEntry => 'Masuk dulu untuk melaporkan entri';

  @override
  String get dictEntryReportSent =>
      'Laporan terkirim. Entri tetap tayang sampai ditinjau.';

  @override
  String get dictReportPhoto => 'Laporkan foto';

  @override
  String get dictReportPhotoSubtitle =>
      'Foto bermasalah ditandai agar orang lain harus ketuk dulu sebelum melihat';

  @override
  String get dictPhotoReportThanks => 'Laporan foto terkirim. Terima kasih.';

  @override
  String get dictMostSupported => 'Paling didukung';

  @override
  String get dictTopSupportedChip => 'Top';

  @override
  String dictContributionBy(String name) {
    return 'oleh $name';
  }

  @override
  String get dictNoTranslation => 'Belum ada terjemahan';

  @override
  String get dictExampleAudio => 'Audio contoh';

  @override
  String get dictCopyMeaning => 'Salin makna';

  @override
  String get dictSuggestMeaning => 'Usulkan perubahan';

  @override
  String get dictSuggestMeaningSubtitle =>
      'Makna ini langsung terpilih di form usulan';

  @override
  String get dictMeaningActionsTitle => 'Aksi makna';

  @override
  String get dictReportMeaning => 'Laporkan makna';

  @override
  String get dictReportMeaningSubtitle => 'Kirim ke antrean verifikator';

  @override
  String get dictDeleteMeaning => 'Hapus makna';

  @override
  String get dictDeleteMeaningSubtitle =>
      'Langsung hilangkan makna ini dari entri';

  @override
  String get dictDeleteMeaningConfirmTitle => 'Hapus makna ini?';

  @override
  String get dictDeleteMeaningConfirmBody =>
      'Makna akan dihapus dari entri. Tindakan ini untuk makna yang kurang sesuai.';

  @override
  String get dictDeleteMeaningConfirm => 'Hapus';

  @override
  String get dictDeleteMeaningCancel => 'Batal';

  @override
  String get dictDeleteMeaningSuccess => 'Makna dihapus';

  @override
  String get dictDeleteMeaningLastBlocked =>
      'Tidak bisa menghapus makna terakhir. Tarik entri atau usulkan perbaikan.';

  @override
  String get dictLoginToReportMeaning => 'Masuk dulu untuk melaporkan makna';

  @override
  String get dictMeaningReportSent =>
      'Laporan makna terkirim. Makna tetap tayang sampai ditinjau.';

  @override
  String get reviewHomeMeaningReportTitle => 'Laporan makna';

  @override
  String get reviewHomeMeaningReportSubtitle =>
      'Tinjau makna yang dilaporkan user';

  @override
  String get reviewHomeMeaningReportWaiting => 'Ada laporan menunggu';

  @override
  String get reviewMeaningReportQueueTitle => 'Laporan makna';

  @override
  String get reviewMeaningReportQueueEmpty => 'Belum ada laporan makna terbuka';

  @override
  String get reviewMeaningReportQueueLoadFailed => 'Gagal memuat laporan makna';

  @override
  String get reviewMeaningReportDetailTitle => 'Detail laporan makna';

  @override
  String get reviewMeaningReportRemove => 'Hapus makna';

  @override
  String get reviewMeaningReportDismiss => 'Tolak laporan';

  @override
  String get reviewMeaningReportRemovedToast =>
      'Makna dihapus, laporan ditutup';

  @override
  String get reviewMeaningReportDismissedToast => 'Laporan ditolak';

  @override
  String get dictSkeletonLemma => 'lemma contoh kata';

  @override
  String get dictSkeletonWordClass => 'Nomina';

  @override
  String get dictSkeletonComment =>
      'isi komentar skeleton beberapa kata di sini';

  @override
  String get dictSkeletonDefinition =>
      'Definisi makna singkat untuk skeleton layout';

  @override
  String get dictSkeletonExampleTranslation => 'terjemahan contoh';

  @override
  String get dictSkeletonUsername => 'nama pengguna';

  @override
  String dictRoleVerifier(String label) {
    return '$label, Verifikator';
  }

  @override
  String get dictAttribution => 'Atribusi';

  @override
  String get dictSeeProfile => 'Lihat profil';

  @override
  String dictProfileOf(String username) {
    return 'Profil $username';
  }

  @override
  String get dictListTitle => 'Daftar Kata A-Z';

  @override
  String get dictLangSambas => 'Sambas';

  @override
  String get dictLangIndonesia => 'Indonesia';

  @override
  String get dictSearchDirectionToIndonesia => 'Sambas → Indonesia';

  @override
  String get dictSearchDirectionToSambas => 'Indonesia → Sambas';

  @override
  String get dictSearchDirectionToIndonesiaShort => 'SBS → IDN';

  @override
  String get dictSearchDirectionToSambasShort => 'IDN → SBS';

  @override
  String get dictSearchDirectionToggleSemanticsToIndonesia =>
      'Arah pencarian Sambas. Ketuk untuk cari makna bahasa Indonesia.';

  @override
  String get dictSearchDirectionToggleSemanticsToSambas =>
      'Arah pencarian Indonesia. Ketuk untuk cari lemma bahasa Sambas.';

  @override
  String get dictSearchIndonesianHint => 'Cari kata Indonesia...';

  @override
  String get dictSearchSambasHint => 'Cari kata Sambas...';

  @override
  String get dictSearchCommitHint =>
      'Tekan Enter atau Cari untuk mencatat kata yang belum ada.';

  @override
  String get dictCategory => 'Kategori';

  @override
  String get dictWordListHeaderTitle => 'Cari kata';

  @override
  String get dictCategoryDrawerTitle => 'Kategori';

  @override
  String get dictFilterDrawerTitle => 'Filter';

  @override
  String get dictSearchMatchSection => 'Mode pencarian';

  @override
  String get dictSearchMatchContainsTitle => 'Teks utuh';

  @override
  String get dictSearchMatchContainsSubtitle =>
      'Cari lemma yang memuat tulisan kamu berurutan.';

  @override
  String get dictSearchMatchTokensAnyTitle => 'Salah satu kata';

  @override
  String get dictSearchMatchTokensAnySubtitle =>
      'Cocok kalau ada kata yang kamu ketik (boleh tidak berurutan).';

  @override
  String get dictFilterCategorySheetTitle => 'Pilih kategori';

  @override
  String get dictFilterCategoryAll => 'Semua kategori';

  @override
  String dictFilterCategoryCount(int count) {
    return '$count dipilih';
  }

  @override
  String get dictFilterEnrichmentSection => 'Kelengkapan';

  @override
  String get dictFilterHasAudio => 'Ada rekaman suara';

  @override
  String get dictFilterHasImage => 'Ada gambar';

  @override
  String get dictFilterHasExample => 'Ada contoh';

  @override
  String get dictFilterHasPronunciation => 'Ada pelafalan (teks)';

  @override
  String get dictFilterReset => 'Reset';

  @override
  String get dictCategoryDrawerAll => 'Semua kategori';

  @override
  String get dictCategoryFilterOpen => 'Filter kata';

  @override
  String get dictCategoryDrawerApply => 'Terapkan';

  @override
  String get dictSearchIndonesianEmpty =>
      'Ketik kata Indonesia untuk mencari terjemahannya di Sambas.';

  @override
  String get dictNoPublishedWord => 'Belum ada kata terbit.';

  @override
  String dictNoMatchFor(String query) {
    return 'Tidak ada kata untuk \"$query\"';
  }

  @override
  String get dictNotInDictionary =>
      'Belum ada di kamus. Usulkan supaya bisa dicari orang lain.';

  @override
  String get dictProposeThisWord => 'Usul kata ini';

  @override
  String get hotTopicsTitle => 'Sorotan hari ini';

  @override
  String get hotTopicsTabSearched => 'Dicari warga';

  @override
  String get hotTopicsTabProposed => 'Usulan';

  @override
  String get hotTopicsTabNearThreshold => 'Terpopuler';

  @override
  String get hotTopicsTabEmpty => 'Belum ada data';

  @override
  String get hotTopicsTabEmptySearchedBody =>
      'Belum ada kata yang dicari warga tapi belum ada di kamus.';

  @override
  String get hotTopicsTabEmptyProposedBody =>
      'Belum ada usulan kata yang menunggu peninjauan.';

  @override
  String get hotTopicsTabEmptyNearBody =>
      'Belum ada kata terpopuler dalam 2 hari terakhir.';

  @override
  String get hotTopicsTabCheck => 'Perlu dicek';

  @override
  String get hotTopicsTabHits => 'Terpopuler';

  @override
  String get hotTopicsTabHitsBlurb =>
      'Halaman kata yang paling sering dibuka warga';

  @override
  String get hotTopicsTabEmptyViewedBody =>
      'Belum ada kata terpopuler dalam 2 hari terakhir.';

  @override
  String get hotTopicsTabProposedBlurb => 'Usulan kata menunggu peninjauan';

  @override
  String get hotTopicsTabSearchedBlurb => 'Dicari warga dan belum ada di kamus';

  @override
  String get hotTopicsTabCheckBlurb => 'Makna yang dapat downvote dari warga';

  @override
  String get hotTopicsTabVerified => 'Baru';

  @override
  String get hotTopicsTabVerifiedBlurb => 'Baru diverifikasi - 10 terbaru';

  @override
  String get hotTopicsTabEmptyVerifiedBody =>
      'Belum ada kata yang baru diverifikasi.';

  @override
  String get hotTopicsTabCommented => 'Dikomentari';

  @override
  String get hotTopicsTabCommentedBlurb => 'Lemma yang baru dikomentari';

  @override
  String get hotTopicsTabEmptyCommentedBody =>
      'Belum ada lemma yang baru dikomentari.';

  @override
  String hotTopicsVerifiedMeta(String when) {
    return 'diverifikasi $when';
  }

  @override
  String hotTopicsCommentedMeta(String count, String when) {
    return '$count komentar · $when';
  }

  @override
  String get hotTopicsTabEmptyCheckBody =>
      'Belum ada makna yang dapat downvote dari warga.';

  @override
  String get hotTopicsBackfillHint => 'Sebagian dari 7 hari terakhir.';

  @override
  String get hotTopicsTitleShort => 'Sorotan';

  @override
  String get hotTopicsTitleWindow24h => 'Sorotan 24 jam terakhir';

  @override
  String get hotTopicsTitleWindow7d => 'Sorotan 7 hari terakhir';

  @override
  String get hotTopicsTitleWindow30d => 'Sorotan 30 hari terakhir';

  @override
  String get hotTopicsOpenFullList => 'Lihat semua sorotan';

  @override
  String get hotTopicsSettingsTitle => 'Atur tampilan';

  @override
  String get hotTopicsSettingsWindow => 'Jendela waktu';

  @override
  String get hotTopicsSettingsWindow24h => '24 jam terakhir';

  @override
  String get hotTopicsSettingsWindow7d => '7 hari terakhir';

  @override
  String get hotTopicsSettingsWindow30d => '30 hari terakhir';

  @override
  String get hotTopicsSettingsLimit => 'Jumlah baris';

  @override
  String hotTopicsSettingsLimitCount(int count) {
    return '$count baris';
  }

  @override
  String hotTopicsBackfillHintDays(int days) {
    return 'Sebagian dari $days hari terakhir.';
  }

  @override
  String hotTopicsMetaSummary(int inWindow, int shown) {
    return '$inWindow dalam jendela · $shown ditampilkan';
  }

  @override
  String get hotTopicsOutsideWindow => 'Luar jendela';

  @override
  String get hotTopicsViewedDayFootnote =>
      'Hit Terpopuler pakai hari kalender WIB, bukan jam.';

  @override
  String get hotTopicsProposedSubtitle => 'Usulan baru';

  @override
  String get hotTopicsEmptySlot => '-';

  @override
  String hotTopicsViewCount(String count) {
    return '$count× dibuka';
  }

  @override
  String hotTopicsDownvoteCount(String count) {
    return '$count× perlu di cek';
  }

  @override
  String get dictAddPronunciationTitle => 'Tambah pelafalan';

  @override
  String get dictAddPronunciationBody =>
      'Tempel teks IPA dari kamus atau generator. Disimpan tanpa garis miring; di layar tetap tampil /.../.';

  @override
  String get dictAddPronunciationHint => 'Contoh: sa.dap atau /sa.dap/';

  @override
  String get dictAddPronunciationPaste => 'Tempel';

  @override
  String get dictAddPronunciationSubmit => 'Simpan';

  @override
  String get dictAddPronunciationSaving => 'Menyimpan...';

  @override
  String get dictAddPronunciationEmpty => 'Pelafalan tidak boleh kosong';

  @override
  String get dictAddPronunciationSuccess => 'Pelafalan disimpan';

  @override
  String get dictAddPronunciationFailed => 'Gagal menyimpan pelafalan';

  @override
  String get dictLoginToAddPronunciation =>
      'Masuk dulu untuk menambah pelafalan';

  @override
  String get dictPronunciationClipboardEmpty => 'Clipboard kosong';

  @override
  String get dictRecMicPermissionTitle =>
      'Izin mikrofon diperlukan untuk rekam pelafalan';

  @override
  String get dictRecMicUnavailable => 'Mikrofon tidak tersedia';

  @override
  String get dictRecSaveFailed => 'Rekaman gagal disimpan';

  @override
  String get dictRecStoppedInactive =>
      'Rekaman dihentikan karena aplikasi tidak aktif';

  @override
  String get dictRecTooShort =>
      'Rekaman terlalu singkat - coba ucapkan sekali lagi dengan jelas';

  @override
  String get dictRecTooQuiet =>
      'Suara terdengar pelan - dekatkan mikrofon lalu rekam ulang';

  @override
  String dictRecClipTooShort(String min) {
    return 'Potongan terlalu pendek (min $min dtk)';
  }

  @override
  String get dictRecPreviewFailed =>
      'Gagal memutar pratinjau. Coba rekam ulang atau potong ulang.';

  @override
  String get dictRecLicenseTitle => 'Publikasi & Lisensi Rekaman';

  @override
  String get dictRecLicenseBody =>
      'Suara penutur akan dipublikasikan di SambasKu (situs dan aplikasi) di bawah lisensi CC BY-SA 4.0, dan bisa didengar siapa saja.\n\nPastikan penutur yang bersuara tahu dan setuju rekamannya dipakai. Penutur tidak harus punya aplikasi, cukup setuju saat kamu merekam. Rekaman bisa diminta dihapus kapan saja lewat mail@sambasku.com.';

  @override
  String get dictRecAgree => 'Saya setuju';

  @override
  String get dictRecNoRecording =>
      'Belum ada rekaman. Rekam dulu sebelum mengirim.';

  @override
  String get dictRecNoDisplayName =>
      'Nama tampilan tidak tersedia. Matikan opsi nama, atau perbarui profil dulu.';

  @override
  String get dictRecTrimFailed =>
      'Gagal memotong audio. Sesuaikan rentang lalu coba kirim lagi.';

  @override
  String get dictRecTooMany => 'Terlalu banyak, coba lagi nanti';

  @override
  String get dictRecThanks => 'Terima kasih, rekaman menunggu pengecekan';

  @override
  String get dictRecDialectOptional => 'Dialek (opsional)';

  @override
  String dictRecMaxSecondsHint(int max) {
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'Maksimal $maxString detik · cukup 1-2 kali baca kalimat';
  }

  @override
  String dictRecMaxSecondsHintSpeak(int max) {
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'Maksimal $maxString detik · cukup 1-2 kali ucapan';
  }

  @override
  String get dictRecWaitUpload => 'Tunggu hingga pengiriman selesai';

  @override
  String get dictRecFinishOrCancel => 'Selesaikan atau batalkan rekaman dulu';

  @override
  String get dictRecSay => 'Ucapkan';

  @override
  String get dictRecIncludeName => 'Cantumkan nama saya sebagai penutur';

  @override
  String get dictRecNoDisplayNameShort => 'Nama tampilan belum ada di profil';

  @override
  String get dictRecAnonymous => 'Tanpa nama (Anonim)';

  @override
  String get dictRecFollowProfileName => 'Mengikuti nama tampilan di profilmu';

  @override
  String get dictRecHoldHint =>
      'Tahan untuk rekam, lepas untuk stop · ketuk singkat untuk kunci';

  @override
  String dictRecRecording(int elapsed, int max) {
    final intl.NumberFormat elapsedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String elapsedString = elapsedNumberFormat.format(elapsed);
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'Merekam... ${elapsedString}s / ${maxString}s';
  }

  @override
  String get dictRecReleaseToStop => 'Lepas untuk stop';

  @override
  String get dictRecStop => 'Stop';

  @override
  String get dictRecStart => 'Mulai rekam';

  @override
  String get dictRecMicLevel => 'Level mikrofon · ketuk tombol untuk stop';

  @override
  String get dictRecTrim => 'Potong rekaman';

  @override
  String get dictRecPreparingEditor => 'Menyiapkan editor...';

  @override
  String dictRecTrimRange(String selection, String total) {
    return 'Geser rentang ($selection dari $total).';
  }

  @override
  String get dictRecTrimSelectionLabel => 'Bagian terpilih yang akan dikirim.';

  @override
  String get dictRecWaveformUnavailable =>
      'Waveform tidak tersedia - geser slider untuk memotong';

  @override
  String get dictRecPause => 'Jeda';

  @override
  String get dictRecPreview => 'Pratinjau';

  @override
  String get dictRecAgreeBeforeSend =>
      'Tekan Kirim untuk setuju soal publikasi & lisensi rekaman';

  @override
  String get dictRecRerecord => 'Rekam ulang';

  @override
  String get dictRecSending => 'Mengirim...';

  @override
  String get dictRecSend => 'Kirim';

  @override
  String get dictRecLevelSemantic => 'Level mikrofon';

  @override
  String get dictWordOfDay => 'Kata hari ini';

  @override
  String get dictWordOfDayShownToday =>
      'Ditampilkan hari ini · baru minggu ini';

  @override
  String get dictWordOfDayRotates =>
      'Ditampilkan hari ini, berganti setiap hari';

  @override
  String get dictSkeletonLemmaShort => 'lemma contoh';

  @override
  String get dictSkeletonGloss => 'arti pertama satu baris';

  @override
  String get authSignInCanceled => 'Masuk dibatalkan';

  @override
  String get authRegisterFirst =>
      'Daftar dulu ya supaya bisa setujui ketentuan';

  @override
  String get authReloginTitle => 'Masuk kembali';

  @override
  String get authReloginBody =>
      'Masuk dengan akunmu agar peran Verifikator aktif.';

  @override
  String get authIdentifierLabel => 'Email atau Username';

  @override
  String get authIdentifierHint => 'email@contoh.com / username';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authForgotPasswordQuestion => 'Lupa password?';

  @override
  String get authSubmitting => 'Memproses...';

  @override
  String get authLoginAction => 'Masuk';

  @override
  String get authNoAccountPrefix => 'Belum punya akun? ';

  @override
  String get authRegisterAction => 'Daftar';

  @override
  String get authContinueAnonymous => 'Lanjut tanpa akun (Anonim)';

  @override
  String get authReportIssue => 'Laporkan masalah';

  @override
  String get authEmailUnverifiedTitle => 'Email belum diverifikasi';

  @override
  String get authEmailUnverifiedBody =>
      'Cek email kamu untuk kode OTP 6 karakter 0-9A-Z, verifikasi dulu sebelum masuk.';

  @override
  String get authVerifyNow => 'Verifikasi sekarang';

  @override
  String get authLater => 'Nanti saja';

  @override
  String get authRateLimitedFallback => 'Coba lagi dalam beberapa saat';

  @override
  String get authForgotTitle => 'Lupa password';

  @override
  String get authResetTitle => 'Atur ulang password';

  @override
  String get authForgotBody =>
      'Tulis email akunmu. Kalau terdaftar, kami kirim kode 6 karakter 0-9A-Z ke email.';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authSendCode => 'Kirim kode reset';

  @override
  String get authSending => 'Mengirim...';

  @override
  String get authOauthAccountTitle => 'Akun OAuth';

  @override
  String get authRegisterTitle => 'Daftar';

  @override
  String get authRegisterHeadline => 'Buat akun Kontributor';

  @override
  String get authRegisterBody =>
      'Kami kirim kode 6 karakter 0-9A-Z ke emailmu. Verifikasi dulu sebelum masuk ya.';

  @override
  String get authNameLabel => 'Nama';

  @override
  String get authPhoneOptionalLabel => 'No. HP (opsional)';

  @override
  String get authPasswordHint => 'Minimal 8 karakter, huruf + angka';

  @override
  String get authConfirmPasswordLabel => 'Konfirmasi Password';

  @override
  String get authAgreeTerms => 'Saya setuju Syarat dan Ketentuan';

  @override
  String get authReadFullDoc => 'Baca dokumen lengkap di SambasKu';

  @override
  String get authRegisterWithGoogle => 'Daftar dengan Google';

  @override
  String get authRegisterWithGithub => 'Daftar dengan GitHub';

  @override
  String get authHaveAccount => 'Sudah punya akun? Masuk';

  @override
  String get authRegisterCanceled => 'Daftar dibatalkan';

  @override
  String get authLegalLoadFailed => 'Gagal memuat dokumen legal';

  @override
  String get authResetCodeSent => 'Kode baru dikirim ke email';

  @override
  String get authResetSuccess => 'Password berhasil direset';

  @override
  String get authNewPasswordTitle => 'Password baru';

  @override
  String get authResetLinkBody =>
      'Tautan diterima. Buat password baru (minimal 8 karakter, huruf + angka).';

  @override
  String authResetCodeBody(String email) {
    return 'Masukkan kode 6 karakter 0-9A-Z yang dikirim ke $email (berlaku 10 menit), lalu password baru.';
  }

  @override
  String get authResetAskCode =>
      'Minta kodenya dulu di halaman lupa password ya.';

  @override
  String get authResetCodeLabel => 'Kode Reset Password';

  @override
  String get authConfirmNewPassword => 'Konfirmasi password baru';

  @override
  String get authSavePassword => 'Simpan password';

  @override
  String get authResendCode => 'Kirim ulang kode';

  @override
  String authResendCodeCountdown(String time) {
    return 'Kirim ulang kode ($time)';
  }

  @override
  String get authPasswordMismatch => 'Konfirmasi password tidak sama';

  @override
  String get authVerifyTitle => 'Verifikasi email';

  @override
  String get authEnterCode => 'Masukkan kode 6 karakter';

  @override
  String get authEmailMissing =>
      'Emailnya tidak ada. Balik ke daftar atau masuk lagi ya.';

  @override
  String authCodeSentTo(String email) {
    return 'Kode dikirim ke $email (berlaku 10 menit).';
  }

  @override
  String get authOtpLabel => 'Kode OTP';

  @override
  String get authVerifyAction => 'Verifikasi';

  @override
  String get authResendOk => 'Kalau email terdaftar, kode baru sudah dikirim.';

  @override
  String get authLegalSheetTitle => 'Syarat dan Kebijakan Privasi';

  @override
  String get authLegalSheetBody =>
      'Kamu masuk lewat Google, GitHub, atau Facebook, jadi kami belum punya catatan persetujuanmu. Silakan baca dulu dokumen di bawah ini, ya.';

  @override
  String authTermsTileSubtitle(String version) {
    return 'Ketentuan pemakaian layanan. Versi $version.';
  }

  @override
  String authPrivacyTileSubtitle(String version) {
    return 'Data apa yang kami simpan dan bagaimana kami menjaganya. Versi $version.';
  }

  @override
  String get authReadTerms => 'Baca Syarat dan Ketentuan';

  @override
  String get authReadPrivacy => 'Baca Kebijakan Privasi';

  @override
  String get authDocsUnavailableTitle => 'Dokumennya belum ke-load';

  @override
  String get authDocsUnavailableBody =>
      'Koneksinya mungkin sedang kurang bagus. Coba muat lagi ya.';

  @override
  String get authLegalNotReady =>
      'Dokumennya belum siap di server. Coba sebentar lagi ya.';

  @override
  String get authReload => 'Coba muat lagi';

  @override
  String get authStopAnytime =>
      'Belum siap setuju? Kamu bisa keluar dulu, kapan saja.';

  @override
  String get authAcceptAndContinue => 'Setuju, lanjut';

  @override
  String get authSaving => 'Menyimpan...';

  @override
  String get authExit => 'Keluar dulu';

  @override
  String get authConsentSaveFailed =>
      'Gagal menyimpan persetujuan. Coba lagi ya.';

  @override
  String get authSignInWithGoogle => 'Masuk dengan Google';

  @override
  String get authSignInWithGithub => 'Masuk dengan GitHub';

  @override
  String get authGoogleUnavailable =>
      'Masuk dengan Google belum siap di perangkat ini. Coba lagi dalam beberapa saat.';

  @override
  String get authGoogleFailed => 'Tidak bisa masuk dengan Google. Coba lagi.';

  @override
  String get authGithubUnavailable =>
      'Masuk dengan GitHub belum siap di perangkat ini. Coba lagi dalam beberapa saat.';

  @override
  String get authGithubFailed => 'Tidak bisa masuk dengan GitHub. Coba lagi.';

  @override
  String get authSignInWithApple => 'Masuk dengan Apple';

  @override
  String get authRegisterWithApple => 'Daftar dengan Apple';

  @override
  String get authAppleUnavailable =>
      'Masuk dengan Apple belum siap di perangkat ini.';

  @override
  String get authAppleFailed => 'Tidak bisa masuk dengan Apple. Coba lagi.';

  @override
  String get authTermsTitle => 'Syarat dan Ketentuan';

  @override
  String get authPrivacyTitle => 'Kebijakan Privasi';

  @override
  String get authRegisterFailed => 'Registrasi gagal';

  @override
  String get authLoginFailed => 'Login gagal';

  @override
  String get authVerifyFailed => 'Verifikasi gagal';

  @override
  String get authResetDone => 'Password berhasil direset';

  @override
  String get authServerUnreachable =>
      'Gagal terhubung ke server. Coba lagi dalam beberapa saat.';

  @override
  String get feedCategoryAll => 'Semua';

  @override
  String get feedCategorySearchMiss => 'Pencarian warga';

  @override
  String get feedCategoryCorrection => 'Perbaikan';

  @override
  String get feedCategoryExplore => 'Eksplorasi';

  @override
  String get feedCategoryJinye => 'Jinye';

  @override
  String get feedCategoryAnnouncement => 'Pengumuman';

  @override
  String get feedCategoryJoined => 'Warga';

  @override
  String get feedCategoryForYou => 'Rekomendasi';

  @override
  String get feedCategoryTrending => 'Trending';

  @override
  String get feedHashtagTrendingError =>
      'Gagal memuat tag yang sedang dibicarakan';

  @override
  String get feedReasonViewed => 'Ramai dilihat';

  @override
  String get feedReasonCommented => 'Ramai dibahas';

  @override
  String get feedReasonGeneric => 'Ramai';

  @override
  String get feedReasonGoing => 'Banyak yang mau datang';

  @override
  String get feedReasonReacted => 'Banyak yang bereaksi';

  @override
  String get feedReasonSearched => 'Ramai dicari';

  @override
  String get feedKindWord => 'Kata';

  @override
  String get feedKindComment => 'Komentar';

  @override
  String get feedKindVote => 'Penilaian';

  @override
  String get feedKindDiscussion => 'Diskusi';

  @override
  String get feedKindImage => 'Foto';

  @override
  String get feedKindAudio => 'Rekaman suara';

  @override
  String get feedBodyAudioOnly => 'Rekaman suara';

  @override
  String get feedAudioPreviewSemantics => 'Pratinjau rekaman suara';

  @override
  String get feedKindPronunciation => 'Cara baca';

  @override
  String get feedKindExample => 'Contoh';

  @override
  String get feedKindSearchMiss => 'Kata tidak ditemukan';

  @override
  String get feedKindWelcome => 'Bergabung';

  @override
  String get feedKindShare => 'Bagikan';

  @override
  String get feedKindSuggestion => 'Usulan';

  @override
  String get feedKindContribution => 'Usulan kata baru';

  @override
  String get feedKindVerification => 'Verifikasi';

  @override
  String get feedKindAnnouncement => 'Pengumuman';

  @override
  String get feedKindPlacePhoto => 'Foto wisata';

  @override
  String get feedKindPlace => 'Wisata';

  @override
  String get feedKindEvent => 'Acara';

  @override
  String get feedKindKarya => 'Karya';

  @override
  String get feedKindUsaha => 'Usaha';

  @override
  String get feedKindLayanan => 'Layanan';

  @override
  String get feedKindCulinary => 'Kuliner';

  @override
  String get feedKindPantun => 'Pantun';

  @override
  String get feedKindJinye => 'Jinye';

  @override
  String get feedKindBekesah => 'Bekesah';

  @override
  String get feedKindArticle => 'Artikel';

  @override
  String get feedCtaReview => 'Tinjau usulan';

  @override
  String get feedCtaVote => 'Ikut menilai';

  @override
  String get feedCtaSeeMeaning => 'Lihat arti';

  @override
  String get feedCtaReply => 'Balas';

  @override
  String get feedCtaDiscuss => 'Ikut diskusi';

  @override
  String get feedCtaSeePantun => 'Lihat pantun';

  @override
  String get feedCtaSeeJinye => 'Lihat Jinye';

  @override
  String get feedCtaSeeBekesah => 'Lihat Bekesah';

  @override
  String get feedCtaSeePhoto => 'Lihat foto';

  @override
  String get feedCtaListen => 'Dengarkan';

  @override
  String get feedCtaSeePronunciation => 'Lihat cara baca';

  @override
  String get feedCtaSeeExample => 'Lihat contoh';

  @override
  String get feedCtaHelpFill => 'Bantu isi';

  @override
  String get feedCtaSeeWelcome => 'Sapa';

  @override
  String get welcomeDetailTitle => 'Sapaan';

  @override
  String get welcomeDetailHint =>
      'Tulis sapaan singkat buat warga yang baru bergabung.';

  @override
  String get welcomeDetailLoadFailed =>
      'Profil tidak bisa dimuat. Coba lagi ya.';

  @override
  String get welcomeCommentsTitle => 'Sapaan';

  @override
  String get welcomeCommentsEmpty => 'Belum ada sapaan. Jadi yang pertama yuk.';

  @override
  String get welcomeCommentHint => 'Tulis sapaan...';

  @override
  String get feedCtaSeeProfile => 'Lihat profil';

  @override
  String get feedCtaSeeCard => 'Lihat kartu';

  @override
  String get feedKindLeaderboard => 'Peringkat';

  @override
  String get feedCtaSeeLeaderboard => 'Lihat peringkat';

  @override
  String get feedCtaSeeSuggestion => 'Lihat usulan';

  @override
  String get feedCtaSeeWord => 'Lihat kata';

  @override
  String get feedCtaReadAnnouncement => 'Baca pengumuman';

  @override
  String get feedCtaSeePlace => 'Lihat tempat';

  @override
  String get feedCtaSeeEvent => 'Lihat acara';

  @override
  String get feedCtaSeeKarya => 'Lihat karya';

  @override
  String get feedCtaSeeUsaha => 'Lihat usaha';

  @override
  String get feedCtaSeeLayanan => 'Lihat layanan';

  @override
  String get feedCtaSeeCulinary => 'Lihat kuliner';

  @override
  String get feedCtaSeeArticle => 'Lihat artikel';

  @override
  String get feedActorFallback => 'Warga';

  @override
  String get feedPendingToast => 'Kata ini masih menunggu tinjauan verifikator';

  @override
  String get feedLoadFailed => 'Gagal memuat aktivitas.';

  @override
  String get announcementTitle => 'Pengumuman';

  @override
  String get announcementGone => 'Pengumuman tidak lagi tersedia.';

  @override
  String get announcementPinnedTitle => 'Pengumuman Prioritas';

  @override
  String get announcementPinnedEmpty => 'Tidak ada pengumuman yang dipin';

  @override
  String get announcementPinnedLoadFailed => 'Gagal memuat pengumuman';

  @override
  String get announcementPinnedBadge => 'Dipin';

  @override
  String get announcementExpiredBadge => 'Berakhir';

  @override
  String get announcementExpiredNote =>
      'Pengumuman ini sudah berakhir, tapi tetap bisa dibaca.';

  @override
  String get announcementOpenLink => 'Buka tautan';

  @override
  String announcementSemantics(String title) {
    return 'Pengumuman: $title';
  }

  @override
  String announcementSemanticsExpired(String title) {
    return 'Pengumuman: $title, sudah berakhir';
  }

  @override
  String announcementInAppHost(String host) {
    return '$host · buka di aplikasi';
  }

  @override
  String get announcementSkeletonTitle => 'Judul Pengumuman';

  @override
  String get announcementSkeletonBody =>
      'Isi pengumuman singkat untuk skeleton';

  @override
  String get announcementBannerSemantics => 'Judul pengumuman prioritas';

  @override
  String get announcementBannerPreview => 'cuplikan isi pengumuman';

  @override
  String get feedContributeMenu => 'Menu kontribusi';

  @override
  String get feedContributeNewWord => 'Usul kata baru';

  @override
  String get feedContributeNewWordSubtitle =>
      'Kata Sambas belum ada di kamus? Tambahkan sendiri';

  @override
  String get feedContributeWritePronunciation => 'Tulis pelafalan';

  @override
  String get feedContributeWritePronunciationSubtitle =>
      'Tambah notasi IPA untuk kata di kartu nilai saat ini';

  @override
  String get feedContributeRecordPronunciation => 'Rekam pelafalan';

  @override
  String get feedContributeRecordPronunciationSubtitle =>
      'Rekam suara lemma untuk kata di kartu nilai saat ini';

  @override
  String get voteDeckPronunciationNoCard =>
      'Belum ada kartu nilai. Cari kata lewat Lengkapi kata dulu.';

  @override
  String get feedContributeSearchMiss => 'Dicari warga';

  @override
  String get feedContributePeriksaKata => 'Periksa kata';

  @override
  String get periksaKataHeroSubtitle =>
      'Bantu pastikan makna di kamus sudah tepat.';

  @override
  String get feedPeriksaKataStubBody =>
      'Halaman Periksa Kata segera tersedia. Sementara ini kamu masih bisa nilai kata di kartu di bawah.';

  @override
  String get periksaKataLoginPrompt => 'Masuk dulu untuk memeriksa kata';

  @override
  String get periksaKataSearchHint => 'Cari lemma…';

  @override
  String get periksaKataEmpty => 'Belum ada makna menunggu pengecekan';

  @override
  String get periksaKataSearchEmpty => 'Tidak ketemu lemma itu';

  @override
  String get periksaKataAgree => 'Sudah pas';

  @override
  String get periksaKataDisagree => 'Perlu dicek ulang';

  @override
  String get periksaKataVotedAgree => 'Voting kamu sudah tercatat';

  @override
  String get periksaKataVotedDisagree => 'Voting kamu sudah tercatat';

  @override
  String get periksaKataSkip => 'Lewati';

  @override
  String get periksaKataSkipSemantics => 'Lewati, saya tidak tahu';

  @override
  String get periksaKataSkipSwipeHint => 'Geser kiri untuk lewati';

  @override
  String get periksaKataHistoryTitle => 'Riwayat pemeriksaan';

  @override
  String get periksaKataHistoryEmpty => 'Belum ada riwayat pemeriksaan';

  @override
  String get periksaKataFilterAll => 'Semua';

  @override
  String get periksaKataFilterPending => 'Menunggu';

  @override
  String get periksaKataFilterVerified => 'Terverifikasi';

  @override
  String get periksaKataFilterRejected => 'Ditolak';

  @override
  String get feedContributeSearchMissSubtitle =>
      'Kata yang dicari warga tapi belum ketemu. Bantu isi artinya';

  @override
  String get feedContributeDiscussion => 'Ruang diskusi';

  @override
  String get feedContributeDiscussionSubtitle =>
      'Tanya arti atau bahas kata Sambas bareng warga';

  @override
  String get feedVoteDeckHint => 'Bantu nilai agar arti kata lebih akurat';

  @override
  String get feedGuideTitle => 'Kartu bisa digeser untuk menilai';

  @override
  String get feedGuideBody =>
      'Gunakan jari untuk menggeser kartu kata:\n• Geser kanan → \"Sudah pas\" (arti sudah benar)\n• Geser kiri → \"Perlu dicek ulang\" (arti kurang tepat)\n• Geser ke atas → \"Lewati\" (ragu / belum yakin)';

  @override
  String get feedGuideBarrier => 'Panduan kontribusi';

  @override
  String get profileActivityFilterAll => 'Semua';

  @override
  String get profileActivityFilterBekesah => 'Bekesah';

  @override
  String get profileActivityFilterSosial => 'Sosial';

  @override
  String get profileActivityFilterKamus => 'Kamus';

  @override
  String get profileActivityFilterExplore => 'Eksplorasi';

  @override
  String get profileExploreSubtypeAll => 'Semua eksplorasi';

  @override
  String get profileExploreSubtypePlace => 'Wisata';

  @override
  String get profileExploreSubtypeUsaha => 'Usaha';

  @override
  String get profileExploreSubtypeCuisine => 'Kuliner';

  @override
  String get profileExploreSubtypeEvent => 'Acara';

  @override
  String get profileExploreSubtypeKarya => 'Karya';

  @override
  String get profileExploreSubtypeArticle => 'Ensiklopedia';

  @override
  String get profileExploreSubtypeTuturAdat => 'Tutur adat';

  @override
  String get profileExploreSubtypeCommunity => 'Komunitas';

  @override
  String get profileExploreSubtypePantun => 'Pantun';

  @override
  String get profileExploreSubtypeLayanan => 'Layanan';

  @override
  String get profileExploreSubtypeBejelujor => 'Bejelujor';

  @override
  String get profileActivityEmpty => 'Belum ada aktivitas publik.';

  @override
  String profileActivityEmptyFiltered(String filter) {
    return 'Belum ada aktivitas $filter.';
  }

  @override
  String get profileActivityLoadFailed => 'Gagal memuat aktivitas';

  @override
  String get profileActivityRecent => 'Aktivitas terbaru';

  @override
  String get profileCropTitle => 'Atur foto profil';

  @override
  String get profileCropUse => 'Pakai';

  @override
  String get profilePhotoUploadFailed => 'Gagal mengunggah foto profil';

  @override
  String get profilePhotoDeleteFailed => 'Gagal menghapus foto profil';

  @override
  String get profilePhotoPickerFailed => 'Gagal membuka pemotong foto';

  @override
  String get profilePhotoUpdated => 'Foto profil diperbarui';

  @override
  String get profileChangePhoto => 'Ganti foto profil';

  @override
  String get profileChangeFrame => 'Ubah bingkai profil';

  @override
  String get profileAllowNotifGranted => 'Notifikasi diizinkan';

  @override
  String get profileAllowNotifPending => 'Notifikasi belum diizinkan';

  @override
  String get profileAllowNotifOffTitle => 'Notifikasi dimatikan';

  @override
  String get profileAllowNotifOffBody =>
      'Aktifkan notifikasi SambasKu di Pengaturan perangkat agar kabar usulan tetap sampai.';

  @override
  String get profileOpenSettings => 'Pengaturan';

  @override
  String get profileEditTitle => 'Edit profil';

  @override
  String get profileUsernameLabel => 'Username';

  @override
  String get profileUsernameHint =>
      'a-z, A-Z, 0-9, titik, underscore (6-30; tanpa beruntun)';

  @override
  String get profileUsernameChecking => 'Memeriksa ketersediaan…';

  @override
  String get profileUsernameAvailable => 'Username tersedia';

  @override
  String get profileUsernameTaken => 'Username sudah dipakai';

  @override
  String get profileUsernameReserved => 'Username tidak bisa dipakai';

  @override
  String get profileUsernameInvalid =>
      'Username belum memenuhi aturan (6-30, a-z/A-Z/0-9/titik/underscore, tanpa beruntun)';

  @override
  String get profileUsernameCheckFailed => 'Gagal memeriksa username';

  @override
  String get profileUsernameReclaimable =>
      'Username lama masih bisa dikembalikan';

  @override
  String profileUsernameCooldown(String when) {
    return 'Username baru bisa diganti lagi setelah $when';
  }

  @override
  String get profileUsernameHistoryAction => 'Riwayat username';

  @override
  String get profileUsernameHistoryTitle => 'Riwayat username';

  @override
  String get profileUsernameHistorySubtitle =>
      'Hanya kamu yang melihat daftar ini';

  @override
  String get profileUsernameHistoryEmpty => 'Belum ada perubahan username';

  @override
  String profileUsernameHistoryRow(String oldUsername, String newUsername) {
    return '$oldUsername jadi $newUsername';
  }

  @override
  String get profileUsernameHistoryCanReclaim => 'Masih bisa dikembalikan';

  @override
  String get profileUsernameReclaimAction => 'Kembalikan';

  @override
  String get profileUsernameHistoryLoadFailed =>
      'Gagal memuat riwayat username';

  @override
  String get profileDisplayNameLabel => 'Nama tampilan';

  @override
  String get profileDisplayNameHint => 'Nama yang tampil di profil publik';

  @override
  String get profileBioLabel => 'Bio';

  @override
  String get profileBioHint => 'Ceritakan singkat tentangmu (opsional)';

  @override
  String get profileDistrictLabel => 'Kecamatan';

  @override
  String get profileVillageLabel => 'Desa';

  @override
  String get profileRegionLoading => 'Memuat wilayah...';

  @override
  String get profileRegionNotLoaded => 'Wilayah belum termuat';

  @override
  String get profileNotFilled => 'Tidak diisi';

  @override
  String get profileSaveSuccess => 'Profil berhasil disimpan.';

  @override
  String get profileViewTitle => 'Profil';

  @override
  String get profileEditAction => 'Edit';

  @override
  String get profileUserNotFound => 'Pengguna tidak ditemukan';

  @override
  String get profileLoadFailed => 'Gagal memuat profil';

  @override
  String get passwordChangeTitle => 'Ubah Password';

  @override
  String get passwordChangeSuccess => 'Password berhasil diubah';

  @override
  String get passwordRelogin => 'Login ulang';

  @override
  String get passwordOldLabel => 'Password Lama';

  @override
  String get passwordNewLabel => 'Password Baru';

  @override
  String get passwordConfirmNewLabel => 'Konfirmasi Password Baru';

  @override
  String get passwordSave => 'Simpan Password';

  @override
  String get passwordChangeNote =>
      'Setelah password diganti, semua sesi (termasuk yang ini) diakhiri dan kamu diminta login ulang dengan password baru.';

  @override
  String get passwordCreateTitle => 'Buat Password';

  @override
  String get passwordCreated => 'Password dibuat';

  @override
  String passwordCreatedBody(String provider) {
    return 'Masuk dengan $provider dan password baru.';
  }

  @override
  String passwordCreateHint(String username) {
    return 'Username kamu: $username. Setelah password tersimpan, masuk manual menggunakan username atau email yang ditampilkan.';
  }

  @override
  String get passwordVerifyAccount => 'Buktikan akun';

  @override
  String get passwordProviderUnknown => 'Provider tidak dikenal.';

  @override
  String passwordProviderNotReady(String provider) {
    return 'Masuk dengan $provider belum siap di perangkat ini.';
  }

  @override
  String get deleteAccountConfirmWord => 'HAPUS';

  @override
  String get deleteAccountTitle => 'Hapus akun';

  @override
  String get deleteAccountBody =>
      'Nama, email, nomor HP, kata sandi, foto profil, sesi, dan token notifikasi akan kami hapus. Kata yang sudah tayang tetap ada, tapi tanpa namamu.';

  @override
  String get deleteAccountPasswordLabel => 'Kata sandi';

  @override
  String get deleteAccountPasswordHint =>
      'Kosongkan jika akun masuk lewat Google';

  @override
  String get deleteAccountTypeToConfirm => 'Ketik HAPUS';

  @override
  String get deleteAccountDeleting => 'Menghapus...';

  @override
  String get deleteAccountDone => 'Akun dihapus';

  @override
  String get deleteAccountAppleReauthRequired =>
      'Konfirmasi Sign in with Apple dulu sebelum menghapus akun.';

  @override
  String get deleteAccountAppleReauthCanceled =>
      'Penghapusan dibatalkan. Sign in with Apple dibutuhkan untuk akun ini.';

  @override
  String get linkedAccountsTitle => 'Akun Terhubung';

  @override
  String get linkedAccountsSignInWith => 'Masuk dengan';

  @override
  String linkedAccountsUnlinkTitle(String provider) {
    return 'Lepas $provider?';
  }

  @override
  String get linkedAccountsUnlinkBody =>
      'Kamu tetap bisa masuk dengan email dan password atau provider lain.';

  @override
  String get linkedAccountsUnlink => 'Lepas';

  @override
  String linkedAccountsLinkedSince(String date) {
    return 'Terhubung sejak $date';
  }

  @override
  String get linkedAccountsLinkedHint => 'Terhubung - bisa dipakai untuk masuk';

  @override
  String get linkedAccountsNotLinked => 'Belum terhubung';

  @override
  String get linkedAccountsLinked => 'Terhubung';

  @override
  String get linkedAccountsAdded => 'Berhasil ditambahkan ke akun terhubung.';

  @override
  String get notificationTitle => 'Notifikasi';

  @override
  String get notificationLoginRequired => 'Masuk dulu untuk melihat notifikasi';

  @override
  String notificationBellUnreadSemantics(int count) {
    return 'Notifikasi, $count belum dibaca';
  }

  @override
  String get notificationLoadFailed => 'Gagal memuat notifikasi';

  @override
  String get notificationEmpty => 'Belum ada notifikasi';

  @override
  String get notificationEmptyBody =>
      'Status usulan yang sudah direview akan muncul di sini.';

  @override
  String get notificationMarking => 'Menandai...';

  @override
  String get notificationMarkAllRead => 'Tandai semua telah dibaca';

  @override
  String get notificationViewImage => 'Lihat gambar';

  @override
  String get notificationTapImage => 'Ketuk untuk melihat gambar';

  @override
  String get notificationOpen => 'Buka';

  @override
  String get notificationCopyLink => 'Salin tautan';

  @override
  String get notificationLinkCopied => 'Tautan disalin';

  @override
  String get notificationAnnouncementMissing => 'Pengumuman tidak ditemukan';

  @override
  String get myCommentsTitle => 'Komentar';

  @override
  String get myCommentsLoginRequired =>
      'Masuk dulu untuk melihat komentar kamu';

  @override
  String get myCommentsLoadFailed => 'Gagal memuat komentar';

  @override
  String get myCommentsEmpty => 'Belum ada komentar';

  @override
  String get myCommentsEmptyFiltered => 'Tidak ada komentar dengan status ini';

  @override
  String get myContributionsTitle => 'Kontribusi Saya';

  @override
  String get myContributionsLoginRequired =>
      'Masuk dulu untuk melihat usulanmu';

  @override
  String get myContributionsLoadFailed => 'Gagal memuat kontribusi';

  @override
  String get myContributionsEmpty => 'Belum ada usulan';

  @override
  String get myContributionsEmptyBody =>
      'Usul kata baru atau perubahan akan muncul di sini.';

  @override
  String get myContributionPending => 'Menunggu pengecekan';

  @override
  String get myContributionNotFound => 'Usulan tidak ditemukan';

  @override
  String get myContributionOpenWord => 'Buka kata';

  @override
  String get myContributionStatus => 'Status';

  @override
  String get myContributionKind => 'Jenis';

  @override
  String get myContributionSubmitted => 'Dikirim';

  @override
  String get myContributionReviewed => 'Ditinjau';

  @override
  String get myContributionAction => 'Aksi';

  @override
  String get myContributionReasonCode => 'Kode alasan';

  @override
  String get myContributionChangeReason => 'Alasan perubahan';

  @override
  String get myContributionReviewerNote => 'Catatan reviewer';

  @override
  String get myContributionsSkeletonLemma => 'lemma contoh usulan';

  @override
  String get myContributionsSkeletonMeta =>
      'Usul kata baru · Menunggu pengecekan · 21 Sep 2026 00:00';

  @override
  String get myVotesTitle => 'Vote';

  @override
  String get myVotesLoginRequired => 'Masuk dulu untuk melihat vote kamu';

  @override
  String get myVotesLoadFailed => 'Gagal memuat vote';

  @override
  String get myVotesEmpty => 'Belum ada vote';

  @override
  String get myVotesSkeletonMeta => 'Upvote · Kata · 21 Sep 2026 10:00';

  @override
  String get bookmarkTitle => 'Bookmark';

  @override
  String get bookmarkLoginRequired => 'Masuk dulu untuk melihat kata tersimpan';

  @override
  String get bookmarkLoadFailed => 'Gagal memuat bookmark';

  @override
  String get bookmarkEmpty => 'Belum ada kata tersimpan.';

  @override
  String get bookmarkEmptyHint => 'Tekan ikon bookmark di halaman detail kata.';

  @override
  String get bookmarkEntryGone => 'Entri tidak lagi tersedia';

  @override
  String get bookmarkRemove => 'Lepas kata dari bookmark';

  @override
  String get bookmarkAdd => 'Simpan kata ke bookmark';

  @override
  String get commonLoginRequiredShort => 'Masuk';

  @override
  String get commonSkeletonLemma => 'lemma contoh';

  @override
  String get providerGoogle => 'Google';

  @override
  String get providerApple => 'Apple';

  @override
  String get providerFacebook => 'Facebook';

  @override
  String get providerGithub => 'GitHub';

  @override
  String get notificationTypeApproved => 'Disetujui';

  @override
  String get notificationTypeRejected => 'Ditolak';

  @override
  String get notificationTypeCorrected => 'Dikoreksi';

  @override
  String get notificationTypeTakenDown => 'Ditarik';

  @override
  String get notificationTypeDiscussionPending => 'Diskusi menunggu';

  @override
  String get notificationTypeDiscussionApproved => 'Diskusi disetujui';

  @override
  String get notificationTypeDiscussionRejected => 'Diskusi ditolak';

  @override
  String get notificationTypeDiscussionTakenDown => 'Diskusi diturunkan';

  @override
  String get notificationTypeDiscussionReply => 'Balasan diskusi';

  @override
  String get notificationTypeDiscussionMention => 'Sebutan diskusi';

  @override
  String get notificationTypeWelcomeComment => 'Sapaan';

  @override
  String get notificationTypeJinyeComment => 'Balasan Jinye';

  @override
  String get notificationTypeJinyeReact => 'Reaksi Jinye';

  @override
  String get notificationTypeJinyeMention => 'Disebut di Jinye';

  @override
  String get notificationTypeChatMention => 'Sebutan di chat';

  @override
  String get notificationTypePantunReply => 'Balasan pantun';

  @override
  String get notificationTypePantunMention => 'Sebutan pantun';

  @override
  String get notificationTypeCampaign => 'Pengumuman';

  @override
  String get notificationTypeComment => 'Komentar';

  @override
  String get notificationTypeVote => 'Vote';

  @override
  String get notificationTypeClap => 'Clap';

  @override
  String get notificationTypePhotoLove => 'Suka foto';

  @override
  String get notificationTypeExample => 'Contoh';

  @override
  String get notificationTypeAudio => 'Pelafalan';

  @override
  String get notificationTypePlaceApproved => 'Wisata disetujui';

  @override
  String get notificationTypePlaceRejected => 'Wisata ditolak';

  @override
  String get notificationTypeEventApproved => 'Acara disetujui';

  @override
  String get notificationTypeEventRejected => 'Acara ditolak';

  @override
  String get notificationTypeEventNeedsRevision => 'Acara perlu revisi';

  @override
  String get notificationTypeBalehoApproved => 'Baleho disetujui';

  @override
  String get notificationTypeBalehoRejected => 'Baleho ditolak';

  @override
  String get notificationTypeBalehoEndingSoon => 'Baleho hampir berakhir';

  @override
  String get notificationTypeUpdate => 'Pembaruan';

  @override
  String get notificationSkeletonTitle => 'Usulan disetujui contoh';

  @override
  String get notificationSkeletonMeta =>
      'Disetujui · 21 Sep 2026 00:00 · Usulan kata Anda';

  @override
  String get myCommentsSkeletonMeta => 'Tayang · cuplikan · 21 Sep 2026';

  @override
  String get myCommentsWordGone => 'Kata tidak tersedia';

  @override
  String get myCommentsFilterAll => 'Semua';

  @override
  String get myCommentsFilterPublished => 'Tayang';

  @override
  String get myCommentsFilterTakenDown => 'Diturunkan';

  @override
  String get myCommentsFilterDeleted => 'Dihapus';

  @override
  String get mySubmissionKindMeaning => 'Usul makna';

  @override
  String get mySubmissionKindPronunciation => 'Usul pengucapan';

  @override
  String get mySubmissionKindImage => 'Usul gambar';

  @override
  String get mySubmissionKindAudio => 'Usul audio';

  @override
  String get mySubmissionKindExample => 'Usul contoh';

  @override
  String get mySubmissionKindChange => 'Usul perubahan';

  @override
  String get mySubmissionKindNewWord => 'Usul kata baru';

  @override
  String get myVoteTargetWord => 'Kata';

  @override
  String get myVoteTargetMeaning => 'Arti';

  @override
  String get myVoteTargetExample => 'Contoh';

  @override
  String get myVoteTargetPronunciation => 'Pelafalan';

  @override
  String get myVoteTargetImage => 'Gambar';

  @override
  String get myVoteTargetComment => 'Komentar';

  @override
  String get myVoteTargetDiscussionReply => 'Balasan diskusi';

  @override
  String get myVoteTargetDiscussion => 'Pertanyaan diskusi';

  @override
  String get myVoteTargetPantun => 'Pantun';

  @override
  String get myVoteTargetPantunReply => 'Balasan pantun';

  @override
  String get myVoteWordGone => 'Kata sudah dihapus';

  @override
  String get notificationUnreadCountFailed => 'Gagal memuat jumlah notifikasi';

  @override
  String get notificationMarkReadFailed => 'Gagal menandai notifikasi';

  @override
  String get notificationMarkAllReadFailed => 'Gagal menandai semua notifikasi';

  @override
  String get myContributionDetailLoadFailed => 'Gagal memuat detail usulan';

  @override
  String get bookmarkToggleFailed => 'Gagal mengubah bookmark';

  @override
  String get bookmarkStatusLoadFailed => 'Gagal memuat status bookmark';

  @override
  String get bookmarkWordGone => 'Kata tidak ditemukan atau sudah dihapus';

  @override
  String get commonRateLimited =>
      'Terlalu banyak permintaan. Coba lagi dalam beberapa saat.';

  @override
  String get commonSessionExpired => 'Sesi berakhir, silakan masuk kembali';

  @override
  String get commonServerError =>
      'Server sedang gangguan. Coba lagi dalam beberapa saat.';

  @override
  String get usahaOperationalUnknown => 'Belum ada info buka';

  @override
  String get usahaOperationalOpen => 'Buka';

  @override
  String get usahaOperationalTemporarilyClosed => 'Tutup sementara';

  @override
  String get usahaOperationalPermanentlyClosed => 'Tutup permanen';

  @override
  String get usahaKindProduct => 'Produk';

  @override
  String get usahaKindService => 'Jasa';

  @override
  String get usahaKindBoth => 'Produk dan jasa';

  @override
  String get usahaStatusApproved => 'Disetujui';

  @override
  String get usahaStatusRejected => 'Ditolak';

  @override
  String get usahaStatusNeedsRevision => 'Perlu revisi';

  @override
  String get usahaStatusPending => 'Menunggu';

  @override
  String get usahaClaimStatusCancelled => 'Dibatalkan';

  @override
  String get usahaKindNew => 'Usulan baru';

  @override
  String get usahaKindProfile => 'Perubahan profil';

  @override
  String get usahaKindItemAdd => 'Tambah item';

  @override
  String get usahaKindItemEdit => 'Ubah item';

  @override
  String get usahaKindItemDelete => 'Hapus item';

  @override
  String get usahaKindOperational => 'Status buka';

  @override
  String get usahaKindArchive => 'Minta arsip';

  @override
  String get usahaKindRestore => 'Minta tayang';

  @override
  String get usahaReportClosed => 'Usaha sudah tutup';

  @override
  String get usahaReportWrongLocation => 'Lokasi salah';

  @override
  String get usahaReportInvalidContact => 'Kontak tidak valid';

  @override
  String get usahaReportMisleading => 'Info menyesatkan';

  @override
  String get usahaReportDuplicate => 'Duplikat';

  @override
  String get usahaReportAbuse => 'Penyalahgunaan';

  @override
  String get usahaRejectDuplicate => 'Usaha serupa sudah terdaftar';

  @override
  String get usahaRejectIncomplete => 'Informasi belum lengkap';

  @override
  String get usahaRejectInvalid => 'Data tidak valid';

  @override
  String get usahaRejectNotOwner => 'Bukan pengelola sah';

  @override
  String get usahaRejectStale => 'Data sudah berubah';

  @override
  String get usahaRejectViolation => 'Melanggar ketentuan';

  @override
  String get usahaRejectOther => 'Alasan lain';

  @override
  String get usahaRejectEvidenceInsufficient => 'Bukti belum cukup';

  @override
  String get usahaRejectClaimConflict => 'Usaha sudah diklaim orang lain';

  @override
  String get usahaRejectDefault => 'Ditolak';

  @override
  String get usahaUploadImageFailed => 'Unggah foto gagal';

  @override
  String get usahaSaveFailed => 'Gagal menyimpan. Coba lagi ya.';

  @override
  String get usahaTitle => 'Usaha';

  @override
  String get usahaListSubtitle => 'UMKM dan jasa lokal di Sambas';

  @override
  String get usahaHeroSemantics =>
      'Ilustrasi warga berbelanja di pasar kuliner desa tropis';

  @override
  String get usahaSearchHint => 'Cari usaha atau jasa';

  @override
  String get usahaFilterAll => 'Semua';

  @override
  String get usahaFilterOpen => 'Filter';

  @override
  String get usahaFilterTitle => 'Filter usaha';

  @override
  String get usahaFilterKecamatan => 'Kecamatan';

  @override
  String get usahaFilterAllKecamatan => 'Semua kecamatan';

  @override
  String get usahaFilterClear => 'Hapus filter';

  @override
  String get usahaFilterApply => 'Terapkan';

  @override
  String usahaFilterRegionChip(String name) {
    return 'Kecamatan: $name';
  }

  @override
  String get usahaFilterLoadFailed => 'Gagal memuat wilayah';

  @override
  String get usahaListEmptyQuery => 'Belum ada usaha yang cocok';

  @override
  String get usahaListEmptyRegistered => 'Belum ada usaha terdaftar';

  @override
  String get usahaListEmptyQueryHint => 'Coba kata lain ya.';

  @override
  String get usahaListEmptyHint =>
      'Punya usaha atau tahu usaha di sekitarmu? Boleh kamu usulkan.';

  @override
  String get usahaContributeAction => 'Usulkan usaha';

  @override
  String get usahaLoadFailed => 'Gagal memuat usaha';

  @override
  String get usahaLoadFailedBody =>
      'Periksa koneksi internetmu lalu coba lagi ya.';

  @override
  String get usahaClaimsTitle => 'Klaim saya';

  @override
  String get usahaClaimsLoadFailed =>
      'Gagal memuat klaim. Periksa koneksi lalu coba lagi.';

  @override
  String get usahaClaimsLoadFailedTitle => 'Gagal memuat klaim';

  @override
  String get usahaClaimCancelTitle => 'Batalkan klaim?';

  @override
  String get usahaClaimCancelBody => 'Kamu bisa ajukan klaim baru kapan saja.';

  @override
  String get usahaCancelAction => 'Batalkan';

  @override
  String get usahaLeaveForNow => 'Biarkan dulu';

  @override
  String get usahaNevermind => 'Tidak jadi';

  @override
  String get usahaClaimCancelFailed => 'Gagal membatalkan';

  @override
  String get usahaClaimsLoginGate => 'Masuk dulu untuk melihat klaim kamu';

  @override
  String get usahaClaimsEmpty => 'Belum ada klaim';

  @override
  String get usahaClaimsEmptyHint =>
      'Buka detail usaha lalu pilih \"Ini usaha saya\" untuk mengajukan klaim.';

  @override
  String usahaSubmittedAt(String date) {
    return 'Diajukan $date';
  }

  @override
  String get usahaFormIncompleteTitle => 'Lengkapi dulu ya';

  @override
  String get usahaFormPickCategory => 'Pilih kategori usaha';

  @override
  String get usahaFormSearchCategory => 'Cari kategori';

  @override
  String get usahaFormKind => 'Jenis usaha';

  @override
  String get usahaFormPickDistrict => 'Pilih kecamatan';

  @override
  String get usahaFormSearchDistrict => 'Cari kecamatan';

  @override
  String get usahaFormPickVillage => 'Pilih desa';

  @override
  String get usahaFormSearchVillage => 'Cari desa';

  @override
  String get usahaFormDistrictRequired => 'Pilih kecamatan dulu ya.';

  @override
  String get usahaFormNameTooShort => 'Nama usaha minimal 3 huruf ya.';

  @override
  String get usahaFormDistrictMissing => 'Pilih kecamatan lokasi usaha dulu.';

  @override
  String get usahaFormWaitUpload => 'Tunggu upload foto selesai';

  @override
  String get usahaFormRemoveFailedPhoto =>
      'Hapus foto yang gagal diunggah dulu';

  @override
  String get usahaProposalSent => 'Usulan terkirim';

  @override
  String get usahaProposalSentBody =>
      'Admin akan meninjau dulu. Statusnya bisa kamu pantau di Usulan saya.';

  @override
  String get usahaSeeProposals => 'Lihat usulan saya';

  @override
  String get usahaBackToList => 'Kembali ke daftar usaha';

  @override
  String get usahaProposalFailed => 'Usulan gagal';

  @override
  String get usahaSubmitProposal => 'Kirim usulan';

  @override
  String get usahaFormIntro =>
      'Isi yang kamu tahu saja. Nama dan kecamatan wajib, sisanya boleh menyusul - admin bisa melengkapi.';

  @override
  String get usahaFormName => 'Nama usaha';

  @override
  String get usahaFormNameHint => 'Nama usaha atau jasa';

  @override
  String get usahaFormDescription => 'Deskripsi (opsional)';

  @override
  String get usahaFormDescriptionHint =>
      'Apa yang dijual atau jasa yang ditawarkan';

  @override
  String get usahaFormCategory => 'Kategori';

  @override
  String get usahaFormNotSelected => 'Belum dipilih';

  @override
  String get usahaFormKindLabel => 'Jenis';

  @override
  String get usahaFormDistrict => 'Kecamatan';

  @override
  String get usahaFormRequired => 'Wajib dipilih';

  @override
  String get usahaFormVillage => 'Desa (opsional)';

  @override
  String get usahaFormAddress => 'Alamat atau petunjuk lokasi (opsional)';

  @override
  String get usahaFormAddressHint => 'Jalan, nomor, atau patokan';

  @override
  String get usahaFormMapPin => 'Tandai di peta (opsional)';

  @override
  String get usahaFormMapPinHint => 'Bantu pengunjung menemukan lokasi';

  @override
  String get usahaFormContactSection => 'Kontak (opsional)';

  @override
  String get usahaFormPhone => 'No. HP';

  @override
  String get usahaFormWebsite => 'Website';

  @override
  String get usahaFormSocial => 'Media sosial';

  @override
  String get usahaFormWebsiteHint => 'kompas.com atau https://...';

  @override
  String get usahaFormSocialHint => 'instagram.com/... atau https://...';

  @override
  String get usahaFormUrlInvalid =>
      'Alamat website/sosial tidak valid. Coba domain seperti kompas.com';

  @override
  String get usahaFormClaim => 'Ini usaha saya';

  @override
  String get usahaFormClaimBody =>
      'Setelah usaha terbit, kamu bisa klaim pengelolaan lewat detail usaha dengan bukti gambar.';

  @override
  String get usahaLoginFirstTitle => 'Masuk dulu ya';

  @override
  String get usahaClaimLoginBody =>
      'Klaim pengelolaan butuh akun, supaya admin bisa hubungi kamu.';

  @override
  String get usahaClaimSent => 'Klaim terkirim';

  @override
  String get usahaClaimSentBody =>
      'Admin akan memeriksa buktimu. Hasilnya muncul di halaman klaim.';

  @override
  String get usahaSeeClaims => 'Lihat klaim saya';

  @override
  String get usahaClaimFailed => 'Klaim gagal';

  @override
  String get usahaReportLoginBody =>
      'Laporan butuh akun supaya kami bisa tindak lanjuti.';

  @override
  String get usahaReportTitle => 'Laporkan masalah';

  @override
  String get usahaReportSubtitle => 'Apa yang salah dengan info usaha ini?';

  @override
  String get usahaReportSent => 'Laporan terkirim';

  @override
  String get usahaReportSentBody =>
      'Terima kasih. Admin akan memeriksa info usaha ini.';

  @override
  String get usahaReportFailed => 'Gagal melapor';

  @override
  String get usahaManagedByOwner => 'Dikelola pemilik';

  @override
  String get usahaManagedByLabel => 'Dikelola oleh';

  @override
  String get usahaClosedPermanentlyTitle => 'Usaha ini sudah tutup permanen';

  @override
  String get usahaClosedPermanentlyBody =>
      'Info tetap kami simpan sebagai catatan sejarah.';

  @override
  String get usahaCatalog => 'Katalog';

  @override
  String get usahaManageClaimBody => 'Ajukan klaim pengelolaan ke admin';

  @override
  String get usahaContactPhone => 'Telepon';

  @override
  String get usahaContactWhatsapp => 'WhatsApp';

  @override
  String get usahaContactWebsite => 'Website';

  @override
  String get usahaContactSocial => 'Media sosial';

  @override
  String get usahaContactMap => 'Peta';

  @override
  String get usahaContactEmpty => 'Kontak belum dicantumkan.';

  @override
  String get usahaLocationDistrict => 'Kecamatan';

  @override
  String get usahaLocationVillage => 'Desa';

  @override
  String get usahaLocationAddress => 'Alamat';

  @override
  String get usahaActionViewOnMap => 'Lihat di peta';

  @override
  String get usahaActionAddPhoto => 'Tambah foto';

  @override
  String get usahaActionSection => 'Aksi';

  @override
  String get usahaNoCoordinatesTitle => 'Lokasi usaha ini belum tersedia';

  @override
  String get usahaNoCoordinatesBody =>
      'Kami belum punya koordinatnya, jadi belum bisa dibuka di peta.';

  @override
  String get usahaActionMarkOnMap => 'Tandai lokasi di peta';

  @override
  String get usahaActionMarkOnMapBody =>
      'Usaha ini belum punya titik. Bantu tandai koordinatnya.';

  @override
  String get usahaContributorProposedBy => 'Diusulkan oleh';

  @override
  String get usahaPhotosTitle => 'Foto usaha';

  @override
  String get usahaPhotosEmpty =>
      'Belum ada foto dari pengunjung. Jadi yang pertama yuk.';

  @override
  String usahaMorePhotos(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lihat lainnya ($count foto)',
    );
    return '$_temp0';
  }

  @override
  String get usahaAllPhotos => 'Lihat semua foto & unggah';

  @override
  String get usahaClaimSheetTitle => 'Klaim usaha ini';

  @override
  String get usahaClaimSheetBody =>
      'Unggah bukti kepemilikan atau pengelolaan. Boleh foto toko, tangkapan layar WhatsApp, atau tangkapan layar media sosial (1 sampai 5 gambar).';

  @override
  String get usahaClaimEvidence => 'Bukti gambar';

  @override
  String get usahaClaimEvidenceHint => 'Foto toko, SS WA, atau SS sosmed';

  @override
  String get usahaClaimEvidenceShortTitle => 'Bukti kurang';

  @override
  String get usahaClaimEvidenceShort => 'Unggah minimal 1 bukti gambar ya.';

  @override
  String get usahaClaimSubmit => 'Kirim klaim';

  @override
  String get usahaActionSuggestEdit => 'Usulkan perubahan';

  @override
  String get usahaSuggestEditTitle => 'Usulkan perubahan';

  @override
  String get usahaSuggestEditIntro =>
      'Ubah yang perlu saja. Data di bawah sudah terisi dari usaha yang tayang. Admin meninjau sebelum diterapkan.';

  @override
  String get usahaSuggestEditSubmit => 'Kirim usulan';

  @override
  String get usahaSuggestEditSubmitting => 'Mengirim...';

  @override
  String get usahaSuggestEditSent => 'Usulan perubahan terkirim';

  @override
  String get usahaSuggestEditSentBody =>
      'Admin akan meninjau dulu. Statusnya bisa kamu pantau di Usulan saya.';

  @override
  String get usahaSuggestEditFailed => 'Usulan gagal';

  @override
  String get usahaSuggestEditLoginBody =>
      'Usulan perubahan butuh akun, supaya admin bisa hubungi kamu.';

  @override
  String get usahaNotFound => 'Usaha ini tidak ditemukan';

  @override
  String get usahaSeeList => 'Lihat daftar usaha';

  @override
  String get usahaProposalsTitle => 'Usulan usaha';

  @override
  String get usahaProposalsLoadFailed =>
      'Gagal memuat usulan. Periksa koneksi lalu coba lagi.';

  @override
  String get usahaProposalsLoadFailedTitle => 'Gagal memuat usulan';

  @override
  String get usahaProposalCancelTitle => 'Batalkan usulan?';

  @override
  String get usahaProposalCancelBody =>
      'Usulan yang dibatalkan tidak bisa dikembalikan.';

  @override
  String get usahaProposalsLoginGate => 'Masuk dulu untuk melihat usulan kamu';

  @override
  String get usahaProposalsEmpty => 'Belum ada usulan';

  @override
  String get usahaProposalsEmptyHint =>
      'Status usulan yang sudah ditinjau akan muncul di sini.';

  @override
  String get usahaSayaTitle => 'Usaha saya';

  @override
  String get usahaSayaLoadFailed =>
      'Gagal memuat usaha kamu. Periksa koneksi lalu coba lagi.';

  @override
  String usahaPendingChanges(String count) {
    return '$count perubahan menunggu';
  }

  @override
  String get usahaManage => 'Kelola';

  @override
  String get usahaManagePickChange =>
      'Pilih perubahan yang mau diajukan ke admin';

  @override
  String get usahaManageOperational => 'Ubah status buka';

  @override
  String get usahaManageItemAdd => 'Tambah item katalog';

  @override
  String get usahaManageCatalog => 'Kelola katalog';

  @override
  String get usahaManageCatalogBody => 'Ubah atau hapus item yang sudah ada';

  @override
  String get usahaManageRestore => 'Minta tayang lagi';

  @override
  String get usahaManageArchive => 'Minta arsipkan';

  @override
  String get usahaManageArchiveBody => 'Usaha disembunyikan dari daftar publik';

  @override
  String get usahaCatalogPick => 'Pilih item untuk diubah atau dihapus';

  @override
  String get usahaCatalogEmpty => 'Katalog masih kosong';

  @override
  String get usahaChangeSent => 'Pengajuan terkirim';

  @override
  String get usahaChangeSentBody =>
      'Admin akan meninjau dulu. Statusnya muncul di Usulan saya.';

  @override
  String get usahaChangeFailed => 'Gagal mengajukan';

  @override
  String get usahaItemName => 'Nama item';

  @override
  String get usahaItemNameHint => 'Nama item atau layanan';

  @override
  String get usahaItemDescription => 'Keterangan (opsional)';

  @override
  String get usahaItemPrice => 'Harga (opsional)';

  @override
  String get usahaItemPriceHint => 'Mis. Rp 15.000 / mulai Rp 50.000';

  @override
  String get usahaItemNameShortTitle => 'Nama kurang';

  @override
  String get usahaItemNameShort => 'Nama item minimal 2 huruf ya.';

  @override
  String get usahaItemSubmit => 'Kirim ke admin';

  @override
  String get usahaSayaLoginGate => 'Masuk dulu untuk mengelola usaha kamu';

  @override
  String get usahaSayaEmpty => 'Belum ada usaha yang kamu kelola';

  @override
  String get usahaSayaEmptyHint =>
      'Ajukan klaim di halaman detail usaha. Setelah disetujui admin, usahamu muncul di sini.';

  @override
  String get usahaPriceUnlisted => 'Harga belum dicantumkan';

  @override
  String get culinaryProposalsTitle => 'Usulan kuliner';

  @override
  String get culinaryPlacesTitle => 'Tempat kuliner';

  @override
  String get culinaryProposalsLoadFailed =>
      'Gagal memuat usulan. Periksa koneksi lalu coba lagi.';

  @override
  String get culinaryProposalsLoadFailedTitle => 'Gagal memuat usulan';

  @override
  String get culinaryProposalsLoginGate =>
      'Masuk dulu untuk melihat usulan kamu';

  @override
  String get culinaryProposalsEmpty => 'Belum ada usulan';

  @override
  String get culinaryProposalsEmptyHint =>
      'Status usulan yang sudah ditinjau akan muncul di sini.';

  @override
  String get culinaryProposalsEmptyCta => 'Usul kuliner baru';

  @override
  String get culinaryProposalsCancelTitle => 'Batalkan usulan?';

  @override
  String get culinaryProposalsCancelBody =>
      'Usulan yang dibatalkan tidak dikirim ke peninjau.';

  @override
  String get culinaryProposalsCancelFailed => 'Gagal membatalkan';

  @override
  String get culinaryCancelAction => 'Batalkan';

  @override
  String get culinaryKindNewCuisine => 'Usulan kuliner baru';

  @override
  String get culinaryKindNewPlace => 'Usulan usaha baru';

  @override
  String get culinaryKindCuisineEdit => 'Perbaikan data kuliner';

  @override
  String get culinaryKindPlaceEdit => 'Perbaikan data usaha';

  @override
  String get culinaryKindLink => 'Relasi kuliner-tempat';

  @override
  String get culinaryKindOperational => 'Status operasional usaha';

  @override
  String get culinaryKindArchive => 'Minta arsip';

  @override
  String get culinaryKindRestore => 'Minta tayang';

  @override
  String get culinaryRejectDuplicate => 'Sudah ada yang mirip';

  @override
  String get culinaryRejectIncomplete => 'Data belum lengkap';

  @override
  String get culinaryRejectInvalid => 'Data tidak valid';

  @override
  String get culinaryRejectUnverifiable => 'Belum bisa diverifikasi';

  @override
  String get culinaryRejectAttribution => 'Atribusi gambar belum lengkap';

  @override
  String get culinaryRejectViolation => 'Melanggar ketentuan';

  @override
  String get culinaryRejectStale => 'Data dasar sudah berubah';

  @override
  String get culinaryRejectOther => 'Alasan lain';

  @override
  String get exploreHubTitle => 'Eksplorasi';

  @override
  String get exploreComingSoon => 'Segera hadir';

  @override
  String get exploreCategoryFallbackTitle => 'Kategori';

  @override
  String get exploreCategoryUnavailable => 'Kategori ini belum tersedia.';

  @override
  String get exploreCategoryUnavailableBody =>
      'Kami sedang menyiapkan kontennya. Balik lagi nanti ya.';

  @override
  String get exploreShowComingSoon => 'Lihat yang segera hadir';

  @override
  String get exploreHideComingSoon => 'Sembunyikan yang segera hadir';

  @override
  String get exploreCategoryWilayah => 'Wilayah';

  @override
  String get exploreCategoryWilayahSubtitle => 'Kecamatan dan desa di Sambas';

  @override
  String get exploreCategoryWisata => 'Wisata';

  @override
  String get exploreCategoryWisataSubtitle => 'Destinasi di Sambas';

  @override
  String get placeListSubtitle => 'Destinasi dan tempat menarik di Sambas';

  @override
  String get placeHeroSemantics =>
      'Ilustrasi keluarga menjelajah Istana Alwatzikhoebillah di tepi sungai';

  @override
  String get exploreCategoryKuliner => 'Kuliner';

  @override
  String get exploreCategoryKulinerSubtitle => 'Makanan khas Sambas';

  @override
  String get exploreCategoryUsahaSubtitle => 'UMKM dan jasa lokal';

  @override
  String get exploreCategoryLayanan => 'Layanan Publik';

  @override
  String get exploreCategoryLayananSubtitle =>
      'Nomor ambulans dan pemadam per kecamatan';

  @override
  String get layananTitle => 'Layanan Publik';

  @override
  String get layananListSubtitle =>
      'Nomor darurat dan layanan publik di Sambas';

  @override
  String get layananHeroSemantics =>
      'Ilustrasi petugas ambulans dan pemadam membantu warga';

  @override
  String get layananFilterTitle => 'Filter layanan';

  @override
  String get layananPickKecamatan => 'Pilih kecamatan';

  @override
  String get layananEmpty => 'Belum ada nomor layanan';

  @override
  String get layananEmptyHint =>
      'Tahu nomor ambulans atau pemadam di sekitarmu? Boleh kamu usulkan.';

  @override
  String get layananEmptyFilter => 'Belum ada nomor yang cocok';

  @override
  String get layananEmptyFilterHint =>
      'Coba ubah filter atau usulkan nomor baru ya.';

  @override
  String get layananCategoryEmpty => 'Belum ada nomor';

  @override
  String get layananPropose => 'Usulkan';

  @override
  String get layananProposeEdit => 'Usulkan perbaikan';

  @override
  String get layananCall => 'Telepon';

  @override
  String layananCheckedOn(String date) {
    return 'Dicek $date';
  }

  @override
  String get layananLoadFailed => 'Gagal memuat layanan';

  @override
  String get layananNotFound => 'Layanan tidak ditemukan';

  @override
  String get layananPhone => 'Nomor telepon';

  @override
  String get layananPhoneNote => 'Keterangan nomor (opsional)';

  @override
  String get layananPhoneNoteHint => 'Misal shift malam atau pos A';

  @override
  String get layananAddPhone => 'Tambah nomor lainnya';

  @override
  String get layananRemovePhone => 'Hapus nomor';

  @override
  String get layananPhones => 'Nomor telepon';

  @override
  String layananPhoneCount(int count) {
    return '$count nomor';
  }

  @override
  String get layananPickPhone => 'Pilih nomor';

  @override
  String get layananLogo => 'Logo (opsional)';

  @override
  String get layananPickCategory => 'Pilih kategori';

  @override
  String get layananWaitUpload => 'Tunggu upload logo selesai';

  @override
  String get layananRemoveFailedLogo => 'Hapus logo yang gagal diunggah dulu';

  @override
  String get layananUploadImageFailed => 'Gagal mengunggah logo';

  @override
  String get layananKecamatan => 'Kecamatan';

  @override
  String get layananAddress => 'Alamat (opsional)';

  @override
  String get layananNote => 'Catatan (opsional)';

  @override
  String get layananWhatsapp => 'WhatsApp';

  @override
  String get layananMap => 'Buka peta';

  @override
  String get layananName => 'Nama instansi';

  @override
  String get layananCategory => 'Kategori';

  @override
  String get layananCategoriesFailed =>
      'Kategori belum bisa dimuat. Coba buka lagi nanti.';

  @override
  String get layananFormInvalid =>
      'Kategori, nama, minimal satu nomor, dan kecamatan wajib diisi';

  @override
  String get layananSending => 'Mengirim...';

  @override
  String get layananSubmit => 'Kirim usulan';

  @override
  String get layananMyProposals => 'Usulan saya';

  @override
  String get layananProposalsEmpty => 'Kamu belum punya usulan';

  @override
  String get layananStatusPending => 'Menunggu tinjauan';

  @override
  String get layananStatusRevision => 'Perlu perbaikan';

  @override
  String get layananStatusApproved => 'Sudah tayang';

  @override
  String get layananStatusRejected => 'Ditolak';

  @override
  String get exploreCategoryKarya => 'Karya';

  @override
  String get exploreCategoryKaryaSubtitle => 'Musik dan film berbau Sambas';

  @override
  String get karyaTitle => 'Karya';

  @override
  String get karyaListSubtitle => 'Musik, film, dan buku dari Sambas';

  @override
  String get karyaHeroSemantics =>
      'Ilustrasi warga berkarya musik, film, dan digital di rumah tradisional';

  @override
  String get karyaLoadFailed => 'Gagal memuat karya';

  @override
  String get karyaNotFound => 'Karya tidak ditemukan';

  @override
  String get karyaEmpty => 'Belum ada karya';

  @override
  String get karyaEmptyHint =>
      'Tahu lagu, film, atau buku Sambas? Kamu bisa usulkan.';

  @override
  String get karyaEmptyFilter => 'Belum ada karya yang cocok';

  @override
  String get karyaEmptyFilterHint =>
      'Coba ubah filter atau cari dengan kata lain ya.';

  @override
  String get karyaSearchPlaceholder => 'Cari judul karya...';

  @override
  String get karyaKindMusic => 'Musik';

  @override
  String get karyaKindFilm => 'Film';

  @override
  String get karyaKindBook => 'Buku';

  @override
  String get karyaYear => 'Tahun';

  @override
  String karyaYearLabel(int year) {
    return 'Tahun $year';
  }

  @override
  String get karyaCredits => 'Kredit';

  @override
  String get karyaAccess => 'Akses karya';

  @override
  String get karyaAccessEmpty => 'Belum ada tautan akses';

  @override
  String get karyaAccessKindListen => 'Dengarkan';

  @override
  String get karyaAccessKindWatch => 'Tonton';

  @override
  String get karyaAccessKindTrailer => 'Trailer';

  @override
  String get karyaAccessKindBuy => 'Beli';

  @override
  String get karyaAccessKindRead => 'Baca';

  @override
  String get karyaAccessKindStream => 'Streaming';

  @override
  String get karyaAccessKindOfficial => 'Situs resmi';

  @override
  String get karyaAccessKindOther => 'Lainnya';

  @override
  String get karyaContribute => 'Usulkan karya';

  @override
  String get karyaContributeMusic => 'Usul lagu';

  @override
  String get karyaContributeFilm => 'Usul film';

  @override
  String get karyaContributeBook => 'Usul buku';

  @override
  String get karyaContributePickTitle => 'Usulkan karya apa?';

  @override
  String get karyaContributePickSubtitle =>
      'Pilih musik, film, atau buku. Tahun dan kaitan Sambas dilengkapi saat tinjauan.';

  @override
  String get karyaFormQuickHint =>
      'Unggah cover kalau ada, isi judul, pilih nama kreator, lalu tautan dengar, tonton, atau baca kalau kamu punya. Tim melengkapi sisanya sebelum tayang.';

  @override
  String get karyaFormEditHint =>
      'Ubah data yang salah atau kurang. Tim meninjau usulanmu sebelum perubahan tayang di katalog.';

  @override
  String get karyaFormUploadCoverMusic => 'Tambah cover';

  @override
  String get karyaFormUploadCoverFilm => 'Tambah poster';

  @override
  String get karyaCoverCtaAddMusic => 'Tambah cover';

  @override
  String get karyaCoverCtaAddFilm => 'Tambah poster';

  @override
  String get karyaCoverCtaAddBook => 'Tambah cover';

  @override
  String get karyaCoverPageTitle => 'Usulkan sampul';

  @override
  String get karyaCoverPageHint =>
      'Pilih gambar dulu, lalu kirim usulan. Verifikator akan meninjau sebelum tayang.';

  @override
  String get karyaCoverSubmitNeedImage => 'Pilih cover atau poster dulu ya';

  @override
  String get karyaFormAccessSectionHint =>
      'Link tempat orang dengar, tonton, atau beli karya ini (https).';

  @override
  String get karyaFormSambasSectionHint =>
      'Opsional - hubungan karya dengan bahasa, tempat, atau budaya Sambas.';

  @override
  String get karyaSambasSectionOptional => 'Kaitan dengan Sambas (opsional)';

  @override
  String get karyaFormTitleHintMusic => 'Judul lagu';

  @override
  String get karyaFormTitleHintFilm => 'Judul film';

  @override
  String get karyaFormTitleHintBook => 'Judul buku';

  @override
  String get karyaFormCreditNameMusic => 'Nama penyanyi';

  @override
  String get karyaFormCreditNameFilm => 'Rumah produksi / channel';

  @override
  String get karyaFormCreditNameBook => 'Nama penulis';

  @override
  String get karyaFormCreditNameHintMusic =>
      'Pilih dari daftar, atau buat nama baru di sheet';

  @override
  String get karyaFormCreditNameHintFilm =>
      'Channel, rumah produksi, pembuat, atau nama orang - pilih dari daftar atau buat baru';

  @override
  String get karyaFormCreditNameRequired => 'Nama kreator minimal 2 karakter';

  @override
  String get karyaFormKreatorSuggestPick => 'Pilih kreator ini';

  @override
  String get karyaKreatorSheetTitle => 'Pilih kreator';

  @override
  String get karyaKreatorSheetIntro =>
      'Pilih dari daftar, atau ketik nama baru.';

  @override
  String get karyaKreatorSheetHint => 'Cari kreator…';

  @override
  String get karyaKreatorSheetEmpty => 'Tidak ada kreator yang cocok.';

  @override
  String get karyaKreatorSheetError =>
      'Gagal memuat daftar kreator. Coba lagi.';

  @override
  String karyaKreatorSheetCount(int count) {
    return '$count kreator';
  }

  @override
  String karyaKreatorSheetUseNew(String name) {
    return 'Pakai \"$name\" sebagai kreator baru';
  }

  @override
  String get karyaKreatorFieldPick => 'Pilih nama';

  @override
  String get karyaFormAlbum => 'Album';

  @override
  String get karyaFormAlbumPick => 'Pilih album (opsional)';

  @override
  String get karyaAlbumSheetTitle => 'Pilih album';

  @override
  String get karyaAlbumSheetIntro =>
      'Pilih dari album kreator yang terlibat, atau ketik judul baru.';

  @override
  String get karyaAlbumSheetHint => 'Cari atau ketik judul album';

  @override
  String get karyaAlbumSheetEmpty =>
      'Belum ada album dari kreator ini. Ketik judul untuk membuat album baru.';

  @override
  String get karyaAlbumSheetError =>
      'Gagal memuat album. Kamu tetap bisa mengetik judul baru.';

  @override
  String karyaAlbumSheetUseNew(String title) {
    return 'Buat album \"$title\"';
  }

  @override
  String get karyaAlbumSheetClear => 'Hapus album';

  @override
  String karyaMusicAlbumMeta(String title) {
    return 'Album $title';
  }

  @override
  String kreatorAlbumHeading(String title) {
    return 'Album: $title';
  }

  @override
  String get karyaKreatorFieldChange => 'Ganti';

  @override
  String get karyaContributeSubmit => 'Kirim usulan';

  @override
  String get karyaContributeBusy => 'Mengirim...';

  @override
  String get karyaProposeSuccess => 'Usulan karya kamu sudah dikirim';

  @override
  String get karyaProposeEdit => 'Usulkan perbaikan';

  @override
  String get karyaProposeAccessLink => 'Usulkan tautan akses';

  @override
  String get karyaProposalsTitle => 'Usulan karya saya';

  @override
  String get karyaProposalsEmpty => 'Kamu belum punya usulan karya';

  @override
  String get karyaProposalKindNew => 'Usulan karya baru';

  @override
  String get karyaProposalKindEdit => 'Perbaikan data karya';

  @override
  String get karyaProposalKindExcerpt => 'Usulan cuplikan';

  @override
  String get karyaStatusPending => 'Menunggu tinjauan';

  @override
  String get karyaStatusRevision => 'Perlu perbaikan';

  @override
  String get karyaStatusApproved => 'Sudah tayang';

  @override
  String get karyaStatusRejected => 'Ditolak';

  @override
  String get karyaSambasSection => 'Kaitan dengan Sambas';

  @override
  String get karyaSambasEmpty => 'Belum ada catatan kaitan';

  @override
  String get karyaSambasType => 'Jenis kaitan';

  @override
  String get karyaSambasNote => 'Catatan kaitan';

  @override
  String get karyaSambasNoteHint =>
      'Singkat saja, misal asal kreator atau temanya';

  @override
  String get karyaSambasTypeCreatorOrigin => 'Asal kreator';

  @override
  String get karyaSambasTypeLanguage => 'Bahasa';

  @override
  String get karyaSambasTypeLocation => 'Lokasi';

  @override
  String get karyaSambasTypeTheme => 'Tema';

  @override
  String get karyaSambasTypeOther => 'Lainnya';

  @override
  String get karyaFilterTitle => 'Filter karya';

  @override
  String get karyaFilterApply => 'Terapkan';

  @override
  String get karyaFilterReset => 'Atur ulang';

  @override
  String get karyaFilterYear => 'Tahun';

  @override
  String get karyaFilterYearHint => 'Contoh 2019';

  @override
  String get karyaFilterLanguage => 'Bahasa';

  @override
  String get karyaFilterLanguageHint => 'Contoh sbs atau id';

  @override
  String get karyaFilterSambasType => 'Jenis kaitan Sambas';

  @override
  String get karyaFilterSambasAll => 'Semua kaitan';

  @override
  String get karyaRelatedSection => 'Terkait';

  @override
  String get karyaRelatedKindPlace => 'Tempat';

  @override
  String get karyaRelatedKindWord => 'Kata';

  @override
  String get karyaRelatedKindArticle => 'Artikel';

  @override
  String get karyaRelatedKindEvent => 'Acara';

  @override
  String get karyaRelatedKindUsaha => 'Usaha';

  @override
  String get karyaRelatedKindKreator => 'Kreator';

  @override
  String get karyaRelatedKindKarya => 'Karya';

  @override
  String get karyaExcerptSection => 'Cuplikan';

  @override
  String get karyaExcerptEmpty => 'Belum ada cuplikan yang tayang';

  @override
  String get karyaExcerptEndLabel => 'Label akhir (opsional)';

  @override
  String get karyaExcerptEndLabelHint => 'Misal bait 2 atau menit 01:35';

  @override
  String get karyaExcerptFairQuoteTooLong =>
      'Cuplikan wajar maksimal 4 baris atau 500 karakter. Kurangi teks atau pilih status hak yang cocok.';

  @override
  String get karyaExcerptFullRequiresA2 =>
      'Teks sepanjang ini hanya boleh dengan status ada izin, berlisensi, atau domain publik';

  @override
  String get karyaExcerptHint =>
      'Cuplikan fair quote maksimal 4 baris atau 500 karakter. Teks lebih panjang hanya kalau haknya jelas (izin, lisensi, atau domain publik) plus catatan hak.';

  @override
  String get karyaExcerptKind => 'Jenis cuplikan';

  @override
  String get karyaExcerptKindBookQuote => 'Kutipan buku';

  @override
  String get karyaExcerptKindDialogue => 'Dialog';

  @override
  String get karyaExcerptKindLyrics => 'Lirik';

  @override
  String get karyaExcerptKindOther => 'Lainnya';

  @override
  String get karyaExcerptRights => 'Status hak';

  @override
  String get karyaExcerptRightsFairQuote => 'Cuplikan wajar';

  @override
  String get karyaExcerptRightsLicensed => 'Berlisensi';

  @override
  String get karyaExcerptRightsNote => 'Catatan hak (opsional)';

  @override
  String get karyaExcerptRightsNoteHint =>
      'Opsional - jelaskan izin atau sumber lisensinya';

  @override
  String get karyaExcerptRightsNoteRequired =>
      'Catatan hak wajib diisi untuk teks berizin/lisensi/domain publik';

  @override
  String get karyaExcerptRightsPermission => 'Ada izin';

  @override
  String get karyaExcerptRightsPublicDomain => 'Domain publik';

  @override
  String get karyaExcerptRightsUnknown => 'Pilih status hak yang jelas dulu';

  @override
  String get karyaExcerptSourceUrl => 'URL sumber (opsional)';

  @override
  String get karyaExcerptSourceUrlHint => 'Tautan sumber asli (https)';

  @override
  String get karyaExcerptSourceUrlInvalid =>
      'URL sumber tidak valid. Pakai https yang lengkap ya.';

  @override
  String get karyaExcerptStartLabel => 'Label awal (opsional)';

  @override
  String get karyaExcerptStartLabelHint => 'Misal bait 1 atau menit 01:20';

  @override
  String get karyaExcerptText => 'Teks cuplikan';

  @override
  String get karyaExcerptTextHint =>
      'Tempel lirik atau dialog yang mau diusulkan';

  @override
  String get karyaExcerptTextRequired => 'Teks cuplikan wajib diisi';

  @override
  String get karyaProposeExcerpt => 'Usulkan cuplikan';

  @override
  String get karyaAppearsInWordTitle => 'Muncul di karya';

  @override
  String get karyaLemmaLinkAction => 'Tautkan lemma';

  @override
  String get karyaLemmaLinkSuccess => 'Lemma ditautkan';

  @override
  String get karyaLemmaLinkFailed => 'Gagal menautkan lemma';

  @override
  String get karyaLemmaLinkNotFoundInText =>
      'Lemma tidak ditemukan di teks cuplikan';

  @override
  String get karyaLemmaLinkLoginFirst => 'Masuk dulu untuk menautkan lemma';

  @override
  String get karyaFormInvalid => 'Judul dan nama kreator wajib diisi';

  @override
  String get karyaFormKindRequired => 'Pilih jenis karya dulu';

  @override
  String get karyaFormTitleRequired => 'Judul karya minimal 2 karakter';

  @override
  String get karyaFormYearInvalid => 'Isi tahun rilis yang valid (1800-2100)';

  @override
  String get karyaFormSambasRequired =>
      'Minimal satu kaitan dengan Sambas wajib diisi';

  @override
  String get karyaFormCreditRequired =>
      'Minimal satu kredit (nama + peran) wajib diisi';

  @override
  String get karyaFormCreditVocalRequired =>
      'Untuk musik, minimal satu kredit dengan peran Penyanyi';

  @override
  String get karyaFormCreditFilmRequired =>
      'Untuk film, minimal satu kredit wajib diisi';

  @override
  String get karyaFormCreditHintMusic =>
      'Pilih penyanyi utama. Kamu bisa tambah musisi lain.';

  @override
  String get karyaFormCreditHintFilm =>
      'Tambah sutradara, pemain, atau tim produksi yang relevan.';

  @override
  String get karyaFormCreditHintBook =>
      'Tambah penulis, penerjemah, atau penerbit yang relevan.';

  @override
  String get karyaCreditRoleAuthor => 'Penulis';

  @override
  String get karyaCreditRoleTranslator => 'Penerjemah';

  @override
  String get karyaCreditRoleEditor => 'Editor';

  @override
  String get karyaCreditRoleIllustrator => 'Ilustrator';

  @override
  String get karyaCreditRolePublisher => 'Penerbit';

  @override
  String get kreatorTitle => 'Kreator';

  @override
  String get kreatorLoadFailed => 'Gagal memuat profil kreator';

  @override
  String get kreatorNotFound => 'Profil kreator tidak ditemukan';

  @override
  String get kreatorKindPerson => 'Orang';

  @override
  String get kreatorKindGroup => 'Grup';

  @override
  String get kreatorBioEmpty => 'Bio belum diisi. Data bisa dilengkapi nanti.';

  @override
  String get kreatorLinks => 'Tautan';

  @override
  String get kreatorKaryaSection => 'Karya';

  @override
  String get kreatorKaryaEmpty =>
      'Belum ada karya yang terhubung ke profil ini';

  @override
  String get kreatorProposeKarya => 'Usulkan karya';

  @override
  String get kreatorClaimAction => 'Klaim profil ini';

  @override
  String get kreatorClaimActionHint =>
      'Kalau ini kamu atau grupmu, kirim bukti singkat';

  @override
  String get kreatorClaimTitle => 'Klaim profil kreator';

  @override
  String get kreatorClaimSubtitle =>
      'Tim akan meninjau dulu. Bukti tidak ditampilkan ke publik.';

  @override
  String get kreatorClaimProof => 'Catatan bukti';

  @override
  String get kreatorClaimProofHint =>
      'Misal akun resmi, tautan, atau penjelasan singkat';

  @override
  String get kreatorClaimProofShort => 'Catatan bukti minimal 8 karakter';

  @override
  String get kreatorClaimSubmit => 'Kirim klaim';

  @override
  String get kreatorClaimSuccess => 'Klaim kamu sudah dikirim';

  @override
  String get karyaFormKind => 'Jenis karya';

  @override
  String get karyaFormPickKind => 'Pilih jenis';

  @override
  String get karyaFormTitle => 'Judul';

  @override
  String get karyaFormTitleHint => 'Judul lagu atau film';

  @override
  String get karyaFormYearHint => 'Contoh 2019';

  @override
  String get karyaFormRemoveSambas => 'Hapus kaitan Sambas';

  @override
  String get karyaFormRemoveCredit => 'Hapus kredit';

  @override
  String get karyaFormRemoveAccess => 'Hapus tautan akses';

  @override
  String get karyaFormAddSambas => 'Tambah kaitan Sambas';

  @override
  String get karyaFormCreditRole => 'Peran';

  @override
  String get karyaFormCreditName => 'Nama';

  @override
  String get karyaFormCreditNameHint => 'Nama orang atau grup';

  @override
  String get karyaFormAddCredit => 'Tambah kredit';

  @override
  String get karyaFormAccessKind => 'Jenis tautan';

  @override
  String get karyaFormAccessLabel => 'Label tombol';

  @override
  String get karyaFormAccessLabelHint => 'Misal Dengarkan di Spotify';

  @override
  String get karyaFormAccessUrl => 'URL';

  @override
  String get karyaFormAccessUrlHint => 'Tautan sumber asli (https)';

  @override
  String get karyaFormCoverMusic => 'Cover lagu';

  @override
  String get karyaFormCoverFilm => 'Poster film';

  @override
  String get karyaFormCoverHintMusic =>
      'Opsional - kotak 1:1, tampil di daftar dan detail lagu';

  @override
  String get karyaFormCoverHintFilm =>
      'Opsional - poster 2:3, tampil di daftar dan detail film';

  @override
  String get karyaFormCoverHintBook =>
      'Opsional - cover 2:3, tampil di daftar dan detail buku';

  @override
  String get karyaFormTrailerUrl => 'URL trailer';

  @override
  String get karyaFormTrailerUrlHint =>
      'Opsional - tautan https trailer (YouTube, dll)';

  @override
  String get karyaFormListenUrl => 'Tautan dengar';

  @override
  String get karyaFormListenUrlHint =>
      'Opsional - tautan https tempat mendengar (Spotify, YouTube, dll)';

  @override
  String get karyaFormWatchUrl => 'Tautan tonton';

  @override
  String get karyaFormWatchUrlHint =>
      'Opsional - tautan https tempat menonton, bukan trailer';

  @override
  String get karyaFormReadUrl => 'Tautan baca';

  @override
  String get karyaFormReadUrlHint =>
      'Opsional - tautan https tempat membaca (perpustakaan digital, dll)';

  @override
  String get karyaFormBuyUrl => 'Tautan beli';

  @override
  String get karyaFormBuyUrlHint =>
      'Opsional - tautan https toko atau marketplace';

  @override
  String get karyaFormBookAccessKind => 'Jenis tautan';

  @override
  String get karyaFormAccessUrlInvalid =>
      'Tautan tidak valid. Coba domain seperti youtube.com';

  @override
  String get karyaFormWaitUpload => 'Tunggu upload cover selesai';

  @override
  String get karyaFormRemoveFailedPhoto =>
      'Hapus cover yang gagal diunggah dulu';

  @override
  String get karyaFormAddAccess => 'Tambah tautan akses';

  @override
  String get karyaCreditRoleVocal => 'Penyanyi';

  @override
  String get karyaCreditRoleFeat => 'Feat';

  @override
  String get karyaCreditRoleSongwriter => 'Penulis lagu';

  @override
  String get karyaCreditRoleComposer => 'Komposer';

  @override
  String get karyaCreditRoleProducer => 'Produser';

  @override
  String get karyaCreditRoleArranger => 'Aransemen';

  @override
  String get karyaCreditRoleBandMember => 'Anggota band';

  @override
  String get karyaCreditRoleDirector => 'Sutradara';

  @override
  String get karyaCreditRoleCast => 'Pemeran';

  @override
  String get karyaCreditRoleWriter => 'Penulis skenario';

  @override
  String get karyaCreditRoleCinematographer => 'Sinema';

  @override
  String get karyaCreditRoleOther => 'Lainnya';

  @override
  String get karyaMusicReleaseSingle => 'Single';

  @override
  String get karyaMusicReleaseAlbumTrack => 'Lagu album';

  @override
  String get karyaMusicReleaseOther => 'Lainnya';

  @override
  String get karyaMusicIsCoverBadge => 'Cover';

  @override
  String get karyaMusicListenEmpty => 'Belum ada tautan dengar';

  @override
  String get karyaFormFilmType => 'Jenis film';

  @override
  String get karyaFormFilmTypePick => 'Pilih jenis film';

  @override
  String get karyaFilmTypeFeature => 'Film';

  @override
  String get karyaFilmTypeShort => 'Film pendek';

  @override
  String get karyaFilmTypeDocumentary => 'Dokumenter';

  @override
  String get karyaFilmTypeOther => 'Lainnya';

  @override
  String karyaFilmRuntimeMinutes(int minutes) {
    return '$minutes mnt';
  }

  @override
  String get karyaFilmWatchEmpty => 'Belum ada tautan tonton';

  @override
  String get karyaFormBookType => 'Jenis buku';

  @override
  String get karyaFormBookTypePick => 'Pilih jenis buku';

  @override
  String get karyaBookTypeNovel => 'Novel';

  @override
  String get karyaBookTypePoetry => 'Puisi';

  @override
  String get karyaBookTypeShortStory => 'Cerpen';

  @override
  String get karyaBookTypeNonfiction => 'Nonfiksi';

  @override
  String get karyaBookTypeOther => 'Lainnya';

  @override
  String get karyaBookAccessEmpty => 'Belum ada tautan baca atau beli';

  @override
  String get exploreCategoryAcara => 'Acara';

  @override
  String get exploreCategoryAcaraSubtitle => 'Festival, pameran, dan kegiatan';

  @override
  String get exploreCategoryPantun => 'Pantun';

  @override
  String get exploreCategoryPantunSubtitle =>
      'Berbalas pantun bersama warga Sambas';

  @override
  String get exploreCategoryPermainan => 'Permainan';

  @override
  String get exploreCategoryPermainanSubtitle =>
      'Teka-teki dan permainan Sambas';

  @override
  String get exploreCategoryEnsiklopedia => 'Ensiklopedia';

  @override
  String get exploreCategoryEnsiklopediaSubtitle =>
      'Sejarah, kisah, karya, dan tradisi';

  @override
  String get tujumanTitle => 'Tujuman';

  @override
  String get tujumanListSubtitle => 'Tebak kata Melayu Sambas hari ini';

  @override
  String get tujumanTagline => 'Isi petak, tebak kata hari ini.';

  @override
  String get tujumanPracticeTitle => 'Latihan';

  @override
  String get tujumanClueLabel => 'Petunjuk';

  @override
  String get tujumanClueSheetTitle => 'Petunjuk';

  @override
  String get tujumanClueOpenSemantics => 'Lihat petunjuk lengkap';

  @override
  String get tujumanClueKindTranslation => 'Terjemahan';

  @override
  String get tujumanClueKindDefinition => 'Definisi';

  @override
  String get tujumanClueMoreTitle => 'Makna lain';

  @override
  String get tujumanPadBackspaceSemantics => 'Hapus huruf';

  @override
  String get tujumanHowToCta => 'Cara main';

  @override
  String get tujumanPracticeSearchCta => 'Cari';

  @override
  String get tujumanPracticeSearchDictionarySemantics =>
      'Cari di kamus, Indonesia ke Sambas';

  @override
  String get tujumanHowToTitle => 'Cara bermain';

  @override
  String get tujumanHowToStepClue =>
      'Baca petunjuk, lalu tebak kata Melayu Sambas yang dimaksud.';

  @override
  String get tujumanHowToStepTiles =>
      'Jumlah petak sama dengan jumlah huruf jawaban.';

  @override
  String get tujumanHowToStepType =>
      'Ketik huruf di pad, lalu tekan Kirim tebakan.';

  @override
  String get tujumanHowToStepLives =>
      'Kamu punya 6 nyawa. Tebakan salah yang valid memakan 1 nyawa. Kata di luar kamus, panjang tidak cocok, atau tebakan ulang tidak memakan nyawa.';

  @override
  String get tujumanHowToStepDaily =>
      'Kata harian ganti tiap hari dan tiap pemain bisa dapat kata yang berbeda. Mode latihan tidak memengaruhi streak.';

  @override
  String get tujumanHowToColorsTitle => 'Arti warna';

  @override
  String get tujumanHowToColorCorrect =>
      'Hijau: huruf benar dan posisinya tepat.';

  @override
  String get tujumanHowToColorPresent =>
      'Kuning: huruf ada di kata, tapi posisinya belum tepat.';

  @override
  String get tujumanHowToColorAbsent => 'Abu: huruf tidak ada di kata.';

  @override
  String get tujumanHowToPadNote =>
      'Warna yang sama juga muncul di tombol pad.';

  @override
  String get tujumanHowToExampleTitle => 'Contoh';

  @override
  String get tujumanHowToExampleCaption => 'Jawaban BATU, tebakan BUKA.';

  @override
  String get tujumanHowToClose => 'Mengerti';

  @override
  String get tujumanGuessHint => 'Tebak kata kamus';

  @override
  String get tujumanSubmitCta => 'Kirim tebakan';

  @override
  String get tujumanSubmitting => 'Mengirim...';

  @override
  String tujumanLivesRemaining(int count) {
    return 'Sisa nyawa: $count';
  }

  @override
  String tujumanStreakLabel(int count) {
    return 'Streak: $count hari';
  }

  @override
  String get tujumanToastNotInDict => 'Kata belum ada di kamus';

  @override
  String get tujumanToastWrongLength => 'Panjang huruf tidak cocok';

  @override
  String get tujumanToastAlreadyGuessed => 'Kamu sudah pernah menebak kata itu';

  @override
  String tujumanToastVariantOf(String lemma) {
    return 'Kurang tepat, kamu bisa coba $lemma?';
  }

  @override
  String get tujumanEmptyToday =>
      'Puzzle hari ini belum tersedia. Coba lagi nanti ya.';

  @override
  String get tujumanEmptyPractice =>
      'Puzzle latihan belum tersedia. Coba lagi nanti ya.';

  @override
  String get tujumanErrorConnection =>
      'Koneksi lagi bermasalah. Cek internet kamu, lalu coba lagi ya.';

  @override
  String get tujumanWinTitle => 'Pas. Kata hari ini kebuka.';

  @override
  String get tujumanWinTitlePractice => 'Pas. Kata latihannya kebuka.';

  @override
  String tujumanWinSubtitle(int tries) {
    return 'Terbuka dalam $tries tebakan';
  }

  @override
  String get tujumanLoseTitle => 'Nyawa habis';

  @override
  String get tujumanLoseSubtitle =>
      'Besok ada puzzle baru. Kamu masih bisa latihan.';

  @override
  String get tujumanLoseSubtitlePractice => 'Main lagi buat coba kata lain.';

  @override
  String get tujumanSolutionLabel => 'Jawaban';

  @override
  String get tujumanLearnWord => 'Pelajari kata';

  @override
  String get tujumanLearnShort => 'Pelajari';

  @override
  String get tujumanShare => 'Bagikan';

  @override
  String get tujumanShareFeed => 'Linimasa';

  @override
  String get tujumanShareFeedBusy => 'Mengirim...';

  @override
  String get tujumanShareFeedDone => 'Sudah masuk linimasa';

  @override
  String get tujumanShareFeedFailed =>
      'Gagal membagikan ke linimasa. Coba lagi.';

  @override
  String get tujumanShareSheetTitle => 'Bagikan kemenanganmu';

  @override
  String get tujumanShareTargetLinimasaSubtitle =>
      'Tampil di beranda dan profilmu, orang lain bisa berkomentar';

  @override
  String get tujumanShareTargetJinye => 'Jinye';

  @override
  String get tujumanShareTargetJinyeSubtitle =>
      'Jadi status Jinye berisi gambar tebakanmu';

  @override
  String get tujumanShareTargetSystem => 'Bagikan ke aplikasi lain';

  @override
  String get tujumanShareTargetSystemSubtitle =>
      'Kirim teks emoji lewat WhatsApp dan aplikasi lain';

  @override
  String get tujumanShareConfirmLinimasaTitle => 'Bagikan ke linimasa?';

  @override
  String get tujumanShareConfirmLinimasaBody =>
      'Gambar tebakanmu tampil publik di linimasa dan profilmu. Satu puzzle hanya sekali.';

  @override
  String get tujumanShareConfirmJinyeTitle => 'Bagikan ke Jinye?';

  @override
  String get tujumanShareConfirmJinyeBody =>
      'Gambar tebakanmu jadi status Jinye yang bisa dilihat semua orang. Jinye dibatasi per jam.';

  @override
  String get tujumanShareConfirmSend => 'Bagikan';

  @override
  String get tujumanShareCaptionHint => 'Caption tambahan (opsional)';

  @override
  String get tujumanShareConfirmSystemTitle => 'Bagikan ke aplikasi lain?';

  @override
  String get tujumanShareConfirmSystemBody =>
      'Teks tebakan dan tautan siap dibagikan. Kamu bisa menambah catatan singkat.';

  @override
  String get tujumanShareCaptionTooLong => 'Caption terlalu panjang';

  @override
  String get tujumanShareTemplateLabel => 'Pratinjau teks';

  @override
  String get tujumanShareJinyeDone => 'Sudah jadi Jinye';

  @override
  String get tujumanShareJinyeFailed => 'Gagal membagikan ke Jinye. Coba lagi.';

  @override
  String tujumanShareJinyeCaptionDaily(int tries) {
    return 'Menyelesaikan Tujuman harian dalam $tries tebakan';
  }

  @override
  String tujumanShareJinyeCaptionPractice(int tries) {
    return 'Menyelesaikan latihan Tujuman dalam $tries tebakan';
  }

  @override
  String get tujumanShareDetailTitle => 'Tujuman';

  @override
  String get tujumanShareDetailPlay => 'Main Tujuman';

  @override
  String get tujumanShareDetailNotFound =>
      'Share Tujuman ini sudah tidak tersedia.';

  @override
  String get tujumanShareDetailLoadFailed =>
      'Gagal memuat share Tujuman. Coba lagi ya.';

  @override
  String get wordCardShareSheetTitle => 'Bagikan kartu';

  @override
  String get wordCardShareTargetLinimasaSubtitle =>
      'Tampil di beranda dan profilmu dengan gambar kartu';

  @override
  String get wordCardShareTargetJinyeSubtitle =>
      'Jadi status Jinye berisi gambar kartu';

  @override
  String get wordCardShareConfirmLinimasaTitle => 'Bagikan ke linimasa?';

  @override
  String get wordCardShareConfirmLinimasaBody =>
      'Gambar kartumu tampil publik di linimasa dan profilmu. Satu kata maksimal sekali per hari.';

  @override
  String get wordCardShareConfirmJinyeTitle => 'Bagikan ke Jinye?';

  @override
  String get wordCardShareConfirmJinyeBody =>
      'Gambar kartumu jadi status Jinye yang bisa dilihat semua orang.';

  @override
  String get wordCardShareConfirmSystemTitle => 'Bagikan ke aplikasi lain?';

  @override
  String get wordCardShareConfirmSystemBody =>
      'Gambar dan teks kartu siap dibagikan. Kamu bisa menambah catatan singkat.';

  @override
  String get wordCardShareFeedDone => 'Sudah masuk linimasa';

  @override
  String get wordCardShareJinyeDone => 'Sudah jadi Jinye';

  @override
  String get wordCardShareFeedFailed =>
      'Gagal membagikan ke linimasa. Coba lagi.';

  @override
  String get wordCardShareJinyeFailed =>
      'Gagal membagikan ke Jinye. Coba lagi.';

  @override
  String wordCardShareJinyeTemplate(String lemma) {
    return 'Membagikan kartu · \"$lemma\"';
  }

  @override
  String get tujumanPractice => 'Latihan';

  @override
  String get tujumanPlayAgain => 'Main lagi';

  @override
  String get gameSoundOnSemantics => 'Nyalakan suara permainan';

  @override
  String get gameSoundOffSemantics => 'Matikan suara permainan';

  @override
  String get merangkaiTitle => 'Merangkai';

  @override
  String get merangkaiListSubtitle => 'Rangkai huruf, temukan kata Sambas';

  @override
  String get merangkaiTagline => 'Sambung huruf, rangkai kata.';

  @override
  String get merangkaiModeFree => 'Bebas';

  @override
  String get merangkaiModeFreeSubtitle => 'Eksplorasi tanpa batas waktu';

  @override
  String get merangkaiModeChallenge => 'Tantangan';

  @override
  String get merangkaiModeChallengeSubtitle => '5 kata dalam 90 detik';

  @override
  String get merangkaiPlayTitleFree => 'Merangkai Bebas';

  @override
  String get merangkaiPlayTitleChallenge => 'Merangkai Tantangan';

  @override
  String merangkaiProgressChallenge(int found, int target) {
    return '$found dari $target kata ditemukan';
  }

  @override
  String merangkaiProgressFree(int count) {
    return '$count kata ditemukan';
  }

  @override
  String get merangkaiPreviewEmpty => 'Sambungkan huruf jadi kata';

  @override
  String get merangkaiPreviewHint =>
      'Geser jari ke huruf di sebelahnya, minimal 3 huruf';

  @override
  String get merangkaiCheckingWord => 'Ngecek kamus...';

  @override
  String get merangkaiHowToCta => 'Cara main';

  @override
  String get merangkaiHowToTitle => 'Cara bermain Merangkai';

  @override
  String get merangkaiHowToStepDrag =>
      'Geser jari dari satu huruf ke huruf di sebelahnya. Boleh ke segala arah, asal kotaknya menempel.';

  @override
  String get merangkaiHowToStepMin =>
      'Lepas jari untuk kirim. Minimal 3 huruf jadi satu kata.';

  @override
  String get merangkaiHowToStepDict =>
      'Hanya kata di kamus Sambas yang dihitung.';

  @override
  String get merangkaiHowToStepChallenge =>
      'Mode tantangan: temukan 5 kata dalam 90 detik.';

  @override
  String get merangkaiHowToStepDaily =>
      'Tantangan harian: grid sama untuk semua pemain (WIB). Skor masuk papan peringkat harian.';

  @override
  String get merangkaiHowToExampleTitle => 'Contoh';

  @override
  String get merangkaiHowToExampleCaption =>
      'Geser jari lewat A-R-A, lalu lepas.';

  @override
  String get merangkaiHowToHighlightTitle => 'Arti highlight';

  @override
  String get merangkaiHowToHighlightChain =>
      'Biru/teal: huruf yang sedang kamu pilih.';

  @override
  String get merangkaiHowToHighlightOk =>
      'Flash hijau: kata valid dan masuk daftar kamu.';

  @override
  String get merangkaiHowToHighlightMiss =>
      'Flash merah: bukan kata, sudah ketemu, atau jalur tidak valid.';

  @override
  String get merangkaiHowToMaxLenNote =>
      'Satu kata maksimal 8 huruf. Mode bebas tidak ada timer.';

  @override
  String get merangkaiHowToClose => 'Mengerti';

  @override
  String get merangkaiToastNotInDict => 'Kata belum ada di kamus';

  @override
  String get merangkaiToastTooShort => 'Minimal 3 huruf ya';

  @override
  String get merangkaiToastAlreadyFound => 'Kata itu sudah kamu temukan';

  @override
  String merangkaiToastVariant(String lemma) {
    return 'Kurang tepat, coba kata dasar $lemma';
  }

  @override
  String get merangkaiToastTooLong => 'Maksimal 8 huruf per kata';

  @override
  String get merangkaiToastBadPath => 'Hurufnya harus bersebelahan ya';

  @override
  String get merangkaiToastSubmitThrottled =>
      'Terlalu banyak submit di sesi ini. Istirahat dulu ya.';

  @override
  String get merangkaiErrorGeneric => 'Gagal memuat. Coba lagi ya.';

  @override
  String get merangkaiErrorConnection =>
      'Koneksi lagi bermasalah. Cek internet kamu, lalu coba lagi ya.';

  @override
  String get merangkaiErrorValidation =>
      'Hurufnya belum tersambung. Geser jari ke huruf yang bersebelahan ya.';

  @override
  String get merangkaiErrorSessionGone =>
      'Sesi sudah berakhir. Mulai lagi dari hub Permainan.';

  @override
  String get merangkaiWinTitle => 'Tantangan berhasil!';

  @override
  String merangkaiWinSubtitle(int found, int seconds) {
    return '$found kata ketemu, sisa waktu $seconds detik';
  }

  @override
  String get merangkaiLoseTitle => 'Waktu habis';

  @override
  String merangkaiLoseSubtitle(int found, int target) {
    return 'Kamu menemukan $found dari $target kata. Coba lagi yuk.';
  }

  @override
  String get merangkaiLoadFailed => 'Gagal memuat permainan. Coba lagi ya.';

  @override
  String merangkaiToastCombo(int seconds) {
    return '+$seconds detik bonus combo';
  }

  @override
  String get merangkaiPlayAgainCta => 'Main lagi';

  @override
  String get merangkaiBackToModesCta => 'Pilih mode';

  @override
  String get merangkaiModeChallengeDaily => 'Tantangan harian';

  @override
  String get merangkaiModeChallengeDailySubtitle =>
      '5 kata dalam 90 detik - board hari ini sama untuk semua';

  @override
  String get merangkaiPlayTitleChallengeDaily => 'Merangkai Tantangan harian';

  @override
  String get merangkaiDailyLeaderboardTitle => 'Papan peringkat harian';

  @override
  String get merangkaiDailyLeaderboardHubSubtitle =>
      'Lihat peringkat tantangan hari ini';

  @override
  String get merangkaiDailyLeaderboardEmpty =>
      'Belum ada skor hari ini. Main tantangan harian dulu ya.';

  @override
  String merangkaiDailyLeaderboardDate(String date) {
    return 'Tanggal $date';
  }

  @override
  String merangkaiDailyLeaderboardRow(int rank, String name) {
    return '#$rank $name';
  }

  @override
  String merangkaiDailyLeaderboardScore(int found, int seconds) {
    return '$found kata · ${seconds}s tersisa';
  }

  @override
  String get merangkaiDailyLeaderboardAnonymous => 'Pemain';

  @override
  String get permainanEmptyTitle => 'Belum ada permainan';

  @override
  String get permainanEmptySubtitle =>
      'Game Sambas sedang disiapkan. Cek lagi nanti ya.';

  @override
  String get encyclopediaTitle => 'Ensiklopedia';

  @override
  String get encyclopediaChip => 'Ensik.';

  @override
  String get encyclopediaSubtitle =>
      'Artikel sejarah, budaya, tokoh, dan tradisi Sambas';

  @override
  String get encyclopediaHeroSemantics =>
      'Ilustrasi anak-anak belajar budaya di perpustakaan';

  @override
  String get encyclopediaSearchPlaceholder => 'Cari artikel ensiklopedia...';

  @override
  String get encyclopediaFilterAll => 'Semua';

  @override
  String get encyclopediaEmptyTitle => 'Belum ada artikel';

  @override
  String get encyclopediaEmptyBody =>
      'Artikel untuk kategori ini belum tersedia.';

  @override
  String get encyclopediaLoadFailed => 'Gagal memuat ensiklopedia';

  @override
  String get encyclopediaRetry => 'Coba lagi';

  @override
  String get encyclopediaDetailTitle => 'Detail Artikel';

  @override
  String get encyclopediaAuthorBy => 'Oleh';

  @override
  String get encyclopediaPublishedAt => 'Diterbitkan';

  @override
  String get encyclopediaReferencesTitle => 'Referensi & Sumber';

  @override
  String get encyclopediaViewOriginalSource => 'Lihat sumber asli';

  @override
  String get contentRelatedSection => 'Terkait';

  @override
  String get contentRelatedArticlesSection => 'Artikel terkait';

  @override
  String get contentRelatedFormHint =>
      'Opsional - tautkan lemma, artikel, atau konten lain (maks 12)';

  @override
  String get contentRelatedAdd => 'Tambah tautan';

  @override
  String get contentRelatedPickKindTitle => 'Jenis tautan';

  @override
  String get contentRelatedPickKindSubtitle =>
      'Pilih jenis konten yang mau ditautkan';

  @override
  String contentRelatedSearchTitle(String kind) {
    return 'Cari $kind';
  }

  @override
  String get contentRelatedSearchHint => 'Cari atau gulir daftar…';

  @override
  String get contentRelatedSearchEmpty => 'Tidak ada hasil. Coba kata lain.';

  @override
  String get contentRelatedKindCuisine => 'Kuliner';

  @override
  String get contentRelatedKindLayanan => 'Layanan';

  @override
  String get encyclopediaCommentsTitle => 'Komentar';

  @override
  String get encyclopediaCommentPlaceholder => 'Tulis komentar kamu...';

  @override
  String get encyclopediaCommentSubmit => 'Kirim Komentar';

  @override
  String get encyclopediaCommentEmpty =>
      'Belum ada komentar. Jadilah yang pertama berkomentar!';

  @override
  String get encyclopediaBookmarkAdded => 'Artikel disimpan ke bookmark';

  @override
  String get encyclopediaBookmarkRemoved => 'Artikel dihapus dari bookmark';

  @override
  String get encyclopediaContributeTitle => 'Usulkan Artikel';

  @override
  String get encyclopediaContributeEditTitle => 'Usul Perbaikan Artikel';

  @override
  String get encyclopediaProposeEdit => 'Usulkan perbaikan';

  @override
  String get encyclopediaHistoryBody =>
      'Lihat apa saja yang berubah di artikel ini.';

  @override
  String get encyclopediaContributeIntro =>
      'Bantu melengkapi khazanah Sambas dengan menulis artikel atau mengusulkan perbaikan.';

  @override
  String get encyclopediaFieldTitle => 'Judul Artikel';

  @override
  String get encyclopediaFieldTitlePlaceholder =>
      'Contoh: Sejarah Istana Alwatzikoebillah';

  @override
  String get encyclopediaFieldCategory => 'Kategori';

  @override
  String get encyclopediaFieldCategoryPlaceholder => 'Pilih kategori';

  @override
  String get encyclopediaFieldExcerpt => 'Ringkasan Singkat';

  @override
  String get encyclopediaFieldExcerptPlaceholder =>
      'Tulis 1-2 kalimat ringkasan artikel...';

  @override
  String get encyclopediaFieldTags => 'Tag (pisahkan koma)';

  @override
  String get encyclopediaFieldTagsPlaceholder => 'sejarah, istana, budaya';

  @override
  String get encyclopediaFieldSourceUrl => 'Link sumber';

  @override
  String get encyclopediaFieldSourceUrlHint =>
      'kompas.com atau https://... (opsional)';

  @override
  String get encyclopediaSourceUrlPaste => 'Tempel';

  @override
  String get encyclopediaSourceUrlClipboardEmpty => 'Clipboard kosong';

  @override
  String get encyclopediaFieldSourceUrlHttpsRequired =>
      'Link sumber tidak valid. Coba domain seperti kompas.com';

  @override
  String get encyclopediaStatusNeedsRevision => 'Perlu revisi';

  @override
  String get encyclopediaContributeUpdateTitle => 'Ubah Usulan';

  @override
  String get encyclopediaUpdateButton => 'Simpan Perubahan';

  @override
  String get encyclopediaUpdateFailed => 'Gagal menyimpan perubahan usulan';

  @override
  String get encyclopediaEditContributionMissing =>
      'Data usulan belum termuat. Tarik untuk refresh lalu coba lagi.';

  @override
  String get encyclopediaFieldBody => 'Isi Artikel (Markdown)';

  @override
  String get encyclopediaFieldBodyPlaceholder =>
      'Tulis isi artikel kamu di sini...';

  @override
  String get encyclopediaFieldChangeNote => 'Catatan Perubahan';

  @override
  String get encyclopediaFieldChangeNotePlaceholder =>
      'Jelaskan apa yang kamu ubah...';

  @override
  String get encyclopediaFieldRequired => 'Semua kolom wajib diisi';

  @override
  String get encyclopediaSubmitButton => 'Kirim Usulan';

  @override
  String get encyclopediaSubmitSuccessTitle => 'Usulan Terkirim!';

  @override
  String get encyclopediaSubmitSuccessBody =>
      'Terima kasih atas kontribusi kamu. Usulan akan ditinjau oleh tim kurator.';

  @override
  String get encyclopediaMyContributionsTitle => 'Riwayat Usulan Ensiklopedia';

  @override
  String get encyclopediaMyContributionsEmpty =>
      'Kamu belum pernah mengirim usulan artikel ensiklopedia.';

  @override
  String get encyclopediaStatusPending => 'Menunggu Review';

  @override
  String get encyclopediaStatusApproved => 'Disetujui';

  @override
  String get encyclopediaStatusRejected => 'Ditolak';

  @override
  String get encyclopediaBookmarkFailed => 'Gagal memperbarui bookmark';

  @override
  String get encyclopediaCommentFailed => 'Gagal mengirim komentar';

  @override
  String get encyclopediaSubmitFailed => 'Gagal mengirim usulan';

  @override
  String get encyclopediaEditArticleMissing =>
      'Data artikel belum termuat. Tutup lalu buka usulan perbaikan lagi.';

  @override
  String get encyclopediaProposalKindNew => 'Usulan artikel baru';

  @override
  String get encyclopediaProposalKindEdit => 'Usulan perbaikan';

  @override
  String get encyclopediaBodyEmpty => 'Belum ada isi.';

  @override
  String get encyclopediaCoverSemantics => 'Gambar sampul artikel';

  @override
  String get encyclopediaDetailActions => 'Aksi';

  @override
  String get encyclopediaClapLoginBody =>
      'Masuk dulu untuk memberi apresiasi pada artikel ini.';

  @override
  String encyclopediaClapSemantics(String total, String mine) {
    return 'Apresiasi artikel: $total clap, kamu memberi $mine';
  }

  @override
  String encyclopediaClapYours(String count) {
    return '($count dari kamu)';
  }

  @override
  String get encyclopediaBookmarkToggleSemantics => 'Bookmark artikel';

  @override
  String get encyclopediaBookmarkTileAdd => 'Simpan ke bookmark';

  @override
  String get encyclopediaBookmarkTileRemove => 'Lepas dari bookmark';

  @override
  String get encyclopediaFieldCover => 'Gambar sampul';

  @override
  String get encyclopediaFieldCoverHint =>
      'Opsional - tampil sebagai hero di detail artikel';

  @override
  String get encyclopediaCoverWaitUpload => 'Tunggu upload sampul selesai';

  @override
  String get encyclopediaCoverRemoveFailed =>
      'Hapus sampul yang gagal diunggah dulu';

  @override
  String get markdownLinkChip => 'Tautan';

  @override
  String get markdownLinkChipSemantics => 'Buka tautan';

  @override
  String get markdownLinkSheetTitle => 'Tautan';

  @override
  String get markdownLinkOpenBrowser => 'Buka di browser';

  @override
  String get markdownLinkShowFullSemantics => 'Lihat tautan lengkap';

  @override
  String get markdownLinkFullUrlTitle => 'Tautan lengkap';

  @override
  String get markdownLinkCopySemantics => 'Salin tautan';

  @override
  String get markdownLinkOpenBrowserSemantics => 'Buka di browser';

  @override
  String get encyclopediaLoginFirstTitle => 'Masuk dulu ya';

  @override
  String get encyclopediaLoginBookmarkBody =>
      'Masuk dulu untuk menyimpan artikel ke bookmark.';

  @override
  String get encyclopediaLoginCommentBody =>
      'Masuk dulu untuk menulis komentar di artikel.';

  @override
  String get encyclopediaLoginContributeBody =>
      'Masuk dulu untuk mengusulkan artikel ensiklopedia.';

  @override
  String get encyclopediaLoginMyContributionsBody =>
      'Masuk dulu untuk melihat riwayat usulan artikel kamu.';

  @override
  String get encyclopediaCategoryEmpty => 'Pilih kategori artikel';

  @override
  String get encyclopediaBodyTapToEdit => 'Tulis isi artikel';

  @override
  String get encyclopediaBodyTapHint =>
      'Ketuk untuk menulis dengan format Markdown dan sisip gambar';

  @override
  String get encyclopediaBodyHasContentHint =>
      'Ketuk untuk lanjut menulis atau ubah isi';

  @override
  String get mdEditorTitle => 'Tulis isi';

  @override
  String get mdEditorDone => 'Selesai';

  @override
  String get mdEditorPreview => 'Pratinjau';

  @override
  String get mdEditorWrite => 'Tulis';

  @override
  String get mdEditorBold => 'Tebal';

  @override
  String get mdEditorItalic => 'Miring';

  @override
  String get mdEditorHeading => 'Judul bagian';

  @override
  String get mdEditorHeadingPick => 'Pilih tingkat judul';

  @override
  String get mdEditorHeading1 => 'Judul besar (H1)';

  @override
  String get mdEditorHeading2 => 'Judul bagian (H2)';

  @override
  String get mdEditorHeading3 => 'Subjudul (H3)';

  @override
  String get mdEditorLink => 'Tautan';

  @override
  String get mdEditorLinkSheetTitle => 'Sisip tautan';

  @override
  String get mdEditorLinkLabel => 'Teks tautan';

  @override
  String get mdEditorLinkLabelHint => 'Kata yang diketuk pembaca';

  @override
  String get mdEditorLinkUrl => 'Alamat';

  @override
  String get mdEditorLinkUrlHint => 'kompas.com atau https://...';

  @override
  String get mdEditorLinkInsert => 'Sisipkan';

  @override
  String get mdEditorLinkEditTitle => 'Edit tautan';

  @override
  String get mdEditorLinkSave => 'Simpan tautan';

  @override
  String get mdEditorLinkRemove => 'Hapus tautan';

  @override
  String get mdEditorLinkEdit => 'Edit tautan';

  @override
  String get mdEditorLinkInvalid =>
      'Alamat web tidak valid. Coba domain seperti kompas.com';

  @override
  String get mdEditorList => 'Daftar';

  @override
  String get mdEditorListPick => 'Jenis daftar';

  @override
  String get mdEditorListBullet => 'Daftar poin';

  @override
  String get mdEditorListOrdered => 'Daftar bernomor';

  @override
  String get mdEditorTable => 'Tabel';

  @override
  String get mdEditorTableCol1 => 'Kolom 1';

  @override
  String get mdEditorTableCol2 => 'Kolom 2';

  @override
  String get mdEditorTableAddRow => 'Tambah baris';

  @override
  String get mdEditorTableAddCol => 'Tambah kolom';

  @override
  String get mdEditorTableRemoveRow => 'Hapus baris akhir';

  @override
  String get mdEditorTableRemoveCol => 'Hapus kolom akhir';

  @override
  String get mdEditorTableApply => 'Simpan tabel';

  @override
  String get mdEditorTableEdit => 'Edit tabel';

  @override
  String get mdEditorTableRemove => 'Hapus tabel';

  @override
  String get mdEditorTableRows => 'Baris';

  @override
  String get mdEditorTableColumns => 'Kolom';

  @override
  String mdEditorTableSize(int rows, int cols) {
    return '$rows × $cols';
  }

  @override
  String get mdEditorQuote => 'Kutipan';

  @override
  String get mdEditorCode => 'Kode';

  @override
  String get mdEditorStrike => 'Coret';

  @override
  String get mdEditorHr => 'Garis pemisah';

  @override
  String get mdEditorImage => 'Sisip gambar';

  @override
  String get mdEditorUploadFailed => 'Gagal mengunggah gambar. Coba lagi ya';

  @override
  String get mdEditorImageAlt => 'gambar';

  @override
  String get mdEditorImageEditTitle => 'Edit gambar';

  @override
  String get mdEditorImageAltLabel => 'Teks alt';

  @override
  String get mdEditorImageSaveAlt => 'Simpan alt';

  @override
  String get mdEditorImageReplace => 'Ganti gambar';

  @override
  String get mdEditorImageRemove => 'Hapus gambar';

  @override
  String get mdEditorImageEdit => 'Edit gambar';

  @override
  String get mdEditorEmptyPreview => 'Belum ada isi untuk dipratinjau';

  @override
  String get mdEditorHint =>
      'Tulis Markdown di sini. Pakai toolbar untuk format, tautan, dan gambar.';

  @override
  String get mdEditorUndo => 'Urungkan';

  @override
  String get mdEditorRedo => 'Ulangi';

  @override
  String get mdEditorExitConfirmTitle => 'Keluar dari editor?';

  @override
  String get mdEditorExitConfirmBody =>
      'Isi yang kamu tulis disimpan sebagai draf.';

  @override
  String get mdEditorExitSave => 'Keluar dan simpan draf';

  @override
  String get mdEditorExitStay => 'Tetap di editor';

  @override
  String get exploreCategoryKomunitas => 'Komunitas';

  @override
  String get exploreCategoryKomunitasSubtitle =>
      'Grup warga dan kegiatan bersama';

  @override
  String get exploreCategoryBejelujor => 'Bejelujor';

  @override
  String get exploreCategoryBejelujorSubtitle =>
      'Catat silsilah keluarga di perangkatmu';

  @override
  String get exploreCategoryDataStatistik => 'Data & Statistik';

  @override
  String get exploreCategoryDataStatistikSubtitle =>
      'Angka dan data kabupaten, kecamatan, dan desa';

  @override
  String get exploreStatistikKabupatenLabel => 'Kabupaten';

  @override
  String get exploreStatistikScopeKecamatan => 'Kecamatan';

  @override
  String get exploreStatistikScopeDesa => 'Desa';

  @override
  String get exploreStatistikScopeSemua => 'Semua';

  @override
  String get exploreStatistikOpenPayloadLink => 'Buka tautan';

  @override
  String get exploreStatistikUrlSnippetTapHint =>
      'Ketuk cuplikan untuk buka halaman penuh di app.';

  @override
  String get exploreStatistikOpenInApp => 'Buka di app';

  @override
  String get exploreStatistikOpenOrigin => 'Sumber data';

  @override
  String get exploreStatistikOriginSheetBody =>
      'Ini halaman dataset asli di portal penyedia, bukan file JSON mentah.';

  @override
  String get exploreStatistikOpenProviderSite => 'Homepage';

  @override
  String get exploreStatistikPickerKecamatanTitle => 'Pilih kecamatan';

  @override
  String get exploreStatistikPickerDesaTitle => 'Pilih desa';

  @override
  String get exploreStatistikPickerSearchHint => 'Cari nama wilayah';

  @override
  String get exploreStatistikPickerEmpty =>
      'Wilayah tidak ketemu. Coba kata lain ya.';

  @override
  String get exploreCategoryBekesah => 'Bekesah';

  @override
  String get exploreCategoryBekesahSubtitle => 'Berbagi cerita sesama warga';

  @override
  String get bejelujorHubTitle => 'Bejelujor';

  @override
  String get bejelujorHeroSemantics =>
      'Ilustrasi keluarga mencatat silsilah di rumah Melayu';

  @override
  String get bejelujorEmptyTrees => 'Belum ada silsilah. Buat yang pertama ya.';

  @override
  String bejelujorHubRehydratedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count silsilah online dipulihkan ke perangkat ini',
      one: '1 silsilah online dipulihkan ke perangkat ini',
    );
    return '$_temp0';
  }

  @override
  String bejelujorTreeMeta(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orang',
      one: '1 orang',
      zero: 'belum ada orang',
    );
    return 'Diperbarui $date · $_temp0';
  }

  @override
  String get bejelujorTreeSkeletonTitle => 'Nama silsilah';

  @override
  String get bejelujorTreeSkeletonMeta => 'Diperbarui 1 Jan 2026 · 8 orang';

  @override
  String get bejelujorNewTree => 'Silsilah baru';

  @override
  String get bejelujorTreeTitleHint => 'Nama silsilah';

  @override
  String get bejelujorFirstPersonHint => 'Nama orang pertama';

  @override
  String get bejelujorFirstPersonNameTooLong => 'Nama maksimal 200 huruf ya.';

  @override
  String get bejelujorCreateTree => 'Buat';

  @override
  String get bejelujorDeleteTreeTitle => 'Hapus silsilah?';

  @override
  String get bejelujorDeleteTreeBody =>
      'Semua orang di silsilah ini ikut terhapus dari perangkat.';

  @override
  String get bejelujorDeleteTreeConfirm => 'Hapus';

  @override
  String get bejelujorDeleteTreeDone => 'Silsilah dihapus.';

  @override
  String get bejelujorCancel => 'Batal';

  @override
  String get bejelujorPersonUnknown => 'Tidak diketahui';

  @override
  String get bejelujorTabCanvas => 'Silsilah';

  @override
  String get bejelujorPedigreeCanvasPreparing =>
      'Tampilan silsilah baru sedang disiapkan. Kelola anggota lewat tab Anggota Keluarga dulu ya.';

  @override
  String get bejelujorTabList => 'Anggota Keluarga';

  @override
  String get bejelujorSearchPersonTitle => 'Cari anggota';

  @override
  String get bejelujorSearchPersonHint => 'Ketik nama anggota...';

  @override
  String get bejelujorSearchPersonEmpty => 'Tidak ada anggota yang cocok.';

  @override
  String get bejelujorSetFocalPerson => 'Jadikan fokus silsilah';

  @override
  String bejelujorFocalPersonChip(String name) {
    return 'Fokus: $name';
  }

  @override
  String bejelujorPedigreeCollapsedParents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ada $count orang tua di fokus silsilah lain.',
      one: 'Ada 1 orang tua di fokus silsilah lain.',
    );
    return '$_temp0';
  }

  @override
  String bejelujorPedigreeHiddenRelatives(int count) {
    return '$count kerabat lain dilipat. Ketuk untuk buka cabangnya.';
  }

  @override
  String get bejelujorExportGedcom => 'Export GEDCOM';

  @override
  String get bejelujorExportSuccess => 'File GEDCOM sudah siap dibagikan';

  @override
  String get bejelujorExportLivingTitle => 'Ekspor dan privasi';

  @override
  String get bejelujorExportLivingSkip =>
      'Jangan sertakan orang yang masih hidup';

  @override
  String get bejelujorExportLivingInclude => 'Sertakan orang yang masih hidup';

  @override
  String get bejelujorExportLivingHint =>
      'Default aman: orang yang masih hidup tidak ikut diekspor.';

  @override
  String get bejelujorExportLivingEmpty =>
      'Tidak ada orang yang bisa diekspor dengan filter ini. Coba sertakan orang yang masih hidup.';

  @override
  String get bejelujorImportGedcom => 'Impor GEDCOM';

  @override
  String bejelujorImportAdded(int count) {
    return '$count orang ditambahkan.';
  }

  @override
  String bejelujorImportMerged(int count) {
    return '$count orang digabung karena nama dan tanggal lahirnya sama.';
  }

  @override
  String bejelujorImportSkipped(int count) {
    return '$count relasi dilewati karena bentrok di silsilah.';
  }

  @override
  String get bejelujorImportEmpty => 'File ini tidak berisi orang.';

  @override
  String get bejelujorImportCharset =>
      'File ini bukan UTF-8. Simpan ulang sebagai UTF-8, lalu impor lagi.';

  @override
  String get bejelujorImportTooLarge =>
      'File ini terlalu besar. Maksimal 2.000 orang.';

  @override
  String get bejelujorImportReadFailed =>
      'File tidak bisa dibaca. Pilih file .ged berformat UTF-8.';

  @override
  String bejelujorImportProgressTitle(String name) {
    return 'Mengimpor $name';
  }

  @override
  String get bejelujorImportProgressRead => 'Membaca file.';

  @override
  String bejelujorImportProgressSave(int done, int total) {
    return 'Menyimpan $done dari $total orang.';
  }

  @override
  String get bejelujorImportCreatedNew =>
      'Ini silsilah baru, bukan tambahan di silsilah yang lama.';

  @override
  String get bejelujorImportDone => 'Selesai';

  @override
  String bejelujorImportDuplicateTitle(String name) {
    return '$name sudah ada';
  }

  @override
  String get bejelujorImportDuplicateBody =>
      'Silsilah dengan nama ini sudah diimpor. Gabungkan supaya tidak dobel, atau buat salinan baru.';

  @override
  String get bejelujorImportDuplicateMerge => 'Gabungkan';

  @override
  String get bejelujorImportDuplicateCopy => 'Buat salinan baru';

  @override
  String get bejelujorImportAgainTitle => 'Impor lagi ke silsilah ini?';

  @override
  String get bejelujorImportAgainBody =>
      'Orang yang nama dan tanggal lahirnya sama digabung. Yang tanggal lahirnya kosong akan ditambahkan lagi.';

  @override
  String get bejelujorImportAgainConfirm => 'Tetap impor';

  @override
  String get bejelujorTreeLoading =>
      'Menyiapkan silsilah. Kalau orangnya banyak, tunggu sebentar ya.';

  @override
  String get bejelujorTransferFormatImportTitle => 'Pilih format impor';

  @override
  String get bejelujorTransferFormatExportTitle => 'Pilih format ekspor';

  @override
  String get bejelujorTransferFormatNote =>
      'Pilih format. Tidak ada pilihan bawaan.';

  @override
  String get bejelujorTransferFormatImportNote =>
      'Pilih format impor. GEDCOM 5.5.1 dan 7.0 tersedia; GEDCOM-X segera hadir.';

  @override
  String get bejelujorTransferFormatExportNote =>
      'Pilih format ekspor. Tidak ada pilihan bawaan - kamu wajib pilih salah satu.';

  @override
  String get bejelujorTransferFormatGedcom551 => 'GEDCOM 5.5.1 (.ged)';

  @override
  String get bejelujorTransferFormatGedcom551Desc =>
      'Standar umum aplikasi silsilah';

  @override
  String get bejelujorTransferFormatGedcom7 => 'GEDCOM 7.0 (.ged)';

  @override
  String get bejelujorTransferFormatGedcom7Desc =>
      'GEDCOM 7 + gelar, marga, dan media terunggah';

  @override
  String get bejelujorTransferFormatGedjson => 'GEDCOM X (.json)';

  @override
  String get bejelujorTransferFormatGedjsonDesc =>
      'JSON GEDCOM-X + ekstensi SambasKu';

  @override
  String get bejelujorTransferFormatSoon => 'Segera hadir';

  @override
  String get bejelujorStorageModeTitle => 'Simpan silsilah di mana?';

  @override
  String get bejelujorStorageModeLocal => 'Mode Lokal';

  @override
  String get bejelujorStorageModeLocalDesc =>
      'Hanya tersimpan di perangkat ini.';

  @override
  String get bejelujorStorageModeOnline => 'Mode Cloud';

  @override
  String get bejelujorStorageModeSoon => 'Segera hadir';

  @override
  String get bejelujorStorageModeOnlineDesc =>
      'Bisa dibuka dan diubah dari akun ini di HP lain.';

  @override
  String get bejelujorStorageModeLoginRequired =>
      'Login dulu untuk membuat silsilah online.';

  @override
  String get bejelujorGoOnlineTooltip => 'Jadikan online';

  @override
  String get bejelujorGoOnlineTitle => 'Jadikan online?';

  @override
  String get bejelujorGoOnlineBody =>
      'Seluruh isi silsilah dikirim ke server. Setelah itu, perubahan tersinkron otomatis ke akun ini.';

  @override
  String get bejelujorGoOnlineConfirm => 'Jadikan online';

  @override
  String get bejelujorGoOnlineDone => 'Silsilah sekarang online.';

  @override
  String get bejelujorGoOnlineErrorNetwork =>
      'Tidak ada koneksi. Silsilah tetap lokal, coba lagi saat online.';

  @override
  String get bejelujorGoOnlineErrorTooLarge =>
      'Silsilah terlalu besar untuk diunggah (maks 2.000 orang). Silsilah tetap lokal.';

  @override
  String get bejelujorGoOnlineErrorGeneric =>
      'Gagal menjadikan online. Silsilah tetap lokal dan utuh. Coba lagi nanti.';

  @override
  String get bejelujorGoOfflineTooltip => 'Jadikan lokal';

  @override
  String get bejelujorGoOfflineTitle => 'Jadikan lokal?';

  @override
  String get bejelujorGoOfflineBody =>
      'Salinan di server dihapus permanen. Anggota lain kehilangan akses cloud. Data di HP ini tetap ada sebagai Mode Lokal.';

  @override
  String bejelujorGoOfflineBodyWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count anggota lain kehilangan akses cloud. Undangan aktif ikut hilang. Salinan server dihapus permanen. Data di HP ini tetap Mode Lokal.',
      one: '1 anggota lain kehilangan akses cloud. Undangan aktif ikut hilang. Salinan server dihapus permanen. Data di HP ini tetap Mode Lokal.',
      zero: 'Tidak ada anggota lain di cloud. Undangan aktif ikut hilang. Salinan server dihapus permanen. Data di HP ini tetap Mode Lokal.',
    );
    return '$_temp0';
  }

  @override
  String get bejelujorGoOfflineAck =>
      'Saya paham anggota dan undangan kehilangan akses cloud';

  @override
  String get bejelujorGoOfflineConfirm => 'Jadikan lokal';

  @override
  String get bejelujorGoOfflineDone => 'Silsilah sekarang Mode Lokal.';

  @override
  String get bejelujorGoOfflineErrorNetwork =>
      'Tidak ada koneksi. Mode Cloud belum diubah.';

  @override
  String get bejelujorGoOfflineErrorForbidden =>
      'Hanya pemilik yang bisa menjadikan silsilah lokal.';

  @override
  String get bejelujorGoOfflineErrorGeneric =>
      'Gagal menjadikan lokal. Mode Cloud belum diubah.';

  @override
  String get bejelujorTransferOwnershipAction => 'Serahkan pemilik';

  @override
  String get bejelujorTransferOwnershipTitle => 'Serahkan pemilik silsilah?';

  @override
  String bejelujorTransferOwnershipBody(String recipient) {
    return 'Kamu menyerahkan pemilik ke $recipient. Setelah itu kamu jadi editor dan tidak bisa kelola anggota atau undangan.';
  }

  @override
  String get bejelujorTransferOwnershipPickTitle => 'Pilih pemilik baru';

  @override
  String get bejelujorTransferOwnershipPickEmpty =>
      'Undang anggota dulu sebelum menyerahkan pemilik.';

  @override
  String get bejelujorTransferOwnershipMembersHint =>
      'Ketuk anggota untuk aksi, atau tahan untuk langsung serahkan pemilik.';

  @override
  String get bejelujorMembersMakeOwnerAction => 'Jadikan pemilik';

  @override
  String get bejelujorTransferOwnershipConfirm => 'Serahkan pemilik';

  @override
  String get bejelujorTransferOwnershipDone =>
      'Pemilik silsilah sudah diserahkan.';

  @override
  String get bejelujorTransferOwnershipErrorCredentials =>
      'Kata sandi salah. Coba lagi.';

  @override
  String get bejelujorTransferOwnershipErrorGeneric =>
      'Gagal menyerahkan pemilik. Coba lagi nanti.';

  @override
  String get bejelujorForkTooltip => 'Gandakan';

  @override
  String get bejelujorForkTitle => 'Gandakan silsilah?';

  @override
  String get bejelujorForkBody =>
      'Salinan mandiri dibuat dengan kamu sebagai pemilik. Relasi dan teks ikut; foto cloud tidak disalin.';

  @override
  String get bejelujorForkConfirm => 'Gandakan';

  @override
  String get bejelujorForkBusy => 'Menggandakan...';

  @override
  String get bejelujorForkDone => 'Salinan silsilah siap.';

  @override
  String get bejelujorForkErrorNetwork =>
      'Tidak ada koneksi. Silsilah belum digandakan.';

  @override
  String get bejelujorForkErrorGeneric =>
      'Gagal menggandakan silsilah. Coba lagi nanti.';

  @override
  String get bejelujorHistoryTitle => 'Riwayat edit';

  @override
  String get bejelujorHistoryEmpty => 'Belum ada riwayat untuk orang ini.';

  @override
  String get bejelujorHistoryLoadFailed => 'Riwayat gagal dimuat. Coba lagi.';

  @override
  String get bejelujorHistoryOpCreate => 'Ditambahkan';

  @override
  String get bejelujorHistoryOpUpdate => 'Diubah';

  @override
  String get bejelujorHistoryOpDelete => 'Dihapus';

  @override
  String get bejelujorHistoryRestoreAction => 'Kembalikan';

  @override
  String get bejelujorHistoryRestoreTitle => 'Kembalikan versi ini?';

  @override
  String get bejelujorHistoryRestoreBody =>
      'Perubahan dikirim sebagai edit baru lewat sync. Versi sekarang diganti dengan isi sebelumnya.';

  @override
  String get bejelujorHistoryRestoreConfirm => 'Kembalikan';

  @override
  String get bejelujorHistoryRestoreDone => 'Versi sebelumnya dikembalikan.';

  @override
  String get bejelujorHistoryRestoreFailed =>
      'Gagal mengembalikan versi. Coba lagi.';

  @override
  String bejelujorConflictBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bidang perlu kamu cek',
      one: '1 bidang perlu kamu cek',
    );
    return '$_temp0';
  }

  @override
  String get bejelujorConflictBannerHint =>
      'Server sudah punya versi lebih baru. Ketuk untuk pilih mana yang dipakai.';

  @override
  String get bejelujorConflictDiffTitle => 'Pilih versi data';

  @override
  String get bejelujorConflictDiffIntro =>
      'Per bidang di bawah, ketuk salah satu isi yang mau dipakai. Awalnya semua mengikuti server.';

  @override
  String get bejelujorDiffMine => 'Yang kamu kirim';

  @override
  String get bejelujorDiffTheirs => 'Versi server';

  @override
  String get bejelujorDiffPickMineAll => 'Semua dari HP';

  @override
  String get bejelujorDiffPickTheirsAll => 'Semua dari server';

  @override
  String get bejelujorDiffChosen => 'Dipilih';

  @override
  String get bejelujorDiffApply => 'Simpan pilihan';

  @override
  String get bejelujorSyncErrorValidation =>
      'Data yang dikirim tidak lolos validasi. Coba pilih ulang di layar konflik ya.';

  @override
  String get bejelujorSyncErrorRevConflict =>
      'Silsilah sedang diubah dari tempat lain. Tunggu sebentar lalu sinkronkan lagi ya.';

  @override
  String get bejelujorSyncErrorForbiddenRole =>
      'Akunmu cuma bisa lihat silsilah ini, tidak bisa mengedit.';

  @override
  String get bejelujorSyncFieldEmpty => '(kosong)';

  @override
  String get bejelujorSyncFieldTitle => 'Judul silsilah';

  @override
  String get bejelujorSyncFieldName => 'Nama tampilan';

  @override
  String get bejelujorSyncFieldGiven => 'Nama depan';

  @override
  String get bejelujorSyncFieldSurname => 'Nama belakang / marga';

  @override
  String get bejelujorSyncFieldPrefix => 'Gelar depan';

  @override
  String get bejelujorSyncFieldSuffix => 'Gelar belakang';

  @override
  String get bejelujorSyncFieldNickname => 'Nama panggilan';

  @override
  String get bejelujorSyncFieldSex => 'Jenis kelamin';

  @override
  String get bejelujorSyncFieldIsLiving => 'Masih hidup';

  @override
  String get bejelujorSyncFieldLivingYes => 'Ya';

  @override
  String get bejelujorSyncFieldLivingNo => 'Tidak / sudah wafat';

  @override
  String get bejelujorSyncFieldNotes => 'Catatan';

  @override
  String get bejelujorSyncFieldPartner1 => 'Pasangan 1';

  @override
  String get bejelujorSyncFieldPartner2 => 'Pasangan 2';

  @override
  String get bejelujorSyncFieldRelationStatus => 'Status hubungan';

  @override
  String get bejelujorSyncFieldMarriageKind => 'Jenis perkawinan';

  @override
  String get bejelujorSyncFieldPedigree => 'Hubungan anak';

  @override
  String get bejelujorSyncFieldSortOrder => 'Urutan';

  @override
  String get bejelujorSyncFieldPersonId => 'Orang terkait';

  @override
  String get bejelujorSyncFieldFamilyId => 'Keluarga terkait';

  @override
  String get bejelujorSyncFieldEventType => 'Jenis peristiwa';

  @override
  String get bejelujorSyncFieldDateText => 'Tanggal (teks)';

  @override
  String get bejelujorSyncFieldDateKind => 'Jenis tanggal';

  @override
  String get bejelujorSyncFieldDateFrom => 'Tanggal awal';

  @override
  String get bejelujorSyncFieldDateTo => 'Tanggal akhir';

  @override
  String get bejelujorSyncFieldPlace => 'Tempat';

  @override
  String get bejelujorSyncFieldValue => 'Nilai';

  @override
  String get bejelujorSyncFieldGrantedBy => 'Diberikan oleh';

  @override
  String get bejelujorSyncFieldNote => 'Catatan gelar';

  @override
  String get bejelujorSyncFieldClanId => 'Marga';

  @override
  String get bejelujorSyncFieldAcquiredKind => 'Cara memperoleh marga';

  @override
  String get bejelujorMergeAction => 'Gabungkan duplikat';

  @override
  String get bejelujorMergeCandidatesTitle => 'Kemungkinan duplikat';

  @override
  String get bejelujorMergeCandidatesHint =>
      'Skor dari nama, tahun lahir, dan orang tua. Gabungan menempel data ke orang yang dipertahankan.';

  @override
  String get bejelujorMergeCandidatesEmpty =>
      'Tidak ada pasangan mirip (skor ≥ 70) untuk orang ini.';

  @override
  String bejelujorMergeScore(int score) {
    return 'Skor $score';
  }

  @override
  String get bejelujorMergeDiffTitle => 'Pilih data yang dipertahankan';

  @override
  String get bejelujorMergeConfirmTitle => 'Gabungkan orang ini?';

  @override
  String bejelujorMergeConfirmBody(String keep, String discard) {
    return '$keep tetap ada. $discard dihapus; keluarga, peristiwa, dan foto dipindahkan ke $keep.';
  }

  @override
  String get bejelujorMergeConfirmAction => 'Gabungkan';

  @override
  String get bejelujorMergeDone => 'Orang digabung.';

  @override
  String get bejelujorMergeFailed => 'Gagal menggabungkan. Coba lagi.';

  @override
  String get bejelujorPublicShareAction => 'Bagikan Publik';

  @override
  String get bejelujorPublicShareHint =>
      'Siapa pun dapat melihat melalui tautan publik.';

  @override
  String get bejelujorPublicShareCreated => 'Tautan publik siap dibagikan';

  @override
  String get bejelujorPublicShareFailed =>
      'Gagal membuat tautan publik. Coba lagi.';

  @override
  String get bejelujorDeleteTreeOnlineBody =>
      'Salinan cloud ikut dihapus untuk semua anggota. Data di perangkat ini juga ikut terhapus.';

  @override
  String get bejelujorMembersTitle => 'Anggota silsilah';

  @override
  String get bejelujorMembersInviteSection => 'Undang keluarga';

  @override
  String get bejelujorMembersInviteByUsername => 'Undang lewat username';

  @override
  String get bejelujorMembersInviteUsernameHint =>
      'Username SambasKu (tanpa @)';

  @override
  String get bejelujorMembersInviteUsernameEmpty => 'Pilih pengguna dulu ya.';

  @override
  String get bejelujorMembersInviteUsernameDone =>
      'Undangan terkirim ke akun itu';

  @override
  String bejelujorMembersInviteUsernameDoneCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Undangan terkirim ke $count akun',
      one: 'Undangan terkirim ke 1 akun',
    );
    return '$_temp0';
  }

  @override
  String get bejelujorMembersInvitePickAction => 'Cari & pilih pengguna';

  @override
  String get bejelujorMembersInvitePickTitle => 'Pilih pengguna';

  @override
  String get bejelujorMembersInvitePickHint => 'Ketik username...';

  @override
  String get bejelujorMembersInvitePickPrompt =>
      'Ketik minimal 2 huruf untuk mencari.';

  @override
  String get bejelujorMembersInvitePickEmpty => 'Username tidak ditemukan.';

  @override
  String get bejelujorMembersInvitePickFailed =>
      'Gagal memuat pencarian. Coba lagi ya.';

  @override
  String bejelujorMembersInvitePickConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pilih $count orang',
      one: 'Pilih 1 orang',
      zero: 'Pilih pengguna',
    );
    return '$_temp0';
  }

  @override
  String get bejelujorMembersInvitePickClear => 'Hapus pilihan';

  @override
  String get bejelujorMembersInviteLinkSection => 'Atau bagikan tautan';

  @override
  String get bejelujorMembersInviteEditor => 'Editor';

  @override
  String get bejelujorMembersInviteEditorHint =>
      'Dapat melihat dan mengubah data.';

  @override
  String get bejelujorMembersInviteViewer => 'Pembaca';

  @override
  String get bejelujorMembersInviteViewerHint => 'Hanya dapat melihat data.';

  @override
  String get bejelujorMembersInviteLinkEditor => 'Buat tautan Editor';

  @override
  String get bejelujorMembersInviteLinkViewer => 'Buat tautan Pembaca';

  @override
  String get bejelujorMembersInviteCreated => 'Link undangan siap dibagikan';

  @override
  String get bejelujorMembersListSection => 'Anggota';

  @override
  String bejelujorMembersJoinedAt(String date) {
    return 'Akses sejak $date';
  }

  @override
  String get bejelujorMembersRoleOwner => 'Pemilik';

  @override
  String get bejelujorMembersRoleEditor => 'Editor';

  @override
  String get bejelujorMembersRoleViewer => 'Pembaca';

  @override
  String get bejelujorPendingInvitesTitle => 'Undangan silsilah';

  @override
  String get bejelujorPendingInvitesEmpty => 'Tidak ada undangan menunggu.';

  @override
  String get bejelujorPendingInvitesHubEntry => 'Undangan';

  @override
  String get bejelujorPendingInvitesAccept => 'Terima';

  @override
  String get bejelujorPendingInvitesDecline => 'Tolak';

  @override
  String get bejelujorPendingInvitesDeclined => 'Undangan ditolak';

  @override
  String bejelujorPendingInvitesInvitedBy(String name) {
    return 'Dari $name';
  }

  @override
  String bejelujorPendingInvitesExpires(String date) {
    return 'Berlaku sampai $date';
  }

  @override
  String get bejelujorMembersRevokeTitle => 'Cabut akses?';

  @override
  String get bejelujorMembersRevokeBody =>
      'Orang ini tidak bisa sync silsilah lagi dari akunnya.';

  @override
  String get bejelujorMembersRevokeConfirm => 'Cabut';

  @override
  String get bejelujorMembersOfflineOnly =>
      'Anggota hanya untuk silsilah Mode Cloud.';

  @override
  String get bejelujorPersonProfileSection => 'Profil SambasKu';

  @override
  String bejelujorPersonProfileLinked(String username) {
    return '@$username';
  }

  @override
  String get bejelujorPersonProfileOpen => 'Buka profil';

  @override
  String get bejelujorPersonProfileLink => 'Kaitkan ke anggota';

  @override
  String get bejelujorPersonProfileUnlink => 'Lepas kaitan';

  @override
  String get bejelujorPersonProfilePickTitle => 'Pilih anggota';

  @override
  String get bejelujorPersonProfileEmptyMembers =>
      'Belum ada anggota lain yang bisa dikaitkan.';

  @override
  String get bejelujorPersonProfileLinkDone => 'Profil sudah dikaitkan';

  @override
  String get bejelujorPersonProfileUnlinkDone => 'Kaitan profil dilepas';

  @override
  String get bejelujorPersonProfileError =>
      'Gagal mengkaitkan profil. Coba lagi nanti ya.';

  @override
  String get bejelujorMembersErrorGeneric =>
      'Gagal memuat anggota. Coba lagi nanti ya.';

  @override
  String get bejelujorMembersErrorForbidden =>
      'Hanya pemilik yang bisa mengelola undangan.';

  @override
  String get bejelujorMembersInviteExpired =>
      'Undangan sudah kedaluwarsa. Minta link baru ya.';

  @override
  String get bejelujorMembersInviteMissing =>
      'Undangan tidak ditemukan atau sudah dicabut.';

  @override
  String get bejelujorMembersInviteNotForYou =>
      'Undangan ini ditujukan ke akun lain.';

  @override
  String get bejelujorMembersInviteLocalCollision =>
      'Silsilah ini sudah ada di HP untuk akun lain. Login akun itu, atau terima undangan di perangkat lain.';

  @override
  String get bejelujorMembersLoginRequired =>
      'Login dulu untuk menerima undangan.';

  @override
  String get bejelujorMembersAcceptTitle => 'Terima undangan';

  @override
  String get bejelujorMembersAcceptBody =>
      'Kamu diundang bergabung ke silsilah keluarga. Setelah diterima, silsilah muncul di daftar kamu.';

  @override
  String get bejelujorMembersAcceptAction => 'Terima undangan';

  @override
  String get bejelujorMembersAcceptBusy => 'Menerima...';

  @override
  String get bejelujorMembersAcceptDone => 'Kamu sudah bergabung.';

  @override
  String get bejelujorMembersAlreadyOwner => 'Kamu sudah pemilik silsilah ini.';

  @override
  String get bejelujorSyncSyncing => 'Menyinkronkan';

  @override
  String bejelujorSyncPending(int count) {
    return '$count perubahan belum terkirim';
  }

  @override
  String get bejelujorTreeAccessLost =>
      'Kamu sudah tidak punya akses ke silsilah ini.';

  @override
  String get bejelujorSyncNowAction => 'Sinkronkan sekarang';

  @override
  String get bejelujorSyncTapHint => 'Ketuk untuk kirim perubahan ke server';

  @override
  String get bejelujorSyncErrorGeneric =>
      'Gagal menyinkronkan silsilah. Coba lagi nanti ya.';

  @override
  String get bejelujorLogoutPendingTitle => 'Ada perubahan belum terkirim';

  @override
  String bejelujorLogoutPendingBody(int count) {
    return '$count perubahan silsilah belum terkirim. Perubahan itu tetap tersimpan di HP ini dan terkirim saat kamu login lagi dengan akun ini, lalu membuka silsilahnya.';
  }

  @override
  String get bejelujorLogoutPendingConfirm => 'Tetap logout';

  @override
  String get bejelujorRenameTreeTitle => 'Ganti nama silsilah';

  @override
  String get bejelujorRenameTreeSave => 'Simpan';

  @override
  String get bejelujorRenameTreeTooLong => 'Nama maksimal 120 huruf ya.';

  @override
  String get bejelujorAddRelation => 'Tambah relasi';

  @override
  String get bejelujorChildPickPartner => 'Anak ini dari pasangan yang mana?';

  @override
  String get bejelujorRelationSpouse => 'Pasangan';

  @override
  String get bejelujorRelationHusband => 'Suami';

  @override
  String get bejelujorRelationWife => 'Istri';

  @override
  String get bejelujorRelationSon => 'Anak laki-laki';

  @override
  String get bejelujorRelationDaughter => 'Anak perempuan';

  @override
  String get bejelujorRelationChild => 'Anak';

  @override
  String get bejelujorRelationBrother => 'Saudara laki-laki';

  @override
  String get bejelujorRelationSister => 'Saudara perempuan';

  @override
  String get bejelujorRelationFather => 'Ayah';

  @override
  String get bejelujorRelationMother => 'Ibu';

  @override
  String get bejelujorRelationParent => 'Orang tua';

  @override
  String get bejelujorNewPerson => 'Buat baru';

  @override
  String get bejelujorPickExisting => 'Pilih yang sudah ada';

  @override
  String get bejelujorPersonNameHint => 'Nama (opsional)';

  @override
  String get bejelujorPersonNamePartsShow => 'Lihat bagian nama';

  @override
  String get bejelujorPersonNamePartsHide => 'Sembunyikan bagian nama';

  @override
  String get bejelujorPersonPrefixHint => 'Awalan (Pak Haji, Datuk)';

  @override
  String get bejelujorPersonGivenHint => 'Nama depan / given';

  @override
  String get bejelujorPersonSurnameHint => 'Nama belakang / marga';

  @override
  String get bejelujorPersonSuffixHint => 'Akhiran (Jr., III)';

  @override
  String get bejelujorPersonNicknameHint => 'Nama panggilan / julukan';

  @override
  String get bejelujorSexLabel => 'Jenis kelamin';

  @override
  String get bejelujorSexMale => 'Laki-laki';

  @override
  String get bejelujorSexFemale => 'Perempuan';

  @override
  String get bejelujorSexUnknown => 'Tidak diketahui';

  @override
  String get bejelujorContactSection => 'Kontak';

  @override
  String get bejelujorContactManualHint =>
      'Ketik manual. Aplikasi tidak membaca buku telepon.';

  @override
  String get bejelujorContactAdd => 'Tambah kontak';

  @override
  String get bejelujorContactValueHint => 'Nomor, email, atau tautan';

  @override
  String get bejelujorContactRemove => 'Hapus kontak';

  @override
  String get bejelujorContactPhone => 'Telepon';

  @override
  String get bejelujorContactEmail => 'Email';

  @override
  String get bejelujorContactWhatsapp => 'WhatsApp';

  @override
  String get bejelujorContactInstagram => 'Instagram';

  @override
  String get bejelujorContactFacebook => 'Facebook';

  @override
  String get bejelujorContactTiktok => 'TikTok';

  @override
  String get bejelujorContactYoutube => 'YouTube';

  @override
  String get bejelujorContactWebsite => 'Situs';

  @override
  String get bejelujorContactOther => 'Lainnya';

  @override
  String get bejelujorAppellationsSection => 'Panggilan';

  @override
  String get bejelujorAppellationsHint =>
      'Petuturan kekerabatan khas Sambas, contoh: Paklong, Maklong, Pakngah. Boleh lebih darik satu.';

  @override
  String get bejelujorAppellationsValueHint => 'Panggilan (mis. Paklong)';

  @override
  String get bejelujorAppellationsAdd => 'Tambah panggilan';

  @override
  String get bejelujorAppellationsRemove => 'Hapus panggilan';

  @override
  String get bejelujorPersonTitlesSection => 'Gelar adat';

  @override
  String get bejelujorPersonTitlesHint =>
      'Gelar adat yang pernah kamu terima, misalnya panglima, datuk. Boleh lebih dari satu, boleh isi tanggal.';

  @override
  String get bejelujorPersonTitlesTitleHint => 'Nama gelar';

  @override
  String get bejelujorPersonTitlesGrantedByHint => 'Diberikan oleh (opsional)';

  @override
  String get bejelujorPersonTitlesNoteHint => 'Catatan (opsional)';

  @override
  String get bejelujorPersonTitlesAdd => 'Tambah gelar';

  @override
  String get bejelujorPersonTitlesRemove => 'Hapus gelar';

  @override
  String get bejelujorClansSection => 'Marga / suku';

  @override
  String get bejelujorClansHint =>
      'Marga atau suku yang kamu miliki. Boleh lebih dari satu, misalnya dari lahir dan dari kawin.';

  @override
  String get bejelujorClansAdd => 'Tambah marga';

  @override
  String get bejelujorClansRemove => 'Hapus dari orang ini';

  @override
  String get bejelujorClanNameHint => 'Nama marga';

  @override
  String get bejelujorClanCreate => 'Buat marga baru';

  @override
  String get bejelujorClanAcquiredBirth => 'Dari lahir';

  @override
  String get bejelujorClanAcquiredMarriage => 'Dari kawin';

  @override
  String get bejelujorClanAcquiredAdoption => 'Dari angkat';

  @override
  String get bejelujorClanPickTitle => 'Pilih marga';

  @override
  String get bejelujorClanAcquiredTitle => 'Cara memperoleh';

  @override
  String get bejelujorSave => 'Simpan';

  @override
  String get bejelujorErrorCycle =>
      'Relasi ini bikin silsilah berputar. Coba orang lain.';

  @override
  String get bejelujorErrorSelfLink =>
      'Orang tidak bisa dihubungkan ke dirinya sendiri.';

  @override
  String get bejelujorErrorNoParentsForSibling =>
      'Orang ini belum punya orang tua di silsilah. Tambah ayah atau ibu dulu baru saudara.';

  @override
  String get bejelujorErrorParentChildMarriage =>
      'Orang tua dan anak tidak bisa dijadukan pasangan. Pakai relasi ayah/ibu atau anak.';

  @override
  String get bejelujorErrorChildOtherMarriage =>
      'Orang ini sudah anak di pasangan lain. Pilih pasangan yang sama.';

  @override
  String get bejelujorErrorSexRoleMismatch =>
      'Jenis kelamin orang ini tidak cocok dengan peran relasi (misalnya ibu tapi tercatat laki-laki). Ubah jenis kelamin di profil orang dulu.';

  @override
  String get bejelujorParentCoupleSectionTitle => 'Pasangan ortu';

  @override
  String get bejelujorParentCoupleSectionHint =>
      'Anak dicatat di bawah pasangan ini di pohon.';

  @override
  String get bejelujorParentCoupleChange => 'Ganti';

  @override
  String get bejelujorParentCoupleCurrent => 'Aktif';

  @override
  String bejelujorParentCoupleLabel(String parent1, String parent2) {
    return '$parent1 · $parent2';
  }

  @override
  String get bejelujorReassignChildCoupleTitle => 'Pindahkan ke pasangan ini?';

  @override
  String bejelujorReassignChildCoupleBody(String coupleLabel) {
    return 'Anak akan dicatat di bawah $coupleLabel. Relasi ke pasangan ortu sebelumnya dilepas.';
  }

  @override
  String get bejelujorReassignChildCoupleConfirm => 'Pindahkan';

  @override
  String get bejelujorDeletePersonTitle => 'Hapus orang ini?';

  @override
  String get bejelujorDeletePersonBody => 'Relasi ke orang ini akan dilepas.';

  @override
  String bejelujorDeletePersonsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hapus $count orang?',
      one: 'Hapus 1 orang?',
    );
    return '$_temp0';
  }

  @override
  String get bejelujorDeletePersonsBody =>
      'Relasi mereka dilepas. Orang yang tidak dipilih tetap ada.';

  @override
  String bejelujorDeletePersonsAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hapus $count orang',
      one: 'Hapus 1 orang',
    );
    return '$_temp0';
  }

  @override
  String get bejelujorDeletePersonsBusy => 'Menghapus...';

  @override
  String bejelujorDeletePersonsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orang dihapus.',
      one: '1 orang dihapus.',
    );
    return '$_temp0';
  }

  @override
  String get bejelujorDeletePersonsFailed => 'Orang belum terhapus. Coba lagi.';

  @override
  String get bejelujorListSelectAll => 'Pilih semua';

  @override
  String get bejelujorDataLocalNotice =>
      'Data silsilah tersimpan di perangkat ini sampai kamu export atau sync nanti.';

  @override
  String get bejelujorPrimaryPhoto => 'Foto utama';

  @override
  String get bejelujorChangePrimaryPhoto => 'Ganti foto utama';

  @override
  String get bejelujorLivingStatus => 'Masih hidup';

  @override
  String get bejelujorDivorced => 'Bercerai';

  @override
  String get bejelujorSpouseStatusTitle => 'Status perkawinan';

  @override
  String get bejelujorSpouseStatusMarried => 'Menikah';

  @override
  String get bejelujorMarriageKindTitle => 'Cara kawin';

  @override
  String get bejelujorMarriageKindUnset => 'Belum diisi';

  @override
  String get bejelujorMarriageKindResmi => 'Resmi';

  @override
  String get bejelujorMarriageKindAdat => 'Adat';

  @override
  String get bejelujorMarriageKindSiri => 'Siri';

  @override
  String get bejelujorMarriageKindKawinLari => 'Kawin lari';

  @override
  String get bejelujorMarriageKindTidakTercatat => 'Tidak tercatat';

  @override
  String get bejelujorEventMarriage => 'Menikah';

  @override
  String get bejelujorAlbumSection => 'Album foto';

  @override
  String get bejelujorAlbumAdd => 'Tambah foto';

  @override
  String get bejelujorAlbumSetPrimary => 'Jadikan foto utama';

  @override
  String get bejelujorAlbumDelete => 'Hapus foto';

  @override
  String get bejelujorAlbumDeleteTitle => 'Hapus foto ini?';

  @override
  String get bejelujorAlbumDeleteBody =>
      'Foto dihapus dari album. Tindakan ini tidak bisa dibatalkan.';

  @override
  String get bejelujorAlbumDeleteConfirm => 'Hapus';

  @override
  String get bejelujorMediaMetaAction => 'Edit info foto';

  @override
  String get bejelujorMediaMetaTitle => 'Info foto';

  @override
  String get bejelujorMediaMetaSave => 'Simpan info';

  @override
  String get bejelujorMediaCaptionLabel => 'Keterangan';

  @override
  String get bejelujorMediaCaptionHint => 'Misal: resepsi di rumah nenek';

  @override
  String get bejelujorMediaSourceLabel => 'Sumber';

  @override
  String get bejelujorMediaSourceHint => 'Misal: koleksi keluarga, studio Udin';

  @override
  String get bejelujorMediaPlaceLabel => 'Tempat ambil';

  @override
  String get bejelujorMediaPlaceHint => 'Kota atau desa (teks bebas)';

  @override
  String get bejelujorMediaTakenHint => 'Tanggal ambil (opsional)';

  @override
  String get bejelujorMediaTagsAction => 'Tag orang di foto';

  @override
  String get bejelujorMediaTagsTitle => 'Siapa di foto ini?';

  @override
  String get bejelujorMediaTagsSave => 'Simpan tag';

  @override
  String get bejelujorGalleryTitle => 'Galeri foto';

  @override
  String get bejelujorGalleryEmpty =>
      'Belum ada foto di silsilah ini. Tambah dari album orang dulu ya.';

  @override
  String get bejelujorGalleryPhotoSemantics => 'Foto silsilah';

  @override
  String get bejelujorKinshipAction => 'Hubungan dengan…';

  @override
  String get bejelujorKinshipPickTitle => 'Pilih orang kedua';

  @override
  String get bejelujorKinshipResultTitle => 'Hubungan';

  @override
  String get bejelujorKinshipSelf => 'Orang yang sama';

  @override
  String bejelujorKinshipAncestor(String nameA, String nameB, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count generasi',
      one: '1 generasi',
    );
    return '$nameA leluhur $nameB ($_temp0 ke atas)';
  }

  @override
  String bejelujorKinshipDescendant(String nameA, String nameB, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count generasi',
      one: '1 generasi',
    );
    return '$nameA keturunan $nameB ($_temp0 ke bawah)';
  }

  @override
  String get bejelujorKinshipSibling => 'Saudara kandung';

  @override
  String get bejelujorKinshipHalfSibling => 'Saudara seayah atau seibu';

  @override
  String bejelujorKinshipCousin(int degree, String removed) {
    return 'Sepupu ${degree}x$removed';
  }

  @override
  String bejelujorKinshipCousinRemoved(int count) {
    return ', ${count}x dihilangkan';
  }

  @override
  String get bejelujorKinshipCousinMisanHint => ' (misan)';

  @override
  String get bejelujorKinshipCousinMindoanHint => ' (mindoan)';

  @override
  String get bejelujorKinshipUnrelated => 'Belum ada hubungan di silsilah ini';

  @override
  String get bejelujorDescendantBookAction => 'Buku keturunan';

  @override
  String get bejelujorDescendantBookShareFailed =>
      'Gagal membuat buku keturunan';

  @override
  String get bejelujorFanChartAction => 'Bagan leluhur';

  @override
  String get bejelujorFanChartTitle => 'Bagan leluhur';

  @override
  String bejelujorFanChartGenerations(int count) {
    return '$count gen';
  }

  @override
  String get bejelujorFanChartMissingFocal =>
      'Orang fokus tidak ada di silsilah ini';

  @override
  String get bejelujorFanChartEmpty => 'Belum ada data untuk digambar';

  @override
  String get bejelujorTimelineSection => 'Linimasa';

  @override
  String get bejelujorTimelineEmpty => 'Belum ada peristiwa bertanggal';

  @override
  String get bejelujorTimelinePhoto => 'Foto';

  @override
  String bejelujorTimelineAgeAt(int years) {
    return 'usia $years tahun';
  }

  @override
  String get bejelujorPdfShareAction => 'Bagikan PDF';

  @override
  String get bejelujorPdfShareFailed => 'Gagal membuat PDF';

  @override
  String get bejelujorPdfBrandTagline =>
      'Rumah Digital untuk Bahasa dan Budaya Sambas';

  @override
  String get bejelujorPersonProfilePdfAction => 'Cetak data personal';

  @override
  String get bejelujorPdfSectionIdentity => 'Identitas';

  @override
  String get bejelujorPdfSectionParents => 'Orang tua';

  @override
  String get bejelujorPdfSectionSpouses => 'Pasangan';

  @override
  String get bejelujorPdfSectionChildren => 'Anak';

  @override
  String get bejelujorPdfSectionEvents => 'Peristiwa';

  @override
  String get bejelujorPdfSectionContacts => 'Kontak';

  @override
  String get bejelujorPdfSectionAppellations => 'Panggilan';

  @override
  String get bejelujorPdfSectionGallery => 'Galeri';

  @override
  String get bejelujorPdfFieldSex => 'Jenis kelamin';

  @override
  String get bejelujorPdfFieldLiving => 'Status hidup';

  @override
  String get bejelujorPdfEmptySection => 'Tidak ada data';

  @override
  String get bejelujorPdfDeceased => 'Meninggal dunia';

  @override
  String bejelujorPdfMarriageWith(String name) {
    return 'Menikah dengan $name';
  }

  @override
  String bejelujorKinSpouse(String name) {
    return 'Pasangan: $name';
  }

  @override
  String bejelujorKinSpouseGoPov(String name) {
    return 'Lihat silsilah $name';
  }

  @override
  String get bejelujorEventBirth => 'Lahir';

  @override
  String get bejelujorEventDeath => 'Meninggal';

  @override
  String get bejelujorLifeEventsSection => 'Peristiwa';

  @override
  String get bejelujorLifeEventsHint =>
      'Catat lulus, kerja, penghargaan, atau peristiwa lain.';

  @override
  String get bejelujorEventGraduation => 'Lulus sekolah / kuliah';

  @override
  String get bejelujorEventOccupation => 'Mulai kerja';

  @override
  String get bejelujorEventAward => 'Mendapat penghargaan';

  @override
  String get bejelujorEventOther => 'Lainnya';

  @override
  String get bejelujorLifeEventTitleHintGrad =>
      'Nama sekolah / kampus (opsional)';

  @override
  String get bejelujorLifeEventTitleHintOccu => 'Nama pekerjaan (opsional)';

  @override
  String get bejelujorLifeEventTitleHintEven => 'Jenis peristiwa (wajib)';

  @override
  String get bejelujorLifeEventTitleRequired => 'Isi judul peristiwa dulu.';

  @override
  String get bejelujorLifeEventsAdd => 'Tambah peristiwa';

  @override
  String get bejelujorLifeEventsRemove => 'Hapus';

  @override
  String get bejelujorLifeEventsPickType => 'Pilih jenis peristiwa';

  @override
  String get bejelujorEventDateHint => 'Tanggal (opsional)';

  @override
  String get bejelujorPlaceSearchAction => 'Cari di peta';

  @override
  String get bejelujorPlaceSearchTitle => 'Cari tempat';

  @override
  String get bejelujorPlaceSearchHint => 'Kota, desa, atau daerah';

  @override
  String get bejelujorPlaceSearchEmpty =>
      'Ketik minimal 3 huruf untuk mencari.';

  @override
  String get bejelujorPlaceSearchFailed =>
      'Pencarian gagal. Coba lagi atau ketik manual.';

  @override
  String get bejelujorPlaceOsmAttribution =>
      'Data peta © OpenStreetMap contributors';

  @override
  String get bejelujorPlaceGeocoded => 'Terhubung ke peta';

  @override
  String get bejelujorPlaceClearGeocode => 'Lepas tautan peta';

  @override
  String get bejelujorPlaceSaveFailed => 'Tempat tidak tersimpan. Coba lagi.';

  @override
  String get bejelujorDateKindLabel => 'Cara tulis tanggal';

  @override
  String get bejelujorDateKindExact => 'Tepat';

  @override
  String get bejelujorDateKindAbout => 'Sekitar';

  @override
  String get bejelujorDateKindBefore => 'Sebelum';

  @override
  String get bejelujorDateKindAfter => 'Sesudah';

  @override
  String get bejelujorDateKindBetween => 'Antara';

  @override
  String get bejelujorDateKindRange => 'Rentang';

  @override
  String get bejelujorDateKindEstimated => 'Perkiraan';

  @override
  String get bejelujorDateKindCalculated => 'Dihitung';

  @override
  String get bejelujorDateFromHint => 'Dari tanggal';

  @override
  String get bejelujorDateToHint => 'Sampai tanggal';

  @override
  String get bejelujorDateNoteShow => 'Catatan tanggal mentah';

  @override
  String get bejelujorDateNoteHide => 'Sembunyikan catatan';

  @override
  String get bejelujorDateNoteHint => 'Mis. sebelum perang Jepang';

  @override
  String bejelujorEventDateFromFile(String date) {
    return 'Dari file: $date';
  }

  @override
  String bejelujorAgeToday(int age) {
    return 'Umur hari ini: $age tahun';
  }

  @override
  String get bejelujorEventPlaceHint => 'Tempat (opsional)';

  @override
  String get bejelujorSaveEvents => 'Simpan peristiwa';

  @override
  String get bejelujorDeletePerson => 'Hapus orang';

  @override
  String get bejelujorPersonMoreActions => 'Lainnya';

  @override
  String get bejelujorTreeMoreActions => 'Lainnya';

  @override
  String bejelujorDataHealthChip(int score) {
    return 'Skor $score';
  }

  @override
  String get bejelujorDataHealthTitle => 'Kesehatan data silsilah';

  @override
  String bejelujorDataHealthTotal(int score) {
    return 'Skor keseluruhan: $score dari 100';
  }

  @override
  String get bejelujorDataHealthDimName => 'Kelengkapan nama';

  @override
  String get bejelujorDataHealthDimNameHint =>
      'Orang dengan nama depan dan nama keluarga';

  @override
  String get bejelujorDataHealthDimDates => 'Kelengkapan tanggal';

  @override
  String get bejelujorDataHealthDimDatesHint =>
      'Event lahir/wafat/nikah yang punya tanggal';

  @override
  String get bejelujorDataHealthDimAge => 'Konsistensi usia';

  @override
  String get bejelujorDataHealthDimAgeHint =>
      'Tidak ada tanggal bentrok atau umur tidak masuk akal';

  @override
  String get bejelujorDataHealthDimConnectivity => 'Keterhubungan';

  @override
  String get bejelujorDataHealthDimConnectivityHint =>
      'Orang yang terhubung ke keluarga';

  @override
  String get bejelujorDataHealthDimPrivacy => 'Status hidup jelas';

  @override
  String get bejelujorDataHealthDimPrivacyHint =>
      'Masih hidup atau meninggal dunia sudah terdeteksi';

  @override
  String get bejelujorOpenPersonProfile => 'Lihat profil';

  @override
  String get bejelujorPersonMenuEdit => 'Edit data personal';

  @override
  String bejelujorDeletePersonWithDescendantsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Keturunan $count orang di bawahnya ikut terhapus dari perangkat.',
      one: 'Keturunan 1 orang di bawahnya ikut terhapus dari perangkat.',
    );
    return '$_temp0';
  }

  @override
  String get bejelujorCanvasBirthLabel => 'Lahir';

  @override
  String get bejelujorCanvasDeathLabel => 'Wafat';

  @override
  String get bejelujorCanvasLongPressHint =>
      'Tekan lama kartu untuk menambah kerabat.';

  @override
  String bejelujorCanvasAgeShort(int age) {
    return '$age th';
  }

  @override
  String get bejelujorSheetMoreBelow => 'Gulir ke bawah';

  @override
  String bejelujorCanvasDobAge(String dob, int age) {
    return '$dob · $age th';
  }

  @override
  String get exploreMapHeroTitle => 'Jelajahi Sambas';

  @override
  String get exploreMapHeroBody =>
      'Ketuk untuk buka peta wilayah Kabupaten Sambas.';

  @override
  String get exploreMapHeroSemantics =>
      'Ilustrasi keluarga menjelajah Istana Alwatzikhoebillah di tepi sungai';

  @override
  String get exploreMapPosterTitle => 'Peta Sambas';

  @override
  String get exploreMapPosterOpen => 'Ketuk untuk membuka peta interaktif.';

  @override
  String get exploreMapPosterFailed =>
      'Peta tidak bisa dimuat. Periksa jaringan lalu coba lagi.';

  @override
  String get exploreMapLoadingSemantics => 'Memuat peta';

  @override
  String get exploreMapLoading => 'Memuat peta...';

  @override
  String get exploreMapStyleTitle => 'Gaya peta';

  @override
  String get exploreMapStyleFree => 'Gratis, tanpa API key';

  @override
  String get exploreMapStyleStreet => 'Jalan';

  @override
  String get exploreMapStyleSatellite => 'Satelit';

  @override
  String get exploreMapStyleTerrain => 'Terain';

  @override
  String regionKecamatanTitle(String name) {
    return 'Kecamatan $name';
  }

  @override
  String regionDesaTitle(String name) {
    return 'Desa $name';
  }

  @override
  String regionVillageCount(String count) {
    return '$count desa';
  }

  @override
  String regionVillageListHeader(String count) {
    return '$count Desa';
  }

  @override
  String get regionDesaComingSoon =>
      'Tim kami sedang menyiapkan konten desa agar menjadi sumber info yang lebih lengkap buat kamu.';

  @override
  String get regionKecamatanComingSoon =>
      'Tim kami sedang menyiapkan konten kecamatan agar menjadi sumber info yang lebih lengkap buat kamu.';

  @override
  String regionAgendaDesa(String name) {
    return 'Agenda di Desa $name';
  }

  @override
  String get regionTabProfil => 'Profil';

  @override
  String get regionTabDesa => 'Desa';

  @override
  String get regionVillageEmpty => 'Belum ada data desa untuk kecamatan ini.';

  @override
  String regionVillageItemSemantics(String name) {
    return 'Buka detail desa $name';
  }

  @override
  String get regionTabStatistik => 'Data & statistik';

  @override
  String get regionStatisticEmpty =>
      'Belum ada statistik aktif untuk wilayah ini.';

  @override
  String get regionStatisticSearchHint => 'Cari statistik';

  @override
  String get regionStatisticSearchEmpty =>
      'Tidak ada statistik yang cocok. Coba kata kunci lain ya.';

  @override
  String get regionStatisticTableSearchHint => 'Cari nama atau alamat';

  @override
  String get regionStatisticTableSearchEmpty =>
      'Tidak ada baris yang cocok. Coba kata kunci lain ya.';

  @override
  String get regionStatisticTableScrollHint =>
      'Geser ke samping untuk lihat kolom lain';

  @override
  String get exploreStatistikTableLayoutTable => 'Tabel';

  @override
  String get exploreStatistikTableLayoutCards => 'Daftar';

  @override
  String get regionStatisticFilterDrawerTitle => 'Filter';

  @override
  String get regionStatisticFilterDrawerSemantics => 'Buka filter statistik';

  @override
  String regionStatisticFilterSearchHint(String label) {
    return 'Cari $label';
  }

  @override
  String get exploreStatistikTableRowDetailTitle => 'Detail baris';

  @override
  String get regionStatisticLoadError =>
      'Statistik gagal dimuat. Coba buka lagi nanti ya.';

  @override
  String get regionStatisticLoadErrorTitle => 'Gagal memuat statistik';

  @override
  String get regionStatisticUnavailable =>
      'Statistik ini sedang tidak bisa ditampilkan.';

  @override
  String get regionStatisticUnavailableTitle => 'Statistik tidak tersedia';

  @override
  String get regionStatisticUpstreamDownTitle =>
      'Sumber data sedang bermasalah';

  @override
  String get regionStatisticUpstreamDownBody =>
      'Penyedia data tidak merespons dengan baik. Coba lagi sebentar ya.';

  @override
  String get regionStatisticContractBrokenTitle => 'Data sumber belum cocok';

  @override
  String get regionStatisticContractBrokenBody =>
      'Isi dari penyedia data tidak sesuai yang diharapkan app. Coba lagi nanti ya.';

  @override
  String get regionStatisticRetry => 'Coba lagi';

  @override
  String get regionStatisticChartUnsupportedBadge => 'Belum didukung';

  @override
  String get regionStatisticChartUnsupportedTitle =>
      'Tampilan chart belum siap';

  @override
  String regionStatisticChartUnsupportedBody(String chartType) {
    return 'Jenis chart \"$chartType\" belum bisa digambar di app. Data sumber tetap ada; coba lagi setelah update ya.';
  }

  @override
  String get regionStatisticChartUnsupportedHint =>
      'Sementara kamu masih bisa buka sumber data lewat kredit di bawah, kalau ada.';

  @override
  String get regionStatisticJoinEmptyTitle => 'Data untuk kecamatan ini kosong';

  @override
  String get regionStatisticJoinEmptyBody =>
      'Chart tidak bisa disusun dari data yang ada. Coba kecamatan lain atau cek lagi nanti ya.';

  @override
  String regionStatisticCredit(String name) {
    return '$name';
  }

  @override
  String get regionStatisticSourceLabel => 'Sumber';

  @override
  String get regionStatisticSourceSheetBody =>
      'Data diambil dari penyedia ini. Kamu bisa buka situsnya di browser dalam aplikasi.';

  @override
  String regionStatisticSelectedAxis(String xLabel, String value) {
    return '$xLabel $value';
  }

  @override
  String regionStatisticTapHint(String xLabel) {
    return 'Tap chart untuk ganti $xLabel';
  }

  @override
  String get regionStatisticChartHScrollSemantics =>
      'Chart bisa digeser ke kiri dan kanan. Dibuka di data terbaru.';

  @override
  String regionStatisticPieYearHint(String xLabel) {
    return 'Pilih $xLabel, lalu tap potongan pie';
  }

  @override
  String get regionStatisticPieTotal => 'Total';

  @override
  String get regionStatisticChartTypeLine => 'Garis';

  @override
  String get regionStatisticChartTypeBarVertical => 'Vertikal Bar';

  @override
  String get regionStatisticChartTypeBarHorizontal => 'Horizontal Bar';

  @override
  String get regionStatisticChartTypePie => 'Lingkaran';

  @override
  String get regionStatisticChartTypeTable => 'Tabel';

  @override
  String regionStatisticTableAxisColumn(String xLabel) {
    return '$xLabel';
  }

  @override
  String get regionStatisticCompareCta => 'Bandingkan dengan kecamatan lain';

  @override
  String regionStatisticCompareChangeCount(int count) {
    return 'Ubah pembanding ($count)';
  }

  @override
  String get regionStatisticCompareClear => 'Hapus semua pembanding';

  @override
  String get regionStatisticCompareSheetTitle => 'Pilih kecamatan pembanding';

  @override
  String regionStatisticCompareSheetHint(int max) {
    return 'Bisa pilih sampai $max kecamatan. Chart digabung dalam satu tampilan.';
  }

  @override
  String get regionStatisticCompareOverlayHint =>
      'Nilai digabung dalam satu chart. Legend: kecamatan · seri.';

  @override
  String get regionStatisticCompareApply => 'Terapkan';

  @override
  String regionStatisticCompareHeading(String name) {
    return 'Pembanding: $name';
  }

  @override
  String get regionStatisticCompareEmpty =>
      'Chart pembanding tidak bisa disusun untuk kecamatan ini.';

  @override
  String regionStatisticComparePickSemantics(String name) {
    return 'Pilih $name sebagai pembanding';
  }

  @override
  String regionStatisticCompareMaxToast(int max) {
    return 'Maksimal $max kecamatan untuk dibanding.';
  }

  @override
  String get regionStatisticTapPanelCollapse => 'Sembunyikan ringkasan nilai';

  @override
  String get regionStatisticTapPanelExpand => 'Tampilkan ringkasan nilai';

  @override
  String regionStatisticListItemSemantics(String title) {
    return 'Buka statistik $title';
  }

  @override
  String get regionWikipediaButton => 'Baca di Wikipedia';

  @override
  String get regionWikipediaSheetTitle => 'Wikipedia';

  @override
  String regionWikipediaSheetBody(String name) {
    return 'Baca halaman Wikipedia tentang $name. Dibuka di browser dalam aplikasi.';
  }

  @override
  String get placeNoCoordinatesTitle => 'Lokasi tempat ini belum tersedia';

  @override
  String get placeNoCoordinatesBody =>
      'Kami belum punya koordinatnya, jadi belum bisa dibuka di peta.';

  @override
  String get placeBookmarkSoonTitle => 'Bookmark tempat belum bisa dipakai';

  @override
  String get placeBookmarkSoonBody =>
      'Kami sedang berusaha membuatnya jadi lebih baik.';

  @override
  String get placeTypeSejarah => 'Sejarah';

  @override
  String get placeTypeAlam => 'Alam';

  @override
  String get placeTypeReligi => 'Religi';

  @override
  String get placeTypeTirta => 'Tirta';

  @override
  String get placeTypeAgro => 'Agro';

  @override
  String get placeTypeBahari => 'Bahari';

  @override
  String get placeTypeBudaya => 'Budaya';

  @override
  String get placeTypeWisata => 'Wisata';

  @override
  String get placeCategoryKuliner => 'Kuliner';

  @override
  String get culinaryStatusOperating => 'Buka';

  @override
  String get culinaryStatusTemporarilyClosed => 'Tutup sementara';

  @override
  String get culinaryStatusPermanentlyClosed => 'Tutup permanen';

  @override
  String get culinaryStatusUnknown => 'Belum diketahui';

  @override
  String get culinaryPlacesContribute => 'Usulkan usaha';

  @override
  String get culinaryPlacesSearchHint => 'Cari penjual atau usaha...';

  @override
  String get culinaryPlacesEmpty => 'Belum ada usaha yang cocok.';

  @override
  String get culinaryLoginTitle => 'Masuk dulu ya';

  @override
  String get culinaryPlacesLoginBody =>
      'Klaim, usul status, dan laporan butuh akun supaya bisa ditindak lanjuti.';

  @override
  String get culinaryClaimPlace => 'Klaim usaha ini';

  @override
  String get culinaryClaimPlaceBody => 'Kamu pemilik atau pengelola sah?';

  @override
  String get culinarySuggestEdit => 'Usul perbaikan data';

  @override
  String get culinarySuggestEditPlaceBody =>
      'Nama, deskripsi, atau alamat salah?';

  @override
  String get culinarySuggestOperational => 'Usulkan status buka/tutup';

  @override
  String get culinaryClaimManageTitle => 'Klaim pengelolaan';

  @override
  String get culinaryClaimEvidenceHint =>
      'Nomor WhatsApp atau akun media sosial pengelola';

  @override
  String get culinaryEvidenceShortTitle => 'Bukti kurang';

  @override
  String get culinaryEvidenceShortBody => 'Tulis bukti minimal 5 karakter ya.';

  @override
  String get culinaryClaimSent => 'Klaim terkirim';

  @override
  String get culinaryClaimPlaceSentBody =>
      'Admin akan memeriksa buktinya dulu. Kamu bisa pantau statusnya nanti.';

  @override
  String get culinaryClaimFailed => 'Klaim gagal';

  @override
  String get culinaryOperationalSent => 'Usulan terkirim';

  @override
  String get culinaryOperationalSentBody =>
      'Status baru akan tayang setelah admin setujui.';

  @override
  String get culinaryProposalFailed => 'Usulan gagal';

  @override
  String get culinaryPlaceReportSentBody =>
      'Terima kasih. Admin akan memeriksa usaha ini.';

  @override
  String get culinaryReportFailed => 'Gagal melapor';

  @override
  String get culinaryReportReasonTitle => 'Apa yang salah?';

  @override
  String get culinaryClaimEvidenceBody =>
      'Tulis bukti bahwa kamu pemilik atau pengelola sah.';

  @override
  String get culinaryClaimSubmit => 'Kirim klaim';

  @override
  String get culinaryReasonClosed => 'Tempat sudah tutup';

  @override
  String get culinaryReasonWrongLocation => 'Lokasi tidak sesuai';

  @override
  String get culinaryReasonInvalidContact => 'Kontak tidak valid';

  @override
  String get culinaryReasonMisleading => 'Informasi menyesatkan';

  @override
  String get culinaryReasonDuplicate => 'Dugaan duplikat';

  @override
  String get culinaryReasonAbuse => 'Dugaan pelanggaran';

  @override
  String get culinaryLoadFailed => 'Gagal memuat';

  @override
  String get culinaryConnectionFailed =>
      'Gagal terhubung ke server. Coba lagi dalam beberapa saat.';

  @override
  String get exploreActionsLoginBody =>
      'Usul perbaikan dan laporan butuh akun supaya bisa ditindak lanjuti.';

  @override
  String get exploreReasonSheetPlaceSubtitle =>
      'Apa yang salah dengan info tempat ini?';

  @override
  String get exploreReasonSheetCuisineSubtitle =>
      'Apa yang salah dengan info kuliner ini?';

  @override
  String get exploreEditNoChangeTitle => 'Belum ada perubahan';

  @override
  String get exploreEditNoChangeBody => 'Ubah minimal satu isian dulu ya.';

  @override
  String get exploreEditSent => 'Usulan terkirim';

  @override
  String get exploreEditSentBody =>
      'Admin akan meninjau dulu. Perubahan tayang setelah disetujui.';

  @override
  String get exploreEditFailed => 'Usulan gagal';

  @override
  String get exploreEditPlaceTitle => 'Usul perbaikan data tempat';

  @override
  String get exploreEditCuisineTitle => 'Usul perbaikan data kuliner';

  @override
  String get exploreEditIntro =>
      'Isi yang kamu tahu saja. Tim admin yang memutuskan.';

  @override
  String get exploreEditPlaceNameLabel => 'Nama tempat';

  @override
  String get exploreEditCuisineNameLabel => 'Nama kuliner';

  @override
  String get exploreEditDescriptionLabel => 'Deskripsi';

  @override
  String get exploreEditAddressLabel => 'Alamat';

  @override
  String get exploreEditIngredientsLabel => 'Bahan';

  @override
  String get exploreEditIngredientsHint => 'Pisahkan dengan koma';

  @override
  String get exploreEditSubmit => 'Kirim usulan';

  @override
  String get exploreNotFoundTitle => 'Konten tidak ditemukan';

  @override
  String get exploreNotFoundBody =>
      'Datanya mungkin belum terpasang atau jaringanmu sedang bermasalah.';

  @override
  String get placeCreditAuthor => 'Penulis';

  @override
  String get placeSectionActions => 'Aksi';

  @override
  String get placeActionViewOnMap => 'Lihat di peta';

  @override
  String get placeActionMarkOnMap => 'Tandai lokasi di peta';

  @override
  String get placeActionMarkOnMapBody =>
      'Tempat ini belum punya titik. Bantu tandai koordinatnya.';

  @override
  String get placeActionSuggestEdit => 'Usulkan perubahan';

  @override
  String get placeActionAddPhoto => 'Tambah foto';

  @override
  String get placeAddPhotoLoginGate => 'Masuk dulu untuk ikut mengisi';

  @override
  String get placeActionBookmark => 'Bookmark';

  @override
  String get placeInfoHours => 'Jam buka';

  @override
  String get placeInfoEmail => 'Email';

  @override
  String get placeInfoContactNote => 'Kontak';

  @override
  String get placePhotoSection => 'Foto';

  @override
  String get placeSourceSection => 'Sumber';

  @override
  String placeMorePhotos(String count) {
    return 'Lihat $count foto lainnya';
  }

  @override
  String get placeOtherWisataInKecamatan => 'Wisata lain di kecamatan ini';

  @override
  String placeOtherWisataInRegion(String region) {
    return 'Wisata lain di $region';
  }

  @override
  String placeAgendaTitle(String name) {
    return 'Agenda di $name';
  }

  @override
  String get exploreMapToggleLight => 'Peta mode terang';

  @override
  String get exploreMapToggleDark => 'Peta mode gelap';

  @override
  String get exploreMapReload => 'Muat ulang peta';

  @override
  String get exploreMapsOpenFailedTitle => 'Google Maps tidak bisa dibuka';

  @override
  String get exploreMapsOpenFailedBody => 'Coba lagi sebentar, ya.';

  @override
  String get exploreOpenInGoogleMaps => 'Lihat di Google Maps';

  @override
  String get explorePinsEmptyTitle => 'Belum ada tempat di peta';

  @override
  String get explorePinsEmptyBody =>
      'Daftar tempat masih kosong, atau datanya gagal dimuat.';

  @override
  String get exploreMapLoadFailedTitle => 'Peta tidak bisa dimuat';

  @override
  String get exploreFilterAll => 'Semua';

  @override
  String get exploreEmptyDestinations => 'Belum ada destinasi yang cocok.';

  @override
  String get placeSearchHint => 'Cari destinasi...';

  @override
  String get placeEmptyTitle => 'Belum ada destinasi';

  @override
  String get placeEmptyBody =>
      'Konten wisata dan kuliner sedang disiapkan. Balik lagi nanti ya.';

  @override
  String get cuisineListTitle => 'Kuliner';

  @override
  String get cuisineListSubtitle => 'Makanan khas Sambas untuk dicoba bersama';

  @override
  String get cuisineHeroSemantics =>
      'Ilustrasi keluarga menyantap makanan khas di tepi sungai';

  @override
  String get cuisineListSearchHint => 'Cari kuliner...';

  @override
  String get cuisineListNoMatch => 'Belum ada kuliner yang cocok.';

  @override
  String get cuisineListEmptyTitle => 'Belum ada kuliner';

  @override
  String get cuisineListEmptyBody =>
      'Konten kuliner khas Sambas sedang disiapkan. Balik lagi nanti ya.';

  @override
  String get cuisinePropose => 'Usulkan kuliner';

  @override
  String get cuisineDetailReportSentBody =>
      'Terima kasih. Admin akan memeriksa kuliner ini.';

  @override
  String get cuisineDetailIngredients => 'Bahan';

  @override
  String get cuisineDetailServing => 'Cara menyajikan';

  @override
  String get cuisineDetailSource => 'Sumber';

  @override
  String get cuisineDetailHelpTitle => 'Bantu lengkapi';

  @override
  String get cuisineDetailSuggestEditBody =>
      'Salah nama, deskripsi, atau bahan?';

  @override
  String get cuisineDetailReportBody => 'Data menyesatkan atau duplikat';

  @override
  String get cuisineActionAddPhoto => 'Tambah foto';

  @override
  String get cuisineAddPhotoBody => 'Kirim foto kuliner yang sudah terbit';

  @override
  String get cuisineAddPhotoIntro =>
      'Pilih hingga 5 foto. Foto langsung tayang setelah terkirim.';

  @override
  String get cuisineAddPhotoRequired => 'Pilih minimal satu foto dulu ya.';

  @override
  String get cuisineAddPhotoSentTitle => 'Foto terkirim';

  @override
  String get cuisineAddPhotoSentBody =>
      'Terima kasih. Foto kuliner sudah ditambahkan.';

  @override
  String get placePhotosNotFoundTitle => 'Foto tidak ditemukan';

  @override
  String get placePhotosNotFoundBody =>
      'Tempat ini belum punya foto, atau datanya gagal dimuat.';

  @override
  String get placePhotosEmpty => 'Belum ada foto untuk tempat ini.';

  @override
  String get placePhotosUpload => 'Unggah foto';

  @override
  String get placePinPickerTitle => 'Pilih titik';

  @override
  String get placePinPickerSearchHint => 'Cari nama atau tempel tautan Maps';

  @override
  String get placePinPickerTooShort => 'Ketik minimal 3 huruf.';

  @override
  String get placePinPickerSearching => 'Mencari...';

  @override
  String get placePinPickerNotFound => 'Tidak ketemu di Kabupaten Sambas.';

  @override
  String get placePinPickerOutOfBounds =>
      'Titik harus di dalam Kabupaten Sambas.';

  @override
  String get placePinPickerRemove => 'Hapus koordinat';

  @override
  String get placePinPickerUsePoint => 'Pakai titik ini';

  @override
  String get placePinPickerFallbackLabel => 'Titik di Sambas';

  @override
  String get placePinPickerOpenMaps => 'Buka Google Maps';

  @override
  String get placePinPickerResolvingUrl => 'Membaca tautan Maps...';

  @override
  String get placePinPickerFromMaps => 'Titik dari Google Maps';

  @override
  String get placePinPickerMapsUrlInvalid =>
      'Tautan itu bukan Google Maps yang kami kenali. Tempel tautan share dari Maps ya.';

  @override
  String get placePinPickerMapsUrlNoCoords =>
      'Tautan Maps tidak punya titik. Di Maps, share pin lokasinya lalu tempel lagi.';

  @override
  String get placePinPickerMapsUrlOutOfBounds =>
      'Titik di tautan di luar Kabupaten Sambas. Pilih lokasi di dalam Sambas ya.';

  @override
  String get placePinPickerMapsUrlFailed =>
      'Gagal membaca tautan Maps. Coba lagi sebentar ya.';

  @override
  String get placePinPickerClearField => 'Hapus teks';

  @override
  String get placePinPickerPaste => 'Tempel';

  @override
  String get placePinPickerClipboardEmpty => 'Clipboard kosong';

  @override
  String get placeProposalsTitle => 'Usulan wisata';

  @override
  String get placeProposalsCancelTitle => 'Batalkan usulan?';

  @override
  String get placeProposalsCancelBody =>
      'Usulan yang dibatalkan tidak dikirim ke peninjau.';

  @override
  String get placeProposalsCancelAction => 'Batalkan';

  @override
  String get placeProposalsLoginGate => 'Masuk dulu untuk melihat usulan kamu';

  @override
  String get placeProposalsLoadFailedTitle => 'Gagal memuat usulan';

  @override
  String get placeProposalsLoadFailedBody =>
      'Gagal memuat usulan. Periksa koneksi lalu coba lagi.';

  @override
  String get placeProposalsEmptyTitle => 'Belum ada usulan';

  @override
  String get placeProposalsEmptyBody =>
      'Status usulan yang sudah direview akan muncul di sini.';

  @override
  String get placeProposalsKindNew => 'Tempat baru';

  @override
  String get placeProposalsKindEdit => 'Suntingan';

  @override
  String placeProposalsRejectReason(String reason) {
    return 'Alasan: $reason';
  }

  @override
  String get culinaryFormTitleCuisine => 'Usul kuliner';

  @override
  String get culinaryFormTitlePlace => 'Usul usaha';

  @override
  String get culinaryFormTitleLink => 'Tandai penjual';

  @override
  String get culinaryFormPickBoth => 'Pilih kuliner dan tempatnya dulu ya.';

  @override
  String get culinaryFormNameTooShort => 'Nama minimal 3 huruf ya.';

  @override
  String get culinaryFormNameTooLong => 'Nama maksimal 120 huruf ya.';

  @override
  String get culinaryFormIngredientTooLong =>
      'Satu bahan maksimal 120 huruf. Pendekkan atau pecah dengan koma.';

  @override
  String get culinaryFormLinkIntro =>
      'Bantu hubungkan kuliner dengan tempat yang menjualnya. Wajib masuk dulu.';

  @override
  String get culinaryFormIntro =>
      'Isi yang kamu tahu saja. Nama wajib, sisanya boleh menyusul - admin bisa melengkapi.';

  @override
  String get culinaryFormFieldCuisine => 'Kuliner';

  @override
  String get culinaryFormSearchCuisine => 'Cari kuliner';

  @override
  String get culinaryFormFieldPlace => 'Usaha/penjual';

  @override
  String get culinaryFormSearchPlace => 'Cari usaha';

  @override
  String get culinaryFormNameCuisineLabel => 'Nama kuliner';

  @override
  String get culinaryFormNamePlaceLabel => 'Nama usaha';

  @override
  String get culinaryFormNamePlaceHint => 'Nama usaha atau penjual';

  @override
  String get culinaryFormIngredientsOptional => 'Bahan (opsional)';

  @override
  String get culinaryFormAddressOptional => 'Alamat (opsional)';

  @override
  String get culinaryFormAddressHint => 'Jalan, nomor, patokan';

  @override
  String get culinaryFormLocationHintOptional => 'Patokan lokasi (opsional)';

  @override
  String get culinaryFormLocationHintHint => 'Depan pasar, sebelah masjid';

  @override
  String culinaryFormPhotoAttribution(String license) {
    return 'Foto akan diatribusikan ke namamu dengan lisensi $license.';
  }

  @override
  String get culinaryFormSentBody =>
      'Admin akan meninjau dulu. Terima kasih sudah bantu lengkapi data kuliner Sambas.';

  @override
  String get placeFormTitleCreate => 'Usulkan wisata';

  @override
  String get placeFormPickType => 'Pilih kategori wisata';

  @override
  String get placeFormNameRequired => 'Nama wajib diisi.';

  @override
  String get placeFormEditPlaceMissing =>
      'Data tempat belum termuat. Tutup lalu buka usulan perubahan lagi.';

  @override
  String get placeFormNameInvalid => 'Nama perlu mengandung huruf atau angka.';

  @override
  String get placeFormPointOutside => 'Titik harus di dalam Kabupaten Sambas.';

  @override
  String get placeFormPhotoToast => 'Foto langsung tampil';

  @override
  String get placeFormPhotoBody =>
      'Nama kamu tercantum sebagai kredit. Foto ke tempat yang sudah terbit langsung tampil.';

  @override
  String get placeFormProposalThanks =>
      'Terima kasih sudah ikut berkontribusi!';

  @override
  String get placeFormProposalBody =>
      'Nama kamu akan dicantumkan sebagai kontributor setelah usulan ditinjau dan disetujui.';

  @override
  String placeFormStepOf(int step, int total, String label) {
    final intl.NumberFormat stepNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String stepString = stepNumberFormat.format(step);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'Langkah $stepString dari $totalString: $label';
  }

  @override
  String get placeFormNext => 'Lanjut';

  @override
  String get placeFormSending => 'Mengirim...';

  @override
  String get placeFormName => 'Nama';

  @override
  String get placeFormNameHint => 'Nama tempat';

  @override
  String get placeFormCategory => 'Kategori';

  @override
  String get placeFormPickCategory => 'Pilih kategori';

  @override
  String get placeFormDescription => 'Deskripsi';

  @override
  String get placeFormDescriptionHint => 'Opsional - ceritakan tempat ini';

  @override
  String get placeFormMapHint =>
      'Ketuk peta untuk memilih koordinat. Opsional.';

  @override
  String get placeFormContactHint => 'Nomor, email, atau catatan';

  @override
  String get placeFormHoursHint => 'Opsional';

  @override
  String get placeFormHoursOpen => 'Buka';

  @override
  String get placeFormHoursClose => 'Tutup';

  @override
  String get placeFormHoursPick => 'Pilih jam';

  @override
  String get placeFormHoursClear => 'Hapus jam buka';

  @override
  String placeFormHoursLegacy(String hours) {
    return 'Catatan lama: $hours. Pilih jam baru kalau mau menggantinya.';
  }

  @override
  String get placeFormLoginGate =>
      'Masuk dulu untuk mengusulkan tempat. Nama kamu tercantum sebagai kredit.';

  @override
  String get placeFormStepInfo => 'Informasi umum';

  @override
  String get placeFormStepLocation => 'Lokasi';

  @override
  String get placeFormStepContact => 'Kontak';

  @override
  String get placeFormStepPhoto => 'Foto';

  @override
  String get placeFormSubmitPhoto => 'Kirim foto';

  @override
  String get wilayahTapKecamatan => 'Ketuk area kecamatan';

  @override
  String get wilayahTapKecamatanHint =>
      'Ketuk salah satu area kecamatan untuk melihat desa di dalamnya.';

  @override
  String get wilayahClearSelection => 'Batalkan pilihan';

  @override
  String get wilayahToggleBordersHide => 'Sembunyikan batas kecamatan';

  @override
  String get wilayahToggleBordersShow => 'Tampilkan batas kecamatan';

  @override
  String get wilayahToggleWisataHide => 'Sembunyikan pin wisata';

  @override
  String get wilayahToggleWisataShow => 'Tampilkan pin wisata';

  @override
  String get wilayahToggleUsahaHide => 'Sembunyikan pin usaha';

  @override
  String get wilayahToggleUsahaShow => 'Tampilkan pin usaha';

  @override
  String get wilayahSearchVillageHint => 'Cari desa...';

  @override
  String wilayahDesaCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString desa';
  }

  @override
  String wilayahWisataCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString wisata';
  }

  @override
  String get wilayahUsahaInKecamatan => 'Usaha di kecamatan ini';

  @override
  String get wilayahAcaraInKecamatan => 'Acara di kecamatan ini';

  @override
  String get wilayahVillageListFailed =>
      'Daftar desa belum bisa dimuat. Coba lagi dalam beberapa saat.';

  @override
  String get wilayahReload => 'Muat ulang';

  @override
  String get wilayahNoWisata => 'Belum ada wisata di kecamatan ini.';

  @override
  String get wilayahNoUsaha => 'Belum ada usaha di kecamatan ini.';

  @override
  String get wilayahNoAcara => 'Belum ada acara di kecamatan ini.';

  @override
  String get wilayahLoadingUsaha => 'Memuat daftar usaha...';

  @override
  String get wilayahLoadingAcara => 'Memuat acara...';

  @override
  String get wilayahLoadingVillage => 'Memuat desa...';

  @override
  String get wilayahLoadingVillageList => 'Memuat daftar desa...';

  @override
  String get wilayahSearchVillageCta => 'Cari desa';

  @override
  String get wilayahSeeArea => 'Lihat area';

  @override
  String get wilayahKecamatanProfile => 'Profil Kecamatan';

  @override
  String get wilayahBackToKecamatan => 'Kembali ke kecamatan';

  @override
  String get wilayahDesaProfile => 'Profil Desa';

  @override
  String wilayahDesaInKecamatan(String name) {
    return 'Kec. $name';
  }

  @override
  String get wilayahScrollDown => 'Gulir ke bawah';

  @override
  String get exploreUploadImageFailed => 'Unggah foto gagal';

  @override
  String get exploreSubmitFailed => 'Gagal mengirim. Coba lagi ya.';

  @override
  String get placeSaveFailed => 'Gagal menyimpan. Coba lagi ya.';

  @override
  String get nominatimSearchFailed => 'Pencarian gagal. Coba lagi sebentar.';

  @override
  String get placeFormPhotoRequired => 'Pilih minimal satu foto.';

  @override
  String get contributeTitle => 'Usulkan';

  @override
  String get contributeCheckFieldsTitle =>
      'Periksa kembali isian yang ditandai merah';

  @override
  String get contributeSubmitting => 'Mengirim...';

  @override
  String get contributeSubmitCta => 'Kirim Usulan';

  @override
  String get contributeSentPending =>
      'Setiap kosakata yang diajukan akan melalui proses voting warga untuk ditinjau dan divalidasi bersama, demi menjaga kualitas data komunitas.';

  @override
  String get contributeSentGuest =>
      'Dikirim sebagai tamu. Katanya sudah tayang, menunggu pengecekan warga.';

  @override
  String get contributeBulkTitle => 'Usulkan banyak sekaligus';

  @override
  String get contributeBulkSubtitle =>
      'Isi beberapa kata dan terjemahan dalam satu layar';

  @override
  String get contributeHowToFill => 'Cara mengisi';

  @override
  String get contributeMultiClassHint =>
      'Kata bisa punya lebih dari satu kelas (mis. kata benda sekaligus kata kerja)? Aktifkan mode Lengkap, lalu Tambah makna.';

  @override
  String get contributeLemmaLabel => 'Kata / ungkapan Sambas *';

  @override
  String get contributeLemmaHint => 'Isi kata, peribahasa, atau ungkapan';

  @override
  String get contributePronunciationLabel => 'Pelafalan (opsional)';

  @override
  String get contributePronunciationHint =>
      'Opsional. Tempel teks IPA dari kamus atau generator. Disimpan tanpa garis miring.';

  @override
  String get contributePronunciationFieldHint => 'Contoh: sa.dap atau /sa.dap/';

  @override
  String get contributeTranslationLabel => 'Terjemahan Indonesia *';

  @override
  String get contributeTranslationHint => 'Satu kata/frasa setara di Indonesia';

  @override
  String get contributeKbbiHint =>
      'Tekan icon buku untuk mencari definisi di KBBI';

  @override
  String get contributeDefinitionLabel => 'Penjelasan arti';

  @override
  String get contributeDefinitionHint =>
      'Muncul setelah satu makna dipilih dari KBBI. Tetap jika terjemahan dikosongkan; hilang jika terjemahan diganti kata lain.';

  @override
  String get contributeKindLabel => 'Jenis';

  @override
  String get contributeKindHint =>
      'Opsional. Pilih Idiom/Peribahasa/Ungkapan bila usulan berupa frasa; kata tunggal tidak perlu dipilih.';

  @override
  String get contributeCategoryLabel => 'Kategori';

  @override
  String get contributeCategoryHint =>
      'Opsional. Tag topik lemma (hewan, budaya, buah-buahan). Satu kata boleh lebih dari satu.';

  @override
  String get contributeCategoryPick => 'Pilih kategori';

  @override
  String get contributeCategorySheetTitle => 'Pilih kategori';

  @override
  String get contributeCategorySheetSubtitle =>
      'Boleh lebih dari satu. Chip muncul di atas detail kata.';

  @override
  String get contributeCategorySheetDone => 'Simpan';

  @override
  String get contributeCategorySearchHint => 'Cari kategori';

  @override
  String get contributeCategoryEmpty => 'Tidak ada kategori yang cocok';

  @override
  String get contributeCategoryLoadFailed => 'Gagal memuat kategori';

  @override
  String get contributeRegisterLabel => 'Register';

  @override
  String get contributeRegisterHint =>
      'Opsional. Gaya atau pantangan berbahasa. Halus dan Kasar tidak bisa dipilih bersamaan.';

  @override
  String get contributeWarningLabel => 'Peringatan';

  @override
  String get contributeWarningHint => 'Opsional. Sensitivitas isi makna.';

  @override
  String get contributeDialectLabel => 'Dialek';

  @override
  String get contributeDialectLoadFailed => 'Gagal muat dialek';

  @override
  String get contributeDialectPick => 'Pilih dialek…';

  @override
  String get contributeMeaningLabel => 'Makna *';

  @override
  String get contributeMeaningGuide =>
      'Satu kata bisa punya beberapa arti.\n\nTiap blok: centang Penjelasan arti dan/atau Terjemahan, isi kelas kata.\n\nKelas kata mengikuti tiap makna - kata bisa jadi kata benda di makna pertama, kata kerja di makna kedua. Pakai Tambah makna.';

  @override
  String get contributeAddMeaning => 'Tambah makna';

  @override
  String contributeMaxMeanings(int max) {
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'Maksimal $maxString makna per usulan.';
  }

  @override
  String get contributeCompletenessLabel => 'Kelengkapan';

  @override
  String get contributeCompletenessHint =>
      'Opsional: variasi ejaan, sinonim, antonim. Dibuka di bottomsheet.';

  @override
  String get contributeCompletenessHintField =>
      'Tambah variasi, sinonim, antonim…';

  @override
  String get contributeImagesLabel => 'Gambar';

  @override
  String get contributeImagesHint =>
      'Opsional. Media Explorer tanpa login; kamera/galeri perlu masuk. Maks 3.';

  @override
  String get contributeRegisterConflict =>
      'Halus dan Kasar tidak bisa dipilih bersamaan';

  @override
  String contributeKbbiFilled(String parts) {
    return '$parts diisi dari KBBI - silakan review';
  }

  @override
  String get contributeTranslationMissingTitle =>
      'Isi terjemahan bahasa Indonesia';

  @override
  String contributeMeaningIncomplete(int index) {
    final intl.NumberFormat indexNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String indexString = indexNumberFormat.format(index);

    return 'Makna $indexString: centang dulu Penjelasan arti dan/atau Terjemahan';
  }

  @override
  String get contributeWaitUpload => 'Tunggu upload gambar selesai';

  @override
  String get contributeRemoveFailedImage =>
      'Hapus gambar yang gagal diunggah dulu';

  @override
  String get contributeHistoryRecorded => 'Tercatat di riwayat';

  @override
  String get contributeSeeHistory => 'Lihat riwayat';

  @override
  String get contributeSentTitle => 'Usulan terkirim';

  @override
  String contributeSentPublishedBody(String lemma) {
    return '\"$lemma\" sudah tayang dengan label Menunggu pengecekan. Tim kami cek kemudian.';
  }

  @override
  String get contributeSentPublishedNoLemma =>
      'Kata sudah tayang dengan label Menunggu pengecekan. Tim kami cek kemudian.';

  @override
  String get contributeAddAnother => 'Tambah lagi';

  @override
  String get contributeSeeProposals => 'Lihat usulan';

  @override
  String get contributeGoHome => 'Ke beranda';

  @override
  String get contributeChecking => 'Memeriksa ketersediaan kata...';

  @override
  String get contributeDuplicateExists =>
      'Kata ini sudah ada di kamus. Kamu tetap boleh kirim usulan untuk menambah makna baru.';

  @override
  String get contributeLemmaAvailable =>
      'Kata belum terdaftar di kamus. Silakan lanjut kirim usulan.';

  @override
  String contributeMeaningN(int index) {
    final intl.NumberFormat indexNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String indexString = indexNumberFormat.format(index);

    return 'Makna $indexString';
  }

  @override
  String get contributeRemove => 'Hapus';

  @override
  String get contributeWhatYouKnow => 'Apa yang kamu ketahui? *';

  @override
  String get contributeWhatYouKnowGuide =>
      'Centang yang kamu tahu (boleh keduanya).\n\n• Penjelasan arti - uraian makna berbahasa Indonesia.\n• Terjemahan - satu kata/frasa setara.\n\nForm di bawah muncul sesuai centangan.';

  @override
  String get contributeTranslationSbsLabel => 'Terjemahan Sambas *';

  @override
  String get contributeTranslationSbsHint =>
      'Satu kata/frasa Sambas yang setara - bukan uraian panjang.';

  @override
  String get contributeTranslationIdnGuide =>
      'Satu kata/frasa Indonesia yang setara dengan kata Sambas.\n\nContoh: “makan”. Beda dari penjelasan arti (“aktivitas memasukkan makanan ke mulut”).';

  @override
  String get contributeTranslationSbsHintField =>
      'Terjemahan dalam bahasa Sambas';

  @override
  String get contributeWordClassLoadFailed => 'Gagal muat kelas kata';

  @override
  String get contributeWordClassLabel => 'Kelas kata *';

  @override
  String get contributeWordClassHint =>
      'Nomina, verba, adjektiva, dsb. Bisa dibantu isi lewat ikon buku di kolom terjemahan.';

  @override
  String get contributeWordClassPick => 'Pilih kelas kata…';

  @override
  String get contributeDefinitionFieldLabel => 'Penjelasan arti *';

  @override
  String get contributeDefinitionGuide =>
      'Uraian makna berbahasa Indonesia - bukan terjemahan satu kata.\n\nContoh: “aktivitas memasukkan makanan ke mulut”.';

  @override
  String get contributeDefinitionHintField => 'Jelaskan arti kata ini';

  @override
  String get contributeDialectLoading => 'Memuat dialek';

  @override
  String get contributeRetry => 'Ulangi';

  @override
  String get contributeModeSimple => 'Sederhana';

  @override
  String get contributeModeComplete => 'Lengkap';

  @override
  String get contributeBulkSentTitle => 'Usulan terkirim';

  @override
  String get contributeBulkPartialTitle => 'Sebagian terkirim';

  @override
  String get contributeBulkSentOne => '1 kata berhasil dikirim.';

  @override
  String contributeBulkSentMany(int sent) {
    final intl.NumberFormat sentNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String sentString = sentNumberFormat.format(sent);

    return '$sentString kata berhasil dikirim.';
  }

  @override
  String contributeBulkPartialBody(int sent, int failed) {
    final intl.NumberFormat sentNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String sentString = sentNumberFormat.format(sent);
    final intl.NumberFormat failedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String failedString = failedNumberFormat.format(failed);

    return '$sentString terkirim, $failedString gagal. Perbaiki baris yang gagal lalu kirim ulang.';
  }

  @override
  String get contributeBulkFix => 'Perbaiki';

  @override
  String contributeBulkProgress(int done, int total) {
    final intl.NumberFormat doneNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String doneString = doneNumberFormat.format(done);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'Mengirim $doneString/$totalString...';
  }

  @override
  String get contributeBulkResendPending => 'Kirim ulang yang belum terkirim';

  @override
  String get contributeBulkSendAll => 'Kirim semua';

  @override
  String get contributeBulkHeader => 'Usulkan banyak';

  @override
  String get contributeBulkSentPending =>
      'Setiap kosakata yang diajukan akan melalui proses voting warga untuk ditinjau dan divalidasi bersama, demi menjaga kualitas data komunitas.';

  @override
  String get contributeBulkSentGuest =>
      'Dikirim sebagai tamu. Kata sudah tayang, menunggu pengecekan warga.';

  @override
  String contributeBulkMaxRowsHint(int max) {
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'Maksimal $maxString kata. Isi kata Sambas dan terjemahan Indonesia.';
  }

  @override
  String get contributeBulkAddRow => 'Tambah baris';

  @override
  String contributeBulkMaxRows(int max) {
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'Maksimal $maxString baris per sesi.';
  }

  @override
  String get contributeBulkColumnSambas => 'Sambas';

  @override
  String get contributeBulkColumnIndonesia => 'Indonesia';

  @override
  String contributeBulkLemmaField(int n) {
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return 'Kata Sambas baris $nString';
  }

  @override
  String contributeBulkLemmaExists(int n) {
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return 'Kata Sambas baris $nString, sudah ada di kamus';
  }

  @override
  String contributeBulkTranslationField(int n) {
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return 'Terjemahan Indonesia baris $nString';
  }

  @override
  String get contributeBulkRowSent => 'Terkirim';

  @override
  String contributeBulkRemoveRow(int index) {
    final intl.NumberFormat indexNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String indexString = indexNumberFormat.format(index);

    return 'Hapus baris $indexString';
  }

  @override
  String contributeRelationsSummaryVariants(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString variasi';
  }

  @override
  String contributeRelationsSummarySynonyms(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString sinonim';
  }

  @override
  String contributeRelationsSummaryAntonyms(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString antonim';
  }

  @override
  String get contributeRelationsSummaryNotes => 'catatan';

  @override
  String get contributeRelationsEmptySummary => 'Belum ada';

  @override
  String contributeRelationsMaxItems(int max, String label) {
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'Maksimal $maxString $label';
  }

  @override
  String contributeRelationsDuplicateLemma(String item) {
    return '\"$item\" sama dengan kata yang diusulkan';
  }

  @override
  String contributeRelationsDuplicateItem(String item) {
    return '\"$item\" tertulis lebih dari sekali';
  }

  @override
  String get contributeRelationsLabelVariants => 'variasi';

  @override
  String get contributeRelationsLabelSynonyms => 'sinonim';

  @override
  String get contributeRelationsLabelAntonyms => 'antonim';

  @override
  String get contributeRelationsRelatedMax =>
      'Sinonim + antonim maksimal 5 total';

  @override
  String contributeRelationsSynAntonymConflict(String item) {
    return '\"$item\" tidak boleh sinonim dan antonim sekaligus';
  }

  @override
  String get contributeRelationsSheetTitle => 'Kelengkapan opsional';

  @override
  String get contributeRelationsSheetIntro =>
      'Beberapa item: pisahkan dengan koma. Contoh: ketex, kettek, kete\'';

  @override
  String get contributeRelationsVariantsLabel => 'Variasi penulisan';

  @override
  String get contributeRelationsVariantsHint =>
      'ketex, kettek, kete\' - dipisah koma';

  @override
  String get contributeRelationsSynonymsLabel => 'Sinonim';

  @override
  String get contributeRelationsAntonymsLabel => 'Antonim';

  @override
  String get contributeRelationsListHint => 'kata1, kata2 - dipisah koma';

  @override
  String get contributeRelationsNotesLabel => 'Catatan';

  @override
  String get contributeRelationsNotesHint =>
      'Contoh pemakaian, etimologi, dll.';

  @override
  String get contributeRelationsSave => 'Simpan';

  @override
  String get contributeImagesGuestHint =>
      'Masuk untuk lampirkan gambar (opsional).';

  @override
  String get contributeImagesStockHint =>
      'Pilih foto stock lewat Media Explorer (opsional).';

  @override
  String contributeImagesAltText(String name, String provider) {
    return 'Foto: $name / $provider';
  }

  @override
  String get contributeDialectSheetTitle => 'Pilih dialek';

  @override
  String get contributeDialectSheetAuto => 'Default otomatis · bisa diganti';

  @override
  String get contributeDialectSheetEmpty => 'Tidak ada dialek';

  @override
  String get contributeDuplicateSheetTitle => 'Kata ini sudah ditemukan';

  @override
  String contributeDuplicateSheetBody(String lemma) {
    return 'Pilih dukunganmu agar tercatat di riwayat perubahan $lemma.';
  }

  @override
  String get contributeDuplicateSheetGuestBody =>
      'Masuk dulu untuk mendukung atau menolak makna yang sudah ada.';

  @override
  String get contributeDuplicateSheetLoginCta => 'Masuk untuk mendukung';

  @override
  String get contributeDuplicateSheetSupport => 'Dukung makna ini';

  @override
  String get contributeDuplicateSheetOppose => 'Tidak mendukung';

  @override
  String get contributeKbbiSheetTitle => 'Ambil definisi dari KBBI';

  @override
  String get contributeKbbiSheetIntro =>
      'Ketik kata Indonesia - hasil muncul otomatis. Pilih satu untuk mengisi form.';

  @override
  String get contributeKbbiSheetSearchHint => 'mis. makan, rumah';

  @override
  String contributeKbbiSheetCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString definisi - gulir untuk melihat semua';
  }

  @override
  String get contributeKbbiSheetPrompt => 'Ketik kata untuk mencari di KBBI';

  @override
  String get contributeKbbiSheetEmpty => 'Tidak ditemukan di KBBI';

  @override
  String contributeKbbiSheetSense(int homonym, int sense) {
    final intl.NumberFormat homonymNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String homonymString = homonymNumberFormat.format(homonym);
    final intl.NumberFormat senseNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String senseString = senseNumberFormat.format(sense);

    return 'makna $homonymString.$senseString';
  }

  @override
  String get contributeKbbiSheetLoadFailed => 'Gagal mengambil definisi KBBI';

  @override
  String get contributeKbbiSheetSessionExpired =>
      'Sesi berakhir - masuk lagi untuk memakai KBBI';

  @override
  String get contributeKnowledgeToggleTranslation => 'Terjemahan';

  @override
  String get contributeKnowledgeToggleDefinition => 'Penjelasan arti';

  @override
  String get contributeKnowledgeHintBothMissing =>
      'Centang Penjelasan arti dan/atau Terjemahan. Form makna muncul setelah itu.';

  @override
  String get contributeKnowledgeHintBoth =>
      'Isi terjemahan dan penjelasan arti.';

  @override
  String get contributeKnowledgeHintDefinition =>
      'Isi uraian makna. Terjemahan bisa dilengkapi nanti.';

  @override
  String get contributeKnowledgeHintTranslation =>
      'Isi terjemahan saja. Penjelasan arti bisa dilengkapi nanti.';

  @override
  String get contributeWordClassSheetTitle => 'Pilih kelas kata';

  @override
  String contributeWordClassSheetCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString pilihan - ketuk untuk memilih';
  }

  @override
  String get contributeWordClassSheetEmpty => 'Tidak ada kelas kata';

  @override
  String get contributeWordClassFallbackWork => 'kata kerja';

  @override
  String get contributeWordClassFallbackAdj => 'kata sifat';

  @override
  String get contributeWordClassFallbackNoun => 'kata benda';

  @override
  String get meaningSourceFromKbbi => 'Dari KBBI';

  @override
  String get meaningSourceFromKbbiEdited => 'Dari KBBI (diubah)';

  @override
  String get meaningSourceManual => 'Ketik manual';

  @override
  String get contributeSubmitFailed => 'Gagal mengirim usulan kata';

  @override
  String get contributeSubmitNoWordId =>
      'Server tidak mengembalikan word_id, coba lagi nanti';

  @override
  String get contributeConfirmFailed => 'Gagal mencatat dukungan';

  @override
  String get contributeConfirmThanks =>
      'Terima kasih. Kamu tercatat di riwayat perubahan.';

  @override
  String get contributeServerOutdated =>
      'Server lama merespons. Coba lagi dalam beberapa saat.';

  @override
  String get contributeConnectionFailed =>
      'Gagal terhubung ke server. Coba lagi dalam beberapa saat.';

  @override
  String get contributeRateLimited =>
      'Terlalu banyak usulan dikirim. Coba lagi dalam beberapa saat.';

  @override
  String get contributeValidationFailed =>
      'Periksa kembali isianmu (beberapa kolom perlu diperbaiki).';

  @override
  String get contributeServerTrouble =>
      'Server sedang gangguan. Coba lagi dalam beberapa saat.';

  @override
  String get contributeGenericFailed =>
      'Terjadi kesalahan saat mengirim usulan, coba lagi';

  @override
  String get contributeUploadTokenFailed => 'Gagal mendapat token upload';

  @override
  String get contributeStorageUnavailable =>
      'Penyimpanan gambar belum tersedia';

  @override
  String get contributeImageUploadFailed =>
      'Gagal mengunggah gambar, coba lagi';

  @override
  String get contributeImageKitEmpty => 'Respons ImageKit kosong';

  @override
  String get contributeImageKitIncomplete => 'Respons ImageKit tidak lengkap';

  @override
  String get discussionLoginFirst => 'Masuk dulu ya sebelum mulai diskusi';

  @override
  String get discussionClipboardEmpty => 'Clipboard kosong';

  @override
  String get discussionRecordSheetTitle => 'Rekam untuk diskusi';

  @override
  String get discussionRecordSheetSubtitle =>
      'Maksimal 60 detik. Rekaman dilampirkan setelah deskripsi dikirim.';

  @override
  String get discussionRecordSheetUse => 'Pakai rekaman';

  @override
  String get discussionWaitUpload => 'Tunggu upload gambar selesai';

  @override
  String get discussionBodyRequired =>
      'Tulis dulu pertanyaan atau cerita kamu ya';

  @override
  String get discussionLinkHttpsRequired =>
      'Tautan tidak valid. Coba domain seperti kompas.com';

  @override
  String get discussionAllImagesFailed => 'Semua gambar gagal';

  @override
  String get discussionAllImagesFailedBody =>
      'Teks tetap bisa dikirim tanpa lampiran. Lanjutkan?';

  @override
  String get discussionSendWithoutImages => 'Kirim tanpa gambar';

  @override
  String get discussionSentAudioFailed =>
      'Diskusi terkirim; rekaman gagal dilampirkan';

  @override
  String get discussionSentPending =>
      'Permintaan terkirim, menunggu pengecekan';

  @override
  String get discussionSentPublished => 'Diskusi tayang';

  @override
  String get discussionStorageUnavailable =>
      'Penyimpanan gambar belum tersedia';

  @override
  String get discussionGenericError => 'Terjadi kesalahan, coba lagi';

  @override
  String get discussionCreateTitle => 'Mulai diskusi';

  @override
  String get discussionCreateLoginCta => 'Masuk';

  @override
  String get discussionCreateBodyLabel => 'Deskripsi';

  @override
  String get discussionCreateBodyHint =>
      'Tulis pertanyaan atau cerita kamu di sini. Semakin jelas konteksnya, semakin mudah warga membantu.';

  @override
  String get discussionCreatePaste => 'Tempel';

  @override
  String discussionCreateCharCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString/1.000';
  }

  @override
  String get discussionCreateShareLink => 'Sertakan link dari sosial media';

  @override
  String get discussionCreateLinkLabel => 'Tautan';

  @override
  String get discussionCreateLinkHint =>
      'Tempel link Instagram, TikTok, YouTube, dll. Harus diawali https://';

  @override
  String get discussionCreateAudioLabel => 'Rekam suara (opsional)';

  @override
  String discussionCreateAudioReady(int sec) {
    final intl.NumberFormat secNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String secString = secNumberFormat.format(sec);

    return 'Rekaman siap · ${secString}s';
  }

  @override
  String get discussionCreateRerecord => 'Ulangi';

  @override
  String get discussionCreateRecordCta => 'Rekam suara';

  @override
  String get discussionCreatePhotoLabel => 'Foto (opsional, maks 4)';

  @override
  String get discussionCreatePhotoLoginHint => 'Masuk untuk lampirkan foto.';

  @override
  String get discussionImageUploadFailed => 'Satu gambar gagal diunggah';

  @override
  String get discussionSending => 'Mengirim...';

  @override
  String get discussionSendCta => 'Kirim';

  @override
  String discussionRetryAfter(String message, String retry) {
    return '$message Coba lagi dalam $retry detik.';
  }

  @override
  String get discussionServerOutdated =>
      'Server lama merespons. Coba lagi dalam beberapa saat.';

  @override
  String get discussionConnectionFailed =>
      'Gagal terhubung ke server. Coba lagi dalam beberapa saat.';

  @override
  String get discussionUploadCredsIncomplete =>
      'Kredensial upload tidak lengkap';

  @override
  String get discussionResponseIncomplete => 'Response diskusi tidak lengkap';

  @override
  String get discussionAudioSendFailed => 'Gagal mengirim rekaman suara';

  @override
  String get discussionFeedLoadFailed => 'Gagal memuat diskusi';

  @override
  String get discussionHistoryLoadFailed => 'Gagal memuat riwayat diskusi';

  @override
  String get discussionDetailIncomplete => 'Detail diskusi tidak lengkap';

  @override
  String get discussionDetailLoadFailed => 'Gagal memuat detail diskusi';

  @override
  String get discussionReplyIncomplete => 'Balasan tidak lengkap';

  @override
  String get discussionReplySendFailed => 'Gagal mengirim balasan';

  @override
  String get discussionReplyAudioIncomplete => 'Balasan suara tidak lengkap';

  @override
  String get discussionReplyDeleteFailed => 'Gagal menghapus balasan';

  @override
  String get discussionQueueLoadFailed => 'Gagal memuat antrean diskusi';

  @override
  String get discussionApproveResponseIncomplete =>
      'Respons approve tidak lengkap';

  @override
  String get discussionApproveFailed => 'Gagal menyetujui diskusi';

  @override
  String get discussionRejectResponseIncomplete =>
      'Respons reject tidak lengkap';

  @override
  String get discussionRejectFailed => 'Gagal menolak diskusi';

  @override
  String get discussionLoginToReply => 'Masuk dulu untuk membalas';

  @override
  String get discussionLoginToVote => 'Masuk dulu untuk memberi vote';

  @override
  String get discussionReplySent => 'Balasan terkirim';

  @override
  String get discussionReplyDeleteTitle => 'Hapus balasan?';

  @override
  String get discussionReplyDeleteBody => 'Balasan akan dihapus dari thread.';

  @override
  String get discussionReplyDeleted => 'Balasan dihapus';

  @override
  String get discussionHelpDetailTitle => 'Detail Bantuan';

  @override
  String get discussionRetry => 'Coba lagi';

  @override
  String get discussionAlsoCurious => 'Saya juga ingin tahu';

  @override
  String get discussionRepliesLabel => 'Balasan';

  @override
  String discussionRepliesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Balasan · $countString';
  }

  @override
  String get discussionRepliesPendingLocked =>
      'Balasan dibuka setelah permintaan ditayangkan.';

  @override
  String get discussionRepliesUnavailable =>
      'Thread balasan tidak tersedia untuk status ini.';

  @override
  String get discussionRepliesEmpty =>
      'Belum ada balasan. Jadilah yang pertama membantu.';

  @override
  String get discussionRepliesRemovedModerator => 'Balasan dihapus moderator';

  @override
  String get discussionRepliesRemovedAuthor => 'Balasan dihapus penulis';

  @override
  String get discussionPinned => 'Disematkan';

  @override
  String get discussionHelpfulQuestion => 'Jawaban membantu?';

  @override
  String get discussionReplyLoginCta => 'Masuk untuk membalas';

  @override
  String get discussionReplyHint => 'Tulis balasan… Tap kata untuk taut lemma.';

  @override
  String get discussionPhotoTapHintMany =>
      'Ketuk foto untuk melihat ukuran penuh · geser untuk foto lain';

  @override
  String get discussionPhotoTapHintOne =>
      'Ketuk foto untuk melihat ukuran penuh';

  @override
  String get discussionFeedTitle => 'Ruang Diskusi';

  @override
  String get discussionFeedRetry => 'Coba lagi';

  @override
  String get discussionFeedEmpty => 'Belum ada diskusi yang tayang';

  @override
  String get discussionFeedEmptyBody =>
      'Kirim foto atau teks yang sulit diterjemahkan supaya warga bisa membantu.';

  @override
  String get discussionFeedNewThread => 'Mulai thread baru…';

  @override
  String discussionFeedPhotos(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString foto';
  }

  @override
  String get discussionFeedAudio => 'Rekaman suara';

  @override
  String get discussionFeedSortNewest => 'Terbaru';

  @override
  String get discussionFeedSortPopular => 'Populer';

  @override
  String get discussionFeedSortByUpvote => 'Menurut upvote';

  @override
  String get discussionFeedSortByTime => 'Menurut waktu';

  @override
  String get discussionFeedSortCreated => 'Dibuat';

  @override
  String get discussionFeedSortActivity => 'Dibalas';

  @override
  String get discussionFeedSortVotes => 'Vote';

  @override
  String get discussionFeedSortReplies => 'Balasan';

  @override
  String get discussionFeedSortAsc => 'Urutan naik';

  @override
  String get discussionFeedSortDesc => 'Urutan turun';

  @override
  String get discussionFeedSortAscShort => 'Naik';

  @override
  String get discussionFeedSortDescShort => 'Turun';

  @override
  String get discussionStatusAll => 'Semua';

  @override
  String get discussionStatusPending => 'Menunggu';

  @override
  String get discussionStatusPublished => 'Tayang';

  @override
  String get discussionStatusRejected => 'Ditolak';

  @override
  String get discussionStatusTakenDown => 'Diturunkan';

  @override
  String get discussionMyTitle => 'Bantuan Saya';

  @override
  String get discussionMyLoginFirst =>
      'Masuk dulu untuk melihat riwayat diskusi kamu';

  @override
  String get discussionMyHistoryLoadFailed => 'Gagal memuat riwayat';

  @override
  String get discussionMyEmpty => 'Belum ada diskusi';

  @override
  String get discussionMyEmptyBody =>
      'Kirim teks atau foto yang sulit diterjemahkan.';

  @override
  String get discussionMyStartCta => 'Mulai diskusi';

  @override
  String get discussionMyNoText => 'Tanpa teks';

  @override
  String get discussionReplyRecordTitle => 'Rekam balasan suara';

  @override
  String get discussionReplyRecordSubtitle =>
      'Maksimal 60 detik. Caption teks bisa ditambahkan di kolom balasan sebelum merekam.';

  @override
  String get discussionReplyRecordSubmit => 'Kirim rekaman';

  @override
  String get discussionImageCensored =>
      'Gambar disensor. Ketuk untuk menampilkan.';

  @override
  String get discussionImageViolenceTap => 'Kekerasan · ketuk untuk lihat';

  @override
  String get discussionImageViolence => 'Konten kekerasan';

  @override
  String get discussionNotReady => 'Belum siap';

  @override
  String get discussionQuestionPending => 'Pertanyaan belum tayang';

  @override
  String get discussionReplyMinLength => 'Balasan minimal 1 karakter';

  @override
  String get eventPickDate => 'Pilih tanggal';

  @override
  String get eventPickTime => 'Pilih jam';

  @override
  String get eventFormIncomplete => 'Lengkapi dulu ya';

  @override
  String get eventFormNameRequired => 'Nama acara wajib diisi.';

  @override
  String get eventFormDescRequired => 'Ceritakan singkat acaranya.';

  @override
  String get eventFormCategoryRequired => 'Pilih kategori acara dulu.';

  @override
  String get eventFormStartRequired => 'Tentukan tanggal mulai.';

  @override
  String get eventFormEndRequired => 'Tentukan waktu selesai.';

  @override
  String get eventFormEndBeforeStart =>
      'Waktu selesai tidak boleh sebelum waktu mulai.';

  @override
  String get eventFormLocationRequired => 'Tuliskan lokasi acaranya.';

  @override
  String get eventFormLinkHttpsRequired =>
      'Link sumber tidak valid. Coba domain seperti kompas.com';

  @override
  String get eventFormWaitUpload => 'Tunggu upload poster selesai.';

  @override
  String get eventFormRemoveFailedPoster =>
      'Hapus poster yang gagal diunggah dulu.';

  @override
  String get eventContributeTitle => 'Usulkan acara';

  @override
  String get eventSubmitting => 'Mengirim...';

  @override
  String get eventSubmitCta => 'Kirim usulan';

  @override
  String get eventFormIntro =>
      'Isi nama, kategori, dan tanggal mulai. Yang lain boleh dikosongkan. Usulan ditinjau dulu sebelum tayang.';

  @override
  String get eventFormNameLabel => 'Nama acara';

  @override
  String get eventFormDescLabel => 'Deskripsi';

  @override
  String get eventFormDescHint => 'Opsional - ceritakan singkat acaranya';

  @override
  String get eventFormScheduleLabel => 'Jadwal';

  @override
  String get eventFormStartDateLabel => 'Tanggal mulai';

  @override
  String get eventFormStartTimeLabel => 'Jam mulai (opsional)';

  @override
  String get eventFormEndDateLabel => 'Tanggal selesai (opsional)';

  @override
  String get eventFormEndTimeLabel => 'Jam selesai (opsional)';

  @override
  String eventScheduleRange(String start, String end) {
    return '$start - $end';
  }

  @override
  String eventFormSchedulePreview(String schedule) {
    return 'Pratinjau: $schedule';
  }

  @override
  String get eventFormEndTimePlaceholderThroughEndDate =>
      'Opsional - sampai tanggal selesai';

  @override
  String get eventFormLocationLabel => 'Lokasi';

  @override
  String get eventFormLocationHint => 'Opsional - nama tempat atau alamat';

  @override
  String get eventFormMapHint =>
      'Ketuk peta untuk memilih koordinat. Opsional.';

  @override
  String eventFormCoords(String lat, String lng) {
    return '$lat, $lng';
  }

  @override
  String get eventFormClearCoords => 'Hapus koordinat';

  @override
  String get eventFormPosterLabel => 'Poster acara';

  @override
  String get eventFormPosterHint =>
      'Bisa lebih dari satu foto. Gambar pertama jadi sampul.';

  @override
  String get eventFormOrganizerLabel => 'Penyelenggara';

  @override
  String get eventFormSourceLabel => 'Sumber resmi';

  @override
  String get eventFormSourceHint =>
      'Kalau acaranya ada di Facebook, Instagram, atau website, tempel link-nya di sini.';

  @override
  String get eventFormSourceLinkLabel => 'Link sumber';

  @override
  String get eventFormSourceLinkHint =>
      'kompas.com atau https://... (opsional)';

  @override
  String get eventFormCreditLabel => 'Kredit penerbit';

  @override
  String get eventFormCreditHint => 'Opsional, mis. nama panitia';

  @override
  String get eventProposalTitle => 'Usulan acara';

  @override
  String get eventProposalSent => 'Usulan kamu sudah terkirim';

  @override
  String get eventProposalSentBody =>
      'Tim kami akan meninjaunya dulu. Kalau lolos, acaranya tayang di daftar acara.';

  @override
  String get eventProposalBack => 'Kembali';

  @override
  String get eventCategoryLabel => 'Kategori';

  @override
  String get eventCategoryPickerTitle => 'Pilih kategori acara';

  @override
  String get eventCategoryPickerHint => 'Pilih kategori';

  @override
  String get eventSourcePlatformLabel => 'Platform sumber';

  @override
  String get eventSourcePlatformPicker => 'Pilih platform (opsional)';

  @override
  String get eventSourcePlatformNone => 'Tidak ada';

  @override
  String get eventSourcePlatformNoneDesc => 'Acara tanpa tautan asal';

  @override
  String get eventProposalsTitle => 'Usulan acara';

  @override
  String get eventProposalsLoadFailed =>
      'Gagal memuat usulan. Periksa koneksi lalu coba lagi.';

  @override
  String get eventProposalCancelTitle => 'Batalkan usulan?';

  @override
  String get eventProposalCancelBody =>
      'Usulan yang dibatalkan tidak dikirim ke peninjau.';

  @override
  String get eventProposalCancelCta => 'Batalkan';

  @override
  String get eventProposalStatusApproved => 'Disetujui';

  @override
  String get eventProposalStatusRejected => 'Ditolak';

  @override
  String get eventProposalStatusRevision => 'Perlu revisi';

  @override
  String get eventProposalStatusPending => 'Menunggu';

  @override
  String get eventProposalsLoginGate => 'Masuk dulu untuk melihat usulan kamu';

  @override
  String get eventProposalsEmpty => 'Belum ada usulan';

  @override
  String get eventProposalsEmptyHint =>
      'Status usulan yang sudah direview akan muncul di sini.';

  @override
  String get eventProposalsLoadFailedShort => 'Gagal memuat usulan';

  @override
  String eventDaySheetTitle(String date) {
    return 'Acara $date';
  }

  @override
  String get eventDaySheetEmpty => 'Belum ada acara di tanggal ini';

  @override
  String get eventCalendarDayHasEventsSemantics => 'Ada acara';

  @override
  String get eventCalendarShow => 'Tampilkan kalender acara';

  @override
  String get eventCalendarHide => 'Sembunyikan kalender';

  @override
  String get eventListTitle => 'Acara';

  @override
  String get eventListSubtitle => 'Festival, pameran, dan kegiatan di Sambas';

  @override
  String get eventHeroSemantics =>
      'Ilustrasi keluarga menonton festival budaya di tepi sungai';

  @override
  String get eventListSearch => 'Cari acara';

  @override
  String get eventListRetry => 'Coba lagi';

  @override
  String get eventListFilterAll => 'Semua';

  @override
  String get eventListEmptyFiltered => 'Belum ada acara yang cocok';

  @override
  String get eventListEmpty => 'Belum ada acara';

  @override
  String get eventListEmptySearchHint => 'Coba kata lain ya.';

  @override
  String get eventListEmptyHint =>
      'Kalau ada acara di sekitarmu, bisa kamu usulkan sendiri.';

  @override
  String get eventListProposeCta => 'Usulkan acara';

  @override
  String get eventListLoadFailed => 'Gagal memuat acara';

  @override
  String get eventListLoadFailedBody =>
      'Periksa koneksi internetmu lalu coba lagi ya.';

  @override
  String get eventStatusUpcoming => 'Akan datang';

  @override
  String get eventStatusOngoing => 'Sedang berlangsung';

  @override
  String get eventStatusEnded => 'Sudah selesai';

  @override
  String get eventStatusCancelled => 'Dibatalkan';

  @override
  String get eventPlatformFacebook => 'Facebook';

  @override
  String get eventPlatformInstagram => 'Instagram';

  @override
  String get eventPlatformWebsite => 'Website';

  @override
  String get eventPlatformTiktok => 'TikTok';

  @override
  String get eventPlatformYoutube => 'YouTube';

  @override
  String get eventPlatformWhatsapp => 'WhatsApp';

  @override
  String get eventPlatformOther => 'Lainnya';

  @override
  String get eventDetailTitle => 'Acara';

  @override
  String get eventDetailRelatedPlaces => 'Wisata terkait';

  @override
  String get eventDetailOfficialSource => 'Sumber resmi';

  @override
  String eventDetailPosterCounter(int current, int total) {
    final intl.NumberFormat currentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String currentString = currentNumberFormat.format(current);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$currentString/$totalString';
  }

  @override
  String eventDetailVillage(String name) {
    return 'Desa $name';
  }

  @override
  String eventDetailOrganizer(String name) {
    return 'Diselenggarakan oleh $name';
  }

  @override
  String get eventDetailNotFound => 'Acara ini tidak ditemukan';

  @override
  String get eventDetailSeeList => 'Lihat daftar acara';

  @override
  String get eventDetailLoadFailed => 'Gagal memuat acara';

  @override
  String get eventChipUpcoming => 'Akan datang';

  @override
  String get eventChipOngoing => 'Berlangsung';

  @override
  String get eventChipEnded => 'Selesai';

  @override
  String get eventChipCancelled => 'Dibatalkan';

  @override
  String eventDateRange(String start, String end) {
    return '$start - $end';
  }

  @override
  String get eventPosterUploadFailed => 'Unggah poster gagal';

  @override
  String get eventSaveFailed => 'Gagal menyimpan. Coba lagi.';

  @override
  String get eventFormOrganizerHint => 'Opsional';

  @override
  String get analyticsTitle => 'Analitik';

  @override
  String get analyticsForbiddenTitle => 'Akses terbatas';

  @override
  String get analyticsForbiddenBody =>
      'Hanya admin dan root yang boleh membuka analitik.';

  @override
  String get analyticsStatsLoadFailed => 'Statistik gagal dimuat';

  @override
  String get analyticsStatsLoadFailedHint =>
      'Gagal terhubung ke server. Coba lagi dalam beberapa saat.';

  @override
  String get analyticsSeriesContributions => 'Kontribusi';

  @override
  String get analyticsSeriesVotes => 'Vote';

  @override
  String get analyticsSeriesComments => 'Komentar';

  @override
  String get analyticsSeriesUsers => 'User baru';

  @override
  String get analyticsSeriesUsersShort => 'User';

  @override
  String get analyticsSeriesSearches => 'Cari';

  @override
  String get analyticsKpiWords => 'Kata';

  @override
  String get analyticsKpiWordsFallback => 'Total entri kamus';

  @override
  String analyticsKpiVerified(String count) {
    return 'Verif $count';
  }

  @override
  String analyticsKpiPublished(String count) {
    return 'Tayang $count';
  }

  @override
  String analyticsKpiPendingReview(String count) {
    return '$count menunggu review';
  }

  @override
  String get analyticsKpiUsers => 'Pengguna';

  @override
  String analyticsKpiOnline(String count) {
    return 'Online 15 mnt $count';
  }

  @override
  String get analyticsKpiAuditTitle => 'Mutasi 7 hari';

  @override
  String get analyticsKpiAuditSubtitle => 'Entri audit log';

  @override
  String get analyticsVoteUp => 'Vote naik';

  @override
  String get analyticsVoteDown => 'Vote turun';

  @override
  String get analyticsDiscussionEmptyBody => '(diskusi tanpa teks)';

  @override
  String analyticsSearchMissTerm(String term) {
    return 'mencari $term tapi tidak terdapat. Bantu isi.';
  }

  @override
  String get analyticsAttentionTitle => 'Perlu tindakan';

  @override
  String get analyticsNoQueue => 'Tidak ada antrean.';

  @override
  String get analyticsTodayHeading => 'Hari ini';

  @override
  String get analyticsAttentionReview => 'Review kata';

  @override
  String get analyticsAttentionReports => 'Laporan';

  @override
  String get analyticsAttentionVerifier => 'Verifikator';

  @override
  String get analyticsEngagementTitle => 'Pemakaian aplikasi';

  @override
  String get analyticsEngagementNotConfigured =>
      'GA4 mobile belum terhubung di server.';

  @override
  String get analyticsEngagementEmpty =>
      'Belum ada data pemakaian di rentang ini.';

  @override
  String get analyticsEngagementLoadFailed =>
      'Statistik pemakaian app gagal dimuat.';

  @override
  String get analyticsEngagementSourceGa4 =>
      'Sumber: Google Analytics (zona property).';

  @override
  String get analyticsEngagementTopUsersTitle =>
      'Paling sering buka app (login)';

  @override
  String get analyticsEngagementTopUsersSource =>
      'Sumber: data sesi internal (WIB), bukan GA4.';

  @override
  String get analyticsEngagementMau => 'Pengguna aktif (28 hari)';

  @override
  String get analyticsEngagementAvgDau => 'Rata-rata DAU/hari';

  @override
  String get analyticsEngagementSessions => 'Sesi';

  @override
  String get analyticsEngagementAvgDuration => 'Durasi rata-rata/sesi';

  @override
  String get analyticsEngagementStickiness => 'Stickiness';

  @override
  String analyticsChartTitle(int days) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String daysString = daysNumberFormat.format(days);

    return 'Aktivitas $daysString hari';
  }

  @override
  String get analyticsChartEmpty => 'Belum ada data.';

  @override
  String get analyticsFeedTitle => 'Aktivitas terbaru';

  @override
  String get analyticsFeedError => 'Gagal memuat aktivitas.';

  @override
  String get analyticsFeedEmpty => 'Belum ada aktivitas.';

  @override
  String get analyticsStatusHeading => 'Status';

  @override
  String get analyticsTabProblems => 'Masalah';

  @override
  String get analyticsWordPendingReview => 'Menunggu review';

  @override
  String get analyticsWordDraft => 'Draft (tidak tayang)';

  @override
  String get analyticsWordPublished => 'Tayang';

  @override
  String get analyticsWordRejected => 'Ditolak';

  @override
  String get analyticsProblemClosed => 'Selesai';

  @override
  String get analyticsProblemBug => 'Laporan bug';

  @override
  String get analyticsProblemWord => 'Laporan kata';

  @override
  String get analyticsVerifierPending => 'Menunggu';

  @override
  String get analyticsVerifierApproved => 'Disetujui';

  @override
  String get analyticsVerifierRejected => 'Ditolak';

  @override
  String get pantunTitle => 'Pantun';

  @override
  String get pantunSend => 'Kirim';

  @override
  String get pantunSending => 'Mengirim...';

  @override
  String get pantunComposeModeText => 'Tulis pantun';

  @override
  String get pantunComposeModeVoice => 'Rekam suara';

  @override
  String get pantunComposeTextHint => 'Empat baris dengan pola rima.';

  @override
  String get pantunComposeVoiceHint =>
      'Bacaan 7,5 sampai 60 detik, tanpa menulis baris.';

  @override
  String get pantunRecordAudio => 'Rekam';

  @override
  String get pantunRecordAudioTitle => 'Rekam bacaan pantun';

  @override
  String get pantunRecordAudioSubtitle =>
      'Minimal 7,5 detik, maksimal 60 detik.';

  @override
  String pantunRecordAudioAttached(int seconds) {
    return 'Bacaan $seconds detik siap dikirim';
  }

  @override
  String get pantunRecordAudioRemove => 'Batalkan';

  @override
  String get threadAudioPlay => 'Putar rekaman';

  @override
  String get threadAudioPause => 'Jeda rekaman';

  @override
  String get threadAudioRetry => 'Gagal memutar, ketuk untuk coba lagi';

  @override
  String get threadAudioPlaying => 'Sedang diputar';

  @override
  String get threadAudioLoading => 'Memuat rekaman';

  @override
  String get threadAudioIdle => 'Ketuk untuk putar';

  @override
  String get pantunWrite => 'Buat pantun';

  @override
  String get pantunReply => 'Balas pantun';

  @override
  String get pantunDelete => 'Hapus pantun';

  @override
  String get pantunDeleteConfirm => 'Hapus';

  @override
  String get pantunCancel => 'Batal';

  @override
  String get pantunDeletedToast => 'Pantun dihapus';

  @override
  String get pantunReplyDeletedToast => 'Balasan dihapus';

  @override
  String get pantunLoadFailed => 'Gagal memuat pantun. Coba lagi ya.';

  @override
  String get pantunLoadFailedShort => 'Gagal memuat pantun';

  @override
  String get pantunSearchFailed => 'Gagal mencari pantun';

  @override
  String get pantunSendFailed =>
      'Gagal mengirim pantun. Coba lagi sebentar ya.';

  @override
  String get pantunDeleteFailed => 'Gagal menghapus pantun. Coba lagi ya.';

  @override
  String get pantunRequestFailed => 'Gagal memproses permintaan. Coba lagi ya.';

  @override
  String get pantunComposeIncomplete => 'Lengkapi keempat baris dulu ya.';

  @override
  String get pantunComposeLine1Hint => 'Baris 1 (pembayang)';

  @override
  String get pantunComposeLine2Hint => 'Baris 2 (pembayang)';

  @override
  String get pantunComposeLine3Hint => 'Baris 3 (isi)';

  @override
  String get pantunComposeLine4Hint => 'Baris 4 (isi)';

  @override
  String get pantunComposeReplying => 'Membalas';

  @override
  String pantunComposeReplyingAuthor(String author) {
    return 'Membalas $author';
  }

  @override
  String get pantunComposeDiscardDraft => 'Buang draf';

  @override
  String get pantunComposeDiscardDraftTitle => 'Buang draf pantun?';

  @override
  String get pantunComposeDiscardDraftBody =>
      'Baris yang sudah kamu tulis di perangkat ini akan dihapus.';

  @override
  String get pantunComposeDiscardDraftConfirm => 'Buang';

  @override
  String get contributeFormResetTooltip => 'Kosongkan form';

  @override
  String get contributeFormResetTitle => 'Kosongkan form usulan?';

  @override
  String get contributeFormResetBody =>
      'Isi yang sudah kamu ketik hilang. Draft halaman lain tidak ikut terhapus.';

  @override
  String get contributeFormResetConfirm => 'Kosongkan';

  @override
  String get pantunComposeRhymeOk => 'Pola rima cocok';

  @override
  String pantunComposeRhymeOkScheme(String scheme) {
    return 'Pola rima $scheme cocok';
  }

  @override
  String pantunComposeRhymeMismatchPair(int a, int b) {
    final intl.NumberFormat aNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String aString = aNumberFormat.format(a);
    final intl.NumberFormat bNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String bString = bNumberFormat.format(b);

    return 'Baris $aString & $bString belum berima';
  }

  @override
  String pantunComposeRhymeLastWordUndetected(int line) {
    final intl.NumberFormat lineNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String lineString = lineNumberFormat.format(line);

    return 'Kata akhir baris $lineString tidak terdeteksi. Perbaiki ya.';
  }

  @override
  String get pantunReplyAction => 'Balas';

  @override
  String get pantunComposeDraftSaved => 'Draf tersimpan';

  @override
  String get pantunComposeQuoteMissing =>
      'Balasan sudah tidak ada. Cuplikan diganti ke pantun induk.';

  @override
  String get pantunWriteLoginRequired =>
      'Login dulu ya sebelum menulis pantun.';

  @override
  String get pantunVoteLoginRequired => 'Masuk dulu untuk memberi vote';

  @override
  String get permainanTitle => 'Permainan';

  @override
  String get permainanComingSoon => 'Segera';

  @override
  String get permainanHeroSubtitle =>
      'Asah kosakata Melayu Sambas lewat tebak kata dan teka-teki.';

  @override
  String get permainanHeroSemantics =>
      'Ilustrasi dua anak bermain puzzle kata di kampung Sambas';

  @override
  String get pantunReplyLoginRequired =>
      'Login dulu ya sebelum membalas pantun.';

  @override
  String get pantunDeleteConfirmTitle => 'Hapus pantun?';

  @override
  String get pantunDeleteConfirmBody =>
      'Pantun dan seluruh balasannya akan hilang dari feed.';

  @override
  String get pantunDeleteReplyConfirm => 'Hapus balasan?';

  @override
  String get pantunDeleteReplyConfirmBody =>
      'Balasan akan dihapus dari thread pantun.';

  @override
  String get pantunReplies => 'Balasan';

  @override
  String pantunRepliesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Balasan · $countString';
  }

  @override
  String get pantunNoReplies => 'Belum ada balasan. Balas dulu, yuk.';

  @override
  String get pantunDeleteFeedConfirmBody =>
      'Pantun akan hilang dari feed. Tindakan ini tidak bisa dibatalkan.';

  @override
  String get pantunSearchHint => 'Cari pantun atau balasan...';

  @override
  String get pantunEmptyTitle => 'Belum ada pantun';

  @override
  String get pantunEmptyBody =>
      'Jadi yang pertama menulis pantun Sambas di sini ya.';

  @override
  String get pantunSearchEmptyTitle => 'Tidak ada pantun yang cocok';

  @override
  String get pantunSearchEmptyBody =>
      'Coba kata lain, mis. nama tempat atau binatang.';

  @override
  String get reviewDiscussionBadgeCensored => 'S';

  @override
  String get reviewDiscussionBadgeViolence => 'K';

  @override
  String eventProposalRejectBody(String reason) {
    return 'Kamu menolak usulan ini. Alasan: $reason';
  }

  @override
  String get eventProposalRejectTitle => 'Tolak usulan';

  @override
  String get eventProposalConfirmBody => 'Yakin ingin membatalkan usulan ini?';

  @override
  String get eventProposalConfirmTitle => 'Batal usulan';

  @override
  String get eventProposalSubmitTitle => 'Masuk dulu untuk memberi usulan';

  @override
  String get eventListAll => 'Semua';

  @override
  String get eventProposalEmptyBody => 'Belum ada usulan acara.';

  @override
  String get eventProposalEmptyBodyAlt => 'Belum ada usulan acara yang cocok';

  @override
  String get eventSearchEmptyTitle => 'Tidak ada acara yang cocok';

  @override
  String get eventSearchEmptyBody =>
      'Coba kata lain, mis. nama tempat atau binatang.';

  @override
  String get eventSearchMissTitle => 'Tidak ada acara';

  @override
  String get eventSearchMissBody => 'Acara ini tidak ditemukan. Bantu usahakan';

  @override
  String get eventSwipeApprove => 'Disetujui geser kanan';

  @override
  String get eventSwipeReject => 'Ditolak geser kiri';

  @override
  String get eventSwipeSkip => 'Lewati geser ke atas';

  @override
  String get eventStart => 'Mulai';

  @override
  String get eventEnd => 'Selesai';

  @override
  String get eventDetailNoPoster => 'Belum ada poster';

  @override
  String get eventProposalEmptyHint =>
      'Usulan acara yang kamu kirim akan tampil di sini.';

  @override
  String get eventProposalLoadFailedHint =>
      'Periksa koneksi internetmu lalu coba lagi ya.';

  @override
  String get eventListEmptyNoQuery => 'Belum ada acara';

  @override
  String get eventListEmptyQuery => 'Belum ada acara yang cocok';

  @override
  String get eventListEmptyTryOther => 'Coba kata lain ya.';

  @override
  String get eventListEmptyProposePrompt =>
      'Kalau ada acara di sekitarmu, bisa kamu usulkan sendiri.';

  @override
  String get eventListProposeAction => 'Usulkan acara';

  @override
  String get eventListLoadFailedSub =>
      'Periksa koneksi internetmu lalu coba lagi ya.';

  @override
  String get eventListSearchHint => 'Cari acara';

  @override
  String get eventProposalLoadFailedDefault =>
      'Gagal memuat usulan. Periksa koneksi lalu coba lagi.';

  @override
  String get eventProposalCancelConfirmTitle => 'Batalkan usulan?';

  @override
  String get eventProposalCancelConfirmDesc =>
      'Usulan yang dibatalkan tidak dikirim ke peninjau.';

  @override
  String get eventProposalCancelAction => 'Batalkan';

  @override
  String get eventProposalLoginPrompt => 'Masuk dulu untuk melihat usulan kamu';

  @override
  String get eventProposalEmptyTitle => 'Belum ada usulan';

  @override
  String get eventProposalEmptyReviewedHint =>
      'Status usulan yang sudah direview akan muncul di sini.';

  @override
  String get eventProposalLoadFailedTitle => 'Gagal memuat usulan';

  @override
  String get commonGenericError => 'Terjadi kesalahan, coba lagi';

  @override
  String get commonOk => 'OK';

  @override
  String get commonSettings => 'Pengaturan';

  @override
  String get verifierApplicationTitle => 'Jadi verifikator';

  @override
  String get verifierApplicationRoleTitle => 'Peran verifikator';

  @override
  String get verifierApplicationRoleIntro =>
      'Baca ringkas apa itu verifikator dan apa saja yang dilakukan sebelum mengajukan diri.';

  @override
  String get verifierApplicationWhatIsTitle => 'Apa itu verifikator';

  @override
  String get verifierApplicationWhatIsBody =>
      'Verifikator adalah anggota komunitas yang memeriksa usulan kata warga sebelum entri dianggap terverifikasi di kamus. Peran ini menjaga arti, contoh, dan terjemahan tetap akurat.';

  @override
  String get verifierApplicationWhatDoTitle => 'Apa yang dilakukan';

  @override
  String get verifierApplicationWhatDoBody =>
      'Meninjau antrean kontribusi: menyetujui usulan yang tepat, menolak dengan alasan jika kurang layak, atau mengoreksi isi agar entri siap tayang. Keputusan itu menentukan apakah kata tampil sebagai Terverifikasi.';

  @override
  String get verifierApplicationUnchangedTitle => 'Yang tidak berubah';

  @override
  String get verifierApplicationUnchangedBody =>
      'Kamu tetap bisa mengusulkan kata seperti biasa. Data kontak dan bukti sosial pada pengajuan tidak tampil di profil publik.';

  @override
  String get verifierApplicationDataTitle => 'Data yang diminta saat ajukan';

  @override
  String get verifierApplicationDataBody =>
      'Nomor HP dan alamat dipakai admin untuk menghubungi dan memastikan pemohon orang nyata dari komunitas. Username media sosial plus tangkapan layar membuktikan akun itu milik pemohon, bukan tautan kosong.';

  @override
  String get verifierApplicationAfterTitle => 'Setelah disetujui';

  @override
  String get verifierApplicationAfterBody =>
      'Masuk ulang agar peran Verifikator aktif di aplikasi. Antrean tinjau kemudian muncul di Profil. Kamu akan mendapat notifikasi saat pengajuan diputuskan.';

  @override
  String get verifierApplicationApprovedTitle => 'Pengajuan disetujui';

  @override
  String get verifierApplicationApprovedBody =>
      'Selamat, kamu resmi jadi verifikator. Login ulang biar perannya aktif di aplikasi.';

  @override
  String get verifierApplicationReLoginCta => 'Masuk ulang';

  @override
  String get verifierApplicationOpeningLogin => 'Membuka halaman masuk...';

  @override
  String get verifierApplicationPendingTitle => 'Pengajuan sedang ditinjau';

  @override
  String get verifierApplicationPendingBody =>
      'Tim admin masih meninjau pengajuanmu. Nanti kamu dapat notifikasi begitu ada keputusan.';

  @override
  String get verifierApplicationLearnTitle => 'Pelajari peran verifikator';

  @override
  String get verifierApplicationLearnSubtitle =>
      'Apa itu verifikator dan apa saja yang dilakukan';

  @override
  String get verifierApplicationNeedsRevisionTitle => 'Perlu perbaikan';

  @override
  String get verifierApplicationRejectedTitle => 'Pengajuan ditolak';

  @override
  String get verifierApplicationRejectedBody =>
      'Data kurang lengkap. Perbaiki lalu kirim ulang.';

  @override
  String get verifierApplicationCannotSendTitle =>
      'Pengajuan belum bisa dikirim';

  @override
  String get verifierApplicationPhoneRequired => 'Nomor HP wajib diisi.';

  @override
  String get verifierApplicationPhoneInvalid =>
      'Nomor HP tidak valid. Contoh: 81234567890.';

  @override
  String get verifierApplicationAddressMin => 'Alamat minimal 10 karakter.';

  @override
  String get verifierApplicationSocialMin =>
      'Tambahkan minimal satu akun media sosial.';

  @override
  String get verifierApplicationAccountFirst => 'akun pertama';

  @override
  String verifierApplicationAccountNth(int n) {
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return 'akun ke-$nString';
  }

  @override
  String verifierApplicationPickPlatformFor(String label) {
    return 'Pilih platform untuk $label.';
  }

  @override
  String verifierApplicationUsernameMinFor(String label) {
    return 'Nama atau username $label minimal 2 karakter.';
  }

  @override
  String verifierApplicationWaitUploadFor(String label) {
    return 'Tunggu screenshot $label selesai diunggah.';
  }

  @override
  String verifierApplicationUploadFailedFor(String label) {
    return 'Screenshot $label gagal diunggah. Coba lagi.';
  }

  @override
  String verifierApplicationUploadRequiredFor(String label) {
    return 'Unggah screenshot profil $label.';
  }

  @override
  String get verifierApplicationFullNameLabel => 'Nama lengkap';

  @override
  String get verifierApplicationFullNameHint => 'Nama sesuai identitas';

  @override
  String get verifierApplicationFullNameMin =>
      'Nama lengkap minimal 2 karakter.';

  @override
  String get verifierApplicationPhoneLabel => 'Nomor HP';

  @override
  String get verifierApplicationPhoneHint => '81234567890';

  @override
  String get verifierApplicationAddressLabel => 'Alamat';

  @override
  String get verifierApplicationAddressHint =>
      'Alamat lengkap tempat tinggal/domisili';

  @override
  String get verifierApplicationSocialSection => 'Media sosial (minimal 1)';

  @override
  String get verifierApplicationAddSocial => 'Tambah lainnya';

  @override
  String get verifierApplicationSubmit => 'Kirim pengajuan';

  @override
  String get verifierApplicationResubmit => 'Kirim ulang';

  @override
  String get verifierApplicationSubmitting => 'Mengirim...';

  @override
  String get verifierApplicationDialectLabel => 'Dialek yang dikuasai';

  @override
  String get verifierApplicationDialectPick => 'Pilih dialek';

  @override
  String get verifierApplicationDialectUmum => 'Umum';

  @override
  String get verifierApplicationDialectKota => 'Sambas Kota';

  @override
  String get verifierApplicationDialectPesisir => 'Sambas Pesisir';

  @override
  String get verifierApplicationDialectLainnya => 'Lainnya';

  @override
  String get verifierApplicationDialectRequired =>
      'Pilih dialek yang kamu kuasai.';

  @override
  String get verifierApplicationDialectNoteLabel => 'Catatan dialek';

  @override
  String get verifierApplicationDialectNoteHint =>
      'Sebutkan dialek atau wilayahnya';

  @override
  String get verifierApplicationDialectNoteMin =>
      'Catatan dialek minimal 10 karakter.';

  @override
  String get verifierApplicationReasonLabel => 'Alasan';

  @override
  String get verifierApplicationReasonHint =>
      'Bahasa atau dialek mana yang kamu kuasai, dan kenapa kamu mau meninjau kata orang lain?';

  @override
  String get verifierApplicationReasonMin => 'Alasan minimal 10 karakter.';

  @override
  String get verifierApplicationPhotoLabel => 'Foto diri (opsional)';

  @override
  String get verifierApplicationPhotoHint => 'Wajah jelas. Boleh dikosongkan.';

  @override
  String get verifierApplicationPhotoUploading =>
      'Tunggu foto diri selesai diunggah.';

  @override
  String get verifierApplicationPhotoFailed =>
      'Foto diri gagal diunggah. Coba lagi.';

  @override
  String get verifierApplicationPhotoRemove => 'Hapus foto';

  @override
  String get verifierApplicationContributionHint =>
      'Pengajuan butuh minimal 5 pengajuan yang sudah dikirim (disetujui atau ditolak sama saja).';

  @override
  String get verifierApplicationSubmissionsTooLow =>
      'Kamu perlu minimal 5 pengajuan yang sudah dikirim sebelum mengajukan verifikator.';

  @override
  String get verifierApplicationRequirementTitle => 'Syarat mengajukan';

  @override
  String get verifierApplicationRequirementBody =>
      'Minimal 5 pengajuan yang sudah dikirim (usul kata/kontribusi). Disetujui atau ditolak sama saja. Setelah itu isi formulir; admin yang memutuskan.';

  @override
  String get verifierApplicationBenefitTitle => 'Manfaat jadi verifikator';

  @override
  String get verifierApplicationBenefitBody =>
      'Badge verifikator di profil, akses antrean tinjau usulan warga, dan keputusanmu membuat entri tampil sebagai Terverifikasi. Meninjau juga menambah poin Ketelitian di leveling.';

  @override
  String get verifierApplicationPrivacyNote =>
      'Nomor HP, alamat, dan foto diri hanya untuk admin, tidak tampil di profil publik.';

  @override
  String get verifierApplicationPickPlatform => 'Pilih platform';

  @override
  String get verifierApplicationPlatformLabel => 'Platform';

  @override
  String verifierApplicationPlatformNth(int n) {
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return 'Platform $nString';
  }

  @override
  String get verifierApplicationUsernameLabel => 'Nama / username';

  @override
  String get verifierApplicationUsernameHintSite => 'nama situs atau akun';

  @override
  String get verifierApplicationUsernameHintUser => 'nama atau username';

  @override
  String get verifierApplicationScreenshotLabel => 'Screenshot profil';

  @override
  String get verifierApplicationRemoveAccount => 'Hapus akun';

  @override
  String get verifierApplicationCameraGallery => 'Kamera / galeri';

  @override
  String verifierApplicationImageTooLarge(int mb) {
    final intl.NumberFormat mbNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String mbString = mbNumberFormat.format(mb);

    return 'Gambar melebihi $mbString MB';
  }

  @override
  String get verifierApplicationImageProcessFailed => 'Gagal memproses gambar';

  @override
  String get verifierApplicationLoadFailed => 'Gagal memuat pengajuan';

  @override
  String get verifierApplicationSendFailed => 'Gagal mengirim pengajuan';

  @override
  String get verifierApplicationNotFound =>
      'Pengajuan verifikator tidak ditemukan';

  @override
  String get verifierApplicationSuccessResubmit =>
      'Pengajuan dikirim ulang. Menunggu review.';

  @override
  String get verifierApplicationSuccessSubmit =>
      'Pengajuan terkirim. Menunggu review.';

  @override
  String get achievementTitle => 'Pencapaian';

  @override
  String get achievementSeeAll => 'Lihat semua pencapaian';

  @override
  String get achievementSeeMore => 'Lihat lainnya';

  @override
  String get profileAchievementBadgesSection => 'Lencana';

  @override
  String get profileCoverLevelLabel => 'Level';

  @override
  String profileCoverStreakSemantics(int days) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String daysString = daysNumberFormat.format(days);

    return 'Streak $daysString hari';
  }

  @override
  String achievementRepeatCount(int count) {
    return '×$count';
  }

  @override
  String get achievementBorderUpdated => 'Bingkai profil diperbarui';

  @override
  String get achievementBorderPickerSubtitle =>
      'Pilih bingkai yang sudah kamu miliki';

  @override
  String get achievementBorderEmpty =>
      'Kamu belum punya bingkai. Ikuti program berikutnya untuk mendapatkannya.';

  @override
  String get achievementBorderLoadFailed => 'Gagal memuat bingkai';

  @override
  String get achievementLoadFailed => 'Gagal memuat pencapaian';

  @override
  String get achievementBorderSaveFailed => 'Gagal menyimpan bingkai profil';

  @override
  String get achievementEmpty => 'Belum ada pencapaian';

  @override
  String get achievementLocked => 'Belum dibuka';

  @override
  String achievementProgress(int current, int target) {
    final intl.NumberFormat currentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String currentString = currentNumberFormat.format(current);
    final intl.NumberFormat targetNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String targetString = targetNumberFormat.format(target);

    return '$currentString/$targetString';
  }

  @override
  String get achievementOwned => 'Sudah kamu miliki';

  @override
  String achievementDetailOwned(String description) {
    return '$description\n\nSudah kamu miliki';
  }

  @override
  String achievementDetailLocked(String description) {
    return '$description\n\nBelum dibuka';
  }

  @override
  String achievementDetailLockedProgress(
    String description,
    int current,
    int target,
  ) {
    final intl.NumberFormat currentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String currentString = currentNumberFormat.format(current);
    final intl.NumberFormat targetNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String targetString = targetNumberFormat.format(target);

    return '$description\n\nProgres: $currentString/$targetString';
  }

  @override
  String get achievementOpenBadges => 'Lencana terbuka';

  @override
  String get achievementCatalogSection => 'Semua pencapaian';

  @override
  String get achievementOwnedSection => 'Dimiliki';

  @override
  String get achievementLockedSection => 'Belum dibuka';

  @override
  String achievementUnlockSummary(int unlocked, int total) {
    return '$unlocked dari $total dibuka';
  }

  @override
  String get achievementShareCta => 'Bagikan kartu';

  @override
  String get achievementShareSheetTitle => 'Kartu pencapaian';

  @override
  String get achievementShareAction => 'Bagikan';

  @override
  String achievementShareCaption(String title) {
    return 'Aku baru membuka pencapaian \"$title\" di SambasKu.';
  }

  @override
  String get achievementCategoryKohort => 'Kohort';

  @override
  String get achievementCategoryKontribusi => 'Kontribusi';

  @override
  String get achievementCategoryKomunitas => 'Komunitas';

  @override
  String get achievementCategoryKualitas => 'Kualitas';

  @override
  String get achievementCategoryMomen => 'Momen';

  @override
  String get achievementCatalogEmpty => 'Belum ada pencapaian tersedia.';

  @override
  String get commentSendFailed => 'Gagal mengirim komentar';

  @override
  String get commentDeleteFailed => 'Gagal menghapus komentar';

  @override
  String get commentVoiceFailed => 'Gagal mengirim rekaman suara';

  @override
  String get commentRateLimited =>
      'Terlalu banyak komentar. Coba lagi dalam beberapa saat.';

  @override
  String get voteToggleFailed => 'Gagal mengubah vote';

  @override
  String get voteCountLoadFailed => 'Gagal memuat jumlah vote';

  @override
  String get voteMineLoadFailed => 'Gagal memuat vote kamu';

  @override
  String get voteRateLimited =>
      'Terlalu banyak vote. Coba lagi dalam beberapa saat.';

  @override
  String get voteGenericError =>
      'Terjadi kesalahan saat memuat vote, coba lagi';

  @override
  String get voteFixAction => 'Perbaiki';

  @override
  String get voteWordTypeLabel => 'jenis kata';

  @override
  String get linkedAccountsLoadFailed => 'Gagal memuat status akun';

  @override
  String get linkedAccountsLinkFailed => 'Gagal menambahkan ke akun terhubung';

  @override
  String get linkedAccountsUnlinkFailed => 'Gagal melepas dari akun terhubung';

  @override
  String get linkedAccountsUnlinkSuccess =>
      'Berhasil dilepas dari akun terhubung.';

  @override
  String get userProfileMentionFailed => 'Gagal memuat saran mention';

  @override
  String get userProfileGenericError =>
      'Terjadi kesalahan saat memuat profil, coba lagi';

  @override
  String get searchMissPopularLoadFailed =>
      'Gagal memuat daftar pencarian populer';

  @override
  String searchMissSkeletonLemma(int n) {
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return 'kata dicari contoh $nString';
  }

  @override
  String get searchMissSkeletonMeta => 'Sambas → Indonesia · 12× dicari';

  @override
  String get dictCategoryLoadFailed => 'Gagal memuat kategori';

  @override
  String get dictWordOfDayLoadFailed => 'Gagal memuat kata hari ini';

  @override
  String get dictAudioUploadFailed => 'Gagal mengunggah audio';

  @override
  String get dictAudioUploadFailedRetry =>
      'Gagal mengunggah audio. Coba lagi dalam beberapa saat.';

  @override
  String get editProfileSaveFailed => 'Gagal menyimpan profil';

  @override
  String get editProfileSaveSuccess => 'Profil berhasil disimpan.';

  @override
  String get pantunListSubtitle => 'Berbalas pantun bersama warga sambas';

  @override
  String get pantunHeroSemantics =>
      'Ilustrasi warga berbalas pantun di tepi sungai';

  @override
  String get pantunComingSoon => 'Segera';

  @override
  String get pantunRateLimited =>
      'Terlalu banyak permintaan. Coba lagi sebentar.';

  @override
  String get pantunServerError =>
      'Server sedang gangguan. Coba lagi sebentar ya.';

  @override
  String get reportBugUploadCredsIncomplete =>
      'Kredensial upload tidak lengkap';

  @override
  String get reportBugResponseIncomplete => 'Response laporan tidak lengkap';

  @override
  String get paletteNeutral => 'Netral';

  @override
  String get paletteZinc => 'Zinc';

  @override
  String get paletteSlate => 'Slate';

  @override
  String get paletteBlue => 'Biru';

  @override
  String get paletteGreen => 'Hijau';

  @override
  String get paletteOrange => 'Oranye';

  @override
  String get paletteRed => 'Merah';

  @override
  String get paletteRose => 'Rose';

  @override
  String get paletteViolet => 'Violet';

  @override
  String get imageSheetCamera => 'Kamera';

  @override
  String get imageSheetGallery => 'Galeri';

  @override
  String get imageSheetFile => 'File';

  @override
  String get permissionDeniedTitle => 'Izin Ditolak';

  @override
  String get permissionGalleryDeniedBody =>
      'Biar fitur ini jalan, izinkan akses ke galeri atau kamera dari pengaturan aplikasi.';

  @override
  String get wordTypeKata => 'Kata';

  @override
  String get wordTypeIdiom => 'Idiom';

  @override
  String get wordTypePeribahasa => 'Peribahasa';

  @override
  String get wordTypeUngkapan => 'Ungkapan';

  @override
  String get wordImagePendingReview => 'Menunggu tinjauan';

  @override
  String get wordImageCensoredHint =>
      'Gambar disensor. Ketuk untuk menampilkan.';

  @override
  String get wordImageNotYet => 'Jangan dulu';

  @override
  String get wordImageShow => 'Tampilkan';

  @override
  String get recordMicPermissionTitle =>
      'Izin mikrofon diperlukan untuk merekam';

  @override
  String get recordDone => 'Selesai rekam';

  @override
  String get recordRetry => 'Ulangi';

  @override
  String get recordSheetUseRecording => 'Pakai rekaman';

  @override
  String get threadRecordVoice => 'Rekam suara';

  @override
  String get threadAddPhoto => 'Lampirkan foto ke komentar';

  @override
  String get threadSend => 'Kirim';

  @override
  String get threadReply => 'Balas';

  @override
  String threadReplyingTo(String username) {
    return 'Membalas @$username';
  }

  @override
  String get threadReplyDismiss => 'Batal balas';

  @override
  String get cropAspectFree => 'Bebas';

  @override
  String get cropSkip => 'Lewati';

  @override
  String get profileStatWords => 'usul kata';

  @override
  String get profileStatCorrections => 'perbaikan';

  @override
  String get infoSheetTitle => 'Informasi';

  @override
  String get infoSheetUnderstood => 'Mengerti';

  @override
  String get phoneCountrySearchHint => 'Cari nama atau kode';

  @override
  String publicAccountViewProfile(String label) {
    return 'Lihat profil $label';
  }

  @override
  String get imageCreditBy => 'Foto oleh ';

  @override
  String get presenceOnline => 'Sedang online';

  @override
  String profilePhotoSemantics(String name) {
    return 'Foto profil $name';
  }

  @override
  String get pendingCheckTitle => 'Menunggu pengecekan';

  @override
  String get adminAnalyticsSkeletonKata => 'kata';

  @override
  String get achievementBorderNone => 'Tanpa bingkai';

  @override
  String get achievementBorderNoneSubtitle => 'Tampilkan foto profil polos';

  @override
  String get paletteYellow => 'Kuning';

  @override
  String get wordTypeKataDetail => 'Satu lema. Bukan frasa.';

  @override
  String get wordTypeIdiomDetail =>
      'Frasa yang artinya tidak sama dengan arti tiap katanya. Contoh: tangan besi.';

  @override
  String get wordTypePeribahasaDetail =>
      'Kalimat kiasan atau nasihat yang sudah lazim.';

  @override
  String get wordTypeUngkapanDetail =>
      'Kelompok kata yang sudah lazim dipakai bersama.';

  @override
  String get dictActivitySkeletonSubtitle => 'lading';

  @override
  String get pendingCheckWordBody =>
      'Kata ini belum diperiksa tim Sambasku. Makna atau terjemahannya bisa saja kurang tepat.';

  @override
  String get pendingCheckAudioBody =>
      'Audio ini belum diperiksa tim Sambasku. Pelafalannya bisa saja kurang tepat.';

  @override
  String get cropPhotoTitle => 'Potong foto';

  @override
  String get cropPhotoPanHint => 'Geser foto untuk mengatur posisi di bingkai.';

  @override
  String get cropPhotoFreeHint => 'Geser atau ubah ukuran kotak potongan.';

  @override
  String get commonSaving => 'Menyimpan...';

  @override
  String get imageSheetExplorer => 'Explorer';

  @override
  String get imageSheetReset => 'Reset';

  @override
  String get imageSheetCameraOpenFailed => 'Gagal membuka kamera';

  @override
  String get imageSheetGalleryPickFailed => 'Gagal memilih dari galeri';

  @override
  String get imageSheetGalleryMultiFallback =>
      'Pilih banyak gagal - coba satu foto dulu ya';

  @override
  String get imageSheetFilePickFailed => 'Gagal memilih file';

  @override
  String get permissionMicRequiredTitle => 'Izin mikrofon diperlukan';

  @override
  String get permissionMicRequiredBody =>
      'Akses mikrofon dimatikan untuk SambasKu. Aktifkan di Pengaturan perangkat agar bisa merekam pelafalan kata.';

  @override
  String get notificationOpenLinkFailed => 'Tidak bisa membuka tautan';

  @override
  String get verifiedBadgeSemantics => 'Verifikator, ketuk untuk info';

  @override
  String get verifiedBadgeTitle => 'Verifikator';

  @override
  String get sponsorBadgeSemantics => 'Sponsor, ketuk untuk info';

  @override
  String get sponsorBadgeTitle => 'Sponsor';

  @override
  String get sponsorBadgeBody =>
      'Lencana handshake menandai akun sponsor yang mendukung SambasKu.';

  @override
  String get sponsorBadgeTitlePerak => 'Sponsor Perak';

  @override
  String get sponsorBadgeBodyPerak =>
      'Lencana Perak menandai sponsor tingkat Perak yang mendukung SambasKu.';

  @override
  String get sponsorBadgeTitleEmas => 'Sponsor Emas';

  @override
  String get sponsorBadgeBodyEmas =>
      'Lencana Emas menandai sponsor tingkat Emas yang mendukung SambasKu.';

  @override
  String get sponsorBadgeTitleIntan => 'Sponsor Intan';

  @override
  String get sponsorBadgeBodyIntan =>
      'Lencana Intan menandai sponsor tingkat Intan yang mendukung SambasKu.';

  @override
  String get sponsorBadgeTitleMustika => 'Sponsor Mustika';

  @override
  String get sponsorBadgeBodyMustika =>
      'Lencana Mustika menandai sponsor tingkat Mustika yang mendukung SambasKu.';

  @override
  String get profileRoleBadgeTitle => 'Lencana di nama';

  @override
  String get profileRoleBadgeOptionSponsor => 'Sponsor';

  @override
  String get profileRoleBadgeOptionSponsorHint =>
      'Ikon handshake berwarna tier sponsor';

  @override
  String get profileRoleBadgeOptionVerifier => 'Verifikator';

  @override
  String get profileRoleBadgeOptionVerifierHint =>
      'Ikon centang biru verifikator';

  @override
  String get recordStart => 'Mulai rekam';

  @override
  String attachmentMaxImages(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Maksimal $countString gambar';
  }

  @override
  String get attachmentLoginRequired =>
      'Masuk untuk lampirkan dari kamera atau galeri';

  @override
  String attachmentImageTooLarge(int mb) {
    final intl.NumberFormat mbNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String mbString = mbNumberFormat.format(mb);

    return 'Gambar melebihi $mbString MB';
  }

  @override
  String get attachmentProcessFailed => 'Gagal memproses gambar';

  @override
  String get devToolOtherUi => 'Tool UI lainnya';

  @override
  String get levelingTitlePeninjau => 'Peninjau';

  @override
  String get levelingTitlePencatat => 'Pencatat';

  @override
  String get levelingTitlePenyumbang => 'Penyumbang';

  @override
  String get levelingTitlePengumpul => 'Pengumpul';

  @override
  String get levelingTitlePenggiat => 'Penggiat';

  @override
  String get levelingTitlePenjagaJejak => 'Penjaga Jejak';

  @override
  String get levelingTitlePenghubung => 'Penghubung';

  @override
  String get levelingTitlePewaris => 'Pewaris';

  @override
  String get levelingTitlePenjagaWarisan => 'Penjaga Warisan';

  @override
  String get levelingTitleSesepuh => 'Sesepuh';

  @override
  String get levelingTitleTetua => 'Tetua';

  @override
  String get levelingTitlePengayom => 'Pengayom';

  @override
  String get levelingTitlePelestari => 'Pelestari';

  @override
  String get levelingTitleEmpu => 'Empu';

  @override
  String get levelingTitleLegenda => 'Legenda';

  @override
  String levelingChipLabel(int level, String title) {
    final intl.NumberFormat levelNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String levelString = levelNumberFormat.format(level);

    return 'Level $levelString - $title';
  }

  @override
  String get levelingCircleCaption => 'Lv';

  @override
  String levelingLevelShort(int level) {
    final intl.NumberFormat levelNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String levelString = levelNumberFormat.format(level);

    return 'Lv $levelString';
  }

  @override
  String levelingProgress(int points, int next) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);
    final intl.NumberFormat nextNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nextString = nextNumberFormat.format(next);

    return '$pointsString / $nextString';
  }

  @override
  String get levelingMaxReached => 'Level tertinggi sudah tercapai';

  @override
  String levelingSheetTitle(int level, String title) {
    final intl.NumberFormat levelNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String levelString = levelNumberFormat.format(level);

    return 'Level $levelString - $title';
  }

  @override
  String get levelingSheetHint =>
      'Poin dihitung dari karya yang sudah disetujui. Kalau karya dicabut, poin bisa turun.';

  @override
  String levelingStreakDays(int days) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String daysString = daysNumberFormat.format(days);

    return 'Streak $daysString hari';
  }

  @override
  String levelingStreakBadge(int days) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String daysString = daysNumberFormat.format(days);

    return 'streak $daysString';
  }

  @override
  String get levelingStreakWindowHint =>
      'Streak dihitung dari aktivitas 90 hari terakhir (WIB), dengan 1 hari grace.';

  @override
  String get settingsGroupNotifications => 'Notifikasi';

  @override
  String get settingsNotifyStreak => 'Pengingat streak';

  @override
  String get settingsNotifyStreakHint =>
      'Ingatkan kalau kamu lama tidak aktif.';

  @override
  String get settingsNotifyLevelUp => 'Naik level';

  @override
  String get settingsNotifyLevelUpHint => 'Kabari saat level kamu naik.';

  @override
  String get settingsNotifySaved => 'Preferensi notifikasi disimpan';

  @override
  String get discussionEditTitle => 'Sunting diskusi';

  @override
  String get discussionEditSave => 'Kirim tinjauan';

  @override
  String get discussionEditEmpty => 'Deskripsi tidak boleh kosong';

  @override
  String get discussionEditFailed => 'Gagal menyunting diskusi';

  @override
  String get discussionEditIncomplete => 'Data diskusi tidak lengkap';

  @override
  String get discussionEditQueued =>
      'Suntingan dikirim - menunggu tinjauan lagi';

  @override
  String get discussionEditPublished =>
      'Suntingan tersimpan - diskusi tetap tayang';

  @override
  String get discussionEditHistoryTitle => 'Riwayat sunting diskusi';

  @override
  String get discussionEditHistoryFailed =>
      'Gagal memuat riwayat sunting diskusi';

  @override
  String get discussionEditHistoryIncomplete => 'Riwayat sunting tidak lengkap';

  @override
  String get discussionWithdrawTitle => 'Batalkan penayangan?';

  @override
  String get discussionWithdrawBody =>
      'Diskusi hilang dari feed publik. Balasan tetap tersimpan di riwayatmu.';

  @override
  String get discussionWithdrawConfirm => 'Batalkan penayangan';

  @override
  String get discussionWithdrawFailed => 'Gagal membatalkan penayangan';

  @override
  String get discussionWithdrawn => 'Penayangan dibatalkan';

  @override
  String get discussionStatusWithdrawn => 'Dibatalkan';

  @override
  String get jinyeCreateTitle => 'Jiku';

  @override
  String get jinyeCreateDockPhotoSemantics => 'Tambah foto';

  @override
  String get jinyeCreatePhotoStripRemove => 'Hapus foto';

  @override
  String get jinyeCreateDockColorSemantics => 'Ganti warna latar';

  @override
  String get jinyeCreateColorSheetTitle => 'Warna latar';

  @override
  String get jinyeCreateColorSheetSubtitle =>
      'Pilih warna di balik teks. Foto menutupi area atas.';

  @override
  String get jinyeCreateStyleSheetTitle => 'Warna Jiku';

  @override
  String get jinyeCreateStyleSheetSubtitle =>
      'Preset cepat atau pilih warna bebas untuk latar dan teks.';

  @override
  String get jinyeCreateStyleSheetDone => 'Selesai';

  @override
  String get jinyeCreateColorTabCanvas => 'Latar';

  @override
  String get jinyeCreateColorTabText => 'Teks';

  @override
  String get jinyeCreatePhotoCaptionHint => 'Ketuk untuk menulis teks di foto';

  @override
  String jinyeCreateColorSwatchSemantics(int index, int total) {
    return 'Warna $index dari $total';
  }

  @override
  String get jinyeCreateDockAudioSemantics => 'Rekam suara';

  @override
  String get jinyeCreateDockCaptionSemantics => 'Edit caption';

  @override
  String get jinyeComposeAddText => 'Tambah teks';

  @override
  String get jinyeCreateBodyLabel => 'Status kamu';

  @override
  String get jinyeCreateBodyHint =>
      'Tulis sampai 500 karakter, atau rekam suara / tambah foto.';

  @override
  String get jinyeCreateTapPreviewToEdit =>
      'Ketuk pratinjau untuk mengedit teks';

  @override
  String jinyeCreateBodyCharCount(int current, int max) {
    return '$current/$max';
  }

  @override
  String get jinyeCreateSubmit => 'Kirim';

  @override
  String get jinyeCreateSubmitting => 'Mengirim…';

  @override
  String get jinyeCreateSuccess => 'Jimu sudah tayang';

  @override
  String get jinyeCreateFailed => 'Gagal mengirim Jinye';

  @override
  String get jinyeCreateRateLimited =>
      'Kamu sudah membuat Jinye dalam 5 menit terakhir. Coba lagi nanti ya.';

  @override
  String jinyeCreateRateLimitedUntil(String time) {
    return 'Kamu sudah membuat Jinye dalam 5 menit terakhir. Bisa lagi pukul $time.';
  }

  @override
  String get jinyeCreateQuotaTitle => 'Jeda buat Jinye baru';

  @override
  String jinyeCreateQuotaCountdown(String minutes, String seconds) {
    return '$minutes:$seconds';
  }

  @override
  String get jinyeCreateQuotaHint =>
      'Supaya feed tidak banjir, kamu hanya bisa kirim 1 Jinye baru tiap 5 menit. Quote dengan teks sendiri juga ikut aturan ini. Repost polos tidak dihitung. Timer turun sendiri sampai form bisa dipakai lagi.';

  @override
  String get jinyeCreateQuotaReady => 'Sudah bisa buat Jinye lagi';

  @override
  String jinyeCreateQuotaSemantics(String clock) {
    return 'Bisa buat Jinye lagi dalam $clock';
  }

  @override
  String get jinyeLoginFirst => 'Masuk dulu untuk membuat Jinye';

  @override
  String get jinyeResponseIncomplete => 'Data Jinye tidak lengkap';

  @override
  String get jinyeDetailTitle => 'Jinye';

  @override
  String get jinyeAskAnsweredOnePending =>
      'Kamu sudah menjawab, dan sudah masuk antrian voting warga';

  @override
  String get jinyeAskAnsweredOneVerified =>
      'Kamu sudah menjawab, dan sudah masuk antrian voting warga';

  @override
  String get jinyeAskAnsweredOneRejected =>
      'Kamu sudah menjawab, dan sudah masuk antrian voting warga';

  @override
  String jinyeAskAnsweredAllPending(int count) {
    return 'Kamu sudah menjawab $count kali. Semuanya menunggu pengecekan.';
  }

  @override
  String jinyeAskAnsweredAllVerified(int count) {
    return 'Kamu sudah menjawab $count kali. Semuanya sudah terverifikasi.';
  }

  @override
  String jinyeAskAnsweredAllRejected(int count) {
    return 'Kamu sudah menjawab $count kali. Semuanya tidak dipakai.';
  }

  @override
  String jinyeAskAnsweredMany(int count, String detail) {
    return 'Kamu sudah menjawab $count kali. $detail.';
  }

  @override
  String jinyeAskAnsweredVerifiedPart(int count) {
    return '$count terverifikasi';
  }

  @override
  String jinyeAskAnsweredPendingPart(int count) {
    return '$count menunggu pengecekan';
  }

  @override
  String get jinyeAskMode => 'Tanya arti';

  @override
  String get jinyeAskModeHint => 'Tulis kosakata sambas';

  @override
  String get jinyeAskModeActiveHint => 'Ini akan aktif pada mode bertanya.';

  @override
  String get jinyeAskQuestion => 'Apa artinya?';

  @override
  String get jinyeAskPrompt => 'Nak betanyak, ape ratinye';

  @override
  String get jinyeAskPromptAnon => 'Nak betanyak, ape ratinye';

  @override
  String get jinyeAskPreviewMissing => 'Belum ada di kamus.';

  @override
  String get jinyeAskPreviewFound => 'Sudah ada di kamus.';

  @override
  String get jinyeAskAnswerCta => 'Jawab arti (Bahasa Indonesia)';

  @override
  String get jinyeAskCommentCta => 'Komentar';

  @override
  String jinyeAskSendIntentTitle(String lemma) {
    return 'Ini makna \"$lemma\", atau komentar biasa?';
  }

  @override
  String get jinyeAskSendIntentMeaning => 'Ini maknanya';

  @override
  String get jinyeAskSendIntentComment => 'Komentar biasa';

  @override
  String get jinyeAskAnswerHint => 'Tulis artinya dalam Bahasa Indonesia';

  @override
  String get jinyeAskAnswerPending => 'Menunggu pengecekan';

  @override
  String get jinyeAskAnswerVerified => 'Sudah terverifikasi';

  @override
  String get jinyeAskAnswerRejected => 'Tidak dipakai';

  @override
  String jinyeAskAnsweredRejectedPart(int count) {
    return '$count tidak dipakai';
  }

  @override
  String get jinyeCircleHeading => 'Jinye biak';

  @override
  String get jinyeCircleAddBadgeSemantics => 'Buat Jinye';

  @override
  String get jinyeCircleViewJinye => 'Lihat Jinye';

  @override
  String get jinyeCircleCreateNew => 'Baru';

  @override
  String get jinyeCircleComment => 'Komentar';

  @override
  String get jinyeCircleCommentHint => 'Tulis komentar…';

  @override
  String get jinyeCircleViewersTitle => 'Yang melihat';

  @override
  String get jinyeCircleViewersEmpty => 'Belum ada yang melihat';

  @override
  String get jinyeReactionLoginFirst => 'Masuk dulu untuk bereaksi';

  @override
  String get jinyeReactionLongPressHint =>
      'Tahan untuk bereaksi pada Jinye ini';

  @override
  String get jinyeReactionRowHint =>
      'Tahan ❤️ atau isi Jinye untuk pilih emoji lain';

  @override
  String get jinyeReactionLoveSemantics =>
      'Bereaksi cinta, tahan untuk emoji lain';

  @override
  String get jinyeReactionReactorsTitle => 'Yang bereaksi';

  @override
  String get jinyeReactionReactorsEmpty => 'Belum ada reaksi';

  @override
  String get jinyeReactionFailed => 'Reaksi belum tersimpan, coba lagi';

  @override
  String jinyeViewerCountSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orang melihat',
      zero: 'Belum ada yang melihat',
    );
    return '$_temp0';
  }

  @override
  String get jinyeCircleLastReleaseToClose => 'Lepas untuk keluar';

  @override
  String get jinyeDetailLoadFailed => 'Gagal memuat Jinye';

  @override
  String get jinyeProfilePreviewSemantics => 'Jinye, ketuk untuk baca lengkap';

  @override
  String get jinyePreviewVoiceOnly => 'Rekaman suara';

  @override
  String get jinyePreviewPhotoOnly => 'Foto';

  @override
  String get jinyePreviewEmpty => 'Jinye';

  @override
  String get jinyeProfileJikuLabel => 'Jiku';

  @override
  String get jinyeProfileJikuActionsSemantics => 'Jiku, ketuk untuk opsi';

  @override
  String get jinyeSheetViewJiku => 'Lihat jiku';

  @override
  String get jinyeSheetEditJiku => 'Edit jiku';

  @override
  String get jinyeSheetReply => 'Balas';

  @override
  String get jinyeSheetViewDiscussion => 'Lihat diskusi';

  @override
  String get jinyeSheetCreateNew => 'Jiku baru';

  @override
  String get jinyeSheetClear => 'Kosongkan jiku';

  @override
  String get jinyeSheetClearConfirmTitle => 'Kosongkan jiku?';

  @override
  String get jinyeSheetClearConfirmBody =>
      'Jiku di profil kamu hilang. Jinye tetap tersimpan di arsip.';

  @override
  String get jinyeSheetClearConfirmAction => 'Kosongkan';

  @override
  String get jinyeClearedSuccess => 'Jiku dikosongkan';

  @override
  String get jinyeDiscussionEmpty =>
      'Belum ada balasan. Komen dan reply menyusul di pembaruan berikutnya.';

  @override
  String get jinyeComposeEntryTooltip => 'Buat Jinye';

  @override
  String get jinyeCreateAudioLabel => 'Rekaman suara (opsional)';

  @override
  String get jinyeCreateRecordCta => 'Rekam suara';

  @override
  String get jinyeCreateRerecord => 'Rekam ulang';

  @override
  String jinyeCreateAudioReady(int seconds) {
    return 'Rekaman siap · $seconds dtk';
  }

  @override
  String get jinyeCreatePhotoLabel => 'Foto (opsional, maks 4)';

  @override
  String get jinyeCreatePhotoLoginHint => 'Masuk dulu untuk menambah foto';

  @override
  String get jinyeRecordSheetTitle => 'Rekam Jinye';

  @override
  String get jinyeRecordSheetSubtitle =>
      'Maksimal 60 detik. Caption teks bisa ditambahkan di form.';

  @override
  String get jinyeRecordSheetUse => 'Pakai rekaman';

  @override
  String get jinyeWaitUpload => 'Tunggu foto selesai diunggah dulu ya';

  @override
  String get jinyeComposeNeedContent =>
      'Isi teks, rekam suara, atau tambah foto dulu ya';

  @override
  String get jinyeAllImagesFailed => 'Semua foto gagal diunggah';

  @override
  String get jinyeAllImagesFailedBody =>
      'Kirim tanpa foto, atau coba unggah ulang.';

  @override
  String get jinyeSendWithoutImages => 'Kirim tanpa foto';

  @override
  String get jinyeStorageUnavailable =>
      'Penyimpanan foto sedang tidak tersedia';

  @override
  String get jinyeImageUploadFailed => 'Gagal mengunggah foto';

  @override
  String get jinyeSentAudioFailed =>
      'Jinye terkirim, tapi rekaman suara gagal dilampirkan';

  @override
  String get jinyePhotosPendingReview =>
      'Foto masih dicek sebelum tayang publik';

  @override
  String get jinyeCommentsTitle => 'Diskusi';

  @override
  String get jinyeCommentsLoadFailed => 'Gagal memuat balasan';

  @override
  String get jinyeCommentHint =>
      'Tulis balasan… Tap kata setelah kirim untuk taut lemma.';

  @override
  String get jinyeCommentSend => 'Kirim';

  @override
  String get jinyeCommentSending => 'Mengirim…';

  @override
  String get jinyeCommentSent => 'Balasan terkirim';

  @override
  String get jinyeCommentFailed => 'Gagal mengirim balasan';

  @override
  String jinyeReplyingTo(String name) {
    return 'Membalas $name';
  }

  @override
  String get reportJinyeAction => 'Laporke';

  @override
  String get reportJinyeTitle => 'Laporke Jinye';

  @override
  String get reportJinyeSubtitle =>
      'Laporanmu ditinjau tim Sambasku. Jinye tetap tayang sampai diputuskan.';

  @override
  String get reportJinyeInappropriate => 'Tidak pantas';

  @override
  String get reportJinyeSexual => 'Konten seksual';

  @override
  String get reportJinyeHarassment => 'Pelecehan atau perundungan';

  @override
  String get reportJinyeHateSpeech => 'Ujaran kebencian';

  @override
  String get reportJinyeSpam => 'Spam';

  @override
  String get reportJinyeOther => 'Lainnya';

  @override
  String get reportJinyeSent => 'Terima kasih, laporanmu sudah kami terima';

  @override
  String get reportJinyeLoginFirst => 'Masuk dulu ya untuk melaporkan Jinye';

  @override
  String get jinyeReportFailed => 'Gagal mengirim laporan';

  @override
  String get jinyeArchivedTitle => 'Arsip Jinye';

  @override
  String get jinyeArchivedEmpty => 'Belum ada Jinye di arsip';

  @override
  String get jinyeArchivedLoadFailed => 'Gagal memuat arsip Jinye';

  @override
  String get jinyePinAction => 'Sematkan di profil';

  @override
  String get jinyeUnpinAction => 'Lepas dari profil';

  @override
  String get jinyeArchiveAction => 'Arsipkan';

  @override
  String get jinyeUnarchiveAction => 'Pulihkan';

  @override
  String get jinyePinSuccess => 'Jinye disematkan di profil';

  @override
  String get jinyeUnpinSuccess => 'Pin Jinye dilepas';

  @override
  String get jinyeArchiveSuccess => 'Jinye diarsipkan';

  @override
  String get jinyeUnarchiveSuccess => 'Jinye dipulihkan';

  @override
  String get jinyeUnarchiveFailed => 'Gagal memulihkan Jinye';

  @override
  String get jinyeOwnerActionFailed => 'Gagal mengubah Jinye';

  @override
  String get jinyeLemmaLinkAction => 'Tautkan lemma';

  @override
  String get jinyeLemmaSelectSpanTitle => 'Pilih teks';

  @override
  String get jinyeLemmaSelectSpanHint =>
      'Ketuk kata. Ketuk lagi di kata lain untuk rentang.';

  @override
  String get jinyeLemmaSelectSpanEmpty => 'Tidak ada teks yang bisa ditautkan';

  @override
  String get jinyeLemmaSelectSpanContinue => 'Pilih lemma';

  @override
  String get jinyeLemmaPickWordTitle => 'Pilih lemma';

  @override
  String get jinyeLemmaPickWordIntro =>
      'Ketik kata Sambas yang sudah terverifikasi - hasil muncul otomatis.';

  @override
  String get jinyeLemmaPickWordHint => 'Cari kata Sambas…';

  @override
  String get jinyeLemmaPickWordEmptyHint => 'Ketik lemma untuk mencari';

  @override
  String get jinyeLemmaPickWordNoResult =>
      'Tidak ada kata terverifikasi yang cocok';

  @override
  String jinyeLemmaPickWordCount(int count) {
    return '$count hasil';
  }

  @override
  String get jinyeLemmaLinkSuccess => 'Lemma ditautkan';

  @override
  String get jinyeLemmaLinkFailed => 'Gagal menautkan lemma';

  @override
  String get jinyeLemmaOpenWord => 'Buka arti';

  @override
  String get jinyeLemmaProposeCorrection => 'Usulkan koreksi';

  @override
  String get jinyeLemmaDeleteLink => 'Hapus tautan';

  @override
  String get jinyeLemmaApproveCorrection => 'Setujui koreksi';

  @override
  String get jinyeLemmaRejectCorrection => 'Tolak koreksi';

  @override
  String get jinyeLemmaPendingCorrection => 'Koreksi menunggu tinjauan';

  @override
  String get jinyeLemmaCorrectionSuccess => 'Usulan koreksi terkirim';

  @override
  String get jinyeLemmaCorrectionFailed => 'Gagal mengusulkan koreksi';

  @override
  String get jinyeLemmaResolveSuccess => 'Koreksi diproses';

  @override
  String get jinyeLemmaResolveFailed => 'Gagal memproses koreksi';

  @override
  String get jinyeLemmaDeleteSuccess => 'Tautan lemma dihapus';

  @override
  String get jinyeLemmaDeleteFailed => 'Gagal menghapus tautan';

  @override
  String get jinyeWordMeaningLookupLabel => 'Arti (Sambas → Indonesia)';

  @override
  String get jinyeWordMeaningEmpty => 'Belum ada di kamus';

  @override
  String get jinyeWordMeaningLoadFailed => 'Gagal memuat makna';

  @override
  String get jinyeWordMeaningLinkAction => 'Hubungkan ke lemma';

  @override
  String get jinyeWordMeaningOpenLemma => 'Buka lemma';

  @override
  String get jinyeWordMeaningLoginFirst =>
      'Masuk dulu untuk mengusulkan atau menghubungkan lemma';

  @override
  String get jinyePromoteExampleAction => 'Jadikan contoh lemma';

  @override
  String get jinyePromoteWithAudio => 'Sertakan rekaman suara';

  @override
  String get jinyePromoteTextOnly => 'Teks saja';

  @override
  String get jinyePromoteSuccess => 'Usulan contoh terkirim';

  @override
  String get jinyePromoteFailed => 'Gagal mengajukan jadi contoh';

  @override
  String get jinyePromoteImageAction => 'Jadikan foto lemma';

  @override
  String get jinyePromoteImagePickTitle => 'Pilih foto';

  @override
  String get jinyePromoteImagePickConfirm => 'Lanjut pilih lemma';

  @override
  String get jinyePromoteImagePending =>
      'Foto terkirim, menunggu dicek verifikator ya';

  @override
  String get jinyePromoteImageDone => 'Foto sudah jadi foto lemma';

  @override
  String get jinyePromoteImageFailed => 'Gagal mengajukan jadi foto lemma';

  @override
  String get jinyePromoteImageSourceLabel => 'Foto dari Jinye';

  @override
  String get jinyeTranslateAction => 'Usul terjemahan';

  @override
  String get jinyeTranslateTitle => 'Terjemahan Indonesia';

  @override
  String get jinyeTranslateHint => 'Tulis arti dalam bahasa Indonesia…';

  @override
  String get jinyeTranslateSubmit => 'Kirim usulan';

  @override
  String get jinyeTranslateSuccess => 'Usulan terjemahan terkirim';

  @override
  String get jinyeTranslateFailed => 'Gagal mengusulkan terjemahan';

  @override
  String get jinyeTranslateReviewAction => 'Tinjau usulan terjemahan';

  @override
  String get jinyeTranslateReviewTitle => 'Usulan terjemahan';

  @override
  String get jinyeTranslateReviewEmpty => 'Belum ada usulan di filter ini';

  @override
  String get jinyeTranslateReviewLoadFailed => 'Gagal memuat usulan terjemahan';

  @override
  String jinyeTranslateReviewSourceId(String id) {
    return 'Jinye $id';
  }

  @override
  String get jinyeTranslateReviewSourceLabel => 'Teks sumber';

  @override
  String get jinyeTranslateReviewBodyLabel => 'Terjemahan';

  @override
  String get jinyeTranslatePendingSection => 'Menunggu tinjauan';

  @override
  String get jinyeTranslateApproveAction => 'Terima';

  @override
  String get jinyeTranslateRejectAction => 'Tolak';

  @override
  String get jinyeTranslateResolveApproved => 'Terjemahan diterima';

  @override
  String get jinyeTranslateResolveRejected => 'Terjemahan ditolak';

  @override
  String get jinyeTranslateResolveFailed => 'Gagal memproses terjemahan';

  @override
  String get jinyeTranslateStatusPending => 'Menunggu';

  @override
  String get jinyeTranslateStatusAccepted => 'Diterima';

  @override
  String get jinyeTranslateStatusRejected => 'Ditolak';

  @override
  String get jinyeEditAction => 'Sunting';

  @override
  String get jinyeEditTitle => 'Sunting Jinye';

  @override
  String get jinyeEditSave => 'Simpan';

  @override
  String get jinyeEditSuccess => 'Jinye diperbarui';

  @override
  String get jinyeEditFailed => 'Gagal menyunting Jinye';

  @override
  String get jinyeEditHistoryTitle => 'Riwayat sunting';

  @override
  String get jinyeEditHistoryFailed => 'Gagal memuat riwayat sunting';

  @override
  String get jinyeRepostAction => 'Bagikan ulang';

  @override
  String get jinyeUnrepostAction => 'Batalkan bagikan ulang';

  @override
  String get jinyeRepostSuccess => 'Jinye dibagikan ulang';

  @override
  String get jinyeUnrepostSuccess => 'Bagikan ulang dibatalkan';

  @override
  String get jinyeRepostFailed => 'Gagal membagikan ulang';

  @override
  String get jinyeQuoteAction => 'Kutip';

  @override
  String get jinyeQuoteTitle => 'Kutip Jinye';

  @override
  String get jinyeQuoteHint => 'Tulis kutipanmu…';

  @override
  String get jinyeQuoteSubmit => 'Kirim kutipan';

  @override
  String get jinyeQuoteSuccess => 'Kutipan terkirim';

  @override
  String get jinyeQuoteFailed => 'Gagal mengutip Jinye';

  @override
  String get jinyeRepostLabel => 'Membagikan ulang';

  @override
  String get jinyeOpenOriginal => 'Buka Jinye asli';

  @override
  String get jinyeUsedInWordTitle => 'Dipakai di Jinye';

  @override
  String get jinyeCreateChipAudio => 'Suara';

  @override
  String jinyeCreateChipAudioReady(int seconds) {
    return 'Suara · $seconds dtk';
  }

  @override
  String get jinyeCreateChipPhoto => 'Foto';

  @override
  String jinyeCreateChipPhotoCount(int count) {
    return 'Foto · $count';
  }

  @override
  String get eventAllPhotos => 'Lihat semua foto & unggah';

  @override
  String get eventDetailAddressLabel => 'Alamat';

  @override
  String get eventDetailOrganizerLabel => 'Penyelenggara';

  @override
  String get eventGoingActionPlan => 'Berencana hadir';

  @override
  String get eventGoingCancelPlan => 'Batal rencana';

  @override
  String eventGoingCountPlan(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString orang berencana hadir';
  }

  @override
  String get eventGoingActionAttend => 'Hadir';

  @override
  String get eventGoingCancelAttend => 'Batal hadir';

  @override
  String eventGoingCountAttend(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString orang hadir';
  }

  @override
  String get placeVisitAction => 'Pernah singgah';

  @override
  String get placeVisitCancel => 'Batal singgah';

  @override
  String placeVisitCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString orang pernah singgah';
  }

  @override
  String get usahaVisitAction => 'Pernah bertransaksi';

  @override
  String get usahaVisitCancel => 'Batal transaksi';

  @override
  String usahaVisitCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString orang pernah bertransaksi';
  }

  @override
  String get placeCommentsTitle => 'Komentar';

  @override
  String get placeCommentsEmpty => 'Belum ada komentar. Jadi yang pertama ya.';

  @override
  String get placeCommentHint => 'Tulis komentar tentang tempat ini';

  @override
  String get usahaCommentsTitle => 'Komentar';

  @override
  String get usahaCommentsEmpty => 'Belum ada komentar. Jadi yang pertama ya.';

  @override
  String get usahaCommentHint => 'Tulis komentar tentang usaha ini';

  @override
  String get cuisineCommentsTitle => 'Komentar';

  @override
  String get cuisineCommentsEmpty =>
      'Belum ada komentar. Jadi yang pertama ya.';

  @override
  String get cuisineCommentHint => 'Tulis komentar tentang kuliner ini';

  @override
  String get eventCommentsTitle => 'Komentar';

  @override
  String get eventCommentsEmpty => 'Belum ada komentar. Jadi yang pertama ya.';

  @override
  String get eventCommentHint => 'Tulis komentar tentang acara ini';

  @override
  String get karyaCommentsTitle => 'Komentar';

  @override
  String get karyaCommentsEmpty => 'Belum ada komentar. Jadi yang pertama ya.';

  @override
  String get karyaCommentHint => 'Tulis komentar';

  @override
  String get photoCommentsTitle => 'Komentar foto';

  @override
  String get photoCommentsEmpty =>
      'Belum ada komentar di foto ini. Jadi yang pertama ya.';

  @override
  String get photoCommentHint => 'Tulis komentar tentang foto ini';

  @override
  String get photoCommentsOpen => 'Buka komentar foto';

  @override
  String get photoCommentsAction => 'Komentari';

  @override
  String photoCommentsCount(String count) {
    return '$count komentar';
  }

  @override
  String get photoLoveLoginTitle => 'Masuk dulu ya';

  @override
  String get photoLoveLoginBody => 'Masuk dulu untuk menyukai foto ini.';

  @override
  String get photoLoveToggleFailed => 'Gagal memperbarui suka. Coba lagi ya.';

  @override
  String get photoLoveAction => 'Suka';

  @override
  String photoLoveCount(String count) {
    return '$count suka';
  }

  @override
  String photoLoveSemantics(String count, String loved) {
    return 'Suka foto: $count, kamu menyukai: $loved';
  }

  @override
  String eventMorePhotos(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Lihat lainnya ($countString foto)';
  }

  @override
  String get eventPhotoSection => 'Foto';

  @override
  String get eventPhotoUploadFailed => 'Unggah foto gagal. Coba lagi.';

  @override
  String get eventPhotosAddTitle => 'Tambah Foto Acara';

  @override
  String get eventPhotosEmpty => 'Belum ada foto untuk acara ini.';

  @override
  String eventPhotosMaxInfo(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Maksimal $countString foto per kiriman.';
  }

  @override
  String get eventPhotosSubmit => 'Kirim';

  @override
  String get eventPhotosSubmitting => 'Mengirim...';

  @override
  String get eventPhotosTitle => 'Foto Acara';

  @override
  String get eventPhotosUpload => 'Unggah foto';

  @override
  String get layananSearchPlaceholder => 'Cari nama layanan atau kecamatan';

  @override
  String get eventPhotosSuccess => 'Foto acara berhasil ditambahkan.';

  @override
  String get discussionHubTitle => 'Diskusi';

  @override
  String get discussionTabRooms => 'Ruang Diskusi';

  @override
  String get discussionTabChat => 'Chat';

  @override
  String discussionTabChatWithCount(int count) {
    return 'Chat ($count)';
  }

  @override
  String get chatLoadFailed => 'Gagal memuat chat';

  @override
  String get chatRetry => 'Coba lagi';

  @override
  String get chatEmpty => 'Belum ada pesan';

  @override
  String get chatEmptyBody => 'Jadi yang pertama menyapa warga di sini.';

  @override
  String chatComposerCharCount(int current, int max) {
    return '$current/$max';
  }

  @override
  String get chatComposerHint => 'Tulis pesan…';

  @override
  String get chatSend => 'Kirim';

  @override
  String get chatPrivacyWarningTitle => 'Peringatan Privasi';

  @override
  String get chatPrivacyWarningBody =>
      'Ruang chat ini bersifat publik dan tidak dilengkapi enkripsi atau pengamanan khusus. Pastikan kamu tidak mengirimkan informasi pribadi, data sensitif, atau informasi penting lainnya.';

  @override
  String get chatPrivacyWarningDismiss => 'Tutup peringatan privasi';

  @override
  String get chatPrivacyWarningHint =>
      'Chat ini publik. Jangan kirim data pribadi.';

  @override
  String get chatLoginToSend => 'Masuk dulu untuk ikut chat ya.';

  @override
  String get chatTombstone => 'Pesan dihapus';

  @override
  String get chatEdited => 'disunting';

  @override
  String get chatScrollToLatest => 'Ke pesan terakhir';

  @override
  String get chatSearchTitle => 'Cari pesan';

  @override
  String get chatSearchHint => 'Ketik minimal 2 huruf…';

  @override
  String get chatSearchPrompt => 'Cari teks di chat publik. Minimal 2 huruf.';

  @override
  String get chatSearchEmpty => 'Tidak ada pesan yang cocok.';

  @override
  String get chatSearchLoadMore => 'Muat lagi';

  @override
  String get chatSearchAction => 'Cari pesan chat';

  @override
  String get chatSearchJumpFailed =>
      'Pesan itu tidak bisa dibuka sekarang. Coba lagi ya.';

  @override
  String chatNewMessages(int count) {
    return '$count chat baru';
  }

  @override
  String chatReplyBar(String username) {
    return 'Membalas @$username';
  }

  @override
  String get chatReplyCancelSemantics => 'Batalkan balasan';

  @override
  String get chatReplyJumpSemantics => 'Lihat pesan yang dibalas';

  @override
  String get chatReplyTargetMissing =>
      'Pesan itu belum ada di daftar. Gulir ke atas dulu.';

  @override
  String get chatDeleteConfirmTitle => 'Hapus pesan?';

  @override
  String get chatDeleteConfirmBody =>
      'Pesan akan diganti jadi \"Pesan dihapus\".';

  @override
  String get chatDeleteAction => 'Hapus';

  @override
  String get chatDeleteFailed => 'Gagal menghapus pesan';

  @override
  String get chatLongPressEdit => 'Sunting';

  @override
  String get chatLongPressEditHistory => 'Riwayat suntingan';

  @override
  String get chatEditBarTitle => 'Menyunting pesan';

  @override
  String get chatEditCancelSemantics => 'Batalkan sunting';

  @override
  String get chatEditSave => 'Simpan perubahan';

  @override
  String get chatEditSaved => 'Pesan disunting';

  @override
  String get chatEditFailed => 'Gagal menyunting pesan';

  @override
  String get chatEditHistoryTitle => 'Riwayat suntingan';

  @override
  String get chatEditHistoryFailed => 'Gagal memuat riwayat suntingan';

  @override
  String get chatSendFailed => 'Gagal mengirim pesan';

  @override
  String get chatVoiceSendFailed => 'Gagal mengirim voice note';

  @override
  String get chatRecordSheetTitle => 'Rekam voice note';

  @override
  String get chatRecordSheetSubtitle => 'Maksimal 60 detik.';

  @override
  String get chatRecordSheetSubmit => 'Kirim voice note';

  @override
  String get chatStickerSheetTitle => 'Pilih stiker';

  @override
  String get chatStickerSemantics => 'Stiker';

  @override
  String get stickerTabAll => 'Semua';

  @override
  String get stickerSearchHint => 'Cari id stiker';

  @override
  String get stickerSearchEmpty => 'Tidak ada stiker yang cocok';

  @override
  String get chatMicSemantics => 'Rekam suara';

  @override
  String get chatSending => 'Mengirim…';

  @override
  String get chatReplySnippetSticker => '[stiker]';

  @override
  String get chatReplySnippetVoice => '[voice note]';

  @override
  String get chatReplySnippetSystem => '[sistem]';

  @override
  String get chatLongPressReply => 'Balas';

  @override
  String get chatLongPressDelete => 'Hapus';

  @override
  String get chatLongPressCopy => 'Salin';

  @override
  String get chatMessageCopied => 'Pesan disalin';

  @override
  String get chatReactionLoginFirst => 'Masuk dulu untuk bereaksi';

  @override
  String get chatReactionFailed => 'Reaksi belum tersimpan, coba lagi';

  @override
  String get chatConnectionFailed => 'Koneksi terputus. Coba lagi ya.';

  @override
  String get chatServerTimeout => 'Server lambat merespons. Coba lagi ya.';

  @override
  String get settingsGroupExperiments => 'Eksperimen';

  @override
  String get settingsVoiceRoomOptIn => 'Voice room';

  @override
  String get settingsVoiceRoomOptInSubtitle =>
      'Gabung obrolan suara di tab Chat (experimental).';

  @override
  String voiceStripWatching(int count) {
    return '$count orang di voice room';
  }

  @override
  String get chatSwipeReplyHint => 'Geser untuk membalas';

  @override
  String get feedKindChat => 'Chat publik';

  @override
  String get feedCtaChat => 'Buka chat';

  @override
  String get voiceStripTitle => 'Voice room';

  @override
  String get voiceStripOptInHint =>
      'Voice room tersedia. Aktifkan di Pengaturan dulu.';

  @override
  String get voiceStripOpenSettings => 'Pengaturan';

  @override
  String voiceStripInRoom(int count) {
    return '$count di room';
  }

  @override
  String voiceStripHearing(String name) {
    return 'Suara: $name';
  }

  @override
  String get voiceStripMicSending => 'Mic mengirim';

  @override
  String get voiceStripIncomingHint => 'Ada suara masuk';

  @override
  String get voiceJoin => 'Gabung';

  @override
  String get voiceJoining => 'Menghubungkan…';

  @override
  String get voiceLeave => 'Keluar';

  @override
  String get voiceMute => 'Bisukan';

  @override
  String get voiceUnmute => 'Bunyikan';

  @override
  String get voiceJoinFailed => 'Gagal masuk voice room';

  @override
  String get voiceRoomDisabled => 'Voice room sedang dimatikan.';

  @override
  String get voiceUnavailable => 'Voice room belum siap. Coba lagi nanti ya.';

  @override
  String get voiceMicDenied => 'Izin mikrofon dibutuhkan untuk voice room.';

  @override
  String get voiceMuteToggleFailed =>
      'Mic tidak bisa diubah. Coba lagi sebentar ya.';

  @override
  String get voiceMiniBarOpenChat => 'Ketuk untuk buka Chat';

  @override
  String voiceParticipantsTitle(int count) {
    return 'Peserta voice ($count)';
  }

  @override
  String get voiceParticipantsEmpty => 'Belum ada peserta di room.';

  @override
  String voiceParticipantYou(String name) {
    return '$name (kamu)';
  }

  @override
  String get voiceParticipantSpeaking => 'Sedang bicara';

  @override
  String get voiceParticipantMuted => 'Mikrofon dimatikan';

  @override
  String get voiceParticipantListening => 'Mendengarkan';

  @override
  String get voiceShowParticipants => 'Lihat peserta';

  @override
  String get voiceStripExpand => 'Tampilkan semua peserta voice';

  @override
  String get voiceStripCollapse => 'Sembunyikan daftar peserta voice';

  @override
  String voiceAvatarSpeaking(String name) {
    return '$name sedang bicara';
  }

  @override
  String voiceAvatarJoined(String name) {
    return '$name baru bergabung';
  }

  @override
  String voiceAvatarMuted(String name) {
    return '$name, mikrofon dimatikan';
  }

  @override
  String voiceAvatarOpenProfile(String name) {
    return 'Buka profil $name';
  }

  @override
  String voiceAvatarOverflow(int count) {
    return '$count peserta lain di voice room';
  }

  @override
  String chatPresenceCount(int count) {
    return '$count orang di chat';
  }

  @override
  String get chatPresenceGuestName => 'Tamu';

  @override
  String get chatPingAction => 'Ping';

  @override
  String chatPingCooldown(String minutes, String seconds) {
    return '$minutes:$seconds';
  }

  @override
  String get chatPingSent => 'Ping terkirim';

  @override
  String get voiceRoomFull =>
      'Voice room penuh (maks 15 orang). Coba lagi nanti ya.';

  @override
  String get voiceAlreadyJoinedOtherDevice =>
      'Akun ini sudah gabung voice di device lain. Keluar dulu di device itu ya.';

  @override
  String get voiceDisconnected =>
      'Koneksi voice putus. Server lagi bermasalah - coba gabung lagi nanti ya.';

  @override
  String get voiceReconnecting => 'Menyambungkan ulang…';

  @override
  String get voiceConnectTimeout =>
      'Gagal terhubung ke voice server. Coba lagi nanti ya.';

  @override
  String get voiceWsFailed =>
      'Voice server tidak menerima koneksi WebSocket. Cek proxy/Cloudflare (Upgrade) di homelab.';

  @override
  String get chatPingCooldownTitle => 'Ping sedang cooldown';

  @override
  String chatPingCooldownBody(String clock) {
    return 'Ping baru saja dipakai. Coba lagi dalam $clock.';
  }

  @override
  String get chatPingCooldownSheetHint =>
      'Ping baru saja dipakai. Tunggu timer habis, lalu coba lagi.';

  @override
  String get chatPingCooldownReady => 'Ping siap dipakai lagi';

  @override
  String get chatPingCooldownBodyGeneric =>
      'Ping baru saja dipakai. Tunggu sebentar lalu coba lagi ya.';

  @override
  String chatPingCooldownSemantics(String clock) {
    return 'Ping cooldown $clock';
  }

  @override
  String get chatSystemVoiceJoinAction => 'bergabung';

  @override
  String get chatSystemVoiceLeaveAction => 'keluar';

  @override
  String chatPingSystemLine(String name) {
    return '$name : PING!!!';
  }

  @override
  String chatTypingOne(String name) {
    return '$name mengetik…';
  }

  @override
  String chatTypingTwo(String a, String b) {
    return '$a dan $b mengetik…';
  }

  @override
  String chatTypingMany(int count) {
    return '$count mengetik…';
  }

  @override
  String get usahaSponsorBadge => 'Sponsor';

  @override
  String usahaSponsorBadgeTier(String tier) {
    return 'Sponsor $tier';
  }

  @override
  String get usahaSponsorTierPerak => 'Perak';

  @override
  String get usahaSponsorTierEmas => 'Emas';

  @override
  String get usahaSponsorTierIntan => 'Intan';

  @override
  String get usahaSponsorTierMustika => 'Mustika';

  @override
  String get periksaKataVoted => 'Voting kamu sudah tercatat';

  @override
  String voteTrustProgressDetailNeedUp(
    int need,
    String netLabel,
    int unique,
    int threshold,
  ) {
    return 'Butuh +$need poin lagi · net $netLabel · $unique/$threshold pemilih';
  }

  @override
  String voteTrustProgressDetailNeedDown(
    int need,
    String netLabel,
    int unique,
    int threshold,
  ) {
    return 'Butuh -$need poin lagi ke penolakan · net $netLabel · $unique/$threshold pemilih';
  }

  @override
  String voteTrustProgressDetailNeedVoters(
    int need,
    int unique,
    int threshold,
  ) {
    return 'Net sudah cukup · butuh $need pemilih lagi ($unique/$threshold)';
  }

  @override
  String get dictCommunityVoteFooterTitle => 'Bantu periksa makna kata ini';

  @override
  String get periksaKataUnvoteTitle => 'Batalkan vote?';

  @override
  String get periksaKataUnvoteBody =>
      'Vote kamu akan dihapus dari riwayat pemeriksaan untuk kata ini.';

  @override
  String get periksaKataUnvoteConfirm => 'Batalkan vote';

  @override
  String get periksaKataVoteLockedMeta =>
      'Tidak bisa diubah - makna sudah selesai dicek';

  @override
  String get periksaKataVoteLockedTitle => 'Vote tidak bisa diubah';

  @override
  String get periksaKataVoteLockedBody =>
      'Makna ini sudah terverifikasi atau ditolak. Vote lama kamu tetap tercatat dan tidak bisa dibatalkan atau diganti.';

  @override
  String get periksaKataPriorVoteMeta =>
      'Vote sebelumnya masih aktif - tap tombol yang sama untuk batal';

  @override
  String get periksaKataUnvoteDone => 'Vote dibatalkan';

  @override
  String get dictCommunityVoteOpenPeriksa => 'Buka Periksa Kata';

  @override
  String get dictCommunityVoteNoPendingBody =>
      'Makna menunggu tidak tampil di sini. Lanjut di Periksa Kata untuk vote.';

  @override
  String get expHistoryTitle => 'Riwayat EXP';

  @override
  String get expHistorySubtitle =>
      'Pergerakan poin mingguan dan snapshot EXP akun.';

  @override
  String get expHistoryEmpty => 'Belum ade riwayat mingguan yang tacatat.';

  @override
  String expHistoryWeeklyPoints(String points) {
    return '+$points poin minggu situk';
  }

  @override
  String expHistoryWeekEndXp(int xp) {
    return 'EXP akumulasi: $xp';
  }

  @override
  String expHistoryBreakdown(int submitted, int approved, int verif) {
    return '+$submitted usul · +$approved acc · +$verif verif';
  }

  @override
  String get expHistoryViewAll => 'Lihat Riwayat EXP';

  @override
  String get balehoBookPhoneLabel => 'No. HP / WhatsApp';

  @override
  String get balehoBookPhoneHint => 'Untuk konfirmasi pembayaran';

  @override
  String get balehoValidationPhone =>
      'Isi nomor HP/WA format internasional 62… atau 60…';

  @override
  String get balehoStartDateLabel => 'Tanggal mulai tayang';

  @override
  String get balehoEndDateLabel => 'Tanggal berakhir tayang';

  @override
  String balehoDurationDaysCount(int days) {
    return 'Durasi: $days hari';
  }

  @override
  String get jinyeCommentLemmaHint =>
      'Setelah kirim, tap kata di komentar untuk tautkan ke kamus.';

  @override
  String get discussionReplyLemmaHint =>
      'Tap kata di balasan untuk tautkan ke kamus.';

  @override
  String get communityCategoryAll => 'Semua';

  @override
  String get communityCategorySeni => 'Seni & Budaya';

  @override
  String get communityCategoryBahasa => 'Bahasa';

  @override
  String get communityCategoryPendidikan => 'Pendidikan';

  @override
  String get communityCategoryUkm => 'UKM';

  @override
  String get communityCategoryLain => 'Lainnya';

  @override
  String get communitySearchHint => 'Cari nama komunitas…';

  @override
  String get communityOrgEmpty => 'Belum ada komunitas terdaftar';

  @override
  String get communityOrgEmptyHint =>
      'Punya komunitas atau tahu komunitas di Sambas? Boleh kamu usulkan.';

  @override
  String get communityOrgEmptyQuery => 'Belum ada komunitas yang cocok';

  @override
  String get communityOrgEmptyQueryHint => 'Coba kata atau kategori lain ya.';

  @override
  String get communityLoadFailedBody => 'Periksa koneksi lalu coba lagi.';

  @override
  String get communityOrgContact => 'Hubungi';

  @override
  String get communityContributeTitle => 'Usul Komunitas';

  @override
  String get communityContributeName => 'Nama Komunitas';

  @override
  String get communityContributeNameHint => 'cth: Komunitas Melayu Sambas';

  @override
  String get communityContributeNameRequired =>
      'Nama komunitas minimal 2 huruf ya';

  @override
  String get communityContributeLogoHint => 'Logo (opsional, menyusul)';

  @override
  String get communityContributeNote =>
      'Usulanmu akan ditinjau tim sebelum tampil di daftar komunitas.';

  @override
  String get communityContributeSubmit => 'Kirim Usulan';

  @override
  String get communityProposalsTitle => 'Usulan Saya';

  @override
  String get communityProposalsLoginGate =>
      'Masuk dulu untuk lihat usulan komunitasmu';

  @override
  String get communityProposalsEmpty => 'Belum ada usulan komunitas';

  @override
  String get communityProposalsEmptyHint =>
      'Usulan yang kamu kirim akan tampil di sini setelah ditinjau.';

  @override
  String get communityProposalsEmptyCta => 'Usul Komunitas';

  @override
  String get communityContributeSuccess => 'Usulan terkirim, terima kasih!';

  @override
  String get communityBadgeOfficialPartner => 'Mitra Resmi';

  @override
  String get communityDetailCategory => 'Kategori';

  @override
  String get communityDetailDistrict => 'Kecamatan';

  @override
  String get communityListSubtitle =>
      'Komunitas, organisasi, dan perkumpulan di Sambas';

  @override
  String get communityHeroSemantics =>
      'Ilustrasi warga berkumpul di komunitas Sambas';

  @override
  String get communityFeaturedSection => 'Sorotan';

  @override
  String get communityContributeCategory => 'Kategori';

  @override
  String get communityContributeDesc => 'Deskripsi';

  @override
  String get communityContributeDescHint =>
      'Ceritakan singkat tentang komunitas ini';

  @override
  String get communityContributeDescRequired => 'Deskripsi minimal 10 huruf ya';

  @override
  String get communityContributePickLogo => 'Ganti Logo';

  @override
  String get communityLoadFailed => 'Komunitas belum bisa dimuat. Coba lagi ya';

  @override
  String get communitySaveFailed =>
      'Usulan komunitas belum bisa disimpan. Coba lagi ya';

  @override
  String get communityUploadLogoFailed =>
      'Logo belum bisa diunggah. Coba pilih gambar lain ya';

  @override
  String get communityContributeFailed => 'Usulan belum terkirim';

  @override
  String get communityContributeSubmitting => 'Mengirim usulan';

  @override
  String get communityContributeLoginGate =>
      'Masuk dulu untuk mengusulkan komunitas';

  @override
  String get communityProposalsLoadFailed =>
      'Usulan komunitasmu belum bisa dimuat. Coba lagi ya';

  @override
  String get communityProposalCancelTitle => 'Batalkan usulan ini?';

  @override
  String get communityProposalCancelBody =>
      'Usulan yang dibatalkan tidak akan masuk antrean tinjauan tim.';

  @override
  String get communityProposalCancelAction => 'Batalkan';

  @override
  String get communityProposalCancelKeepTitle => 'Biarkan tetap antre';

  @override
  String get communityProposalCancelKeepAction => 'Tidak jadi';

  @override
  String get communityProposalCancelFailed => 'Usulan belum bisa dibatalkan';

  @override
  String get communityProposalStatusPending => 'Menunggu';

  @override
  String get communityProposalStatusApproved => 'Disetujui';

  @override
  String get communityProposalStatusRejected => 'Ditolak';

  @override
  String get communityProposalStatusCancelled => 'Dibatalkan';

  @override
  String get balehoPointsGuideExampleIntro =>
      'Ini simulasi sederhana: kamu bantu lengkapi kamus selama satu minggu.';

  @override
  String get balehoPointsGuideExampleLine1 => 'Kamu mengusulkan 1 kata baru';

  @override
  String get balehoPointsGuideExampleLine1Detail =>
      'Begitu dikirim, poin usul langsung masuk.';

  @override
  String get balehoPointsGuideExampleLine2 =>
      'Usulan kata itu disetujui verifikator';

  @override
  String get balehoPointsGuideExampleLine2Detail =>
      'Kamu dapat bonus karena usulan kamu lolos.';

  @override
  String get balehoPointsGuideExampleLine3 =>
      'Kamu mengusulkan 1 perbaikan makna kata';

  @override
  String get balehoPointsGuideExampleLine3Detail =>
      'Poin usul perbaikan masuk saat dikirim.';

  @override
  String get balehoPointsGuideExampleLine4 =>
      'Kamu memverifikasi 2 usulan orang lain';

  @override
  String get balehoPointsGuideExampleLine4Detail =>
      'Setiap keputusan verifikasi = 2 poin (bukan usulan sendiri).';

  @override
  String balehoPointsGuideExampleSubtotalWords(String subtotal) {
    return 'Dari usul kamu (kata baru, bonus, perbaikan): $subtotal poin';
  }

  @override
  String balehoPointsGuideExampleSubtotalVerify(String subtotal, int count) {
    return 'Dari verifikasi: $subtotal poin ($count × 2)';
  }

  @override
  String get balehoPointsGuideExampleTotalLabel => 'Total poin minggu ini';

  @override
  String balehoPointsGuideExampleTotal(String total) {
    return '$total poin';
  }

  @override
  String get lemmaMergeCancel => 'Batal';

  @override
  String get lemmaMergeContinue => 'Lanjut';

  @override
  String lemmaMergeSelectedCount(int count) {
    return '$count terpilih';
  }

  @override
  String get lemmaMergeSheetTitle => 'Gabung kata';

  @override
  String get lemmaMergePickPrimary =>
      'Pilih lemma utama. Sisanya jadi variasi penulisan.';

  @override
  String get lemmaMergeReasonHint => 'Kenapa ini satu kata?';

  @override
  String get lemmaMergeReasonTooShort => 'Alasan min 10 karakter';

  @override
  String get lemmaMergeSubmit => 'Kirim';

  @override
  String get lemmaMergeSubmitting => 'Mengirim...';

  @override
  String get lemmaMergeNeedLogin => 'Login dulu untuk gabung kata.';

  @override
  String lemmaMergeHoldHint(String lemma) {
    return 'Tahan untuk gabung: $lemma';
  }

  @override
  String get stickerTabFavorites => 'Favorit';

  @override
  String get stickerTabMine => 'Milikku';

  @override
  String get stickerFavoritesEmpty =>
      'Belum ada stiker favorit. Ketuk stiker di chat atau komentar untuk menambahkannya.';

  @override
  String get stickerFavoritesLoginHint =>
      'Masuk dulu untuk menyimpan dan melihat stiker favorit kamu.';

  @override
  String get stickerMineEmpty =>
      'Belum ada stiker buatan kamu. Buat stiker sendiri dari galeri.';

  @override
  String get stickerMineLoginHint =>
      'Masuk dulu untuk membuat dan mengelola stiker buatan kamu.';

  @override
  String get stickerAddToFavorites => 'Tambah ke favorit';

  @override
  String get stickerRemoveFromFavorites => 'Hapus dari favorit';

  @override
  String get stickerAddedToFavorites => 'Stiker ditambahkan ke favorit';

  @override
  String get stickerRemovedFromFavorites => 'Stiker dihapus dari favorit';

  @override
  String get stickerFavoriteLimitReached =>
      'Favorit stiker kamu sudah penuh (maksimal 50). Hapus beberapa dulu ya.';

  @override
  String get stickerFavoriteActionFailed =>
      'Gagal memperbarui favorit stiker. Coba lagi ya.';

  @override
  String get stickerSendNow => 'Kirim stiker ini';

  @override
  String get stickerCreateButton => 'Buat stiker';

  @override
  String get stickerCreateTitle => 'Buat stiker sendiri';

  @override
  String get stickerCreateSubtitle =>
      'Hanya tampil di deck kamu. Pengguna lain bisa memfavoritkannya saat kamu kirim.';

  @override
  String get stickerCreatePickImage => 'Pilih gambar atau GIF';

  @override
  String get stickerCreateChangeImage => 'Ganti gambar';

  @override
  String get stickerCreateNameLabel => 'Nama stiker (opsional)';

  @override
  String get stickerCreateNameHint => 'Contoh: Kopi pagi';

  @override
  String get stickerCreateSubmit => 'Simpan stiker';

  @override
  String get stickerCreateSubmitting => 'Menyimpan...';

  @override
  String get stickerCreateSuccess => 'Stiker kamu berhasil dibuat';

  @override
  String get stickerCreateImageRequired => 'Pilih gambar atau GIF dulu ya';

  @override
  String get stickerCreateGifTooLarge => 'Ukuran GIF maksimal 2 MB';

  @override
  String get stickerTextButton => 'Tambahkan teks';

  @override
  String get stickerTextEditorTitle => 'Tambahkan teks';

  @override
  String get stickerTextTopLabel => 'Teks atas';

  @override
  String get stickerTextBottomLabel => 'Teks bawah';

  @override
  String get stickerTextTabTop => 'Atas';

  @override
  String get stickerTextTabBottom => 'Bawah';

  @override
  String get stickerTextAlignLeft => 'Rata kiri';

  @override
  String get stickerTextAlignCenter => 'Rata tengah';

  @override
  String get stickerTextAlignRight => 'Rata kanan';

  @override
  String get stickerTextInputHint => 'Kosongkan kalau tidak perlu';

  @override
  String get stickerTextApply => 'Pakai teks';

  @override
  String get stickerTextColorLabel => 'Warna teks';

  @override
  String get stickerTextBorderColorLabel => 'Warna border';

  @override
  String get stickerTextColorWhite => 'Putih';

  @override
  String get stickerTextColorBlack => 'Hitam';

  @override
  String get stickerTextColorYellow => 'Kuning';

  @override
  String get stickerTextColorRed => 'Merah';

  @override
  String get stickerTextColorBlue => 'Biru';

  @override
  String get stickerTextColorCustom => 'Warna lain';

  @override
  String get stickerTextColorPickerArea => 'Saturasi dan kecerahan';

  @override
  String get stickerTextColorPickerHue => 'Corak warna';

  @override
  String get stickerTextFontSizeLabel => 'Ukuran huruf';

  @override
  String get stickerTextVerticalPositionLabel => 'Posisi vertikal';

  @override
  String get stickerCreateLimitReached =>
      'Custom stiker kamu sudah penuh (maksimal 20). Hapus stiker lama dulu ya.';

  @override
  String get stickerCreateFailed => 'Gagal membuat stiker. Coba lagi ya.';

  @override
  String get stickerDeleteMineTitle => 'Hapus stiker ini?';

  @override
  String get stickerDeleteMineBody =>
      'Stiker akan dihapus dari deck kamu dan tidak bisa dikirim lagi.';

  @override
  String get stickerDeleteMineConfirm => 'Hapus stiker';

  @override
  String get stickerDeleteMineSuccess => 'Stiker berhasil dihapus';

  @override
  String get stickerDeleteMineFailed => 'Gagal menghapus stiker. Coba lagi ya.';

  @override
  String get stickerCustomBadge => 'Custom';

  @override
  String get stickerLoginAction => 'Masuk';

  @override
  String get dictAddMeaningCta => 'Usulkan makna baru';

  @override
  String get dictMeaningsSection => 'Makna';

  @override
  String dictMeaningsSectionCount(int count) {
    return 'Makna ($count)';
  }

  @override
  String get historyLoadMore => 'Muat lebih banyak';

  @override
  String historyShowMoreChanges(int count) {
    return 'Lihat $count perubahan lain';
  }

  @override
  String get historyShowLess => 'Tampilkan lebih sedikit';

  @override
  String historySuggestedBy(String name) {
    return 'Usulan dari $name';
  }

  @override
  String historyReasonLine(String reason) {
    return 'Alasan: $reason';
  }

  @override
  String historyReviewerNoteLine(String note) {
    return 'Catatan reviewer: $note';
  }

  @override
  String get historyEntityNotFound => 'Data tidak ditemukan';

  @override
  String get historyEmptyHintEntity =>
      'Perubahan yang terjadi mulai sekarang akan muncul di sini.';

  @override
  String get historyLabelBefore => 'Sebelum';

  @override
  String get historyLabelAfter => 'Sesudah';

  @override
  String get historyBadgeAdded => 'Ditambahkan';

  @override
  String get historyBadgeRemoved => 'Dihapus';

  @override
  String get historyFieldUsageLabels => 'Label penggunaan';

  @override
  String get historyFieldGroups => 'Kelompok makna';

  @override
  String get historyFieldCreatedWords => 'Kata baru';

  @override
  String get historyExpandText => 'Selengkapnya';

  @override
  String get historyCollapseText => 'Ringkas';

  @override
  String get placeHistoryBody =>
      'Lihat apa saja yang berubah di data wisata ini.';

  @override
  String get cuisineHistoryBody =>
      'Lihat apa saja yang berubah di data kuliner ini.';

  @override
  String get usahaHistoryBody =>
      'Lihat apa saja yang berubah di data usaha ini.';

  @override
  String get eventHistoryBody =>
      'Lihat apa saja yang berubah di data acara ini.';

  @override
  String get karyaHistoryBody =>
      'Lihat apa saja yang berubah di data karya ini.';

  @override
  String get layananHistoryBody =>
      'Lihat apa saja yang berubah di data layanan ini.';

  @override
  String get communityHistoryBody =>
      'Lihat apa saja yang berubah di data komunitas ini.';

  @override
  String get periksaKataGuideOpenTooltip => 'Panduan Periksa Kata';

  @override
  String get periksaKataGuideTitle => 'Cara kerja Periksa Kata';

  @override
  String get periksaKataGuideHeroTitle => 'Jaga mutu kamus bersama';

  @override
  String get periksaKataGuideHeroBody =>
      'Cara kerja Periksa Kata dan simulasi Voting Warga.';

  @override
  String get periksaKataGuideHeroSemantics =>
      'Ilustrasi warga memeriksa makna bersama';

  @override
  String get periksaKataGuideStepsTitle => 'Cara memeriksa kata';

  @override
  String get periksaKataGuideStep1Title => 'Baca makna secara utuh';

  @override
  String get periksaKataGuideStep1Body =>
      'Cek lemma, terjemahan, dan definisinya. Ketuk kartu untuk melihat detail kata.';

  @override
  String get periksaKataGuideStep2Title => 'Beri voting';

  @override
  String get periksaKataGuideStep2Body =>
      'Pilih Sudah pas atau Perlu dicek ulang. Satu akun satu voting - ketuk lagi untuk batal.';

  @override
  String get periksaKataGuideStep3Title => 'Lewati jika ragu';

  @override
  String get periksaKataGuideStep3Body =>
      'Geser kartu ke kiri untuk melewati tanpa memilih.';

  @override
  String get periksaKataGuideRulesTitle => 'Aturan keputusan';

  @override
  String get periksaKataGuideRuleVerifyTitle => 'Terverifikasi otomatis';

  @override
  String get periksaKataGuideRuleVerifyBody =>
      'Selisih voting Sudah pas minimal +5 dari sedikitnya 5 pemilih.';

  @override
  String get periksaKataGuideRuleRejectTitle => 'Ditolak otomatis';

  @override
  String get periksaKataGuideRuleRejectBody =>
      'Selisih voting Perlu dicek ulang minimal -5 dari sedikitnya 5 pemilih.';

  @override
  String get periksaKataGuideRuleWaitTitle => 'Tetap menunggu';

  @override
  String get periksaKataGuideRuleWaitBody =>
      'Pemilih < 5 atau selisih -4 sampai +4. Voting terbanyak tampil teratas agar cepat selesai.';

  @override
  String get periksaKataGuideSimTitle => 'Simulasi Voting Warga';

  @override
  String get periksaKataGuideSimBody =>
      'Ketuk kartu atau tombol di bawah untuk lihat perubahan status di ambang +5 / -5. Tidak mengubah data asli.';

  @override
  String get periksaKataGuideSimAgree => '+1 Sudah pas';

  @override
  String get periksaKataGuideSimDisagree => '+1 Perlu dicek ulang';

  @override
  String get periksaKataGuideSimReset => 'Ulangi simulasi';

  @override
  String get periksaKataGuideSimVerified => 'Terverifikasi otomatis';

  @override
  String get periksaKataGuideSimRejected => 'Ditolak otomatis';

  @override
  String periksaKataGuideSimWaiting(int voters, int threshold, int net) {
    return 'Masih menunggu. $voters pemilih, selisih $net. Ambang +$threshold atau -$threshold.';
  }

  @override
  String get periksaKataGuideBannerText =>
      'Pahami cara kerja & coba simulasi voting';

  @override
  String get periksaKataGuideBannerAction => 'Lihat panduan';

  @override
  String get periksaKataGuideBannerDismiss => 'Tutup';

  @override
  String get periksaKataGuideSampleLemma => 'lestari';

  @override
  String get periksaKataGuideSampleTranslation => 'sustainable';

  @override
  String get periksaKataGuideSampleDefinition =>
      'tetap terjaga dan bisa bertahan lama';

  @override
  String get periksaKataGuideIntro =>
      'Setiap kosakata atau makna dari usulan warga akan masuk ke area voting terlebih dahulu sebelum terverifikasi. Lewat voting bersama, makna yang tepat segera disahkan dan yang keliru cepat tersaring.';

  @override
  String get exploreFeedbackCtaTitle => 'Punya kritik atau saran?';

  @override
  String get exploreFeedbackCtaSubtitle =>
      'Bantu kami membuat pengalaman menggunakan SambasKu jadi lebih nyaman untukmu!';

  @override
  String get feedbackTitle => 'Kritik & Saran';

  @override
  String get feedbackHeroSemantics =>
      'Ilustrasi kirim kritik dan saran untuk SambasKu';

  @override
  String get feedbackIntro =>
      'Punya ide fitur, masukan, atau hal yang kurang pas? Ceritakan di sini ya.';

  @override
  String get feedbackGuestAnonymous => 'Masukan kamu dikirim sebagai Anonim';

  @override
  String get feedbackGuestLoginHint =>
      'Login kalau mau melampirkan gambar pendukung';

  @override
  String get feedbackDescriptionLabel => 'Kritik atau saran';

  @override
  String get feedbackDescriptionHint =>
      'Tulis ide, saran perbaikan, atau hal yang kamu harapkan di SambasKu';

  @override
  String get feedbackSubmit => 'Kirim Masukan';

  @override
  String get feedbackSubmitting => 'Mengirim...';

  @override
  String get feedbackThanks => 'Terima kasih, masukan kamu sudah kami terima';

  @override
  String get feedKindTujuman => 'Tujuman';

  @override
  String get feedCtaPlayTujuman => 'Lihat Tujuman';

  @override
  String get feedKindBejelujor => 'Silsilah';

  @override
  String get feedCtaSeeBejelujor => 'Lihat silsilah';

  @override
  String get feedKindAvatarUpdate => 'Foto profil';

  @override
  String get profileAvatarVisibilitySheetTitle => 'Tampilkan di feed publik?';

  @override
  String get profileAvatarVisibilitySheetSubtitle =>
      'Jika dimatikan, riwayat ubah foto profil ini hanya terlihat olehmu.';

  @override
  String get profileAvatarVisibilityPublicSwitch => 'Tampilkan di feed publik';

  @override
  String get profileAvatarVisibilitySaveCta => 'Simpan foto';

  @override
  String get profileAvatarVisibilityOwnerOnlyBadge => 'Hanya saya';

  @override
  String get profileAvatarVisibilityActionTitle =>
      'Visibilitas riwayat foto profil';

  @override
  String get profileAvatarVisibilityHideAction => 'Sembunyikan dari publik';

  @override
  String get profileAvatarVisibilityShowAction => 'Tampilkan ke publik';

  @override
  String get profileAvatarVisibilityUpdatedPublic =>
      'Riwayat foto profil ditampilkan ke publik';

  @override
  String get profileAvatarVisibilityUpdatedPrivate =>
      'Riwayat foto profil disembunyikan dari publik';

  @override
  String get profileAvatarVisibilityUpdateFailed =>
      'Gagal mengubah visibilitas. Coba lagi ya.';

  @override
  String get layananFormDescription => 'Deskripsi lengkap (opsional)';

  @override
  String get layananFormDescriptionHint =>
      'Tulis informasi lengkap layanan, jam operasional, atau syarat layanan';

  @override
  String get karyaFormDescription => 'Deskripsi (opsional)';

  @override
  String get karyaFormDescriptionHint =>
      'Ceritakan latar belakang, sinopsis, atau catatan karya ini';

  @override
  String get culinaryFormIngredientsMdHint =>
      'Tulis daftar bahan dalam format Markdown (mis. - Ketan)';

  @override
  String get contentReportTitle => 'Laporkan konten';

  @override
  String get contentReportSubtitle =>
      'Laporanmu ditinjau tim Sambasku. Konten tetap tayang sampai diputuskan.';

  @override
  String get contentReportInappropriate => 'Tidak pantas';

  @override
  String get contentReportSexual => 'Konten seksual';

  @override
  String get contentReportHarassment => 'Pelecehan atau perundungan';

  @override
  String get contentReportHateSpeech => 'Ujaran kebencian';

  @override
  String get contentReportSpam => 'Spam';

  @override
  String get contentReportOther => 'Lainnya';

  @override
  String get contentReportSent => 'Terima kasih, laporanmu sudah kami terima';

  @override
  String get contentReportLoginFirst => 'Masuk dulu ya untuk melaporkan konten';

  @override
  String get contentReportFailed => 'Gagal mengirim laporan';

  @override
  String get contentReportAction => 'Laporkan';

  @override
  String get profileSafetyMenuSemantics => 'Laporkan, blokir, dan lainnya';

  @override
  String get userBlockConfirmTitle => 'Blokir pengguna?';

  @override
  String userBlockConfirmBody(String name) {
    return '$name tidak lagi muncul di feed dan notifikasi kamu. Mereka tidak diberi tahu.';
  }

  @override
  String get userBlockConfirmAction => 'Blokir';

  @override
  String get userBlockSent => 'Pengguna diblokir';

  @override
  String get userBlockLoginFirst => 'Masuk dulu ya untuk memblokir pengguna';

  @override
  String get userBlockSelfDenied => 'Kamu tidak bisa memblokir akun sendiri';

  @override
  String get userBlockFailed => 'Gagal memblokir pengguna';

  @override
  String get userUnblockFailed => 'Gagal membuka blokir';

  @override
  String get userBlockListFailed => 'Gagal memuat daftar blokir';

  @override
  String get userBlockAction => 'Blokir';

  @override
  String get settingsBlockedUsers => 'Pengguna diblokir';

  @override
  String get settingsBlockedUsersTitle => 'Pengguna diblokir';

  @override
  String get settingsBlockedUsersEmpty => 'Belum ada pengguna yang kamu blokir';

  @override
  String get settingsBlockedUsersUnblock => 'Buka blokir';

  @override
  String get settingsBlockedUsersUnblocked => 'Blokir dibuka';

  @override
  String get settingsGroupSafety => 'Keamanan';

  @override
  String get blockedAuthorPlaceholder =>
      'Konten dari pengguna yang kamu blokir';

  @override
  String get voiceKickedDenied =>
      'Kamu baru saja dikeluarkan dari voice. Coba lagi nanti ya.';

  @override
  String get voiceModMuteAction => 'Bisukan mic';

  @override
  String get voiceModKickAction => 'Keluarkan';

  @override
  String get voiceModKickConfirmTitle => 'Keluarkan dari voice?';

  @override
  String voiceModKickConfirmBody(String name) {
    return '$name keluar dari room dan tidak bisa gabung lagi sekitar 15 menit.';
  }

  @override
  String get voiceModKickConfirm => 'Keluarkan';

  @override
  String get voiceModKickSent => 'Peserta dikeluarkan';

  @override
  String get voiceModMuteSent => 'Mic peserta dibisukan';

  @override
  String get voiceModSelfDenied => 'Kamu tidak bisa memoderasi diri sendiri';

  @override
  String get voiceModModeratorDenied =>
      'Sesama moderator tidak bisa di-kick atau di-mute';

  @override
  String get voiceModNoAudio =>
      'Peserta belum menyalakan mic, atau sudah keluar';

  @override
  String get voiceModForbidden =>
      'Hanya verifikator yang bisa memoderasi voice';

  @override
  String get voiceModUserMissing => 'Pengguna tidak ditemukan';

  @override
  String get voiceModFailed => 'Gagal memoderasi peserta voice';

  @override
  String get voiceModBusy => 'Sedang memproses...';

  @override
  String get voiceParticipantActionsTitle => 'Peserta';

  @override
  String get tuturAdatChip => 'Tutur Adat';

  @override
  String get tuturAdatTitle => 'Tutur Adat';

  @override
  String get tuturAdatSearchPlaceholder => 'Cari tutur adat...';

  @override
  String get tuturAdatFilterAll => 'Semua';

  @override
  String get tuturAdatEmptyTitle => 'Belum ada entri';

  @override
  String get tuturAdatEmptyBody =>
      'Belum ada Tutur Adat di kategori ini. Kamu bisa mengusulkan yang pertama.';

  @override
  String get tuturAdatLoadFailed => 'Gagal memuat Tutur Adat';

  @override
  String get tuturAdatRetry => 'Coba lagi';

  @override
  String get tuturAdatDetailTitle => 'Detail Tutur Adat';

  @override
  String get tuturAdatDetailActions => 'Aksi';

  @override
  String get tuturAdatProposeEdit => 'Usulkan perbaikan';

  @override
  String get tuturAdatBodyEmpty => 'Isi belum tersedia';

  @override
  String get tuturAdatCommentsTitle => 'Komentar';

  @override
  String get tuturAdatCommentPlaceholder => 'Tulis komentar kamu...';

  @override
  String get tuturAdatCommentEmpty =>
      'Belum ada komentar. Jadilah yang pertama berkomentar!';

  @override
  String get tuturAdatContributeTitle => 'Usulkan Tutur Adat';

  @override
  String get tuturAdatContributeEditTitle => 'Usul Perbaikan Tutur Adat';

  @override
  String get tuturAdatContributeUpdateTitle => 'Ubah Usulan';

  @override
  String get tuturAdatFieldTitle => 'Judul';

  @override
  String get tuturAdatFieldTitlePlaceholder => 'Contoh: Serapah membuka majlis';

  @override
  String get tuturAdatFieldCategory => 'Kategori';

  @override
  String get tuturAdatFieldCategoryPlaceholder => 'Pilih kategori';

  @override
  String get tuturAdatFieldTags => 'Tag (pisahkan koma)';

  @override
  String get tuturAdatFieldTagsPlaceholder => 'adat, majlis, serapah';

  @override
  String get tuturAdatFieldBody => 'Isi';

  @override
  String get tuturAdatBodyTapHint => 'Ketuk untuk menulis isi...';

  @override
  String get tuturAdatBodyHasContentHint =>
      'Isi sudah tersimpan di draft lokal';

  @override
  String get tuturAdatFieldRequired => 'Judul, kategori, dan isi wajib diisi';

  @override
  String get tuturAdatCategoryEmpty => 'Pilih kategori dulu';

  @override
  String get tuturAdatSubmitButton => 'Kirim Usulan';

  @override
  String get tuturAdatUpdateButton => 'Simpan Perubahan';

  @override
  String get tuturAdatSubmitFailed => 'Gagal mengirim usulan Tutur Adat';

  @override
  String get tuturAdatUpdateFailed => 'Gagal menyimpan perubahan usulan';

  @override
  String get tuturAdatEditEntryMissing =>
      'Data entri belum termuat. Tarik untuk refresh lalu coba lagi.';

  @override
  String get tuturAdatMyContributionsTitle => 'Usulan Tutur Adat Saya';

  @override
  String get tuturAdatMyContributionsEmpty =>
      'Kamu belum pernah mengirim usulan Tutur Adat.';

  @override
  String get tuturAdatProposalKindNew => 'Entri baru';

  @override
  String get tuturAdatProposalKindEdit => 'Perbaikan';

  @override
  String get tuturAdatStatusApproved => 'Disetujui';

  @override
  String get tuturAdatStatusRejected => 'Ditolak';

  @override
  String get tuturAdatStatusNeedsRevision => 'Perlu revisi';

  @override
  String get tuturAdatStatusPending => 'Menunggu';

  @override
  String get tuturAdatLoginFirstTitle => 'Masuk dulu';

  @override
  String get tuturAdatLoginContributeBody =>
      'Masuk dulu untuk mengusulkan Tutur Adat.';

  @override
  String get tuturAdatLoginMyContributionsBody =>
      'Masuk dulu untuk melihat usulan Tutur Adat kamu.';

  @override
  String get tuturAdatClapLoginBody =>
      'Masuk dulu untuk memberi apresiasi pada entri ini.';

  @override
  String tuturAdatClapSemantics(String total, String mine) {
    return 'Apresiasi Tutur Adat: $total clap, kamu memberi $mine';
  }

  @override
  String tuturAdatClapYours(String count) {
    return '($count dari kamu)';
  }

  @override
  String get tuturAdatReportTitle => 'Laporkan Tutur Adat';

  @override
  String get tuturAdatReportBody => 'Pilih alasan laporan. Kami akan meninjau.';

  @override
  String get tuturAdatReportMisinformation => 'Informasi keliru';

  @override
  String get feedKindTuturAdat => 'Tutur Adat';

  @override
  String get feedCtaSeeTuturAdat => 'Lihat Tutur Adat';

  @override
  String get tuturAdatHeroSubtitle =>
      'Catatan adat, peribahasa, dan idiom Melayu Sambas.';

  @override
  String get tuturAdatHeroSemantics =>
      'Ilustrasi warga menjaga tutur adat Melayu Sambas';

  @override
  String get tuturAdatChipCatatanBaru => 'Tambah\nTuturan';

  @override
  String get tuturAdatChipPeribahasa => 'Peri-\nBahasa';

  @override
  String get tuturAdatChipPantangLarang => 'Pantang\nLarang';

  @override
  String get tuturAdatChipPepatah => 'Pepatah';

  @override
  String get tuturAdatChipSoon => 'Soon';

  @override
  String tuturAdatPhraseSearchPlaceholder(String type) {
    return 'Cari $type...';
  }

  @override
  String get tuturAdatPhraseLoadFailed => 'Gagal memuat daftar';

  @override
  String tuturAdatPhraseEmptyTitle(String type) {
    return 'Belum ada $type';
  }

  @override
  String tuturAdatPhraseEmptyBody(String type) {
    return 'Belum ada $type di sini. Kamu bisa mengusulkan yang pertama.';
  }

  @override
  String get tuturAdatPhraseLoginContributeBody =>
      'Masuk dulu untuk mengusulkan entri ini.';

  @override
  String tuturAdatPhraseContributeTitle(String type) {
    return 'Usulkan $type';
  }

  @override
  String tuturAdatPhraseEntryPlaceholder(String type) {
    return 'Tulis $type di sini';
  }

  @override
  String get tuturAdatPhraseMaknaLabel => 'Makna';

  @override
  String get tuturAdatPhraseMaknaPlaceholder => 'Arti atau penjelasan singkat';

  @override
  String get tuturAdatPhraseFieldRequired => 'Teks entri dan makna wajib diisi';

  @override
  String get tuturAdatPhraseSubmitting => 'Mengirim...';

  @override
  String get tuturAdatPhraseSubmitSuccess =>
      'Usulan terkirim. Menunggu tinjauan.';

  @override
  String get tuturAdatPhraseSubmitFailed =>
      'Gagal mengirim usulan. Coba lagi ya.';

  @override
  String get jinyeMuteConfirmTitle => 'Bisukan Jinye?';

  @override
  String jinyeMuteConfirmBody(String name) {
    return 'Jinye dari $name tidak muncul di list, circle, dan activity Jinye kamu. Chat tetap ada. Mereka tidak diberi tahu.';
  }

  @override
  String get jinyeMuteConfirmAction => 'Bisukan Jinye';

  @override
  String get jinyeMuteSent => 'Jinye author dibisukan';

  @override
  String get jinyeMuteLoginFirst => 'Masuk dulu ya untuk membisukan Jinye';

  @override
  String get jinyeMuteSelfDenied => 'Kamu tidak bisa membisukan akun sendiri';

  @override
  String get jinyeMuteFailed => 'Gagal membisukan Jinye';

  @override
  String get jinyeUnmuteFailed => 'Gagal membuka bisu Jinye';

  @override
  String get jinyeMuteListFailed => 'Gagal memuat daftar bisu Jinye';

  @override
  String get jinyeMuteAction => 'Bisukan Jinye';

  @override
  String get settingsMutedJinyeUsers => 'Jinye dibisukan';

  @override
  String get settingsMutedJinyeUsersTitle => 'Jinye dibisukan';

  @override
  String get settingsMutedJinyeUsersEmpty =>
      'Belum ada author Jinye yang kamu bisukan';

  @override
  String get settingsMutedJinyeUsersUnmute => 'Buka bisu';

  @override
  String get settingsMutedJinyeUsersUnmuted => 'Bisu Jinye dibuka';

  @override
  String get pantunReactionLoginFirst => 'Masuk dulu untuk bereaksi';

  @override
  String get pantunReactionLongPressHint =>
      'Tahan untuk bereaksi pada pantun ini';

  @override
  String get pantunReactionRowHint => 'Tahan ❤️ untuk pilih emoji lain';

  @override
  String get pantunReactionLoveSemantics =>
      'Bereaksi cinta, tahan untuk emoji lain';

  @override
  String get pantunReactionFailed => 'Reaksi belum tersimpan, coba lagi';

  @override
  String get commentReactionLoginFirst => 'Masuk dulu untuk bereaksi';

  @override
  String get commentReactionLoveSemantics =>
      'Bereaksi cinta, tahan untuk emoji lain';

  @override
  String get commentReactionFailed => 'Reaksi belum tersimpan, coba lagi';

  @override
  String get bejelujorRemoteChangesBanner => 'Ada perubahan dari anggota lain';

  @override
  String get bejelujorRemoteChangesHint =>
      'Ketuk Muat ulang untuk menarik perubahan terbaru.';

  @override
  String get bejelujorRemoteChangesReload => 'Muat ulang';

  @override
  String get shellMoreActions => 'Aksi lainnya';

  @override
  String get shellActionRefresh => 'Muat ulang';

  @override
  String get shellActionThemeToLight => 'Mode terang';

  @override
  String get shellActionThemeToDark => 'Mode gelap';

  @override
  String get shellActionSearch => 'Cari';

  @override
  String get searchHubTitle => 'Cari';

  @override
  String get searchHeaderSemantics => 'Cari';

  @override
  String get searchHubHint => 'Cari tag, orang, kata, sosial, atau eksplorasi';

  @override
  String get searchHubChipAll => 'Semua';

  @override
  String get searchHubChipHashtag => 'Hashtag';

  @override
  String get searchHubChipPeople => 'Warga';

  @override
  String get searchHubChipWord => 'Kamus';

  @override
  String get searchHubChipContent => 'Sosial';

  @override
  String get searchHubChipExplore => 'Eksplorasi';

  @override
  String get searchHubFilterDrawerTitle => 'Filter';

  @override
  String get searchHubFilterKindSection => 'Hasil pencarian untuk:';

  @override
  String get searchHubFilterOpen => 'Filter jenis pencarian';

  @override
  String searchHubFilterActiveLabel(String kind) {
    return 'Filter: $kind';
  }

  @override
  String get searchHubSectionHashtag => 'Hashtag';

  @override
  String get searchHubSectionPeople => 'Warga';

  @override
  String get searchHubSectionWord => 'Kamus';

  @override
  String get searchHubSectionContent => 'Sosial';

  @override
  String get searchHubSectionExplore => 'Eksplorasi';

  @override
  String get searchHubExploreFallback => 'Eksplorasi';

  @override
  String get searchHubTrendingTitle => 'Sedang dibicarakan';

  @override
  String get searchHubEmptyTrending =>
      'Belum ada hal menarik yang dibahas warga';

  @override
  String get searchHubEmptyResults => 'Tidak ketemu. Coba kata lain.';

  @override
  String get searchHubError => 'Pencarian gagal dimuat. Coba lagi sebentar.';

  @override
  String get searchHubRetry => 'Coba lagi';

  @override
  String get searchHubSeeAll => 'Lihat semua';

  @override
  String searchHubTrendingAuthors(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString warga baru-baru ini';
  }

  @override
  String get searchHubContentFallback => 'Konten';

  @override
  String get exploreStreetViewTooltip => 'Seret ke peta untuk Street View';

  @override
  String get exploreStreetViewHint =>
      'Tahan lalu seret ke jalan di peta, lepas untuk buka Street View.';

  @override
  String get exploreStreetViewSheetTitle => 'Lihat sekitar';

  @override
  String get exploreStreetViewMapsLabel => 'Google Maps';

  @override
  String get exploreStreetViewOpen => 'Street View';

  @override
  String get exploreStreetViewOpenMap => 'Maps';

  @override
  String get exploreStreetViewOpenRoute => 'Rute';

  @override
  String get exploreStreetViewProposeLabel => 'Usulkan dari titik ini';

  @override
  String get exploreStreetViewProposePlace => 'Wisata';

  @override
  String get exploreStreetViewProposeUsaha => 'Usaha';

  @override
  String get exploreStreetViewOsmCredit =>
      'Data jalan: (c) kontributor OpenStreetMap';

  @override
  String get exploreStreetViewLoadFailed =>
      'Data jalan gagal dimuat. Coba lagi sebentar.';

  @override
  String get exploreStreetViewOpenFailed =>
      'Google Maps tidak bisa dibuka. Coba lagi nanti.';

  @override
  String exploreStreetViewSheetBody(int meters) {
    final intl.NumberFormat metersNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String metersString = metersNumberFormat.format(meters);

    return 'Street View dibuka di jalan terdekat, sekitar $metersString m dari titik ini.';
  }

  @override
  String exploreStreetViewSheetFarBody(int meters) {
    final intl.NumberFormat metersNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String metersString = metersNumberFormat.format(meters);

    return 'Lokasi ini berjarak sekitar $metersString m dari jalan terdekat.';
  }

  @override
  String get wilayahDesaBoundaryLoading => 'Memuat batas desa';

  @override
  String hashtagTimelineTitle(String tag) {
    return '#$tag';
  }

  @override
  String get hashtagTimelineEmpty => 'Belum ada unggahan dengan tag ini.';

  @override
  String get hashtagTimelineError =>
      'Timeline gagal dimuat. Coba lagi sebentar.';

  @override
  String get hashtagTimelineRetry => 'Coba lagi';

  @override
  String get hashtagTimelineKindJinye => 'Jinye';

  @override
  String get hashtagTimelineKindChat => 'Obrolan';

  @override
  String get hashtagTimelineKindComment => 'Komentar';

  @override
  String get hashtagTimelineKindPantun => 'Pantun';

  @override
  String get hashtagTimelineKindPantunReply => 'Balasan pantun';

  @override
  String get hashtagTimelineKindDiscussion => 'Diskusi';

  @override
  String get hashtagTimelineKindDiscussionReply => 'Balasan diskusi';

  @override
  String get hashtagTimelineKindBekesah => 'Bekesah';

  @override
  String get profileFollowAction => 'Ikuti';

  @override
  String get profileFollowingAction => 'Mengikuti';

  @override
  String get profileFollowersLabel => 'pengikut';

  @override
  String get profileFollowingLabel => 'mengikuti';

  @override
  String get profileUnfollowConfirmTitle => 'Berhenti mengikuti?';

  @override
  String profileUnfollowConfirmBody(String name) {
    return 'Kamu tidak akan lagi mengikuti $name.';
  }

  @override
  String get profileUnfollowConfirmAction => 'Berhenti mengikuti';

  @override
  String get profileFollowNotifyTitle => 'Notifikasi Bekesah';

  @override
  String get profileFollowNotifySubtitle => 'Kabari saat ada Bekesah baru';

  @override
  String get profileFollowNotifyAppBarSemantics =>
      'Atur notifikasi dari profil ini';

  @override
  String get profileFollowLoginFirst => 'Masuk dulu ya untuk mengikuti';

  @override
  String get profileFollowFailed => 'Gagal mengikuti. Coba lagi.';

  @override
  String get profileUnfollowFailed => 'Gagal berhenti mengikuti. Coba lagi.';

  @override
  String get profileFollowNotifyFailed =>
      'Gagal mengubah notifikasi Bekesah. Coba lagi.';

  @override
  String get bekesahTitle => 'Bekesah';

  @override
  String get bekesahComposeTitle => 'Tulis Bekesah';

  @override
  String get bekesahEmptyFollowing =>
      'Ikuti seseorang dulu supaya Bekesah-nya muncul di sini';

  @override
  String get bekesahLoginRequired =>
      'Masuk dulu untuk melihat Bekesah dari orang yang kamu ikuti';

  @override
  String get bekesahComposeCta => 'Kirim';

  @override
  String get bekesahSending => 'Mengirim...';

  @override
  String get bekesahComposeHint => 'Tulis di sini. Pakai #tag dan **tebal**.';

  @override
  String get bekesahLocationAdd => 'Tambah lokasi';

  @override
  String get bekesahLocationOptional => 'Opsional';

  @override
  String get bekesahLocationPinned => 'Lokasi dipilih';

  @override
  String get bekesahLocationLabel => 'Nama tempat';

  @override
  String get bekesahLocationLabelHint => 'Opsional, mis. nama pasar';

  @override
  String get bekesahLocationChangePin => 'Ubah pin';

  @override
  String get bekesahLocationEditLabel => 'Edit label';

  @override
  String get bekesahLocationRemovePin => 'Hapus pin';

  @override
  String get bekesahHasImage => 'Ada gambar';

  @override
  String get bekesahDeleteTitle => 'Hapus Bekesah ini?';

  @override
  String get bekesahDeleteBody => 'Bekesah ini tidak akan tampil lagi.';

  @override
  String get bekesahDeleted => 'Bekesah dihapus.';

  @override
  String get bekesahDeleteFailed => 'Bekesah belum terhapus. Coba lagi ya.';

  @override
  String get bekesahLoadFailed => 'Bekesah belum bisa dimuat. Coba lagi ya.';

  @override
  String get bekesahSendFailed => 'Bekesah belum terkirim. Coba lagi ya.';

  @override
  String get bekesahResponseIncomplete => 'Respons Bekesah tidak lengkap.';

  @override
  String get bekesahConnectionFailed => 'Koneksi gagal. Coba lagi ya.';

  @override
  String get bekesahRetry => 'Coba lagi';

  @override
  String get bekesahOpenMap => 'Buka lokasi di peta';

  @override
  String get bekesahValidationBodyMax => 'Teks maksimal 4000 karakter.';

  @override
  String get bekesahValidationLabelMax => 'Label lokasi maksimal 80 karakter.';

  @override
  String get bekesahValidationPair =>
      'Latitude dan longitude harus diisi bersamaan.';

  @override
  String get bekesahValidationCoords => 'Koordinat lokasi tidak valid.';

  @override
  String get bekesahValidationLabelNeedsPin =>
      'Label lokasi butuh pin di peta.';

  @override
  String get bekesahValidationHtml =>
      'HTML dan skrip tidak boleh dipakai di Bekesah.';

  @override
  String get bekesahValidationHeading =>
      'Judul dan tabel belum bisa dipakai di Bekesah.';

  @override
  String get bekesahValidationImageHost =>
      'Ada URL gambar yang tidak didukung.';

  @override
  String get bekesahValidationEmpty =>
      'Isi teks, gambar, atau pin lokasi dulu ya.';

  @override
  String bekesahCommentsEntry(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Komentar ($count)',
      zero: 'Komentar',
    );
    return '$_temp0';
  }

  @override
  String get bekesahCommentsEmpty => 'Belum ada komentar.';

  @override
  String get bekesahCommentHint => 'Tulis komentar';

  @override
  String get bekesahCommentEmpty => 'Isi komentar dulu ya.';

  @override
  String get bekesahCommentTooLong => 'Komentar maksimal 500 karakter.';

  @override
  String get bekesahCommentFailed => 'Komentar belum terkirim. Coba lagi ya.';

  @override
  String get bekesahReactionLogin => 'Masuk dulu untuk bereaksi.';

  @override
  String get bekesahReactionFailed => 'Reaksi belum tersimpan. Coba lagi ya.';

  @override
  String get bekesahReactionLove => 'Suka';

  @override
  String get bekesahReactionHint => 'Tahan untuk pilih reaksi';

  @override
  String get bekesahRepost => 'Bagikan ulang';

  @override
  String get bekesahUnrepost => 'Batalkan bagikan ulang';

  @override
  String get bekesahReposted => 'Bekesah dibagikan ulang.';

  @override
  String get bekesahUnreposted => 'Bagikan ulang dibatalkan.';

  @override
  String get bekesahRepostFailed =>
      'Belum bisa membagikan ulang. Coba lagi ya.';

  @override
  String get bekesahAlreadyReposted =>
      'Kamu sudah membagikan ulang Bekesah ini.';

  @override
  String get bekesahIsRepost => 'Membagikan ulang';

  @override
  String get bekesahOpenOriginal => 'Lihat Bekesah asli';

  @override
  String get notificationTypeBekesah => 'Bekesah baru';

  @override
  String get notificationTypeUserFollowed => 'Pengikut baru';
}
