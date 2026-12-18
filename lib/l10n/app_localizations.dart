import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('id'),
    Locale('id', 'SBS'),
  ];

  /// Judul slide 0 onboarding: pilih bahasa antarmuka
  ///
  /// In id, this message translates to:
  /// **'Pilih bahasa'**
  String get onboardingLanguageTitle;

  /// Penjelasan slide 0 onboarding
  ///
  /// In id, this message translates to:
  /// **'Pilih bahasa antarmuka aplikasi. Kamu bisa mengubahnya kapan saja di Pengaturan.'**
  String get onboardingLanguageBody;

  /// Tombol lanjut antar slide onboarding
  ///
  /// In id, this message translates to:
  /// **'Lanjut'**
  String get onboardingContinue;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In id, this message translates to:
  /// **'Selamat datang di SambasKu'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeBody.
  ///
  /// In id, this message translates to:
  /// **'Kamus digital Sambas-Indonesia. Temukan arti kata, kenali cara bicara warga Sambas, dan ikut menjaga warisan kata.'**
  String get onboardingWelcomeBody;

  /// No description provided for @onboardingFeatureTitle.
  ///
  /// In id, this message translates to:
  /// **'Cari, usulkan, simpan'**
  String get onboardingFeatureTitle;

  /// No description provided for @onboardingFeatureBody.
  ///
  /// In id, this message translates to:
  /// **'Cari kata dengan cepat, usulkan kata baru atau perbaikan, dan simpan kata favorit biar gampang dibaca ulang.'**
  String get onboardingFeatureBody;

  /// No description provided for @onboardingNotifTitle.
  ///
  /// In id, this message translates to:
  /// **'Aktifkan notifikasi'**
  String get onboardingNotifTitle;

  /// No description provided for @onboardingNotifBody.
  ///
  /// In id, this message translates to:
  /// **'Kamu dapat kabar saat usulanmu disetujui. Izinkan notifikasi biar tidak ketinggalan.'**
  String get onboardingNotifBody;

  /// No description provided for @onboardingAllowNotif.
  ///
  /// In id, this message translates to:
  /// **'Izinkan notifikasi'**
  String get onboardingAllowNotif;

  /// No description provided for @onboardingLater.
  ///
  /// In id, this message translates to:
  /// **'Nanti'**
  String get onboardingLater;

  /// Judul slide onboarding status penutur/pembelajar (#258)
  ///
  /// In id, this message translates to:
  /// **'Kamu penutur Sambas?'**
  String get onboardingSpeakerTitle;

  /// Body slide onboarding speaker status
  ///
  /// In id, this message translates to:
  /// **'Biar sesama pengguna tahu: kamu penutur asli atau sedang belajar bahasa Sambas.'**
  String get onboardingSpeakerBody;

  /// Pilihan onboarding: penutur asli
  ///
  /// In id, this message translates to:
  /// **'Penutur asli'**
  String get onboardingSpeakerNative;

  /// Pilihan onboarding: pembelajar
  ///
  /// In id, this message translates to:
  /// **'Sedang belajar'**
  String get onboardingSpeakerLearner;

  /// Toast onboarding jika lanjut tanpa memilih status penutur
  ///
  /// In id, this message translates to:
  /// **'Pilih dulu penutur asli atau sedang belajar.'**
  String get onboardingSpeakerPickRequired;

  /// Chip profil: penutur asli
  ///
  /// In id, this message translates to:
  /// **'Penutur asli'**
  String get profileSpeakerNative;

  /// Chip profil: pembelajar
  ///
  /// In id, this message translates to:
  /// **'Sedang belajar'**
  String get profileSpeakerLearner;

  /// Label field edit profil speaker status
  ///
  /// In id, this message translates to:
  /// **'Status bahasa'**
  String get profileSpeakerLabel;

  /// Opsi kosong speaker status di edit profil
  ///
  /// In id, this message translates to:
  /// **'Belum dipilih'**
  String get profileSpeakerUnset;

  /// No description provided for @settingsTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get settingsTitle;

  /// No description provided for @settingsGroupLanguage.
  ///
  /// In id, this message translates to:
  /// **'Bahasa'**
  String get settingsGroupLanguage;

  /// No description provided for @settingsLanguageTile.
  ///
  /// In id, this message translates to:
  /// **'Bahasa aplikasi'**
  String get settingsLanguageTile;

  /// No description provided for @settingsLanguageSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Bahasa antarmuka aplikasi'**
  String get settingsLanguageSubtitle;

  /// No description provided for @settingsGroupAppearance.
  ///
  /// In id, this message translates to:
  /// **'Tampilan'**
  String get settingsGroupAppearance;

  /// No description provided for @settingsGroupSupport.
  ///
  /// In id, this message translates to:
  /// **'Dukungan'**
  String get settingsGroupSupport;

  /// No description provided for @settingsReportBug.
  ///
  /// In id, this message translates to:
  /// **'Laporkan Masalah'**
  String get settingsReportBug;

  /// No description provided for @settingsGroupAbout.
  ///
  /// In id, this message translates to:
  /// **'Tentang'**
  String get settingsGroupAbout;

  /// No description provided for @settingsAboutApp.
  ///
  /// In id, this message translates to:
  /// **'Tentang SambasKu'**
  String get settingsAboutApp;

  /// Judul halaman pilih bahasa di Pengaturan
  ///
  /// In id, this message translates to:
  /// **'Bahasa aplikasi'**
  String get languagePickerTitle;

  /// Catatan di picker bahasa: locale UI beda dari arah pencarian kamus
  ///
  /// In id, this message translates to:
  /// **'Mengubah bahasa antarmuka. Arah pencarian kamus tidak ikut berubah.'**
  String get languagePickerNote;

  /// No description provided for @navHome.
  ///
  /// In id, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navExplore.
  ///
  /// In id, this message translates to:
  /// **'Eksplorasi'**
  String get navExplore;

  /// Label tab Baleho di bottom navigation
  ///
  /// In id, this message translates to:
  /// **'Baleho'**
  String get navBaleho;

  /// Judul FHeader tab Baleho
  ///
  /// In id, this message translates to:
  /// **'Baleho SambasKu'**
  String get balehoHeaderTitle;

  /// No description provided for @balehoPromoSlide.
  ///
  /// In id, this message translates to:
  /// **'Promosi'**
  String get balehoPromoSlide;

  /// No description provided for @balehoInternalSlide.
  ///
  /// In id, this message translates to:
  /// **'Di aplikasi'**
  String get balehoInternalSlide;

  /// Catatan kecil di bawah dot indicator Baleho
  ///
  /// In id, this message translates to:
  /// **'Ruang publikasi dan promosi SambasKu'**
  String get balehoFooterPromoNote;

  /// Judul ajakan di atas grid slide promo Baleho
  ///
  /// In id, this message translates to:
  /// **'Ingin tampil di sini?'**
  String get balehoSlidePromoCaption;

  /// Isi bottom sheet info ajakan promo Baleho
  ///
  /// In id, this message translates to:
  /// **'Jadikan SambasKu ruang untuk memperkenalkan usaha, produk, acara, dan informasi kamu kepada masyarakat.'**
  String get balehoSlidePromoBody;

  /// Baris tarif di bottom sheet promo Baleho (qty x slide)
  ///
  /// In id, this message translates to:
  /// **'Tarif: 1x1 / hari / slide = Rp {amount}'**
  String balehoPricingUnitLine(String amount);

  /// Label kecil di atas nominal tarif pada bottom sheet promo Baleho
  ///
  /// In id, this message translates to:
  /// **'Mulai dari'**
  String get balehoPricingStartFrom;

  /// Format nominal rupiah pada kartu tarif Baleho
  ///
  /// In id, this message translates to:
  /// **'Rp {amount}'**
  String balehoPricingCurrencyValue(String amount);

  /// Satuan tarif di samping nominal harga Baleho
  ///
  /// In id, this message translates to:
  /// **'/ sel 1x1 / hari / slide'**
  String get balehoPricingPerUnit;

  /// Poin penjelasan ukuran fleksibel di bottom sheet tarif Baleho
  ///
  /// In id, this message translates to:
  /// **'Pilih 1 sel atau tarik beberapa sel sesuai kebutuhan kamu'**
  String get balehoPricingPointSize;

  /// Contoh estimasi 7 hari di bottom sheet tarif Baleho
  ///
  /// In id, this message translates to:
  /// **'Contoh: 1x1 selama 7 hari = Rp {amount}'**
  String balehoPricingPointExample(String amount);

  /// Lencana kecil pada kartu tarif di bottom sheet promo Baleho
  ///
  /// In id, this message translates to:
  /// **'Tarif transparan'**
  String get balehoPricingBadge;

  /// Judul kecil di atas strip simulasi durasi di kartu tarif Baleho
  ///
  /// In id, this message translates to:
  /// **'Simulasi 1 sel (1x1)'**
  String get balehoPricingEstimateHeading;

  /// Label singkat durasi hari pada simulasi tarif Baleho
  ///
  /// In id, this message translates to:
  /// **'{days} hari'**
  String balehoPricingDaysShort(int days);

  /// Poin jangkauan tayang di bottom sheet tarif Baleho
  ///
  /// In id, this message translates to:
  /// **'Pesanan akan ditayangkan setelah proses verifikasi dan pembayaran selesai.'**
  String get balehoPricingPointReach;

  /// Estimasi satu baris (legacy); UI book pakai rincian
  ///
  /// In id, this message translates to:
  /// **'Estimasi: Rp {amount} ({cells} sel × {days} hari × {slides} slide)'**
  String balehoQuoteEstimate(String amount, int cells, int days, int slides);

  /// Placeholder saat tarif Baleho masih di-fetch
  ///
  /// In id, this message translates to:
  /// **'Menghitung estimasi…'**
  String get balehoQuoteEstimateLoading;

  /// Judul blok rincian estimasi di form pesan Baleho
  ///
  /// In id, this message translates to:
  /// **'Estimasi biaya'**
  String get balehoQuoteSectionTitle;

  /// No description provided for @balehoQuoteUnitLabel.
  ///
  /// In id, this message translates to:
  /// **'Tarif dasar'**
  String get balehoQuoteUnitLabel;

  /// Nilai tarif dasar Baleho
  ///
  /// In id, this message translates to:
  /// **'Rp {amount} / sel / hari / slide'**
  String balehoQuoteUnitValue(String amount);

  /// No description provided for @balehoQuoteSizeLabel.
  ///
  /// In id, this message translates to:
  /// **'Ukuran'**
  String get balehoQuoteSizeLabel;

  /// Baris ukuran slot di rincian estimasi
  ///
  /// In id, this message translates to:
  /// **'{size} ({cells} sel)'**
  String balehoQuoteSizeValue(String size, int cells);

  /// No description provided for @balehoQuoteDaysRowLabel.
  ///
  /// In id, this message translates to:
  /// **'Durasi'**
  String get balehoQuoteDaysRowLabel;

  /// Baris durasi di rincian estimasi
  ///
  /// In id, this message translates to:
  /// **'{days} hari'**
  String balehoQuoteDaysRowValue(int days);

  /// No description provided for @balehoQuoteSlidesLabel.
  ///
  /// In id, this message translates to:
  /// **'Slide'**
  String get balehoQuoteSlidesLabel;

  /// Baris jumlah slide di rincian estimasi
  ///
  /// In id, this message translates to:
  /// **'{slides} slide'**
  String balehoQuoteSlidesValue(int slides);

  /// No description provided for @balehoQuoteTotalLabel.
  ///
  /// In id, this message translates to:
  /// **'Total estimasi'**
  String get balehoQuoteTotalLabel;

  /// Total biaya estimasi Baleho
  ///
  /// In id, this message translates to:
  /// **'Rp {amount}'**
  String balehoQuoteTotalValue(String amount);

  /// Penjelasan singkat rumus quote Baleho
  ///
  /// In id, this message translates to:
  /// **'Biaya dihitung dari ukuran sel, durasi, dan jumlah slide'**
  String get balehoQuoteFormulaHint;

  /// Total estimasi di atas tombol kirim form Baleho
  ///
  /// In id, this message translates to:
  /// **'Estimasi Rp {amount}'**
  String balehoQuoteFooterTotal(String amount);

  /// Ringkas faktor hitungan di atas tombol submit Baleho
  ///
  /// In id, this message translates to:
  /// **'{cells} sel × {days} hari × {slides} slide'**
  String balehoQuoteFooterBreakdown(int cells, int days, int slides);

  /// Label aksesibilitas tombol info caption promo Baleho
  ///
  /// In id, this message translates to:
  /// **'Info ingin tampil di sini'**
  String get balehoSlidePromoInfoSemantics;

  /// Keterangan singkat di atas grid slide 2 Baleho
  ///
  /// In id, this message translates to:
  /// **'Ruang komunitas'**
  String get balehoSlideInternalCaption;

  /// Isi bottom sheet info Ruang komunitas (slide 2 Baleho)
  ///
  /// In id, this message translates to:
  /// **'Ini ruang pengumuman komunitas di SambasKu. Isinya pintasan dan info untuk warga, disusun komunitas atau admin.'**
  String get balehoSlideInternalBody;

  /// Label aksesibilitas tombol info caption Ruang komunitas
  ///
  /// In id, this message translates to:
  /// **'Info ruang komunitas'**
  String get balehoSlideInternalInfoSemantics;

  /// Judul slot tetap 4x1 di slide 2 Baleho
  ///
  /// In id, this message translates to:
  /// **'Peringkat Mingguan'**
  String get balehoWeeklyLeaderboardTitle;

  /// Label aksesibilitas ilustrasi hero peringkat mingguan
  ///
  /// In id, this message translates to:
  /// **'Ilustrasi warga di podium peringkat mingguan'**
  String get balehoWeeklyLeaderboardHeroSemantics;

  /// Subtitle kompetitif tile peringkat mingguan Baleho
  ///
  /// In id, this message translates to:
  /// **'Siapa kontributor teratas minggu ini?'**
  String get balehoWeeklyLeaderboardCta;

  /// Body halaman coming soon papan peringkat
  ///
  /// In id, this message translates to:
  /// **'Fitur ini sedang disiapkan. Nanti kamu bisa lihat peringkat kontributor minggu ini di sini.'**
  String get balehoWeeklyLeaderboardComingSoonBody;

  /// Label kartu jumlah kosakata di slide 2 Baleho
  ///
  /// In id, this message translates to:
  /// **'Total kata'**
  String get balehoKosakataTotal;

  /// Label kartu kata yang sudah diverifikasi
  ///
  /// In id, this message translates to:
  /// **'Diverifikasi'**
  String get balehoKosakataVerified;

  /// Label kartu kata yang menunggu review
  ///
  /// In id, this message translates to:
  /// **'Antrian'**
  String get balehoKosakataQueue;

  /// Label kartu kata yang ditolak
  ///
  /// In id, this message translates to:
  /// **'Ditolak'**
  String get balehoKosakataRejected;

  /// Label pendek total kata di sel 1x1 Baleho
  ///
  /// In id, this message translates to:
  /// **'Kata'**
  String get balehoKosakataTotalShort;

  /// Label pendek kata diverifikasi di sel 1x1 Baleho
  ///
  /// In id, this message translates to:
  /// **'Verif'**
  String get balehoKosakataVerifiedShort;

  /// Label pendek antrian di sel 1x1 Baleho
  ///
  /// In id, this message translates to:
  /// **'Antri'**
  String get balehoKosakataQueueShort;

  /// Label pendek kata ditolak di sel 1x1 Baleho
  ///
  /// In id, this message translates to:
  /// **'Tolak'**
  String get balehoKosakataRejectedShort;

  /// Judul blok statistik kosakata 2x1 di slide 2 Baleho
  ///
  /// In id, this message translates to:
  /// **'Kosakata'**
  String get balehoKosakataStatsTitle;

  /// Tab papan peringkat minggu berjalan
  ///
  /// In id, this message translates to:
  /// **'Minggu ini'**
  String get balehoLeaderboardTabCurrent;

  /// Tab riwayat snapshot minggu lalu
  ///
  /// In id, this message translates to:
  /// **'Riwayat'**
  String get balehoLeaderboardTabHistory;

  /// Label pemilih week_id riwayat
  ///
  /// In id, this message translates to:
  /// **'Pilih minggu'**
  String get balehoLeaderboardPickWeek;

  /// Label minggu ISO di header daftar
  ///
  /// In id, this message translates to:
  /// **'Minggu {weekId}'**
  String balehoLeaderboardWeekLabel(String weekId);

  /// Reset minggu pada tanggal tetap (sudah lewat / fallback)
  ///
  /// In id, this message translates to:
  /// **'Reset {datetime}'**
  String balehoLeaderboardResetsAt(String datetime);

  /// Countdown reset kurang dari satu menit
  ///
  /// In id, this message translates to:
  /// **'Reset sebentar lagi'**
  String get balehoLeaderboardResetsSoon;

  /// No description provided for @balehoLeaderboardResetsInDaysHours.
  ///
  /// In id, this message translates to:
  /// **'Reset dalam {days} hari {hours} jam'**
  String balehoLeaderboardResetsInDaysHours(int days, int hours);

  /// No description provided for @balehoLeaderboardResetsInHoursMinutes.
  ///
  /// In id, this message translates to:
  /// **'Reset dalam {hours} jam {minutes} menit'**
  String balehoLeaderboardResetsInHoursMinutes(int hours, int minutes);

  /// No description provided for @balehoLeaderboardResetsInMinutes.
  ///
  /// In id, this message translates to:
  /// **'Reset dalam {minutes} menit'**
  String balehoLeaderboardResetsInMinutes(int minutes);

  /// No description provided for @balehoLeaderboardRank.
  ///
  /// In id, this message translates to:
  /// **'{rank}'**
  String balehoLeaderboardRank(int rank);

  /// No description provided for @balehoLeaderboardScoreCombined.
  ///
  /// In id, this message translates to:
  /// **'{score} poin'**
  String balehoLeaderboardScoreCombined(String score);

  /// Rincian skor papan peringkat mingguan (usul, bonus acc, verif)
  ///
  /// In id, this message translates to:
  /// **'+{submitted} usul · +{approved} acc · +{verif} verif'**
  String balehoLeaderboardScoreBreakdown(
    String submitted,
    String approved,
    String verif,
  );

  /// Empty state minggu berjalan
  ///
  /// In id, this message translates to:
  /// **'Belum ada peringkat minggu ini.'**
  String get balehoLeaderboardEmpty;

  /// Judul preview juara minggu sebelumnya di tab Minggu ini
  ///
  /// In id, this message translates to:
  /// **'Peringkat minggu lalu'**
  String get balehoLeaderboardLastWeekTitle;

  /// Penjelasan kenapa preview minggu lalu muncul
  ///
  /// In id, this message translates to:
  /// **'Minggu ini masih jalan. Di bawah ini peringkat minggu sebelumnya.'**
  String get balehoLeaderboardLastWeekHint;

  /// CTA buka snapshot minggu dari preview
  ///
  /// In id, this message translates to:
  /// **'Buka detail minggu'**
  String get balehoLeaderboardOpenWeek;

  /// Riwayat CDN 404 atau daftar kosong
  ///
  /// In id, this message translates to:
  /// **'Data peringkat minggu ini belum tersimpan.'**
  String get balehoLeaderboardHistoryEmpty;

  /// Error muat papan peringkat
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat peringkat.'**
  String get balehoLeaderboardLoadFailed;

  /// Empty state Riwayat sebelum finalize pertama
  ///
  /// In id, this message translates to:
  /// **'Minggu ini masih berjalan, jadi riwayatnya masih kosong. Kembali lagi Senin depan ya.'**
  String get balehoLeaderboardHistoryNoWeeks;

  /// Label kecil di atas angka skor gabungan
  ///
  /// In id, this message translates to:
  /// **'Skor'**
  String get balehoLeaderboardScoreLabel;

  /// Judul section juara 1-3 di papan peringkat
  ///
  /// In id, this message translates to:
  /// **'Podium minggu ini'**
  String get balehoLeaderboardPodiumTitle;

  /// Label peringkat podium (1, 2, atau 3)
  ///
  /// In id, this message translates to:
  /// **'Peringkat {place}'**
  String balehoLeaderboardPodiumPlace(int place);

  /// Subtitle tile minggu di daftar riwayat
  ///
  /// In id, this message translates to:
  /// **'Pilih minggu untuk lihat peringkatnya'**
  String get balehoLeaderboardHistoryWeekHint;

  /// Tombol paginasi daftar minggu riwayat
  ///
  /// In id, this message translates to:
  /// **'Lihat minggu sebelumnya'**
  String get balehoLeaderboardHistoryLoadMore;

  /// Judul halaman penjelasan poin papan peringkat
  ///
  /// In id, this message translates to:
  /// **'Cara dapat poin'**
  String get balehoPointsGuideTitle;

  /// Judul di atas ilustrasi halaman cara dapat poin
  ///
  /// In id, this message translates to:
  /// **'Bantu kamus, kumpulkan poin'**
  String get balehoPointsGuideHeroTitle;

  /// Subjudul di atas ilustrasi halaman cara dapat poin
  ///
  /// In id, this message translates to:
  /// **'Empat cara poin masuk tiap minggu.'**
  String get balehoPointsGuideHeroBody;

  /// Label aksesibilitas ilustrasi hero cara dapat poin
  ///
  /// In id, this message translates to:
  /// **'Ilustrasi warga mengumpulkan poin kontribusi'**
  String get balehoPointsGuideHeroSemantics;

  /// Subtitle kartu pintu masuk halaman cara dapat poin
  ///
  /// In id, this message translates to:
  /// **'Lihat tabel poin dan aturan biar peringkat adil'**
  String get balehoPointsGuideEntrySubtitle;

  /// Semantics ikon info di header papan peringkat
  ///
  /// In id, this message translates to:
  /// **'Buka cara dapat poin'**
  String get balehoPointsGuideOpenSemantics;

  /// Paragraf pembuka halaman cara dapat poin
  ///
  /// In id, this message translates to:
  /// **'Semua kontributor dihitung dengan aturan yang sama. Ini rincian poin yang kamu kumpulkan tiap minggu.'**
  String get balehoPointsGuideIntro;

  /// Judul section tabel poin
  ///
  /// In id, this message translates to:
  /// **'Tabel poin'**
  String get balehoPointsGuideTableTitle;

  /// Baris tabel poin: usul kata baru. Selaraskan dengan konstanta LEADERBOARD_* di api/src/modules/leaderboard/domain/utils/iso-week.ts.
  ///
  /// In id, this message translates to:
  /// **'Usul kata baru'**
  String get balehoPointsGuideCreateTitle;

  /// Keterangan kapan poin usul kata baru dihitung
  ///
  /// In id, this message translates to:
  /// **'Dihitung saat usulan dikirim'**
  String get balehoPointsGuideCreateWhen;

  /// Baris tabel poin: usul perbaikan kata. Selaraskan dengan konstanta LEADERBOARD_* di api/src/modules/leaderboard/domain/utils/iso-week.ts.
  ///
  /// In id, this message translates to:
  /// **'Usul perbaikan kata'**
  String get balehoPointsGuideEditTitle;

  /// Keterangan kapan poin usul perbaikan dihitung
  ///
  /// In id, this message translates to:
  /// **'Dihitung saat usulan dikirim'**
  String get balehoPointsGuideEditWhen;

  /// Baris tabel poin: bonus usulan diterima. Selaraskan dengan konstanta LEADERBOARD_* di api/src/modules/leaderboard/domain/utils/iso-week.ts.
  ///
  /// In id, this message translates to:
  /// **'Usulan kamu diterima'**
  String get balehoPointsGuideApprovedTitle;

  /// Keterangan kapan bonus usulan diterima dihitung
  ///
  /// In id, this message translates to:
  /// **'Bonus saat usulan disetujui atau dikoreksi verifikator'**
  String get balehoPointsGuideApprovedWhen;

  /// Baris tabel poin: verifikasi. Selaraskan dengan konstanta LEADERBOARD_* di api/src/modules/leaderboard/domain/utils/iso-week.ts.
  ///
  /// In id, this message translates to:
  /// **'Verifikasi usul kata orang lain'**
  String get balehoPointsGuideVerifyTitle;

  /// Keterangan kapan poin verifikasi dihitung
  ///
  /// In id, this message translates to:
  /// **'Khusus verifikator, dihitung tiap keputusan terima atau tolak'**
  String get balehoPointsGuideVerifyWhen;

  /// Nilai poin di tabel poin
  ///
  /// In id, this message translates to:
  /// **'+{points}'**
  String balehoPointsGuidePoints(int points);

  /// Judul section aturan keadilan peringkat
  ///
  /// In id, this message translates to:
  /// **'Biar adil'**
  String get balehoPointsGuideFairTitle;

  /// Aturan adil: usulan ditolak
  ///
  /// In id, this message translates to:
  /// **'Usulan yang ditolak tidak dapat poin. Kalau usulan ditolak, poin usulnya ikut dicabut.'**
  String get balehoPointsGuideRuleRejected;

  /// Aturan adil: bonus diterima. Selaraskan dengan konstanta LEADERBOARD_* di api/src/modules/leaderboard/domain/utils/iso-week.ts.
  ///
  /// In id, this message translates to:
  /// **'Bonus +2 cuma diberikan kalau usulan disetujui atau dikoreksi.'**
  String get balehoPointsGuideRuleBonus;

  /// Aturan adil: verifikasi diri sendiri
  ///
  /// In id, this message translates to:
  /// **'Memverifikasi usulan sendiri tidak dapat poin.'**
  String get balehoPointsGuideRuleSelfVerify;

  /// Aturan adil: akun dikecualikan
  ///
  /// In id, this message translates to:
  /// **'Akun sistem dan akun yang dikecualikan admin tidak ikut peringkat.'**
  String get balehoPointsGuideRuleExcluded;

  /// Aturan adil: reset mingguan
  ///
  /// In id, this message translates to:
  /// **'Skor di-reset tiap Senin 00:00 WIB. Minggu yang sudah lewat dibekukan di tab Riwayat.'**
  String get balehoPointsGuideRuleReset;

  /// Aturan adil: batas bagikan posisi
  ///
  /// In id, this message translates to:
  /// **'Peringkat 1-25 bisa membagikan posisinya ke feed.'**
  String get balehoPointsGuideRuleShare;

  /// Judul section contoh hitungan poin
  ///
  /// In id, this message translates to:
  /// **'Contoh hitungan'**
  String get balehoPointsGuideExampleTitle;

  /// Tombol bagikan posisi papan peringkat ke feed
  ///
  /// In id, this message translates to:
  /// **'Bagikan posisiku ke feed'**
  String get balehoLeaderboardShareCta;

  /// Label tombol saat proses bagikan posisi
  ///
  /// In id, this message translates to:
  /// **'Membagikan...'**
  String get balehoLeaderboardShareBusy;

  /// Toast sukses bagikan posisi
  ///
  /// In id, this message translates to:
  /// **'Posisi #{rank} kamu sudah dibagikan ke feed'**
  String balehoLeaderboardShareSuccess(int rank);

  /// Error bagikan posisi: di luar 1-25
  ///
  /// In id, this message translates to:
  /// **'Posisi kamu belum masuk peringkat 1-25 minggu ini. Terus berkontribusi, lalu coba lagi.'**
  String get balehoLeaderboardShareNotInTop;

  /// Error umum bagikan posisi
  ///
  /// In id, this message translates to:
  /// **'Gagal membagikan posisi. Coba lagi sebentar lagi.'**
  String get balehoLeaderboardShareFailed;

  /// Error bagikan posisi tanpa login
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk membagikan posisimu ke feed.'**
  String get balehoLeaderboardShareLoginRequired;

  /// No description provided for @balehoSlotAvailable.
  ///
  /// In id, this message translates to:
  /// **'Tersedia'**
  String get balehoSlotAvailable;

  /// Label sel Baleho yang terkunci (pending/awaiting) bagi viewer lain - bukan konten iklan
  ///
  /// In id, this message translates to:
  /// **'Dipesan'**
  String get balehoSlotHeld;

  /// Judul sheet saat ketuk sel Dipesan
  ///
  /// In id, this message translates to:
  /// **'Area sedang dipesan'**
  String get balehoSlotHeldInfoTitle;

  /// Isi sheet saat ketuk sel Dipesan
  ///
  /// In id, this message translates to:
  /// **'Area ini sedang dipesan dan sedang dalam pengecekan. Pilih area lain yang masih kosong ya.'**
  String get balehoSlotHeldInfoBody;

  /// Judul sheet saat semua sel slide promo sudah terisi
  ///
  /// In id, this message translates to:
  /// **'Area Baleho penuh'**
  String get balehoBoardFullTitle;

  /// Isi sheet saat board Baleho penuh
  ///
  /// In id, this message translates to:
  /// **'Semua area sudah terisi. Coba lagi nanti jika ada yang kosong ya.'**
  String get balehoBoardFullBody;

  /// No description provided for @balehoPendingBadge.
  ///
  /// In id, this message translates to:
  /// **'Menunggu'**
  String get balehoPendingBadge;

  /// Judul fallback bottom sheet saat tap placement tanpa title
  ///
  /// In id, this message translates to:
  /// **'Konten Baleho'**
  String get balehoPlacementSheetTitle;

  /// CTA buka aksi placement dari bottom sheet
  ///
  /// In id, this message translates to:
  /// **'Buka'**
  String get balehoPlacementOpen;

  /// Info di sheet bila owner mengetuk placement pending
  ///
  /// In id, this message translates to:
  /// **'Pesananmu masih menunggu pengecekan. Belum bisa dibuka publik.'**
  String get balehoPlacementPendingHint;

  /// No description provided for @balehoContinueBook.
  ///
  /// In id, this message translates to:
  /// **'Lanjut pesan'**
  String get balehoContinueBook;

  /// Batalkan seleksi area di papan Baleho
  ///
  /// In id, this message translates to:
  /// **'Batalkan'**
  String get balehoCancelSelection;

  /// CTA di bottom sheet info - aktifkan mode pilih area Baleho
  ///
  /// In id, this message translates to:
  /// **'Mulai Promosi'**
  String get balehoEnterPickMode;

  /// Petunjuk singkat satu baris saat mode pilih area aktif
  ///
  /// In id, this message translates to:
  /// **'Ketuk atau seret sel kosong'**
  String get balehoSelectionHint;

  /// Caption chip ukuran seleksi Baleho
  ///
  /// In id, this message translates to:
  /// **'Ukuran area'**
  String get balehoSizePickLabel;

  /// Chip ukuran w x h
  ///
  /// In id, this message translates to:
  /// **'{w}x{h}'**
  String balehoSizeChip(int w, int h);

  /// Ringkas area yang sedang dipilih
  ///
  /// In id, this message translates to:
  /// **'{size} · kolom {col}, baris {row}'**
  String balehoSelectionSummary(String size, int col, int row);

  /// No description provided for @balehoBookConfirmTitle.
  ///
  /// In id, this message translates to:
  /// **'Pesanan Baleho'**
  String get balehoBookConfirmTitle;

  /// Ringkas ukuran, posisi, referral
  ///
  /// In id, this message translates to:
  /// **'Ukuran {size} di posisi {position}. Referral: {referral}'**
  String balehoBookConfirmSubtitle(
    String size,
    String position,
    String referral,
  );

  /// No description provided for @balehoBookConfirmBody.
  ///
  /// In id, this message translates to:
  /// **'Form unggah media dan aksi frame menyusul. Pesanan masuk antrean moderasi dulu ya.'**
  String get balehoBookConfirmBody;

  /// No description provided for @balehoBookClose.
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get balehoBookClose;

  /// No description provided for @balehoLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat papan Baleho'**
  String get balehoLoadFailed;

  /// No description provided for @balehoBookPageTitle.
  ///
  /// In id, this message translates to:
  /// **'Pesan area'**
  String get balehoBookPageTitle;

  /// Ringkas area yang dipilih di form pesan
  ///
  /// In id, this message translates to:
  /// **'Ukuran {size} · kolom {col}, baris {row}'**
  String balehoSlotSummary(String size, int col, int row);

  /// No description provided for @balehoReferralLabel.
  ///
  /// In id, this message translates to:
  /// **'Kode teman (opsional)'**
  String get balehoReferralLabel;

  /// No description provided for @balehoReferralHint.
  ///
  /// In id, this message translates to:
  /// **'Username yang mengajakmu'**
  String get balehoReferralHint;

  /// Penjelasan singkat field kode teman di form pesan Baleho
  ///
  /// In id, this message translates to:
  /// **'Orang yang mengajak kamu memakai SambasKu sebagai media promosi.'**
  String get balehoReferralDescription;

  /// Judul tile pemilih kode teman saat belum ada username terpilih
  ///
  /// In id, this message translates to:
  /// **'Cari username teman'**
  String get balehoReferralPickTitle;

  /// Subjudul tile kode teman saat username sudah terpilih
  ///
  /// In id, this message translates to:
  /// **'Ketuk untuk ganti'**
  String get balehoReferralSelectedHint;

  /// Label aksesibilitas tombol hapus kode teman
  ///
  /// In id, this message translates to:
  /// **'Hapus kode teman'**
  String get balehoReferralClearSemantics;

  /// Judul bottom sheet pencarian username teman Baleho
  ///
  /// In id, this message translates to:
  /// **'Cari teman'**
  String get balehoReferralSearchTitle;

  /// Placeholder input cari username teman di bottom sheet
  ///
  /// In id, this message translates to:
  /// **'Ketik username...'**
  String get balehoReferralSearchHint;

  /// Teks awal saat input pencarian teman masih kosong
  ///
  /// In id, this message translates to:
  /// **'Ketik username orang yang mengajak kamu.'**
  String get balehoReferralSearchPrompt;

  /// Pesan saat pencarian username teman tidak ada hasil
  ///
  /// In id, this message translates to:
  /// **'Username tidak ditemukan.'**
  String get balehoReferralSearchEmpty;

  /// Pesan saat pencarian username teman gagal memuat
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat pencarian. Coba lagi ya.'**
  String get balehoReferralSearchFailed;

  /// Label field durasi tayang
  ///
  /// In id, this message translates to:
  /// **'Berapa hari tayang?'**
  String get balehoDaysLabel;

  /// Hint input durasi hari
  ///
  /// In id, this message translates to:
  /// **'1 sampai 30'**
  String get balehoDaysHint;

  /// Chip pilihan durasi cepat
  ///
  /// In id, this message translates to:
  /// **'{days} hari'**
  String balehoDaysChip(int days);

  /// Satuan di samping input durasi
  ///
  /// In id, this message translates to:
  /// **'hari'**
  String get balehoDaysUnit;

  /// Judul bagian isi kreatif Baleho
  ///
  /// In id, this message translates to:
  /// **'Baleho'**
  String get balehoContentSection;

  /// Judul satu slide/frame Baleho dalam stack
  ///
  /// In id, this message translates to:
  /// **'Slide {n}'**
  String balehoFrameLabel(int n);

  /// No description provided for @balehoAddFrame.
  ///
  /// In id, this message translates to:
  /// **'Tambah slide'**
  String get balehoAddFrame;

  /// No description provided for @balehoRemoveFrame.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get balehoRemoveFrame;

  /// Caption chip jenis media
  ///
  /// In id, this message translates to:
  /// **'Jenis tampilan'**
  String get balehoMediaKindLabel;

  /// No description provided for @balehoMediaTextCta.
  ///
  /// In id, this message translates to:
  /// **'Teks + tombol'**
  String get balehoMediaTextCta;

  /// No description provided for @balehoMediaImage.
  ///
  /// In id, this message translates to:
  /// **'Gambar'**
  String get balehoMediaImage;

  /// No description provided for @balehoMediaVideo.
  ///
  /// In id, this message translates to:
  /// **'Video'**
  String get balehoMediaVideo;

  /// No description provided for @balehoMediaUrlLabel.
  ///
  /// In id, this message translates to:
  /// **'Alamat media'**
  String get balehoMediaUrlLabel;

  /// No description provided for @balehoMediaUrlHint.
  ///
  /// In id, this message translates to:
  /// **'https://…'**
  String get balehoMediaUrlHint;

  /// No description provided for @balehoUploadImage.
  ///
  /// In id, this message translates to:
  /// **'Pilih gambar'**
  String get balehoUploadImage;

  /// Tombol ganti gambar slide Baleho setelah sudah ada preview
  ///
  /// In id, this message translates to:
  /// **'Ganti gambar'**
  String get balehoReplaceImage;

  /// No description provided for @balehoUploading.
  ///
  /// In id, this message translates to:
  /// **'Mengunggah…'**
  String get balehoUploading;

  /// No description provided for @balehoUploadOk.
  ///
  /// In id, this message translates to:
  /// **'Gambar terunggah'**
  String get balehoUploadOk;

  /// No description provided for @balehoTitleLabel.
  ///
  /// In id, this message translates to:
  /// **'Judul (opsional)'**
  String get balehoTitleLabel;

  /// Label field body di form pesan Baleho (tampil di sheet di bawah judul)
  ///
  /// In id, this message translates to:
  /// **'Teks body (opsional)'**
  String get balehoBodyLabel;

  /// Hint field body Baleho
  ///
  /// In id, this message translates to:
  /// **'Maksimal 320 karakter. Tampil di bawah judul di sheet.'**
  String get balehoBodyHint;

  /// No description provided for @balehoCtaLabel.
  ///
  /// In id, this message translates to:
  /// **'Teks tombol (opsional)'**
  String get balehoCtaLabel;

  /// Counter karakter field form pesan Baleho (judul/body/CTA)
  ///
  /// In id, this message translates to:
  /// **'{current}/{max}'**
  String balehoFieldCharCount(int current, int max);

  /// Caption chip jenis aksi
  ///
  /// In id, this message translates to:
  /// **'Saat diketuk buka'**
  String get balehoActionKindLabel;

  /// No description provided for @balehoActionInApp.
  ///
  /// In id, this message translates to:
  /// **'Halaman di SambasKu'**
  String get balehoActionInApp;

  /// No description provided for @balehoActionExternal.
  ///
  /// In id, this message translates to:
  /// **'Website luar'**
  String get balehoActionExternal;

  /// No description provided for @balehoActionPathLabel.
  ///
  /// In id, this message translates to:
  /// **'Tujuan di app'**
  String get balehoActionPathLabel;

  /// No description provided for @balehoActionPathHint.
  ///
  /// In id, this message translates to:
  /// **'/usaha/nama-slug atau /explore'**
  String get balehoActionPathHint;

  /// No description provided for @balehoActionUrlLabel.
  ///
  /// In id, this message translates to:
  /// **'Alamat website'**
  String get balehoActionUrlLabel;

  /// No description provided for @balehoActionUrlHint.
  ///
  /// In id, this message translates to:
  /// **'https://…'**
  String get balehoActionUrlHint;

  /// Judul bottom sheet picker deeplink Baleho
  ///
  /// In id, this message translates to:
  /// **'Pilih halaman tujuan'**
  String get balehoDeeplinkPickerTitle;

  /// Subjudul picker deeplink
  ///
  /// In id, this message translates to:
  /// **'Pilih dulu, lalu boleh dilengkapi slug di kolom bawah.'**
  String get balehoDeeplinkPickerSubtitle;

  /// Tombol buka picker deeplink
  ///
  /// In id, this message translates to:
  /// **'Pilih halaman'**
  String get balehoDeeplinkPickCta;

  /// No description provided for @balehoDeeplinkEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum dipilih'**
  String get balehoDeeplinkEmpty;

  /// Judul sheet cari usaha untuk deeplink Baleho
  ///
  /// In id, this message translates to:
  /// **'Cari usaha'**
  String get balehoEntitySearchUsahaTitle;

  /// Judul sheet cari acara untuk deeplink Baleho
  ///
  /// In id, this message translates to:
  /// **'Cari acara'**
  String get balehoEntitySearchAcaraTitle;

  /// Judul sheet cari wisata untuk deeplink Baleho
  ///
  /// In id, this message translates to:
  /// **'Cari wisata'**
  String get balehoEntitySearchWisataTitle;

  /// Judul sheet cari karya untuk deeplink Baleho
  ///
  /// In id, this message translates to:
  /// **'Cari karya'**
  String get balehoEntitySearchKaryaTitle;

  /// Hint field cari entity Baleho
  ///
  /// In id, this message translates to:
  /// **'Ketik nama…'**
  String get balehoEntitySearchHint;

  /// Prompt awal sheet cari entity
  ///
  /// In id, this message translates to:
  /// **'Ketik minimal 2 huruf untuk mencari, atau biarkan kosong untuk melihat daftar.'**
  String get balehoEntitySearchPrompt;

  /// Empty state sheet cari entity
  ///
  /// In id, this message translates to:
  /// **'Tidak ketemu. Coba kata lain ya.'**
  String get balehoEntitySearchEmpty;

  /// Error state sheet cari entity
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat daftar. Coba lagi ya.'**
  String get balehoEntitySearchFailed;

  /// No description provided for @balehoDeeplinkPickUsaha.
  ///
  /// In id, this message translates to:
  /// **'Pilih usaha (cari)'**
  String get balehoDeeplinkPickUsaha;

  /// No description provided for @balehoDeeplinkPickAcara.
  ///
  /// In id, this message translates to:
  /// **'Pilih acara (cari)'**
  String get balehoDeeplinkPickAcara;

  /// No description provided for @balehoDeeplinkPickWisata.
  ///
  /// In id, this message translates to:
  /// **'Pilih wisata (cari)'**
  String get balehoDeeplinkPickWisata;

  /// No description provided for @balehoDeeplinkPickKarya.
  ///
  /// In id, this message translates to:
  /// **'Pilih karya (cari)'**
  String get balehoDeeplinkPickKarya;

  /// No description provided for @balehoDeeplinkPickUsahaDetail.
  ///
  /// In id, this message translates to:
  /// **'Cari lalu pilih satu usaha'**
  String get balehoDeeplinkPickUsahaDetail;

  /// No description provided for @balehoDeeplinkPickAcaraDetail.
  ///
  /// In id, this message translates to:
  /// **'Cari lalu pilih satu acara'**
  String get balehoDeeplinkPickAcaraDetail;

  /// No description provided for @balehoDeeplinkPickWisataDetail.
  ///
  /// In id, this message translates to:
  /// **'Cari lalu pilih satu tempat wisata'**
  String get balehoDeeplinkPickWisataDetail;

  /// No description provided for @balehoDeeplinkPickKaryaDetail.
  ///
  /// In id, this message translates to:
  /// **'Cari lalu pilih satu karya'**
  String get balehoDeeplinkPickKaryaDetail;

  /// No description provided for @balehoDeeplinkHome.
  ///
  /// In id, this message translates to:
  /// **'Beranda'**
  String get balehoDeeplinkHome;

  /// No description provided for @balehoDeeplinkExplore.
  ///
  /// In id, this message translates to:
  /// **'Eksplorasi'**
  String get balehoDeeplinkExplore;

  /// No description provided for @balehoDeeplinkUsahaList.
  ///
  /// In id, this message translates to:
  /// **'Daftar usaha'**
  String get balehoDeeplinkUsahaList;

  /// No description provided for @balehoDeeplinkAcaraList.
  ///
  /// In id, this message translates to:
  /// **'Daftar acara'**
  String get balehoDeeplinkAcaraList;

  /// No description provided for @balehoDeeplinkEncyclopedia.
  ///
  /// In id, this message translates to:
  /// **'Ensiklopedia'**
  String get balehoDeeplinkEncyclopedia;

  /// No description provided for @balehoDeeplinkWords.
  ///
  /// In id, this message translates to:
  /// **'Kamus'**
  String get balehoDeeplinkWords;

  /// No description provided for @balehoDeeplinkBaleho.
  ///
  /// In id, this message translates to:
  /// **'Baleho'**
  String get balehoDeeplinkBaleho;

  /// Tile buka daftar creative approved untuk reaktivasi
  ///
  /// In id, this message translates to:
  /// **'Pakai konten lama'**
  String get balehoReactivateCta;

  /// No description provided for @balehoReactivateHint.
  ///
  /// In id, this message translates to:
  /// **'Lewati unggah - skip cek konten'**
  String get balehoReactivateHint;

  /// No description provided for @balehoReactivateTitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih konten lama'**
  String get balehoReactivateTitle;

  /// No description provided for @balehoReactivateSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Yang sudah lolos cek bisa dipakai ulang di slot baru.'**
  String get balehoReactivateSubtitle;

  /// No description provided for @balehoReactivateEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada konten yang lolos cek. Kirim pesanan baru dulu ya.'**
  String get balehoReactivateEmpty;

  /// No description provided for @balehoReactivateUntitled.
  ///
  /// In id, this message translates to:
  /// **'Konten tanpa judul'**
  String get balehoReactivateUntitled;

  /// No description provided for @balehoReactivateClear.
  ///
  /// In id, this message translates to:
  /// **'Batalkan - unggah baru'**
  String get balehoReactivateClear;

  /// No description provided for @balehoReactivateUsingOld.
  ///
  /// In id, this message translates to:
  /// **'Konten lama dipakai. Atur posisi dan hari tayang saja.'**
  String get balehoReactivateUsingOld;

  /// Subtitle creative dengan referral lama
  ///
  /// In id, this message translates to:
  /// **'Referral: @{username}'**
  String balehoReactivateRefHint(String username);

  /// Toast saat action Baleho gagal (action_fail)
  ///
  /// In id, this message translates to:
  /// **'Tautan tidak bisa dibuka. Coba lagi nanti ya.'**
  String get balehoActionFailToast;

  /// Judul bottom sheet kelola konten slide
  ///
  /// In id, this message translates to:
  /// **'Tampilan slide {n}'**
  String balehoSlideContentTitle(int n);

  /// Tile buka sheet kelola konten slide
  ///
  /// In id, this message translates to:
  /// **'Atur tampilan'**
  String get balehoSlideContentCta;

  /// Subtitle tile slide Baleho setelah gambar terunggah
  ///
  /// In id, this message translates to:
  /// **'Gambar siap - ketuk untuk ganti'**
  String get balehoSlideContentFilled;

  /// Subtitle tile jika slide belum punya judul/media
  ///
  /// In id, this message translates to:
  /// **'Belum diisi - ketuk untuk atur'**
  String get balehoSlideContentEmpty;

  /// Tutup sheet konten slide
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get balehoSlideContentDone;

  /// No description provided for @balehoSubmit.
  ///
  /// In id, this message translates to:
  /// **'Kirim pesanan'**
  String get balehoSubmit;

  /// No description provided for @balehoSubmitting.
  ///
  /// In id, this message translates to:
  /// **'Mengirim…'**
  String get balehoSubmitting;

  /// No description provided for @balehoSubmitOk.
  ///
  /// In id, this message translates to:
  /// **'Pesanan masuk antrean cek'**
  String get balehoSubmitOk;

  /// No description provided for @balehoErrorSlotTaken.
  ///
  /// In id, this message translates to:
  /// **'Area ini baru saja terisi. Pilih yang lain ya.'**
  String get balehoErrorSlotTaken;

  /// No description provided for @balehoErrorActiveLimit.
  ///
  /// In id, this message translates to:
  /// **'Kamu sudah punya 2 pesanan aktif. Tunggu selesai dulu ya.'**
  String get balehoErrorActiveLimit;

  /// 409 BALEHO_FINGERPRINT_DUP saat submit pesanan Baleho
  ///
  /// In id, this message translates to:
  /// **'Konten dan aksi ini sama dengan pesanan aktifmu. Ubah dulu ya.'**
  String get balehoErrorFingerprintDup;

  /// No description provided for @balehoErrorUpload.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengunggah gambar. Coba lagi ya.'**
  String get balehoErrorUpload;

  /// No description provided for @balehoErrorCreate.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengirim pesanan. Coba lagi ya.'**
  String get balehoErrorCreate;

  /// 429 RATE_LIMITED pada submit/upload Baleho
  ///
  /// In id, this message translates to:
  /// **'Terlalu sering. Tunggu sebentar lalu coba lagi ya.'**
  String get balehoErrorRateLimited;

  /// Judul halaman riwayat pesanan Baleho
  ///
  /// In id, this message translates to:
  /// **'Riwayat Baleho'**
  String get balehoHistoryTitle;

  /// Judul halaman detail performa satu pesanan Baleho
  ///
  /// In id, this message translates to:
  /// **'Performa Pesanan'**
  String get balehoHistoryDetailTitle;

  /// Empty state detail pesanan Baleho saat item tak ada di daftar
  ///
  /// In id, this message translates to:
  /// **'Pesanan tidak ditemukan atau sudah dihapus. Tarik ke bawah untuk memuat ulang ya.'**
  String get balehoHistoryDetailNotFound;

  /// Label baris waktu berakhir di detail pesanan
  ///
  /// In id, this message translates to:
  /// **'Berakhir'**
  String get balehoHistoryDetailEnd;

  /// Label baris status di detail pesanan
  ///
  /// In id, this message translates to:
  /// **'Status'**
  String get balehoHistoryDetailStatus;

  /// Label baris posisi di detail pesanan
  ///
  /// In id, this message translates to:
  /// **'Posisi'**
  String get balehoHistoryDetailPosition;

  /// Label baris tanggal dibuat di detail pesanan
  ///
  /// In id, this message translates to:
  /// **'Dibuat'**
  String get balehoHistoryDetailCreated;

  /// Durasi tayang < 1 jam
  ///
  /// In id, this message translates to:
  /// **'{minutes} menit'**
  String balehoDurationMinutes(int minutes);

  /// Durasi tayang < 1 hari
  ///
  /// In id, this message translates to:
  /// **'{hours} jam'**
  String balehoDurationHours(int hours);

  /// Durasi tayang hari penuh
  ///
  /// In id, this message translates to:
  /// **'{days} hari'**
  String balehoDurationDays(int days);

  /// Durasi tayang campuran hari+jam
  ///
  /// In id, this message translates to:
  /// **'{days} hari {hours} jam'**
  String balehoDurationDaysHours(int days, int hours);

  /// No description provided for @balehoHistoryLoginRequired.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk melihat riwayat pesananmu.'**
  String get balehoHistoryLoginRequired;

  /// No description provided for @balehoHistoryEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada pesanan. Mulai promosi di papan Baleho ya.'**
  String get balehoHistoryEmpty;

  /// No description provided for @balehoHistoryLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat riwayat. Coba lagi ya.'**
  String get balehoHistoryLoadFailed;

  /// No description provided for @balehoHistoryUntitled.
  ///
  /// In id, this message translates to:
  /// **'Tanpa judul'**
  String get balehoHistoryUntitled;

  /// Ringkas ukuran dan posisi slot di riwayat
  ///
  /// In id, this message translates to:
  /// **'{size} · kolom {col}, baris {row}'**
  String balehoHistoryPosition(String size, int col, int row);

  /// No description provided for @balehoStatusPendingReview.
  ///
  /// In id, this message translates to:
  /// **'Menunggu cek'**
  String get balehoStatusPendingReview;

  /// No description provided for @balehoStatusAwaitingPayment.
  ///
  /// In id, this message translates to:
  /// **'Menunggu bayar'**
  String get balehoStatusAwaitingPayment;

  /// No description provided for @balehoStatusLive.
  ///
  /// In id, this message translates to:
  /// **'Tayang'**
  String get balehoStatusLive;

  /// No description provided for @balehoStatusPaused.
  ///
  /// In id, this message translates to:
  /// **'Ditahan'**
  String get balehoStatusPaused;

  /// No description provided for @balehoStatusRejected.
  ///
  /// In id, this message translates to:
  /// **'Ditolak'**
  String get balehoStatusRejected;

  /// No description provided for @balehoStatusCancelled.
  ///
  /// In id, this message translates to:
  /// **'Dibatalkan'**
  String get balehoStatusCancelled;

  /// No description provided for @balehoStatusExpired.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get balehoStatusExpired;

  /// Hint di riwayat untuk placement live yang H-1
  ///
  /// In id, this message translates to:
  /// **'Berakhir dalam 24 jam. Setelah selesai, pesan lagi dari sini ya.'**
  String get balehoHistoryEndingSoonHint;

  /// CTA reaktivasi setelah placement expired
  ///
  /// In id, this message translates to:
  /// **'Pesan lagi'**
  String get balehoHistoryRebookCta;

  /// Hint singkat CTA pesan lagi di riwayat
  ///
  /// In id, this message translates to:
  /// **'Pilih area kosong di papan, lalu aktifkan ulang creative lama.'**
  String get balehoHistoryRebookHint;

  /// Judul panel dilihat, tap baleho, dan tap CTA di detail pesanan
  ///
  /// In id, this message translates to:
  /// **'Performa'**
  String get balehoHistoryPerfTitle;

  /// Judul ringkasan biaya di detail pesanan Baleho
  ///
  /// In id, this message translates to:
  /// **'Biaya'**
  String get balehoHistoryStatsTitle;

  /// Judul grafik tayang harian di detail pesanan Baleho
  ///
  /// In id, this message translates to:
  /// **'7 hari terakhir'**
  String get balehoHistoryDailyTitle;

  /// Placeholder grafik harian bila data belum ada di detail Baleho
  ///
  /// In id, this message translates to:
  /// **'Belum ada data harian.'**
  String get balehoHistoryDailyEmpty;

  /// Placeholder bila quoted/CPC belum tersedia di detail Baleho
  ///
  /// In id, this message translates to:
  /// **'Belum ada ringkasan biaya untuk pesanan ini.'**
  String get balehoHistoryCostEmpty;

  /// Label hitungan impression Baleho
  ///
  /// In id, this message translates to:
  /// **'Dilihat'**
  String get balehoHistoryStatImpressions;

  /// Label hitungan tap membuka sheet detail
  ///
  /// In id, this message translates to:
  /// **'Open'**
  String get balehoHistoryStatTaps;

  /// Label hitungan klik CTA di sheet Baleho
  ///
  /// In id, this message translates to:
  /// **'Tap CTA'**
  String get balehoHistoryStatActions;

  /// CTR tap/impresi di riwayat Baleho
  ///
  /// In id, this message translates to:
  /// **'CTR {percent}%'**
  String balehoHistoryStatCtr(String percent);

  /// Rasio klik CTA per buka detail di riwayat Baleho
  ///
  /// In id, this message translates to:
  /// **'Action-rate {percent}%'**
  String balehoHistoryStatActionRate(String percent);

  /// Rasio action_success per klik CTA di riwayat Baleho
  ///
  /// In id, this message translates to:
  /// **'Sukses CTA {percent}%'**
  String balehoHistoryStatSuccessRate(String percent);

  /// Snapshot biaya pesanan di blok performa
  ///
  /// In id, this message translates to:
  /// **'Biaya Rp {amount}'**
  String balehoHistoryStatQuoted(String amount);

  /// Biaya per buka detail di riwayat Baleho
  ///
  /// In id, this message translates to:
  /// **'CPC Rp {amount}'**
  String balehoHistoryStatCpc(String amount);

  /// No description provided for @balehoValidationNeedFrame.
  ///
  /// In id, this message translates to:
  /// **'Isi minimal satu slide Baleho'**
  String get balehoValidationNeedFrame;

  /// No description provided for @balehoValidationVideoSize.
  ///
  /// In id, this message translates to:
  /// **'Video hanya untuk ukuran 4x2 atau 2x4'**
  String get balehoValidationVideoSize;

  /// No description provided for @balehoValidationVideoMax.
  ///
  /// In id, this message translates to:
  /// **'Maksimal satu video per pesanan'**
  String get balehoValidationVideoMax;

  /// No description provided for @balehoValidationMediaUrl.
  ///
  /// In id, this message translates to:
  /// **'Alamat media wajib diisi'**
  String get balehoValidationMediaUrl;

  /// No description provided for @balehoValidationAction.
  ///
  /// In id, this message translates to:
  /// **'Isi tujuan saat Baleho diketuk'**
  String get balehoValidationAction;

  /// No description provided for @balehoValidationExternalUrl.
  ///
  /// In id, this message translates to:
  /// **'Alamat website tidak valid (pakai http/https)'**
  String get balehoValidationExternalUrl;

  /// Error durasi di luar 1-30
  ///
  /// In id, this message translates to:
  /// **'Durasi harus 1 sampai 30 hari'**
  String get balehoValidationDays;

  /// Judul cuplikan ToS di form pesan Baleho
  ///
  /// In id, this message translates to:
  /// **'Tanggung jawab konten'**
  String get balehoTosTitle;

  /// Cuplikan ToS Baleho di form pesan
  ///
  /// In id, this message translates to:
  /// **'Isi Baleho dan halaman tujuan tanggung jawabmu. SambasKu boleh menolak atau menurunkan tayangan. Ubah besar setelah lolos cek = ajukan ulang.'**
  String get balehoTosBody;

  /// No description provided for @navContribute.
  ///
  /// In id, this message translates to:
  /// **'Kontribusi'**
  String get navContribute;

  /// No description provided for @navProfile.
  ///
  /// In id, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @profileSettingsTile.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get profileSettingsTile;

  /// No description provided for @profileSettingsSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Bahasa, tampilan, tentang'**
  String get profileSettingsSubtitle;

  /// No description provided for @profileGroupActivity.
  ///
  /// In id, this message translates to:
  /// **'Aktivitas saya'**
  String get profileGroupActivity;

  /// No description provided for @profileMyContributions.
  ///
  /// In id, this message translates to:
  /// **'Kontribusi Saya'**
  String get profileMyContributions;

  /// No description provided for @profileBookmarks.
  ///
  /// In id, this message translates to:
  /// **'Bookmark'**
  String get profileBookmarks;

  /// No description provided for @profileVotes.
  ///
  /// In id, this message translates to:
  /// **'Vote'**
  String get profileVotes;

  /// No description provided for @profileComments.
  ///
  /// In id, this message translates to:
  /// **'Komentar'**
  String get profileComments;

  /// No description provided for @profileGroupRole.
  ///
  /// In id, this message translates to:
  /// **'Peran'**
  String get profileGroupRole;

  /// No description provided for @profileBecomeVerifier.
  ///
  /// In id, this message translates to:
  /// **'Jadi verifikator'**
  String get profileBecomeVerifier;

  /// No description provided for @profileAnalytics.
  ///
  /// In id, this message translates to:
  /// **'Analitik'**
  String get profileAnalytics;

  /// No description provided for @profileGroupAccount.
  ///
  /// In id, this message translates to:
  /// **'Akun'**
  String get profileGroupAccount;

  /// No description provided for @profileLinkedAccounts.
  ///
  /// In id, this message translates to:
  /// **'Akun Terhubung'**
  String get profileLinkedAccounts;

  /// No description provided for @profileChangePassword.
  ///
  /// In id, this message translates to:
  /// **'Ubah Password'**
  String get profileChangePassword;

  /// No description provided for @profileCreatePassword.
  ///
  /// In id, this message translates to:
  /// **'Buat Password'**
  String get profileCreatePassword;

  /// No description provided for @profileLogin.
  ///
  /// In id, this message translates to:
  /// **'Masuk / Login'**
  String get profileLogin;

  /// No description provided for @profileRegister.
  ///
  /// In id, this message translates to:
  /// **'Daftar'**
  String get profileRegister;

  /// No description provided for @profileGroupHelp.
  ///
  /// In id, this message translates to:
  /// **'Bantuan'**
  String get profileGroupHelp;

  /// No description provided for @profileAllowNotif.
  ///
  /// In id, this message translates to:
  /// **'Izinkan notifikasi'**
  String get profileAllowNotif;

  /// No description provided for @profileAllowNotifSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Kabar saat usulanmu disetujui'**
  String get profileAllowNotifSubtitle;

  /// No description provided for @profileGroupLogout.
  ///
  /// In id, this message translates to:
  /// **'Keluar & hapus akun'**
  String get profileGroupLogout;

  /// No description provided for @profileDeleteAccount.
  ///
  /// In id, this message translates to:
  /// **'Hapus akun'**
  String get profileDeleteAccount;

  /// No description provided for @profileLogout.
  ///
  /// In id, this message translates to:
  /// **'Keluar'**
  String get profileLogout;

  /// No description provided for @profileLoggingOut.
  ///
  /// In id, this message translates to:
  /// **'Keluar...'**
  String get profileLoggingOut;

  /// No description provided for @profileEditSemantics.
  ///
  /// In id, this message translates to:
  /// **'Edit profil'**
  String get profileEditSemantics;

  /// No description provided for @profileGuestName.
  ///
  /// In id, this message translates to:
  /// **'Belum masuk'**
  String get profileGuestName;

  /// No description provided for @profileDefaultName.
  ///
  /// In id, this message translates to:
  /// **'Pengguna'**
  String get profileDefaultName;

  /// No description provided for @profileNotReadyToast.
  ///
  /// In id, this message translates to:
  /// **'Profil belum siap, coba lagi'**
  String get profileNotReadyToast;

  /// No description provided for @profileViewPublic.
  ///
  /// In id, this message translates to:
  /// **'Lihat profil publik'**
  String get profileViewPublic;

  /// CTA quote di tab Profil di bawah Lihat profil publik; buka buat Jinye
  ///
  /// In id, this message translates to:
  /// **'Agek mikerkan ape insanak'**
  String get profileJinyeComposeQuote;

  /// No description provided for @profileNotifications.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi'**
  String get profileNotifications;

  /// Dipakai sebagai subtitle: "{count} belum dibaca" (count di luar key ini)
  ///
  /// In id, this message translates to:
  /// **'belum dibaca'**
  String get profileUnreadSuffix;

  /// No description provided for @profileReviewArea.
  ///
  /// In id, this message translates to:
  /// **'Area Verifikator'**
  String get profileReviewArea;

  /// No description provided for @profileReviewPending.
  ///
  /// In id, this message translates to:
  /// **'Ada usulan yang menunggu'**
  String get profileReviewPending;

  /// No description provided for @appearanceThemeMode.
  ///
  /// In id, this message translates to:
  /// **'Mode Tema'**
  String get appearanceThemeMode;

  /// No description provided for @appearanceThemeSystem.
  ///
  /// In id, this message translates to:
  /// **'Sistem'**
  String get appearanceThemeSystem;

  /// No description provided for @appearanceThemeLight.
  ///
  /// In id, this message translates to:
  /// **'Terang'**
  String get appearanceThemeLight;

  /// No description provided for @appearanceThemeDark.
  ///
  /// In id, this message translates to:
  /// **'Gelap'**
  String get appearanceThemeDark;

  /// No description provided for @appearancePalette.
  ///
  /// In id, this message translates to:
  /// **'Warna Tema'**
  String get appearancePalette;

  /// No description provided for @appearanceFontScale.
  ///
  /// In id, this message translates to:
  /// **'Ukuran Teks'**
  String get appearanceFontScale;

  /// No description provided for @appearanceScaleSmall.
  ///
  /// In id, this message translates to:
  /// **'Kecil'**
  String get appearanceScaleSmall;

  /// No description provided for @appearanceScaleNormal.
  ///
  /// In id, this message translates to:
  /// **'Normal'**
  String get appearanceScaleNormal;

  /// No description provided for @appearanceScaleLarge.
  ///
  /// In id, this message translates to:
  /// **'Besar'**
  String get appearanceScaleLarge;

  /// No description provided for @appearanceScaleHuge.
  ///
  /// In id, this message translates to:
  /// **'Sangat Besar'**
  String get appearanceScaleHuge;

  /// No description provided for @serverTileTitle.
  ///
  /// In id, this message translates to:
  /// **'Server'**
  String get serverTileTitle;

  /// No description provided for @serverAuto.
  ///
  /// In id, this message translates to:
  /// **'Otomatis'**
  String get serverAuto;

  /// Label untuk server API utama (api.sambasku.com)
  ///
  /// In id, this message translates to:
  /// **'Server Utama'**
  String get serverPrimary;

  /// No description provided for @serverPickTitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih Server'**
  String get serverPickTitle;

  /// No description provided for @serverPing.
  ///
  /// In id, this message translates to:
  /// **'Ping'**
  String get serverPing;

  /// No description provided for @serverPinging.
  ///
  /// In id, this message translates to:
  /// **'Ping...'**
  String get serverPinging;

  /// No description provided for @serverPickHint.
  ///
  /// In id, this message translates to:
  /// **'Pilih server yang paling cepat. Hasil uji hanya menunjukkan kondisi saat ini - Render tidur setelah ~15 menit menganggur dan bisa butuh sampai 60 detik untuk bangun.'**
  String get serverPickHint;

  /// No description provided for @serverAutoSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Pakai Cloudflare, pindah sendiri kalau gagal (disarankan)'**
  String get serverAutoSubtitle;

  /// No description provided for @serverLockedHint.
  ///
  /// In id, this message translates to:
  /// **'Server terkunci: pindah otomatis ke server lain dimatikan sampai kamu pilih \"Otomatis\" lagi.'**
  String get serverLockedHint;

  /// No description provided for @errorSheetTitle.
  ///
  /// In id, this message translates to:
  /// **'Terjadi kesalahan'**
  String get errorSheetTitle;

  /// No description provided for @errorSheetOk.
  ///
  /// In id, this message translates to:
  /// **'Mengerti'**
  String get errorSheetOk;

  /// No description provided for @errorSheetClose.
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get errorSheetClose;

  /// No description provided for @errorSheetRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get errorSheetRetry;

  /// No description provided for @offlineBanner.
  ///
  /// In id, this message translates to:
  /// **'Kamu lagi offline. Kamus tetap bisa dipakai dari data lokal.'**
  String get offlineBanner;

  /// Chip saat korpus lemma dari SQLite / offline
  ///
  /// In id, this message translates to:
  /// **'Mode offline'**
  String get lemmaLocalModeChip;

  /// Label grup Settings untuk dataset lemma offline
  ///
  /// In id, this message translates to:
  /// **'Kamus lokal'**
  String get lemmaDatasetGroup;

  /// Subtitle tile OTA; {version} = release_version integer
  ///
  /// In id, this message translates to:
  /// **'Versi kamus lokal v{version}'**
  String lemmaDatasetVersion(int version);

  /// No description provided for @lemmaDatasetVersionUnknown.
  ///
  /// In id, this message translates to:
  /// **'Versi kamus lokal belum terpasang'**
  String get lemmaDatasetVersionUnknown;

  /// Tombol manual OTA dataset lemma
  ///
  /// In id, this message translates to:
  /// **'Perbarui kamus'**
  String get lemmaDatasetUpdate;

  /// No description provided for @lemmaDatasetUpdating.
  ///
  /// In id, this message translates to:
  /// **'Memperbarui…'**
  String get lemmaDatasetUpdating;

  /// No description provided for @lemmaDatasetUpdated.
  ///
  /// In id, this message translates to:
  /// **'Kamus lokal diperbarui'**
  String get lemmaDatasetUpdated;

  /// No description provided for @lemmaDatasetAlreadyLatest.
  ///
  /// In id, this message translates to:
  /// **'Kamus lokal sudah versi terbaru'**
  String get lemmaDatasetAlreadyLatest;

  /// No description provided for @lemmaDatasetNeedInternet.
  ///
  /// In id, this message translates to:
  /// **'Butuh internet untuk memperbarui kamus'**
  String get lemmaDatasetNeedInternet;

  /// No description provided for @lemmaDatasetUpdateFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memperbarui kamus. Coba lagi nanti.'**
  String get lemmaDatasetUpdateFailed;

  /// No description provided for @lemmaDatasetHashFailed.
  ///
  /// In id, this message translates to:
  /// **'File kamus rusak atau tidak cocok. Versi lama tetap dipakai.'**
  String get lemmaDatasetHashFailed;

  /// No description provided for @lemmaDatasetAppUpdateRequired.
  ///
  /// In id, this message translates to:
  /// **'Perbarui aplikasi dulu supaya bisa pakai kamus ini'**
  String get lemmaDatasetAppUpdateRequired;

  /// No description provided for @lemmaDatasetIncompatible.
  ///
  /// In id, this message translates to:
  /// **'Skema kamus tidak didukung aplikasi ini'**
  String get lemmaDatasetIncompatible;

  /// Hint di container komentar saat mode offline / sumber lokal
  ///
  /// In id, this message translates to:
  /// **'Komentar tidak tersedia di mode offline'**
  String get lemmaSocialNeedsInternet;

  /// Halaman error router; {error} = path/uri yang gagal
  ///
  /// In id, this message translates to:
  /// **'Halaman tidak ditemukan: {error}'**
  String routerNotFound(String error);

  /// No description provided for @aboutTitle.
  ///
  /// In id, this message translates to:
  /// **'Tentang'**
  String get aboutTitle;

  /// No description provided for @aboutTagline.
  ///
  /// In id, this message translates to:
  /// **'Platform digital bahasa dan budaya Sambas'**
  String get aboutTagline;

  /// Baris versi app
  ///
  /// In id, this message translates to:
  /// **'Versi {version}'**
  String aboutVersion(String version);

  /// Tagline kaki splash
  ///
  /// In id, this message translates to:
  /// **'Rumah Digital Bahasa & Budaya Sambas'**
  String get splashTagline;

  /// Label Area sponsor di splash (isi strip = plan follow-up)
  ///
  /// In id, this message translates to:
  /// **'Didukung oleh'**
  String get splashSupportedBy;

  /// No description provided for @aboutWhatTitle.
  ///
  /// In id, this message translates to:
  /// **'Apa itu SambasKu?'**
  String get aboutWhatTitle;

  /// No description provided for @aboutWhatBody.
  ///
  /// In id, this message translates to:
  /// **'Platform digital untuk belajar bahasa dan budaya Sambas. Kamu bisa mengenal dan mengeksplorasi Sambas lewat kosakata, tempat, kuliner, acara, komunitas, dan konten yang dirawat bersama warga.'**
  String get aboutWhatBody;

  /// No description provided for @aboutSponsorTitle.
  ///
  /// In id, this message translates to:
  /// **'Sponsor & Tim Kami'**
  String get aboutSponsorTitle;

  /// No description provided for @aboutSponsorBody.
  ///
  /// In id, this message translates to:
  /// **'Para pendukung operasional dan orang-orang yang merawat platform ini.'**
  String get aboutSponsorBody;

  /// No description provided for @aboutSponsorAction.
  ///
  /// In id, this message translates to:
  /// **'Lihat Sponsor & Tim Kami'**
  String get aboutSponsorAction;

  /// No description provided for @aboutSourceTitle.
  ///
  /// In id, this message translates to:
  /// **'Kode Sumber & Organisasi'**
  String get aboutSourceTitle;

  /// No description provided for @aboutSourceBody.
  ///
  /// In id, this message translates to:
  /// **'SambasKu adalah proyek open source. Kode sumbernya dirilis dengan lisensi GPLv3, jadi kamu bebas mempelajari, mengubah, dan membagikannya sesuai ketentuan lisensi. Konten dan datanya dirilis dengan lisensi CC BY-SA 4.0, jadi wajib mencantumkan sumber dan membagikan hasilnya dengan lisensi yang sama. Di GitHub juga ada profil organisasi, cara ikut serta, info sponsor, dan saluran komunitas.'**
  String get aboutSourceBody;

  /// No description provided for @aboutSourceAction.
  ///
  /// In id, this message translates to:
  /// **'Buka di GitHub'**
  String get aboutSourceAction;

  /// Judul blok daftar pustaka open source di halaman Tentang
  ///
  /// In id, this message translates to:
  /// **'Pustaka sumber terbuka'**
  String get aboutOssTitle;

  /// No description provided for @aboutOssBody.
  ///
  /// In id, this message translates to:
  /// **'Daftar pustaka langsung di pubspec.yaml beserta lisensi sumber terbukanya.'**
  String get aboutOssBody;

  /// No description provided for @aboutOssAction.
  ///
  /// In id, this message translates to:
  /// **'Lihat daftar pustaka'**
  String get aboutOssAction;

  /// No description provided for @aboutOssListTitle.
  ///
  /// In id, this message translates to:
  /// **'Pustaka sumber terbuka'**
  String get aboutOssListTitle;

  /// No description provided for @aboutOssEmpty.
  ///
  /// In id, this message translates to:
  /// **'Daftar pustaka belum tersedia.'**
  String get aboutOssEmpty;

  /// No description provided for @aboutOssLoading.
  ///
  /// In id, this message translates to:
  /// **'Memuat daftar pustaka'**
  String get aboutOssLoading;

  /// No description provided for @aboutOssUnknown.
  ///
  /// In id, this message translates to:
  /// **'Lisensi sumber terbuka'**
  String get aboutOssUnknown;

  /// No description provided for @aboutSponsorshipTitle.
  ///
  /// In id, this message translates to:
  /// **'Sponsor & Tim Kami'**
  String get aboutSponsorshipTitle;

  /// No description provided for @aboutTabSponsors.
  ///
  /// In id, this message translates to:
  /// **'Sponsor & Mitra'**
  String get aboutTabSponsors;

  /// No description provided for @aboutTabTeam.
  ///
  /// In id, this message translates to:
  /// **'Tim Kami'**
  String get aboutTabTeam;

  /// Chip filter Tim di halaman Tim Kami
  ///
  /// In id, this message translates to:
  /// **'Tim'**
  String get aboutChipTeam;

  /// Chip filter Verifikator di halaman Tim Kami
  ///
  /// In id, this message translates to:
  /// **'Verifikator'**
  String get aboutChipVerifiers;

  /// Chip filter Warga di halaman Tim Kami
  ///
  /// In id, this message translates to:
  /// **'Warga'**
  String get aboutChipContributors;

  /// Empty state chip Tim/Verifikator/Kontributor
  ///
  /// In id, this message translates to:
  /// **'Belum ada data di sini.'**
  String get aboutTeamChipEmpty;

  /// Subtitle chip Tim di halaman Tim Kami
  ///
  /// In id, this message translates to:
  /// **'Anggota yang merawat SambasKu - produk, data, dan komunitas.'**
  String get aboutTeamSectionBody;

  /// Subtitle chip Verifikator di halaman Tim Kami
  ///
  /// In id, this message translates to:
  /// **'Memeriksa usulan warga supaya konten tetap akurat dan layak tayang.'**
  String get aboutVerifiersSectionBody;

  /// Subtitle chip Warga di halaman Tim Kami
  ///
  /// In id, this message translates to:
  /// **'Mengusulkan kata, perbaikan, dan rekaman suara. Entri tayang setelah diverifikasi.'**
  String get aboutContributorsSectionBody;

  /// No description provided for @aboutSupportTitle.
  ///
  /// In id, this message translates to:
  /// **'Ingin ikut mendukung?'**
  String get aboutSupportTitle;

  /// No description provided for @aboutSupportBody.
  ///
  /// In id, this message translates to:
  /// **'Dukungan bisa lewat GitHub Sponsors atau Saweria. Detail kerja sama ada di profil organisasi kami di GitHub.'**
  String get aboutSupportBody;

  /// No description provided for @aboutTogetherTitle.
  ///
  /// In id, this message translates to:
  /// **'Bersama warga Sambas'**
  String get aboutTogetherTitle;

  /// No description provided for @aboutTogetherBody.
  ///
  /// In id, this message translates to:
  /// **'Platform ini dirawat orang-orang yang mengusulkan konten, memeriksa entri, dan merekam pelafalan.'**
  String get aboutTogetherBody;

  /// No description provided for @aboutContributorsTitle.
  ///
  /// In id, this message translates to:
  /// **'Warga'**
  String get aboutContributorsTitle;

  /// No description provided for @aboutContributorsBody.
  ///
  /// In id, this message translates to:
  /// **'Mengusulkan kata, perbaikan, dan merekam cara mengucapkan supaya bisa didengar. Entri tayang setelah verifikasi.'**
  String get aboutContributorsBody;

  /// No description provided for @aboutVerifiersTitle.
  ///
  /// In id, this message translates to:
  /// **'Verifikator'**
  String get aboutVerifiersTitle;

  /// No description provided for @aboutVerifiersBody.
  ///
  /// In id, this message translates to:
  /// **'Memeriksa usulan sebelum tayang.'**
  String get aboutVerifiersBody;

  /// No description provided for @aboutSponsorsSectionTitle.
  ///
  /// In id, this message translates to:
  /// **'Sponsor & Mitra'**
  String get aboutSponsorsSectionTitle;

  /// No description provided for @aboutSponsorsTooltip.
  ///
  /// In id, this message translates to:
  /// **'Sponsor: pemberi dana atau barang untuk biaya operasional (domain, server, honorarium). Mitra: rekan kerja sama yang berkontribusi dana, tenaga, materi, atau data. Nama semua pendukung kami cantumkan sebagai apresiasi atas dukungannya.'**
  String get aboutSponsorsTooltip;

  /// Subtitle band kaca hero halaman Sponsor
  ///
  /// In id, this message translates to:
  /// **'Yang mendukung operasional SambasKu.'**
  String get aboutSponsorsHeroSubtitle;

  /// Label aksesibilitas cover hero halaman Sponsor
  ///
  /// In id, this message translates to:
  /// **'Ilustrasi sponsor dan mitra SambasKu'**
  String get aboutSponsorsHeroSemantics;

  /// Empty state daftar sponsor kosong
  ///
  /// In id, this message translates to:
  /// **'Belum ada sponsor untuk saat ini'**
  String get aboutSponsorsEmptyTitle;

  /// Judul CTA soft di tab Sponsor
  ///
  /// In id, this message translates to:
  /// **'Ingin mendukung SambasKu?'**
  String get aboutSponsorsCtaTitle;

  /// Body CTA soft di tab Sponsor
  ///
  /// In id, this message translates to:
  /// **'Kenali peluang kerja sama dan berbagai bentuk dukungan yang bisa kamu berikan.'**
  String get aboutSponsorsCtaBody;

  /// CTA ke halaman form sponsorship
  ///
  /// In id, this message translates to:
  /// **'Lihat peluang kerja sama'**
  String get aboutSponsorsCtaAction;

  /// Judul halaman form/penawaran sponsorship
  ///
  /// In id, this message translates to:
  /// **'Sponsorship'**
  String get aboutSponsorshipFormTitle;

  /// Placeholder body halaman sponsorship form
  ///
  /// In id, this message translates to:
  /// **'Konten akan segera hadir. Nanti di sini ada penawaran dan manfaat yang kamu dapat.'**
  String get aboutSponsorshipFormComingSoon;

  /// Subtitle band kaca hero halaman Tim Kami
  ///
  /// In id, this message translates to:
  /// **'Orang-orang yang merawat SambasKu.'**
  String get aboutTeamHeroSubtitle;

  /// Label aksesibilitas cover hero halaman Tim Kami
  ///
  /// In id, this message translates to:
  /// **'Ilustrasi tim yang merawat SambasKu'**
  String get aboutTeamHeroSemantics;

  /// Judul daftar users.is_team di tab Tim Kami
  ///
  /// In id, this message translates to:
  /// **'Inti Tim'**
  String get aboutTeamCoreTitle;

  /// Tombol load more daftar nama kontributor
  ///
  /// In id, this message translates to:
  /// **'Muat lebih banyak'**
  String get aboutContributorsLoadMore;

  /// No description provided for @aboutOpenWebsiteFailed.
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa membuka website'**
  String get aboutOpenWebsiteFailed;

  /// No description provided for @aboutOpenWebsiteTooltip.
  ///
  /// In id, this message translates to:
  /// **'Buka website'**
  String get aboutOpenWebsiteTooltip;

  /// Toast gagal membuka mailto dari CTA gabung tim
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa membuka aplikasi email'**
  String get aboutOpenEmailFailed;

  /// Judul halaman sektor yang bisa ikut Tim SambasKu
  ///
  /// In id, this message translates to:
  /// **'Siapa yang bisa terlibat'**
  String get aboutContributeWhoTitle;

  /// Intro halaman sektor yang bisa terlibat
  ///
  /// In id, this message translates to:
  /// **'Kami terbuka untuk banyak keahlian. Kalau minatmu ada di daftar ini - atau dekat dengannya - ceritakan lewat email di bawah.'**
  String get aboutContributeWhoIntro;

  /// Sektor: penggiat budaya
  ///
  /// In id, this message translates to:
  /// **'Penggiat budaya'**
  String get aboutContributeSectorCultureTitle;

  /// Deskripsi sektor penggiat budaya
  ///
  /// In id, this message translates to:
  /// **'Adat, seni, sejarah lokal, dan praktik budaya Sambas.'**
  String get aboutContributeSectorCultureBody;

  /// Sektor: bahasa
  ///
  /// In id, this message translates to:
  /// **'Bahasa'**
  String get aboutContributeSectorLanguageTitle;

  /// Deskripsi sektor bahasa
  ///
  /// In id, this message translates to:
  /// **'Penutur, peneliti, atau pengajar bahasa Sambas dan padanan.'**
  String get aboutContributeSectorLanguageBody;

  /// Sektor: programmer
  ///
  /// In id, this message translates to:
  /// **'Programmer'**
  String get aboutContributeSectorProgrammerTitle;

  /// Deskripsi sektor programmer
  ///
  /// In id, this message translates to:
  /// **'Mobile, web, API, infrastruktur, dan tooling open source.'**
  String get aboutContributeSectorProgrammerBody;

  /// Sektor: data analis
  ///
  /// In id, this message translates to:
  /// **'Data analis'**
  String get aboutContributeSectorDataTitle;

  /// Deskripsi sektor data analis
  ///
  /// In id, this message translates to:
  /// **'Kualitas data kamus, struktur entri, dan insight dari aktivitas warga.'**
  String get aboutContributeSectorDataBody;

  /// Sektor: designer
  ///
  /// In id, this message translates to:
  /// **'Designer'**
  String get aboutContributeSectorDesignTitle;

  /// Deskripsi sektor designer
  ///
  /// In id, this message translates to:
  /// **'UI/UX, ilustrasi, identitas visual, dan aset share.'**
  String get aboutContributeSectorDesignBody;

  /// Sektor: penulis editorial
  ///
  /// In id, this message translates to:
  /// **'Penulis & editorial'**
  String get aboutContributeSectorWritingTitle;

  /// Deskripsi sektor penulis
  ///
  /// In id, this message translates to:
  /// **'Salinan UI, ensiklopedia, panduan kontribusi, dan review teks.'**
  String get aboutContributeSectorWritingBody;

  /// Sektor: media dokumentasi
  ///
  /// In id, this message translates to:
  /// **'Foto, audio & dokumentasi'**
  String get aboutContributeSectorMediaTitle;

  /// Deskripsi sektor media
  ///
  /// In id, this message translates to:
  /// **'Foto lapangan, rekaman ucapan, video singkat, dan arsip visual.'**
  String get aboutContributeSectorMediaBody;

  /// Sektor: komunitas relawan
  ///
  /// In id, this message translates to:
  /// **'Komunitas & relawan'**
  String get aboutContributeSectorCommunityTitle;

  /// Deskripsi sektor komunitas
  ///
  /// In id, this message translates to:
  /// **'Fasilitasi warga, acara, kemitraan, dan penyebaran SambasKu.'**
  String get aboutContributeSectorCommunityBody;

  /// Sektor: pemetaan
  ///
  /// In id, this message translates to:
  /// **'Pemetaan & tempat'**
  String get aboutContributeSectorMapTitle;

  /// Deskripsi sektor pemetaan
  ///
  /// In id, this message translates to:
  /// **'Peta wisata, usaha, kuliner, dan data wilayah Sambas.'**
  String get aboutContributeSectorMapBody;

  /// Label aksi entry Tim ke halaman sektor kontribusi
  ///
  /// In id, this message translates to:
  /// **'Lihat peluang'**
  String get aboutContributeWhoEntryAction;

  /// Judul CTA mailto di halaman siapa yang bisa berkontribusi
  ///
  /// In id, this message translates to:
  /// **'Tertarik untuk ikut berkontribusi?'**
  String get aboutTeamCtaTitle;

  /// Isi CTA mailto di halaman siapa yang bisa berkontribusi
  ///
  /// In id, this message translates to:
  /// **'Ceritakan sedikit tentang dirimu dan hal yang ingin kamu bagikan bersama kami.'**
  String get aboutTeamCtaBody;

  /// Label aksi di area tappable mailto gabung Tim
  ///
  /// In id, this message translates to:
  /// **'Kirim email'**
  String get aboutTeamCtaAction;

  /// Alamat email kontak Tim yang ditampilkan di CTA
  ///
  /// In id, this message translates to:
  /// **'mail@sambasku.com'**
  String get aboutTeamCtaEmail;

  /// Judul CTA ajukan jadi verifikator di halaman Tim Kami
  ///
  /// In id, this message translates to:
  /// **'Mau jadi verifikator?'**
  String get aboutVerifierCtaTitle;

  /// Isi CTA ajukan jadi verifikator di halaman Tim Kami
  ///
  /// In id, this message translates to:
  /// **'Bantu periksa usulan warga supaya konten tetap akurat. Ajukan diri lewat formulir singkat.'**
  String get aboutVerifierCtaBody;

  /// Label tombol buka formulir pengajuan verifikator
  ///
  /// In id, this message translates to:
  /// **'Ajukan diri'**
  String get aboutVerifierCtaAction;

  /// Banner update
  ///
  /// In id, this message translates to:
  /// **'Versi {version} sudah tersedia'**
  String updateAvailableTitle(String version);

  /// No description provided for @updateAvailableBody.
  ///
  /// In id, this message translates to:
  /// **'Update biar dapat fitur terbaru dan perbaikan bug ya.'**
  String get updateAvailableBody;

  /// No description provided for @updateNow.
  ///
  /// In id, this message translates to:
  /// **'Update sekarang'**
  String get updateNow;

  /// No description provided for @updateLater.
  ///
  /// In id, this message translates to:
  /// **'Nanti'**
  String get updateLater;

  /// No description provided for @reportBugTitle.
  ///
  /// In id, this message translates to:
  /// **'Laporkan Masalah'**
  String get reportBugTitle;

  /// No description provided for @reportBugGuestAnonymous.
  ///
  /// In id, this message translates to:
  /// **'Laporan kamu dikirim sebagai Anonim'**
  String get reportBugGuestAnonymous;

  /// No description provided for @reportBugGuestLoginHint.
  ///
  /// In id, this message translates to:
  /// **'Login untuk bisa melampirkan screenshot'**
  String get reportBugGuestLoginHint;

  /// No description provided for @reportBugDescriptionLabel.
  ///
  /// In id, this message translates to:
  /// **'Keterangan'**
  String get reportBugDescriptionLabel;

  /// No description provided for @reportBugDescriptionHint.
  ///
  /// In id, this message translates to:
  /// **'Ceritakan apa yang terjadi, langkah reproduksi, dan yang kamu harapkan'**
  String get reportBugDescriptionHint;

  /// No description provided for @reportBugAttachmentsLabel.
  ///
  /// In id, this message translates to:
  /// **'Lampiran (opsional, maks 4)'**
  String get reportBugAttachmentsLabel;

  /// No description provided for @reportBugSubmit.
  ///
  /// In id, this message translates to:
  /// **'Kirim'**
  String get reportBugSubmit;

  /// No description provided for @reportBugSubmitting.
  ///
  /// In id, this message translates to:
  /// **'Mengirim...'**
  String get reportBugSubmitting;

  /// No description provided for @reportBugThanks.
  ///
  /// In id, this message translates to:
  /// **'Terima kasih, laporan kamu sudah kami terima'**
  String get reportBugThanks;

  /// No description provided for @reportBugWaitUpload.
  ///
  /// In id, this message translates to:
  /// **'Tunggu upload gambar selesai'**
  String get reportBugWaitUpload;

  /// No description provided for @reportBugAllImagesFailedTitle.
  ///
  /// In id, this message translates to:
  /// **'Semua gambar gagal'**
  String get reportBugAllImagesFailedTitle;

  /// No description provided for @reportBugAllImagesFailedBody.
  ///
  /// In id, this message translates to:
  /// **'Keterangan tetap bisa dikirim tanpa lampiran. Lanjutkan?'**
  String get reportBugAllImagesFailedBody;

  /// No description provided for @reportBugImagesUnavailableTitle.
  ///
  /// In id, this message translates to:
  /// **'Gambar tidak bisa diunggah'**
  String get reportBugImagesUnavailableTitle;

  /// No description provided for @reportBugImagesUnavailableBody.
  ///
  /// In id, this message translates to:
  /// **'Penyimpanan gambar sedang tidak tersedia. Kirim laporan tanpa lampiran?'**
  String get reportBugImagesUnavailableBody;

  /// No description provided for @reportBugSendWithoutImages.
  ///
  /// In id, this message translates to:
  /// **'Kirim tanpa gambar'**
  String get reportBugSendWithoutImages;

  /// No description provided for @reportBugCancel.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get reportBugCancel;

  /// No description provided for @reportBugGenericError.
  ///
  /// In id, this message translates to:
  /// **'Terjadi kesalahan, coba lagi'**
  String get reportBugGenericError;

  /// No description provided for @reportBugTimeout.
  ///
  /// In id, this message translates to:
  /// **'Server lama merespons. Coba lagi dalam beberapa saat.'**
  String get reportBugTimeout;

  /// No description provided for @reportBugConnectionError.
  ///
  /// In id, this message translates to:
  /// **'Gagal terhubung ke server. Coba lagi dalam beberapa saat.'**
  String get reportBugConnectionError;

  /// Pesan server + sisa detik
  ///
  /// In id, this message translates to:
  /// **'{message} Coba lagi dalam {seconds} detik.'**
  String reportBugRateLimited(String message, String seconds);

  /// No description provided for @reportEntryTitle.
  ///
  /// In id, this message translates to:
  /// **'Laporkan entri'**
  String get reportEntryTitle;

  /// No description provided for @reportPhotoTitle.
  ///
  /// In id, this message translates to:
  /// **'Laporkan foto'**
  String get reportPhotoTitle;

  /// Judul sheet laporkan satu baris makna (#253)
  ///
  /// In id, this message translates to:
  /// **'Laporkan makna'**
  String get reportMeaningTitle;

  /// No description provided for @reportEntryBody.
  ///
  /// In id, this message translates to:
  /// **'Untuk entri yang tidak layak tayang. Perbaikan isi tetap lewat Usulkan perubahan.'**
  String get reportEntryBody;

  /// No description provided for @reportPhotoBody.
  ///
  /// In id, this message translates to:
  /// **'Laporkan foto ini ke tim Sambasku untuk ditinjau.'**
  String get reportPhotoBody;

  /// Body sheet laporkan makna (#253)
  ///
  /// In id, this message translates to:
  /// **'Laporkan makna yang kurang sesuai. Tim verifikator akan meninjau.'**
  String get reportMeaningBody;

  /// No description provided for @reportReasonNotSambas.
  ///
  /// In id, this message translates to:
  /// **'Bukan kosakata Sambas'**
  String get reportReasonNotSambas;

  /// No description provided for @reportReasonInaccurate.
  ///
  /// In id, this message translates to:
  /// **'Arti atau ejaan salah'**
  String get reportReasonInaccurate;

  /// No description provided for @reportReasonDuplicate.
  ///
  /// In id, this message translates to:
  /// **'Duplikat entri lain'**
  String get reportReasonDuplicate;

  /// No description provided for @reportReasonInappropriate.
  ///
  /// In id, this message translates to:
  /// **'Tidak pantas'**
  String get reportReasonInappropriate;

  /// No description provided for @reportReasonVulgar.
  ///
  /// In id, this message translates to:
  /// **'Kata kasar/vulgar'**
  String get reportReasonVulgar;

  /// No description provided for @reportReasonSpam.
  ///
  /// In id, this message translates to:
  /// **'Spam'**
  String get reportReasonSpam;

  /// No description provided for @reportReasonOther.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get reportReasonOther;

  /// No description provided for @reportImageViolence.
  ///
  /// In id, this message translates to:
  /// **'Foto berisi kekerasan'**
  String get reportImageViolence;

  /// No description provided for @reportImageSexual.
  ///
  /// In id, this message translates to:
  /// **'Foto berisi konten seksual'**
  String get reportImageSexual;

  /// No description provided for @reportImageInappropriate.
  ///
  /// In id, this message translates to:
  /// **'Foto tidak pantas'**
  String get reportImageInappropriate;

  /// No description provided for @reportNoteRequiredToast.
  ///
  /// In id, this message translates to:
  /// **'Catatan wajib diisi untuk alasan ini'**
  String get reportNoteRequiredToast;

  /// No description provided for @reportNoteWithChip.
  ///
  /// In id, this message translates to:
  /// **'{chip}. Catatan: {note}'**
  String reportNoteWithChip(String chip, String note);

  /// No description provided for @reportNoteLabelRequired.
  ///
  /// In id, this message translates to:
  /// **'Catatan wajib'**
  String get reportNoteLabelRequired;

  /// No description provided for @reportNoteLabelOptional.
  ///
  /// In id, this message translates to:
  /// **'Catatan (opsional)'**
  String get reportNoteLabelOptional;

  /// No description provided for @reportSubmit.
  ///
  /// In id, this message translates to:
  /// **'Kirim laporan'**
  String get reportSubmit;

  /// No description provided for @reportSubmitting.
  ///
  /// In id, this message translates to:
  /// **'Mengirim...'**
  String get reportSubmitting;

  /// No description provided for @reportPantunAction.
  ///
  /// In id, this message translates to:
  /// **'Laporkan'**
  String get reportPantunAction;

  /// No description provided for @reportPantunTitle.
  ///
  /// In id, this message translates to:
  /// **'Laporkan pantun'**
  String get reportPantunTitle;

  /// No description provided for @reportPantunSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Laporanmu ditinjau tim Sambasku. Pantun tetap tayang sampai diputuskan.'**
  String get reportPantunSubtitle;

  /// No description provided for @reportPantunInappropriate.
  ///
  /// In id, this message translates to:
  /// **'Tidak pantas'**
  String get reportPantunInappropriate;

  /// No description provided for @reportPantunSexual.
  ///
  /// In id, this message translates to:
  /// **'Konten seksual'**
  String get reportPantunSexual;

  /// No description provided for @reportPantunHarassment.
  ///
  /// In id, this message translates to:
  /// **'Pelecehan atau perundungan'**
  String get reportPantunHarassment;

  /// No description provided for @reportPantunHateSpeech.
  ///
  /// In id, this message translates to:
  /// **'Ujaran kebencian'**
  String get reportPantunHateSpeech;

  /// No description provided for @reportPantunSpam.
  ///
  /// In id, this message translates to:
  /// **'Spam'**
  String get reportPantunSpam;

  /// Alasan laporan: audio atau teks bukan pantun
  ///
  /// In id, this message translates to:
  /// **'Bukan pantun / rekaman acak'**
  String get reportPantunNotAPantun;

  /// No description provided for @reportPantunOther.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get reportPantunOther;

  /// No description provided for @reportPantunSent.
  ///
  /// In id, this message translates to:
  /// **'Terima kasih, laporanmu sudah kami terima'**
  String get reportPantunSent;

  /// No description provided for @reportPantunLoginFirst.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu ya untuk melaporkan pantun'**
  String get reportPantunLoginFirst;

  /// No description provided for @searchMissTitle.
  ///
  /// In id, this message translates to:
  /// **'Dicari warga'**
  String get searchMissTitle;

  /// No description provided for @searchMissHint.
  ///
  /// In id, this message translates to:
  /// **'Pilih kata yang warga cari tapi belum ada, nanti form usulannya terbuka.'**
  String get searchMissHint;

  /// Subjudul hero halaman Dicari warga
  ///
  /// In id, this message translates to:
  /// **'Kata-kata yang dicari warga tapi belum ada di kamus.'**
  String get searchMissHeroSubtitle;

  /// Label semantics gambar hero halaman Dicari warga
  ///
  /// In id, this message translates to:
  /// **'Ilustrasi anak bingung mencari kata di ponsel dan tidak ketemu'**
  String get searchMissHeroSemantics;

  /// No description provided for @searchMissLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat daftar pencarian'**
  String get searchMissLoadFailed;

  /// No description provided for @searchMissEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada kata yang dicari warga. Coba lagi dalam beberapa saat, atau usulkan kata baru dari menu di atas.'**
  String get searchMissEmpty;

  /// No description provided for @searchMissDirectionIdToSbs.
  ///
  /// In id, this message translates to:
  /// **'Indonesia → Sambas'**
  String get searchMissDirectionIdToSbs;

  /// No description provided for @searchMissDirectionSbsToId.
  ///
  /// In id, this message translates to:
  /// **'Sambas → Indonesia'**
  String get searchMissDirectionSbsToId;

  /// No description provided for @searchMissHitCount.
  ///
  /// In id, this message translates to:
  /// **'{count}× dicari'**
  String searchMissHitCount(String count);

  /// No description provided for @voteLoginPrompt.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk memberi vote'**
  String get voteLoginPrompt;

  /// Label progress bar vote makna menuju ambang Voting Warga (+5)
  ///
  /// In id, this message translates to:
  /// **'Menuju verifikasi warga'**
  String get voteTrustProgressLabel;

  /// Isi popover info: penjelasan ambang Voting Warga di progress bar makna
  ///
  /// In id, this message translates to:
  /// **'Bar kiri hijau (setuju) vs kanan merah (kurang setuju), saling merebut proporsi suara. Terverifikasi otomatis bila net minimal +5 dari sedikitnya 5 pemilih; ditolak otomatis bila net maksimal -5 dari sedikitnya 5 pemilih.'**
  String get voteTrustProgressInfo;

  /// semanticsLabel tombol info yang membuka penjelasan Voting Warga
  ///
  /// In id, this message translates to:
  /// **'Info verifikasi warga'**
  String get voteTrustProgressInfoSemantics;

  /// Label tipe inbox: makna auto-verif Voting Warga
  ///
  /// In id, this message translates to:
  /// **'Makna terverifikasi warga'**
  String get notificationTypeMeaningAutoVerified;

  /// Label tipe inbox: makna needs_review setelah downvote massal
  ///
  /// In id, this message translates to:
  /// **'Makna perlu ditinjau'**
  String get notificationTypeMeaningNeedsReview;

  /// Aksi header tab Kontribusi (verifikator): pintasan form usul kata
  ///
  /// In id, this message translates to:
  /// **'Usul kata baru'**
  String get activityVoteDeckSuggestWord;

  /// No description provided for @voteDeckLoginPrompt.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk menilai kata'**
  String get voteDeckLoginPrompt;

  /// No description provided for @voteDeckLoginCta.
  ///
  /// In id, this message translates to:
  /// **'Masuk'**
  String get voteDeckLoginCta;

  /// No description provided for @voteDeckHelper.
  ///
  /// In id, this message translates to:
  /// **'Bantu nilai agar arti kata lebih akurat'**
  String get voteDeckHelper;

  /// Landscape: dua baris di atas kolom aksi. {more} = "+" bila masih ada kartu berikutnya
  ///
  /// In id, this message translates to:
  /// **'sisa\n{count}{more}'**
  String voteDeckRemaining(String count, String more);

  /// Portrait: satu baris di header deck. {more} = "+" bila masih ada kartu berikutnya
  ///
  /// In id, this message translates to:
  /// **'sisa {count}{more}'**
  String voteDeckRemainingInline(String count, String more);

  /// No description provided for @voteDeckSubmitFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyimpan penilaian'**
  String get voteDeckSubmitFailed;

  /// No description provided for @voteDeckSessionEnded.
  ///
  /// In id, this message translates to:
  /// **'Sesi berakhir. Silakan masuk kembali.'**
  String get voteDeckSessionEnded;

  /// No description provided for @voteDeckLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat antrean penilaian. Ketuk refresh di atas untuk coba lagi.'**
  String get voteDeckLoadFailed;

  /// No description provided for @voteDeckEmpty.
  ///
  /// In id, this message translates to:
  /// **'Antrean kosakata voting saat ini sedang kosong. Terima kasih sudah membantu meningkatkan kualitas lemma di SambasKu.'**
  String get voteDeckEmpty;

  /// No description provided for @voteDeckSavedFromDetail.
  ///
  /// In id, this message translates to:
  /// **'Penilaian dari detail tersimpan'**
  String get voteDeckSavedFromDetail;

  /// Semantics tap lemma di kartu vote deck ke halaman detail kata
  ///
  /// In id, this message translates to:
  /// **'Buka detail lemma'**
  String get voteDeckOpenDetail;

  /// No description provided for @voteDeckRewound.
  ///
  /// In id, this message translates to:
  /// **'Kartu sebelumnya dikembalikan.'**
  String get voteDeckRewound;

  /// No description provided for @voteDeckFix.
  ///
  /// In id, this message translates to:
  /// **'Perbaiki'**
  String get voteDeckFix;

  /// No description provided for @voteDeckFixSemantics.
  ///
  /// In id, this message translates to:
  /// **'Perbaiki kata ini'**
  String get voteDeckFixSemantics;

  /// No description provided for @voteDeckProcessing.
  ///
  /// In id, this message translates to:
  /// **'Memproses…'**
  String get voteDeckProcessing;

  /// No description provided for @voteDeckRewindSemantics.
  ///
  /// In id, this message translates to:
  /// **'Kembali ke kartu sebelumnya'**
  String get voteDeckRewindSemantics;

  /// No description provided for @voteDeckSkip.
  ///
  /// In id, this message translates to:
  /// **'Lewati'**
  String get voteDeckSkip;

  /// No description provided for @voteDeckDisagree.
  ///
  /// In id, this message translates to:
  /// **'Perlu dicek ulang'**
  String get voteDeckDisagree;

  /// No description provided for @voteDeckAgree.
  ///
  /// In id, this message translates to:
  /// **'Sudah pas'**
  String get voteDeckAgree;

  /// No description provided for @voteSemanticsUpvote.
  ///
  /// In id, this message translates to:
  /// **'Upvote'**
  String get voteSemanticsUpvote;

  /// No description provided for @voteSemanticsDownvote.
  ///
  /// In id, this message translates to:
  /// **'Downvote'**
  String get voteSemanticsDownvote;

  /// Kontrol di baris vote yang membuka daftar pemilih
  ///
  /// In id, this message translates to:
  /// **'Lihat'**
  String get voteSeeVoters;

  /// Semantics kontrol daftar pemilih
  ///
  /// In id, this message translates to:
  /// **'Lihat yang menilai'**
  String get voteSeeVotersSemantics;

  /// Judul sheet daftar pemilih
  ///
  /// In id, this message translates to:
  /// **'Yang menilai'**
  String get voteVotersTitle;

  /// Sheet pemilih saat daftar kosong
  ///
  /// In id, this message translates to:
  /// **'Belum ada yang menilai.'**
  String get voteVotersEmpty;

  /// Sheet pemilih saat muat gagal
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat yang menilai. Coba lagi.'**
  String get voteVotersLoadFailed;

  /// Tombol ulang muat daftar pemilih
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get voteVotersRetry;

  /// Tombol halaman berikutnya daftar pemilih
  ///
  /// In id, this message translates to:
  /// **'Muat lagi'**
  String get voteVotersLoadMore;

  /// No description provided for @voteMeaningOrder.
  ///
  /// In id, this message translates to:
  /// **'Makna ke-{order} dari {count}'**
  String voteMeaningOrder(int order, int count);

  /// No description provided for @voteEntryType.
  ///
  /// In id, this message translates to:
  /// **'Jenis entri'**
  String get voteEntryType;

  /// Judul tile shortcut ubah kelas di kartu vote
  ///
  /// In id, this message translates to:
  /// **'Kelas kata'**
  String get voteDeckWordClass;

  /// Placeholder tile kelas bila makna belum punya kelas
  ///
  /// In id, this message translates to:
  /// **'Atur kelas'**
  String get voteDeckWordClassUnset;

  /// reason_text API saat shortcut kelas dari vote deck
  ///
  /// In id, this message translates to:
  /// **'Ubah kelas kata'**
  String get voteDeckWordClassReason;

  /// No description provided for @voteDeckWordClassLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat kelas kata'**
  String get voteDeckWordClassLoadFailed;

  /// No description provided for @voteDeckWordClassSubmitFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengirim usulan kelas kata. Coba lagi dalam beberapa saat.'**
  String get voteDeckWordClassSubmitFailed;

  /// No description provided for @commentLoginPrompt.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk berkomentar'**
  String get commentLoginPrompt;

  /// No description provided for @commentLoginComposerPrompt.
  ///
  /// In id, this message translates to:
  /// **'Masuk untuk menulis komentar'**
  String get commentLoginComposerPrompt;

  /// No description provided for @commentSent.
  ///
  /// In id, this message translates to:
  /// **'Komentar terkirim'**
  String get commentSent;

  /// Chip lampirkan foto di composer komentar
  ///
  /// In id, this message translates to:
  /// **'Foto'**
  String get commentAddPhoto;

  /// Chip composer komentar: buka sheet katalog stiker
  ///
  /// In id, this message translates to:
  /// **'Stiker'**
  String get commentAddSticker;

  /// Hapus stiker yang sedang di-staging di composer
  ///
  /// In id, this message translates to:
  /// **'Lepas stiker'**
  String get commentRemoveSticker;

  /// Chip foto komentar status pending_review
  ///
  /// In id, this message translates to:
  /// **'Foto menunggu pengecekan'**
  String get commentPhotoPending;

  /// Toast setelah kirim komentar dengan foto staging
  ///
  /// In id, this message translates to:
  /// **'Foto sedang dicek tim kami'**
  String get commentPhotoCheckedNote;

  /// No description provided for @commentPhotoUploadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengunggah foto'**
  String get commentPhotoUploadFailed;

  /// No description provided for @commentPhotoUploading.
  ///
  /// In id, this message translates to:
  /// **'Mengunggah foto…'**
  String get commentPhotoUploading;

  /// Aksi hapus pratinjau foto di composer komentar
  ///
  /// In id, this message translates to:
  /// **'Hapus foto'**
  String get commentRemovePhoto;

  /// No description provided for @commentBodyOrPhotoRequired.
  ///
  /// In id, this message translates to:
  /// **'Komentar, foto, atau stiker wajib diisi'**
  String get commentBodyOrPhotoRequired;

  /// No description provided for @commentRecordTitle.
  ///
  /// In id, this message translates to:
  /// **'Rekam komentar suara'**
  String get commentRecordTitle;

  /// No description provided for @commentRecordBody.
  ///
  /// In id, this message translates to:
  /// **'Maksimal 60 detik. Caption teks bisa ditambahkan di kolom sebelum merekam.'**
  String get commentRecordBody;

  /// No description provided for @commentRecordSubmit.
  ///
  /// In id, this message translates to:
  /// **'Kirim rekaman'**
  String get commentRecordSubmit;

  /// No description provided for @commentDeleteTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus komentar?'**
  String get commentDeleteTitle;

  /// No description provided for @commentDeleteBody.
  ///
  /// In id, this message translates to:
  /// **'Komentar akan ditandai sebagai dihapus oleh penulis.'**
  String get commentDeleteBody;

  /// No description provided for @commentDeleteConfirm.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get commentDeleteConfirm;

  /// No description provided for @commentDeleteCancel.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get commentDeleteCancel;

  /// No description provided for @commentDeleted.
  ///
  /// In id, this message translates to:
  /// **'Komentar dihapus'**
  String get commentDeleted;

  /// Label meta komentar/balasan pernah disunting
  ///
  /// In id, this message translates to:
  /// **'Diedit'**
  String get commentEdited;

  /// Aksesibilitas tombol sunting komentar
  ///
  /// In id, this message translates to:
  /// **'Sunting komentar'**
  String get commentEdit;

  /// No description provided for @commentEditTitle.
  ///
  /// In id, this message translates to:
  /// **'Sunting komentar'**
  String get commentEditTitle;

  /// No description provided for @commentEditSave.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get commentEditSave;

  /// No description provided for @commentEditSuccess.
  ///
  /// In id, this message translates to:
  /// **'Komentar diperbarui'**
  String get commentEditSuccess;

  /// No description provided for @commentEditEmpty.
  ///
  /// In id, this message translates to:
  /// **'Komentar tidak boleh kosong'**
  String get commentEditEmpty;

  /// No description provided for @commentEditFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyunting komentar'**
  String get commentEditFailed;

  /// No description provided for @commentEditHistoryTitle.
  ///
  /// In id, this message translates to:
  /// **'Riwayat sunting'**
  String get commentEditHistoryTitle;

  /// No description provided for @commentEditHistoryFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat riwayat sunting'**
  String get commentEditHistoryFailed;

  /// No description provided for @threadEditHistoryEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada riwayat sunting.'**
  String get threadEditHistoryEmpty;

  /// No description provided for @threadEditHistoryUnknownTime.
  ///
  /// In id, this message translates to:
  /// **'Waktu tidak diketahui'**
  String get threadEditHistoryUnknownTime;

  /// No description provided for @discussionReplyEditTitle.
  ///
  /// In id, this message translates to:
  /// **'Sunting balasan'**
  String get discussionReplyEditTitle;

  /// No description provided for @discussionReplyEditSave.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get discussionReplyEditSave;

  /// No description provided for @discussionReplyEditSuccess.
  ///
  /// In id, this message translates to:
  /// **'Balasan diperbarui'**
  String get discussionReplyEditSuccess;

  /// No description provided for @discussionReplyEditEmpty.
  ///
  /// In id, this message translates to:
  /// **'Balasan tidak boleh kosong'**
  String get discussionReplyEditEmpty;

  /// No description provided for @discussionReplyEditFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyunting balasan'**
  String get discussionReplyEditFailed;

  /// No description provided for @discussionReplyEditIncomplete.
  ///
  /// In id, this message translates to:
  /// **'Data balasan tidak lengkap'**
  String get discussionReplyEditIncomplete;

  /// No description provided for @discussionReplyEditHistoryTitle.
  ///
  /// In id, this message translates to:
  /// **'Riwayat sunting balasan'**
  String get discussionReplyEditHistoryTitle;

  /// No description provided for @discussionReplyEditHistoryFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat riwayat sunting balasan'**
  String get discussionReplyEditHistoryFailed;

  /// No description provided for @discussionReplyEditHistoryIncomplete.
  ///
  /// In id, this message translates to:
  /// **'Riwayat sunting tidak lengkap'**
  String get discussionReplyEditHistoryIncomplete;

  /// No description provided for @pantunReplyEdit.
  ///
  /// In id, this message translates to:
  /// **'Sunting balasan'**
  String get pantunReplyEdit;

  /// No description provided for @pantunReplyEditTitle.
  ///
  /// In id, this message translates to:
  /// **'Sunting balasan pantun'**
  String get pantunReplyEditTitle;

  /// No description provided for @pantunReplyEditSave.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get pantunReplyEditSave;

  /// No description provided for @pantunReplyEditSuccess.
  ///
  /// In id, this message translates to:
  /// **'Balasan pantun diperbarui'**
  String get pantunReplyEditSuccess;

  /// No description provided for @pantunReplyEditIncomplete.
  ///
  /// In id, this message translates to:
  /// **'Data balasan tidak lengkap'**
  String get pantunReplyEditIncomplete;

  /// No description provided for @pantunReplyEditHistoryTitle.
  ///
  /// In id, this message translates to:
  /// **'Riwayat sunting balasan pantun'**
  String get pantunReplyEditHistoryTitle;

  /// No description provided for @pantunReplyEditHistoryIncomplete.
  ///
  /// In id, this message translates to:
  /// **'Riwayat sunting tidak lengkap'**
  String get pantunReplyEditHistoryIncomplete;

  /// No description provided for @pantunReplyEditLine1.
  ///
  /// In id, this message translates to:
  /// **'Baris 1 (pembayang)'**
  String get pantunReplyEditLine1;

  /// No description provided for @pantunReplyEditLine2.
  ///
  /// In id, this message translates to:
  /// **'Baris 2 (pembayang)'**
  String get pantunReplyEditLine2;

  /// No description provided for @pantunReplyEditLine3.
  ///
  /// In id, this message translates to:
  /// **'Baris 3 (isi)'**
  String get pantunReplyEditLine3;

  /// No description provided for @pantunReplyEditLine4.
  ///
  /// In id, this message translates to:
  /// **'Baris 4 (isi)'**
  String get pantunReplyEditLine4;

  /// No description provided for @commentSectionTitle.
  ///
  /// In id, this message translates to:
  /// **'Komentar ({count})'**
  String commentSectionTitle(int count);

  /// No description provided for @commentLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat komentar'**
  String get commentLoadFailed;

  /// No description provided for @commentLoadRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi untuk memuat komentar.'**
  String get commentLoadRetry;

  /// No description provided for @commentEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada komentar.'**
  String get commentEmpty;

  /// No description provided for @commentTakenDownModerator.
  ///
  /// In id, this message translates to:
  /// **'dihapus moderator'**
  String get commentTakenDownModerator;

  /// No description provided for @commentDeletedByAuthor.
  ///
  /// In id, this message translates to:
  /// **'dihapus penulis'**
  String get commentDeletedByAuthor;

  /// No description provided for @commentLoading.
  ///
  /// In id, this message translates to:
  /// **'Memuat...'**
  String get commentLoading;

  /// No description provided for @commentLoadMore.
  ///
  /// In id, this message translates to:
  /// **'Muat lainnya'**
  String get commentLoadMore;

  /// No description provided for @commentMentionSearching.
  ///
  /// In id, this message translates to:
  /// **'Mencari pengguna...'**
  String get commentMentionSearching;

  /// No description provided for @commentSkeletonUsername.
  ///
  /// In id, this message translates to:
  /// **'username'**
  String get commentSkeletonUsername;

  /// No description provided for @commentSkeletonName.
  ///
  /// In id, this message translates to:
  /// **'Nama Pengguna'**
  String get commentSkeletonName;

  /// No description provided for @commentSkeletonBody.
  ///
  /// In id, this message translates to:
  /// **'Cuplikan komentar contoh untuk skeleton.'**
  String get commentSkeletonBody;

  /// No description provided for @commentSkeletonDate.
  ///
  /// In id, this message translates to:
  /// **'baru saja'**
  String get commentSkeletonDate;

  /// No description provided for @shareStockUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Latar stok tidak tersedia. Pakai tanpa latar, galeri, kamera, atau gambar kata.'**
  String get shareStockUnavailable;

  /// No description provided for @sharePhoto.
  ///
  /// In id, this message translates to:
  /// **'Foto'**
  String get sharePhoto;

  /// No description provided for @shareVideo.
  ///
  /// In id, this message translates to:
  /// **'Video'**
  String get shareVideo;

  /// No description provided for @shareCameraFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal membuka kamera'**
  String get shareCameraFailed;

  /// No description provided for @shareGalleryPickFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memilih dari galeri'**
  String get shareGalleryPickFailed;

  /// No description provided for @shareVideoFallbackShared.
  ///
  /// In id, this message translates to:
  /// **'Video tidak bisa diekspor. Dibagikan sebagai foto.'**
  String get shareVideoFallbackShared;

  /// No description provided for @shareVideoFallbackSaved.
  ///
  /// In id, this message translates to:
  /// **'Video tidak bisa diekspor. Disimpan sebagai foto.'**
  String get shareVideoFallbackSaved;

  /// No description provided for @shareFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal membagikan: {error}'**
  String shareFailed(String error);

  /// No description provided for @shareSavedToGallery.
  ///
  /// In id, this message translates to:
  /// **'Tersimpan di galeri'**
  String get shareSavedToGallery;

  /// No description provided for @shareSaveFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyimpan: {error}'**
  String shareSaveFailed(String error);

  /// No description provided for @shareSheetTitle.
  ///
  /// In id, this message translates to:
  /// **'Bagikan kartu'**
  String get shareSheetTitle;

  /// No description provided for @shareAdjustPosition.
  ///
  /// In id, this message translates to:
  /// **'Atur posisi'**
  String get shareAdjustPosition;

  /// No description provided for @shareAdjustHintPannable.
  ///
  /// In id, this message translates to:
  /// **'Geser teks atau crop gambar / video'**
  String get shareAdjustHintPannable;

  /// No description provided for @shareAdjustHintFixed.
  ///
  /// In id, this message translates to:
  /// **'Buka fullscreen untuk geser / putar teks'**
  String get shareAdjustHintFixed;

  /// No description provided for @shareSectionBackdrop.
  ///
  /// In id, this message translates to:
  /// **'Latar'**
  String get shareSectionBackdrop;

  /// No description provided for @shareChipNoBackdrop.
  ///
  /// In id, this message translates to:
  /// **'Tanpa\nlatar'**
  String get shareChipNoBackdrop;

  /// No description provided for @shareChipExplorer.
  ///
  /// In id, this message translates to:
  /// **'Explorer'**
  String get shareChipExplorer;

  /// No description provided for @shareChipGallery.
  ///
  /// In id, this message translates to:
  /// **'Galeri'**
  String get shareChipGallery;

  /// No description provided for @shareChipCamera.
  ///
  /// In id, this message translates to:
  /// **'Kamera'**
  String get shareChipCamera;

  /// No description provided for @shareChipWord.
  ///
  /// In id, this message translates to:
  /// **'Kata'**
  String get shareChipWord;

  /// No description provided for @shareThumbHint.
  ///
  /// In id, this message translates to:
  /// **'Tahan thumb untuk preview fullscreen · Explorer untuk cari gambar atau video'**
  String get shareThumbHint;

  /// No description provided for @shareSectionStyle.
  ///
  /// In id, this message translates to:
  /// **'Gaya'**
  String get shareSectionStyle;

  /// No description provided for @shareSectionRatio.
  ///
  /// In id, this message translates to:
  /// **'Rasio'**
  String get shareSectionRatio;

  /// No description provided for @shareSectionMeaning.
  ///
  /// In id, this message translates to:
  /// **'Makna'**
  String get shareSectionMeaning;

  /// No description provided for @shareMeaningAll.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get shareMeaningAll;

  /// No description provided for @shareMeaningNth.
  ///
  /// In id, this message translates to:
  /// **'Makna {n}'**
  String shareMeaningNth(int n);

  /// No description provided for @shareSectionEditor.
  ///
  /// In id, this message translates to:
  /// **'Editor'**
  String get shareSectionEditor;

  /// No description provided for @shareSectionFont.
  ///
  /// In id, this message translates to:
  /// **'Font'**
  String get shareSectionFont;

  /// No description provided for @shareLabelColor.
  ///
  /// In id, this message translates to:
  /// **'Warna'**
  String get shareLabelColor;

  /// No description provided for @shareLabelGradient.
  ///
  /// In id, this message translates to:
  /// **'Gradasi'**
  String get shareLabelGradient;

  /// No description provided for @shareLemmaSize.
  ///
  /// In id, this message translates to:
  /// **'Ukuran lemma'**
  String get shareLemmaSize;

  /// No description provided for @shareBodySize.
  ///
  /// In id, this message translates to:
  /// **'Ukuran teks deskripsi'**
  String get shareBodySize;

  /// No description provided for @shareOverlayThickness.
  ///
  /// In id, this message translates to:
  /// **'Ketebalan overlay'**
  String get shareOverlayThickness;

  /// No description provided for @shareShowWordClass.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan kelas kata'**
  String get shareShowWordClass;

  /// No description provided for @shareShowTranslation.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan terjemahan'**
  String get shareShowTranslation;

  /// No description provided for @shareShowDefinition.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan definisi'**
  String get shareShowDefinition;

  /// No description provided for @shareShowExample.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan contoh kalimat'**
  String get shareShowExample;

  /// No description provided for @shareWatermarkRequired.
  ///
  /// In id, this message translates to:
  /// **'Watermark SambasKu (wajib untuk foto Creative Commons)'**
  String get shareWatermarkRequired;

  /// No description provided for @shareWatermarkToggle.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan watermark SambasKu'**
  String get shareWatermarkToggle;

  /// No description provided for @shareSave.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get shareSave;

  /// No description provided for @shareShare.
  ///
  /// In id, this message translates to:
  /// **'Bagikan'**
  String get shareShare;

  /// No description provided for @sharePreviewCardTitle.
  ///
  /// In id, this message translates to:
  /// **'Preview kartu'**
  String get sharePreviewCardTitle;

  /// No description provided for @shareLayoutEditorTitle.
  ///
  /// In id, this message translates to:
  /// **'Atur posisi'**
  String get shareLayoutEditorTitle;

  /// No description provided for @shareCancel.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get shareCancel;

  /// No description provided for @shareDone.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get shareDone;

  /// No description provided for @shareLayoutHintPannable.
  ///
  /// In id, this message translates to:
  /// **'Ketuk teks untuk menggesernya. Area kosong menggeser gambar. Garis putus-putus = tengah.'**
  String get shareLayoutHintPannable;

  /// No description provided for @shareLayoutHintFixed.
  ///
  /// In id, this message translates to:
  /// **'Ketuk teks berborder untuk menggeser. Garis putus-putus = tengah.'**
  String get shareLayoutHintFixed;

  /// No description provided for @shareRotateLabel.
  ///
  /// In id, this message translates to:
  /// **'Rotasi {label}'**
  String shareRotateLabel(String label);

  /// No description provided for @shareDragToCrop.
  ///
  /// In id, this message translates to:
  /// **'Geser di kartu untuk mengatur crop gambar atau video'**
  String get shareDragToCrop;

  /// No description provided for @sharePickBackdropOrText.
  ///
  /// In id, this message translates to:
  /// **'Pilih Latar untuk geser gambar, atau ketuk teks untuk rotasi'**
  String get sharePickBackdropOrText;

  /// No description provided for @sharePickTextElement.
  ///
  /// In id, this message translates to:
  /// **'Pilih elemen teks di kartu untuk mengatur rotasi'**
  String get sharePickTextElement;

  /// No description provided for @shareResetPosition.
  ///
  /// In id, this message translates to:
  /// **'Reset posisi'**
  String get shareResetPosition;

  /// No description provided for @shareExplorerTitle.
  ///
  /// In id, this message translates to:
  /// **'Media Explorer'**
  String get shareExplorerTitle;

  /// No description provided for @shareTabImages.
  ///
  /// In id, this message translates to:
  /// **'Gambar'**
  String get shareTabImages;

  /// No description provided for @shareTabVideos.
  ///
  /// In id, this message translates to:
  /// **'Video'**
  String get shareTabVideos;

  /// No description provided for @shareSearchVideosHint.
  ///
  /// In id, this message translates to:
  /// **'Cari video…'**
  String get shareSearchVideosHint;

  /// No description provided for @shareSearchImagesHint.
  ///
  /// In id, this message translates to:
  /// **'Cari gambar…'**
  String get shareSearchImagesHint;

  /// No description provided for @shareSearchCta.
  ///
  /// In id, this message translates to:
  /// **'Cari'**
  String get shareSearchCta;

  /// No description provided for @sharePopular.
  ///
  /// In id, this message translates to:
  /// **'Populer'**
  String get sharePopular;

  /// No description provided for @shareSearchResult.
  ///
  /// In id, this message translates to:
  /// **'Hasil: {query}'**
  String shareSearchResult(String query);

  /// No description provided for @shareBackdropUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Latar tidak tersedia. Coba lagi dalam beberapa saat.'**
  String get shareBackdropUnavailable;

  /// No description provided for @shareNoResults.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada hasil.'**
  String get shareNoResults;

  /// No description provided for @shareVideoBadge.
  ///
  /// In id, this message translates to:
  /// **'{provider} video'**
  String shareVideoBadge(String provider);

  /// No description provided for @shareSolidColorTitle.
  ///
  /// In id, this message translates to:
  /// **'Warna polos'**
  String get shareSolidColorTitle;

  /// No description provided for @shareHexLabel.
  ///
  /// In id, this message translates to:
  /// **'Hex'**
  String get shareHexLabel;

  /// No description provided for @shareApply.
  ///
  /// In id, this message translates to:
  /// **'Pakai'**
  String get shareApply;

  /// No description provided for @shareTemplateFull.
  ///
  /// In id, this message translates to:
  /// **'Penuh'**
  String get shareTemplateFull;

  /// No description provided for @shareTemplateEditorial.
  ///
  /// In id, this message translates to:
  /// **'Editorial'**
  String get shareTemplateEditorial;

  /// No description provided for @shareTemplatePoster.
  ///
  /// In id, this message translates to:
  /// **'Poster'**
  String get shareTemplatePoster;

  /// No description provided for @shareTemplateFrame.
  ///
  /// In id, this message translates to:
  /// **'Bingkai'**
  String get shareTemplateFrame;

  /// No description provided for @shareTemplateSide.
  ///
  /// In id, this message translates to:
  /// **'Sisi'**
  String get shareTemplateSide;

  /// No description provided for @shareTemplateGlass.
  ///
  /// In id, this message translates to:
  /// **'Kaca'**
  String get shareTemplateGlass;

  /// No description provided for @shareTemplateQuote.
  ///
  /// In id, this message translates to:
  /// **'Kutipan'**
  String get shareTemplateQuote;

  /// No description provided for @shareTemplateCard.
  ///
  /// In id, this message translates to:
  /// **'Kartu'**
  String get shareTemplateCard;

  /// No description provided for @shareFontClassic.
  ///
  /// In id, this message translates to:
  /// **'Klasik'**
  String get shareFontClassic;

  /// No description provided for @shareFontEditorial.
  ///
  /// In id, this message translates to:
  /// **'Editorial'**
  String get shareFontEditorial;

  /// No description provided for @shareFontModern.
  ///
  /// In id, this message translates to:
  /// **'Modern'**
  String get shareFontModern;

  /// No description provided for @shareElementLemma.
  ///
  /// In id, this message translates to:
  /// **'Lemma'**
  String get shareElementLemma;

  /// No description provided for @shareElementTranslation.
  ///
  /// In id, this message translates to:
  /// **'Terjemahan'**
  String get shareElementTranslation;

  /// No description provided for @shareElementDefinition.
  ///
  /// In id, this message translates to:
  /// **'Definisi'**
  String get shareElementDefinition;

  /// No description provided for @shareElementExample.
  ///
  /// In id, this message translates to:
  /// **'Contoh'**
  String get shareElementExample;

  /// No description provided for @shareElementWordClass.
  ///
  /// In id, this message translates to:
  /// **'Kelas kata'**
  String get shareElementWordClass;

  /// No description provided for @suggestCategoryChangeMeaning.
  ///
  /// In id, this message translates to:
  /// **'Ubah makna'**
  String get suggestCategoryChangeMeaning;

  /// No description provided for @suggestCategoryChangeMeaningDesc.
  ///
  /// In id, this message translates to:
  /// **'Perbaiki definisi atau terjemahan'**
  String get suggestCategoryChangeMeaningDesc;

  /// No description provided for @suggestCategoryChangeWordClass.
  ///
  /// In id, this message translates to:
  /// **'Ubah kelas kata'**
  String get suggestCategoryChangeWordClass;

  /// No description provided for @suggestCategoryChangeWordClassDesc.
  ///
  /// In id, this message translates to:
  /// **'Nomina, verba, adjektiva, dsb.'**
  String get suggestCategoryChangeWordClassDesc;

  /// Kategori usulan: ubah jenis entri (kata/idiom/peribahasa/ungkapan)
  ///
  /// In id, this message translates to:
  /// **'Ubah jenis entri'**
  String get suggestCategoryChangeWordType;

  /// Deskripsi kategori ubah jenis entri di daftar Perbaiki/lengkapi
  ///
  /// In id, this message translates to:
  /// **'Kata, idiom, peribahasa, atau ungkapan'**
  String get suggestCategoryChangeWordTypeDesc;

  /// Label field pilih jenis entri di form usulan
  ///
  /// In id, this message translates to:
  /// **'Jenis entri'**
  String get suggestWordTypeLabel;

  /// Hint field jenis entri sebelum dipilih
  ///
  /// In id, this message translates to:
  /// **'Pilih jenis entri'**
  String get suggestWordTypePicker;

  /// No description provided for @suggestCategoryAddMeaning.
  ///
  /// In id, this message translates to:
  /// **'Tambah makna'**
  String get suggestCategoryAddMeaning;

  /// No description provided for @suggestCategoryAddMeaningDesc.
  ///
  /// In id, this message translates to:
  /// **'Arti lain dari kata ini'**
  String get suggestCategoryAddMeaningDesc;

  /// No description provided for @suggestCategoryAddExample.
  ///
  /// In id, this message translates to:
  /// **'Tambah contoh'**
  String get suggestCategoryAddExample;

  /// No description provided for @suggestCategoryAddExampleDesc.
  ///
  /// In id, this message translates to:
  /// **'Contoh kalimat untuk satu makna'**
  String get suggestCategoryAddExampleDesc;

  /// No description provided for @suggestCategoryAddPhoto.
  ///
  /// In id, this message translates to:
  /// **'Tambah foto'**
  String get suggestCategoryAddPhoto;

  /// No description provided for @suggestCategoryAddPhotoDesc.
  ///
  /// In id, this message translates to:
  /// **'Foto yang menggambarkan kata ini'**
  String get suggestCategoryAddPhotoDesc;

  /// No description provided for @suggestCategoryChangePhoto.
  ///
  /// In id, this message translates to:
  /// **'Ubah foto'**
  String get suggestCategoryChangePhoto;

  /// No description provided for @suggestCategoryChangePhotoDesc.
  ///
  /// In id, this message translates to:
  /// **'Hapus, ganti, atau pilih foto utama'**
  String get suggestCategoryChangePhotoDesc;

  /// Kategori usulan #244: perbaiki contoh kalimat yang sudah tayang
  ///
  /// In id, this message translates to:
  /// **'Ubah contoh'**
  String get suggestCategoryChangeExample;

  /// No description provided for @suggestCategoryChangeExampleDesc.
  ///
  /// In id, this message translates to:
  /// **'Perbaiki typo atau arti contoh'**
  String get suggestCategoryChangeExampleDesc;

  /// Kategori usulan: perbaiki notasi pelafalan yang sudah tayang
  ///
  /// In id, this message translates to:
  /// **'Ubah pelafalan'**
  String get suggestCategoryChangePronunciation;

  /// No description provided for @suggestCategoryChangePronunciationDesc.
  ///
  /// In id, this message translates to:
  /// **'Perbaiki notasi IPA'**
  String get suggestCategoryChangePronunciationDesc;

  /// Caption daftar pelafalan di form Ubah pelafalan
  ///
  /// In id, this message translates to:
  /// **'Pilih pelafalan yang mau diperbaiki'**
  String get suggestPickPronunciation;

  /// Hint singkat setelah user memilih satu pelafalan
  ///
  /// In id, this message translates to:
  /// **'Pelafalan dipilih'**
  String get suggestPronunciationSelected;

  /// Label field value IPA di form usulan
  ///
  /// In id, this message translates to:
  /// **'Pelafalan baru'**
  String get suggestPronunciationFieldLabel;

  /// Toast saat tap pelafalan tanpa login
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk mengusulkan perubahan pelafalan'**
  String get dictLoginToChangePronunciation;

  /// Semantics label baris IPA yang bisa di-tap
  ///
  /// In id, this message translates to:
  /// **'Pelafalan {value}. Ketuk untuk usulkan perubahan'**
  String dictChangePronunciationSemantics(String value);

  /// Caption daftar contoh di form Ubah contoh
  ///
  /// In id, this message translates to:
  /// **'Pilih contoh yang mau diperbaiki'**
  String get suggestPickExample;

  /// Hint singkat setelah user memilih satu contoh
  ///
  /// In id, this message translates to:
  /// **'Contoh dipilih'**
  String get suggestExampleSelected;

  /// No description provided for @suggestCategorySynonym.
  ///
  /// In id, this message translates to:
  /// **'Sinonim'**
  String get suggestCategorySynonym;

  /// No description provided for @suggestCategorySynonymDesc.
  ///
  /// In id, this message translates to:
  /// **'Kata lain yang artinya sama'**
  String get suggestCategorySynonymDesc;

  /// No description provided for @suggestCategoryAntonym.
  ///
  /// In id, this message translates to:
  /// **'Antonim'**
  String get suggestCategoryAntonym;

  /// No description provided for @suggestCategoryAntonymDesc.
  ///
  /// In id, this message translates to:
  /// **'Kata yang artinya berlawanan'**
  String get suggestCategoryAntonymDesc;

  /// No description provided for @suggestCategoryVariantOf.
  ///
  /// In id, this message translates to:
  /// **'Variasi bentuk'**
  String get suggestCategoryVariantOf;

  /// No description provided for @suggestCategoryVariantOfDesc.
  ///
  /// In id, this message translates to:
  /// **'Entri sendiri, variasi dari lemma lain'**
  String get suggestCategoryVariantOfDesc;

  /// No description provided for @suggestCategoryNonstandardOf.
  ///
  /// In id, this message translates to:
  /// **'Bentuk tidak baku'**
  String get suggestCategoryNonstandardOf;

  /// No description provided for @suggestCategoryNonstandardOfDesc.
  ///
  /// In id, this message translates to:
  /// **'Entri sendiri, bentuk tidak baku dari lemma baku'**
  String get suggestCategoryNonstandardOfDesc;

  /// No description provided for @suggestCategoryDerivedFrom.
  ///
  /// In id, this message translates to:
  /// **'Kata turunan'**
  String get suggestCategoryDerivedFrom;

  /// No description provided for @suggestCategoryDerivedFromDesc.
  ///
  /// In id, this message translates to:
  /// **'Diturunkan dari kata akar'**
  String get suggestCategoryDerivedFromDesc;

  /// No description provided for @suggestCategoryMeaningGroup.
  ///
  /// In id, this message translates to:
  /// **'Kelompok makna'**
  String get suggestCategoryMeaningGroup;

  /// No description provided for @suggestCategoryMeaningGroupDesc.
  ///
  /// In id, this message translates to:
  /// **'Kelompokkan kata yang bermakna sama'**
  String get suggestCategoryMeaningGroupDesc;

  /// No description provided for @suggestCategorySpellingVariant.
  ///
  /// In id, this message translates to:
  /// **'Variasi penulisan'**
  String get suggestCategorySpellingVariant;

  /// No description provided for @suggestCategorySpellingVariantDesc.
  ///
  /// In id, this message translates to:
  /// **'Ejaan lain, tetap di lemma ini'**
  String get suggestCategorySpellingVariantDesc;

  /// Kategori usulan: tag topik lemma (chip)
  ///
  /// In id, this message translates to:
  /// **'Ubah kategori'**
  String get suggestCategoryChangeCategories;

  /// No description provided for @suggestCategoryChangeCategoriesDesc.
  ///
  /// In id, this message translates to:
  /// **'Tambah atau hapus kategori topik'**
  String get suggestCategoryChangeCategoriesDesc;

  /// Kategori usulan: ubah usage_labels pada kata existing
  ///
  /// In id, this message translates to:
  /// **'Label register & peringatan'**
  String get suggestCategoryChangeUsageLabels;

  /// Subjudul tile usul perubahan untuk usage_labels
  ///
  /// In id, this message translates to:
  /// **'Tandai kata kasar, seksual, atau diskriminatif. Memengaruhi beranda dan daftar A-Z.'**
  String get suggestCategoryChangeUsageLabelsDesc;

  /// Info di form usul perubahan untuk usage_labels
  ///
  /// In id, this message translates to:
  /// **'Pilih label yang sesuai. Kamu bisa menambah atau melepas penanda.'**
  String get suggestUsageLabelsSectionInfo;

  /// No description provided for @suggestCategoryPickHint.
  ///
  /// In id, this message translates to:
  /// **'Pilih kategori topik'**
  String get suggestCategoryPickHint;

  /// No description provided for @suggestCategoryNoneSelected.
  ///
  /// In id, this message translates to:
  /// **'Belum ada kategori'**
  String get suggestCategoryNoneSelected;

  /// No description provided for @suggestCategoryLemmaNotes.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get suggestCategoryLemmaNotes;

  /// No description provided for @suggestCategoryLemmaNotesDesc.
  ///
  /// In id, this message translates to:
  /// **'Ejaan lemma atau catatan'**
  String get suggestCategoryLemmaNotesDesc;

  /// No description provided for @suggestEntryTileVerifierTitle.
  ///
  /// In id, this message translates to:
  /// **'Perbaiki/lengkapi kata'**
  String get suggestEntryTileVerifierTitle;

  /// No description provided for @suggestEntryTileVerifierSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Tambah makna, relasi, contoh, pelafalan - langsung terbit'**
  String get suggestEntryTileVerifierSubtitle;

  /// No description provided for @suggestEntryTileContributorTitle.
  ///
  /// In id, this message translates to:
  /// **'Usulkan perubahan'**
  String get suggestEntryTileContributorTitle;

  /// No description provided for @suggestEntryTileContributorSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Perbaikan kata yang sudah tayang menunggu persetujuan admin'**
  String get suggestEntryTileContributorSubtitle;

  /// No description provided for @suggestPreSubmitVerifierBanner.
  ///
  /// In id, this message translates to:
  /// **'Ubah seperlunya. Perubahan langsung tayang.'**
  String get suggestPreSubmitVerifierBanner;

  /// No description provided for @suggestPreSubmitVerifierCta.
  ///
  /// In id, this message translates to:
  /// **'Simpan perubahan'**
  String get suggestPreSubmitVerifierCta;

  /// No description provided for @suggestPreSubmitVerifierCtaBusy.
  ///
  /// In id, this message translates to:
  /// **'Menyimpan...'**
  String get suggestPreSubmitVerifierCtaBusy;

  /// No description provided for @suggestPreSubmitContributorBanner.
  ///
  /// In id, this message translates to:
  /// **'Ubah seperlunya. Admin meninjau sebelum tayang.'**
  String get suggestPreSubmitContributorBanner;

  /// No description provided for @suggestPreSubmitContributorCta.
  ///
  /// In id, this message translates to:
  /// **'Kirim Usulan'**
  String get suggestPreSubmitContributorCta;

  /// No description provided for @suggestPreSubmitContributorCtaBusy.
  ///
  /// In id, this message translates to:
  /// **'Mengirim...'**
  String get suggestPreSubmitContributorCtaBusy;

  /// No description provided for @suggestSuccessThisWord.
  ///
  /// In id, this message translates to:
  /// **'kata ini'**
  String get suggestSuccessThisWord;

  /// No description provided for @suggestSuccessApplied.
  ///
  /// In id, this message translates to:
  /// **'Perubahan langsung diterapkan pada \"{label}\".'**
  String suggestSuccessApplied(String label);

  /// No description provided for @suggestSuccessQueued.
  ///
  /// In id, this message translates to:
  /// **'Usulan untuk \"{label}\" masuk antrean. Isi yang sedang tayang belum berubah.'**
  String suggestSuccessQueued(String label);

  /// No description provided for @suggestSuccessPublishedPending.
  ///
  /// In id, this message translates to:
  /// **'Perubahan sudah tayang di \"{label}\". Statusnya tetap menunggu pengecekan.'**
  String suggestSuccessPublishedPending(String label);

  /// No description provided for @suggestPickMeaning.
  ///
  /// In id, this message translates to:
  /// **'Pilih makna'**
  String get suggestPickMeaning;

  /// No description provided for @suggestUnexpectedError.
  ///
  /// In id, this message translates to:
  /// **'Terjadi kesalahan'**
  String get suggestUnexpectedError;

  /// No description provided for @suggestNothingChangedFor.
  ///
  /// In id, this message translates to:
  /// **'Belum ada yang diubah untuk {category}.'**
  String suggestNothingChangedFor(String category);

  /// No description provided for @suggestNothingChanged.
  ///
  /// In id, this message translates to:
  /// **'Belum ada perubahan'**
  String get suggestNothingChanged;

  /// No description provided for @suggestExampleFirst.
  ///
  /// In id, this message translates to:
  /// **'Contoh kalimatnya diisi dulu ya'**
  String get suggestExampleFirst;

  /// No description provided for @suggestExamplePublishedToast.
  ///
  /// In id, this message translates to:
  /// **'Contoh kalimat sudah tayang.'**
  String get suggestExamplePublishedToast;

  /// No description provided for @suggestExampleQueuedToast.
  ///
  /// In id, this message translates to:
  /// **'Contoh kalimat masuk antrean pengecekan.'**
  String get suggestExampleQueuedToast;

  /// No description provided for @suggestSubmitFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengirim usulan. Coba lagi dalam beberapa saat.'**
  String get suggestSubmitFailed;

  /// No description provided for @suggestReviewForm.
  ///
  /// In id, this message translates to:
  /// **'Periksa lagi isian'**
  String get suggestReviewForm;

  /// No description provided for @suggestStillPendingTitle.
  ///
  /// In id, this message translates to:
  /// **'Usulan masih menunggu'**
  String get suggestStillPendingTitle;

  /// No description provided for @suggestSuggestChangeCta.
  ///
  /// In id, this message translates to:
  /// **'Usulkan Perubahan'**
  String get suggestSuggestChangeCta;

  /// No description provided for @suggestLoginPrompt.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk mengusulkan'**
  String get suggestLoginPrompt;

  /// No description provided for @suggestSendExample.
  ///
  /// In id, this message translates to:
  /// **'Kirim contoh'**
  String get suggestSendExample;

  /// No description provided for @suggestWhatToChange.
  ///
  /// In id, this message translates to:
  /// **'Apa yang ingin diubah?'**
  String get suggestWhatToChange;

  /// No description provided for @suggestChangeTypeSemantics.
  ///
  /// In id, this message translates to:
  /// **'Ketuk untuk ganti jenis usulan'**
  String get suggestChangeTypeSemantics;

  /// Semantics badge lemma di form usulan perubahan
  ///
  /// In id, this message translates to:
  /// **'Mengubah kata {lemma}'**
  String suggestEditingLemmaSemantics(String lemma);

  /// No description provided for @suggestMeaningSection.
  ///
  /// In id, this message translates to:
  /// **'Makna'**
  String get suggestMeaningSection;

  /// No description provided for @suggestReasonLabel.
  ///
  /// In id, this message translates to:
  /// **'Alasan (opsional)'**
  String get suggestReasonLabel;

  /// No description provided for @suggestReasonHint.
  ///
  /// In id, this message translates to:
  /// **'Contoh: sumber, penutur asli, atau KBBI'**
  String get suggestReasonHint;

  /// No description provided for @suggestExampleSection.
  ///
  /// In id, this message translates to:
  /// **'Contoh kalimat ({lemma})'**
  String suggestExampleSection(String lemma);

  /// No description provided for @suggestExampleLangHint.
  ///
  /// In id, this message translates to:
  /// **'Kalimat dalam bahasa Sambas'**
  String get suggestExampleLangHint;

  /// No description provided for @suggestExampleTranslationLabel.
  ///
  /// In id, this message translates to:
  /// **'Artinya (opsional)'**
  String get suggestExampleTranslationLabel;

  /// No description provided for @suggestExampleTranslationHint.
  ///
  /// In id, this message translates to:
  /// **'Terjemahan bahasa Indonesia'**
  String get suggestExampleTranslationHint;

  /// No description provided for @suggestExistingPhotos.
  ///
  /// In id, this message translates to:
  /// **'Foto yang ada'**
  String get suggestExistingPhotos;

  /// No description provided for @suggestReplacementPhotos.
  ///
  /// In id, this message translates to:
  /// **'Foto pengganti (opsional)'**
  String get suggestReplacementPhotos;

  /// No description provided for @suggestReplacementPhotosHint.
  ///
  /// In id, this message translates to:
  /// **'Tambahkan bila foto yang dihapus perlu diganti.'**
  String get suggestReplacementPhotosHint;

  /// No description provided for @suggestDerivedFromLabel.
  ///
  /// In id, this message translates to:
  /// **'akar kata'**
  String get suggestDerivedFromLabel;

  /// No description provided for @suggestReferenceLabel.
  ///
  /// In id, this message translates to:
  /// **'kata rujukan'**
  String get suggestReferenceLabel;

  /// No description provided for @suggestAddRelation.
  ///
  /// In id, this message translates to:
  /// **'Tambah {category}'**
  String suggestAddRelation(String category);

  /// Hint di bawah label field relasi lemma (#265)
  ///
  /// In id, this message translates to:
  /// **'Cari lemma yang sudah ada lewat bottomsheet, atau pakai lemma baru dari hasil cari'**
  String get suggestRelationPickHint;

  /// Judul bottomsheet cari lemma existing (#265)
  ///
  /// In id, this message translates to:
  /// **'Pilih lemma'**
  String get lemmaSearchSheetTitle;

  /// No description provided for @lemmaSearchSheetIntro.
  ///
  /// In id, this message translates to:
  /// **'Ketik minimal 2 huruf, lalu pilih dari daftar.'**
  String get lemmaSearchSheetIntro;

  /// No description provided for @lemmaSearchSheetHint.
  ///
  /// In id, this message translates to:
  /// **'Cari lemma…'**
  String get lemmaSearchSheetHint;

  /// No description provided for @lemmaSearchSheetPrompt.
  ///
  /// In id, this message translates to:
  /// **'Mulai ketik untuk mencari lemma di kamus'**
  String get lemmaSearchSheetPrompt;

  /// No description provided for @lemmaSearchSheetEmpty.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada lemma yang cocok. Coba ejaan lain, atau pakai lemma baru di bawah.'**
  String get lemmaSearchSheetEmpty;

  /// No description provided for @lemmaSearchSheetCount.
  ///
  /// In id, this message translates to:
  /// **'{count} hasil'**
  String lemmaSearchSheetCount(int count);

  /// CTA bila query belum ada di hasil search
  ///
  /// In id, this message translates to:
  /// **'Pakai \"{lemma}\" sebagai lemma baru'**
  String lemmaSearchSheetUseNew(String lemma);

  /// Tombol buka bottomsheet saat belum ada lemma terpilih
  ///
  /// In id, this message translates to:
  /// **'Pilih lemma'**
  String get lemmaPickerPickButton;

  /// Tombol buka bottomsheet saat sudah ada chip lemma
  ///
  /// In id, this message translates to:
  /// **'Tambah lemma lain'**
  String get lemmaPickerAddAnother;

  /// No description provided for @suggestDerivedHint.
  ///
  /// In id, this message translates to:
  /// **'Kata ini diturunkan dari {target} di atas'**
  String suggestDerivedHint(String target);

  /// No description provided for @suggestVariantOfHint.
  ///
  /// In id, this message translates to:
  /// **'Kata ini variasi/bentuk lain dari kata di atas'**
  String get suggestVariantOfHint;

  /// No description provided for @suggestNonstandardOfHint.
  ///
  /// In id, this message translates to:
  /// **'Kata ini bentuk tidak baku dari kata baku di atas'**
  String get suggestNonstandardOfHint;

  /// No description provided for @suggestDerivedExample.
  ///
  /// In id, this message translates to:
  /// **'Contoh: \"teijolor\" diturunkan dari \"jolor\".'**
  String get suggestDerivedExample;

  /// No description provided for @suggestVariantExample.
  ///
  /// In id, this message translates to:
  /// **'Contoh: \"tekpalat\" variasi dari \"taek palat\".'**
  String get suggestVariantExample;

  /// No description provided for @suggestNonstandardExample.
  ///
  /// In id, this message translates to:
  /// **'Contoh: \"parrai\" bentuk tidak baku dari \"parai\".'**
  String get suggestNonstandardExample;

  /// No description provided for @suggestRemoveRelation.
  ///
  /// In id, this message translates to:
  /// **'Hapus {category} yang ada'**
  String suggestRemoveRelation(String category);

  /// No description provided for @suggestNewGroupName.
  ///
  /// In id, this message translates to:
  /// **'Nama kelompok baru'**
  String get suggestNewGroupName;

  /// No description provided for @suggestNewGroupNameHint.
  ///
  /// In id, this message translates to:
  /// **'Contoh: kenapa'**
  String get suggestNewGroupNameHint;

  /// No description provided for @suggestOtherMembers.
  ///
  /// In id, this message translates to:
  /// **'Anggota lain'**
  String get suggestOtherMembers;

  /// No description provided for @suggestGroupExplainer.
  ///
  /// In id, this message translates to:
  /// **'Kelompok menghimpun kata bermakna sama. Kata ini otomatis jadi anggota.'**
  String get suggestGroupExplainer;

  /// No description provided for @suggestGroupExample.
  ///
  /// In id, this message translates to:
  /// **'Contoh: \"ngape\", \"jape\", \"jope\" = kelompok \"kenapa\".'**
  String get suggestGroupExample;

  /// No description provided for @suggestGroupSeparateNote.
  ///
  /// In id, this message translates to:
  /// **'Kata tetap jadi entri terpisah - kelompok hanya mengelompokkan.'**
  String get suggestGroupSeparateNote;

  /// No description provided for @suggestLeaveGroup.
  ///
  /// In id, this message translates to:
  /// **'Keluar dari kelompok'**
  String get suggestLeaveGroup;

  /// No description provided for @suggestAddVariant.
  ///
  /// In id, this message translates to:
  /// **'Tambah variasi'**
  String get suggestAddVariant;

  /// No description provided for @suggestAddVariantHint.
  ///
  /// In id, this message translates to:
  /// **'Contoh: kate, katee (pisahkan dengan koma)'**
  String get suggestAddVariantHint;

  /// No description provided for @suggestRemoveVariant.
  ///
  /// In id, this message translates to:
  /// **'Hapus variasi yang ada'**
  String get suggestRemoveVariant;

  /// No description provided for @suggestLemmaLabel.
  ///
  /// In id, this message translates to:
  /// **'Lemma'**
  String get suggestLemmaLabel;

  /// No description provided for @suggestNotesLabel.
  ///
  /// In id, this message translates to:
  /// **'Catatan'**
  String get suggestNotesLabel;

  /// No description provided for @suggestNotesHint.
  ///
  /// In id, this message translates to:
  /// **'Asal kata, pemakaian, atau keterangan lain'**
  String get suggestNotesHint;

  /// No description provided for @suggestTranslationField.
  ///
  /// In id, this message translates to:
  /// **'Terjemahan Indonesia'**
  String get suggestTranslationField;

  /// No description provided for @suggestTranslationHint.
  ///
  /// In id, this message translates to:
  /// **'Satu kata/frasa setara dengan lemma. Contoh: \"makan\". Beda dari definisi.'**
  String get suggestTranslationHint;

  /// No description provided for @suggestTranslationSemanticsHint.
  ///
  /// In id, this message translates to:
  /// **'Satu kata/frasa setara di Indonesia'**
  String get suggestTranslationSemanticsHint;

  /// No description provided for @suggestKbbiSemantics.
  ///
  /// In id, this message translates to:
  /// **'Tekan ikon buku untuk mencari definisi di KBBI'**
  String get suggestKbbiSemantics;

  /// Label singkat notice sumber KBBI di bawah field terjemahan; detail di popover info
  ///
  /// In id, this message translates to:
  /// **'Dari KBBI'**
  String get kbbiSourceNoticeShort;

  /// Isi popover/tooltip info sumber KBBI: pihak ketiga dan efek pilihan ke kolom definisi + terjemahan
  ///
  /// In id, this message translates to:
  /// **'Definisi diambil dari KBBI pihak ketiga. Yang kamu pilih mengisi kolom definisi dan terjemahan - periksa sebelum kirim.'**
  String get kbbiSourceNotice;

  /// semanticsLabel tombol info yang membuka penjelasan sumber KBBI
  ///
  /// In id, this message translates to:
  /// **'Info sumber KBBI'**
  String get kbbiSourceNoticeInfoSemantics;

  /// No description provided for @suggestDefinitionLabel.
  ///
  /// In id, this message translates to:
  /// **'Definisi'**
  String get suggestDefinitionLabel;

  /// No description provided for @suggestDefinitionHint.
  ///
  /// In id, this message translates to:
  /// **'Uraian makna berbahasa Indonesia - bukan terjemahan satu kata.'**
  String get suggestDefinitionHint;

  /// No description provided for @suggestDefinitionPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Jelaskan makna kata ini'**
  String get suggestDefinitionPlaceholder;

  /// No description provided for @suggestWordClassLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal muat kelas kata - coba lagi'**
  String get suggestWordClassLoadFailed;

  /// No description provided for @suggestWordClassLabel.
  ///
  /// In id, this message translates to:
  /// **'Kelas kata (opsional)'**
  String get suggestWordClassLabel;

  /// No description provided for @suggestWordClassLabelShort.
  ///
  /// In id, this message translates to:
  /// **'Kelas kata'**
  String get suggestWordClassLabelShort;

  /// No description provided for @suggestWordClassHint.
  ///
  /// In id, this message translates to:
  /// **'Nomina, verba, adjektiva, dsb.'**
  String get suggestWordClassHint;

  /// No description provided for @suggestWordClassPicker.
  ///
  /// In id, this message translates to:
  /// **'Pilih kelas kata'**
  String get suggestWordClassPicker;

  /// No description provided for @suggestRemove.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get suggestRemove;

  /// No description provided for @suggestRemovePrimary.
  ///
  /// In id, this message translates to:
  /// **'Hapus (utama)'**
  String get suggestRemovePrimary;

  /// No description provided for @suggestPrimaryMark.
  ///
  /// In id, this message translates to:
  /// **'Utama ✓'**
  String get suggestPrimaryMark;

  /// No description provided for @suggestSetPrimary.
  ///
  /// In id, this message translates to:
  /// **'Jadikan utama'**
  String get suggestSetPrimary;

  /// No description provided for @historyTitle.
  ///
  /// In id, this message translates to:
  /// **'Riwayat perubahan'**
  String get historyTitle;

  /// No description provided for @historyAdded.
  ///
  /// In id, this message translates to:
  /// **'Ditambah {items}'**
  String historyAdded(String items);

  /// No description provided for @historyRemoved.
  ///
  /// In id, this message translates to:
  /// **'Dihapus {items}'**
  String historyRemoved(String items);

  /// No description provided for @historySetPrimary.
  ///
  /// In id, this message translates to:
  /// **'Dijadikan utama {items}'**
  String historySetPrimary(String items);

  /// No description provided for @historyDuplicateConfirm.
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi duplikat'**
  String get historyDuplicateConfirm;

  /// No description provided for @historyFromSuggestion.
  ///
  /// In id, this message translates to:
  /// **'Dari usulan'**
  String get historyFromSuggestion;

  /// No description provided for @historyDirectEdit.
  ///
  /// In id, this message translates to:
  /// **'Edit langsung'**
  String get historyDirectEdit;

  /// No description provided for @historySystem.
  ///
  /// In id, this message translates to:
  /// **'Sistem'**
  String get historySystem;

  /// No description provided for @historyWordNotFound.
  ///
  /// In id, this message translates to:
  /// **'Kata tidak ditemukan'**
  String get historyWordNotFound;

  /// No description provided for @historyUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Riwayat tidak tersedia untuk entri ini.'**
  String get historyUnavailable;

  /// No description provided for @historyLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat riwayat'**
  String get historyLoadFailed;

  /// No description provided for @historyRetryHint.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi sebentar.'**
  String get historyRetryHint;

  /// No description provided for @historyRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get historyRetry;

  /// No description provided for @historyEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada riwayat'**
  String get historyEmpty;

  /// No description provided for @historyEmptyHint.
  ///
  /// In id, this message translates to:
  /// **'Perubahan yang diterapkan ke kata ini akan muncul di sini.'**
  String get historyEmptyHint;

  /// No description provided for @historyByActor.
  ///
  /// In id, this message translates to:
  /// **'Oleh {actor}'**
  String historyByActor(String actor);

  /// No description provided for @historyReason.
  ///
  /// In id, this message translates to:
  /// **'Alasan'**
  String get historyReason;

  /// No description provided for @historyReviewerNote.
  ///
  /// In id, this message translates to:
  /// **'Catatan reviewer'**
  String get historyReviewerNote;

  /// No description provided for @historyChanges.
  ///
  /// In id, this message translates to:
  /// **'Perubahan'**
  String get historyChanges;

  /// No description provided for @historyNoDetail.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada detail perubahan.'**
  String get historyNoDetail;

  /// No description provided for @historyBefore.
  ///
  /// In id, this message translates to:
  /// **'Sebelum: {value}'**
  String historyBefore(String value);

  /// No description provided for @historyAfter.
  ///
  /// In id, this message translates to:
  /// **'Sesudah: {value}'**
  String historyAfter(String value);

  /// No description provided for @historyClose.
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get historyClose;

  /// No description provided for @historyFieldLemma.
  ///
  /// In id, this message translates to:
  /// **'Lemma'**
  String get historyFieldLemma;

  /// No description provided for @historyFieldNotes.
  ///
  /// In id, this message translates to:
  /// **'Catatan'**
  String get historyFieldNotes;

  /// No description provided for @historyFieldDefinition.
  ///
  /// In id, this message translates to:
  /// **'Definisi'**
  String get historyFieldDefinition;

  /// No description provided for @historyFieldTranslation.
  ///
  /// In id, this message translates to:
  /// **'Terjemahan'**
  String get historyFieldTranslation;

  /// No description provided for @historyFieldMeaning.
  ///
  /// In id, this message translates to:
  /// **'Makna'**
  String get historyFieldMeaning;

  /// No description provided for @historyFieldExample.
  ///
  /// In id, this message translates to:
  /// **'Contoh'**
  String get historyFieldExample;

  /// No description provided for @historyFieldVariant.
  ///
  /// In id, this message translates to:
  /// **'Variasi'**
  String get historyFieldVariant;

  /// No description provided for @historyFieldCategory.
  ///
  /// In id, this message translates to:
  /// **'Kategori'**
  String get historyFieldCategory;

  /// No description provided for @historyFieldRelation.
  ///
  /// In id, this message translates to:
  /// **'Relasi'**
  String get historyFieldRelation;

  /// No description provided for @historyFieldImage.
  ///
  /// In id, this message translates to:
  /// **'Gambar'**
  String get historyFieldImage;

  /// No description provided for @historyFieldPronunciation.
  ///
  /// In id, this message translates to:
  /// **'Pengucapan'**
  String get historyFieldPronunciation;

  /// No description provided for @historyFieldWordType.
  ///
  /// In id, this message translates to:
  /// **'Jenis kata'**
  String get historyFieldWordType;

  /// No description provided for @historyFieldWordClass.
  ///
  /// In id, this message translates to:
  /// **'Kelas kata'**
  String get historyFieldWordClass;

  /// No description provided for @historyFieldLanguage.
  ///
  /// In id, this message translates to:
  /// **'Bahasa'**
  String get historyFieldLanguage;

  /// No description provided for @historyFieldVerificationStatus.
  ///
  /// In id, this message translates to:
  /// **'Status verifikasi'**
  String get historyFieldVerificationStatus;

  /// No description provided for @historyFieldStatus.
  ///
  /// In id, this message translates to:
  /// **'Status'**
  String get historyFieldStatus;

  /// No description provided for @historyFieldSupport.
  ///
  /// In id, this message translates to:
  /// **'Dukungan'**
  String get historyFieldSupport;

  /// No description provided for @historyFieldReason.
  ///
  /// In id, this message translates to:
  /// **'Alasan'**
  String get historyFieldReason;

  /// No description provided for @historyFieldCorrected.
  ///
  /// In id, this message translates to:
  /// **'Dikoreksi'**
  String get historyFieldCorrected;

  /// No description provided for @historyFieldCommaSeparated.
  ///
  /// In id, this message translates to:
  /// **'Pisah koma'**
  String get historyFieldCommaSeparated;

  /// No description provided for @historyFieldCreated.
  ///
  /// In id, this message translates to:
  /// **'Dibuat'**
  String get historyFieldCreated;

  /// No description provided for @historyFieldMergedOnCreate.
  ///
  /// In id, this message translates to:
  /// **'Digabung saat buat'**
  String get historyFieldMergedOnCreate;

  /// No description provided for @historyFieldMergedOnEdit.
  ///
  /// In id, this message translates to:
  /// **'Digabung saat edit'**
  String get historyFieldMergedOnEdit;

  /// No description provided for @historyFieldSelfApplied.
  ///
  /// In id, this message translates to:
  /// **'Terapkan sendiri'**
  String get historyFieldSelfApplied;

  /// No description provided for @historyFieldSourceId.
  ///
  /// In id, this message translates to:
  /// **'ID sumber'**
  String get historyFieldSourceId;

  /// No description provided for @historyFieldSplitOriginId.
  ///
  /// In id, this message translates to:
  /// **'ID asal pisah'**
  String get historyFieldSplitOriginId;

  /// No description provided for @historyFieldMeaningId.
  ///
  /// In id, this message translates to:
  /// **'ID makna'**
  String get historyFieldMeaningId;

  /// No description provided for @historyFieldMergedWordId.
  ///
  /// In id, this message translates to:
  /// **'ID kata digabung'**
  String get historyFieldMergedWordId;

  /// No description provided for @commonCancel.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get commonCancel;

  /// Semantics tombol kembali di bar melayang halaman ber-cover
  ///
  /// In id, this message translates to:
  /// **'Kembali'**
  String get commonBack;

  /// Tooltip/semantics tombol scroll ke atas di feed panjang (#201)
  ///
  /// In id, this message translates to:
  /// **'Kembali ke atas'**
  String get commonBackToTop;

  /// No description provided for @commonRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get commonRetry;

  /// No description provided for @commonSave.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get commonSave;

  /// No description provided for @commonReject.
  ///
  /// In id, this message translates to:
  /// **'Tolak'**
  String get commonReject;

  /// No description provided for @commonApprove.
  ///
  /// In id, this message translates to:
  /// **'Setujui'**
  String get commonApprove;

  /// No description provided for @commonSkip.
  ///
  /// In id, this message translates to:
  /// **'Lewati'**
  String get commonSkip;

  /// No description provided for @commonDone.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get commonDone;

  /// No description provided for @commonClose.
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get commonClose;

  /// No description provided for @commonDelete.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get commonDelete;

  /// No description provided for @commonYes.
  ///
  /// In id, this message translates to:
  /// **'Ya'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In id, this message translates to:
  /// **'Tidak'**
  String get commonNo;

  /// No description provided for @commonPrimary.
  ///
  /// In id, this message translates to:
  /// **'Utama'**
  String get commonPrimary;

  /// No description provided for @commonEmptyField.
  ///
  /// In id, this message translates to:
  /// **'Belum diisi'**
  String get commonEmptyField;

  /// No description provided for @commonNoDetail.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada detail.'**
  String get commonNoDetail;

  /// No description provided for @commonLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat detail'**
  String get commonLoadFailed;

  /// No description provided for @commonForbiddenBody.
  ///
  /// In id, this message translates to:
  /// **'Kamu tidak berwenang meninjau usulan.'**
  String get commonForbiddenBody;

  /// No description provided for @commonForbiddenRole.
  ///
  /// In id, this message translates to:
  /// **'Role tidak diizinkan mengakses endpoint ini'**
  String get commonForbiddenRole;

  /// No description provided for @commonVerifierArea.
  ///
  /// In id, this message translates to:
  /// **'Area Verifikator'**
  String get commonVerifierArea;

  /// No description provided for @commonReason.
  ///
  /// In id, this message translates to:
  /// **'Alasan'**
  String get commonReason;

  /// Semantics / label tombol tempel clipboard di samping field URL
  ///
  /// In id, this message translates to:
  /// **'Tempel'**
  String get commonPaste;

  /// Toast bila tempel ditekan tapi clipboard kosong
  ///
  /// In id, this message translates to:
  /// **'Clipboard kosong'**
  String get commonClipboardEmpty;

  /// No description provided for @reviewEntityWord.
  ///
  /// In id, this message translates to:
  /// **'Kata'**
  String get reviewEntityWord;

  /// No description provided for @reviewEntityPronunciation.
  ///
  /// In id, this message translates to:
  /// **'Pelafalan'**
  String get reviewEntityPronunciation;

  /// No description provided for @reviewEntityWordImage.
  ///
  /// In id, this message translates to:
  /// **'Gambar'**
  String get reviewEntityWordImage;

  /// No description provided for @reviewEntityWordAudio.
  ///
  /// In id, this message translates to:
  /// **'Audio'**
  String get reviewEntityWordAudio;

  /// No description provided for @reviewEntityExample.
  ///
  /// In id, this message translates to:
  /// **'Contoh kalimat'**
  String get reviewEntityExample;

  /// No description provided for @reviewEntityMeaning.
  ///
  /// In id, this message translates to:
  /// **'Makna'**
  String get reviewEntityMeaning;

  /// No description provided for @reviewEntityOther.
  ///
  /// In id, this message translates to:
  /// **'Usulan'**
  String get reviewEntityOther;

  /// No description provided for @reviewStatusPending.
  ///
  /// In id, this message translates to:
  /// **'Menunggu'**
  String get reviewStatusPending;

  /// No description provided for @reviewStatusApproved.
  ///
  /// In id, this message translates to:
  /// **'Disetujui'**
  String get reviewStatusApproved;

  /// No description provided for @reviewStatusRejected.
  ///
  /// In id, this message translates to:
  /// **'Ditolak'**
  String get reviewStatusRejected;

  /// No description provided for @reviewStatusCorrected.
  ///
  /// In id, this message translates to:
  /// **'Dikoreksi'**
  String get reviewStatusCorrected;

  /// No description provided for @reviewStatusReopened.
  ///
  /// In id, this message translates to:
  /// **'Dibuka ulang'**
  String get reviewStatusReopened;

  /// No description provided for @reviewStatusAll.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get reviewStatusAll;

  /// No description provided for @reviewContributorFallback.
  ///
  /// In id, this message translates to:
  /// **'Kontributor'**
  String get reviewContributorFallback;

  /// No description provided for @reviewHomeStart.
  ///
  /// In id, this message translates to:
  /// **'Mulai tinjau'**
  String get reviewHomeStart;

  /// No description provided for @reviewHomeContributionTitle.
  ///
  /// In id, this message translates to:
  /// **'Ada usulan yang menunggu'**
  String get reviewHomeContributionTitle;

  /// No description provided for @reviewHomeContributionSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Antrean kontribusi untuk ditinjau'**
  String get reviewHomeContributionSubtitle;

  /// No description provided for @reviewHomeCompleteWordTitle.
  ///
  /// In id, this message translates to:
  /// **'Perbaiki/lengkapi kata'**
  String get reviewHomeCompleteWordTitle;

  /// No description provided for @reviewHomeCompleteWordSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Tambah makna, relasi, variasi penulisan, contoh, dan rekam pelafalan'**
  String get reviewHomeCompleteWordSubtitle;

  /// No description provided for @reviewHomeSuggestionTitle.
  ///
  /// In id, this message translates to:
  /// **'Usulan edit'**
  String get reviewHomeSuggestionTitle;

  /// No description provided for @reviewHomeSuggestionWaiting.
  ///
  /// In id, this message translates to:
  /// **'Ada usulan edit yang menunggu'**
  String get reviewHomeSuggestionWaiting;

  /// No description provided for @reviewHomeSuggestionSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Antrean usulan perubahan kata'**
  String get reviewHomeSuggestionSubtitle;

  /// No description provided for @reviewHomeDiscussionTitle.
  ///
  /// In id, this message translates to:
  /// **'Tinjauan Diskusi'**
  String get reviewHomeDiscussionTitle;

  /// No description provided for @reviewHomeDiscussionWaiting.
  ///
  /// In id, this message translates to:
  /// **'Ada diskusi yang menunggu'**
  String get reviewHomeDiscussionWaiting;

  /// No description provided for @reviewHomeDiscussionSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Antrean Ruang Diskusi untuk ditinjau'**
  String get reviewHomeDiscussionSubtitle;

  /// No description provided for @reviewHomeSearchMissTitle.
  ///
  /// In id, this message translates to:
  /// **'Pencarian kosong'**
  String get reviewHomeSearchMissTitle;

  /// No description provided for @reviewHomeSearchMissSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Tayangkan ke publik atau usulkan sendiri'**
  String get reviewHomeSearchMissSubtitle;

  /// No description provided for @reviewHomeHistoryTitle.
  ///
  /// In id, this message translates to:
  /// **'Riwayat tinjauan'**
  String get reviewHomeHistoryTitle;

  /// No description provided for @reviewHomeHistorySubtitle.
  ///
  /// In id, this message translates to:
  /// **'Keputusan yang sudah kamu berikan'**
  String get reviewHomeHistorySubtitle;

  /// Tile hub verifikator: antrean usulan usaha
  ///
  /// In id, this message translates to:
  /// **'Usulan usaha'**
  String get reviewHomeUsahaTitle;

  /// No description provided for @reviewHomeUsahaSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Antrean usaha menunggu tinjauan'**
  String get reviewHomeUsahaSubtitle;

  /// No description provided for @reviewHomeUsahaWaiting.
  ///
  /// In id, this message translates to:
  /// **'Ada usulan usaha yang menunggu'**
  String get reviewHomeUsahaWaiting;

  /// Tile hub verifikator: antrean usulan wisata
  ///
  /// In id, this message translates to:
  /// **'Usulan wisata'**
  String get reviewHomePlaceTitle;

  /// No description provided for @reviewHomePlaceSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Antrean wisata menunggu tinjauan'**
  String get reviewHomePlaceSubtitle;

  /// No description provided for @reviewHomePlaceWaiting.
  ///
  /// In id, this message translates to:
  /// **'Ada usulan wisata yang menunggu'**
  String get reviewHomePlaceWaiting;

  /// Tile hub verifikator: antrean usulan kuliner
  ///
  /// In id, this message translates to:
  /// **'Usulan kuliner'**
  String get reviewHomeCulinaryTitle;

  /// No description provided for @reviewHomeCulinarySubtitle.
  ///
  /// In id, this message translates to:
  /// **'Antrean kuliner menunggu tinjauan'**
  String get reviewHomeCulinarySubtitle;

  /// No description provided for @reviewHomeCulinaryWaiting.
  ///
  /// In id, this message translates to:
  /// **'Ada usulan kuliner yang menunggu'**
  String get reviewHomeCulinaryWaiting;

  /// Tile hub verifikator: antrean usulan acara
  ///
  /// In id, this message translates to:
  /// **'Usulan acara'**
  String get reviewHomeEventTitle;

  /// No description provided for @reviewHomeEventSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Antrean acara menunggu tinjauan'**
  String get reviewHomeEventSubtitle;

  /// No description provided for @reviewHomeEventWaiting.
  ///
  /// In id, this message translates to:
  /// **'Ada usulan acara yang menunggu'**
  String get reviewHomeEventWaiting;

  /// Tile hub verifikator: antrean usulan layanan publik
  ///
  /// In id, this message translates to:
  /// **'Usulan layanan publik'**
  String get reviewHomeLayananTitle;

  /// No description provided for @reviewHomeLayananSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Antrean layanan publik menunggu tinjauan'**
  String get reviewHomeLayananSubtitle;

  /// No description provided for @reviewHomeLayananWaiting.
  ///
  /// In id, this message translates to:
  /// **'Ada usulan layanan publik yang menunggu'**
  String get reviewHomeLayananWaiting;

  /// Tile hub verifikator yang membuka submenu usulan eksplorasi
  ///
  /// In id, this message translates to:
  /// **'Eksplorasi'**
  String get reviewHomeExploreTitle;

  /// No description provided for @reviewHomeExploreSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Wisata, usaha, kuliner, acara, dan layanan publik'**
  String get reviewHomeExploreSubtitle;

  /// No description provided for @reviewHomeExploreWaiting.
  ///
  /// In id, this message translates to:
  /// **'Ada usulan eksplorasi yang menunggu'**
  String get reviewHomeExploreWaiting;

  /// No description provided for @reviewQueueLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat antrean'**
  String get reviewQueueLoadFailed;

  /// No description provided for @reviewQueueEmpty.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada usulan yang menunggu'**
  String get reviewQueueEmpty;

  /// No description provided for @reviewQueueEmptyHint.
  ///
  /// In id, this message translates to:
  /// **'Usulan baru dari kontributor akan muncul di sini.'**
  String get reviewQueueEmptyHint;

  /// No description provided for @reviewQueueStart.
  ///
  /// In id, this message translates to:
  /// **'Mulai tinjau'**
  String get reviewQueueStart;

  /// No description provided for @reviewQueueStartCount.
  ///
  /// In id, this message translates to:
  /// **'Mulai tinjau ({count})'**
  String reviewQueueStartCount(String count);

  /// No description provided for @reviewQueueStartMore.
  ///
  /// In id, this message translates to:
  /// **'Mulai tinjau ({count}+)'**
  String reviewQueueStartMore(String count);

  /// No description provided for @reviewSkeletonProposalTitle.
  ///
  /// In id, this message translates to:
  /// **'Usulan kata contoh'**
  String get reviewSkeletonProposalTitle;

  /// No description provided for @reviewSkeletonProposalMeta.
  ///
  /// In id, this message translates to:
  /// **'Kata · kontributor · 21 Sep 2026 00:00'**
  String get reviewSkeletonProposalMeta;

  /// No description provided for @reviewSkeletonLemma.
  ///
  /// In id, this message translates to:
  /// **'Lemma contoh'**
  String get reviewSkeletonLemma;

  /// No description provided for @reviewSuggestionsTitle.
  ///
  /// In id, this message translates to:
  /// **'Usulan edit'**
  String get reviewSuggestionsTitle;

  /// No description provided for @reviewSuggestionsLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat usulan edit'**
  String get reviewSuggestionsLoadFailed;

  /// No description provided for @reviewSuggestionsEmpty.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada usulan edit menunggu'**
  String get reviewSuggestionsEmpty;

  /// No description provided for @reviewSuggestionDetailTitle.
  ///
  /// In id, this message translates to:
  /// **'Detail usulan edit'**
  String get reviewSuggestionDetailTitle;

  /// No description provided for @reviewSuggestionRejectTitle.
  ///
  /// In id, this message translates to:
  /// **'Tolak usulan'**
  String get reviewSuggestionRejectTitle;

  /// No description provided for @reviewSuggestionRejectBody.
  ///
  /// In id, this message translates to:
  /// **'Berikan alasan penolakan untuk kontributor.'**
  String get reviewSuggestionRejectBody;

  /// No description provided for @reviewSuggestionRejectedToast.
  ///
  /// In id, this message translates to:
  /// **'Usulan ditolak'**
  String get reviewSuggestionRejectedToast;

  /// No description provided for @reviewSuggestionApprovedToast.
  ///
  /// In id, this message translates to:
  /// **'Usulan disetujui'**
  String get reviewSuggestionApprovedToast;

  /// No description provided for @reviewSuggestionFrom.
  ///
  /// In id, this message translates to:
  /// **'Dari {contributor} · {date}'**
  String reviewSuggestionFrom(String contributor, String date);

  /// No description provided for @reviewSuggestionReason.
  ///
  /// In id, this message translates to:
  /// **'Alasan: {reason}'**
  String reviewSuggestionReason(String reason);

  /// No description provided for @reviewSuggestionComparison.
  ///
  /// In id, this message translates to:
  /// **'Perbandingan'**
  String get reviewSuggestionComparison;

  /// No description provided for @reviewSuggestionNoDiff.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada diff ringkas'**
  String get reviewSuggestionNoDiff;

  /// No description provided for @reviewSuggestionApproveNote.
  ///
  /// In id, this message translates to:
  /// **'Setujui akan mempromosikan semua gambar staging (ImageKit) ke GitHub. Sensor/tolak per gambar bila perlu.'**
  String get reviewSuggestionApproveNote;

  /// No description provided for @reviewSuggestionStatus.
  ///
  /// In id, this message translates to:
  /// **'Status: {status}'**
  String reviewSuggestionStatus(String status);

  /// No description provided for @reviewSuggestionCurrentEmpty.
  ///
  /// In id, this message translates to:
  /// **'Sekarang: (kosong)'**
  String get reviewSuggestionCurrentEmpty;

  /// No description provided for @reviewSuggestionProposedEmpty.
  ///
  /// In id, this message translates to:
  /// **'Usulan: (kosong)'**
  String get reviewSuggestionProposedEmpty;

  /// No description provided for @reviewSuggestionCurrent.
  ///
  /// In id, this message translates to:
  /// **'Sekarang: {value}'**
  String reviewSuggestionCurrent(String value);

  /// No description provided for @reviewSuggestionProposed.
  ///
  /// In id, this message translates to:
  /// **'Usulan: {value}'**
  String reviewSuggestionProposed(String value);

  /// No description provided for @reviewSuggestionEntryType.
  ///
  /// In id, this message translates to:
  /// **'Jenis entri'**
  String get reviewSuggestionEntryType;

  /// Judul grup diff untuk makna ke-N pada detail usulan edit
  ///
  /// In id, this message translates to:
  /// **'Makna {index}'**
  String reviewSuggestionMeaningIndex(String index);

  /// No description provided for @reviewSuggestionMeaningNew.
  ///
  /// In id, this message translates to:
  /// **'Makna baru'**
  String get reviewSuggestionMeaningNew;

  /// No description provided for @reviewSuggestionExampleTranslation.
  ///
  /// In id, this message translates to:
  /// **'Arti contoh'**
  String get reviewSuggestionExampleTranslation;

  /// Baris nilai yang ditambahkan pada detail usulan edit
  ///
  /// In id, this message translates to:
  /// **'+ {value}'**
  String reviewSuggestionAdded(String value);

  /// Baris nilai yang dihapus pada detail usulan edit
  ///
  /// In id, this message translates to:
  /// **'- {value}'**
  String reviewSuggestionRemoved(String value);

  /// No description provided for @reviewSuggestionDiffCount.
  ///
  /// In id, this message translates to:
  /// **'{label}: {count} perubahan'**
  String reviewSuggestionDiffCount(String label, String count);

  /// No description provided for @reviewSuggestionDiffValue.
  ///
  /// In id, this message translates to:
  /// **'{label}: {value}'**
  String reviewSuggestionDiffValue(String label, String value);

  /// No description provided for @reviewChangeHintLemma.
  ///
  /// In id, this message translates to:
  /// **'lemma'**
  String get reviewChangeHintLemma;

  /// No description provided for @reviewChangeHintNotes.
  ///
  /// In id, this message translates to:
  /// **'catatan'**
  String get reviewChangeHintNotes;

  /// No description provided for @reviewChangeHintMeanings.
  ///
  /// In id, this message translates to:
  /// **'makna ({count})'**
  String reviewChangeHintMeanings(int count);

  /// Hint ringkas antrean review: jumlah contoh diubah
  ///
  /// In id, this message translates to:
  /// **'contoh ({count})'**
  String reviewChangeHintExamples(int count);

  /// No description provided for @reviewChangeHintImages.
  ///
  /// In id, this message translates to:
  /// **'gambar ({count})'**
  String reviewChangeHintImages(int count);

  /// No description provided for @reviewChangeHintFallback.
  ///
  /// In id, this message translates to:
  /// **'Perubahan usulan'**
  String get reviewChangeHintFallback;

  /// No description provided for @reviewHistoryTitle.
  ///
  /// In id, this message translates to:
  /// **'Riwayat verifikasi'**
  String get reviewHistoryTitle;

  /// No description provided for @reviewHistoryLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat riwayat'**
  String get reviewHistoryLoadFailed;

  /// No description provided for @reviewHistoryEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada keputusan verifikasi'**
  String get reviewHistoryEmpty;

  /// No description provided for @reviewHistoryEmptyFiltered.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada keputusan dengan status ini'**
  String get reviewHistoryEmptyFiltered;

  /// No description provided for @reviewHistoryDetailTitle.
  ///
  /// In id, this message translates to:
  /// **'Detail keputusan'**
  String get reviewHistoryDetailTitle;

  /// No description provided for @reviewHistoryDecisions.
  ///
  /// In id, this message translates to:
  /// **'Riwayat keputusan'**
  String get reviewHistoryDecisions;

  /// No description provided for @reviewHistoryReopenedToast.
  ///
  /// In id, this message translates to:
  /// **'Keputusan dibuka ulang'**
  String get reviewHistoryReopenedToast;

  /// No description provided for @reviewHistoryUnverifiedToast.
  ///
  /// In id, this message translates to:
  /// **'Verifikasi kata dicabut'**
  String get reviewHistoryUnverifiedToast;

  /// No description provided for @reviewHistoryReopenedNote.
  ///
  /// In id, this message translates to:
  /// **'Usulan ini sedang dibuka ulang. Lanjut tinjau untuk memberi keputusan baru.'**
  String get reviewHistoryReopenedNote;

  /// No description provided for @reviewHistoryReopenedHold.
  ///
  /// In id, this message translates to:
  /// **'Buka ulang menahan item dari antrean global sampai ada keputusan baru. Cabut verifikasi membalik status kata.'**
  String get reviewHistoryReopenedHold;

  /// No description provided for @reviewHistoryContinue.
  ///
  /// In id, this message translates to:
  /// **'Lanjut tinjau'**
  String get reviewHistoryContinue;

  /// No description provided for @reviewHistoryProcessing.
  ///
  /// In id, this message translates to:
  /// **'Memproses...'**
  String get reviewHistoryProcessing;

  /// No description provided for @reviewHistoryReopen.
  ///
  /// In id, this message translates to:
  /// **'Buka ulang'**
  String get reviewHistoryReopen;

  /// No description provided for @reviewHistoryUnverify.
  ///
  /// In id, this message translates to:
  /// **'Cabut verifikasi'**
  String get reviewHistoryUnverify;

  /// No description provided for @reviewHistorySkeletonMeta.
  ///
  /// In id, this message translates to:
  /// **'Disetujui · 21 Sep 2026 00:00'**
  String get reviewHistorySkeletonMeta;

  /// No description provided for @reviewSessionQueueDone.
  ///
  /// In id, this message translates to:
  /// **'Antrean selesai'**
  String get reviewSessionQueueDone;

  /// No description provided for @reviewSessionSkipped.
  ///
  /// In id, this message translates to:
  /// **'Dilewati.'**
  String get reviewSessionSkipped;

  /// Toast saat sesi tinjau auto-skip kartu entity kosong/orphan
  ///
  /// In id, this message translates to:
  /// **'Usulan tanpa isi dilewati.'**
  String get reviewSessionEntityMissingSkipped;

  /// Toast + keluar sesi jika terlalu banyak kartu rusak beruntun
  ///
  /// In id, this message translates to:
  /// **'Banyak usulan tanpa isi. Kembali ke antrean dulu.'**
  String get reviewSessionEntityMissingFlood;

  /// No description provided for @reviewSessionApprovedToast.
  ///
  /// In id, this message translates to:
  /// **'Usulan disetujui'**
  String get reviewSessionApprovedToast;

  /// No description provided for @reviewSessionRejectedToast.
  ///
  /// In id, this message translates to:
  /// **'Usulan ditolak'**
  String get reviewSessionRejectedToast;

  /// No description provided for @reviewSessionAlreadyProcessed.
  ///
  /// In id, this message translates to:
  /// **'Usulan ini sudah diproses.'**
  String get reviewSessionAlreadyProcessed;

  /// No description provided for @reviewSessionAccessDenied.
  ///
  /// In id, this message translates to:
  /// **'Akses ditolak'**
  String get reviewSessionAccessDenied;

  /// No description provided for @reviewSessionSaveFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyimpan keputusan'**
  String get reviewSessionSaveFailed;

  /// No description provided for @reviewSessionRestoreFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengembalikan kartu.'**
  String get reviewSessionRestoreFailed;

  /// No description provided for @reviewSessionRestoredToast.
  ///
  /// In id, this message translates to:
  /// **'Kartu sebelumnya dikembalikan'**
  String get reviewSessionRestoredToast;

  /// No description provided for @reviewSessionCorrectionSavedPending.
  ///
  /// In id, this message translates to:
  /// **'Koreksi disimpan. Usulan tetap menunggu.'**
  String get reviewSessionCorrectionSavedPending;

  /// No description provided for @reviewSessionCorrectionSavedClosed.
  ///
  /// In id, this message translates to:
  /// **'Koreksi disimpan dan usulan ditutup.'**
  String get reviewSessionCorrectionSavedClosed;

  /// No description provided for @reviewSessionCounter.
  ///
  /// In id, this message translates to:
  /// **'Tinjau · {position}/{total}'**
  String reviewSessionCounter(int position, int total);

  /// No description provided for @reviewSessionCounterCorrect.
  ///
  /// In id, this message translates to:
  /// **'Koreksi · {position}/{total}'**
  String reviewSessionCounterCorrect(int position, int total);

  /// No description provided for @reviewSessionVerifiedSelf.
  ///
  /// In id, this message translates to:
  /// **'Kata ini sudah terverifikasi. Tombol Tutup hanya menutup antrean.'**
  String get reviewSessionVerifiedSelf;

  /// No description provided for @reviewSessionVerifiedBy.
  ///
  /// In id, this message translates to:
  /// **'Kata ini sudah terverifikasi oleh @{verifier}. Tombol Tutup hanya menutup antrean.'**
  String reviewSessionVerifiedBy(String verifier);

  /// Label geser kanan dan semantics tombol saat kata sudah terverifikasi
  ///
  /// In id, this message translates to:
  /// **'Tutup antrean'**
  String get reviewSessionCloseQueue;

  /// Label pendek tombol yang menutup antrean kata sudah terverifikasi
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get reviewSessionCloseQueueButton;

  /// Toast setelah menutup antrean kata yang sudah terverifikasi
  ///
  /// In id, this message translates to:
  /// **'Antrean ditutup'**
  String get reviewSessionQueueClosedToast;

  /// No description provided for @reviewSessionVerifierNote.
  ///
  /// In id, this message translates to:
  /// **'Catatan verifikator'**
  String get reviewSessionVerifierNote;

  /// Judul sheet info usulan di kartu tinjau
  ///
  /// In id, this message translates to:
  /// **'Detail usulan'**
  String get reviewSessionProposalInfo;

  /// Label jenis entity di sheet info kartu tinjau
  ///
  /// In id, this message translates to:
  /// **'Jenis usulan'**
  String get reviewSessionInfoKind;

  /// Label pengusul di sheet info kartu tinjau
  ///
  /// In id, this message translates to:
  /// **'Pengusul'**
  String get reviewSessionInfoContributor;

  /// Label waktu usulan masuk di sheet info kartu tinjau
  ///
  /// In id, this message translates to:
  /// **'Dikirim'**
  String get reviewSessionInfoSubmitted;

  /// No description provided for @reviewSessionSkeletonTitle.
  ///
  /// In id, this message translates to:
  /// **'Judul usulan contoh'**
  String get reviewSessionSkeletonTitle;

  /// No description provided for @reviewSessionEntryType.
  ///
  /// In id, this message translates to:
  /// **'Jenis entri'**
  String get reviewSessionEntryType;

  /// No description provided for @reviewSessionSkeletonDate.
  ///
  /// In id, this message translates to:
  /// **'21 Sep 2026 00:00'**
  String get reviewSessionSkeletonDate;

  /// No description provided for @reviewSessionSkeletonSection.
  ///
  /// In id, this message translates to:
  /// **'Judul bagian preview'**
  String get reviewSessionSkeletonSection;

  /// No description provided for @reviewSessionSkeletonBody.
  ///
  /// In id, this message translates to:
  /// **'Isi ringkas usulan agar kerangka kartu mendekati layout asli saat loading.'**
  String get reviewSessionSkeletonBody;

  /// No description provided for @reviewSessionSkeletonMeta.
  ///
  /// In id, this message translates to:
  /// **'Baris meta tambahan untuk shimmer.'**
  String get reviewSessionSkeletonMeta;

  /// No description provided for @reviewSessionCorrect.
  ///
  /// In id, this message translates to:
  /// **'Koreksi'**
  String get reviewSessionCorrect;

  /// No description provided for @reviewSessionBack.
  ///
  /// In id, this message translates to:
  /// **'Kembali ke kartu sebelumnya'**
  String get reviewSessionBack;

  /// No description provided for @reviewSwipeApprove.
  ///
  /// In id, this message translates to:
  /// **'Setujui'**
  String get reviewSwipeApprove;

  /// No description provided for @reviewSwipeReject.
  ///
  /// In id, this message translates to:
  /// **'Tolak'**
  String get reviewSwipeReject;

  /// No description provided for @reviewSwipeSkip.
  ///
  /// In id, this message translates to:
  /// **'Lewati'**
  String get reviewSwipeSkip;

  /// No description provided for @reviewRejectReasonInaccurate.
  ///
  /// In id, this message translates to:
  /// **'Kurang akurat'**
  String get reviewRejectReasonInaccurate;

  /// No description provided for @reviewRejectReasonSpelling.
  ///
  /// In id, this message translates to:
  /// **'Ejaan atau penulisan salah'**
  String get reviewRejectReasonSpelling;

  /// No description provided for @reviewRejectReasonDuplicate.
  ///
  /// In id, this message translates to:
  /// **'Duplikat entri yang sudah ada'**
  String get reviewRejectReasonDuplicate;

  /// No description provided for @reviewRejectReasonIrrelevant.
  ///
  /// In id, this message translates to:
  /// **'Tidak relevan'**
  String get reviewRejectReasonIrrelevant;

  /// No description provided for @reviewRejectReasonMedia.
  ///
  /// In id, this message translates to:
  /// **'Media (gambar/audio) tidak sesuai'**
  String get reviewRejectReasonMedia;

  /// No description provided for @reviewRejectReasonInappropriate.
  ///
  /// In id, this message translates to:
  /// **'Konten tidak pantas'**
  String get reviewRejectReasonInappropriate;

  /// No description provided for @reviewRejectReasonIncomplete.
  ///
  /// In id, this message translates to:
  /// **'Informasi kurang lengkap'**
  String get reviewRejectReasonIncomplete;

  /// No description provided for @reviewRejectReasonOther.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get reviewRejectReasonOther;

  /// No description provided for @reviewRejectSheetTitle.
  ///
  /// In id, this message translates to:
  /// **'Tolak usulan'**
  String get reviewRejectSheetTitle;

  /// No description provided for @reviewRejectSheetBody.
  ///
  /// In id, this message translates to:
  /// **'Pilih alasan agar kontributor tahu apa yang perlu diperbaiki.'**
  String get reviewRejectSheetBody;

  /// No description provided for @reviewRejectReasonLabel.
  ///
  /// In id, this message translates to:
  /// **'Alasan penolakan'**
  String get reviewRejectReasonLabel;

  /// No description provided for @reviewRejectReasonHint.
  ///
  /// In id, this message translates to:
  /// **'Jelaskan alasan penolakan'**
  String get reviewRejectReasonHint;

  /// No description provided for @reviewDiscussionQueueTitle.
  ///
  /// In id, this message translates to:
  /// **'Tinjauan Diskusi'**
  String get reviewDiscussionQueueTitle;

  /// No description provided for @reviewDiscussionQueueLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat antrean diskusi'**
  String get reviewDiscussionQueueLoadFailed;

  /// No description provided for @reviewDiscussionQueueEmpty.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada diskusi menunggu tinjauan'**
  String get reviewDiscussionQueueEmpty;

  /// No description provided for @reviewDiscussionDetailTitle.
  ///
  /// In id, this message translates to:
  /// **'Tinjau diskusi'**
  String get reviewDiscussionDetailTitle;

  /// No description provided for @reviewDiscussionHasLink.
  ///
  /// In id, this message translates to:
  /// **'Ada tautan'**
  String get reviewDiscussionHasLink;

  /// No description provided for @reviewDiscussionNoText.
  ///
  /// In id, this message translates to:
  /// **'(tanpa teks)'**
  String get reviewDiscussionNoText;

  /// No description provided for @reviewDiscussionSkeletonExcerpt.
  ///
  /// In id, this message translates to:
  /// **'Cuplikan diskusi contoh'**
  String get reviewDiscussionSkeletonExcerpt;

  /// No description provided for @reviewDiscussionSkeletonMeta.
  ///
  /// In id, this message translates to:
  /// **'Pengirim · baru saja'**
  String get reviewDiscussionSkeletonMeta;

  /// No description provided for @reviewDiscussionApprovedToast.
  ///
  /// In id, this message translates to:
  /// **'Diskusi disetujui dan tayang'**
  String get reviewDiscussionApprovedToast;

  /// No description provided for @reviewDiscussionRejectedToast.
  ///
  /// In id, this message translates to:
  /// **'Diskusi ditolak'**
  String get reviewDiscussionRejectedToast;

  /// No description provided for @reviewDiscussionPhotosSafe.
  ///
  /// In id, this message translates to:
  /// **'Pastikan semua foto aman'**
  String get reviewDiscussionPhotosSafe;

  /// No description provided for @reviewDiscussionApprovePhotos.
  ///
  /// In id, this message translates to:
  /// **'Kamu menyetujui {approved} foto ({censored} tersensor · {flagged} ber-flag kekerasan).'**
  String reviewDiscussionApprovePhotos(int approved, int censored, int flagged);

  /// No description provided for @reviewDiscussionPhotoChecklist.
  ///
  /// In id, this message translates to:
  /// **'Pastikan foto bukan NSFW, aman ditayangkan publik, data sensitif sudah disensor bila perlu, dan flag kekerasan sudah ditempel bila perlu.'**
  String get reviewDiscussionPhotoChecklist;

  /// No description provided for @reviewDiscussionConfirmCheck.
  ///
  /// In id, this message translates to:
  /// **'Saya sudah memeriksa, setujui'**
  String get reviewDiscussionConfirmCheck;

  /// No description provided for @reviewDiscussionRejectTitle.
  ///
  /// In id, this message translates to:
  /// **'Tolak diskusi'**
  String get reviewDiscussionRejectTitle;

  /// No description provided for @reviewDiscussionRejectReasonRequired.
  ///
  /// In id, this message translates to:
  /// **'Berikan alasan penolakan (wajib).'**
  String get reviewDiscussionRejectReasonRequired;

  /// No description provided for @reviewDiscussionInvalidLink.
  ///
  /// In id, this message translates to:
  /// **'Tautan tidak valid'**
  String get reviewDiscussionInvalidLink;

  /// No description provided for @reviewDiscussionCannotOpenLink.
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa membuka tautan'**
  String get reviewDiscussionCannotOpenLink;

  /// No description provided for @reviewDiscussionStagingImageMissing.
  ///
  /// In id, this message translates to:
  /// **'URL gambar staging tidak tersedia'**
  String get reviewDiscussionStagingImageMissing;

  /// No description provided for @reviewDiscussionAttachmentCount.
  ///
  /// In id, this message translates to:
  /// **'Lampiran gambar ({count})'**
  String reviewDiscussionAttachmentCount(int count);

  /// No description provided for @reviewDiscussionTapPhotoFull.
  ///
  /// In id, this message translates to:
  /// **'Ketuk foto untuk melihat ukuran penuh'**
  String get reviewDiscussionTapPhotoFull;

  /// No description provided for @reviewDiscussionEditCensor.
  ///
  /// In id, this message translates to:
  /// **'Edit sensor'**
  String get reviewDiscussionEditCensor;

  /// No description provided for @reviewDiscussionCensor.
  ///
  /// In id, this message translates to:
  /// **'Sensor'**
  String get reviewDiscussionCensor;

  /// No description provided for @reviewDiscussionForceViolence.
  ///
  /// In id, this message translates to:
  /// **'Gambar {index}: berisi kekerasan'**
  String reviewDiscussionForceViolence(int index);

  /// No description provided for @reviewDiscussionForceViolenceHint.
  ///
  /// In id, this message translates to:
  /// **'Centang jika foto menunjukkan kekerasan'**
  String get reviewDiscussionForceViolenceHint;

  /// No description provided for @reviewDiscussionForceViolenceLabel.
  ///
  /// In id, this message translates to:
  /// **'Gambar {index} berisi kekerasan'**
  String reviewDiscussionForceViolenceLabel(int index);

  /// No description provided for @reviewDiscussionApprovePublish.
  ///
  /// In id, this message translates to:
  /// **'Setujui & tayangkan'**
  String get reviewDiscussionApprovePublish;

  /// No description provided for @reviewDiscussionStatus.
  ///
  /// In id, this message translates to:
  /// **'Status: {status}'**
  String reviewDiscussionStatus(String status);

  /// No description provided for @reviewCensorTitle.
  ///
  /// In id, this message translates to:
  /// **'Sensor gambar'**
  String get reviewCensorTitle;

  /// No description provided for @reviewCensorLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat gambar. Coba lagi dalam beberapa saat.'**
  String get reviewCensorLoadFailed;

  /// No description provided for @reviewCensorReadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal baca piksel'**
  String get reviewCensorReadFailed;

  /// No description provided for @reviewCensorEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Body kosong'**
  String get reviewCensorEmptyBody;

  /// No description provided for @reviewCensorExportFailed.
  ///
  /// In id, this message translates to:
  /// **'Export gagal'**
  String get reviewCensorExportFailed;

  /// No description provided for @reviewCensorSaveFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyimpan hasil sensor'**
  String get reviewCensorSaveFailed;

  /// No description provided for @reviewCensorHint.
  ///
  /// In id, this message translates to:
  /// **'Geser jari untuk menyensor. Mode: pixelate, blur, atau blok.'**
  String get reviewCensorHint;

  /// No description provided for @reviewCensorModePixelate.
  ///
  /// In id, this message translates to:
  /// **'Pixelate'**
  String get reviewCensorModePixelate;

  /// No description provided for @reviewCensorModeBlur.
  ///
  /// In id, this message translates to:
  /// **'Blur'**
  String get reviewCensorModeBlur;

  /// No description provided for @reviewCensorModeBlock.
  ///
  /// In id, this message translates to:
  /// **'Blok'**
  String get reviewCensorModeBlock;

  /// No description provided for @reviewCensorBrushSize.
  ///
  /// In id, this message translates to:
  /// **'Ukuran kuas'**
  String get reviewCensorBrushSize;

  /// No description provided for @reviewCensorApply.
  ///
  /// In id, this message translates to:
  /// **'Terapkan sensor'**
  String get reviewCensorApply;

  /// No description provided for @reviewSearchMissTitle.
  ///
  /// In id, this message translates to:
  /// **'Pencarian kosong'**
  String get reviewSearchMissTitle;

  /// No description provided for @reviewSearchMissLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat pencarian kosong'**
  String get reviewSearchMissLoadFailed;

  /// No description provided for @reviewSearchMissEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada pencarian kosong yang belum terjawab. Warga yang mencari kata belum ada akar yang cocok.'**
  String get reviewSearchMissEmpty;

  /// No description provided for @reviewSearchMissSwipeHint.
  ///
  /// In id, this message translates to:
  /// **'Kanan tayang · kiri singkirkan · atas lewati - atau ketuk kartu untuk mengusulkan.'**
  String get reviewSearchMissSwipeHint;

  /// No description provided for @reviewSearchMissPublish.
  ///
  /// In id, this message translates to:
  /// **'Tayang'**
  String get reviewSearchMissPublish;

  /// No description provided for @reviewSearchMissDismiss.
  ///
  /// In id, this message translates to:
  /// **'Singkirkan'**
  String get reviewSearchMissDismiss;

  /// No description provided for @reviewSearchMissDone.
  ///
  /// In id, this message translates to:
  /// **'Selesai - semua pencarian kosong sudah ditangani.'**
  String get reviewSearchMissDone;

  /// No description provided for @reviewSearchMissReload.
  ///
  /// In id, this message translates to:
  /// **'Muat ulang'**
  String get reviewSearchMissReload;

  /// No description provided for @reviewSearchMissCorrect.
  ///
  /// In id, this message translates to:
  /// **'Koreksi term'**
  String get reviewSearchMissCorrect;

  /// No description provided for @reviewSearchMissCorrectHint.
  ///
  /// In id, this message translates to:
  /// **'Perbaiki salah ketik warga sebelum ditayangkan.'**
  String get reviewSearchMissCorrectHint;

  /// No description provided for @reviewSearchMissTerm.
  ///
  /// In id, this message translates to:
  /// **'Term'**
  String get reviewSearchMissTerm;

  /// No description provided for @reviewSearchMissCorrectedToast.
  ///
  /// In id, this message translates to:
  /// **'\"{term}\" dikoreksi'**
  String reviewSearchMissCorrectedToast(String term);

  /// No description provided for @reviewSearchMissPublishedToast.
  ///
  /// In id, this message translates to:
  /// **'\"{term}\" tayang di beranda publik'**
  String reviewSearchMissPublishedToast(String term);

  /// No description provided for @reviewSearchMissSkippedToast.
  ///
  /// In id, this message translates to:
  /// **'\"{term}\" sudah tayang - dilewati'**
  String reviewSearchMissSkippedToast(String term);

  /// No description provided for @reviewSearchMissDirectionIdSbs.
  ///
  /// In id, this message translates to:
  /// **'Indonesia → Sambas'**
  String get reviewSearchMissDirectionIdSbs;

  /// No description provided for @reviewSearchMissDirectionSbsId.
  ///
  /// In id, this message translates to:
  /// **'Sambas → Indonesia'**
  String get reviewSearchMissDirectionSbsId;

  /// No description provided for @reviewSearchMissDirectionHits.
  ///
  /// In id, this message translates to:
  /// **'{direction} · {count}× dicari'**
  String reviewSearchMissDirectionHits(Object count, Object direction);

  /// No description provided for @reviewSearchMissHits.
  ///
  /// In id, this message translates to:
  /// **'{count} dicari'**
  String reviewSearchMissHits(int count);

  /// No description provided for @reviewSearchMissNotPublished.
  ///
  /// In id, this message translates to:
  /// **'belum tayang'**
  String get reviewSearchMissNotPublished;

  /// No description provided for @reviewSearchMissTapToSuggest.
  ///
  /// In id, this message translates to:
  /// **'Ketuk untuk mengusulkan kata ini.'**
  String get reviewSearchMissTapToSuggest;

  /// No description provided for @reviewPreviewAudioProposal.
  ///
  /// In id, this message translates to:
  /// **'Audio usulan'**
  String get reviewPreviewAudioProposal;

  /// No description provided for @reviewPreviewTapToRead.
  ///
  /// In id, this message translates to:
  /// **'Ketuk untuk baca selengkapnya'**
  String get reviewPreviewTapToRead;

  /// No description provided for @reviewPreviewNoMeaning.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada makna.'**
  String get reviewPreviewNoMeaning;

  /// No description provided for @reviewPreviewProposedWord.
  ///
  /// In id, this message translates to:
  /// **'Kata yang diusulkan'**
  String get reviewPreviewProposedWord;

  /// No description provided for @reviewPreviewCompleteness.
  ///
  /// In id, this message translates to:
  /// **'Kelengkapan'**
  String get reviewPreviewCompleteness;

  /// No description provided for @reviewPreviewSynonyms.
  ///
  /// In id, this message translates to:
  /// **'Sinonim'**
  String get reviewPreviewSynonyms;

  /// No description provided for @reviewPreviewAntonyms.
  ///
  /// In id, this message translates to:
  /// **'Antonim'**
  String get reviewPreviewAntonyms;

  /// No description provided for @reviewPreviewVariants.
  ///
  /// In id, this message translates to:
  /// **'Variasi'**
  String get reviewPreviewVariants;

  /// No description provided for @reviewPreviewTranslation.
  ///
  /// In id, this message translates to:
  /// **'Terjemahan: {text}'**
  String reviewPreviewTranslation(String text);

  /// No description provided for @reviewPreviewProposedImage.
  ///
  /// In id, this message translates to:
  /// **'Gambar yang diusulkan'**
  String get reviewPreviewProposedImage;

  /// No description provided for @reviewPreviewForWord.
  ///
  /// In id, this message translates to:
  /// **'Untuk kata “{lemma}”'**
  String reviewPreviewForWord(String lemma);

  /// No description provided for @reviewPreviewImageUrlMissing.
  ///
  /// In id, this message translates to:
  /// **'URL gambar tidak tersedia.'**
  String get reviewPreviewImageUrlMissing;

  /// No description provided for @reviewPreviewTapToEnlarge.
  ///
  /// In id, this message translates to:
  /// **'Ketuk untuk perbesar'**
  String get reviewPreviewTapToEnlarge;

  /// No description provided for @reviewPreviewAltText.
  ///
  /// In id, this message translates to:
  /// **'Alt text'**
  String get reviewPreviewAltText;

  /// No description provided for @reviewPreviewAudioFileMissing.
  ///
  /// In id, this message translates to:
  /// **'File audio tidak tersedia.'**
  String get reviewPreviewAudioFileMissing;

  /// No description provided for @reviewPreviewDurasi.
  ///
  /// In id, this message translates to:
  /// **'Durasi'**
  String get reviewPreviewDurasi;

  /// No description provided for @reviewPreviewUkuran.
  ///
  /// In id, this message translates to:
  /// **'Ukuran'**
  String get reviewPreviewUkuran;

  /// No description provided for @reviewPreviewTipe.
  ///
  /// In id, this message translates to:
  /// **'Tipe'**
  String get reviewPreviewTipe;

  /// No description provided for @reviewPreviewProposedPronunciation.
  ///
  /// In id, this message translates to:
  /// **'Pelafalan yang diusulkan'**
  String get reviewPreviewProposedPronunciation;

  /// No description provided for @reviewPreviewNotation.
  ///
  /// In id, this message translates to:
  /// **'Notasi: {notation}'**
  String reviewPreviewNotation(String notation);

  /// Preview kosong saat entity kontribusi null/hilang di sesi tinjau
  ///
  /// In id, this message translates to:
  /// **'Isi usulan tidak bisa dimuat. Lewati kartu ini atau coba lagi nanti.'**
  String get reviewPreviewEntityMissing;

  /// No description provided for @reviewPreviewProposedMeaning.
  ///
  /// In id, this message translates to:
  /// **'Makna yang diusulkan'**
  String get reviewPreviewProposedMeaning;

  /// No description provided for @reviewPreviewSourceOfMeaning.
  ///
  /// In id, this message translates to:
  /// **'Sumber makna'**
  String get reviewPreviewSourceOfMeaning;

  /// No description provided for @reviewPreviewTranslationSection.
  ///
  /// In id, this message translates to:
  /// **'Terjemahan'**
  String get reviewPreviewTranslationSection;

  /// No description provided for @reviewPreviewTranslationEmptyDeliberate.
  ///
  /// In id, this message translates to:
  /// **'Kontributor sengaja tidak mengisi terjemahan.'**
  String get reviewPreviewTranslationEmptyDeliberate;

  /// No description provided for @reviewPreviewTranslationMarkedEmpty.
  ///
  /// In id, this message translates to:
  /// **'Ditandai ada terjemahan, tetapi belum diisi.'**
  String get reviewPreviewTranslationMarkedEmpty;

  /// No description provided for @reviewPreviewTranslationNone.
  ///
  /// In id, this message translates to:
  /// **'Belum ada terjemahan.'**
  String get reviewPreviewTranslationNone;

  /// No description provided for @reviewPreviewProposedExample.
  ///
  /// In id, this message translates to:
  /// **'Contoh kalimat yang diusulkan'**
  String get reviewPreviewProposedExample;

  /// No description provided for @reviewPreviewSambasSentence.
  ///
  /// In id, this message translates to:
  /// **'Kalimat sambas'**
  String get reviewPreviewSambasSentence;

  /// No description provided for @reviewPreviewTranslationSentence.
  ///
  /// In id, this message translates to:
  /// **'Kalimat terjemahan'**
  String get reviewPreviewTranslationSentence;

  /// No description provided for @reviewPreviewSourceType.
  ///
  /// In id, this message translates to:
  /// **'Jenis sumber'**
  String get reviewPreviewSourceType;

  /// No description provided for @reviewPreviewProposalContent.
  ///
  /// In id, this message translates to:
  /// **'Isi usulan'**
  String get reviewPreviewProposalContent;

  /// No description provided for @reviewPreviewDetailLabel.
  ///
  /// In id, this message translates to:
  /// **'Detail'**
  String get reviewPreviewDetailLabel;

  /// No description provided for @reviewPreviewPlayRecording.
  ///
  /// In id, this message translates to:
  /// **'Putar rekaman'**
  String get reviewPreviewPlayRecording;

  /// No description provided for @reviewPreviewPlayFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memutar - ketuk lagi'**
  String get reviewPreviewPlayFailed;

  /// No description provided for @reviewPreviewPlaying.
  ///
  /// In id, this message translates to:
  /// **'Sedang diputar'**
  String get reviewPreviewPlaying;

  /// No description provided for @reviewPreviewTapToListen.
  ///
  /// In id, this message translates to:
  /// **'Ketuk untuk mendengar'**
  String get reviewPreviewTapToListen;

  /// No description provided for @reviewPreviewFieldValue.
  ///
  /// In id, this message translates to:
  /// **'Nilai'**
  String get reviewPreviewFieldValue;

  /// No description provided for @reviewPreviewFieldUrlAudio.
  ///
  /// In id, this message translates to:
  /// **'URL audio'**
  String get reviewPreviewFieldUrlAudio;

  /// No description provided for @reviewPreviewFieldUrl.
  ///
  /// In id, this message translates to:
  /// **'URL'**
  String get reviewPreviewFieldUrl;

  /// No description provided for @reviewPreviewFieldSpeech.
  ///
  /// In id, this message translates to:
  /// **'Penutur'**
  String get reviewPreviewFieldSpeech;

  /// No description provided for @reviewPreviewFieldAlt.
  ///
  /// In id, this message translates to:
  /// **'Teks alternatif'**
  String get reviewPreviewFieldAlt;

  /// No description provided for @reviewPreviewDurationSec.
  ///
  /// In id, this message translates to:
  /// **'{sec} dtk'**
  String reviewPreviewDurationSec(int sec);

  /// No description provided for @reviewPreviewDurationMin.
  ///
  /// In id, this message translates to:
  /// **'{min} m'**
  String reviewPreviewDurationMin(int min);

  /// No description provided for @reviewPreviewDurationMinSec.
  ///
  /// In id, this message translates to:
  /// **'{min} m {rem} dtk'**
  String reviewPreviewDurationMinSec(int min, int rem);

  /// No description provided for @reviewPreviewBytesB.
  ///
  /// In id, this message translates to:
  /// **'{bytes} B'**
  String reviewPreviewBytesB(int bytes);

  /// No description provided for @reviewPreviewBytesKb.
  ///
  /// In id, this message translates to:
  /// **'{value} KB'**
  String reviewPreviewBytesKb(String value);

  /// No description provided for @reviewPreviewBytesMb.
  ///
  /// In id, this message translates to:
  /// **'{value} MB'**
  String reviewPreviewBytesMb(String value);

  /// No description provided for @reviewMeaningNumber.
  ///
  /// In id, this message translates to:
  /// **'Makna {index}'**
  String reviewMeaningNumber(int index);

  /// No description provided for @reviewMeaningSwapDefinition.
  ///
  /// In id, this message translates to:
  /// **'Tukar definisi dan terjemahan'**
  String get reviewMeaningSwapDefinition;

  /// No description provided for @reviewMeaningDelete.
  ///
  /// In id, this message translates to:
  /// **'Hapus makna {index}'**
  String reviewMeaningDelete(int index);

  /// No description provided for @reviewMeaningWordClassRequired.
  ///
  /// In id, this message translates to:
  /// **'Kelas kata wajib dipilih'**
  String get reviewMeaningWordClassRequired;

  /// No description provided for @reviewMeaningExampleSection.
  ///
  /// In id, this message translates to:
  /// **'Contoh kalimat'**
  String get reviewMeaningExampleSection;

  /// No description provided for @reviewMeaningAddExample.
  ///
  /// In id, this message translates to:
  /// **'Tambah contoh'**
  String get reviewMeaningAddExample;

  /// No description provided for @reviewMeaningExampleSambas.
  ///
  /// In id, this message translates to:
  /// **'Kalimat Sambas'**
  String get reviewMeaningExampleSambas;

  /// No description provided for @reviewMeaningExampleTranslation.
  ///
  /// In id, this message translates to:
  /// **'Terjemahan (opsional)'**
  String get reviewMeaningExampleTranslation;

  /// No description provided for @reviewMeaningDeleteExample.
  ///
  /// In id, this message translates to:
  /// **'Hapus contoh'**
  String get reviewMeaningDeleteExample;

  /// No description provided for @reviewMeaningPickWordClass.
  ///
  /// In id, this message translates to:
  /// **'Pilih kelas kata'**
  String get reviewMeaningPickWordClass;

  /// No description provided for @reviewExtrasSynonymsAntonyms.
  ///
  /// In id, this message translates to:
  /// **'Sinonim & antonim'**
  String get reviewExtrasSynonymsAntonyms;

  /// No description provided for @reviewExtrasSynonyms.
  ///
  /// In id, this message translates to:
  /// **'Sinonim'**
  String get reviewExtrasSynonyms;

  /// No description provided for @reviewExtrasAntonyms.
  ///
  /// In id, this message translates to:
  /// **'Antonim'**
  String get reviewExtrasAntonyms;

  /// No description provided for @reviewExtrasTypeCount.
  ///
  /// In id, this message translates to:
  /// **'{label} ({count})'**
  String reviewExtrasTypeCount(String label, int count);

  /// No description provided for @reviewExtrasNoSynonym.
  ///
  /// In id, this message translates to:
  /// **'Belum ada sinonim. Cari kata di bawah untuk menambah.'**
  String get reviewExtrasNoSynonym;

  /// No description provided for @reviewExtrasNoAntonym.
  ///
  /// In id, this message translates to:
  /// **'Belum ada antonim. Cari kata di bawah untuk menambah.'**
  String get reviewExtrasNoAntonym;

  /// No description provided for @reviewExtrasRemoveRelation.
  ///
  /// In id, this message translates to:
  /// **'Hapus {lemma}'**
  String reviewExtrasRemoveRelation(String lemma);

  /// No description provided for @reviewExtrasSearchWord.
  ///
  /// In id, this message translates to:
  /// **'Cari kata yang sudah ada...'**
  String get reviewExtrasSearchWord;

  /// No description provided for @reviewExtrasMinChars.
  ///
  /// In id, this message translates to:
  /// **'Ketik minimal 2 huruf.'**
  String get reviewExtrasMinChars;

  /// No description provided for @reviewExtrasWordNotFound.
  ///
  /// In id, this message translates to:
  /// **'Kata tidak ditemukan. Hanya kata yang sudah ada di kamus yang bisa dipilih.'**
  String get reviewExtrasWordNotFound;

  /// No description provided for @reviewVariantTitle.
  ///
  /// In id, this message translates to:
  /// **'Variasi penulisan'**
  String get reviewVariantTitle;

  /// No description provided for @reviewVariantHint.
  ///
  /// In id, this message translates to:
  /// **'Ejaan lain untuk \"{lemma}\".'**
  String reviewVariantHint(String lemma);

  /// No description provided for @reviewVariantRemove.
  ///
  /// In id, this message translates to:
  /// **'Hapus {form}'**
  String reviewVariantRemove(String form);

  /// No description provided for @reviewVariantAddHint.
  ///
  /// In id, this message translates to:
  /// **'Tulis variasi, mis. klintiak'**
  String get reviewVariantAddHint;

  /// No description provided for @reviewVariantAdd.
  ///
  /// In id, this message translates to:
  /// **'Tambah'**
  String get reviewVariantAdd;

  /// No description provided for @reviewVariantSameAsLemma.
  ///
  /// In id, this message translates to:
  /// **'Variasi tidak boleh sama dengan lemma'**
  String get reviewVariantSameAsLemma;

  /// No description provided for @reviewVariantDuplicate.
  ///
  /// In id, this message translates to:
  /// **'Variasi ini sudah ada'**
  String get reviewVariantDuplicate;

  /// No description provided for @reviewVariantMax.
  ///
  /// In id, this message translates to:
  /// **'Maksimal {max} variasi'**
  String reviewVariantMax(int max);

  /// No description provided for @reviewExtrasNoItems.
  ///
  /// In id, this message translates to:
  /// **'Belum ada'**
  String get reviewExtrasNoItems;

  /// No description provided for @reviewCorrectNotation.
  ///
  /// In id, this message translates to:
  /// **'Notasi'**
  String get reviewCorrectNotation;

  /// No description provided for @reviewCorrectPronunciation.
  ///
  /// In id, this message translates to:
  /// **'Pelafalan'**
  String get reviewCorrectPronunciation;

  /// No description provided for @reviewCorrectAudioUrl.
  ///
  /// In id, this message translates to:
  /// **'URL audio'**
  String get reviewCorrectAudioUrl;

  /// No description provided for @reviewCorrectSpeaker.
  ///
  /// In id, this message translates to:
  /// **'Penutur'**
  String get reviewCorrectSpeaker;

  /// No description provided for @reviewCorrectImageUrl.
  ///
  /// In id, this message translates to:
  /// **'URL gambar'**
  String get reviewCorrectImageUrl;

  /// No description provided for @reviewCorrectAltText.
  ///
  /// In id, this message translates to:
  /// **'Teks alternatif'**
  String get reviewCorrectAltText;

  /// No description provided for @reviewCorrectSambasSentence.
  ///
  /// In id, this message translates to:
  /// **'Kalimat sambas'**
  String get reviewCorrectSambasSentence;

  /// No description provided for @reviewCorrectTranslationSentence.
  ///
  /// In id, this message translates to:
  /// **'Kalimat terjemahan'**
  String get reviewCorrectTranslationSentence;

  /// No description provided for @reviewCorrectSourceType.
  ///
  /// In id, this message translates to:
  /// **'Jenis sumber'**
  String get reviewCorrectSourceType;

  /// No description provided for @reviewCorrectNotesOptional.
  ///
  /// In id, this message translates to:
  /// **'Catatan (opsional)'**
  String get reviewCorrectNotesOptional;

  /// No description provided for @reviewCorrectPublishVerify.
  ///
  /// In id, this message translates to:
  /// **'Langsung terbitkan dan verifikasi'**
  String get reviewCorrectPublishVerify;

  /// No description provided for @reviewCorrectProcessing.
  ///
  /// In id, this message translates to:
  /// **'Memproses...'**
  String get reviewCorrectProcessing;

  /// No description provided for @reviewCorrectSavePublish.
  ///
  /// In id, this message translates to:
  /// **'Simpan dan terbitkan'**
  String get reviewCorrectSavePublish;

  /// No description provided for @reviewCorrectSavePending.
  ///
  /// In id, this message translates to:
  /// **'Simpan, tetap menunggu'**
  String get reviewCorrectSavePending;

  /// No description provided for @reviewCorrectCancel.
  ///
  /// In id, this message translates to:
  /// **'Batal koreksi'**
  String get reviewCorrectCancel;

  /// No description provided for @reviewCorrectPolitenessConflict.
  ///
  /// In id, this message translates to:
  /// **'Halus dan Kasar tidak bisa dipilih bersamaan'**
  String get reviewCorrectPolitenessConflict;

  /// No description provided for @reviewCorrectRegister.
  ///
  /// In id, this message translates to:
  /// **'Register'**
  String get reviewCorrectRegister;

  /// No description provided for @reviewCorrectRegisterHint.
  ///
  /// In id, this message translates to:
  /// **'Gaya atau pantangan berbahasa. Halus dan Kasar tidak bisa bersamaan.'**
  String get reviewCorrectRegisterHint;

  /// No description provided for @reviewCorrectWarning.
  ///
  /// In id, this message translates to:
  /// **'Peringatan'**
  String get reviewCorrectWarning;

  /// No description provided for @reviewCorrectWarningHint.
  ///
  /// In id, this message translates to:
  /// **'Sensitivitas isi makna.'**
  String get reviewCorrectWarningHint;

  /// No description provided for @reviewCorrectAddMeaning.
  ///
  /// In id, this message translates to:
  /// **'Tambah makna'**
  String get reviewCorrectAddMeaning;

  /// No description provided for @reviewCorrectAddPronunciation.
  ///
  /// In id, this message translates to:
  /// **'Rekam pelafalan'**
  String get reviewCorrectAddPronunciation;

  /// No description provided for @reviewCorrectPronunciationAutoSave.
  ///
  /// In id, this message translates to:
  /// **'Langsung tersimpan, tidak menunggu tombol Simpan'**
  String get reviewCorrectPronunciationAutoSave;

  /// No description provided for @reviewCorrectPronunciationRecorded.
  ///
  /// In id, this message translates to:
  /// **'{count} rekaman baru terkirim'**
  String reviewCorrectPronunciationRecorded(int count);

  /// No description provided for @reviewCorrectSynonymCount.
  ///
  /// In id, this message translates to:
  /// **'{count} sinonim'**
  String reviewCorrectSynonymCount(int count);

  /// No description provided for @reviewCorrectAntonymCount.
  ///
  /// In id, this message translates to:
  /// **'{count} antonim'**
  String reviewCorrectAntonymCount(int count);

  /// No description provided for @reviewCorrectLanguageUnknown.
  ///
  /// In id, this message translates to:
  /// **'Bahasa kata tidak diketahui'**
  String get reviewCorrectLanguageUnknown;

  /// No description provided for @reviewCorrectWordClassLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat kelas kata'**
  String get reviewCorrectWordClassLoadFailed;

  /// No description provided for @reviewCorrectMeaningPayloadMissing.
  ///
  /// In id, this message translates to:
  /// **'Payload makna tidak memuat definisi atau terjemahan.'**
  String get reviewCorrectMeaningPayloadMissing;

  /// No description provided for @reviewCorrectKbbiHint.
  ///
  /// In id, this message translates to:
  /// **'Tekan icon buku untuk mencari definisi di KBBI'**
  String get reviewCorrectKbbiHint;

  /// No description provided for @reviewCorrectCarriedTranslations.
  ///
  /// In id, this message translates to:
  /// **'Terjemahan lain milik makna ini ({count}) ikut tersimpan tanpa diubah.'**
  String reviewCorrectCarriedTranslations(int count);

  /// No description provided for @reviewCorrectDefinitionFromKbbi.
  ///
  /// In id, this message translates to:
  /// **'Definisi diisi dari KBBI'**
  String get reviewCorrectDefinitionFromKbbi;

  /// No description provided for @reviewCorrectWordType.
  ///
  /// In id, this message translates to:
  /// **'Jenis entri'**
  String get reviewCorrectWordType;

  /// No description provided for @reviewWordTypeGeneral.
  ///
  /// In id, this message translates to:
  /// **'Umum'**
  String get reviewWordTypeGeneral;

  /// No description provided for @reviewWordTypeWord.
  ///
  /// In id, this message translates to:
  /// **'Kata'**
  String get reviewWordTypeWord;

  /// No description provided for @reviewWordTypeIdiom.
  ///
  /// In id, this message translates to:
  /// **'Idiom'**
  String get reviewWordTypeIdiom;

  /// No description provided for @reviewWordTypeProverb.
  ///
  /// In id, this message translates to:
  /// **'Peribahasa'**
  String get reviewWordTypeProverb;

  /// No description provided for @reviewWordTypeExpression.
  ///
  /// In id, this message translates to:
  /// **'Ungkapan'**
  String get reviewWordTypeExpression;

  /// No description provided for @reviewInlineTypeLocked.
  ///
  /// In id, this message translates to:
  /// **'Jenis tidak bisa diubah'**
  String get reviewInlineTypeLocked;

  /// No description provided for @reviewInlineTypeLockedHint.
  ///
  /// In id, this message translates to:
  /// **'has_component hanya untuk entri idiom/peribahasa/ungkapan'**
  String get reviewInlineTypeLockedHint;

  /// No description provided for @reviewPendingNotFound.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada usulan yang menunggu untuk kata ini.'**
  String get reviewPendingNotFound;

  /// No description provided for @reviewRepoQueueLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat antrean review'**
  String get reviewRepoQueueLoadFailed;

  /// No description provided for @reviewRepoSuggestionDetailLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat detail usulan'**
  String get reviewRepoSuggestionDetailLoadFailed;

  /// No description provided for @reviewRepoReopenFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal membuka ulang keputusan'**
  String get reviewRepoReopenFailed;

  /// No description provided for @reviewRepoSkipFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal melewati usulan'**
  String get reviewRepoSkipFailed;

  /// No description provided for @reviewRepoRestoreFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengembalikan usulan'**
  String get reviewRepoRestoreFailed;

  /// No description provided for @reviewRepoUnverifyFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mencabut verifikasi kata'**
  String get reviewRepoUnverifyFailed;

  /// Fallback error saat POST verify makna dari detail lemma gagal
  ///
  /// In id, this message translates to:
  /// **'Gagal memverifikasi makna'**
  String get reviewRepoVerifyMeaningFailed;

  /// No description provided for @reviewRepoDecisionSaveFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyimpan keputusan'**
  String get reviewRepoDecisionSaveFailed;

  /// No description provided for @reviewRepoSearchMissLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat pencarian kosong'**
  String get reviewRepoSearchMissLoadFailed;

  /// No description provided for @reviewRepoSearchMissPublishFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengubah tayang'**
  String get reviewRepoSearchMissPublishFailed;

  /// No description provided for @reviewRepoSearchMissCorrectFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengoreksi term'**
  String get reviewRepoSearchMissCorrectFailed;

  /// No description provided for @reviewRepoSearchMissDismissFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyingkirkan'**
  String get reviewRepoSearchMissDismissFailed;

  /// No description provided for @reviewRepoSearchMissSkipFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal melewati'**
  String get reviewRepoSearchMissSkipFailed;

  /// No description provided for @reviewRepoSuggestionsLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat antrean usulan edit'**
  String get reviewRepoSuggestionsLoadFailed;

  /// No description provided for @reviewRepoSuggestionLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat detail usulan edit'**
  String get reviewRepoSuggestionLoadFailed;

  /// No description provided for @reviewRepoSuggestionApproveFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyetujui usulan'**
  String get reviewRepoSuggestionApproveFailed;

  /// No description provided for @reviewRepoSuggestionRejectFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menolak usulan'**
  String get reviewRepoSuggestionRejectFailed;

  /// No description provided for @reviewSuggestionCorrectButton.
  ///
  /// In id, this message translates to:
  /// **'Koreksi'**
  String get reviewSuggestionCorrectButton;

  /// No description provided for @reviewSuggestionCorrectCta.
  ///
  /// In id, this message translates to:
  /// **'Simpan koreksi'**
  String get reviewSuggestionCorrectCta;

  /// No description provided for @reviewSuggestionCorrectedToast.
  ///
  /// In id, this message translates to:
  /// **'Koreksi disimpan dan diterapkan'**
  String get reviewSuggestionCorrectedToast;

  /// No description provided for @reviewRepoSuggestionCorrectFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyimpan koreksi usulan'**
  String get reviewRepoSuggestionCorrectFailed;

  /// Fallback error list usulan eksplorasi admin
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat usulan eksplorasi'**
  String get reviewExploreLoadFailed;

  /// No description provided for @reviewExploreApproveFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyetujui usulan eksplorasi'**
  String get reviewExploreApproveFailed;

  /// No description provided for @reviewExploreRejectFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menolak usulan eksplorasi'**
  String get reviewExploreRejectFailed;

  /// No description provided for @reviewExploreRevisionFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal meminta revisi usulan'**
  String get reviewExploreRevisionFailed;

  /// No description provided for @reviewExploreRevisionUnsupported.
  ///
  /// In id, this message translates to:
  /// **'Usulan ini tidak mendukung minta revisi'**
  String get reviewExploreRevisionUnsupported;

  /// No description provided for @reviewExploreUsahaListTitle.
  ///
  /// In id, this message translates to:
  /// **'Usulan usaha'**
  String get reviewExploreUsahaListTitle;

  /// No description provided for @reviewExplorePlaceListTitle.
  ///
  /// In id, this message translates to:
  /// **'Usulan wisata'**
  String get reviewExplorePlaceListTitle;

  /// No description provided for @reviewExploreCulinaryListTitle.
  ///
  /// In id, this message translates to:
  /// **'Usulan kuliner'**
  String get reviewExploreCulinaryListTitle;

  /// No description provided for @reviewExploreEventListTitle.
  ///
  /// In id, this message translates to:
  /// **'Usulan acara'**
  String get reviewExploreEventListTitle;

  /// Hint field cari di antrean/riwayat usulan acara
  ///
  /// In id, this message translates to:
  /// **'Cari nama atau lokasi'**
  String get reviewExploreEventSearchHint;

  /// Tab antrean usulan acara pending
  ///
  /// In id, this message translates to:
  /// **'Periksa'**
  String get reviewExploreEventTabPeriksa;

  /// Tab usulan acara sudah diputus
  ///
  /// In id, this message translates to:
  /// **'Riwayat'**
  String get reviewExploreEventTabRiwayat;

  /// No description provided for @reviewExploreLayananListTitle.
  ///
  /// In id, this message translates to:
  /// **'Usulan layanan publik'**
  String get reviewExploreLayananListTitle;

  /// Empty state antrean usulan eksplorasi
  ///
  /// In id, this message translates to:
  /// **'Tidak ada usulan menunggu'**
  String get reviewExploreEmpty;

  /// No description provided for @reviewExploreDetailTitle.
  ///
  /// In id, this message translates to:
  /// **'Detail usulan'**
  String get reviewExploreDetailTitle;

  /// No description provided for @reviewExploreApprovedToast.
  ///
  /// In id, this message translates to:
  /// **'Usulan disetujui'**
  String get reviewExploreApprovedToast;

  /// No description provided for @reviewExploreRejectedToast.
  ///
  /// In id, this message translates to:
  /// **'Usulan ditolak'**
  String get reviewExploreRejectedToast;

  /// No description provided for @reviewExploreRevisionToast.
  ///
  /// In id, this message translates to:
  /// **'Revisi diminta'**
  String get reviewExploreRevisionToast;

  /// Tombol minta revisi di detail usulan eksplorasi
  ///
  /// In id, this message translates to:
  /// **'Minta revisi'**
  String get reviewExploreRequestRevision;

  /// No description provided for @reviewExploreRevisionSheetTitle.
  ///
  /// In id, this message translates to:
  /// **'Minta revisi'**
  String get reviewExploreRevisionSheetTitle;

  /// No description provided for @reviewExploreRevisionSheetBody.
  ///
  /// In id, this message translates to:
  /// **'Tulis catatan untuk pengusul supaya bisa diperbaiki.'**
  String get reviewExploreRevisionSheetBody;

  /// No description provided for @reviewExploreRevisionNoteLabel.
  ///
  /// In id, this message translates to:
  /// **'Catatan revisi'**
  String get reviewExploreRevisionNoteLabel;

  /// No description provided for @reviewExploreRevisionNoteHint.
  ///
  /// In id, this message translates to:
  /// **'Minimal 3 karakter'**
  String get reviewExploreRevisionNoteHint;

  /// No description provided for @reviewExploreRevisionSubmit.
  ///
  /// In id, this message translates to:
  /// **'Kirim permintaan'**
  String get reviewExploreRevisionSubmit;

  /// No description provided for @reviewExploreRejectSheetTitle.
  ///
  /// In id, this message translates to:
  /// **'Tolak usulan'**
  String get reviewExploreRejectSheetTitle;

  /// No description provided for @reviewExploreRejectSheetBody.
  ///
  /// In id, this message translates to:
  /// **'Pilih alasan penolakan untuk pengusul.'**
  String get reviewExploreRejectSheetBody;

  /// No description provided for @reviewExploreRejectOtherNoteLabel.
  ///
  /// In id, this message translates to:
  /// **'Alasan lain'**
  String get reviewExploreRejectOtherNoteLabel;

  /// No description provided for @reviewExploreRejectOtherNoteHint.
  ///
  /// In id, this message translates to:
  /// **'Jelaskan singkat'**
  String get reviewExploreRejectOtherNoteHint;

  /// No description provided for @reviewExploreRejectOther.
  ///
  /// In id, this message translates to:
  /// **'Alasan lain'**
  String get reviewExploreRejectOther;

  /// No description provided for @reviewExploreRejectUsahaDuplicate.
  ///
  /// In id, this message translates to:
  /// **'Usaha serupa sudah terdaftar'**
  String get reviewExploreRejectUsahaDuplicate;

  /// No description provided for @reviewExploreRejectUsahaIncomplete.
  ///
  /// In id, this message translates to:
  /// **'Informasi belum lengkap'**
  String get reviewExploreRejectUsahaIncomplete;

  /// No description provided for @reviewExploreRejectUsahaInvalid.
  ///
  /// In id, this message translates to:
  /// **'Data tidak valid'**
  String get reviewExploreRejectUsahaInvalid;

  /// No description provided for @reviewExploreRejectUsahaNotOwner.
  ///
  /// In id, this message translates to:
  /// **'Bukan pengelola sah'**
  String get reviewExploreRejectUsahaNotOwner;

  /// No description provided for @reviewExploreRejectUsahaStale.
  ///
  /// In id, this message translates to:
  /// **'Data sudah berubah, perlu ajukan ulang'**
  String get reviewExploreRejectUsahaStale;

  /// No description provided for @reviewExploreRejectUsahaViolation.
  ///
  /// In id, this message translates to:
  /// **'Melanggar ketentuan'**
  String get reviewExploreRejectUsahaViolation;

  /// No description provided for @reviewExploreRejectPlaceNotSuitable.
  ///
  /// In id, this message translates to:
  /// **'Tidak layak sebagai tempat wisata'**
  String get reviewExploreRejectPlaceNotSuitable;

  /// No description provided for @reviewExploreRejectPlaceDuplicate.
  ///
  /// In id, this message translates to:
  /// **'Sama dengan tempat yang sudah terdaftar'**
  String get reviewExploreRejectPlaceDuplicate;

  /// No description provided for @reviewExploreRejectPlaceInaccurate.
  ///
  /// In id, this message translates to:
  /// **'Data atau lokasi tidak akurat'**
  String get reviewExploreRejectPlaceInaccurate;

  /// No description provided for @reviewExploreRejectEventNotSuitable.
  ///
  /// In id, this message translates to:
  /// **'Tidak layak sebagai acara'**
  String get reviewExploreRejectEventNotSuitable;

  /// No description provided for @reviewExploreRejectEventDuplicate.
  ///
  /// In id, this message translates to:
  /// **'Sama dengan acara yang sudah terdaftar'**
  String get reviewExploreRejectEventDuplicate;

  /// No description provided for @reviewExploreRejectEventInaccurate.
  ///
  /// In id, this message translates to:
  /// **'Data atau jadwal tidak akurat'**
  String get reviewExploreRejectEventInaccurate;

  /// No description provided for @reviewExploreRejectEventPast.
  ///
  /// In id, this message translates to:
  /// **'Acara sudah lewat'**
  String get reviewExploreRejectEventPast;

  /// No description provided for @reviewExploreRejectCulinaryDuplicate.
  ///
  /// In id, this message translates to:
  /// **'Kuliner atau tempat serupa sudah terdaftar'**
  String get reviewExploreRejectCulinaryDuplicate;

  /// No description provided for @reviewExploreRejectCulinaryIncomplete.
  ///
  /// In id, this message translates to:
  /// **'Informasi belum lengkap'**
  String get reviewExploreRejectCulinaryIncomplete;

  /// No description provided for @reviewExploreRejectCulinaryInvalid.
  ///
  /// In id, this message translates to:
  /// **'Data tidak valid'**
  String get reviewExploreRejectCulinaryInvalid;

  /// No description provided for @reviewExploreRejectCulinaryUnverifiable.
  ///
  /// In id, this message translates to:
  /// **'Belum bisa diverifikasi'**
  String get reviewExploreRejectCulinaryUnverifiable;

  /// No description provided for @reviewExploreRejectCulinaryAttribution.
  ///
  /// In id, this message translates to:
  /// **'Atribusi gambar belum lengkap'**
  String get reviewExploreRejectCulinaryAttribution;

  /// No description provided for @reviewExploreRejectCulinaryStale.
  ///
  /// In id, this message translates to:
  /// **'Data sudah berubah, perlu ajukan ulang'**
  String get reviewExploreRejectCulinaryStale;

  /// No description provided for @reviewExploreRejectCulinaryViolation.
  ///
  /// In id, this message translates to:
  /// **'Melanggar ketentuan'**
  String get reviewExploreRejectCulinaryViolation;

  /// No description provided for @reviewExploreRejectLayananInvalidPhone.
  ///
  /// In id, this message translates to:
  /// **'Nomor telepon tidak valid'**
  String get reviewExploreRejectLayananInvalidPhone;

  /// No description provided for @reviewExploreRejectLayananWrongRegion.
  ///
  /// In id, this message translates to:
  /// **'Wilayah tidak sesuai'**
  String get reviewExploreRejectLayananWrongRegion;

  /// No description provided for @reviewExploreRejectLayananDuplicate.
  ///
  /// In id, this message translates to:
  /// **'Layanan serupa sudah terdaftar'**
  String get reviewExploreRejectLayananDuplicate;

  /// No description provided for @reviewExploreKindGeneric.
  ///
  /// In id, this message translates to:
  /// **'Usulan'**
  String get reviewExploreKindGeneric;

  /// No description provided for @reviewExploreUsahaKindNew.
  ///
  /// In id, this message translates to:
  /// **'Usulan usaha baru'**
  String get reviewExploreUsahaKindNew;

  /// No description provided for @reviewExploreUsahaKindProfile.
  ///
  /// In id, this message translates to:
  /// **'Perubahan profil'**
  String get reviewExploreUsahaKindProfile;

  /// No description provided for @reviewExploreUsahaKindItemAdd.
  ///
  /// In id, this message translates to:
  /// **'Tambah item katalog'**
  String get reviewExploreUsahaKindItemAdd;

  /// No description provided for @reviewExploreUsahaKindItemEdit.
  ///
  /// In id, this message translates to:
  /// **'Ubah item katalog'**
  String get reviewExploreUsahaKindItemEdit;

  /// No description provided for @reviewExploreUsahaKindItemDelete.
  ///
  /// In id, this message translates to:
  /// **'Hapus item katalog'**
  String get reviewExploreUsahaKindItemDelete;

  /// No description provided for @reviewExploreUsahaKindOperational.
  ///
  /// In id, this message translates to:
  /// **'Status operasional'**
  String get reviewExploreUsahaKindOperational;

  /// No description provided for @reviewExploreUsahaKindArchive.
  ///
  /// In id, this message translates to:
  /// **'Minta arsip'**
  String get reviewExploreUsahaKindArchive;

  /// No description provided for @reviewExploreUsahaKindRestore.
  ///
  /// In id, this message translates to:
  /// **'Minta tayang lagi'**
  String get reviewExploreUsahaKindRestore;

  /// No description provided for @reviewExploreCulinaryKindNewCuisine.
  ///
  /// In id, this message translates to:
  /// **'Usulan kuliner baru'**
  String get reviewExploreCulinaryKindNewCuisine;

  /// No description provided for @reviewExploreCulinaryKindNewPlace.
  ///
  /// In id, this message translates to:
  /// **'Usulan usaha baru'**
  String get reviewExploreCulinaryKindNewPlace;

  /// No description provided for @reviewExploreCulinaryKindLink.
  ///
  /// In id, this message translates to:
  /// **'Hubungan kuliner-tempat'**
  String get reviewExploreCulinaryKindLink;

  /// No description provided for @reviewExploreCulinaryKindCuisineEdit.
  ///
  /// In id, this message translates to:
  /// **'Perbaikan data kuliner'**
  String get reviewExploreCulinaryKindCuisineEdit;

  /// No description provided for @reviewExploreCulinaryKindPlaceEdit.
  ///
  /// In id, this message translates to:
  /// **'Perbaikan data usaha'**
  String get reviewExploreCulinaryKindPlaceEdit;

  /// No description provided for @reviewExploreCulinaryKindLinkEdit.
  ///
  /// In id, this message translates to:
  /// **'Ubah ketersediaan relasi'**
  String get reviewExploreCulinaryKindLinkEdit;

  /// No description provided for @reviewExploreCulinaryKindPlaceOperational.
  ///
  /// In id, this message translates to:
  /// **'Status operasional usaha'**
  String get reviewExploreCulinaryKindPlaceOperational;

  /// No description provided for @reviewExploreCulinaryKindArchive.
  ///
  /// In id, this message translates to:
  /// **'Minta arsip'**
  String get reviewExploreCulinaryKindArchive;

  /// No description provided for @reviewExploreCulinaryKindRestore.
  ///
  /// In id, this message translates to:
  /// **'Minta tayang lagi'**
  String get reviewExploreCulinaryKindRestore;

  /// No description provided for @reviewExplorePlaceKindNew.
  ///
  /// In id, this message translates to:
  /// **'Usulan wisata baru'**
  String get reviewExplorePlaceKindNew;

  /// No description provided for @reviewExploreEventKindNew.
  ///
  /// In id, this message translates to:
  /// **'Usulan acara baru'**
  String get reviewExploreEventKindNew;

  /// No description provided for @reviewExploreLayananKindNew.
  ///
  /// In id, this message translates to:
  /// **'Usulan layanan baru'**
  String get reviewExploreLayananKindNew;

  /// No description provided for @reviewExploreLayananKindEdit.
  ///
  /// In id, this message translates to:
  /// **'Perbaikan data layanan'**
  String get reviewExploreLayananKindEdit;

  /// Subtitle tile list usulan eksplorasi
  ///
  /// In id, this message translates to:
  /// **'{kind} · {date}'**
  String reviewExploreMetaKindDate(String kind, String date);

  /// No description provided for @reviewExploreWantsClaim.
  ///
  /// In id, this message translates to:
  /// **'Pengusul ingin klaim kepemilikan'**
  String get reviewExploreWantsClaim;

  /// No description provided for @reviewExploreFieldsLabel.
  ///
  /// In id, this message translates to:
  /// **'Field diubah'**
  String get reviewExploreFieldsLabel;

  /// No description provided for @reviewExplorePayloadSection.
  ///
  /// In id, this message translates to:
  /// **'Isi usulan'**
  String get reviewExplorePayloadSection;

  /// No description provided for @reviewExploreImagesSection.
  ///
  /// In id, this message translates to:
  /// **'Gambar'**
  String get reviewExploreImagesSection;

  /// No description provided for @reviewExploreProcessing.
  ///
  /// In id, this message translates to:
  /// **'Memproses…'**
  String get reviewExploreProcessing;

  /// No description provided for @reviewCorrectKindLabel.
  ///
  /// In id, this message translates to:
  /// **'Ubah jenis atau kelas kata'**
  String get reviewCorrectKindLabel;

  /// No description provided for @reviewSearchMissHitsText.
  ///
  /// In id, this message translates to:
  /// **'{value} dicari'**
  String reviewSearchMissHitsText(String value);

  /// No description provided for @reviewSearchMissVisibleSuffix.
  ///
  /// In id, this message translates to:
  /// **'tayang'**
  String get reviewSearchMissVisibleSuffix;

  /// No description provided for @reviewSearchMissDirectionHitsFull.
  ///
  /// In id, this message translates to:
  /// **'{direction} · {count}× dicari · {status}'**
  String reviewSearchMissDirectionHitsFull(
    String direction,
    int count,
    String status,
  );

  /// No description provided for @dictUsageKasar.
  ///
  /// In id, this message translates to:
  /// **'Kasar'**
  String get dictUsageKasar;

  /// No description provided for @dictUsageTabu.
  ///
  /// In id, this message translates to:
  /// **'Tabu'**
  String get dictUsageTabu;

  /// No description provided for @dictUsageInformal.
  ///
  /// In id, this message translates to:
  /// **'Informal'**
  String get dictUsageInformal;

  /// No description provided for @dictUsageHalus.
  ///
  /// In id, this message translates to:
  /// **'Halus'**
  String get dictUsageHalus;

  /// No description provided for @dictUsageSeksual.
  ///
  /// In id, this message translates to:
  /// **'Seksual'**
  String get dictUsageSeksual;

  /// No description provided for @dictUsageDiskriminatif.
  ///
  /// In id, this message translates to:
  /// **'Diskriminatif'**
  String get dictUsageDiskriminatif;

  /// No description provided for @dictWordTypeWord.
  ///
  /// In id, this message translates to:
  /// **'Kata'**
  String get dictWordTypeWord;

  /// No description provided for @dictWordTypeIdiom.
  ///
  /// In id, this message translates to:
  /// **'Idiom'**
  String get dictWordTypeIdiom;

  /// No description provided for @dictWordTypeProverb.
  ///
  /// In id, this message translates to:
  /// **'Peribahasa'**
  String get dictWordTypeProverb;

  /// No description provided for @dictWordTypeExpression.
  ///
  /// In id, this message translates to:
  /// **'Ungkapan'**
  String get dictWordTypeExpression;

  /// No description provided for @dictRelationSynonym.
  ///
  /// In id, this message translates to:
  /// **'Sinonim'**
  String get dictRelationSynonym;

  /// No description provided for @dictRelationAntonym.
  ///
  /// In id, this message translates to:
  /// **'Antonim'**
  String get dictRelationAntonym;

  /// No description provided for @dictRelationComponent.
  ///
  /// In id, this message translates to:
  /// **'Komponen'**
  String get dictRelationComponent;

  /// No description provided for @dictRelationSeeAlso.
  ///
  /// In id, this message translates to:
  /// **'Lihat juga'**
  String get dictRelationSeeAlso;

  /// No description provided for @dictRelationDerivedFrom.
  ///
  /// In id, this message translates to:
  /// **'Diturunkan dari'**
  String get dictRelationDerivedFrom;

  /// No description provided for @dictRelationVariantOf.
  ///
  /// In id, this message translates to:
  /// **'Variasi dari'**
  String get dictRelationVariantOf;

  /// No description provided for @dictRelationNonstandardOf.
  ///
  /// In id, this message translates to:
  /// **'Bentuk tidak baku dari'**
  String get dictRelationNonstandardOf;

  /// Label appears_in untuk relation_type derived_from (kata yang diturunkan dari lemma ini)
  ///
  /// In id, this message translates to:
  /// **'Kata turunan'**
  String get dictAppearsDerivedFrom;

  /// Label appears_in untuk relation_type variant_of
  ///
  /// In id, this message translates to:
  /// **'Variasi bentuk'**
  String get dictAppearsVariantOf;

  /// Label appears_in untuk relation_type nonstandard_of
  ///
  /// In id, this message translates to:
  /// **'Bentuk tidak baku'**
  String get dictAppearsNonstandardOf;

  /// Label appears_in untuk relation_type has_component (frasa/idiom yang memakai lemma ini)
  ///
  /// In id, this message translates to:
  /// **'Muncul dalam'**
  String get dictAppearsHasComponent;

  /// No description provided for @dictVariantAlternative.
  ///
  /// In id, this message translates to:
  /// **'Variasi penulisan'**
  String get dictVariantAlternative;

  /// No description provided for @dictVariantInflection.
  ///
  /// In id, this message translates to:
  /// **'Fleksi'**
  String get dictVariantInflection;

  /// No description provided for @dictVariantDerivation.
  ///
  /// In id, this message translates to:
  /// **'Derivasi'**
  String get dictVariantDerivation;

  /// No description provided for @dictVariantReduplication.
  ///
  /// In id, this message translates to:
  /// **'Reduplikasi'**
  String get dictVariantReduplication;

  /// No description provided for @dictAttributionCreatedBy.
  ///
  /// In id, this message translates to:
  /// **'Diusulkan oleh {name}'**
  String dictAttributionCreatedBy(String name);

  /// No description provided for @dictAttributionVerifiedBy.
  ///
  /// In id, this message translates to:
  /// **'Diverifikasi oleh {name}'**
  String dictAttributionVerifiedBy(String name);

  /// No description provided for @dictAttributionCreatedAndVerifiedBy.
  ///
  /// In id, this message translates to:
  /// **'Diusulkan dan diverifikasi oleh {name}'**
  String dictAttributionCreatedAndVerifiedBy(String name);

  /// No description provided for @dictSpeakerAnonymous.
  ///
  /// In id, this message translates to:
  /// **'Anonim'**
  String get dictSpeakerAnonymous;

  /// No description provided for @dictCopiedWord.
  ///
  /// In id, this message translates to:
  /// **'Teks kata disalin'**
  String get dictCopiedWord;

  /// No description provided for @dictCopiedMeaning.
  ///
  /// In id, this message translates to:
  /// **'Makna disalin'**
  String get dictCopiedMeaning;

  /// No description provided for @dictSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari kata Sambas...'**
  String get dictSearchHint;

  /// Label chip cari di beranda (bukan hint field list)
  ///
  /// In id, this message translates to:
  /// **'Cari\nKata'**
  String get dictSearchChip;

  /// No description provided for @dictAZ.
  ///
  /// In id, this message translates to:
  /// **'Indeks\nA-Z'**
  String get dictAZ;

  /// Label chip usul kata di beranda (pendek)
  ///
  /// In id, this message translates to:
  /// **'Tambah\nKata'**
  String get dictProposeChip;

  /// Label chip ruang diskusi di beranda (pendek)
  ///
  /// In id, this message translates to:
  /// **'Ruang\nDiskusi'**
  String get dictDiscussionChip;

  /// Semantics chip Diskusi di beranda saat ada chat baru (titik)
  ///
  /// In id, this message translates to:
  /// **'Diskusi, ada chat baru'**
  String get dictDiscussionUnreadSemantics;

  /// Semantics chip Diskusi di beranda saat ada reply atau mention ke akun sendiri
  ///
  /// In id, this message translates to:
  /// **'Diskusi, {count} pesan untukmu'**
  String dictDiscussionMentionSemantics(int count);

  /// No description provided for @dictProposeWord.
  ///
  /// In id, this message translates to:
  /// **'Usul kata baru'**
  String get dictProposeWord;

  /// No description provided for @dictDiscussion.
  ///
  /// In id, this message translates to:
  /// **'Ruang Diskusi'**
  String get dictDiscussion;

  /// No description provided for @dictDiscussionSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Tanya arti atau bahas kata Sambas bareng warga'**
  String get dictDiscussionSubtitle;

  /// No description provided for @dictRecentActivity.
  ///
  /// In id, this message translates to:
  /// **'Aktivitas terbaru'**
  String get dictRecentActivity;

  /// No description provided for @dictNoActivity.
  ///
  /// In id, this message translates to:
  /// **'Belum ada aktivitas.'**
  String get dictNoActivity;

  /// No description provided for @dictActivitySkeletonLine.
  ///
  /// In id, this message translates to:
  /// **'aktivitas singkat satu baris'**
  String get dictActivitySkeletonLine;

  /// No description provided for @dictCitizenFallback.
  ///
  /// In id, this message translates to:
  /// **'Warga Sambas'**
  String get dictCitizenFallback;

  /// No description provided for @dictLetterTitle.
  ///
  /// In id, this message translates to:
  /// **'Huruf {letter}'**
  String dictLetterTitle(String letter);

  /// No description provided for @dictLetterSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Kata yang dimulai dengan huruf {letter}.'**
  String dictLetterSubtitle(String letter);

  /// No description provided for @dictLetterEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada kata untuk huruf {letter}.'**
  String dictLetterEmpty(String letter);

  /// No description provided for @dictSeeAllWords.
  ///
  /// In id, this message translates to:
  /// **'Lihat semua kata'**
  String get dictSeeAllWords;

  /// No description provided for @dictSkeletonWord.
  ///
  /// In id, this message translates to:
  /// **'kata Sambas contoh'**
  String get dictSkeletonWord;

  /// No description provided for @dictLoading.
  ///
  /// In id, this message translates to:
  /// **'Memuat...'**
  String get dictLoading;

  /// No description provided for @dictMicPermissionTooltip.
  ///
  /// In id, this message translates to:
  /// **'Izin mikrofon diperlukan untuk merekam pelafalan'**
  String get dictMicPermissionTooltip;

  /// No description provided for @dictMicPermissionTitle.
  ///
  /// In id, this message translates to:
  /// **'Izin mikrofon'**
  String get dictMicPermissionTitle;

  /// No description provided for @dictMicHeroTitle.
  ///
  /// In id, this message translates to:
  /// **'Rekam pelafalan butuh akses mikrofon'**
  String get dictMicHeroTitle;

  /// No description provided for @dictMicHeroBody.
  ///
  /// In id, this message translates to:
  /// **'Sebelum merekam, SambasKu meminta izin mikrofon. Ini hanya dipakai untuk fitur pelafalan - bukan untuk menyadap atau merekam di latar belakang.'**
  String get dictMicHeroBody;

  /// No description provided for @dictMicFactsTitle.
  ///
  /// In id, this message translates to:
  /// **'Yang perlu kamu tahu'**
  String get dictMicFactsTitle;

  /// No description provided for @dictMicFactRequiredTitle.
  ///
  /// In id, this message translates to:
  /// **'Izin mikrofon wajib'**
  String get dictMicFactRequiredTitle;

  /// No description provided for @dictMicFactRequiredBody.
  ///
  /// In id, this message translates to:
  /// **'Tanpa izin, tombol rekam tidak bisa mulai. Kamu bisa mencabut izin kapan saja di Pengaturan perangkat.'**
  String get dictMicFactRequiredBody;

  /// No description provided for @dictMicFactDurationTitle.
  ///
  /// In id, this message translates to:
  /// **'Maksimal 60 detik'**
  String get dictMicFactDurationTitle;

  /// No description provided for @dictMicFactDurationBody.
  ///
  /// In id, this message translates to:
  /// **'Cukup untuk lemma atau contoh kalimat. Format suara AAC/m4a - tanpa video.'**
  String get dictMicFactDurationBody;

  /// No description provided for @dictMicFactReviewTitle.
  ///
  /// In id, this message translates to:
  /// **'Ditinjau sebelum tayang'**
  String get dictMicFactReviewTitle;

  /// No description provided for @dictMicFactReviewBody.
  ///
  /// In id, this message translates to:
  /// **'Rekaman dikirim ke server SambasKu dan masuk antrean review. Nama penutur opsional - boleh kirim tanpa nama.'**
  String get dictMicFactReviewBody;

  /// No description provided for @dictMicFactOnlyRecordTitle.
  ///
  /// In id, this message translates to:
  /// **'Hanya saat kamu merekam'**
  String get dictMicFactOnlyRecordTitle;

  /// No description provided for @dictMicFactOnlyRecordBody.
  ///
  /// In id, this message translates to:
  /// **'Mikrofon aktif hanya selama sesi rekam di layar ini. Tidak merekam diam-diam.'**
  String get dictMicFactOnlyRecordBody;

  /// No description provided for @dictMicRequesting.
  ///
  /// In id, this message translates to:
  /// **'Meminta izin...'**
  String get dictMicRequesting;

  /// No description provided for @dictMicGrant.
  ///
  /// In id, this message translates to:
  /// **'Lanjutkan & izinkan mikrofon'**
  String get dictMicGrant;

  /// No description provided for @dictMicLater.
  ///
  /// In id, this message translates to:
  /// **'Nanti saja'**
  String get dictMicLater;

  /// No description provided for @dictCompleteTitle.
  ///
  /// In id, this message translates to:
  /// **'Lengkapi kata'**
  String get dictCompleteTitle;

  /// No description provided for @dictCompleteSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih kata untuk ditambah maknanya, sinonim atau antonimnya, variasi penulisannya, contoh kalimatnya, tulis pelafalannya, atau rekam pelafalannya.'**
  String get dictCompleteSubtitle;

  /// No description provided for @dictCompleteHint.
  ///
  /// In id, this message translates to:
  /// **'Cari kata Sambas...'**
  String get dictCompleteHint;

  /// No description provided for @dictCompleteMinChars.
  ///
  /// In id, this message translates to:
  /// **'Ketik minimal 2 huruf untuk mencari kata.'**
  String get dictCompleteMinChars;

  /// No description provided for @dictCompleteNoMatch.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada kata yang cocok dengan \"{query}\".'**
  String dictCompleteNoMatch(String query);

  /// No description provided for @dictDetailTitle.
  ///
  /// In id, this message translates to:
  /// **'Detail kata'**
  String get dictDetailTitle;

  /// No description provided for @dictChangeHistory.
  ///
  /// In id, this message translates to:
  /// **'Riwayat perubahan'**
  String get dictChangeHistory;

  /// No description provided for @dictWordNotFound.
  ///
  /// In id, this message translates to:
  /// **'Kata tidak ditemukan'**
  String get dictWordNotFound;

  /// No description provided for @dictPendingCheck.
  ///
  /// In id, this message translates to:
  /// **'Menunggu pengecekan'**
  String get dictPendingCheck;

  /// No description provided for @dictUnverifiedWarning.
  ///
  /// In id, this message translates to:
  /// **'Kata ini belum dicek tim SambasKu, jadi makna atau terjemahannya bisa saja kurang pas'**
  String get dictUnverifiedWarning;

  /// No description provided for @dictReview.
  ///
  /// In id, this message translates to:
  /// **'Tinjau'**
  String get dictReview;

  /// No description provided for @dictImageUnderReview.
  ///
  /// In id, this message translates to:
  /// **'Gambar sedang dalam peninjauan.'**
  String get dictImageUnderReview;

  /// No description provided for @dictLoginToReportPhoto.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk melaporkan foto'**
  String get dictLoginToReportPhoto;

  /// No description provided for @dictPhotoReportSent.
  ///
  /// In id, this message translates to:
  /// **'Laporan terkirim. Foto tetap tayang sampai ditinjau.'**
  String get dictPhotoReportSent;

  /// No description provided for @dictSeeVerifiers.
  ///
  /// In id, this message translates to:
  /// **'Lihat verifikator'**
  String get dictSeeVerifiers;

  /// Chip lemma: semua makna published sudah terverifikasi
  ///
  /// In id, this message translates to:
  /// **'Terverifikasi'**
  String get dictLemmaTrustVerified;

  /// Chip lemma: hanya sebagian makna yang terverifikasi
  ///
  /// In id, this message translates to:
  /// **'Sebagian dicek'**
  String get dictLemmaTrustPartial;

  /// Semantics label ikon centang per baris makna
  ///
  /// In id, this message translates to:
  /// **'Makna terverifikasi'**
  String get dictMeaningVerified;

  /// Semantics label ikon menunggu per baris makna
  ///
  /// In id, this message translates to:
  /// **'Makna menunggu pengecekan'**
  String get dictMeaningPendingCheck;

  /// No description provided for @dictPronunciationLine.
  ///
  /// In id, this message translates to:
  /// **'{notation} {value}'**
  String dictPronunciationLine(String notation, String value);

  /// No description provided for @dictVariantsTitle.
  ///
  /// In id, this message translates to:
  /// **'Variasi penulisan'**
  String get dictVariantsTitle;

  /// No description provided for @dictVariantsAndDerived.
  ///
  /// In id, this message translates to:
  /// **'Variasi & bentuk turunan'**
  String get dictVariantsAndDerived;

  /// No description provided for @dictAppearsIn.
  ///
  /// In id, this message translates to:
  /// **'Muncul dalam'**
  String get dictAppearsIn;

  /// No description provided for @dictRelatedMeanings.
  ///
  /// In id, this message translates to:
  /// **'Makna terkait'**
  String get dictRelatedMeanings;

  /// No description provided for @dictImagePendingReview.
  ///
  /// In id, this message translates to:
  /// **'Gambar menunggu tinjauan'**
  String get dictImagePendingReview;

  /// No description provided for @dictViolenceImage.
  ///
  /// In id, this message translates to:
  /// **'Foto berisi kekerasan, ketuk untuk menampilkan'**
  String get dictViolenceImage;

  /// No description provided for @dictImagePreview.
  ///
  /// In id, this message translates to:
  /// **'Pratinjau gambar'**
  String get dictImagePreview;

  /// No description provided for @dictImageCounter.
  ///
  /// In id, this message translates to:
  /// **'{index}/{total}'**
  String dictImageCounter(int index, int total);

  /// No description provided for @dictLoginToSave.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk menyimpan kata'**
  String get dictLoginToSave;

  /// No description provided for @dictShareLink.
  ///
  /// In id, this message translates to:
  /// **'Bagikan tautan'**
  String get dictShareLink;

  /// No description provided for @dictShareLinkSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Kirim link detail kata ke WhatsApp, grup, dan aplikasi lain'**
  String get dictShareLinkSubtitle;

  /// No description provided for @dictShareCard.
  ///
  /// In id, this message translates to:
  /// **'Bagikan kartu'**
  String get dictShareCard;

  /// No description provided for @dictShareCardSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Buat kartu untuk cerita IG, WhatsApp, dan lainnya'**
  String get dictShareCardSubtitle;

  /// Label singkat baris aksi detail kata
  ///
  /// In id, this message translates to:
  /// **'Bagikan'**
  String get dictActionShare;

  /// Label singkat baris aksi detail kata (usul edit)
  ///
  /// In id, this message translates to:
  /// **'Usulkan'**
  String get dictActionSuggest;

  /// Label singkat baris aksi detail kata (lapor entri)
  ///
  /// In id, this message translates to:
  /// **'Lapor'**
  String get dictActionReport;

  /// Buka sheet aksi di header detail kata
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get dictActionMore;

  /// Judul bottom sheet aksi detail kata
  ///
  /// In id, this message translates to:
  /// **'Aksi'**
  String get dictWordActionsTitle;

  /// Subtitle tile Usulkan di sheet aksi detail kata
  ///
  /// In id, this message translates to:
  /// **'Usulkan perbaikan lemma, makna, atau contoh'**
  String get dictSuggestEditSubtitle;

  /// Badge jumlah foto di thumbnail lemma
  ///
  /// In id, this message translates to:
  /// **'{count}'**
  String dictPhotoCountBadge(int count);

  /// No description provided for @dictLoginToSuggest.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk mengusulkan perubahan'**
  String get dictLoginToSuggest;

  /// No description provided for @dictReportEntry.
  ///
  /// In id, this message translates to:
  /// **'Laporkan entri'**
  String get dictReportEntry;

  /// No description provided for @dictReportEntrySubtitle.
  ///
  /// In id, this message translates to:
  /// **'Untuk entri yang tidak layak tayang, bukan perbaikan isi'**
  String get dictReportEntrySubtitle;

  /// No description provided for @dictLoginToReportEntry.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk melaporkan entri'**
  String get dictLoginToReportEntry;

  /// No description provided for @dictEntryReportSent.
  ///
  /// In id, this message translates to:
  /// **'Laporan terkirim. Entri tetap tayang sampai ditinjau.'**
  String get dictEntryReportSent;

  /// No description provided for @dictReportPhoto.
  ///
  /// In id, this message translates to:
  /// **'Laporkan foto'**
  String get dictReportPhoto;

  /// No description provided for @dictReportPhotoSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Foto bermasalah ditandai agar orang lain harus ketuk dulu sebelum melihat'**
  String get dictReportPhotoSubtitle;

  /// No description provided for @dictPhotoReportThanks.
  ///
  /// In id, this message translates to:
  /// **'Laporan foto terkirim. Terima kasih.'**
  String get dictPhotoReportThanks;

  /// No description provided for @dictMostSupported.
  ///
  /// In id, this message translates to:
  /// **'Paling didukung'**
  String get dictMostSupported;

  /// Chip padat untuk makna dengan vote tertinggi
  ///
  /// In id, this message translates to:
  /// **'Top'**
  String get dictTopSupportedChip;

  /// No description provided for @dictContributionBy.
  ///
  /// In id, this message translates to:
  /// **'oleh {name}'**
  String dictContributionBy(String name);

  /// No description provided for @dictNoTranslation.
  ///
  /// In id, this message translates to:
  /// **'Belum ada terjemahan'**
  String get dictNoTranslation;

  /// No description provided for @dictExampleAudio.
  ///
  /// In id, this message translates to:
  /// **'Audio contoh'**
  String get dictExampleAudio;

  /// No description provided for @dictCopyMeaning.
  ///
  /// In id, this message translates to:
  /// **'Salin makna'**
  String get dictCopyMeaning;

  /// Tile usul edit dari sheet aksi per makna
  ///
  /// In id, this message translates to:
  /// **'Usulkan perubahan'**
  String get dictSuggestMeaning;

  /// Subtitle tile usul edit per makna
  ///
  /// In id, this message translates to:
  /// **'Makna ini langsung terpilih di form usulan'**
  String get dictSuggestMeaningSubtitle;

  /// Judul sheet aksi per makna di detail kata
  ///
  /// In id, this message translates to:
  /// **'Aksi makna'**
  String get dictMeaningActionsTitle;

  /// Tile laporkan makna untuk user biasa
  ///
  /// In id, this message translates to:
  /// **'Laporkan makna'**
  String get dictReportMeaning;

  /// No description provided for @dictReportMeaningSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Kirim ke antrean verifikator'**
  String get dictReportMeaningSubtitle;

  /// Tile hapus makna untuk verifikator
  ///
  /// In id, this message translates to:
  /// **'Hapus makna'**
  String get dictDeleteMeaning;

  /// No description provided for @dictDeleteMeaningSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Langsung hilangkan makna ini dari entri'**
  String get dictDeleteMeaningSubtitle;

  /// No description provided for @dictDeleteMeaningConfirmTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus makna ini?'**
  String get dictDeleteMeaningConfirmTitle;

  /// No description provided for @dictDeleteMeaningConfirmBody.
  ///
  /// In id, this message translates to:
  /// **'Makna akan dihapus dari entri. Tindakan ini untuk makna yang kurang sesuai.'**
  String get dictDeleteMeaningConfirmBody;

  /// No description provided for @dictDeleteMeaningConfirm.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get dictDeleteMeaningConfirm;

  /// No description provided for @dictDeleteMeaningCancel.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get dictDeleteMeaningCancel;

  /// No description provided for @dictDeleteMeaningSuccess.
  ///
  /// In id, this message translates to:
  /// **'Makna dihapus'**
  String get dictDeleteMeaningSuccess;

  /// No description provided for @dictDeleteMeaningLastBlocked.
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa menghapus makna terakhir. Tarik entri atau usulkan perbaikan.'**
  String get dictDeleteMeaningLastBlocked;

  /// No description provided for @dictLoginToReportMeaning.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk melaporkan makna'**
  String get dictLoginToReportMeaning;

  /// No description provided for @dictMeaningReportSent.
  ///
  /// In id, this message translates to:
  /// **'Laporan makna terkirim. Makna tetap tayang sampai ditinjau.'**
  String get dictMeaningReportSent;

  /// Tile Area Verifikator untuk antrean laporan makna
  ///
  /// In id, this message translates to:
  /// **'Laporan makna'**
  String get reviewHomeMeaningReportTitle;

  /// No description provided for @reviewHomeMeaningReportSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Tinjau makna yang dilaporkan user'**
  String get reviewHomeMeaningReportSubtitle;

  /// No description provided for @reviewHomeMeaningReportWaiting.
  ///
  /// In id, this message translates to:
  /// **'Ada laporan menunggu'**
  String get reviewHomeMeaningReportWaiting;

  /// No description provided for @reviewMeaningReportQueueTitle.
  ///
  /// In id, this message translates to:
  /// **'Laporan makna'**
  String get reviewMeaningReportQueueTitle;

  /// No description provided for @reviewMeaningReportQueueEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada laporan makna terbuka'**
  String get reviewMeaningReportQueueEmpty;

  /// No description provided for @reviewMeaningReportQueueLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat laporan makna'**
  String get reviewMeaningReportQueueLoadFailed;

  /// No description provided for @reviewMeaningReportDetailTitle.
  ///
  /// In id, this message translates to:
  /// **'Detail laporan makna'**
  String get reviewMeaningReportDetailTitle;

  /// No description provided for @reviewMeaningReportRemove.
  ///
  /// In id, this message translates to:
  /// **'Hapus makna'**
  String get reviewMeaningReportRemove;

  /// No description provided for @reviewMeaningReportDismiss.
  ///
  /// In id, this message translates to:
  /// **'Tolak laporan'**
  String get reviewMeaningReportDismiss;

  /// No description provided for @reviewMeaningReportRemovedToast.
  ///
  /// In id, this message translates to:
  /// **'Makna dihapus, laporan ditutup'**
  String get reviewMeaningReportRemovedToast;

  /// No description provided for @reviewMeaningReportDismissedToast.
  ///
  /// In id, this message translates to:
  /// **'Laporan ditolak'**
  String get reviewMeaningReportDismissedToast;

  /// No description provided for @dictSkeletonLemma.
  ///
  /// In id, this message translates to:
  /// **'lemma contoh kata'**
  String get dictSkeletonLemma;

  /// No description provided for @dictSkeletonWordClass.
  ///
  /// In id, this message translates to:
  /// **'Nomina'**
  String get dictSkeletonWordClass;

  /// No description provided for @dictSkeletonComment.
  ///
  /// In id, this message translates to:
  /// **'isi komentar skeleton beberapa kata di sini'**
  String get dictSkeletonComment;

  /// No description provided for @dictSkeletonDefinition.
  ///
  /// In id, this message translates to:
  /// **'Definisi makna singkat untuk skeleton layout'**
  String get dictSkeletonDefinition;

  /// No description provided for @dictSkeletonExampleTranslation.
  ///
  /// In id, this message translates to:
  /// **'terjemahan contoh'**
  String get dictSkeletonExampleTranslation;

  /// No description provided for @dictSkeletonUsername.
  ///
  /// In id, this message translates to:
  /// **'nama pengguna'**
  String get dictSkeletonUsername;

  /// No description provided for @dictRoleVerifier.
  ///
  /// In id, this message translates to:
  /// **'{label}, Verifikator'**
  String dictRoleVerifier(String label);

  /// No description provided for @dictAttribution.
  ///
  /// In id, this message translates to:
  /// **'Atribusi'**
  String get dictAttribution;

  /// No description provided for @dictSeeProfile.
  ///
  /// In id, this message translates to:
  /// **'Lihat profil'**
  String get dictSeeProfile;

  /// No description provided for @dictProfileOf.
  ///
  /// In id, this message translates to:
  /// **'Profil {username}'**
  String dictProfileOf(String username);

  /// No description provided for @dictListTitle.
  ///
  /// In id, this message translates to:
  /// **'Daftar Kata A-Z'**
  String get dictListTitle;

  /// No description provided for @dictLangSambas.
  ///
  /// In id, this message translates to:
  /// **'Sambas'**
  String get dictLangSambas;

  /// No description provided for @dictLangIndonesia.
  ///
  /// In id, this message translates to:
  /// **'Indonesia'**
  String get dictLangIndonesia;

  /// Label toggle arah pencarian saat mode lemma Sambas; ketuk ganti ke Indonesia
  ///
  /// In id, this message translates to:
  /// **'Sambas → Indonesia'**
  String get dictSearchDirectionToIndonesia;

  /// Label toggle arah pencarian saat mode terjemahan; ketuk ganti ke Sambas
  ///
  /// In id, this message translates to:
  /// **'Indonesia → Sambas'**
  String get dictSearchDirectionToSambas;

  /// Label ringkas toggle arah di app bar (mode lemma)
  ///
  /// In id, this message translates to:
  /// **'SBS → IDN'**
  String get dictSearchDirectionToIndonesiaShort;

  /// Label ringkas toggle arah di app bar (mode terjemahan)
  ///
  /// In id, this message translates to:
  /// **'IDN → SBS'**
  String get dictSearchDirectionToSambasShort;

  /// Semantics tombol toggle arah pencarian (mode lemma)
  ///
  /// In id, this message translates to:
  /// **'Arah pencarian Sambas. Ketuk untuk cari makna bahasa Indonesia.'**
  String get dictSearchDirectionToggleSemanticsToIndonesia;

  /// Semantics tombol toggle arah pencarian (mode terjemahan)
  ///
  /// In id, this message translates to:
  /// **'Arah pencarian Indonesia. Ketuk untuk cari lemma bahasa Sambas.'**
  String get dictSearchDirectionToggleSemanticsToSambas;

  /// No description provided for @dictSearchIndonesianHint.
  ///
  /// In id, this message translates to:
  /// **'Cari kata Indonesia...'**
  String get dictSearchIndonesianHint;

  /// No description provided for @dictSearchSambasHint.
  ///
  /// In id, this message translates to:
  /// **'Cari kata Sambas...'**
  String get dictSearchSambasHint;

  /// Hint commit search miss di daftar kata (bukan tiap ketikan)
  ///
  /// In id, this message translates to:
  /// **'Tekan Enter atau Cari untuk mencatat kata yang belum ada.'**
  String get dictSearchCommitHint;

  /// No description provided for @dictCategory.
  ///
  /// In id, this message translates to:
  /// **'Kategori'**
  String get dictCategory;

  /// Judul app bar halaman daftar/cari kata (bukan A-Z)
  ///
  /// In id, this message translates to:
  /// **'Cari kata'**
  String get dictWordListHeaderTitle;

  /// Judul drawer filter kategori di halaman cari kata (legacy)
  ///
  /// In id, this message translates to:
  /// **'Kategori'**
  String get dictCategoryDrawerTitle;

  /// Judul drawer filter cari kata (kategori + kelengkapan)
  ///
  /// In id, this message translates to:
  /// **'Filter'**
  String get dictFilterDrawerTitle;

  /// Judul bottomsheet multi-check kategori
  ///
  /// In id, this message translates to:
  /// **'Pilih kategori'**
  String get dictFilterCategorySheetTitle;

  /// Subtitle baris kategori saat tidak ada yang dipilih
  ///
  /// In id, this message translates to:
  /// **'Semua kategori'**
  String get dictFilterCategoryAll;

  /// Subtitle jumlah kategori terpilih
  ///
  /// In id, this message translates to:
  /// **'{count} dipilih'**
  String dictFilterCategoryCount(int count);

  /// Judul grup checkbox media di drawer filter
  ///
  /// In id, this message translates to:
  /// **'Kelengkapan'**
  String get dictFilterEnrichmentSection;

  /// Filter lemma yang punya audio pelafalan
  ///
  /// In id, this message translates to:
  /// **'Ada rekaman suara'**
  String get dictFilterHasAudio;

  /// Filter lemma yang punya gambar
  ///
  /// In id, this message translates to:
  /// **'Ada gambar'**
  String get dictFilterHasImage;

  /// Filter lemma yang punya contoh kalimat
  ///
  /// In id, this message translates to:
  /// **'Ada contoh'**
  String get dictFilterHasExample;

  /// Filter lemma yang punya notasi pelafalan teks
  ///
  /// In id, this message translates to:
  /// **'Ada pelafalan (teks)'**
  String get dictFilterHasPronunciation;

  /// Tombol reset draft filter di drawer
  ///
  /// In id, this message translates to:
  /// **'Reset'**
  String get dictFilterReset;

  /// Opsi hapus filter kategori di drawer
  ///
  /// In id, this message translates to:
  /// **'Semua kategori'**
  String get dictCategoryDrawerAll;

  /// Semantics tombol buka drawer filter di app bar cari kata
  ///
  /// In id, this message translates to:
  /// **'Filter kata'**
  String get dictCategoryFilterOpen;

  /// Tombol terapkan filter di drawer / sheet kategori
  ///
  /// In id, this message translates to:
  /// **'Terapkan'**
  String get dictCategoryDrawerApply;

  /// No description provided for @dictSearchIndonesianEmpty.
  ///
  /// In id, this message translates to:
  /// **'Ketik kata Indonesia untuk mencari terjemahannya di Sambas.'**
  String get dictSearchIndonesianEmpty;

  /// No description provided for @dictNoPublishedWord.
  ///
  /// In id, this message translates to:
  /// **'Belum ada kata terbit.'**
  String get dictNoPublishedWord;

  /// No description provided for @dictNoMatchFor.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada kata untuk \"{query}\"'**
  String dictNoMatchFor(String query);

  /// No description provided for @dictNotInDictionary.
  ///
  /// In id, this message translates to:
  /// **'Belum ada di kamus. Usulkan supaya bisa dicari orang lain.'**
  String get dictNotInDictionary;

  /// No description provided for @dictProposeThisWord.
  ///
  /// In id, this message translates to:
  /// **'Usul kata ini'**
  String get dictProposeThisWord;

  /// Judul kartu Sorotan di beranda (G4)
  ///
  /// In id, this message translates to:
  /// **'Sorotan hari ini'**
  String get hotTopicsTitle;

  /// Tab Hot: search miss 24 jam
  ///
  /// In id, this message translates to:
  /// **'Dicari warga'**
  String get hotTopicsTabSearched;

  /// Tab Sorotan: usulan kata pending
  ///
  /// In id, this message translates to:
  /// **'Usulan'**
  String get hotTopicsTabProposed;

  /// Tab Sorotan: kata hits / banyak dilihat (word_views)
  ///
  /// In id, this message translates to:
  /// **'Terpopuler'**
  String get hotTopicsTabNearThreshold;

  /// Judul empty state tab Sorotan
  ///
  /// In id, this message translates to:
  /// **'Belum ada data'**
  String get hotTopicsTabEmpty;

  /// Subtitle empty tab Dicari
  ///
  /// In id, this message translates to:
  /// **'Belum ada kata yang dicari warga tapi belum ada di kamus.'**
  String get hotTopicsTabEmptySearchedBody;

  /// Subtitle empty tab Usulan
  ///
  /// In id, this message translates to:
  /// **'Belum ada usulan kata yang menunggu peninjauan.'**
  String get hotTopicsTabEmptyProposedBody;

  /// Subtitle empty tab Hits
  ///
  /// In id, this message translates to:
  /// **'Belum ada kata terpopuler dalam 2 hari terakhir.'**
  String get hotTopicsTabEmptyNearBody;

  /// Tab Sorotan: makna yang dapat downvote
  ///
  /// In id, this message translates to:
  /// **'Perlu dicek'**
  String get hotTopicsTabCheck;

  /// Tab Sorotan: kata paling sering dibuka
  ///
  /// In id, this message translates to:
  /// **'Terpopuler'**
  String get hotTopicsTabHits;

  /// No description provided for @hotTopicsTabHitsBlurb.
  ///
  /// In id, this message translates to:
  /// **'Halaman kata yang paling sering dibuka warga'**
  String get hotTopicsTabHitsBlurb;

  /// Empty state tab Terpopuler (word_views)
  ///
  /// In id, this message translates to:
  /// **'Belum ada kata terpopuler dalam 2 hari terakhir.'**
  String get hotTopicsTabEmptyViewedBody;

  /// No description provided for @hotTopicsTabProposedBlurb.
  ///
  /// In id, this message translates to:
  /// **'Usulan kata menunggu peninjauan'**
  String get hotTopicsTabProposedBlurb;

  /// No description provided for @hotTopicsTabSearchedBlurb.
  ///
  /// In id, this message translates to:
  /// **'Dicari warga dan belum ada di kamus'**
  String get hotTopicsTabSearchedBlurb;

  /// No description provided for @hotTopicsTabCheckBlurb.
  ///
  /// In id, this message translates to:
  /// **'Makna yang dapat downvote dari warga'**
  String get hotTopicsTabCheckBlurb;

  /// Tab Sorotan: 10 kata baru diverifikasi
  ///
  /// In id, this message translates to:
  /// **'Baru'**
  String get hotTopicsTabVerified;

  /// No description provided for @hotTopicsTabVerifiedBlurb.
  ///
  /// In id, this message translates to:
  /// **'Baru diverifikasi - 10 terbaru'**
  String get hotTopicsTabVerifiedBlurb;

  /// No description provided for @hotTopicsTabEmptyVerifiedBody.
  ///
  /// In id, this message translates to:
  /// **'Belum ada kata yang baru diverifikasi.'**
  String get hotTopicsTabEmptyVerifiedBody;

  /// Tab Sorotan: lemma yang baru dikomentari
  ///
  /// In id, this message translates to:
  /// **'Dikomentari'**
  String get hotTopicsTabCommented;

  /// No description provided for @hotTopicsTabCommentedBlurb.
  ///
  /// In id, this message translates to:
  /// **'Lemma yang baru dikomentari'**
  String get hotTopicsTabCommentedBlurb;

  /// No description provided for @hotTopicsTabEmptyCommentedBody.
  ///
  /// In id, this message translates to:
  /// **'Belum ada lemma yang baru dikomentari.'**
  String get hotTopicsTabEmptyCommentedBody;

  /// No description provided for @hotTopicsVerifiedMeta.
  ///
  /// In id, this message translates to:
  /// **'diverifikasi {when}'**
  String hotTopicsVerifiedMeta(String when);

  /// No description provided for @hotTopicsCommentedMeta.
  ///
  /// In id, this message translates to:
  /// **'{count} komentar · {when}'**
  String hotTopicsCommentedMeta(String count, String when);

  /// Subtitle empty tab Cek
  ///
  /// In id, this message translates to:
  /// **'Belum ada makna yang dapat downvote dari warga.'**
  String get hotTopicsTabEmptyCheckBody;

  /// Hint saat tab Hot memakai backfill di luar 24 jam
  ///
  /// In id, this message translates to:
  /// **'Sebagian dari 7 hari terakhir.'**
  String get hotTopicsBackfillHint;

  /// Judul ringkas kartu Sorotan + halaman penuh
  ///
  /// In id, this message translates to:
  /// **'Sorotan'**
  String get hotTopicsTitleShort;

  /// No description provided for @hotTopicsTitleWindow24h.
  ///
  /// In id, this message translates to:
  /// **'Sorotan 24 jam terakhir'**
  String get hotTopicsTitleWindow24h;

  /// No description provided for @hotTopicsTitleWindow7d.
  ///
  /// In id, this message translates to:
  /// **'Sorotan 7 hari terakhir'**
  String get hotTopicsTitleWindow7d;

  /// No description provided for @hotTopicsTitleWindow30d.
  ///
  /// In id, this message translates to:
  /// **'Sorotan 30 hari terakhir'**
  String get hotTopicsTitleWindow30d;

  /// Semantics tombol chevron ke halaman Sorotan
  ///
  /// In id, this message translates to:
  /// **'Lihat semua sorotan'**
  String get hotTopicsOpenFullList;

  /// No description provided for @hotTopicsSettingsTitle.
  ///
  /// In id, this message translates to:
  /// **'Atur tampilan'**
  String get hotTopicsSettingsTitle;

  /// No description provided for @hotTopicsSettingsWindow.
  ///
  /// In id, this message translates to:
  /// **'Jendela waktu'**
  String get hotTopicsSettingsWindow;

  /// No description provided for @hotTopicsSettingsWindow24h.
  ///
  /// In id, this message translates to:
  /// **'24 jam terakhir'**
  String get hotTopicsSettingsWindow24h;

  /// No description provided for @hotTopicsSettingsWindow7d.
  ///
  /// In id, this message translates to:
  /// **'7 hari terakhir'**
  String get hotTopicsSettingsWindow7d;

  /// No description provided for @hotTopicsSettingsWindow30d.
  ///
  /// In id, this message translates to:
  /// **'30 hari terakhir'**
  String get hotTopicsSettingsWindow30d;

  /// No description provided for @hotTopicsSettingsLimit.
  ///
  /// In id, this message translates to:
  /// **'Jumlah baris'**
  String get hotTopicsSettingsLimit;

  /// No description provided for @hotTopicsSettingsLimitCount.
  ///
  /// In id, this message translates to:
  /// **'{count} baris'**
  String hotTopicsSettingsLimitCount(int count);

  /// No description provided for @hotTopicsBackfillHintDays.
  ///
  /// In id, this message translates to:
  /// **'Sebagian dari {days} hari terakhir.'**
  String hotTopicsBackfillHintDays(int days);

  /// No description provided for @hotTopicsMetaSummary.
  ///
  /// In id, this message translates to:
  /// **'{inWindow} dalam jendela · {shown} ditampilkan'**
  String hotTopicsMetaSummary(int inWindow, int shown);

  /// No description provided for @hotTopicsOutsideWindow.
  ///
  /// In id, this message translates to:
  /// **'Luar jendela'**
  String get hotTopicsOutsideWindow;

  /// No description provided for @hotTopicsViewedDayFootnote.
  ///
  /// In id, this message translates to:
  /// **'Hit Terpopuler pakai hari kalender WIB, bukan jam.'**
  String get hotTopicsViewedDayFootnote;

  /// No description provided for @hotTopicsProposedSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Usulan baru'**
  String get hotTopicsProposedSubtitle;

  /// Placeholder judul slot Sorotan yang belum terisi
  ///
  /// In id, this message translates to:
  /// **'-'**
  String get hotTopicsEmptySlot;

  /// Subtitle jumlah pembaca unik di tab Hits; pola sama Dicari ({count}× …)
  ///
  /// In id, this message translates to:
  /// **'{count}× dibuka'**
  String hotTopicsViewCount(String count);

  /// Subtitle jumlah downvote di tab Cek
  ///
  /// In id, this message translates to:
  /// **'{count}× perlu di cek'**
  String hotTopicsDownvoteCount(String count);

  /// CTA empty-state: buka form koreksi typo jadi varian lemma benar
  ///
  /// In id, this message translates to:
  /// **'Koreksi ejaan'**
  String get dictCorrectSpellingCta;

  /// Judul form usul saat mode koreksi ejaan dari miss
  ///
  /// In id, this message translates to:
  /// **'Koreksi ejaan'**
  String get contributeSpellCorrectTitle;

  /// Label baca-saja term typo di form koreksi
  ///
  /// In id, this message translates to:
  /// **'Yang kamu ketik: {term}'**
  String contributeSpellTypedLabel(String term);

  /// Hint field ejaan kanonik di mode koreksi
  ///
  /// In id, this message translates to:
  /// **'Ejaan yang benar'**
  String get contributeSpellCorrectHint;

  /// No description provided for @dictRelatedMeaningSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Makna terkait · {subtitle}'**
  String dictRelatedMeaningSubtitle(String subtitle);

  /// No description provided for @dictSearchHistory.
  ///
  /// In id, this message translates to:
  /// **'Riwayat pencarian'**
  String get dictSearchHistory;

  /// No description provided for @dictRemove.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get dictRemove;

  /// No description provided for @dictAudioPlay.
  ///
  /// In id, this message translates to:
  /// **'Putar audio {meta}'**
  String dictAudioPlay(String meta);

  /// No description provided for @dictAudioPause.
  ///
  /// In id, this message translates to:
  /// **'Jeda audio {meta}'**
  String dictAudioPause(String meta);

  /// No description provided for @dictAudioResume.
  ///
  /// In id, this message translates to:
  /// **'Lanjutkan audio {meta}'**
  String dictAudioResume(String meta);

  /// No description provided for @dictAudioLoading.
  ///
  /// In id, this message translates to:
  /// **'Memuat audio {meta}'**
  String dictAudioLoading(String meta);

  /// No description provided for @dictAudioError.
  ///
  /// In id, this message translates to:
  /// **'Gagal memutar {meta}, ketuk untuk coba lagi'**
  String dictAudioError(String meta);

  /// No description provided for @dictAudioErrorRetry.
  ///
  /// In id, this message translates to:
  /// **'Gagal memutar audio. Coba lagi dalam beberapa saat.'**
  String get dictAudioErrorRetry;

  /// No description provided for @dictAudioProgress.
  ///
  /// In id, this message translates to:
  /// **'Progres pemutaran'**
  String get dictAudioProgress;

  /// No description provided for @dictAudioProgressPercent.
  ///
  /// In id, this message translates to:
  /// **'{percent} persen'**
  String dictAudioProgressPercent(int percent);

  /// No description provided for @dictPronunciationSection.
  ///
  /// In id, this message translates to:
  /// **'Pelafalan'**
  String get dictPronunciationSection;

  /// No description provided for @dictNoPronunciationAudio.
  ///
  /// In id, this message translates to:
  /// **'Belum ada audio pelafalan kata'**
  String get dictNoPronunciationAudio;

  /// No description provided for @dictRecordExampleAudio.
  ///
  /// In id, this message translates to:
  /// **'Rekam audio contoh'**
  String get dictRecordExampleAudio;

  /// No description provided for @dictRecordPronunciation.
  ///
  /// In id, this message translates to:
  /// **'Rekam pelafalan'**
  String get dictRecordPronunciation;

  /// No description provided for @dictLoginToRecord.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk rekam pelafalan'**
  String get dictLoginToRecord;

  /// CTA di bawah lemma bila belum ada pelafalan tertulis
  ///
  /// In id, this message translates to:
  /// **'Tambah pelafalan'**
  String get dictAddPronunciation;

  /// Judul sheet tambah pelafalan tertulis
  ///
  /// In id, this message translates to:
  /// **'Tambah pelafalan'**
  String get dictAddPronunciationTitle;

  /// Penjelasan singkat sheet pelafalan
  ///
  /// In id, this message translates to:
  /// **'Tempel teks IPA dari kamus atau generator. Disimpan tanpa garis miring; di layar tetap tampil /.../.'**
  String get dictAddPronunciationBody;

  /// Hint field value pelafalan
  ///
  /// In id, this message translates to:
  /// **'Contoh: sa.dap atau /sa.dap/'**
  String get dictAddPronunciationHint;

  /// Tombol tempel clipboard di sheet pelafalan
  ///
  /// In id, this message translates to:
  /// **'Tempel'**
  String get dictAddPronunciationPaste;

  /// No description provided for @dictAddPronunciationSubmit.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get dictAddPronunciationSubmit;

  /// No description provided for @dictAddPronunciationSaving.
  ///
  /// In id, this message translates to:
  /// **'Menyimpan...'**
  String get dictAddPronunciationSaving;

  /// No description provided for @dictAddPronunciationEmpty.
  ///
  /// In id, this message translates to:
  /// **'Pelafalan tidak boleh kosong'**
  String get dictAddPronunciationEmpty;

  /// No description provided for @dictAddPronunciationSuccess.
  ///
  /// In id, this message translates to:
  /// **'Pelafalan disimpan'**
  String get dictAddPronunciationSuccess;

  /// No description provided for @dictAddPronunciationFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyimpan pelafalan'**
  String get dictAddPronunciationFailed;

  /// No description provided for @dictLoginToAddPronunciation.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk menambah pelafalan'**
  String get dictLoginToAddPronunciation;

  /// Toast saat Tempel tapi clipboard kosong
  ///
  /// In id, this message translates to:
  /// **'Clipboard kosong'**
  String get dictPronunciationClipboardEmpty;

  /// No description provided for @dictRecMicPermissionTitle.
  ///
  /// In id, this message translates to:
  /// **'Izin mikrofon diperlukan untuk rekam pelafalan'**
  String get dictRecMicPermissionTitle;

  /// No description provided for @dictRecMicUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Mikrofon tidak tersedia'**
  String get dictRecMicUnavailable;

  /// No description provided for @dictRecSaveFailed.
  ///
  /// In id, this message translates to:
  /// **'Rekaman gagal disimpan'**
  String get dictRecSaveFailed;

  /// No description provided for @dictRecStoppedInactive.
  ///
  /// In id, this message translates to:
  /// **'Rekaman dihentikan karena aplikasi tidak aktif'**
  String get dictRecStoppedInactive;

  /// No description provided for @dictRecTooShort.
  ///
  /// In id, this message translates to:
  /// **'Rekaman terlalu singkat - coba ucapkan sekali lagi dengan jelas'**
  String get dictRecTooShort;

  /// No description provided for @dictRecTooQuiet.
  ///
  /// In id, this message translates to:
  /// **'Suara terdengar pelan - dekatkan mikrofon lalu rekam ulang'**
  String get dictRecTooQuiet;

  /// No description provided for @dictRecClipTooShort.
  ///
  /// In id, this message translates to:
  /// **'Potongan terlalu pendek (min {min} dtk)'**
  String dictRecClipTooShort(String min);

  /// No description provided for @dictRecPreviewFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memutar pratinjau. Coba rekam ulang atau potong ulang.'**
  String get dictRecPreviewFailed;

  /// No description provided for @dictRecLicenseTitle.
  ///
  /// In id, this message translates to:
  /// **'Publikasi & Lisensi Rekaman'**
  String get dictRecLicenseTitle;

  /// No description provided for @dictRecLicenseBody.
  ///
  /// In id, this message translates to:
  /// **'Suara penutur akan dipublikasikan di SambasKu (situs dan aplikasi) di bawah lisensi CC BY-SA 4.0, dan bisa didengar siapa saja.\n\nPastikan penutur yang bersuara tahu dan setuju rekamannya dipakai. Penutur tidak harus punya aplikasi, cukup setuju saat kamu merekam. Rekaman bisa diminta dihapus kapan saja lewat mail@sambasku.com.'**
  String get dictRecLicenseBody;

  /// No description provided for @dictRecAgree.
  ///
  /// In id, this message translates to:
  /// **'Saya setuju'**
  String get dictRecAgree;

  /// No description provided for @dictRecNoRecording.
  ///
  /// In id, this message translates to:
  /// **'Belum ada rekaman. Rekam dulu sebelum mengirim.'**
  String get dictRecNoRecording;

  /// No description provided for @dictRecNoDisplayName.
  ///
  /// In id, this message translates to:
  /// **'Nama tampilan tidak tersedia. Matikan opsi nama, atau perbarui profil dulu.'**
  String get dictRecNoDisplayName;

  /// No description provided for @dictRecTrimFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memotong audio. Sesuaikan rentang lalu coba kirim lagi.'**
  String get dictRecTrimFailed;

  /// No description provided for @dictRecTooMany.
  ///
  /// In id, this message translates to:
  /// **'Terlalu banyak, coba lagi nanti'**
  String get dictRecTooMany;

  /// No description provided for @dictRecThanks.
  ///
  /// In id, this message translates to:
  /// **'Terima kasih, rekaman menunggu pengecekan'**
  String get dictRecThanks;

  /// No description provided for @dictRecDialectOptional.
  ///
  /// In id, this message translates to:
  /// **'Dialek (opsional)'**
  String get dictRecDialectOptional;

  /// No description provided for @dictRecMaxSecondsHint.
  ///
  /// In id, this message translates to:
  /// **'Maksimal {max} detik · cukup 1-2 kali baca kalimat'**
  String dictRecMaxSecondsHint(int max);

  /// No description provided for @dictRecMaxSecondsHintSpeak.
  ///
  /// In id, this message translates to:
  /// **'Maksimal {max} detik · cukup 1-2 kali ucapan'**
  String dictRecMaxSecondsHintSpeak(int max);

  /// No description provided for @dictRecWaitUpload.
  ///
  /// In id, this message translates to:
  /// **'Tunggu hingga pengiriman selesai'**
  String get dictRecWaitUpload;

  /// No description provided for @dictRecFinishOrCancel.
  ///
  /// In id, this message translates to:
  /// **'Selesaikan atau batalkan rekaman dulu'**
  String get dictRecFinishOrCancel;

  /// No description provided for @dictRecSay.
  ///
  /// In id, this message translates to:
  /// **'Ucapkan'**
  String get dictRecSay;

  /// No description provided for @dictRecIncludeName.
  ///
  /// In id, this message translates to:
  /// **'Cantumkan nama saya sebagai penutur'**
  String get dictRecIncludeName;

  /// No description provided for @dictRecNoDisplayNameShort.
  ///
  /// In id, this message translates to:
  /// **'Nama tampilan belum ada di profil'**
  String get dictRecNoDisplayNameShort;

  /// No description provided for @dictRecAnonymous.
  ///
  /// In id, this message translates to:
  /// **'Tanpa nama (Anonim)'**
  String get dictRecAnonymous;

  /// No description provided for @dictRecFollowProfileName.
  ///
  /// In id, this message translates to:
  /// **'Mengikuti nama tampilan di profilmu'**
  String get dictRecFollowProfileName;

  /// No description provided for @dictRecHoldHint.
  ///
  /// In id, this message translates to:
  /// **'Tahan untuk rekam, lepas untuk stop · ketuk singkat untuk kunci'**
  String get dictRecHoldHint;

  /// No description provided for @dictRecRecording.
  ///
  /// In id, this message translates to:
  /// **'Merekam... {elapsed}s / {max}s'**
  String dictRecRecording(int elapsed, int max);

  /// No description provided for @dictRecReleaseToStop.
  ///
  /// In id, this message translates to:
  /// **'Lepas untuk stop'**
  String get dictRecReleaseToStop;

  /// No description provided for @dictRecStop.
  ///
  /// In id, this message translates to:
  /// **'Stop'**
  String get dictRecStop;

  /// No description provided for @dictRecStart.
  ///
  /// In id, this message translates to:
  /// **'Mulai rekam'**
  String get dictRecStart;

  /// No description provided for @dictRecMicLevel.
  ///
  /// In id, this message translates to:
  /// **'Level mikrofon · ketuk tombol untuk stop'**
  String get dictRecMicLevel;

  /// No description provided for @dictRecTrim.
  ///
  /// In id, this message translates to:
  /// **'Potong rekaman'**
  String get dictRecTrim;

  /// No description provided for @dictRecPreparingEditor.
  ///
  /// In id, this message translates to:
  /// **'Menyiapkan editor...'**
  String get dictRecPreparingEditor;

  /// No description provided for @dictRecTrimRange.
  ///
  /// In id, this message translates to:
  /// **'Geser rentang ({selection} dari {total}).'**
  String dictRecTrimRange(String selection, String total);

  /// No description provided for @dictRecTrimSelectionLabel.
  ///
  /// In id, this message translates to:
  /// **'Bagian terpilih yang akan dikirim.'**
  String get dictRecTrimSelectionLabel;

  /// No description provided for @dictRecWaveformUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Waveform tidak tersedia - geser slider untuk memotong'**
  String get dictRecWaveformUnavailable;

  /// No description provided for @dictRecPause.
  ///
  /// In id, this message translates to:
  /// **'Jeda'**
  String get dictRecPause;

  /// No description provided for @dictRecPreview.
  ///
  /// In id, this message translates to:
  /// **'Pratinjau'**
  String get dictRecPreview;

  /// No description provided for @dictRecAgreeBeforeSend.
  ///
  /// In id, this message translates to:
  /// **'Tekan Kirim untuk setuju soal publikasi & lisensi rekaman'**
  String get dictRecAgreeBeforeSend;

  /// No description provided for @dictRecRerecord.
  ///
  /// In id, this message translates to:
  /// **'Rekam ulang'**
  String get dictRecRerecord;

  /// No description provided for @dictRecSending.
  ///
  /// In id, this message translates to:
  /// **'Mengirim...'**
  String get dictRecSending;

  /// No description provided for @dictRecSend.
  ///
  /// In id, this message translates to:
  /// **'Kirim'**
  String get dictRecSend;

  /// No description provided for @dictRecLevelSemantic.
  ///
  /// In id, this message translates to:
  /// **'Level mikrofon'**
  String get dictRecLevelSemantic;

  /// No description provided for @dictWordOfDay.
  ///
  /// In id, this message translates to:
  /// **'Kata hari ini'**
  String get dictWordOfDay;

  /// No description provided for @dictWordOfDayShownToday.
  ///
  /// In id, this message translates to:
  /// **'Ditampilkan hari ini · baru minggu ini'**
  String get dictWordOfDayShownToday;

  /// No description provided for @dictWordOfDayRotates.
  ///
  /// In id, this message translates to:
  /// **'Ditampilkan hari ini, berganti setiap hari'**
  String get dictWordOfDayRotates;

  /// No description provided for @dictSkeletonLemmaShort.
  ///
  /// In id, this message translates to:
  /// **'lemma contoh'**
  String get dictSkeletonLemmaShort;

  /// No description provided for @dictSkeletonGloss.
  ///
  /// In id, this message translates to:
  /// **'arti pertama satu baris'**
  String get dictSkeletonGloss;

  /// Toast saat user menutup sheet Google/Facebook/GitHub
  ///
  /// In id, this message translates to:
  /// **'Masuk dibatalkan'**
  String get authSignInCanceled;

  /// Akun baru dari halaman masuk wajib lewat persetujuan legal di halaman daftar
  ///
  /// In id, this message translates to:
  /// **'Daftar dulu ya supaya bisa setujui ketentuan'**
  String get authRegisterFirst;

  /// Judul peringatan saat verifikator perlu login ulang
  ///
  /// In id, this message translates to:
  /// **'Masuk kembali'**
  String get authReloginTitle;

  /// Penjelasan peringatan login ulang verifikator
  ///
  /// In id, this message translates to:
  /// **'Masuk dengan akunmu agar peran Verifikator aktif.'**
  String get authReloginBody;

  /// Label kolom identitas pada halaman masuk
  ///
  /// In id, this message translates to:
  /// **'Email atau Username'**
  String get authIdentifierLabel;

  /// Contoh isian kolom identitas
  ///
  /// In id, this message translates to:
  /// **'email@contoh.com / username'**
  String get authIdentifierHint;

  /// Label kolom password
  ///
  /// In id, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// Tautan ke halaman lupa password
  ///
  /// In id, this message translates to:
  /// **'Lupa password?'**
  String get authForgotPasswordQuestion;

  /// Label tombol saat permintaan sedang berjalan
  ///
  /// In id, this message translates to:
  /// **'Memproses...'**
  String get authSubmitting;

  /// Tombol kirim form masuk
  ///
  /// In id, this message translates to:
  /// **'Masuk'**
  String get authLoginAction;

  /// Awalan kalimat menuju halaman daftar
  ///
  /// In id, this message translates to:
  /// **'Belum punya akun? '**
  String get authNoAccountPrefix;

  /// Tombol menuju halaman daftar
  ///
  /// In id, this message translates to:
  /// **'Daftar'**
  String get authRegisterAction;

  /// Tombol lewati masuk
  ///
  /// In id, this message translates to:
  /// **'Lanjut tanpa akun (Anonim)'**
  String get authContinueAnonymous;

  /// Tautan ke halaman laporan bug
  ///
  /// In id, this message translates to:
  /// **'Laporkan masalah'**
  String get authReportIssue;

  /// Judul sheet email belum diverifikasi
  ///
  /// In id, this message translates to:
  /// **'Email belum diverifikasi'**
  String get authEmailUnverifiedTitle;

  /// Isi sheet email belum diverifikasi
  ///
  /// In id, this message translates to:
  /// **'Cek email kamu untuk kode OTP 6 karakter 0-9A-Z, verifikasi dulu sebelum masuk.'**
  String get authEmailUnverifiedBody;

  /// Tombol menuju halaman verifikasi email
  ///
  /// In id, this message translates to:
  /// **'Verifikasi sekarang'**
  String get authVerifyNow;

  /// Tombol menunda verifikasi email
  ///
  /// In id, this message translates to:
  /// **'Nanti saja'**
  String get authLater;

  /// Pesan cadangan saat kena batas permintaan
  ///
  /// In id, this message translates to:
  /// **'Coba lagi dalam beberapa saat'**
  String get authRateLimitedFallback;

  /// Judul halaman lupa password
  ///
  /// In id, this message translates to:
  /// **'Lupa password'**
  String get authForgotTitle;

  /// Judul besar halaman lupa password
  ///
  /// In id, this message translates to:
  /// **'Atur ulang password'**
  String get authResetTitle;

  /// Penjelasan halaman lupa password
  ///
  /// In id, this message translates to:
  /// **'Tulis email akunmu. Kalau terdaftar, kami kirim kode 6 karakter 0-9A-Z ke email.'**
  String get authForgotBody;

  /// Label kolom email
  ///
  /// In id, this message translates to:
  /// **'Email'**
  String get authEmailLabel;

  /// Tombol kirim kode reset password
  ///
  /// In id, this message translates to:
  /// **'Kirim kode reset'**
  String get authSendCode;

  /// Label tombol saat kode sedang dikirim
  ///
  /// In id, this message translates to:
  /// **'Mengirim...'**
  String get authSending;

  /// Judul info bahwa akun masuk lewat provider OAuth
  ///
  /// In id, this message translates to:
  /// **'Akun OAuth'**
  String get authOauthAccountTitle;

  /// Judul halaman daftar
  ///
  /// In id, this message translates to:
  /// **'Daftar'**
  String get authRegisterTitle;

  /// Judul besar halaman daftar
  ///
  /// In id, this message translates to:
  /// **'Buat akun Kontributor'**
  String get authRegisterHeadline;

  /// Penjelasan halaman daftar
  ///
  /// In id, this message translates to:
  /// **'Kami kirim kode 6 karakter 0-9A-Z ke emailmu. Verifikasi dulu sebelum masuk ya.'**
  String get authRegisterBody;

  /// Label kolom nama
  ///
  /// In id, this message translates to:
  /// **'Nama'**
  String get authNameLabel;

  /// Label kolom nomor HP
  ///
  /// In id, this message translates to:
  /// **'No. HP (opsional)'**
  String get authPhoneOptionalLabel;

  /// Petunjuk aturan password
  ///
  /// In id, this message translates to:
  /// **'Minimal 8 karakter, huruf + angka'**
  String get authPasswordHint;

  /// Label kolom konfirmasi password
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi Password'**
  String get authConfirmPasswordLabel;

  /// Label checkbox persetujuan dokumen legal
  ///
  /// In id, this message translates to:
  /// **'Saya setuju Syarat dan Ketentuan'**
  String get authAgreeTerms;

  /// Tautan ke dokumen legal lengkap
  ///
  /// In id, this message translates to:
  /// **'Baca dokumen lengkap di SambasKu'**
  String get authReadFullDoc;

  /// Label aksesibilitas tombol daftar lewat Google
  ///
  /// In id, this message translates to:
  /// **'Daftar dengan Google'**
  String get authRegisterWithGoogle;

  /// Label tombol daftar lewat GitHub
  ///
  /// In id, this message translates to:
  /// **'Daftar dengan GitHub'**
  String get authRegisterWithGithub;

  /// Tombol menuju halaman masuk
  ///
  /// In id, this message translates to:
  /// **'Sudah punya akun? Masuk'**
  String get authHaveAccount;

  /// Toast saat user menutup sheet provider sosial di halaman daftar
  ///
  /// In id, this message translates to:
  /// **'Daftar dibatalkan'**
  String get authRegisterCanceled;

  /// Pesan gagal memuat versi dokumen legal
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat dokumen legal'**
  String get authLegalLoadFailed;

  /// Toast setelah kode reset dikirim
  ///
  /// In id, this message translates to:
  /// **'Kode baru dikirim ke email'**
  String get authResetCodeSent;

  /// Judul sheet setelah password berhasil direset
  ///
  /// In id, this message translates to:
  /// **'Password berhasil direset'**
  String get authResetSuccess;

  /// Judul halaman atur password baru
  ///
  /// In id, this message translates to:
  /// **'Password baru'**
  String get authNewPasswordTitle;

  /// Penjelasan saat datang lewat tautan reset
  ///
  /// In id, this message translates to:
  /// **'Tautan diterima. Buat password baru (minimal 8 karakter, huruf + angka).'**
  String get authResetLinkBody;

  /// Penjelasan saat memakai kode email
  ///
  /// In id, this message translates to:
  /// **'Masukkan kode 6 karakter 0-9A-Z yang dikirim ke {email} (berlaku 10 menit), lalu password baru.'**
  String authResetCodeBody(String email);

  /// Penjelasan saat email reset tidak diketahui
  ///
  /// In id, this message translates to:
  /// **'Minta kodenya dulu di halaman lupa password ya.'**
  String get authResetAskCode;

  /// Label kolom kode reset password
  ///
  /// In id, this message translates to:
  /// **'Kode Reset Password'**
  String get authResetCodeLabel;

  /// Label kolom konfirmasi password baru
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi password baru'**
  String get authConfirmNewPassword;

  /// Tombol simpan password baru
  ///
  /// In id, this message translates to:
  /// **'Simpan password'**
  String get authSavePassword;

  /// Tombol kirim ulang kode verifikasi
  ///
  /// In id, this message translates to:
  /// **'Kirim ulang kode'**
  String get authResendCode;

  /// Tombol kirim ulang saat hitung mundur berjalan
  ///
  /// In id, this message translates to:
  /// **'Kirim ulang kode ({time})'**
  String authResendCodeCountdown(String time);

  /// Pesan validasi konfirmasi password
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi password tidak sama'**
  String get authPasswordMismatch;

  /// Judul halaman verifikasi email
  ///
  /// In id, this message translates to:
  /// **'Verifikasi email'**
  String get authVerifyTitle;

  /// Judul besar halaman verifikasi email
  ///
  /// In id, this message translates to:
  /// **'Masukkan kode 6 karakter'**
  String get authEnterCode;

  /// Penjelasan saat email tujuan tidak diketahui
  ///
  /// In id, this message translates to:
  /// **'Emailnya tidak ada. Balik ke daftar atau masuk lagi ya.'**
  String get authEmailMissing;

  /// Penjelasan kode verifikasi dikirim
  ///
  /// In id, this message translates to:
  /// **'Kode dikirim ke {email} (berlaku 10 menit).'**
  String authCodeSentTo(String email);

  /// Label kolom kode OTP
  ///
  /// In id, this message translates to:
  /// **'Kode OTP'**
  String get authOtpLabel;

  /// Tombol verifikasi email
  ///
  /// In id, this message translates to:
  /// **'Verifikasi'**
  String get authVerifyAction;

  /// Pesan setelah minta kode baru
  ///
  /// In id, this message translates to:
  /// **'Kalau email terdaftar, kode baru sudah dikirim.'**
  String get authResendOk;

  /// Judul sheet persetujuan dokumen legal
  ///
  /// In id, this message translates to:
  /// **'Syarat dan Kebijakan Privasi'**
  String get authLegalSheetTitle;

  /// Penjelasan sheet persetujuan dokumen legal
  ///
  /// In id, this message translates to:
  /// **'Kamu masuk lewat Google, GitHub, atau Facebook, jadi kami belum punya catatan persetujuanmu. Silakan baca dulu dokumen di bawah ini, ya.'**
  String get authLegalSheetBody;

  /// Keterangan dokumen syarat dan ketentuan
  ///
  /// In id, this message translates to:
  /// **'Ketentuan pemakaian layanan. Versi {version}.'**
  String authTermsTileSubtitle(String version);

  /// Keterangan dokumen kebijakan privasi
  ///
  /// In id, this message translates to:
  /// **'Data apa yang kami simpan dan bagaimana kami menjaganya. Versi {version}.'**
  String authPrivacyTileSubtitle(String version);

  /// Hyperlink membuka dokumen syarat dan ketentuan
  ///
  /// In id, this message translates to:
  /// **'Baca Syarat dan Ketentuan'**
  String get authReadTerms;

  /// Hyperlink membuka dokumen kebijakan privasi
  ///
  /// In id, this message translates to:
  /// **'Baca Kebijakan Privasi'**
  String get authReadPrivacy;

  /// Judul kegagalan memuat dokumen legal
  ///
  /// In id, this message translates to:
  /// **'Dokumennya belum ke-load'**
  String get authDocsUnavailableTitle;

  /// Isi kegagalan memuat dokumen legal
  ///
  /// In id, this message translates to:
  /// **'Koneksinya mungkin sedang kurang bagus. Coba muat lagi ya.'**
  String get authDocsUnavailableBody;

  /// Versi dokumen legal belum tersedia di server
  ///
  /// In id, this message translates to:
  /// **'Dokumennya belum siap di server. Coba sebentar lagi ya.'**
  String get authLegalNotReady;

  /// Tombol muat ulang dokumen legal
  ///
  /// In id, this message translates to:
  /// **'Coba muat lagi'**
  String get authReload;

  /// Catatan bahwa persetujuan bisa dihentikan dengan keluar
  ///
  /// In id, this message translates to:
  /// **'Belum siap setuju? Kamu bisa keluar dulu, kapan saja.'**
  String get authStopAnytime;

  /// Tombol menyetujui dokumen legal
  ///
  /// In id, this message translates to:
  /// **'Setuju, lanjut'**
  String get authAcceptAndContinue;

  /// Label tombol saat persetujuan disimpan
  ///
  /// In id, this message translates to:
  /// **'Menyimpan...'**
  String get authSaving;

  /// Tombol keluar dari akun pada sheet persetujuan
  ///
  /// In id, this message translates to:
  /// **'Keluar dulu'**
  String get authExit;

  /// Pesan gagal menyimpan persetujuan legal
  ///
  /// In id, this message translates to:
  /// **'Gagal menyimpan persetujuan. Coba lagi ya.'**
  String get authConsentSaveFailed;

  /// Label aksesibilitas tombol Google
  ///
  /// In id, this message translates to:
  /// **'Masuk dengan Google'**
  String get authSignInWithGoogle;

  /// Label aksesibilitas tombol GitHub
  ///
  /// In id, this message translates to:
  /// **'Masuk dengan GitHub'**
  String get authSignInWithGithub;

  /// Konfigurasi Google Sign-In di perangkat belum lengkap
  ///
  /// In id, this message translates to:
  /// **'Masuk dengan Google belum siap di perangkat ini. Coba lagi dalam beberapa saat.'**
  String get authGoogleUnavailable;

  /// Kegagalan umum Google Sign-In
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa masuk dengan Google. Coba lagi.'**
  String get authGoogleFailed;

  /// Konfigurasi GitHub OAuth belum lengkap
  ///
  /// In id, this message translates to:
  /// **'Masuk dengan GitHub belum siap di perangkat ini. Coba lagi dalam beberapa saat.'**
  String get authGithubUnavailable;

  /// Kegagalan umum GitHub Sign-In
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa masuk dengan GitHub. Coba lagi.'**
  String get authGithubFailed;

  /// Label aksesibilitas tombol Apple
  ///
  /// In id, this message translates to:
  /// **'Masuk dengan Apple'**
  String get authSignInWithApple;

  /// Label tombol daftar lewat Apple
  ///
  /// In id, this message translates to:
  /// **'Daftar dengan Apple'**
  String get authRegisterWithApple;

  /// Sign in with Apple tidak tersedia
  ///
  /// In id, this message translates to:
  /// **'Masuk dengan Apple belum siap di perangkat ini.'**
  String get authAppleUnavailable;

  /// Kegagalan umum Apple Sign-In
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa masuk dengan Apple. Coba lagi.'**
  String get authAppleFailed;

  /// Judul dokumen syarat dan ketentuan
  ///
  /// In id, this message translates to:
  /// **'Syarat dan Ketentuan'**
  String get authTermsTitle;

  /// Judul dokumen kebijakan privasi
  ///
  /// In id, this message translates to:
  /// **'Kebijakan Privasi'**
  String get authPrivacyTitle;

  /// Pesan cadangan saat pendaftaran gagal tanpa pesan server
  ///
  /// In id, this message translates to:
  /// **'Registrasi gagal'**
  String get authRegisterFailed;

  /// Pesan cadangan saat masuk gagal tanpa pesan server
  ///
  /// In id, this message translates to:
  /// **'Login gagal'**
  String get authLoginFailed;

  /// Pesan cadangan saat verifikasi email gagal tanpa pesan server
  ///
  /// In id, this message translates to:
  /// **'Verifikasi gagal'**
  String get authVerifyFailed;

  /// Pesan cadangan setelah reset password tanpa pesan server
  ///
  /// In id, this message translates to:
  /// **'Password berhasil direset'**
  String get authResetDone;

  /// Pesan saat tidak ada koneksi ke API
  ///
  /// In id, this message translates to:
  /// **'Gagal terhubung ke server. Coba lagi dalam beberapa saat.'**
  String get authServerUnreachable;

  /// Chip kategori feed: semua aktivitas
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get feedCategoryAll;

  /// Chip kategori feed: pencarian tanpa hasil
  ///
  /// In id, this message translates to:
  /// **'Pencarian warga'**
  String get feedCategorySearchMiss;

  /// Chip kategori feed: perbaikan kata
  ///
  /// In id, this message translates to:
  /// **'Perbaikan'**
  String get feedCategoryCorrection;

  /// Chip kategori feed: tempat dan kuliner
  ///
  /// In id, this message translates to:
  /// **'Eksplorasi'**
  String get feedCategoryExplore;

  /// Chip kategori feed: status Jinye
  ///
  /// In id, this message translates to:
  /// **'Jinye'**
  String get feedCategoryJinye;

  /// Chip kategori feed: pengumuman admin
  ///
  /// In id, this message translates to:
  /// **'Pengumuman'**
  String get feedCategoryAnnouncement;

  /// Chip kategori feed: warga baru bergabung
  ///
  /// In id, this message translates to:
  /// **'Warga'**
  String get feedCategoryJoined;

  /// Chip kategori feed: rekomendasi (trending + baru, #472)
  ///
  /// In id, this message translates to:
  /// **'Rekomendasi'**
  String get feedCategoryForYou;

  /// Chip beranda: hashtag Sedang dibicarakan (bukan FYP Rekomendasi)
  ///
  /// In id, this message translates to:
  /// **'Trending'**
  String get feedCategoryTrending;

  /// Error chip Trending hashtag di beranda
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat tag yang sedang dibicarakan'**
  String get feedHashtagTrendingError;

  /// Alasan item Rekomendasi: banyak dilihat belakangan
  ///
  /// In id, this message translates to:
  /// **'Ramai dilihat'**
  String get feedReasonViewed;

  /// Alasan item Rekomendasi: banyak dikomentari belakangan
  ///
  /// In id, this message translates to:
  /// **'Ramai dibahas'**
  String get feedReasonCommented;

  /// Alasan item Rekomendasi: cadangan untuk alasan trending yang belum dikenal app
  ///
  /// In id, this message translates to:
  /// **'Ramai'**
  String get feedReasonGeneric;

  /// Alasan item Rekomendasi: acara dengan banyak yang berencana hadir
  ///
  /// In id, this message translates to:
  /// **'Banyak yang mau datang'**
  String get feedReasonGoing;

  /// Alasan item Rekomendasi: pantun yang banyak mendapat reaksi
  ///
  /// In id, this message translates to:
  /// **'Banyak yang bereaksi'**
  String get feedReasonReacted;

  /// Alasan item Rekomendasi: banyak dicari belakangan
  ///
  /// In id, this message translates to:
  /// **'Ramai dicari'**
  String get feedReasonSearched;

  /// Label jenis aktivitas: kata
  ///
  /// In id, this message translates to:
  /// **'Kata'**
  String get feedKindWord;

  /// Label jenis aktivitas: komentar
  ///
  /// In id, this message translates to:
  /// **'Komentar'**
  String get feedKindComment;

  /// Label jenis aktivitas: vote
  ///
  /// In id, this message translates to:
  /// **'Penilaian'**
  String get feedKindVote;

  /// Label jenis aktivitas: diskusi
  ///
  /// In id, this message translates to:
  /// **'Diskusi'**
  String get feedKindDiscussion;

  /// Label jenis aktivitas: foto kata
  ///
  /// In id, this message translates to:
  /// **'Foto'**
  String get feedKindImage;

  /// Label jenis aktivitas: rekaman suara
  ///
  /// In id, this message translates to:
  /// **'Rekaman suara'**
  String get feedKindAudio;

  /// Label chip feed saat konten hanya audio (Jinye/komentar)
  ///
  /// In id, this message translates to:
  /// **'Rekaman suara'**
  String get feedBodyAudioOnly;

  /// Semantik slot kanan tile feed berisi ikon putar audio
  ///
  /// In id, this message translates to:
  /// **'Pratinjau rekaman suara'**
  String get feedAudioPreviewSemantics;

  /// Label jenis aktivitas: cara baca
  ///
  /// In id, this message translates to:
  /// **'Cara baca'**
  String get feedKindPronunciation;

  /// Label jenis aktivitas: contoh kalimat
  ///
  /// In id, this message translates to:
  /// **'Contoh'**
  String get feedKindExample;

  /// Label jenis aktivitas: pencarian tanpa hasil
  ///
  /// In id, this message translates to:
  /// **'Kata tidak ditemukan'**
  String get feedKindSearchMiss;

  /// Label jenis aktivitas: warga bergabung
  ///
  /// In id, this message translates to:
  /// **'Bergabung'**
  String get feedKindWelcome;

  /// Label jenis aktivitas: bagikan kartu kata
  ///
  /// In id, this message translates to:
  /// **'Bagikan'**
  String get feedKindShare;

  /// Label jenis aktivitas: usulan edit
  ///
  /// In id, this message translates to:
  /// **'Usulan'**
  String get feedKindSuggestion;

  /// Label jenis aktivitas: usulan kata baru
  ///
  /// In id, this message translates to:
  /// **'Usulan kata baru'**
  String get feedKindContribution;

  /// Label jenis aktivitas: verifikasi kata
  ///
  /// In id, this message translates to:
  /// **'Verifikasi'**
  String get feedKindVerification;

  /// Label jenis aktivitas: pengumuman
  ///
  /// In id, this message translates to:
  /// **'Pengumuman'**
  String get feedKindAnnouncement;

  /// Label jenis aktivitas: foto tempat wisata
  ///
  /// In id, this message translates to:
  /// **'Foto wisata'**
  String get feedKindPlacePhoto;

  /// Label jenis aktivitas: tempat wisata terbit
  ///
  /// In id, this message translates to:
  /// **'Wisata'**
  String get feedKindPlace;

  /// Label jenis aktivitas: acara terbit
  ///
  /// In id, this message translates to:
  /// **'Acara'**
  String get feedKindEvent;

  /// No description provided for @feedKindKarya.
  ///
  /// In id, this message translates to:
  /// **'Karya'**
  String get feedKindKarya;

  /// Label jenis aktivitas: usaha terbit
  ///
  /// In id, this message translates to:
  /// **'Usaha'**
  String get feedKindUsaha;

  /// No description provided for @feedKindLayanan.
  ///
  /// In id, this message translates to:
  /// **'Layanan'**
  String get feedKindLayanan;

  /// Label jenis aktivitas: kuliner terbit
  ///
  /// In id, this message translates to:
  /// **'Kuliner'**
  String get feedKindCulinary;

  /// Label jenis aktivitas: pantun atau balasan pantun
  ///
  /// In id, this message translates to:
  /// **'Pantun'**
  String get feedKindPantun;

  /// Label jenis aktivitas: Jinye atau balasan Jinye
  ///
  /// In id, this message translates to:
  /// **'Jinye'**
  String get feedKindJinye;

  /// Label jenis aktivitas: Bekesah di chip Rekomendasi
  ///
  /// In id, this message translates to:
  /// **'Bekesah'**
  String get feedKindBekesah;

  /// Label jenis aktivitas: artikel ensiklopedia atau komentarnya
  ///
  /// In id, this message translates to:
  /// **'Artikel'**
  String get feedKindArticle;

  /// Ajakan membuka sesi tinjau usulan
  ///
  /// In id, this message translates to:
  /// **'Tinjau usulan'**
  String get feedCtaReview;

  /// Ajakan ikut vote
  ///
  /// In id, this message translates to:
  /// **'Ikut menilai'**
  String get feedCtaVote;

  /// Ajakan membuka detail kata
  ///
  /// In id, this message translates to:
  /// **'Lihat arti'**
  String get feedCtaSeeMeaning;

  /// Ajakan membalas komentar
  ///
  /// In id, this message translates to:
  /// **'Balas'**
  String get feedCtaReply;

  /// Ajakan membuka diskusi
  ///
  /// In id, this message translates to:
  /// **'Ikut diskusi'**
  String get feedCtaDiscuss;

  /// Ajakan membuka detail pantun dari feed
  ///
  /// In id, this message translates to:
  /// **'Lihat pantun'**
  String get feedCtaSeePantun;

  /// Ajakan membuka detail Jinye dari feed
  ///
  /// In id, this message translates to:
  /// **'Lihat Jinye'**
  String get feedCtaSeeJinye;

  /// Ajakan membuka detail Bekesah dari feed
  ///
  /// In id, this message translates to:
  /// **'Lihat Bekesah'**
  String get feedCtaSeeBekesah;

  /// Ajakan membuka foto
  ///
  /// In id, this message translates to:
  /// **'Lihat foto'**
  String get feedCtaSeePhoto;

  /// Ajakan memutar audio
  ///
  /// In id, this message translates to:
  /// **'Dengarkan'**
  String get feedCtaListen;

  /// Ajakan membuka cara baca
  ///
  /// In id, this message translates to:
  /// **'Lihat cara baca'**
  String get feedCtaSeePronunciation;

  /// Ajakan membuka contoh kalimat
  ///
  /// In id, this message translates to:
  /// **'Lihat contoh'**
  String get feedCtaSeeExample;

  /// Ajakan mengisi kata yang belum ada
  ///
  /// In id, this message translates to:
  /// **'Bantu isi'**
  String get feedCtaHelpFill;

  /// CTA tile feed welcome - buka thread sapaan
  ///
  /// In id, this message translates to:
  /// **'Sapa'**
  String get feedCtaSeeWelcome;

  /// Judul halaman detail sapaan warga baru
  ///
  /// In id, this message translates to:
  /// **'Sapaan'**
  String get welcomeDetailTitle;

  /// Petunjuk di atas thread sapaan
  ///
  /// In id, this message translates to:
  /// **'Tulis sapaan singkat buat warga yang baru bergabung.'**
  String get welcomeDetailHint;

  /// Error load header profil di detail sapaan
  ///
  /// In id, this message translates to:
  /// **'Profil tidak bisa dimuat. Coba lagi ya.'**
  String get welcomeDetailLoadFailed;

  /// Judul daftar komentar sapaan welcome
  ///
  /// In id, this message translates to:
  /// **'Sapaan'**
  String get welcomeCommentsTitle;

  /// Empty state thread sapaan
  ///
  /// In id, this message translates to:
  /// **'Belum ada sapaan. Jadi yang pertama yuk.'**
  String get welcomeCommentsEmpty;

  /// Hint composer sapaan welcome
  ///
  /// In id, this message translates to:
  /// **'Tulis sapaan...'**
  String get welcomeCommentHint;

  /// Ajakan membuka profil
  ///
  /// In id, this message translates to:
  /// **'Lihat profil'**
  String get feedCtaSeeProfile;

  /// Ajakan membuka kartu kata
  ///
  /// In id, this message translates to:
  /// **'Lihat kartu'**
  String get feedCtaSeeCard;

  /// Label jenis feed: bagikan posisi papan peringkat
  ///
  /// In id, this message translates to:
  /// **'Peringkat'**
  String get feedKindLeaderboard;

  /// CTA feed: buka papan peringkat mingguan
  ///
  /// In id, this message translates to:
  /// **'Lihat peringkat'**
  String get feedCtaSeeLeaderboard;

  /// Ajakan membuka usulan
  ///
  /// In id, this message translates to:
  /// **'Lihat usulan'**
  String get feedCtaSeeSuggestion;

  /// Ajakan membuka kata
  ///
  /// In id, this message translates to:
  /// **'Lihat kata'**
  String get feedCtaSeeWord;

  /// Ajakan membuka pengumuman
  ///
  /// In id, this message translates to:
  /// **'Baca pengumuman'**
  String get feedCtaReadAnnouncement;

  /// Ajakan membuka tempat
  ///
  /// In id, this message translates to:
  /// **'Lihat tempat'**
  String get feedCtaSeePlace;

  /// Ajakan membuka acara
  ///
  /// In id, this message translates to:
  /// **'Lihat acara'**
  String get feedCtaSeeEvent;

  /// No description provided for @feedCtaSeeKarya.
  ///
  /// In id, this message translates to:
  /// **'Lihat karya'**
  String get feedCtaSeeKarya;

  /// Ajakan membuka usaha
  ///
  /// In id, this message translates to:
  /// **'Lihat usaha'**
  String get feedCtaSeeUsaha;

  /// No description provided for @feedCtaSeeLayanan.
  ///
  /// In id, this message translates to:
  /// **'Lihat layanan'**
  String get feedCtaSeeLayanan;

  /// Ajakan membuka kuliner
  ///
  /// In id, this message translates to:
  /// **'Lihat kuliner'**
  String get feedCtaSeeCulinary;

  /// Ajakan membuka detail artikel ensiklopedia dari feed
  ///
  /// In id, this message translates to:
  /// **'Lihat artikel'**
  String get feedCtaSeeArticle;

  /// Sebutan aktor saat data aktor tidak ada
  ///
  /// In id, this message translates to:
  /// **'Warga'**
  String get feedActorFallback;

  /// Toast saat kata usulan belum ditinjau
  ///
  /// In id, this message translates to:
  /// **'Kata ini masih menunggu tinjauan verifikator'**
  String get feedPendingToast;

  /// Pesan gagal memuat feed
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat aktivitas.'**
  String get feedLoadFailed;

  /// Judul halaman pengumuman
  ///
  /// In id, this message translates to:
  /// **'Pengumuman'**
  String get announcementTitle;

  /// Pesan pengumuman sudah dihapus
  ///
  /// In id, this message translates to:
  /// **'Pengumuman tidak lagi tersedia.'**
  String get announcementGone;

  /// Judul halaman pengumuman yang dipin
  ///
  /// In id, this message translates to:
  /// **'Pengumuman Prioritas'**
  String get announcementPinnedTitle;

  /// Kondisi kosong halaman pengumuman prioritas
  ///
  /// In id, this message translates to:
  /// **'Tidak ada pengumuman yang dipin'**
  String get announcementPinnedEmpty;

  /// Pesan gagal memuat pengumuman prioritas
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat pengumuman'**
  String get announcementPinnedLoadFailed;

  /// Badge pengumuman yang dipin
  ///
  /// In id, this message translates to:
  /// **'Dipin'**
  String get announcementPinnedBadge;

  /// Badge pengumuman kedaluwarsa
  ///
  /// In id, this message translates to:
  /// **'Berakhir'**
  String get announcementExpiredBadge;

  /// Catatan pengumuman kedaluwarsa
  ///
  /// In id, this message translates to:
  /// **'Pengumuman ini sudah berakhir, tapi tetap bisa dibaca.'**
  String get announcementExpiredNote;

  /// Tombol membuka tautan pengumuman
  ///
  /// In id, this message translates to:
  /// **'Buka tautan'**
  String get announcementOpenLink;

  /// Label aksesibilitas kartu pengumuman
  ///
  /// In id, this message translates to:
  /// **'Pengumuman: {title}'**
  String announcementSemantics(String title);

  /// Label aksesibilitas kartu pengumuman kedaluwarsa
  ///
  /// In id, this message translates to:
  /// **'Pengumuman: {title}, sudah berakhir'**
  String announcementSemanticsExpired(String title);

  /// Keterangan tautan pengumuman yang dibuka di dalam aplikasi
  ///
  /// In id, this message translates to:
  /// **'{host} · buka di aplikasi'**
  String announcementInAppHost(String host);

  /// Teks skeleton judul pengumuman
  ///
  /// In id, this message translates to:
  /// **'Judul Pengumuman'**
  String get announcementSkeletonTitle;

  /// Teks skeleton isi pengumuman
  ///
  /// In id, this message translates to:
  /// **'Isi pengumuman singkat untuk skeleton'**
  String get announcementSkeletonBody;

  /// Label aksesibilitas banner pengumuman
  ///
  /// In id, this message translates to:
  /// **'Judul pengumuman prioritas'**
  String get announcementBannerSemantics;

  /// Teks skeleton cuplikan pengumuman
  ///
  /// In id, this message translates to:
  /// **'cuplikan isi pengumuman'**
  String get announcementBannerPreview;

  /// Judul menu kontribusi di tab aktivitas
  ///
  /// In id, this message translates to:
  /// **'Menu kontribusi'**
  String get feedContributeMenu;

  /// Item menu usul kata baru
  ///
  /// In id, this message translates to:
  /// **'Usul kata baru'**
  String get feedContributeNewWord;

  /// Keterangan item usul kata baru
  ///
  /// In id, this message translates to:
  /// **'Kata Sambas belum ada di kamus? Tambahkan sendiri'**
  String get feedContributeNewWordSubtitle;

  /// Menu kontribusi: tulis IPA untuk kata di kartu vote deck
  ///
  /// In id, this message translates to:
  /// **'Tulis pelafalan'**
  String get feedContributeWritePronunciation;

  /// Subtitle tile tulis pelafalan di Menu kontribusi
  ///
  /// In id, this message translates to:
  /// **'Tambah notasi IPA untuk kata di kartu nilai saat ini'**
  String get feedContributeWritePronunciationSubtitle;

  /// Menu kontribusi: rekam audio untuk kata di kartu vote deck
  ///
  /// In id, this message translates to:
  /// **'Rekam pelafalan'**
  String get feedContributeRecordPronunciation;

  /// Subtitle tile rekam pelafalan di Menu kontribusi
  ///
  /// In id, this message translates to:
  /// **'Rekam suara lemma untuk kata di kartu nilai saat ini'**
  String get feedContributeRecordPronunciationSubtitle;

  /// Toast bila Menu kontribusi tulis/rekam tanpa kartu deck aktif
  ///
  /// In id, this message translates to:
  /// **'Belum ada kartu nilai. Cari kata lewat Lengkapi kata dulu.'**
  String get voteDeckPronunciationNoCard;

  /// Item menu daftar pencarian tanpa hasil
  ///
  /// In id, this message translates to:
  /// **'Dicari warga'**
  String get feedContributeSearchMiss;

  /// Tile hub Kontribusi - feed makna belum verified
  ///
  /// In id, this message translates to:
  /// **'Periksa kata'**
  String get feedContributePeriksaKata;

  /// Subjudul di band kaca hero halaman Periksa Kata
  ///
  /// In id, this message translates to:
  /// **'Bantu pastikan makna di kamus sudah tepat.'**
  String get periksaKataHeroSubtitle;

  /// Placeholder body /periksa-kata sebelum Phase 4
  ///
  /// In id, this message translates to:
  /// **'Halaman Periksa Kata segera tersedia. Sementara ini kamu masih bisa nilai kata di kartu di bawah.'**
  String get feedPeriksaKataStubBody;

  /// Gate login halaman Periksa Kata
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk memeriksa kata'**
  String get periksaKataLoginPrompt;

  /// Hint field cari di feed/riwayat Periksa Kata
  ///
  /// In id, this message translates to:
  /// **'Cari lemma…'**
  String get periksaKataSearchHint;

  /// Empty state feed Periksa Kata tanpa query
  ///
  /// In id, this message translates to:
  /// **'Belum ada makna menunggu pengecekan'**
  String get periksaKataEmpty;

  /// Empty state setelah cari di Periksa Kata
  ///
  /// In id, this message translates to:
  /// **'Tidak ketemu lemma itu'**
  String get periksaKataSearchEmpty;

  /// Label upvote Periksa Kata
  ///
  /// In id, this message translates to:
  /// **'Sudah pas'**
  String get periksaKataAgree;

  /// Label downvote Periksa Kata
  ///
  /// In id, this message translates to:
  /// **'Perlu dicek ulang'**
  String get periksaKataDisagree;

  /// Status sesi setelah upvote di feed Periksa Kata
  ///
  /// In id, this message translates to:
  /// **'Voting kamu sudah tercatat'**
  String get periksaKataVotedAgree;

  /// Status sesi setelah downvote di feed Periksa Kata
  ///
  /// In id, this message translates to:
  /// **'Voting kamu sudah tercatat'**
  String get periksaKataVotedDisagree;

  /// Tombol skip Periksa Kata - user tidak tahu, kartu tidak muncul lagi
  ///
  /// In id, this message translates to:
  /// **'Lewati'**
  String get periksaKataSkip;

  /// Semantics tombol skip Periksa Kata
  ///
  /// In id, this message translates to:
  /// **'Lewati, saya tidak tahu'**
  String get periksaKataSkipSemantics;

  /// Hint di kartu Periksa Kata: lewati lewat swipe kiri, bukan tombol
  ///
  /// In id, this message translates to:
  /// **'Geser kiri untuk lewati'**
  String get periksaKataSkipSwipeHint;

  /// Judul halaman riwayat Periksa Kata
  ///
  /// In id, this message translates to:
  /// **'Riwayat pemeriksaan'**
  String get periksaKataHistoryTitle;

  /// Empty state riwayat Periksa Kata
  ///
  /// In id, this message translates to:
  /// **'Belum ada riwayat pemeriksaan'**
  String get periksaKataHistoryEmpty;

  /// Tab filter riwayat - semua status
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get periksaKataFilterAll;

  /// Tab filter riwayat - pending
  ///
  /// In id, this message translates to:
  /// **'Menunggu'**
  String get periksaKataFilterPending;

  /// Tab filter riwayat - verified
  ///
  /// In id, this message translates to:
  /// **'Terverifikasi'**
  String get periksaKataFilterVerified;

  /// Tab filter riwayat - rejected
  ///
  /// In id, this message translates to:
  /// **'Ditolak'**
  String get periksaKataFilterRejected;

  /// Keterangan item daftar pencarian tanpa hasil
  ///
  /// In id, this message translates to:
  /// **'Kata yang dicari warga tapi belum ketemu. Bantu isi artinya'**
  String get feedContributeSearchMissSubtitle;

  /// Item menu diskusi
  ///
  /// In id, this message translates to:
  /// **'Ruang diskusi'**
  String get feedContributeDiscussion;

  /// Keterangan item menu diskusi
  ///
  /// In id, this message translates to:
  /// **'Tanya arti atau bahas kata Sambas bareng warga'**
  String get feedContributeDiscussionSubtitle;

  /// Ajakan pada kartu vote
  ///
  /// In id, this message translates to:
  /// **'Bantu nilai agar arti kata lebih akurat'**
  String get feedVoteDeckHint;

  /// Judul panduan gestur kartu vote
  ///
  /// In id, this message translates to:
  /// **'Kartu bisa digeser untuk menilai'**
  String get feedGuideTitle;

  /// Isi panduan gestur kartu vote
  ///
  /// In id, this message translates to:
  /// **'Gunakan jari untuk menggeser kartu kata:\n• Geser kanan → \"Sudah pas\" (arti sudah benar)\n• Geser kiri → \"Perlu dicek ulang\" (arti kurang tepat)\n• Geser ke atas → \"Lewati\" (ragu / belum yakin)'**
  String get feedGuideBody;

  /// Label aksesibilitas latar panduan kontribusi
  ///
  /// In id, this message translates to:
  /// **'Panduan kontribusi'**
  String get feedGuideBarrier;

  /// Chip filter aktivitas profil publik: semua
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get profileActivityFilterAll;

  /// Chip filter aktivitas profil publik: Bekesah
  ///
  /// In id, this message translates to:
  /// **'Bekesah'**
  String get profileActivityFilterBekesah;

  /// Chip filter aktivitas profil publik: kamus
  ///
  /// In id, this message translates to:
  /// **'Kamus'**
  String get profileActivityFilterKamus;

  /// Chip filter aktivitas profil publik: eksplorasi
  ///
  /// In id, this message translates to:
  /// **'Eksplorasi'**
  String get profileActivityFilterExplore;

  /// Sub-chip eksplorasi profil: tanpa filter tipe
  ///
  /// In id, this message translates to:
  /// **'Semua eksplorasi'**
  String get profileExploreSubtypeAll;

  /// No description provided for @profileExploreSubtypePlace.
  ///
  /// In id, this message translates to:
  /// **'Wisata'**
  String get profileExploreSubtypePlace;

  /// No description provided for @profileExploreSubtypeUsaha.
  ///
  /// In id, this message translates to:
  /// **'Usaha'**
  String get profileExploreSubtypeUsaha;

  /// No description provided for @profileExploreSubtypeCuisine.
  ///
  /// In id, this message translates to:
  /// **'Kuliner'**
  String get profileExploreSubtypeCuisine;

  /// No description provided for @profileExploreSubtypeEvent.
  ///
  /// In id, this message translates to:
  /// **'Acara'**
  String get profileExploreSubtypeEvent;

  /// No description provided for @profileExploreSubtypeKarya.
  ///
  /// In id, this message translates to:
  /// **'Karya'**
  String get profileExploreSubtypeKarya;

  /// No description provided for @profileExploreSubtypeArticle.
  ///
  /// In id, this message translates to:
  /// **'Ensiklopedia'**
  String get profileExploreSubtypeArticle;

  /// No description provided for @profileExploreSubtypeTuturAdat.
  ///
  /// In id, this message translates to:
  /// **'Tutur adat'**
  String get profileExploreSubtypeTuturAdat;

  /// No description provided for @profileExploreSubtypeCommunity.
  ///
  /// In id, this message translates to:
  /// **'Komunitas'**
  String get profileExploreSubtypeCommunity;

  /// No description provided for @profileExploreSubtypePantun.
  ///
  /// In id, this message translates to:
  /// **'Pantun'**
  String get profileExploreSubtypePantun;

  /// No description provided for @profileExploreSubtypeLayanan.
  ///
  /// In id, this message translates to:
  /// **'Layanan'**
  String get profileExploreSubtypeLayanan;

  /// No description provided for @profileExploreSubtypeBejelujor.
  ///
  /// In id, this message translates to:
  /// **'Bejelujor'**
  String get profileExploreSubtypeBejelujor;

  /// Kondisi kosong aktivitas profil publik
  ///
  /// In id, this message translates to:
  /// **'Belum ada aktivitas publik.'**
  String get profileActivityEmpty;

  /// Kondisi kosong aktivitas profil publik per filter
  ///
  /// In id, this message translates to:
  /// **'Belum ada aktivitas {filter}.'**
  String profileActivityEmptyFiltered(String filter);

  /// Pesan gagal memuat aktivitas profil publik
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat aktivitas'**
  String get profileActivityLoadFailed;

  /// Judul bagian aktivitas terbaru
  ///
  /// In id, this message translates to:
  /// **'Aktivitas terbaru'**
  String get profileActivityRecent;

  /// Judul halaman potong foto profil
  ///
  /// In id, this message translates to:
  /// **'Atur foto profil'**
  String get profileCropTitle;

  /// Tombol memakai hasil potong foto
  ///
  /// In id, this message translates to:
  /// **'Pakai'**
  String get profileCropUse;

  /// Pesan gagal unggah foto profil
  ///
  /// In id, this message translates to:
  /// **'Gagal mengunggah foto profil'**
  String get profilePhotoUploadFailed;

  /// Pesan gagal hapus foto profil
  ///
  /// In id, this message translates to:
  /// **'Gagal menghapus foto profil'**
  String get profilePhotoDeleteFailed;

  /// Pesan gagal membuka pemotong foto
  ///
  /// In id, this message translates to:
  /// **'Gagal membuka pemotong foto'**
  String get profilePhotoPickerFailed;

  /// Toast setelah foto profil berhasil diganti
  ///
  /// In id, this message translates to:
  /// **'Foto profil diperbarui'**
  String get profilePhotoUpdated;

  /// Aksi mengganti foto profil
  ///
  /// In id, this message translates to:
  /// **'Ganti foto profil'**
  String get profileChangePhoto;

  /// Aksi mengubah bingkai foto profil
  ///
  /// In id, this message translates to:
  /// **'Ubah bingkai profil'**
  String get profileChangeFrame;

  /// Toast saat izin notifikasi diberikan
  ///
  /// In id, this message translates to:
  /// **'Notifikasi diizinkan'**
  String get profileAllowNotifGranted;

  /// Toast saat izin notifikasi ditolak
  ///
  /// In id, this message translates to:
  /// **'Notifikasi belum diizinkan'**
  String get profileAllowNotifPending;

  /// Judul sheet izin notifikasi dimatikan
  ///
  /// In id, this message translates to:
  /// **'Notifikasi dimatikan'**
  String get profileAllowNotifOffTitle;

  /// Penjelasan cara mengaktifkan notifikasi dari pengaturan perangkat
  ///
  /// In id, this message translates to:
  /// **'Aktifkan notifikasi SambasKu di Pengaturan perangkat agar kabar usulan tetap sampai.'**
  String get profileAllowNotifOffBody;

  /// Tombol membuka pengaturan perangkat
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get profileOpenSettings;

  /// Judul halaman edit profil
  ///
  /// In id, this message translates to:
  /// **'Edit profil'**
  String get profileEditTitle;

  /// Label kolom username
  ///
  /// In id, this message translates to:
  /// **'Username'**
  String get profileUsernameLabel;

  /// Aturan penulisan username
  ///
  /// In id, this message translates to:
  /// **'a-z, A-Z, 0-9, titik, underscore (6-30; tanpa beruntun)'**
  String get profileUsernameHint;

  /// Label saat cek username sedang jalan
  ///
  /// In id, this message translates to:
  /// **'Memeriksa ketersediaan…'**
  String get profileUsernameChecking;

  /// Label username belum dipakai
  ///
  /// In id, this message translates to:
  /// **'Username tersedia'**
  String get profileUsernameAvailable;

  /// Label username bentrok
  ///
  /// In id, this message translates to:
  /// **'Username sudah dipakai'**
  String get profileUsernameTaken;

  /// Label username reserved
  ///
  /// In id, this message translates to:
  /// **'Username tidak bisa dipakai'**
  String get profileUsernameReserved;

  /// Label username format salah
  ///
  /// In id, this message translates to:
  /// **'Username belum memenuhi aturan (6-30, a-z/A-Z/0-9/titik/underscore, tanpa beruntun)'**
  String get profileUsernameInvalid;

  /// Error saat GET username-availability gagal
  ///
  /// In id, this message translates to:
  /// **'Gagal memeriksa username'**
  String get profileUsernameCheckFailed;

  /// Label status reclaimable
  ///
  /// In id, this message translates to:
  /// **'Username lama masih bisa dikembalikan'**
  String get profileUsernameReclaimable;

  /// Pesan cooldown ganti username; when = tanggal
  ///
  /// In id, this message translates to:
  /// **'Username baru bisa diganti lagi setelah {when}'**
  String profileUsernameCooldown(String when);

  /// Tombol buka sheet riwayat
  ///
  /// In id, this message translates to:
  /// **'Riwayat username'**
  String get profileUsernameHistoryAction;

  /// Judul sheet riwayat
  ///
  /// In id, this message translates to:
  /// **'Riwayat username'**
  String get profileUsernameHistoryTitle;

  /// Subtitle sheet riwayat
  ///
  /// In id, this message translates to:
  /// **'Hanya kamu yang melihat daftar ini'**
  String get profileUsernameHistorySubtitle;

  /// Empty state riwayat
  ///
  /// In id, this message translates to:
  /// **'Belum ada perubahan username'**
  String get profileUsernameHistoryEmpty;

  /// Baris riwayat old jadi new
  ///
  /// In id, this message translates to:
  /// **'{oldUsername} jadi {newUsername}'**
  String profileUsernameHistoryRow(String oldUsername, String newUsername);

  /// Subtitle baris reclaimable
  ///
  /// In id, this message translates to:
  /// **'Masih bisa dikembalikan'**
  String get profileUsernameHistoryCanReclaim;

  /// Tombol reclaim
  ///
  /// In id, this message translates to:
  /// **'Kembalikan'**
  String get profileUsernameReclaimAction;

  /// Error load history
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat riwayat username'**
  String get profileUsernameHistoryLoadFailed;

  /// Label kolom nama tampilan
  ///
  /// In id, this message translates to:
  /// **'Nama tampilan'**
  String get profileDisplayNameLabel;

  /// Penjelasan kolom nama tampilan
  ///
  /// In id, this message translates to:
  /// **'Nama yang tampil di profil publik'**
  String get profileDisplayNameHint;

  /// Label kolom bio
  ///
  /// In id, this message translates to:
  /// **'Bio'**
  String get profileBioLabel;

  /// Penjelasan kolom bio
  ///
  /// In id, this message translates to:
  /// **'Ceritakan singkat tentangmu (opsional)'**
  String get profileBioHint;

  /// Label pilihan kecamatan
  ///
  /// In id, this message translates to:
  /// **'Kecamatan'**
  String get profileDistrictLabel;

  /// Label pilihan desa
  ///
  /// In id, this message translates to:
  /// **'Desa'**
  String get profileVillageLabel;

  /// Status saat wilayah sedang dimuat
  ///
  /// In id, this message translates to:
  /// **'Memuat wilayah...'**
  String get profileRegionLoading;

  /// Status saat wilayah gagal dimuat
  ///
  /// In id, this message translates to:
  /// **'Wilayah belum termuat'**
  String get profileRegionNotLoaded;

  /// Placeholder saat data profil kosong
  ///
  /// In id, this message translates to:
  /// **'Tidak diisi'**
  String get profileNotFilled;

  /// Pesan sukses menyimpan profil
  ///
  /// In id, this message translates to:
  /// **'Profil berhasil disimpan.'**
  String get profileSaveSuccess;

  /// Judul halaman profil publik
  ///
  /// In id, this message translates to:
  /// **'Profil'**
  String get profileViewTitle;

  /// Tombol menuju edit profil
  ///
  /// In id, this message translates to:
  /// **'Edit'**
  String get profileEditAction;

  /// Pesan profil pengguna tidak ada
  ///
  /// In id, this message translates to:
  /// **'Pengguna tidak ditemukan'**
  String get profileUserNotFound;

  /// Pesan gagal memuat profil publik
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat profil'**
  String get profileLoadFailed;

  /// Judul halaman ubah password
  ///
  /// In id, this message translates to:
  /// **'Ubah Password'**
  String get passwordChangeTitle;

  /// Toast setelah password diubah
  ///
  /// In id, this message translates to:
  /// **'Password berhasil diubah'**
  String get passwordChangeSuccess;

  /// Tombol menuju halaman masuk setelah sesi berakhir
  ///
  /// In id, this message translates to:
  /// **'Login ulang'**
  String get passwordRelogin;

  /// Label kolom password lama
  ///
  /// In id, this message translates to:
  /// **'Password Lama'**
  String get passwordOldLabel;

  /// Label kolom password baru
  ///
  /// In id, this message translates to:
  /// **'Password Baru'**
  String get passwordNewLabel;

  /// Label kolom konfirmasi password baru
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi Password Baru'**
  String get passwordConfirmNewLabel;

  /// Tombol menyimpan password
  ///
  /// In id, this message translates to:
  /// **'Simpan Password'**
  String get passwordSave;

  /// Catatan konsekuensi mengganti password
  ///
  /// In id, this message translates to:
  /// **'Setelah password diganti, semua sesi (termasuk yang ini) diakhiri dan kamu diminta login ulang dengan password baru.'**
  String get passwordChangeNote;

  /// Judul halaman buat password
  ///
  /// In id, this message translates to:
  /// **'Buat Password'**
  String get passwordCreateTitle;

  /// Judul sheet setelah password dibuat
  ///
  /// In id, this message translates to:
  /// **'Password dibuat'**
  String get passwordCreated;

  /// Penjelasan cara masuk setelah password dibuat
  ///
  /// In id, this message translates to:
  /// **'Masuk dengan {provider} dan password baru.'**
  String passwordCreatedBody(String provider);

  /// Penjelasan sebelum membuat password
  ///
  /// In id, this message translates to:
  /// **'Username kamu: {username}. Setelah password tersimpan, masuk manual menggunakan username atau email yang ditampilkan.'**
  String passwordCreateHint(String username);

  /// Judul bagian verifikasi akun
  ///
  /// In id, this message translates to:
  /// **'Buktikan akun'**
  String get passwordVerifyAccount;

  /// Pesan provider masuk tidak dikenal
  ///
  /// In id, this message translates to:
  /// **'Provider tidak dikenal.'**
  String get passwordProviderUnknown;

  /// Pesan provider masuk belum dikonfigurasi
  ///
  /// In id, this message translates to:
  /// **'Masuk dengan {provider} belum siap di perangkat ini.'**
  String passwordProviderNotReady(String provider);

  /// Kata yang harus diketik untuk konfirmasi hapus akun
  ///
  /// In id, this message translates to:
  /// **'HAPUS'**
  String get deleteAccountConfirmWord;

  /// Judul halaman hapus akun
  ///
  /// In id, this message translates to:
  /// **'Hapus akun'**
  String get deleteAccountTitle;

  /// Penjelasan data yang dihapus saat hapus akun
  ///
  /// In id, this message translates to:
  /// **'Nama, email, nomor HP, kata sandi, foto profil, sesi, dan token notifikasi akan kami hapus. Kata yang sudah tayang tetap ada, tapi tanpa namamu.'**
  String get deleteAccountBody;

  /// Label kolom kata sandi pada hapus akun
  ///
  /// In id, this message translates to:
  /// **'Kata sandi'**
  String get deleteAccountPasswordLabel;

  /// Petunjuk kolom kata sandi hapus akun
  ///
  /// In id, this message translates to:
  /// **'Kosongkan jika akun masuk lewat Google'**
  String get deleteAccountPasswordHint;

  /// Label kolom konfirmasi hapus akun
  ///
  /// In id, this message translates to:
  /// **'Ketik HAPUS'**
  String get deleteAccountTypeToConfirm;

  /// Label tombol saat akun sedang dihapus
  ///
  /// In id, this message translates to:
  /// **'Menghapus...'**
  String get deleteAccountDeleting;

  /// Judul sheet setelah akun dihapus
  ///
  /// In id, this message translates to:
  /// **'Akun dihapus'**
  String get deleteAccountDone;

  /// Error bila hapus akun Apple tanpa authorization_code
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi Sign in with Apple dulu sebelum menghapus akun.'**
  String get deleteAccountAppleReauthRequired;

  /// User batal sheet Apple saat hapus akun
  ///
  /// In id, this message translates to:
  /// **'Penghapusan dibatalkan. Sign in with Apple dibutuhkan untuk akun ini.'**
  String get deleteAccountAppleReauthCanceled;

  /// Judul halaman akun terhubung
  ///
  /// In id, this message translates to:
  /// **'Akun Terhubung'**
  String get linkedAccountsTitle;

  /// Judul bagian akun masuk
  ///
  /// In id, this message translates to:
  /// **'Masuk dengan'**
  String get linkedAccountsSignInWith;

  /// Judul konfirmasi melepas akun terhubung
  ///
  /// In id, this message translates to:
  /// **'Lepas {provider}?'**
  String linkedAccountsUnlinkTitle(String provider);

  /// Penjelasan setelah melepas akun terhubung
  ///
  /// In id, this message translates to:
  /// **'Kamu tetap bisa masuk dengan email dan password atau provider lain.'**
  String get linkedAccountsUnlinkBody;

  /// Tombol melepas akun terhubung
  ///
  /// In id, this message translates to:
  /// **'Lepas'**
  String get linkedAccountsUnlink;

  /// Keterangan tanggal akun terhubung
  ///
  /// In id, this message translates to:
  /// **'Terhubung sejak {date}'**
  String linkedAccountsLinkedSince(String date);

  /// Keterangan akun terhubung siap dipakai
  ///
  /// In id, this message translates to:
  /// **'Terhubung - bisa dipakai untuk masuk'**
  String get linkedAccountsLinkedHint;

  /// Keterangan akun belum terhubung
  ///
  /// In id, this message translates to:
  /// **'Belum terhubung'**
  String get linkedAccountsNotLinked;

  /// Keterangan status akun terhubung
  ///
  /// In id, this message translates to:
  /// **'Terhubung'**
  String get linkedAccountsLinked;

  /// Pesan sukses menambah akun terhubung
  ///
  /// In id, this message translates to:
  /// **'Berhasil ditambahkan ke akun terhubung.'**
  String get linkedAccountsAdded;

  /// Judul halaman notifikasi
  ///
  /// In id, this message translates to:
  /// **'Notifikasi'**
  String get notificationTitle;

  /// Ajakan masuk untuk melihat notifikasi
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk melihat notifikasi'**
  String get notificationLoginRequired;

  /// Semantics label lonceng header saat ada notifikasi belum dibaca (#503)
  ///
  /// In id, this message translates to:
  /// **'Notifikasi, {count} belum dibaca'**
  String notificationBellUnreadSemantics(int count);

  /// Pesan gagal memuat notifikasi
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat notifikasi'**
  String get notificationLoadFailed;

  /// Kondisi kosong daftar notifikasi
  ///
  /// In id, this message translates to:
  /// **'Belum ada notifikasi'**
  String get notificationEmpty;

  /// Penjelasan kondisi kosong notifikasi
  ///
  /// In id, this message translates to:
  /// **'Status usulan yang sudah direview akan muncul di sini.'**
  String get notificationEmptyBody;

  /// Label tombol saat menandai notifikasi
  ///
  /// In id, this message translates to:
  /// **'Menandai...'**
  String get notificationMarking;

  /// Tombol menandai semua notifikasi dibaca
  ///
  /// In id, this message translates to:
  /// **'Tandai semua telah dibaca'**
  String get notificationMarkAllRead;

  /// Aksi membuka gambar notifikasi
  ///
  /// In id, this message translates to:
  /// **'Lihat gambar'**
  String get notificationViewImage;

  /// Petunjuk gambar bisa diketuk
  ///
  /// In id, this message translates to:
  /// **'Ketuk untuk melihat gambar'**
  String get notificationTapImage;

  /// Tombol membuka tautan notifikasi
  ///
  /// In id, this message translates to:
  /// **'Buka'**
  String get notificationOpen;

  /// Aksi menyalin tautan notifikasi
  ///
  /// In id, this message translates to:
  /// **'Salin tautan'**
  String get notificationCopyLink;

  /// Toast setelah tautan disalin
  ///
  /// In id, this message translates to:
  /// **'Tautan disalin'**
  String get notificationLinkCopied;

  /// Pesan pengumuman pada notifikasi tidak ada
  ///
  /// In id, this message translates to:
  /// **'Pengumuman tidak ditemukan'**
  String get notificationAnnouncementMissing;

  /// Judul halaman komentar saya
  ///
  /// In id, this message translates to:
  /// **'Komentar'**
  String get myCommentsTitle;

  /// Ajakan masuk untuk melihat komentar
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk melihat komentar kamu'**
  String get myCommentsLoginRequired;

  /// Pesan gagal memuat komentar
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat komentar'**
  String get myCommentsLoadFailed;

  /// Kondisi kosong komentar
  ///
  /// In id, this message translates to:
  /// **'Belum ada komentar'**
  String get myCommentsEmpty;

  /// Kondisi kosong komentar per filter
  ///
  /// In id, this message translates to:
  /// **'Tidak ada komentar dengan status ini'**
  String get myCommentsEmptyFiltered;

  /// Judul halaman kontribusi saya
  ///
  /// In id, this message translates to:
  /// **'Kontribusi Saya'**
  String get myContributionsTitle;

  /// Ajakan masuk untuk melihat usulan
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk melihat usulanmu'**
  String get myContributionsLoginRequired;

  /// Pesan gagal memuat kontribusi
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat kontribusi'**
  String get myContributionsLoadFailed;

  /// Kondisi kosong daftar usulan
  ///
  /// In id, this message translates to:
  /// **'Belum ada usulan'**
  String get myContributionsEmpty;

  /// Penjelasan kondisi kosong usulan
  ///
  /// In id, this message translates to:
  /// **'Usul kata baru atau perubahan akan muncul di sini.'**
  String get myContributionsEmptyBody;

  /// Status usulan menunggu pengecekan
  ///
  /// In id, this message translates to:
  /// **'Menunggu pengecekan'**
  String get myContributionPending;

  /// Pesan usulan tidak ditemukan
  ///
  /// In id, this message translates to:
  /// **'Usulan tidak ditemukan'**
  String get myContributionNotFound;

  /// Tombol membuka kata dari usulan
  ///
  /// In id, this message translates to:
  /// **'Buka kata'**
  String get myContributionOpenWord;

  /// Label baris status usulan
  ///
  /// In id, this message translates to:
  /// **'Status'**
  String get myContributionStatus;

  /// Label baris jenis usulan
  ///
  /// In id, this message translates to:
  /// **'Jenis'**
  String get myContributionKind;

  /// Label waktu usulan dikirim
  ///
  /// In id, this message translates to:
  /// **'Dikirim'**
  String get myContributionSubmitted;

  /// Label waktu usulan ditinjau
  ///
  /// In id, this message translates to:
  /// **'Ditinjau'**
  String get myContributionReviewed;

  /// Label baris aksi usulan
  ///
  /// In id, this message translates to:
  /// **'Aksi'**
  String get myContributionAction;

  /// Label baris kode alasan
  ///
  /// In id, this message translates to:
  /// **'Kode alasan'**
  String get myContributionReasonCode;

  /// Label baris alasan perubahan
  ///
  /// In id, this message translates to:
  /// **'Alasan perubahan'**
  String get myContributionChangeReason;

  /// Label baris catatan peninjau
  ///
  /// In id, this message translates to:
  /// **'Catatan reviewer'**
  String get myContributionReviewerNote;

  /// Teks skeleton lemma usulan
  ///
  /// In id, this message translates to:
  /// **'lemma contoh usulan'**
  String get myContributionsSkeletonLemma;

  /// Teks skeleton meta usulan
  ///
  /// In id, this message translates to:
  /// **'Usul kata baru · Menunggu pengecekan · 21 Sep 2026 00:00'**
  String get myContributionsSkeletonMeta;

  /// Judul halaman vote saya
  ///
  /// In id, this message translates to:
  /// **'Vote'**
  String get myVotesTitle;

  /// Ajakan masuk untuk melihat vote
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk melihat vote kamu'**
  String get myVotesLoginRequired;

  /// Pesan gagal memuat vote
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat vote'**
  String get myVotesLoadFailed;

  /// Kondisi kosong daftar vote
  ///
  /// In id, this message translates to:
  /// **'Belum ada vote'**
  String get myVotesEmpty;

  /// Teks skeleton meta vote
  ///
  /// In id, this message translates to:
  /// **'Upvote · Kata · 21 Sep 2026 10:00'**
  String get myVotesSkeletonMeta;

  /// Judul halaman kata tersimpan
  ///
  /// In id, this message translates to:
  /// **'Bookmark'**
  String get bookmarkTitle;

  /// Ajakan masuk untuk melihat kata tersimpan
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk melihat kata tersimpan'**
  String get bookmarkLoginRequired;

  /// Pesan gagal memuat bookmark
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat bookmark'**
  String get bookmarkLoadFailed;

  /// Kondisi kosong kata tersimpan
  ///
  /// In id, this message translates to:
  /// **'Belum ada kata tersimpan.'**
  String get bookmarkEmpty;

  /// Petunjuk cara menyimpan kata
  ///
  /// In id, this message translates to:
  /// **'Tekan ikon bookmark di halaman detail kata.'**
  String get bookmarkEmptyHint;

  /// Keterangan entri kata sudah tidak ada
  ///
  /// In id, this message translates to:
  /// **'Entri tidak lagi tersedia'**
  String get bookmarkEntryGone;

  /// Aksi melepas kata dari bookmark
  ///
  /// In id, this message translates to:
  /// **'Lepas kata dari bookmark'**
  String get bookmarkRemove;

  /// Aksi menyimpan kata ke bookmark
  ///
  /// In id, this message translates to:
  /// **'Simpan kata ke bookmark'**
  String get bookmarkAdd;

  /// Tombol masuk singkat di layar yang butuh akun
  ///
  /// In id, this message translates to:
  /// **'Masuk'**
  String get commonLoginRequiredShort;

  /// Teks skeleton lemma
  ///
  /// In id, this message translates to:
  /// **'lemma contoh'**
  String get commonSkeletonLemma;

  /// Nama provider masuk Google
  ///
  /// In id, this message translates to:
  /// **'Google'**
  String get providerGoogle;

  /// Nama provider masuk Apple
  ///
  /// In id, this message translates to:
  /// **'Apple'**
  String get providerApple;

  /// Nama provider masuk Facebook
  ///
  /// In id, this message translates to:
  /// **'Facebook'**
  String get providerFacebook;

  /// Nama provider masuk GitHub
  ///
  /// In id, this message translates to:
  /// **'GitHub'**
  String get providerGithub;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Disetujui'**
  String get notificationTypeApproved;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Ditolak'**
  String get notificationTypeRejected;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Dikoreksi'**
  String get notificationTypeCorrected;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Ditarik'**
  String get notificationTypeTakenDown;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Diskusi menunggu'**
  String get notificationTypeDiscussionPending;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Diskusi disetujui'**
  String get notificationTypeDiscussionApproved;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Diskusi ditolak'**
  String get notificationTypeDiscussionRejected;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Diskusi diturunkan'**
  String get notificationTypeDiscussionTakenDown;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Balasan diskusi'**
  String get notificationTypeDiscussionReply;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Sebutan diskusi'**
  String get notificationTypeDiscussionMention;

  /// Label jenis notif sapaan welcome
  ///
  /// In id, this message translates to:
  /// **'Sapaan'**
  String get notificationTypeWelcomeComment;

  /// Label jenis notifikasi balasan Jinye
  ///
  /// In id, this message translates to:
  /// **'Balasan Jinye'**
  String get notificationTypeJinyeComment;

  /// Label jenis notifikasi reaksi (love/haha/…) pada Jinye
  ///
  /// In id, this message translates to:
  /// **'Reaksi Jinye'**
  String get notificationTypeJinyeReact;

  /// Label jenis notifikasi @mention di body Jinye OP (#513)
  ///
  /// In id, this message translates to:
  /// **'Disebut di Jinye'**
  String get notificationTypeJinyeMention;

  /// Label jenis notifikasi disebut (@mention) di chat
  ///
  /// In id, this message translates to:
  /// **'Sebutan di chat'**
  String get notificationTypeChatMention;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Balasan pantun'**
  String get notificationTypePantunReply;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Sebutan pantun'**
  String get notificationTypePantunMention;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Pengumuman'**
  String get notificationTypeCampaign;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Komentar'**
  String get notificationTypeComment;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Vote'**
  String get notificationTypeVote;

  /// Label jenis notifikasi clap artikel ensiklopedia
  ///
  /// In id, this message translates to:
  /// **'Clap'**
  String get notificationTypeClap;

  /// Label jenis notifikasi love/suka pada foto UGC
  ///
  /// In id, this message translates to:
  /// **'Suka foto'**
  String get notificationTypePhotoLove;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Contoh'**
  String get notificationTypeExample;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Pelafalan'**
  String get notificationTypeAudio;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Wisata disetujui'**
  String get notificationTypePlaceApproved;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Wisata ditolak'**
  String get notificationTypePlaceRejected;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Acara disetujui'**
  String get notificationTypeEventApproved;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Acara ditolak'**
  String get notificationTypeEventRejected;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Acara perlu revisi'**
  String get notificationTypeEventNeedsRevision;

  /// Label jenis notifikasi: pesanan Baleho disetujui
  ///
  /// In id, this message translates to:
  /// **'Baleho disetujui'**
  String get notificationTypeBalehoApproved;

  /// Label jenis notifikasi: pesanan Baleho ditolak
  ///
  /// In id, this message translates to:
  /// **'Baleho ditolak'**
  String get notificationTypeBalehoRejected;

  /// Label jenis notifikasi: Baleho H-1 akan berakhir
  ///
  /// In id, this message translates to:
  /// **'Baleho hampir berakhir'**
  String get notificationTypeBalehoEndingSoon;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Pembaruan'**
  String get notificationTypeUpdate;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Usulan disetujui contoh'**
  String get notificationSkeletonTitle;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Disetujui · 21 Sep 2026 00:00 · Usulan kata Anda'**
  String get notificationSkeletonMeta;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Tayang · cuplikan · 21 Sep 2026'**
  String get myCommentsSkeletonMeta;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Kata tidak tersedia'**
  String get myCommentsWordGone;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get myCommentsFilterAll;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Tayang'**
  String get myCommentsFilterPublished;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Diturunkan'**
  String get myCommentsFilterTakenDown;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Dihapus'**
  String get myCommentsFilterDeleted;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Usul makna'**
  String get mySubmissionKindMeaning;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Usul pengucapan'**
  String get mySubmissionKindPronunciation;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Usul gambar'**
  String get mySubmissionKindImage;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Usul audio'**
  String get mySubmissionKindAudio;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Usul contoh'**
  String get mySubmissionKindExample;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Usul perubahan'**
  String get mySubmissionKindChange;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Usul kata baru'**
  String get mySubmissionKindNewWord;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Kata'**
  String get myVoteTargetWord;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Arti'**
  String get myVoteTargetMeaning;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Contoh'**
  String get myVoteTargetExample;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Pelafalan'**
  String get myVoteTargetPronunciation;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Gambar'**
  String get myVoteTargetImage;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Komentar'**
  String get myVoteTargetComment;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Balasan diskusi'**
  String get myVoteTargetDiscussionReply;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Pertanyaan diskusi'**
  String get myVoteTargetDiscussion;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Pantun'**
  String get myVoteTargetPantun;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Balasan pantun'**
  String get myVoteTargetPantunReply;

  /// Label UI M3 (notification/komentar/usulan/vote)
  ///
  /// In id, this message translates to:
  /// **'Kata sudah dihapus'**
  String get myVoteWordGone;

  /// Pesan error data layer M3
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat jumlah notifikasi'**
  String get notificationUnreadCountFailed;

  /// Pesan error data layer M3
  ///
  /// In id, this message translates to:
  /// **'Gagal menandai notifikasi'**
  String get notificationMarkReadFailed;

  /// Pesan error data layer M3
  ///
  /// In id, this message translates to:
  /// **'Gagal menandai semua notifikasi'**
  String get notificationMarkAllReadFailed;

  /// Pesan error data layer M3
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat detail usulan'**
  String get myContributionDetailLoadFailed;

  /// Pesan error generik M3
  ///
  /// In id, this message translates to:
  /// **'Gagal mengubah bookmark'**
  String get bookmarkToggleFailed;

  /// Pesan error generik M3
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat status bookmark'**
  String get bookmarkStatusLoadFailed;

  /// Pesan error generik M3
  ///
  /// In id, this message translates to:
  /// **'Kata tidak ditemukan atau sudah dihapus'**
  String get bookmarkWordGone;

  /// Pesan error generik M3
  ///
  /// In id, this message translates to:
  /// **'Terlalu banyak permintaan. Coba lagi dalam beberapa saat.'**
  String get commonRateLimited;

  /// Pesan error generik M3
  ///
  /// In id, this message translates to:
  /// **'Sesi berakhir, silakan masuk kembali'**
  String get commonSessionExpired;

  /// Pesan error generik M3
  ///
  /// In id, this message translates to:
  /// **'Server sedang gangguan. Coba lagi dalam beberapa saat.'**
  String get commonServerError;

  /// Label status buka usaha
  ///
  /// In id, this message translates to:
  /// **'Belum ada info buka'**
  String get usahaOperationalUnknown;

  /// No description provided for @usahaOperationalOpen.
  ///
  /// In id, this message translates to:
  /// **'Buka'**
  String get usahaOperationalOpen;

  /// No description provided for @usahaOperationalTemporarilyClosed.
  ///
  /// In id, this message translates to:
  /// **'Tutup sementara'**
  String get usahaOperationalTemporarilyClosed;

  /// No description provided for @usahaOperationalPermanentlyClosed.
  ///
  /// In id, this message translates to:
  /// **'Tutup permanen'**
  String get usahaOperationalPermanentlyClosed;

  /// Jenis usaha
  ///
  /// In id, this message translates to:
  /// **'Produk'**
  String get usahaKindProduct;

  /// No description provided for @usahaKindService.
  ///
  /// In id, this message translates to:
  /// **'Jasa'**
  String get usahaKindService;

  /// No description provided for @usahaKindBoth.
  ///
  /// In id, this message translates to:
  /// **'Produk dan jasa'**
  String get usahaKindBoth;

  /// Status usulan/klaim usaha
  ///
  /// In id, this message translates to:
  /// **'Disetujui'**
  String get usahaStatusApproved;

  /// No description provided for @usahaStatusRejected.
  ///
  /// In id, this message translates to:
  /// **'Ditolak'**
  String get usahaStatusRejected;

  /// No description provided for @usahaStatusNeedsRevision.
  ///
  /// In id, this message translates to:
  /// **'Perlu revisi'**
  String get usahaStatusNeedsRevision;

  /// No description provided for @usahaStatusPending.
  ///
  /// In id, this message translates to:
  /// **'Menunggu'**
  String get usahaStatusPending;

  /// Status klaim usaha
  ///
  /// In id, this message translates to:
  /// **'Dibatalkan'**
  String get usahaClaimStatusCancelled;

  /// Jenis pengajuan usaha
  ///
  /// In id, this message translates to:
  /// **'Usulan baru'**
  String get usahaKindNew;

  /// No description provided for @usahaKindProfile.
  ///
  /// In id, this message translates to:
  /// **'Perubahan profil'**
  String get usahaKindProfile;

  /// No description provided for @usahaKindItemAdd.
  ///
  /// In id, this message translates to:
  /// **'Tambah item'**
  String get usahaKindItemAdd;

  /// No description provided for @usahaKindItemEdit.
  ///
  /// In id, this message translates to:
  /// **'Ubah item'**
  String get usahaKindItemEdit;

  /// No description provided for @usahaKindItemDelete.
  ///
  /// In id, this message translates to:
  /// **'Hapus item'**
  String get usahaKindItemDelete;

  /// No description provided for @usahaKindOperational.
  ///
  /// In id, this message translates to:
  /// **'Status buka'**
  String get usahaKindOperational;

  /// No description provided for @usahaKindArchive.
  ///
  /// In id, this message translates to:
  /// **'Minta arsip'**
  String get usahaKindArchive;

  /// No description provided for @usahaKindRestore.
  ///
  /// In id, this message translates to:
  /// **'Minta tayang'**
  String get usahaKindRestore;

  /// Alasan laporan usaha
  ///
  /// In id, this message translates to:
  /// **'Usaha sudah tutup'**
  String get usahaReportClosed;

  /// No description provided for @usahaReportWrongLocation.
  ///
  /// In id, this message translates to:
  /// **'Lokasi salah'**
  String get usahaReportWrongLocation;

  /// No description provided for @usahaReportInvalidContact.
  ///
  /// In id, this message translates to:
  /// **'Kontak tidak valid'**
  String get usahaReportInvalidContact;

  /// No description provided for @usahaReportMisleading.
  ///
  /// In id, this message translates to:
  /// **'Info menyesatkan'**
  String get usahaReportMisleading;

  /// No description provided for @usahaReportDuplicate.
  ///
  /// In id, this message translates to:
  /// **'Duplikat'**
  String get usahaReportDuplicate;

  /// No description provided for @usahaReportAbuse.
  ///
  /// In id, this message translates to:
  /// **'Penyalahgunaan'**
  String get usahaReportAbuse;

  /// Label kode alasan penolakan usaha
  ///
  /// In id, this message translates to:
  /// **'Usaha serupa sudah terdaftar'**
  String get usahaRejectDuplicate;

  /// No description provided for @usahaRejectIncomplete.
  ///
  /// In id, this message translates to:
  /// **'Informasi belum lengkap'**
  String get usahaRejectIncomplete;

  /// No description provided for @usahaRejectInvalid.
  ///
  /// In id, this message translates to:
  /// **'Data tidak valid'**
  String get usahaRejectInvalid;

  /// No description provided for @usahaRejectNotOwner.
  ///
  /// In id, this message translates to:
  /// **'Bukan pengelola sah'**
  String get usahaRejectNotOwner;

  /// No description provided for @usahaRejectStale.
  ///
  /// In id, this message translates to:
  /// **'Data sudah berubah'**
  String get usahaRejectStale;

  /// No description provided for @usahaRejectViolation.
  ///
  /// In id, this message translates to:
  /// **'Melanggar ketentuan'**
  String get usahaRejectViolation;

  /// No description provided for @usahaRejectOther.
  ///
  /// In id, this message translates to:
  /// **'Alasan lain'**
  String get usahaRejectOther;

  /// No description provided for @usahaRejectEvidenceInsufficient.
  ///
  /// In id, this message translates to:
  /// **'Bukti belum cukup'**
  String get usahaRejectEvidenceInsufficient;

  /// No description provided for @usahaRejectClaimConflict.
  ///
  /// In id, this message translates to:
  /// **'Usaha sudah diklaim orang lain'**
  String get usahaRejectClaimConflict;

  /// Fallback saat alasan penolakan kosong
  ///
  /// In id, this message translates to:
  /// **'Ditolak'**
  String get usahaRejectDefault;

  /// Pesan error upload foto usaha
  ///
  /// In id, this message translates to:
  /// **'Unggah foto gagal'**
  String get usahaUploadImageFailed;

  /// Pesan error generik simpan usaha
  ///
  /// In id, this message translates to:
  /// **'Gagal menyimpan. Coba lagi ya.'**
  String get usahaSaveFailed;

  /// Judul halaman katalog usaha
  ///
  /// In id, this message translates to:
  /// **'Usaha'**
  String get usahaTitle;

  /// Subtitle overlay hero daftar usaha
  ///
  /// In id, this message translates to:
  /// **'UMKM dan jasa lokal di Sambas'**
  String get usahaListSubtitle;

  /// Label aksesibilitas gambar hero daftar usaha
  ///
  /// In id, this message translates to:
  /// **'Ilustrasi warga berbelanja di pasar kuliner desa tropis'**
  String get usahaHeroSemantics;

  /// No description provided for @usahaSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari usaha atau jasa'**
  String get usahaSearchHint;

  /// Chip filter kategori usaha
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get usahaFilterAll;

  /// Semantics / judul aksi buka drawer filter daftar usaha
  ///
  /// In id, this message translates to:
  /// **'Filter'**
  String get usahaFilterOpen;

  /// Judul drawer filter listing usaha
  ///
  /// In id, this message translates to:
  /// **'Filter usaha'**
  String get usahaFilterTitle;

  /// Label grup filter kecamatan di drawer
  ///
  /// In id, this message translates to:
  /// **'Kecamatan'**
  String get usahaFilterKecamatan;

  /// Opsi hapus filter kecamatan di drawer
  ///
  /// In id, this message translates to:
  /// **'Semua kecamatan'**
  String get usahaFilterAllKecamatan;

  /// Tombol hapus filter aktif di listing usaha
  ///
  /// In id, this message translates to:
  /// **'Hapus filter'**
  String get usahaFilterClear;

  /// CTA bawah drawer filter listing usaha
  ///
  /// In id, this message translates to:
  /// **'Terapkan'**
  String get usahaFilterApply;

  /// Chip filter kecamatan aktif di listing usaha
  ///
  /// In id, this message translates to:
  /// **'Kecamatan: {name}'**
  String usahaFilterRegionChip(String name);

  /// Error singkat saat katalog kecamatan gagal di drawer filter
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat wilayah'**
  String get usahaFilterLoadFailed;

  /// No description provided for @usahaListEmptyQuery.
  ///
  /// In id, this message translates to:
  /// **'Belum ada usaha yang cocok'**
  String get usahaListEmptyQuery;

  /// No description provided for @usahaListEmptyRegistered.
  ///
  /// In id, this message translates to:
  /// **'Belum ada usaha terdaftar'**
  String get usahaListEmptyRegistered;

  /// No description provided for @usahaListEmptyQueryHint.
  ///
  /// In id, this message translates to:
  /// **'Coba kata lain ya.'**
  String get usahaListEmptyQueryHint;

  /// No description provided for @usahaListEmptyHint.
  ///
  /// In id, this message translates to:
  /// **'Punya usaha atau tahu usaha di sekitarmu? Boleh kamu usulkan.'**
  String get usahaListEmptyHint;

  /// No description provided for @usahaContributeAction.
  ///
  /// In id, this message translates to:
  /// **'Usulkan usaha'**
  String get usahaContributeAction;

  /// No description provided for @usahaLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat usaha'**
  String get usahaLoadFailed;

  /// No description provided for @usahaLoadFailedBody.
  ///
  /// In id, this message translates to:
  /// **'Periksa koneksi internetmu lalu coba lagi ya.'**
  String get usahaLoadFailedBody;

  /// No description provided for @usahaClaimsTitle.
  ///
  /// In id, this message translates to:
  /// **'Klaim saya'**
  String get usahaClaimsTitle;

  /// No description provided for @usahaClaimsLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat klaim. Periksa koneksi lalu coba lagi.'**
  String get usahaClaimsLoadFailed;

  /// No description provided for @usahaClaimsLoadFailedTitle.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat klaim'**
  String get usahaClaimsLoadFailedTitle;

  /// No description provided for @usahaClaimCancelTitle.
  ///
  /// In id, this message translates to:
  /// **'Batalkan klaim?'**
  String get usahaClaimCancelTitle;

  /// No description provided for @usahaClaimCancelBody.
  ///
  /// In id, this message translates to:
  /// **'Kamu bisa ajukan klaim baru kapan saja.'**
  String get usahaClaimCancelBody;

  /// No description provided for @usahaCancelAction.
  ///
  /// In id, this message translates to:
  /// **'Batalkan'**
  String get usahaCancelAction;

  /// No description provided for @usahaLeaveForNow.
  ///
  /// In id, this message translates to:
  /// **'Biarkan dulu'**
  String get usahaLeaveForNow;

  /// No description provided for @usahaNevermind.
  ///
  /// In id, this message translates to:
  /// **'Tidak jadi'**
  String get usahaNevermind;

  /// No description provided for @usahaClaimCancelFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal membatalkan'**
  String get usahaClaimCancelFailed;

  /// No description provided for @usahaClaimsLoginGate.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk melihat klaim kamu'**
  String get usahaClaimsLoginGate;

  /// No description provided for @usahaClaimsEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada klaim'**
  String get usahaClaimsEmpty;

  /// No description provided for @usahaClaimsEmptyHint.
  ///
  /// In id, this message translates to:
  /// **'Buka detail usaha lalu pilih \"Ini usaha saya\" untuk mengajukan klaim.'**
  String get usahaClaimsEmptyHint;

  /// Baris waktu pengajuan klaim/usulan
  ///
  /// In id, this message translates to:
  /// **'Diajukan {date}'**
  String usahaSubmittedAt(String date);

  /// No description provided for @usahaFormIncompleteTitle.
  ///
  /// In id, this message translates to:
  /// **'Lengkapi dulu ya'**
  String get usahaFormIncompleteTitle;

  /// No description provided for @usahaFormPickCategory.
  ///
  /// In id, this message translates to:
  /// **'Pilih kategori usaha'**
  String get usahaFormPickCategory;

  /// No description provided for @usahaFormSearchCategory.
  ///
  /// In id, this message translates to:
  /// **'Cari kategori'**
  String get usahaFormSearchCategory;

  /// No description provided for @usahaFormKind.
  ///
  /// In id, this message translates to:
  /// **'Jenis usaha'**
  String get usahaFormKind;

  /// No description provided for @usahaFormPickDistrict.
  ///
  /// In id, this message translates to:
  /// **'Pilih kecamatan'**
  String get usahaFormPickDistrict;

  /// No description provided for @usahaFormSearchDistrict.
  ///
  /// In id, this message translates to:
  /// **'Cari kecamatan'**
  String get usahaFormSearchDistrict;

  /// No description provided for @usahaFormPickVillage.
  ///
  /// In id, this message translates to:
  /// **'Pilih desa'**
  String get usahaFormPickVillage;

  /// No description provided for @usahaFormSearchVillage.
  ///
  /// In id, this message translates to:
  /// **'Cari desa'**
  String get usahaFormSearchVillage;

  /// No description provided for @usahaFormDistrictRequired.
  ///
  /// In id, this message translates to:
  /// **'Pilih kecamatan dulu ya.'**
  String get usahaFormDistrictRequired;

  /// No description provided for @usahaFormNameTooShort.
  ///
  /// In id, this message translates to:
  /// **'Nama usaha minimal 3 huruf ya.'**
  String get usahaFormNameTooShort;

  /// No description provided for @usahaFormDistrictMissing.
  ///
  /// In id, this message translates to:
  /// **'Pilih kecamatan lokasi usaha dulu.'**
  String get usahaFormDistrictMissing;

  /// No description provided for @usahaFormWaitUpload.
  ///
  /// In id, this message translates to:
  /// **'Tunggu upload foto selesai'**
  String get usahaFormWaitUpload;

  /// No description provided for @usahaFormRemoveFailedPhoto.
  ///
  /// In id, this message translates to:
  /// **'Hapus foto yang gagal diunggah dulu'**
  String get usahaFormRemoveFailedPhoto;

  /// No description provided for @usahaProposalSent.
  ///
  /// In id, this message translates to:
  /// **'Usulan terkirim'**
  String get usahaProposalSent;

  /// No description provided for @usahaProposalSentBody.
  ///
  /// In id, this message translates to:
  /// **'Admin akan meninjau dulu. Statusnya bisa kamu pantau di Usulan saya.'**
  String get usahaProposalSentBody;

  /// No description provided for @usahaSeeProposals.
  ///
  /// In id, this message translates to:
  /// **'Lihat usulan saya'**
  String get usahaSeeProposals;

  /// No description provided for @usahaBackToList.
  ///
  /// In id, this message translates to:
  /// **'Kembali ke daftar usaha'**
  String get usahaBackToList;

  /// No description provided for @usahaProposalFailed.
  ///
  /// In id, this message translates to:
  /// **'Usulan gagal'**
  String get usahaProposalFailed;

  /// No description provided for @usahaSubmitProposal.
  ///
  /// In id, this message translates to:
  /// **'Kirim usulan'**
  String get usahaSubmitProposal;

  /// No description provided for @usahaFormIntro.
  ///
  /// In id, this message translates to:
  /// **'Isi yang kamu tahu saja. Nama dan kecamatan wajib, sisanya boleh menyusul - admin bisa melengkapi.'**
  String get usahaFormIntro;

  /// No description provided for @usahaFormName.
  ///
  /// In id, this message translates to:
  /// **'Nama usaha'**
  String get usahaFormName;

  /// No description provided for @usahaFormNameHint.
  ///
  /// In id, this message translates to:
  /// **'Nama usaha atau jasa'**
  String get usahaFormNameHint;

  /// No description provided for @usahaFormDescription.
  ///
  /// In id, this message translates to:
  /// **'Deskripsi (opsional)'**
  String get usahaFormDescription;

  /// No description provided for @usahaFormDescriptionHint.
  ///
  /// In id, this message translates to:
  /// **'Apa yang dijual atau jasa yang ditawarkan'**
  String get usahaFormDescriptionHint;

  /// No description provided for @usahaFormCategory.
  ///
  /// In id, this message translates to:
  /// **'Kategori'**
  String get usahaFormCategory;

  /// No description provided for @usahaFormNotSelected.
  ///
  /// In id, this message translates to:
  /// **'Belum dipilih'**
  String get usahaFormNotSelected;

  /// No description provided for @usahaFormKindLabel.
  ///
  /// In id, this message translates to:
  /// **'Jenis'**
  String get usahaFormKindLabel;

  /// No description provided for @usahaFormDistrict.
  ///
  /// In id, this message translates to:
  /// **'Kecamatan'**
  String get usahaFormDistrict;

  /// No description provided for @usahaFormRequired.
  ///
  /// In id, this message translates to:
  /// **'Wajib dipilih'**
  String get usahaFormRequired;

  /// No description provided for @usahaFormVillage.
  ///
  /// In id, this message translates to:
  /// **'Desa (opsional)'**
  String get usahaFormVillage;

  /// No description provided for @usahaFormAddress.
  ///
  /// In id, this message translates to:
  /// **'Alamat atau petunjuk lokasi (opsional)'**
  String get usahaFormAddress;

  /// No description provided for @usahaFormAddressHint.
  ///
  /// In id, this message translates to:
  /// **'Jalan, nomor, atau patokan'**
  String get usahaFormAddressHint;

  /// No description provided for @usahaFormMapPin.
  ///
  /// In id, this message translates to:
  /// **'Tandai di peta (opsional)'**
  String get usahaFormMapPin;

  /// No description provided for @usahaFormMapPinHint.
  ///
  /// In id, this message translates to:
  /// **'Bantu pengunjung menemukan lokasi'**
  String get usahaFormMapPinHint;

  /// No description provided for @usahaFormContactSection.
  ///
  /// In id, this message translates to:
  /// **'Kontak (opsional)'**
  String get usahaFormContactSection;

  /// No description provided for @usahaFormPhone.
  ///
  /// In id, this message translates to:
  /// **'No. HP'**
  String get usahaFormPhone;

  /// No description provided for @usahaFormWebsite.
  ///
  /// In id, this message translates to:
  /// **'Website'**
  String get usahaFormWebsite;

  /// No description provided for @usahaFormSocial.
  ///
  /// In id, this message translates to:
  /// **'Media sosial'**
  String get usahaFormSocial;

  /// Hint field website di form usulan usaha
  ///
  /// In id, this message translates to:
  /// **'kompas.com atau https://...'**
  String get usahaFormWebsiteHint;

  /// Hint field media sosial di form usulan usaha
  ///
  /// In id, this message translates to:
  /// **'instagram.com/... atau https://...'**
  String get usahaFormSocialHint;

  /// Error validasi website atau social_url di form usulan usaha
  ///
  /// In id, this message translates to:
  /// **'Alamat website/sosial tidak valid. Coba domain seperti kompas.com'**
  String get usahaFormUrlInvalid;

  /// No description provided for @usahaFormClaim.
  ///
  /// In id, this message translates to:
  /// **'Ini usaha saya'**
  String get usahaFormClaim;

  /// No description provided for @usahaFormClaimBody.
  ///
  /// In id, this message translates to:
  /// **'Setelah usaha terbit, kamu bisa klaim pengelolaan lewat detail usaha dengan bukti gambar.'**
  String get usahaFormClaimBody;

  /// No description provided for @usahaLoginFirstTitle.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu ya'**
  String get usahaLoginFirstTitle;

  /// No description provided for @usahaClaimLoginBody.
  ///
  /// In id, this message translates to:
  /// **'Klaim pengelolaan butuh akun, supaya admin bisa hubungi kamu.'**
  String get usahaClaimLoginBody;

  /// No description provided for @usahaClaimSent.
  ///
  /// In id, this message translates to:
  /// **'Klaim terkirim'**
  String get usahaClaimSent;

  /// No description provided for @usahaClaimSentBody.
  ///
  /// In id, this message translates to:
  /// **'Admin akan memeriksa buktimu. Hasilnya muncul di halaman klaim.'**
  String get usahaClaimSentBody;

  /// No description provided for @usahaSeeClaims.
  ///
  /// In id, this message translates to:
  /// **'Lihat klaim saya'**
  String get usahaSeeClaims;

  /// No description provided for @usahaClaimFailed.
  ///
  /// In id, this message translates to:
  /// **'Klaim gagal'**
  String get usahaClaimFailed;

  /// No description provided for @usahaReportLoginBody.
  ///
  /// In id, this message translates to:
  /// **'Laporan butuh akun supaya kami bisa tindak lanjuti.'**
  String get usahaReportLoginBody;

  /// No description provided for @usahaReportTitle.
  ///
  /// In id, this message translates to:
  /// **'Laporkan masalah'**
  String get usahaReportTitle;

  /// No description provided for @usahaReportSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Apa yang salah dengan info usaha ini?'**
  String get usahaReportSubtitle;

  /// No description provided for @usahaReportSent.
  ///
  /// In id, this message translates to:
  /// **'Laporan terkirim'**
  String get usahaReportSent;

  /// No description provided for @usahaReportSentBody.
  ///
  /// In id, this message translates to:
  /// **'Terima kasih. Admin akan memeriksa info usaha ini.'**
  String get usahaReportSentBody;

  /// No description provided for @usahaReportFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal melapor'**
  String get usahaReportFailed;

  /// No description provided for @usahaManagedByOwner.
  ///
  /// In id, this message translates to:
  /// **'Dikelola pemilik'**
  String get usahaManagedByOwner;

  /// Label apresiasi pengelola terverifikasi di detail usaha
  ///
  /// In id, this message translates to:
  /// **'Dikelola oleh'**
  String get usahaManagedByLabel;

  /// No description provided for @usahaClosedPermanentlyTitle.
  ///
  /// In id, this message translates to:
  /// **'Usaha ini sudah tutup permanen'**
  String get usahaClosedPermanentlyTitle;

  /// No description provided for @usahaClosedPermanentlyBody.
  ///
  /// In id, this message translates to:
  /// **'Info tetap kami simpan sebagai catatan sejarah.'**
  String get usahaClosedPermanentlyBody;

  /// No description provided for @usahaCatalog.
  ///
  /// In id, this message translates to:
  /// **'Katalog'**
  String get usahaCatalog;

  /// No description provided for @usahaManageClaimBody.
  ///
  /// In id, this message translates to:
  /// **'Ajukan klaim pengelolaan ke admin'**
  String get usahaManageClaimBody;

  /// No description provided for @usahaContactPhone.
  ///
  /// In id, this message translates to:
  /// **'Telepon'**
  String get usahaContactPhone;

  /// No description provided for @usahaContactWhatsapp.
  ///
  /// In id, this message translates to:
  /// **'WhatsApp'**
  String get usahaContactWhatsapp;

  /// No description provided for @usahaContactWebsite.
  ///
  /// In id, this message translates to:
  /// **'Website'**
  String get usahaContactWebsite;

  /// No description provided for @usahaContactSocial.
  ///
  /// In id, this message translates to:
  /// **'Media sosial'**
  String get usahaContactSocial;

  /// No description provided for @usahaContactMap.
  ///
  /// In id, this message translates to:
  /// **'Peta'**
  String get usahaContactMap;

  /// No description provided for @usahaContactEmpty.
  ///
  /// In id, this message translates to:
  /// **'Kontak belum dicantumkan.'**
  String get usahaContactEmpty;

  /// Label baris kecamatan di detail usaha
  ///
  /// In id, this message translates to:
  /// **'Kecamatan'**
  String get usahaLocationDistrict;

  /// Label baris desa di detail usaha
  ///
  /// In id, this message translates to:
  /// **'Desa'**
  String get usahaLocationVillage;

  /// Label baris alamat di detail usaha
  ///
  /// In id, this message translates to:
  /// **'Alamat'**
  String get usahaLocationAddress;

  /// Aksi buka peta internal SambasKu dari detail usaha
  ///
  /// In id, this message translates to:
  /// **'Lihat di peta'**
  String get usahaActionViewOnMap;

  /// Aksi unggah foto singgah di detail usaha
  ///
  /// In id, this message translates to:
  /// **'Tambah foto'**
  String get usahaActionAddPhoto;

  /// Judul grup aksi di detail usaha
  ///
  /// In id, this message translates to:
  /// **'Aksi'**
  String get usahaActionSection;

  /// Judul toast bila usaha tanpa koordinat
  ///
  /// In id, this message translates to:
  /// **'Lokasi usaha ini belum tersedia'**
  String get usahaNoCoordinatesTitle;

  /// Isi toast bila usaha tanpa koordinat
  ///
  /// In id, this message translates to:
  /// **'Kami belum punya koordinatnya, jadi belum bisa dibuka di peta.'**
  String get usahaNoCoordinatesBody;

  /// Judul tile detail usaha bila belum ada koordinat
  ///
  /// In id, this message translates to:
  /// **'Tandai lokasi di peta'**
  String get usahaActionMarkOnMap;

  /// Subtitle tile detail usaha yang mengajak mengisi koordinat
  ///
  /// In id, this message translates to:
  /// **'Usaha ini belum punya titik. Bantu tandai koordinatnya.'**
  String get usahaActionMarkOnMapBody;

  /// Label container apresiasi pengusul di detail usaha/wisata/kuliner/acara
  ///
  /// In id, this message translates to:
  /// **'Diusulkan oleh'**
  String get usahaContributorProposedBy;

  /// Judul halaman galeri foto usaha
  ///
  /// In id, this message translates to:
  /// **'Foto usaha'**
  String get usahaPhotosTitle;

  /// Empty state galeri foto usaha
  ///
  /// In id, this message translates to:
  /// **'Belum ada foto dari pengunjung. Jadi yang pertama yuk.'**
  String get usahaPhotosEmpty;

  /// Link sisa foto di preview grid detail usaha
  ///
  /// In id, this message translates to:
  /// **'{count, plural, other{Lihat lainnya ({count} foto)}}'**
  String usahaMorePhotos(num count);

  /// Link masuk galeri penuh usaha dari detail
  ///
  /// In id, this message translates to:
  /// **'Lihat semua foto & unggah'**
  String get usahaAllPhotos;

  /// No description provided for @usahaClaimSheetTitle.
  ///
  /// In id, this message translates to:
  /// **'Klaim usaha ini'**
  String get usahaClaimSheetTitle;

  /// Body sheet klaim usaha - bukti multi-gambar ImageKit
  ///
  /// In id, this message translates to:
  /// **'Unggah bukti kepemilikan atau pengelolaan. Boleh foto toko, tangkapan layar WhatsApp, atau tangkapan layar media sosial (1 sampai 5 gambar).'**
  String get usahaClaimSheetBody;

  /// No description provided for @usahaClaimEvidence.
  ///
  /// In id, this message translates to:
  /// **'Bukti gambar'**
  String get usahaClaimEvidence;

  /// No description provided for @usahaClaimEvidenceHint.
  ///
  /// In id, this message translates to:
  /// **'Foto toko, SS WA, atau SS sosmed'**
  String get usahaClaimEvidenceHint;

  /// No description provided for @usahaClaimEvidenceShortTitle.
  ///
  /// In id, this message translates to:
  /// **'Bukti kurang'**
  String get usahaClaimEvidenceShortTitle;

  /// No description provided for @usahaClaimEvidenceShort.
  ///
  /// In id, this message translates to:
  /// **'Unggah minimal 1 bukti gambar ya.'**
  String get usahaClaimEvidenceShort;

  /// No description provided for @usahaClaimSubmit.
  ///
  /// In id, this message translates to:
  /// **'Kirim klaim'**
  String get usahaClaimSubmit;

  /// Tile aksi di detail usaha untuk koreksi data
  ///
  /// In id, this message translates to:
  /// **'Usulkan perubahan'**
  String get usahaActionSuggestEdit;

  /// Judul form usulan perubahan usaha (mode edit)
  ///
  /// In id, this message translates to:
  /// **'Usulkan perubahan'**
  String get usahaSuggestEditTitle;

  /// Intro form usulan perubahan usaha
  ///
  /// In id, this message translates to:
  /// **'Ubah yang perlu saja. Data di bawah sudah terisi dari usaha yang tayang. Admin meninjau sebelum diterapkan.'**
  String get usahaSuggestEditIntro;

  /// No description provided for @usahaSuggestEditSubmit.
  ///
  /// In id, this message translates to:
  /// **'Kirim usulan'**
  String get usahaSuggestEditSubmit;

  /// No description provided for @usahaSuggestEditSubmitting.
  ///
  /// In id, this message translates to:
  /// **'Mengirim...'**
  String get usahaSuggestEditSubmitting;

  /// No description provided for @usahaSuggestEditSent.
  ///
  /// In id, this message translates to:
  /// **'Usulan perubahan terkirim'**
  String get usahaSuggestEditSent;

  /// No description provided for @usahaSuggestEditSentBody.
  ///
  /// In id, this message translates to:
  /// **'Admin akan meninjau dulu. Statusnya bisa kamu pantau di Usulan saya.'**
  String get usahaSuggestEditSentBody;

  /// No description provided for @usahaSuggestEditFailed.
  ///
  /// In id, this message translates to:
  /// **'Usulan gagal'**
  String get usahaSuggestEditFailed;

  /// No description provided for @usahaSuggestEditLoginBody.
  ///
  /// In id, this message translates to:
  /// **'Usulan perubahan butuh akun, supaya admin bisa hubungi kamu.'**
  String get usahaSuggestEditLoginBody;

  /// No description provided for @usahaNotFound.
  ///
  /// In id, this message translates to:
  /// **'Usaha ini tidak ditemukan'**
  String get usahaNotFound;

  /// No description provided for @usahaSeeList.
  ///
  /// In id, this message translates to:
  /// **'Lihat daftar usaha'**
  String get usahaSeeList;

  /// No description provided for @usahaProposalsTitle.
  ///
  /// In id, this message translates to:
  /// **'Usulan usaha'**
  String get usahaProposalsTitle;

  /// No description provided for @usahaProposalsLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat usulan. Periksa koneksi lalu coba lagi.'**
  String get usahaProposalsLoadFailed;

  /// No description provided for @usahaProposalsLoadFailedTitle.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat usulan'**
  String get usahaProposalsLoadFailedTitle;

  /// No description provided for @usahaProposalCancelTitle.
  ///
  /// In id, this message translates to:
  /// **'Batalkan usulan?'**
  String get usahaProposalCancelTitle;

  /// No description provided for @usahaProposalCancelBody.
  ///
  /// In id, this message translates to:
  /// **'Usulan yang dibatalkan tidak bisa dikembalikan.'**
  String get usahaProposalCancelBody;

  /// No description provided for @usahaProposalsLoginGate.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk melihat usulan kamu'**
  String get usahaProposalsLoginGate;

  /// No description provided for @usahaProposalsEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada usulan'**
  String get usahaProposalsEmpty;

  /// No description provided for @usahaProposalsEmptyHint.
  ///
  /// In id, this message translates to:
  /// **'Status usulan yang sudah ditinjau akan muncul di sini.'**
  String get usahaProposalsEmptyHint;

  /// No description provided for @usahaSayaTitle.
  ///
  /// In id, this message translates to:
  /// **'Usaha saya'**
  String get usahaSayaTitle;

  /// No description provided for @usahaSayaLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat usaha kamu. Periksa koneksi lalu coba lagi.'**
  String get usahaSayaLoadFailed;

  /// Baris ringkas jumlah perubahan pending di usaha saya
  ///
  /// In id, this message translates to:
  /// **'{count} perubahan menunggu'**
  String usahaPendingChanges(String count);

  /// No description provided for @usahaManage.
  ///
  /// In id, this message translates to:
  /// **'Kelola'**
  String get usahaManage;

  /// No description provided for @usahaManagePickChange.
  ///
  /// In id, this message translates to:
  /// **'Pilih perubahan yang mau diajukan ke admin'**
  String get usahaManagePickChange;

  /// No description provided for @usahaManageOperational.
  ///
  /// In id, this message translates to:
  /// **'Ubah status buka'**
  String get usahaManageOperational;

  /// No description provided for @usahaManageItemAdd.
  ///
  /// In id, this message translates to:
  /// **'Tambah item katalog'**
  String get usahaManageItemAdd;

  /// No description provided for @usahaManageCatalog.
  ///
  /// In id, this message translates to:
  /// **'Kelola katalog'**
  String get usahaManageCatalog;

  /// No description provided for @usahaManageCatalogBody.
  ///
  /// In id, this message translates to:
  /// **'Ubah atau hapus item yang sudah ada'**
  String get usahaManageCatalogBody;

  /// No description provided for @usahaManageRestore.
  ///
  /// In id, this message translates to:
  /// **'Minta tayang lagi'**
  String get usahaManageRestore;

  /// No description provided for @usahaManageArchive.
  ///
  /// In id, this message translates to:
  /// **'Minta arsipkan'**
  String get usahaManageArchive;

  /// No description provided for @usahaManageArchiveBody.
  ///
  /// In id, this message translates to:
  /// **'Usaha disembunyikan dari daftar publik'**
  String get usahaManageArchiveBody;

  /// No description provided for @usahaCatalogPick.
  ///
  /// In id, this message translates to:
  /// **'Pilih item untuk diubah atau dihapus'**
  String get usahaCatalogPick;

  /// No description provided for @usahaCatalogEmpty.
  ///
  /// In id, this message translates to:
  /// **'Katalog masih kosong'**
  String get usahaCatalogEmpty;

  /// No description provided for @usahaChangeSent.
  ///
  /// In id, this message translates to:
  /// **'Pengajuan terkirim'**
  String get usahaChangeSent;

  /// No description provided for @usahaChangeSentBody.
  ///
  /// In id, this message translates to:
  /// **'Admin akan meninjau dulu. Statusnya muncul di Usulan saya.'**
  String get usahaChangeSentBody;

  /// No description provided for @usahaChangeFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengajukan'**
  String get usahaChangeFailed;

  /// No description provided for @usahaItemName.
  ///
  /// In id, this message translates to:
  /// **'Nama item'**
  String get usahaItemName;

  /// No description provided for @usahaItemNameHint.
  ///
  /// In id, this message translates to:
  /// **'Nama item atau layanan'**
  String get usahaItemNameHint;

  /// No description provided for @usahaItemDescription.
  ///
  /// In id, this message translates to:
  /// **'Keterangan (opsional)'**
  String get usahaItemDescription;

  /// No description provided for @usahaItemPrice.
  ///
  /// In id, this message translates to:
  /// **'Harga (opsional)'**
  String get usahaItemPrice;

  /// No description provided for @usahaItemPriceHint.
  ///
  /// In id, this message translates to:
  /// **'Mis. Rp 15.000 / mulai Rp 50.000'**
  String get usahaItemPriceHint;

  /// No description provided for @usahaItemNameShortTitle.
  ///
  /// In id, this message translates to:
  /// **'Nama kurang'**
  String get usahaItemNameShortTitle;

  /// No description provided for @usahaItemNameShort.
  ///
  /// In id, this message translates to:
  /// **'Nama item minimal 2 huruf ya.'**
  String get usahaItemNameShort;

  /// No description provided for @usahaItemSubmit.
  ///
  /// In id, this message translates to:
  /// **'Kirim ke admin'**
  String get usahaItemSubmit;

  /// No description provided for @usahaSayaLoginGate.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk mengelola usaha kamu'**
  String get usahaSayaLoginGate;

  /// No description provided for @usahaSayaEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada usaha yang kamu kelola'**
  String get usahaSayaEmpty;

  /// No description provided for @usahaSayaEmptyHint.
  ///
  /// In id, this message translates to:
  /// **'Ajukan klaim di halaman detail usaha. Setelah disetujui admin, usahamu muncul di sini.'**
  String get usahaSayaEmptyHint;

  /// No description provided for @usahaPriceUnlisted.
  ///
  /// In id, this message translates to:
  /// **'Harga belum dicantumkan'**
  String get usahaPriceUnlisted;

  /// Judul halaman usulan kuliner milik user
  ///
  /// In id, this message translates to:
  /// **'Usulan kuliner'**
  String get culinaryProposalsTitle;

  /// Judul halaman daftar tempat kuliner
  ///
  /// In id, this message translates to:
  /// **'Tempat kuliner'**
  String get culinaryPlacesTitle;

  /// No description provided for @culinaryProposalsLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat usulan. Periksa koneksi lalu coba lagi.'**
  String get culinaryProposalsLoadFailed;

  /// No description provided for @culinaryProposalsLoadFailedTitle.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat usulan'**
  String get culinaryProposalsLoadFailedTitle;

  /// No description provided for @culinaryProposalsLoginGate.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk melihat usulan kamu'**
  String get culinaryProposalsLoginGate;

  /// No description provided for @culinaryProposalsEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada usulan'**
  String get culinaryProposalsEmpty;

  /// No description provided for @culinaryProposalsEmptyHint.
  ///
  /// In id, this message translates to:
  /// **'Status usulan yang sudah ditinjau akan muncul di sini.'**
  String get culinaryProposalsEmptyHint;

  /// No description provided for @culinaryProposalsEmptyCta.
  ///
  /// In id, this message translates to:
  /// **'Usul kuliner baru'**
  String get culinaryProposalsEmptyCta;

  /// Judul sheet konfirmasi batal usulan kuliner
  ///
  /// In id, this message translates to:
  /// **'Batalkan usulan?'**
  String get culinaryProposalsCancelTitle;

  /// No description provided for @culinaryProposalsCancelBody.
  ///
  /// In id, this message translates to:
  /// **'Usulan yang dibatalkan tidak dikirim ke peninjau.'**
  String get culinaryProposalsCancelBody;

  /// No description provided for @culinaryProposalsCancelFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal membatalkan'**
  String get culinaryProposalsCancelFailed;

  /// Tombol batal usulan kuliner
  ///
  /// In id, this message translates to:
  /// **'Batalkan'**
  String get culinaryCancelAction;

  /// Jenis pengajuan kuliner
  ///
  /// In id, this message translates to:
  /// **'Usulan kuliner baru'**
  String get culinaryKindNewCuisine;

  /// No description provided for @culinaryKindNewPlace.
  ///
  /// In id, this message translates to:
  /// **'Usulan usaha baru'**
  String get culinaryKindNewPlace;

  /// No description provided for @culinaryKindCuisineEdit.
  ///
  /// In id, this message translates to:
  /// **'Perbaikan data kuliner'**
  String get culinaryKindCuisineEdit;

  /// No description provided for @culinaryKindPlaceEdit.
  ///
  /// In id, this message translates to:
  /// **'Perbaikan data usaha'**
  String get culinaryKindPlaceEdit;

  /// No description provided for @culinaryKindLink.
  ///
  /// In id, this message translates to:
  /// **'Relasi kuliner-tempat'**
  String get culinaryKindLink;

  /// No description provided for @culinaryKindOperational.
  ///
  /// In id, this message translates to:
  /// **'Status operasional usaha'**
  String get culinaryKindOperational;

  /// No description provided for @culinaryKindArchive.
  ///
  /// In id, this message translates to:
  /// **'Minta arsip'**
  String get culinaryKindArchive;

  /// No description provided for @culinaryKindRestore.
  ///
  /// In id, this message translates to:
  /// **'Minta tayang'**
  String get culinaryKindRestore;

  /// Alasan penolakan usulan kuliner
  ///
  /// In id, this message translates to:
  /// **'Sudah ada yang mirip'**
  String get culinaryRejectDuplicate;

  /// No description provided for @culinaryRejectIncomplete.
  ///
  /// In id, this message translates to:
  /// **'Data belum lengkap'**
  String get culinaryRejectIncomplete;

  /// No description provided for @culinaryRejectInvalid.
  ///
  /// In id, this message translates to:
  /// **'Data tidak valid'**
  String get culinaryRejectInvalid;

  /// No description provided for @culinaryRejectUnverifiable.
  ///
  /// In id, this message translates to:
  /// **'Belum bisa diverifikasi'**
  String get culinaryRejectUnverifiable;

  /// No description provided for @culinaryRejectAttribution.
  ///
  /// In id, this message translates to:
  /// **'Atribusi gambar belum lengkap'**
  String get culinaryRejectAttribution;

  /// No description provided for @culinaryRejectViolation.
  ///
  /// In id, this message translates to:
  /// **'Melanggar ketentuan'**
  String get culinaryRejectViolation;

  /// No description provided for @culinaryRejectStale.
  ///
  /// In id, this message translates to:
  /// **'Data dasar sudah berubah'**
  String get culinaryRejectStale;

  /// No description provided for @culinaryRejectOther.
  ///
  /// In id, this message translates to:
  /// **'Alasan lain'**
  String get culinaryRejectOther;

  /// Judul halaman kategori eksplorasi
  ///
  /// In id, this message translates to:
  /// **'Eksplorasi'**
  String get exploreHubTitle;

  /// Badge kategori belum tersedia
  ///
  /// In id, this message translates to:
  /// **'Segera hadir'**
  String get exploreComingSoon;

  /// Judul fallback bila kategori tidak dikenal
  ///
  /// In id, this message translates to:
  /// **'Kategori'**
  String get exploreCategoryFallbackTitle;

  /// Subjudul fallback kategori
  ///
  /// In id, this message translates to:
  /// **'Kategori ini belum tersedia.'**
  String get exploreCategoryUnavailable;

  /// No description provided for @exploreCategoryUnavailableBody.
  ///
  /// In id, this message translates to:
  /// **'Kami sedang menyiapkan kontennya. Balik lagi nanti ya.'**
  String get exploreCategoryUnavailableBody;

  /// No description provided for @exploreShowComingSoon.
  ///
  /// In id, this message translates to:
  /// **'Lihat yang segera hadir'**
  String get exploreShowComingSoon;

  /// No description provided for @exploreHideComingSoon.
  ///
  /// In id, this message translates to:
  /// **'Sembunyikan yang segera hadir'**
  String get exploreHideComingSoon;

  /// No description provided for @exploreCategoryWilayah.
  ///
  /// In id, this message translates to:
  /// **'Wilayah'**
  String get exploreCategoryWilayah;

  /// No description provided for @exploreCategoryWilayahSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Kecamatan dan desa di Sambas'**
  String get exploreCategoryWilayahSubtitle;

  /// No description provided for @exploreCategoryWisata.
  ///
  /// In id, this message translates to:
  /// **'Wisata'**
  String get exploreCategoryWisata;

  /// No description provided for @exploreCategoryWisataSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Destinasi di Sambas'**
  String get exploreCategoryWisataSubtitle;

  /// Subtitle overlay hero daftar wisata
  ///
  /// In id, this message translates to:
  /// **'Destinasi dan tempat menarik di Sambas'**
  String get placeListSubtitle;

  /// Label aksesibilitas gambar hero daftar wisata
  ///
  /// In id, this message translates to:
  /// **'Ilustrasi keluarga menjelajah Istana Alwatzikhoebillah di tepi sungai'**
  String get placeHeroSemantics;

  /// No description provided for @exploreCategoryKuliner.
  ///
  /// In id, this message translates to:
  /// **'Kuliner'**
  String get exploreCategoryKuliner;

  /// No description provided for @exploreCategoryKulinerSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Makanan khas Sambas'**
  String get exploreCategoryKulinerSubtitle;

  /// No description provided for @exploreCategoryUsahaSubtitle.
  ///
  /// In id, this message translates to:
  /// **'UMKM dan jasa lokal'**
  String get exploreCategoryUsahaSubtitle;

  /// No description provided for @exploreCategoryLayanan.
  ///
  /// In id, this message translates to:
  /// **'Layanan Publik'**
  String get exploreCategoryLayanan;

  /// No description provided for @exploreCategoryLayananSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Nomor ambulans dan pemadam per kecamatan'**
  String get exploreCategoryLayananSubtitle;

  /// No description provided for @layananTitle.
  ///
  /// In id, this message translates to:
  /// **'Layanan Publik'**
  String get layananTitle;

  /// Subtitle CoverHero daftar layanan publik
  ///
  /// In id, this message translates to:
  /// **'Nomor darurat dan layanan publik di Sambas'**
  String get layananListSubtitle;

  /// Semantics label CoverHero daftar layanan publik
  ///
  /// In id, this message translates to:
  /// **'Ilustrasi petugas ambulans dan pemadam membantu warga'**
  String get layananHeroSemantics;

  /// Judul drawer filter daftar layanan publik
  ///
  /// In id, this message translates to:
  /// **'Filter layanan'**
  String get layananFilterTitle;

  /// No description provided for @layananPickKecamatan.
  ///
  /// In id, this message translates to:
  /// **'Pilih kecamatan'**
  String get layananPickKecamatan;

  /// No description provided for @layananEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada nomor layanan'**
  String get layananEmpty;

  /// Hint empty state daftar layanan tanpa filter
  ///
  /// In id, this message translates to:
  /// **'Tahu nomor ambulans atau pemadam di sekitarmu? Boleh kamu usulkan.'**
  String get layananEmptyHint;

  /// Empty state saat filter kecamatan/kategori tidak ada hasil
  ///
  /// In id, this message translates to:
  /// **'Belum ada nomor yang cocok'**
  String get layananEmptyFilter;

  /// Hint empty state layanan saat ada filter aktif
  ///
  /// In id, this message translates to:
  /// **'Coba ubah filter atau usulkan nomor baru ya.'**
  String get layananEmptyFilterHint;

  /// No description provided for @layananCategoryEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada nomor'**
  String get layananCategoryEmpty;

  /// No description provided for @layananPropose.
  ///
  /// In id, this message translates to:
  /// **'Usulkan'**
  String get layananPropose;

  /// No description provided for @layananProposeEdit.
  ///
  /// In id, this message translates to:
  /// **'Usulkan perbaikan'**
  String get layananProposeEdit;

  /// No description provided for @layananCall.
  ///
  /// In id, this message translates to:
  /// **'Telepon'**
  String get layananCall;

  /// No description provided for @layananCheckedOn.
  ///
  /// In id, this message translates to:
  /// **'Dicek {date}'**
  String layananCheckedOn(String date);

  /// No description provided for @layananLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat layanan'**
  String get layananLoadFailed;

  /// No description provided for @layananNotFound.
  ///
  /// In id, this message translates to:
  /// **'Layanan tidak ditemukan'**
  String get layananNotFound;

  /// No description provided for @layananPhone.
  ///
  /// In id, this message translates to:
  /// **'Nomor telepon'**
  String get layananPhone;

  /// Label field note per nomor (shift, pos, konteks)
  ///
  /// In id, this message translates to:
  /// **'Keterangan nomor (opsional)'**
  String get layananPhoneNote;

  /// No description provided for @layananPhoneNoteHint.
  ///
  /// In id, this message translates to:
  /// **'Misal shift malam atau pos A'**
  String get layananPhoneNoteHint;

  /// CTA menambah baris nomor telepon kedua dst.
  ///
  /// In id, this message translates to:
  /// **'Tambah nomor lainnya'**
  String get layananAddPhone;

  /// No description provided for @layananRemovePhone.
  ///
  /// In id, this message translates to:
  /// **'Hapus nomor'**
  String get layananRemovePhone;

  /// No description provided for @layananPhones.
  ///
  /// In id, this message translates to:
  /// **'Nomor telepon'**
  String get layananPhones;

  /// No description provided for @layananPhoneCount.
  ///
  /// In id, this message translates to:
  /// **'{count} nomor'**
  String layananPhoneCount(int count);

  /// No description provided for @layananPickPhone.
  ///
  /// In id, this message translates to:
  /// **'Pilih nomor'**
  String get layananPickPhone;

  /// Label field logo organisasi (kamera/galeri)
  ///
  /// In id, this message translates to:
  /// **'Logo (opsional)'**
  String get layananLogo;

  /// Placeholder tile kategori sebelum user memilih
  ///
  /// In id, this message translates to:
  /// **'Pilih kategori'**
  String get layananPickCategory;

  /// Toast saat submit sementara logo masih diunggah
  ///
  /// In id, this message translates to:
  /// **'Tunggu upload logo selesai'**
  String get layananWaitUpload;

  /// Toast saat ada slot logo gagal upload
  ///
  /// In id, this message translates to:
  /// **'Hapus logo yang gagal diunggah dulu'**
  String get layananRemoveFailedLogo;

  /// Error upload logo layanan ke CDN
  ///
  /// In id, this message translates to:
  /// **'Gagal mengunggah logo'**
  String get layananUploadImageFailed;

  /// No description provided for @layananKecamatan.
  ///
  /// In id, this message translates to:
  /// **'Kecamatan'**
  String get layananKecamatan;

  /// No description provided for @layananAddress.
  ///
  /// In id, this message translates to:
  /// **'Alamat (opsional)'**
  String get layananAddress;

  /// No description provided for @layananNote.
  ///
  /// In id, this message translates to:
  /// **'Catatan (opsional)'**
  String get layananNote;

  /// No description provided for @layananWhatsapp.
  ///
  /// In id, this message translates to:
  /// **'WhatsApp'**
  String get layananWhatsapp;

  /// No description provided for @layananMap.
  ///
  /// In id, this message translates to:
  /// **'Buka peta'**
  String get layananMap;

  /// No description provided for @layananName.
  ///
  /// In id, this message translates to:
  /// **'Nama instansi'**
  String get layananName;

  /// No description provided for @layananCategory.
  ///
  /// In id, this message translates to:
  /// **'Kategori'**
  String get layananCategory;

  /// Pesan saat master kategori layanan gagal dimuat (chip filter)
  ///
  /// In id, this message translates to:
  /// **'Kategori belum bisa dimuat. Coba buka lagi nanti.'**
  String get layananCategoriesFailed;

  /// No description provided for @layananFormInvalid.
  ///
  /// In id, this message translates to:
  /// **'Kategori, nama, minimal satu nomor, dan kecamatan wajib diisi'**
  String get layananFormInvalid;

  /// No description provided for @layananSending.
  ///
  /// In id, this message translates to:
  /// **'Mengirim...'**
  String get layananSending;

  /// No description provided for @layananSubmit.
  ///
  /// In id, this message translates to:
  /// **'Kirim usulan'**
  String get layananSubmit;

  /// No description provided for @layananMyProposals.
  ///
  /// In id, this message translates to:
  /// **'Usulan saya'**
  String get layananMyProposals;

  /// No description provided for @layananProposalsEmpty.
  ///
  /// In id, this message translates to:
  /// **'Kamu belum punya usulan'**
  String get layananProposalsEmpty;

  /// No description provided for @layananStatusPending.
  ///
  /// In id, this message translates to:
  /// **'Menunggu tinjauan'**
  String get layananStatusPending;

  /// No description provided for @layananStatusRevision.
  ///
  /// In id, this message translates to:
  /// **'Perlu perbaikan'**
  String get layananStatusRevision;

  /// No description provided for @layananStatusApproved.
  ///
  /// In id, this message translates to:
  /// **'Sudah tayang'**
  String get layananStatusApproved;

  /// No description provided for @layananStatusRejected.
  ///
  /// In id, this message translates to:
  /// **'Ditolak'**
  String get layananStatusRejected;

  /// Judul kategori Karya di hub Eksplorasi
  ///
  /// In id, this message translates to:
  /// **'Karya'**
  String get exploreCategoryKarya;

  /// Subjudul kategori Karya di hub Eksplorasi
  ///
  /// In id, this message translates to:
  /// **'Musik dan film berbau Sambas'**
  String get exploreCategoryKaryaSubtitle;

  /// No description provided for @karyaTitle.
  ///
  /// In id, this message translates to:
  /// **'Karya'**
  String get karyaTitle;

  /// Subtitle CoverHero daftar karya
  ///
  /// In id, this message translates to:
  /// **'Musik, film, dan buku dari Sambas'**
  String get karyaListSubtitle;

  /// Semantics label CoverHero daftar karya
  ///
  /// In id, this message translates to:
  /// **'Ilustrasi warga berkarya musik, film, dan digital di rumah tradisional'**
  String get karyaHeroSemantics;

  /// No description provided for @karyaLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat karya'**
  String get karyaLoadFailed;

  /// No description provided for @karyaNotFound.
  ///
  /// In id, this message translates to:
  /// **'Karya tidak ditemukan'**
  String get karyaNotFound;

  /// No description provided for @karyaEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada karya'**
  String get karyaEmpty;

  /// No description provided for @karyaEmptyHint.
  ///
  /// In id, this message translates to:
  /// **'Tahu lagu, film, atau buku Sambas? Kamu bisa usulkan.'**
  String get karyaEmptyHint;

  /// No description provided for @karyaEmptyFilter.
  ///
  /// In id, this message translates to:
  /// **'Belum ada karya yang cocok'**
  String get karyaEmptyFilter;

  /// No description provided for @karyaEmptyFilterHint.
  ///
  /// In id, this message translates to:
  /// **'Coba ubah filter atau cari dengan kata lain ya.'**
  String get karyaEmptyFilterHint;

  /// No description provided for @karyaSearchPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Cari judul karya...'**
  String get karyaSearchPlaceholder;

  /// No description provided for @karyaKindMusic.
  ///
  /// In id, this message translates to:
  /// **'Musik'**
  String get karyaKindMusic;

  /// No description provided for @karyaKindFilm.
  ///
  /// In id, this message translates to:
  /// **'Film'**
  String get karyaKindFilm;

  /// Label jenis karya buku (filter/list/detail)
  ///
  /// In id, this message translates to:
  /// **'Buku'**
  String get karyaKindBook;

  /// No description provided for @karyaYear.
  ///
  /// In id, this message translates to:
  /// **'Tahun'**
  String get karyaYear;

  /// No description provided for @karyaYearLabel.
  ///
  /// In id, this message translates to:
  /// **'Tahun {year}'**
  String karyaYearLabel(int year);

  /// No description provided for @karyaCredits.
  ///
  /// In id, this message translates to:
  /// **'Kredit'**
  String get karyaCredits;

  /// No description provided for @karyaAccess.
  ///
  /// In id, this message translates to:
  /// **'Akses karya'**
  String get karyaAccess;

  /// No description provided for @karyaAccessEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada tautan akses'**
  String get karyaAccessEmpty;

  /// No description provided for @karyaAccessKindListen.
  ///
  /// In id, this message translates to:
  /// **'Dengarkan'**
  String get karyaAccessKindListen;

  /// No description provided for @karyaAccessKindWatch.
  ///
  /// In id, this message translates to:
  /// **'Tonton'**
  String get karyaAccessKindWatch;

  /// Label kind access_links trailer (film saja)
  ///
  /// In id, this message translates to:
  /// **'Trailer'**
  String get karyaAccessKindTrailer;

  /// No description provided for @karyaAccessKindBuy.
  ///
  /// In id, this message translates to:
  /// **'Beli'**
  String get karyaAccessKindBuy;

  /// No description provided for @karyaAccessKindRead.
  ///
  /// In id, this message translates to:
  /// **'Baca'**
  String get karyaAccessKindRead;

  /// No description provided for @karyaAccessKindStream.
  ///
  /// In id, this message translates to:
  /// **'Streaming'**
  String get karyaAccessKindStream;

  /// No description provided for @karyaAccessKindOfficial.
  ///
  /// In id, this message translates to:
  /// **'Situs resmi'**
  String get karyaAccessKindOfficial;

  /// No description provided for @karyaAccessKindOther.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get karyaAccessKindOther;

  /// No description provided for @karyaContribute.
  ///
  /// In id, this message translates to:
  /// **'Usulkan karya'**
  String get karyaContribute;

  /// CTA / judul form usul karya musik (cepat)
  ///
  /// In id, this message translates to:
  /// **'Usul lagu'**
  String get karyaContributeMusic;

  /// CTA / judul form usul karya film (cepat)
  ///
  /// In id, this message translates to:
  /// **'Usul film'**
  String get karyaContributeFilm;

  /// CTA / judul form usul karya buku (cepat)
  ///
  /// In id, this message translates to:
  /// **'Usul buku'**
  String get karyaContributeBook;

  /// Judul sheet pilih jenis usulan karya
  ///
  /// In id, this message translates to:
  /// **'Usulkan karya apa?'**
  String get karyaContributePickTitle;

  /// Subjudul sheet pilih jenis usulan karya
  ///
  /// In id, this message translates to:
  /// **'Pilih musik, film, atau buku. Tahun dan kaitan Sambas dilengkapi saat tinjauan.'**
  String get karyaContributePickSubtitle;

  /// Petunjuk form usul karya cepat
  ///
  /// In id, this message translates to:
  /// **'Unggah cover kalau ada, isi judul, pilih nama kreator, lalu tautan dengar, tonton, atau baca kalau kamu punya. Tim melengkapi sisanya sebelum tayang.'**
  String get karyaFormQuickHint;

  /// Intro form usulan perbaikan karya
  ///
  /// In id, this message translates to:
  /// **'Ubah data yang salah atau kurang. Tim meninjau usulanmu sebelum perubahan tayang di katalog.'**
  String get karyaFormEditHint;

  /// CTA unggah cover lagu saat belum ada file (legacy key)
  ///
  /// In id, this message translates to:
  /// **'Tambah cover'**
  String get karyaFormUploadCoverMusic;

  /// CTA unggah poster film saat belum ada file (legacy key)
  ///
  /// In id, this message translates to:
  /// **'Tambah poster'**
  String get karyaFormUploadCoverFilm;

  /// CTA dashed di detail/form saat lagu belum punya cover
  ///
  /// In id, this message translates to:
  /// **'Tambah cover'**
  String get karyaCoverCtaAddMusic;

  /// CTA poster film kosong di detail/form
  ///
  /// In id, this message translates to:
  /// **'Tambah poster'**
  String get karyaCoverCtaAddFilm;

  /// CTA cover buku kosong di detail/form
  ///
  /// In id, this message translates to:
  /// **'Tambah cover'**
  String get karyaCoverCtaAddBook;

  /// Judul halaman khusus unggah cover/poster karya
  ///
  /// In id, this message translates to:
  /// **'Usulkan sampul'**
  String get karyaCoverPageTitle;

  /// Hint body halaman cover-only
  ///
  /// In id, this message translates to:
  /// **'Pilih gambar dulu, lalu kirim usulan. Verifikator akan meninjau sebelum tayang.'**
  String get karyaCoverPageHint;

  /// Error sheet bila submit cover-only tanpa gambar siap
  ///
  /// In id, this message translates to:
  /// **'Pilih cover atau poster dulu ya'**
  String get karyaCoverSubmitNeedImage;

  /// Hint section tautan akses di form edit
  ///
  /// In id, this message translates to:
  /// **'Link tempat orang dengar, tonton, atau beli karya ini (https).'**
  String get karyaFormAccessSectionHint;

  /// Hint section kaitan Sambas di form edit
  ///
  /// In id, this message translates to:
  /// **'Opsional - hubungan karya dengan bahasa, tempat, atau budaya Sambas.'**
  String get karyaFormSambasSectionHint;

  /// Judul section kaitan Sambas di form edit
  ///
  /// In id, this message translates to:
  /// **'Kaitan dengan Sambas (opsional)'**
  String get karyaSambasSectionOptional;

  /// No description provided for @karyaFormTitleHintMusic.
  ///
  /// In id, this message translates to:
  /// **'Judul lagu'**
  String get karyaFormTitleHintMusic;

  /// No description provided for @karyaFormTitleHintFilm.
  ///
  /// In id, this message translates to:
  /// **'Judul film'**
  String get karyaFormTitleHintFilm;

  /// Hint field judul form usul buku
  ///
  /// In id, this message translates to:
  /// **'Judul buku'**
  String get karyaFormTitleHintBook;

  /// No description provided for @karyaFormCreditNameMusic.
  ///
  /// In id, this message translates to:
  /// **'Nama penyanyi'**
  String get karyaFormCreditNameMusic;

  /// Label field rumah produksi / channel form cepat film
  ///
  /// In id, this message translates to:
  /// **'Rumah produksi / channel'**
  String get karyaFormCreditNameFilm;

  /// Label field penulis form cepat buku
  ///
  /// In id, this message translates to:
  /// **'Nama penulis'**
  String get karyaFormCreditNameBook;

  /// No description provided for @karyaFormCreditNameHintMusic.
  ///
  /// In id, this message translates to:
  /// **'Pilih dari daftar, atau buat nama baru di sheet'**
  String get karyaFormCreditNameHintMusic;

  /// Hint field kreator form cepat film
  ///
  /// In id, this message translates to:
  /// **'Channel, rumah produksi, pembuat, atau nama orang - pilih dari daftar atau buat baru'**
  String get karyaFormCreditNameHintFilm;

  /// No description provided for @karyaFormCreditNameRequired.
  ///
  /// In id, this message translates to:
  /// **'Nama kreator minimal 2 karakter'**
  String get karyaFormCreditNameRequired;

  /// Subtitle tile saran kreator di form usul
  ///
  /// In id, this message translates to:
  /// **'Pilih kreator ini'**
  String get karyaFormKreatorSuggestPick;

  /// Judul bottom sheet pilih kreator usul karya (#418)
  ///
  /// In id, this message translates to:
  /// **'Pilih kreator'**
  String get karyaKreatorSheetTitle;

  /// Intro short sheet pilih kreator
  ///
  /// In id, this message translates to:
  /// **'Pilih dari daftar, atau ketik nama baru.'**
  String get karyaKreatorSheetIntro;

  /// Hint field cari di sheet kreator
  ///
  /// In id, this message translates to:
  /// **'Cari kreator…'**
  String get karyaKreatorSheetHint;

  /// Empty state hasil filter kreator
  ///
  /// In id, this message translates to:
  /// **'Tidak ada kreator yang cocok.'**
  String get karyaKreatorSheetEmpty;

  /// Error load daftar kreator di sheet
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat daftar kreator. Coba lagi.'**
  String get karyaKreatorSheetError;

  /// Jumlah hasil list kreator di sheet
  ///
  /// In id, this message translates to:
  /// **'{count} kreator'**
  String karyaKreatorSheetCount(int count);

  /// CTA pakai nama ketikan sebagai kreator baru
  ///
  /// In id, this message translates to:
  /// **'Pakai \"{name}\" sebagai kreator baru'**
  String karyaKreatorSheetUseNew(String name);

  /// Tombol buka sheet bila belum pilih kreator
  ///
  /// In id, this message translates to:
  /// **'Pilih nama'**
  String get karyaKreatorFieldPick;

  /// Label field album (musik) di form usul/edit karya (#496)
  ///
  /// In id, this message translates to:
  /// **'Album'**
  String get karyaFormAlbum;

  /// Placeholder tile album bila belum dipilih
  ///
  /// In id, this message translates to:
  /// **'Pilih album (opsional)'**
  String get karyaFormAlbumPick;

  /// Judul bottom sheet pilih album musik
  ///
  /// In id, this message translates to:
  /// **'Pilih album'**
  String get karyaAlbumSheetTitle;

  /// Intro sheet pilih album
  ///
  /// In id, this message translates to:
  /// **'Pilih dari album kreator yang terlibat, atau ketik judul baru.'**
  String get karyaAlbumSheetIntro;

  /// Hint field cari/ketik di sheet album
  ///
  /// In id, this message translates to:
  /// **'Cari atau ketik judul album'**
  String get karyaAlbumSheetHint;

  /// Empty state sheet album
  ///
  /// In id, this message translates to:
  /// **'Belum ada album dari kreator ini. Ketik judul untuk membuat album baru.'**
  String get karyaAlbumSheetEmpty;

  /// Error load saran album di sheet
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat album. Kamu tetap bisa mengetik judul baru.'**
  String get karyaAlbumSheetError;

  /// CTA pakai teks ketikan sebagai album baru
  ///
  /// In id, this message translates to:
  /// **'Buat album \"{title}\"'**
  String karyaAlbumSheetUseNew(String title);

  /// Tombol kosongkan album di sheet
  ///
  /// In id, this message translates to:
  /// **'Hapus album'**
  String get karyaAlbumSheetClear;

  /// Bagian meta detail lagu: nama album
  ///
  /// In id, this message translates to:
  /// **'Album {title}'**
  String karyaMusicAlbumMeta(String title);

  /// Judul grup lagu per album di profil kreator
  ///
  /// In id, this message translates to:
  /// **'Album: {title}'**
  String kreatorAlbumHeading(String title);

  /// Tombol buka sheet ulang untuk ganti kreator
  ///
  /// In id, this message translates to:
  /// **'Ganti'**
  String get karyaKreatorFieldChange;

  /// No description provided for @karyaContributeSubmit.
  ///
  /// In id, this message translates to:
  /// **'Kirim usulan'**
  String get karyaContributeSubmit;

  /// No description provided for @karyaContributeBusy.
  ///
  /// In id, this message translates to:
  /// **'Mengirim...'**
  String get karyaContributeBusy;

  /// No description provided for @karyaProposeSuccess.
  ///
  /// In id, this message translates to:
  /// **'Usulan karya kamu sudah dikirim'**
  String get karyaProposeSuccess;

  /// No description provided for @karyaProposeEdit.
  ///
  /// In id, this message translates to:
  /// **'Usulkan perbaikan'**
  String get karyaProposeEdit;

  /// No description provided for @karyaProposeAccessLink.
  ///
  /// In id, this message translates to:
  /// **'Usulkan tautan akses'**
  String get karyaProposeAccessLink;

  /// No description provided for @karyaProposalsTitle.
  ///
  /// In id, this message translates to:
  /// **'Usulan karya saya'**
  String get karyaProposalsTitle;

  /// No description provided for @karyaProposalsEmpty.
  ///
  /// In id, this message translates to:
  /// **'Kamu belum punya usulan karya'**
  String get karyaProposalsEmpty;

  /// No description provided for @karyaProposalKindNew.
  ///
  /// In id, this message translates to:
  /// **'Usulan karya baru'**
  String get karyaProposalKindNew;

  /// No description provided for @karyaProposalKindEdit.
  ///
  /// In id, this message translates to:
  /// **'Perbaikan data karya'**
  String get karyaProposalKindEdit;

  /// No description provided for @karyaProposalKindExcerpt.
  ///
  /// In id, this message translates to:
  /// **'Usulan cuplikan'**
  String get karyaProposalKindExcerpt;

  /// No description provided for @karyaStatusPending.
  ///
  /// In id, this message translates to:
  /// **'Menunggu tinjauan'**
  String get karyaStatusPending;

  /// No description provided for @karyaStatusRevision.
  ///
  /// In id, this message translates to:
  /// **'Perlu perbaikan'**
  String get karyaStatusRevision;

  /// No description provided for @karyaStatusApproved.
  ///
  /// In id, this message translates to:
  /// **'Sudah tayang'**
  String get karyaStatusApproved;

  /// No description provided for @karyaStatusRejected.
  ///
  /// In id, this message translates to:
  /// **'Ditolak'**
  String get karyaStatusRejected;

  /// No description provided for @karyaSambasSection.
  ///
  /// In id, this message translates to:
  /// **'Kaitan dengan Sambas'**
  String get karyaSambasSection;

  /// No description provided for @karyaSambasEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada catatan kaitan'**
  String get karyaSambasEmpty;

  /// No description provided for @karyaSambasType.
  ///
  /// In id, this message translates to:
  /// **'Jenis kaitan'**
  String get karyaSambasType;

  /// No description provided for @karyaSambasNote.
  ///
  /// In id, this message translates to:
  /// **'Catatan kaitan'**
  String get karyaSambasNote;

  /// No description provided for @karyaSambasNoteHint.
  ///
  /// In id, this message translates to:
  /// **'Singkat saja, misal asal kreator atau temanya'**
  String get karyaSambasNoteHint;

  /// No description provided for @karyaSambasTypeCreatorOrigin.
  ///
  /// In id, this message translates to:
  /// **'Asal kreator'**
  String get karyaSambasTypeCreatorOrigin;

  /// No description provided for @karyaSambasTypeLanguage.
  ///
  /// In id, this message translates to:
  /// **'Bahasa'**
  String get karyaSambasTypeLanguage;

  /// No description provided for @karyaSambasTypeLocation.
  ///
  /// In id, this message translates to:
  /// **'Lokasi'**
  String get karyaSambasTypeLocation;

  /// No description provided for @karyaSambasTypeTheme.
  ///
  /// In id, this message translates to:
  /// **'Tema'**
  String get karyaSambasTypeTheme;

  /// No description provided for @karyaSambasTypeOther.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get karyaSambasTypeOther;

  /// Judul bottom sheet filter daftar karya
  ///
  /// In id, this message translates to:
  /// **'Filter karya'**
  String get karyaFilterTitle;

  /// No description provided for @karyaFilterApply.
  ///
  /// In id, this message translates to:
  /// **'Terapkan'**
  String get karyaFilterApply;

  /// No description provided for @karyaFilterReset.
  ///
  /// In id, this message translates to:
  /// **'Atur ulang'**
  String get karyaFilterReset;

  /// No description provided for @karyaFilterYear.
  ///
  /// In id, this message translates to:
  /// **'Tahun'**
  String get karyaFilterYear;

  /// No description provided for @karyaFilterYearHint.
  ///
  /// In id, this message translates to:
  /// **'Contoh 2019'**
  String get karyaFilterYearHint;

  /// No description provided for @karyaFilterLanguage.
  ///
  /// In id, this message translates to:
  /// **'Bahasa'**
  String get karyaFilterLanguage;

  /// No description provided for @karyaFilterLanguageHint.
  ///
  /// In id, this message translates to:
  /// **'Contoh sbs atau id'**
  String get karyaFilterLanguageHint;

  /// No description provided for @karyaFilterSambasType.
  ///
  /// In id, this message translates to:
  /// **'Jenis kaitan Sambas'**
  String get karyaFilterSambasType;

  /// No description provided for @karyaFilterSambasAll.
  ///
  /// In id, this message translates to:
  /// **'Semua kaitan'**
  String get karyaFilterSambasAll;

  /// Judul blok relasi di detail karya
  ///
  /// In id, this message translates to:
  /// **'Terkait'**
  String get karyaRelatedSection;

  /// No description provided for @karyaRelatedKindPlace.
  ///
  /// In id, this message translates to:
  /// **'Tempat'**
  String get karyaRelatedKindPlace;

  /// No description provided for @karyaRelatedKindWord.
  ///
  /// In id, this message translates to:
  /// **'Kata'**
  String get karyaRelatedKindWord;

  /// No description provided for @karyaRelatedKindArticle.
  ///
  /// In id, this message translates to:
  /// **'Artikel'**
  String get karyaRelatedKindArticle;

  /// No description provided for @karyaRelatedKindEvent.
  ///
  /// In id, this message translates to:
  /// **'Acara'**
  String get karyaRelatedKindEvent;

  /// No description provided for @karyaRelatedKindUsaha.
  ///
  /// In id, this message translates to:
  /// **'Usaha'**
  String get karyaRelatedKindUsaha;

  /// No description provided for @karyaRelatedKindKreator.
  ///
  /// In id, this message translates to:
  /// **'Kreator'**
  String get karyaRelatedKindKreator;

  /// No description provided for @karyaRelatedKindKarya.
  ///
  /// In id, this message translates to:
  /// **'Karya'**
  String get karyaRelatedKindKarya;

  /// No description provided for @karyaExcerptSection.
  ///
  /// In id, this message translates to:
  /// **'Cuplikan'**
  String get karyaExcerptSection;

  /// Empty state blok cuplikan di detail karya
  ///
  /// In id, this message translates to:
  /// **'Belum ada cuplikan yang tayang'**
  String get karyaExcerptEmpty;

  /// No description provided for @karyaExcerptEndLabel.
  ///
  /// In id, this message translates to:
  /// **'Label akhir (opsional)'**
  String get karyaExcerptEndLabel;

  /// No description provided for @karyaExcerptEndLabelHint.
  ///
  /// In id, this message translates to:
  /// **'Misal bait 2 atau menit 01:35'**
  String get karyaExcerptEndLabelHint;

  /// No description provided for @karyaExcerptFairQuoteTooLong.
  ///
  /// In id, this message translates to:
  /// **'Cuplikan wajar maksimal 4 baris atau 500 karakter. Kurangi teks atau pilih status hak yang cocok.'**
  String get karyaExcerptFairQuoteTooLong;

  /// No description provided for @karyaExcerptFullRequiresA2.
  ///
  /// In id, this message translates to:
  /// **'Teks sepanjang ini hanya boleh dengan status ada izin, berlisensi, atau domain publik'**
  String get karyaExcerptFullRequiresA2;

  /// Petunjuk batas fair quote vs A2 di form cuplikan
  ///
  /// In id, this message translates to:
  /// **'Cuplikan fair quote maksimal 4 baris atau 500 karakter. Teks lebih panjang hanya kalau haknya jelas (izin, lisensi, atau domain publik) plus catatan hak.'**
  String get karyaExcerptHint;

  /// No description provided for @karyaExcerptKind.
  ///
  /// In id, this message translates to:
  /// **'Jenis cuplikan'**
  String get karyaExcerptKind;

  /// No description provided for @karyaExcerptKindBookQuote.
  ///
  /// In id, this message translates to:
  /// **'Kutipan buku'**
  String get karyaExcerptKindBookQuote;

  /// No description provided for @karyaExcerptKindDialogue.
  ///
  /// In id, this message translates to:
  /// **'Dialog'**
  String get karyaExcerptKindDialogue;

  /// No description provided for @karyaExcerptKindLyrics.
  ///
  /// In id, this message translates to:
  /// **'Lirik'**
  String get karyaExcerptKindLyrics;

  /// No description provided for @karyaExcerptKindOther.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get karyaExcerptKindOther;

  /// No description provided for @karyaExcerptRights.
  ///
  /// In id, this message translates to:
  /// **'Status hak'**
  String get karyaExcerptRights;

  /// No description provided for @karyaExcerptRightsFairQuote.
  ///
  /// In id, this message translates to:
  /// **'Cuplikan wajar'**
  String get karyaExcerptRightsFairQuote;

  /// No description provided for @karyaExcerptRightsLicensed.
  ///
  /// In id, this message translates to:
  /// **'Berlisensi'**
  String get karyaExcerptRightsLicensed;

  /// No description provided for @karyaExcerptRightsNote.
  ///
  /// In id, this message translates to:
  /// **'Catatan hak (opsional)'**
  String get karyaExcerptRightsNote;

  /// No description provided for @karyaExcerptRightsNoteHint.
  ///
  /// In id, this message translates to:
  /// **'Opsional - jelaskan izin atau sumber lisensinya'**
  String get karyaExcerptRightsNoteHint;

  /// No description provided for @karyaExcerptRightsNoteRequired.
  ///
  /// In id, this message translates to:
  /// **'Catatan hak wajib diisi untuk teks berizin/lisensi/domain publik'**
  String get karyaExcerptRightsNoteRequired;

  /// No description provided for @karyaExcerptRightsPermission.
  ///
  /// In id, this message translates to:
  /// **'Ada izin'**
  String get karyaExcerptRightsPermission;

  /// No description provided for @karyaExcerptRightsPublicDomain.
  ///
  /// In id, this message translates to:
  /// **'Domain publik'**
  String get karyaExcerptRightsPublicDomain;

  /// No description provided for @karyaExcerptRightsUnknown.
  ///
  /// In id, this message translates to:
  /// **'Pilih status hak yang jelas dulu'**
  String get karyaExcerptRightsUnknown;

  /// No description provided for @karyaExcerptSourceUrl.
  ///
  /// In id, this message translates to:
  /// **'URL sumber (opsional)'**
  String get karyaExcerptSourceUrl;

  /// No description provided for @karyaExcerptSourceUrlHint.
  ///
  /// In id, this message translates to:
  /// **'Tautan sumber asli (https)'**
  String get karyaExcerptSourceUrlHint;

  /// No description provided for @karyaExcerptSourceUrlInvalid.
  ///
  /// In id, this message translates to:
  /// **'URL sumber tidak valid. Pakai https yang lengkap ya.'**
  String get karyaExcerptSourceUrlInvalid;

  /// No description provided for @karyaExcerptStartLabel.
  ///
  /// In id, this message translates to:
  /// **'Label awal (opsional)'**
  String get karyaExcerptStartLabel;

  /// No description provided for @karyaExcerptStartLabelHint.
  ///
  /// In id, this message translates to:
  /// **'Misal bait 1 atau menit 01:20'**
  String get karyaExcerptStartLabelHint;

  /// No description provided for @karyaExcerptText.
  ///
  /// In id, this message translates to:
  /// **'Teks cuplikan'**
  String get karyaExcerptText;

  /// No description provided for @karyaExcerptTextHint.
  ///
  /// In id, this message translates to:
  /// **'Tempel lirik atau dialog yang mau diusulkan'**
  String get karyaExcerptTextHint;

  /// No description provided for @karyaExcerptTextRequired.
  ///
  /// In id, this message translates to:
  /// **'Teks cuplikan wajib diisi'**
  String get karyaExcerptTextRequired;

  /// CTA usul lirik/dialog dari detail karya
  ///
  /// In id, this message translates to:
  /// **'Usulkan cuplikan'**
  String get karyaProposeExcerpt;

  /// Judul section di detail lemma untuk cuplikan karya
  ///
  /// In id, this message translates to:
  /// **'Muncul di karya'**
  String get karyaAppearsInWordTitle;

  /// Tile di detail karya untuk menaut lemma ke cuplikan
  ///
  /// In id, this message translates to:
  /// **'Tautkan lemma'**
  String get karyaLemmaLinkAction;

  /// Toast sukses taut lemma karya
  ///
  /// In id, this message translates to:
  /// **'Lemma ditautkan'**
  String get karyaLemmaLinkSuccess;

  /// Error umum saat taut lemma karya
  ///
  /// In id, this message translates to:
  /// **'Gagal menautkan lemma'**
  String get karyaLemmaLinkFailed;

  /// Lemma dipilih tapi tidak ada di cuplikan (case-insensitive)
  ///
  /// In id, this message translates to:
  /// **'Lemma tidak ditemukan di teks cuplikan'**
  String get karyaLemmaLinkNotFoundInText;

  /// Sheet saat guest mengetuk taut lemma
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk menautkan lemma'**
  String get karyaLemmaLinkLoginFirst;

  /// No description provided for @karyaFormInvalid.
  ///
  /// In id, this message translates to:
  /// **'Judul dan nama kreator wajib diisi'**
  String get karyaFormInvalid;

  /// No description provided for @karyaFormKindRequired.
  ///
  /// In id, this message translates to:
  /// **'Pilih jenis karya dulu'**
  String get karyaFormKindRequired;

  /// No description provided for @karyaFormTitleRequired.
  ///
  /// In id, this message translates to:
  /// **'Judul karya minimal 2 karakter'**
  String get karyaFormTitleRequired;

  /// No description provided for @karyaFormYearInvalid.
  ///
  /// In id, this message translates to:
  /// **'Isi tahun rilis yang valid (1800-2100)'**
  String get karyaFormYearInvalid;

  /// No description provided for @karyaFormSambasRequired.
  ///
  /// In id, this message translates to:
  /// **'Minimal satu kaitan dengan Sambas wajib diisi'**
  String get karyaFormSambasRequired;

  /// No description provided for @karyaFormCreditRequired.
  ///
  /// In id, this message translates to:
  /// **'Minimal satu kredit (nama + peran) wajib diisi'**
  String get karyaFormCreditRequired;

  /// No description provided for @karyaFormCreditVocalRequired.
  ///
  /// In id, this message translates to:
  /// **'Untuk musik, minimal satu kredit dengan peran Penyanyi'**
  String get karyaFormCreditVocalRequired;

  /// No description provided for @karyaFormCreditFilmRequired.
  ///
  /// In id, this message translates to:
  /// **'Untuk film, minimal satu kredit wajib diisi'**
  String get karyaFormCreditFilmRequired;

  /// No description provided for @karyaFormCreditHintMusic.
  ///
  /// In id, this message translates to:
  /// **'Pilih penyanyi utama. Kamu bisa tambah musisi lain.'**
  String get karyaFormCreditHintMusic;

  /// No description provided for @karyaFormCreditHintFilm.
  ///
  /// In id, this message translates to:
  /// **'Tambah sutradara, pemain, atau tim produksi yang relevan.'**
  String get karyaFormCreditHintFilm;

  /// Hint kredit di form edit buku
  ///
  /// In id, this message translates to:
  /// **'Tambah penulis, penerjemah, atau penerbit yang relevan.'**
  String get karyaFormCreditHintBook;

  /// Label role kredit buku: author
  ///
  /// In id, this message translates to:
  /// **'Penulis'**
  String get karyaCreditRoleAuthor;

  /// Label role kredit buku: translator
  ///
  /// In id, this message translates to:
  /// **'Penerjemah'**
  String get karyaCreditRoleTranslator;

  /// Label role kredit buku: editor
  ///
  /// In id, this message translates to:
  /// **'Editor'**
  String get karyaCreditRoleEditor;

  /// Label role kredit buku: illustrator
  ///
  /// In id, this message translates to:
  /// **'Ilustrator'**
  String get karyaCreditRoleIllustrator;

  /// Label role kredit buku: publisher
  ///
  /// In id, this message translates to:
  /// **'Penerbit'**
  String get karyaCreditRolePublisher;

  /// Judul fallback halaman profil kreator
  ///
  /// In id, this message translates to:
  /// **'Kreator'**
  String get kreatorTitle;

  /// No description provided for @kreatorLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat profil kreator'**
  String get kreatorLoadFailed;

  /// No description provided for @kreatorNotFound.
  ///
  /// In id, this message translates to:
  /// **'Profil kreator tidak ditemukan'**
  String get kreatorNotFound;

  /// No description provided for @kreatorKindPerson.
  ///
  /// In id, this message translates to:
  /// **'Orang'**
  String get kreatorKindPerson;

  /// No description provided for @kreatorKindGroup.
  ///
  /// In id, this message translates to:
  /// **'Grup'**
  String get kreatorKindGroup;

  /// No description provided for @kreatorBioEmpty.
  ///
  /// In id, this message translates to:
  /// **'Bio belum diisi. Data bisa dilengkapi nanti.'**
  String get kreatorBioEmpty;

  /// No description provided for @kreatorLinks.
  ///
  /// In id, this message translates to:
  /// **'Tautan'**
  String get kreatorLinks;

  /// No description provided for @kreatorKaryaSection.
  ///
  /// In id, this message translates to:
  /// **'Karya'**
  String get kreatorKaryaSection;

  /// No description provided for @kreatorKaryaEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada karya yang terhubung ke profil ini'**
  String get kreatorKaryaEmpty;

  /// No description provided for @kreatorProposeKarya.
  ///
  /// In id, this message translates to:
  /// **'Usulkan karya'**
  String get kreatorProposeKarya;

  /// No description provided for @kreatorClaimAction.
  ///
  /// In id, this message translates to:
  /// **'Klaim profil ini'**
  String get kreatorClaimAction;

  /// No description provided for @kreatorClaimActionHint.
  ///
  /// In id, this message translates to:
  /// **'Kalau ini kamu atau grupmu, kirim bukti singkat'**
  String get kreatorClaimActionHint;

  /// No description provided for @kreatorClaimTitle.
  ///
  /// In id, this message translates to:
  /// **'Klaim profil kreator'**
  String get kreatorClaimTitle;

  /// No description provided for @kreatorClaimSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Tim akan meninjau dulu. Bukti tidak ditampilkan ke publik.'**
  String get kreatorClaimSubtitle;

  /// No description provided for @kreatorClaimProof.
  ///
  /// In id, this message translates to:
  /// **'Catatan bukti'**
  String get kreatorClaimProof;

  /// No description provided for @kreatorClaimProofHint.
  ///
  /// In id, this message translates to:
  /// **'Misal akun resmi, tautan, atau penjelasan singkat'**
  String get kreatorClaimProofHint;

  /// No description provided for @kreatorClaimProofShort.
  ///
  /// In id, this message translates to:
  /// **'Catatan bukti minimal 8 karakter'**
  String get kreatorClaimProofShort;

  /// No description provided for @kreatorClaimSubmit.
  ///
  /// In id, this message translates to:
  /// **'Kirim klaim'**
  String get kreatorClaimSubmit;

  /// No description provided for @kreatorClaimSuccess.
  ///
  /// In id, this message translates to:
  /// **'Klaim kamu sudah dikirim'**
  String get kreatorClaimSuccess;

  /// No description provided for @karyaFormKind.
  ///
  /// In id, this message translates to:
  /// **'Jenis karya'**
  String get karyaFormKind;

  /// No description provided for @karyaFormPickKind.
  ///
  /// In id, this message translates to:
  /// **'Pilih jenis'**
  String get karyaFormPickKind;

  /// No description provided for @karyaFormTitle.
  ///
  /// In id, this message translates to:
  /// **'Judul'**
  String get karyaFormTitle;

  /// No description provided for @karyaFormTitleHint.
  ///
  /// In id, this message translates to:
  /// **'Judul lagu atau film'**
  String get karyaFormTitleHint;

  /// No description provided for @karyaFormYearHint.
  ///
  /// In id, this message translates to:
  /// **'Contoh 2019'**
  String get karyaFormYearHint;

  /// Semantics / aksi hapus satu baris kaitan Sambas di form edit karya
  ///
  /// In id, this message translates to:
  /// **'Hapus kaitan Sambas'**
  String get karyaFormRemoveSambas;

  /// Semantics / aksi hapus satu baris kredit di form edit karya
  ///
  /// In id, this message translates to:
  /// **'Hapus kredit'**
  String get karyaFormRemoveCredit;

  /// Semantics / aksi hapus satu baris tautan akses di form edit karya
  ///
  /// In id, this message translates to:
  /// **'Hapus tautan akses'**
  String get karyaFormRemoveAccess;

  /// No description provided for @karyaFormAddSambas.
  ///
  /// In id, this message translates to:
  /// **'Tambah kaitan Sambas'**
  String get karyaFormAddSambas;

  /// No description provided for @karyaFormCreditRole.
  ///
  /// In id, this message translates to:
  /// **'Peran'**
  String get karyaFormCreditRole;

  /// No description provided for @karyaFormCreditName.
  ///
  /// In id, this message translates to:
  /// **'Nama'**
  String get karyaFormCreditName;

  /// No description provided for @karyaFormCreditNameHint.
  ///
  /// In id, this message translates to:
  /// **'Nama orang atau grup'**
  String get karyaFormCreditNameHint;

  /// No description provided for @karyaFormAddCredit.
  ///
  /// In id, this message translates to:
  /// **'Tambah kredit'**
  String get karyaFormAddCredit;

  /// No description provided for @karyaFormAccessKind.
  ///
  /// In id, this message translates to:
  /// **'Jenis tautan'**
  String get karyaFormAccessKind;

  /// No description provided for @karyaFormAccessLabel.
  ///
  /// In id, this message translates to:
  /// **'Label tombol'**
  String get karyaFormAccessLabel;

  /// No description provided for @karyaFormAccessLabelHint.
  ///
  /// In id, this message translates to:
  /// **'Misal Dengarkan di Spotify'**
  String get karyaFormAccessLabelHint;

  /// No description provided for @karyaFormAccessUrl.
  ///
  /// In id, this message translates to:
  /// **'URL'**
  String get karyaFormAccessUrl;

  /// No description provided for @karyaFormAccessUrlHint.
  ///
  /// In id, this message translates to:
  /// **'Tautan sumber asli (https)'**
  String get karyaFormAccessUrlHint;

  /// Label field upload cover lagu di form usulan karya
  ///
  /// In id, this message translates to:
  /// **'Cover lagu'**
  String get karyaFormCoverMusic;

  /// Label field upload poster film di form usulan karya
  ///
  /// In id, this message translates to:
  /// **'Poster film'**
  String get karyaFormCoverFilm;

  /// Hint upload cover lagu
  ///
  /// In id, this message translates to:
  /// **'Opsional - kotak 1:1, tampil di daftar dan detail lagu'**
  String get karyaFormCoverHintMusic;

  /// Hint upload poster film
  ///
  /// In id, this message translates to:
  /// **'Opsional - poster 2:3, tampil di daftar dan detail film'**
  String get karyaFormCoverHintFilm;

  /// Hint upload cover buku
  ///
  /// In id, this message translates to:
  /// **'Opsional - cover 2:3, tampil di daftar dan detail buku'**
  String get karyaFormCoverHintBook;

  /// Label field URL trailer di form usul film
  ///
  /// In id, this message translates to:
  /// **'URL trailer'**
  String get karyaFormTrailerUrl;

  /// Hint field URL trailer film
  ///
  /// In id, this message translates to:
  /// **'Opsional - tautan https trailer (YouTube, dll)'**
  String get karyaFormTrailerUrlHint;

  /// Label field tautan dengar di form usul lagu
  ///
  /// In id, this message translates to:
  /// **'Tautan dengar'**
  String get karyaFormListenUrl;

  /// Hint field tautan dengar form cepat musik
  ///
  /// In id, this message translates to:
  /// **'Opsional - tautan https tempat mendengar (Spotify, YouTube, dll)'**
  String get karyaFormListenUrlHint;

  /// Label field tautan tonton di form usul film
  ///
  /// In id, this message translates to:
  /// **'Tautan tonton'**
  String get karyaFormWatchUrl;

  /// Hint field tautan tonton form cepat film
  ///
  /// In id, this message translates to:
  /// **'Opsional - tautan https tempat menonton, bukan trailer'**
  String get karyaFormWatchUrlHint;

  /// Label field tautan baca di form usul buku
  ///
  /// In id, this message translates to:
  /// **'Tautan baca'**
  String get karyaFormReadUrl;

  /// Hint field tautan baca form cepat buku
  ///
  /// In id, this message translates to:
  /// **'Opsional - tautan https tempat membaca (perpustakaan digital, dll)'**
  String get karyaFormReadUrlHint;

  /// Label field tautan beli di form usul buku
  ///
  /// In id, this message translates to:
  /// **'Tautan beli'**
  String get karyaFormBuyUrl;

  /// Hint field tautan beli form cepat buku
  ///
  /// In id, this message translates to:
  /// **'Opsional - tautan https toko atau marketplace'**
  String get karyaFormBuyUrlHint;

  /// Picker Baca atau Beli untuk tautan primer buku
  ///
  /// In id, this message translates to:
  /// **'Jenis tautan'**
  String get karyaFormBookAccessKind;

  /// Error saat URL dengar, tonton, atau trailer di form karya tidak valid
  ///
  /// In id, this message translates to:
  /// **'Tautan tidak valid. Coba domain seperti youtube.com'**
  String get karyaFormAccessUrlInvalid;

  /// Toast saat cover masih diunggah
  ///
  /// In id, this message translates to:
  /// **'Tunggu upload cover selesai'**
  String get karyaFormWaitUpload;

  /// Toast saat cover gagal upload masih ada di form
  ///
  /// In id, this message translates to:
  /// **'Hapus cover yang gagal diunggah dulu'**
  String get karyaFormRemoveFailedPhoto;

  /// No description provided for @karyaFormAddAccess.
  ///
  /// In id, this message translates to:
  /// **'Tambah tautan akses'**
  String get karyaFormAddAccess;

  /// No description provided for @karyaCreditRoleVocal.
  ///
  /// In id, this message translates to:
  /// **'Penyanyi'**
  String get karyaCreditRoleVocal;

  /// No description provided for @karyaCreditRoleFeat.
  ///
  /// In id, this message translates to:
  /// **'Feat'**
  String get karyaCreditRoleFeat;

  /// No description provided for @karyaCreditRoleSongwriter.
  ///
  /// In id, this message translates to:
  /// **'Penulis lagu'**
  String get karyaCreditRoleSongwriter;

  /// No description provided for @karyaCreditRoleComposer.
  ///
  /// In id, this message translates to:
  /// **'Komposer'**
  String get karyaCreditRoleComposer;

  /// No description provided for @karyaCreditRoleProducer.
  ///
  /// In id, this message translates to:
  /// **'Produser'**
  String get karyaCreditRoleProducer;

  /// No description provided for @karyaCreditRoleArranger.
  ///
  /// In id, this message translates to:
  /// **'Aransemen'**
  String get karyaCreditRoleArranger;

  /// No description provided for @karyaCreditRoleBandMember.
  ///
  /// In id, this message translates to:
  /// **'Anggota band'**
  String get karyaCreditRoleBandMember;

  /// No description provided for @karyaCreditRoleDirector.
  ///
  /// In id, this message translates to:
  /// **'Sutradara'**
  String get karyaCreditRoleDirector;

  /// No description provided for @karyaCreditRoleCast.
  ///
  /// In id, this message translates to:
  /// **'Pemeran'**
  String get karyaCreditRoleCast;

  /// No description provided for @karyaCreditRoleWriter.
  ///
  /// In id, this message translates to:
  /// **'Penulis skenario'**
  String get karyaCreditRoleWriter;

  /// No description provided for @karyaCreditRoleCinematographer.
  ///
  /// In id, this message translates to:
  /// **'Sinema'**
  String get karyaCreditRoleCinematographer;

  /// No description provided for @karyaCreditRoleOther.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get karyaCreditRoleOther;

  /// Jenis rilis musik: single
  ///
  /// In id, this message translates to:
  /// **'Single'**
  String get karyaMusicReleaseSingle;

  /// Jenis rilis musik: trek album
  ///
  /// In id, this message translates to:
  /// **'Lagu album'**
  String get karyaMusicReleaseAlbumTrack;

  /// Jenis rilis musik selain single/album
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get karyaMusicReleaseOther;

  /// Badge bahwa lagu adalah cover
  ///
  /// In id, this message translates to:
  /// **'Cover'**
  String get karyaMusicIsCoverBadge;

  /// Empty state saat karya musik tanpa tautan akses
  ///
  /// In id, this message translates to:
  /// **'Belum ada tautan dengar'**
  String get karyaMusicListenEmpty;

  /// Label field pilih tipe film di form usul/edit karya
  ///
  /// In id, this message translates to:
  /// **'Jenis film'**
  String get karyaFormFilmType;

  /// Placeholder tile jenis film belum dipilih
  ///
  /// In id, this message translates to:
  /// **'Pilih jenis film'**
  String get karyaFormFilmTypePick;

  /// Jenis film: feature (film panjang / feature)
  ///
  /// In id, this message translates to:
  /// **'Film'**
  String get karyaFilmTypeFeature;

  /// Jenis film: short
  ///
  /// In id, this message translates to:
  /// **'Film pendek'**
  String get karyaFilmTypeShort;

  /// Jenis film: documentary
  ///
  /// In id, this message translates to:
  /// **'Dokumenter'**
  String get karyaFilmTypeDocumentary;

  /// Jenis film selain feature/short/dokumenter
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get karyaFilmTypeOther;

  /// Durasi film dalam menit
  ///
  /// In id, this message translates to:
  /// **'{minutes} mnt'**
  String karyaFilmRuntimeMinutes(int minutes);

  /// Empty state saat karya film tanpa tautan akses
  ///
  /// In id, this message translates to:
  /// **'Belum ada tautan tonton'**
  String get karyaFilmWatchEmpty;

  /// Label field pilih tipe buku di form usul/edit karya
  ///
  /// In id, this message translates to:
  /// **'Jenis buku'**
  String get karyaFormBookType;

  /// Placeholder tile jenis buku belum dipilih
  ///
  /// In id, this message translates to:
  /// **'Pilih jenis buku'**
  String get karyaFormBookTypePick;

  /// Jenis buku: novel
  ///
  /// In id, this message translates to:
  /// **'Novel'**
  String get karyaBookTypeNovel;

  /// Jenis buku: poetry
  ///
  /// In id, this message translates to:
  /// **'Puisi'**
  String get karyaBookTypePoetry;

  /// Jenis buku: short_story
  ///
  /// In id, this message translates to:
  /// **'Cerpen'**
  String get karyaBookTypeShortStory;

  /// Jenis buku: nonfiction
  ///
  /// In id, this message translates to:
  /// **'Nonfiksi'**
  String get karyaBookTypeNonfiction;

  /// Jenis buku selain novel/puisi/cerpen/nonfiksi
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get karyaBookTypeOther;

  /// Empty state saat karya buku tanpa tautan akses stage
  ///
  /// In id, this message translates to:
  /// **'Belum ada tautan baca atau beli'**
  String get karyaBookAccessEmpty;

  /// No description provided for @exploreCategoryAcara.
  ///
  /// In id, this message translates to:
  /// **'Acara'**
  String get exploreCategoryAcara;

  /// No description provided for @exploreCategoryAcaraSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Festival, pameran, dan kegiatan'**
  String get exploreCategoryAcaraSubtitle;

  /// Judul kategori Eksplorasi untuk feed pantun
  ///
  /// In id, this message translates to:
  /// **'Pantun'**
  String get exploreCategoryPantun;

  /// Subjudul kategori Pantun di hub Eksplorasi
  ///
  /// In id, this message translates to:
  /// **'Berbalas pantun bersama warga Sambas'**
  String get exploreCategoryPantunSubtitle;

  /// No description provided for @exploreCategoryPermainan.
  ///
  /// In id, this message translates to:
  /// **'Permainan'**
  String get exploreCategoryPermainan;

  /// Subjudul hub Permainan setelah Pantun dipisah
  ///
  /// In id, this message translates to:
  /// **'Teka-teki dan permainan Sambas'**
  String get exploreCategoryPermainanSubtitle;

  /// No description provided for @exploreCategoryEnsiklopedia.
  ///
  /// In id, this message translates to:
  /// **'Ensiklopedia'**
  String get exploreCategoryEnsiklopedia;

  /// No description provided for @exploreCategoryEnsiklopediaSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Sejarah, kisah, karya, dan tradisi'**
  String get exploreCategoryEnsiklopediaSubtitle;

  /// Nama game tebak kata harian di hub Permainan
  ///
  /// In id, this message translates to:
  /// **'Tujuman'**
  String get tujumanTitle;

  /// Subtitle baris Tujuman di daftar permainan
  ///
  /// In id, this message translates to:
  /// **'Tebak kata Melayu Sambas hari ini'**
  String get tujumanListSubtitle;

  /// Tagline layar Tujuman
  ///
  /// In id, this message translates to:
  /// **'Isi petak, tebak kata hari ini.'**
  String get tujumanTagline;

  /// Judul header mode latihan Tujuman
  ///
  /// In id, this message translates to:
  /// **'Latihan'**
  String get tujumanPracticeTitle;

  /// Label kartu petunjuk arti
  ///
  /// In id, this message translates to:
  /// **'Petunjuk'**
  String get tujumanClueLabel;

  /// Judul bottom sheet isi petunjuk Tujuman
  ///
  /// In id, this message translates to:
  /// **'Petunjuk'**
  String get tujumanClueSheetTitle;

  /// Semantics tap kartu petunjuk Tujuman
  ///
  /// In id, this message translates to:
  /// **'Lihat petunjuk lengkap'**
  String get tujumanClueOpenSemantics;

  /// Semantics tombol backspace letter pad Tujuman
  ///
  /// In id, this message translates to:
  /// **'Hapus huruf'**
  String get tujumanPadBackspaceSemantics;

  /// Tombol Cara main di samping Kirim tebakan (letter pad Tujuman)
  ///
  /// In id, this message translates to:
  /// **'Cara main'**
  String get tujumanHowToCta;

  /// Judul bottom sheet cara bermain Tujuman
  ///
  /// In id, this message translates to:
  /// **'Cara bermain'**
  String get tujumanHowToTitle;

  /// Langkah 1 cara bermain Tujuman
  ///
  /// In id, this message translates to:
  /// **'Baca petunjuk, lalu tebak kata Melayu Sambas yang dimaksud.'**
  String get tujumanHowToStepClue;

  /// Langkah 2 cara bermain Tujuman
  ///
  /// In id, this message translates to:
  /// **'Jumlah petak sama dengan jumlah huruf jawaban.'**
  String get tujumanHowToStepTiles;

  /// Langkah 3 cara bermain Tujuman
  ///
  /// In id, this message translates to:
  /// **'Ketik huruf di pad, lalu tekan Kirim tebakan.'**
  String get tujumanHowToStepType;

  /// Langkah 4 cara bermain Tujuman
  ///
  /// In id, this message translates to:
  /// **'Kamu punya 6 nyawa. Tebakan salah yang valid memakan 1 nyawa. Kata di luar kamus, panjang tidak cocok, atau tebakan ulang tidak memakan nyawa.'**
  String get tujumanHowToStepLives;

  /// Langkah 5 cara bermain Tujuman
  ///
  /// In id, this message translates to:
  /// **'Kata harian ganti tiap hari dan tiap pemain bisa dapat kata yang berbeda. Mode latihan tidak memengaruhi streak.'**
  String get tujumanHowToStepDaily;

  /// Judul bagian keterangan warna di sheet cara bermain Tujuman
  ///
  /// In id, this message translates to:
  /// **'Arti warna'**
  String get tujumanHowToColorsTitle;

  /// Keterangan petak hijau Tujuman
  ///
  /// In id, this message translates to:
  /// **'Hijau: huruf benar dan posisinya tepat.'**
  String get tujumanHowToColorCorrect;

  /// Keterangan petak kuning Tujuman
  ///
  /// In id, this message translates to:
  /// **'Kuning: huruf ada di kata, tapi posisinya belum tepat.'**
  String get tujumanHowToColorPresent;

  /// Keterangan petak abu Tujuman
  ///
  /// In id, this message translates to:
  /// **'Abu: huruf tidak ada di kata.'**
  String get tujumanHowToColorAbsent;

  /// Catatan warna pad di sheet cara bermain Tujuman
  ///
  /// In id, this message translates to:
  /// **'Warna yang sama juga muncul di tombol pad.'**
  String get tujumanHowToPadNote;

  /// Judul contoh tebakan di sheet cara bermain Tujuman
  ///
  /// In id, this message translates to:
  /// **'Contoh'**
  String get tujumanHowToExampleTitle;

  /// Keterangan contoh tebakan di sheet cara bermain Tujuman
  ///
  /// In id, this message translates to:
  /// **'Jawaban BATU, tebakan BUKA.'**
  String get tujumanHowToExampleCaption;

  /// Tombol tutup sheet cara bermain Tujuman
  ///
  /// In id, this message translates to:
  /// **'Mengerti'**
  String get tujumanHowToClose;

  /// Placeholder input tebakan
  ///
  /// In id, this message translates to:
  /// **'Tebak kata kamus'**
  String get tujumanGuessHint;

  /// Tombol kirim tebakan di footer
  ///
  /// In id, this message translates to:
  /// **'Kirim tebakan'**
  String get tujumanSubmitCta;

  /// Label footer saat submit tebakan
  ///
  /// In id, this message translates to:
  /// **'Mengirim...'**
  String get tujumanSubmitting;

  /// Teks sisa nyawa
  ///
  /// In id, this message translates to:
  /// **'Sisa nyawa: {count}'**
  String tujumanLivesRemaining(int count);

  /// Label streak lokal harian
  ///
  /// In id, this message translates to:
  /// **'Streak: {count} hari'**
  String tujumanStreakLabel(int count);

  /// Toast tebakan bukan lemma
  ///
  /// In id, this message translates to:
  /// **'Kata belum ada di kamus'**
  String get tujumanToastNotInDict;

  /// Toast panjang tebakan salah
  ///
  /// In id, this message translates to:
  /// **'Panjang huruf tidak cocok'**
  String get tujumanToastWrongLength;

  /// Toast duplikat tebakan
  ///
  /// In id, this message translates to:
  /// **'Kamu sudah pernah menebak kata itu'**
  String get tujumanToastAlreadyGuessed;

  /// Toast tebakan variant: arahkan ke lemma kamus
  ///
  /// In id, this message translates to:
  /// **'Kurang tepat, kamu bisa coba {lemma}?'**
  String tujumanToastVariantOf(String lemma);

  /// Empty state when daily puzzle pool kosong
  ///
  /// In id, this message translates to:
  /// **'Puzzle hari ini belum tersedia. Coba lagi nanti ya.'**
  String get tujumanEmptyToday;

  /// Pesan error muat puzzle
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat Tujuman'**
  String get tujumanLoadFailed;

  /// Judul hasil menang
  ///
  /// In id, this message translates to:
  /// **'Pas. Kata hari ini kebuka.'**
  String get tujumanWinTitle;

  /// Subjudul hasil menang
  ///
  /// In id, this message translates to:
  /// **'Terbuka dalam {tries} tebakan'**
  String tujumanWinSubtitle(int tries);

  /// Judul hasil kalah
  ///
  /// In id, this message translates to:
  /// **'Nyawa habis'**
  String get tujumanLoseTitle;

  /// Subjudul hasil kalah
  ///
  /// In id, this message translates to:
  /// **'Besok ada puzzle baru. Kamu masih bisa latihan.'**
  String get tujumanLoseSubtitle;

  /// Label lemma di kartu hasil
  ///
  /// In id, this message translates to:
  /// **'Jawaban'**
  String get tujumanSolutionLabel;

  /// CTA ke detail kata
  ///
  /// In id, this message translates to:
  /// **'Pelajari kata'**
  String get tujumanLearnWord;

  /// Label pendek footer hasil Tujuman
  ///
  /// In id, this message translates to:
  /// **'Pelajari'**
  String get tujumanLearnShort;

  /// Tombol share emoji grid
  ///
  /// In id, this message translates to:
  /// **'Bagikan'**
  String get tujumanShare;

  /// CTA bagikan kemenangan Tujuman ke feed dan profil
  ///
  /// In id, this message translates to:
  /// **'Linimasa'**
  String get tujumanShareFeed;

  /// Label CTA linimasa saat unggah gambar berjalan
  ///
  /// In id, this message translates to:
  /// **'Mengirim...'**
  String get tujumanShareFeedBusy;

  /// Toast setelah share kemenangan Tujuman masuk feed
  ///
  /// In id, this message translates to:
  /// **'Sudah masuk linimasa'**
  String get tujumanShareFeedDone;

  /// Sheet error bila share kemenangan Tujuman gagal tanpa pesan API
  ///
  /// In id, this message translates to:
  /// **'Gagal membagikan ke linimasa. Coba lagi.'**
  String get tujumanShareFeedFailed;

  /// Judul bottom sheet pilihan tujuan share Tujuman
  ///
  /// In id, this message translates to:
  /// **'Bagikan kemenanganmu'**
  String get tujumanShareSheetTitle;

  /// Subjudul opsi Linimasa di sheet share Tujuman
  ///
  /// In id, this message translates to:
  /// **'Tampil di beranda dan profilmu, orang lain bisa berkomentar'**
  String get tujumanShareTargetLinimasaSubtitle;

  /// Opsi share Tujuman jadi status Jinye
  ///
  /// In id, this message translates to:
  /// **'Jinye'**
  String get tujumanShareTargetJinye;

  /// Subjudul opsi Jinye di sheet share Tujuman
  ///
  /// In id, this message translates to:
  /// **'Jadi status Jinye berisi gambar tebakanmu'**
  String get tujumanShareTargetJinyeSubtitle;

  /// Opsi share Tujuman lewat share sheet sistem
  ///
  /// In id, this message translates to:
  /// **'Bagikan ke aplikasi lain'**
  String get tujumanShareTargetSystem;

  /// Subjudul opsi share sistem Tujuman
  ///
  /// In id, this message translates to:
  /// **'Kirim teks emoji lewat WhatsApp dan aplikasi lain'**
  String get tujumanShareTargetSystemSubtitle;

  /// Judul konfirmasi share Tujuman ke linimasa
  ///
  /// In id, this message translates to:
  /// **'Bagikan ke linimasa?'**
  String get tujumanShareConfirmLinimasaTitle;

  /// Isi konfirmasi share Tujuman ke linimasa
  ///
  /// In id, this message translates to:
  /// **'Gambar tebakanmu tampil publik di linimasa dan profilmu. Satu puzzle hanya sekali.'**
  String get tujumanShareConfirmLinimasaBody;

  /// Judul konfirmasi share Tujuman ke Jinye
  ///
  /// In id, this message translates to:
  /// **'Bagikan ke Jinye?'**
  String get tujumanShareConfirmJinyeTitle;

  /// Isi konfirmasi share Tujuman ke Jinye
  ///
  /// In id, this message translates to:
  /// **'Gambar tebakanmu jadi status Jinye yang bisa dilihat semua orang. Jinye dibatasi per jam.'**
  String get tujumanShareConfirmJinyeBody;

  /// Tombol kirim di konfirmasi share Tujuman
  ///
  /// In id, this message translates to:
  /// **'Bagikan'**
  String get tujumanShareConfirmSend;

  /// Hint field caption opsional di sheet konfirmasi share Tujuman
  ///
  /// In id, this message translates to:
  /// **'Caption tambahan (opsional)'**
  String get tujumanShareCaptionHint;

  /// Judul konfirmasi share Tujuman lewat aplikasi lain
  ///
  /// In id, this message translates to:
  /// **'Bagikan ke aplikasi lain?'**
  String get tujumanShareConfirmSystemTitle;

  /// Isi konfirmasi share Tujuman lewat aplikasi lain
  ///
  /// In id, this message translates to:
  /// **'Teks tebakan dan tautan siap dibagikan. Kamu bisa menambah catatan singkat.'**
  String get tujumanShareConfirmSystemBody;

  /// Validasi caption melebihi batas di sheet konfirmasi share Tujuman
  ///
  /// In id, this message translates to:
  /// **'Caption terlalu panjang'**
  String get tujumanShareCaptionTooLong;

  /// Label di atas teks template read-only di konfirmasi share Tujuman
  ///
  /// In id, this message translates to:
  /// **'Pratinjau teks'**
  String get tujumanShareTemplateLabel;

  /// Toast setelah share Tujuman jadi Jinye
  ///
  /// In id, this message translates to:
  /// **'Sudah jadi Jinye'**
  String get tujumanShareJinyeDone;

  /// Sheet error share Tujuman ke Jinye gagal
  ///
  /// In id, this message translates to:
  /// **'Gagal membagikan ke Jinye. Coba lagi.'**
  String get tujumanShareJinyeFailed;

  /// Caption Jinye hasil share Tujuman harian
  ///
  /// In id, this message translates to:
  /// **'Menyelesaikan Tujuman harian dalam {tries} tebakan'**
  String tujumanShareJinyeCaptionDaily(int tries);

  /// Caption Jinye hasil share Tujuman latihan
  ///
  /// In id, this message translates to:
  /// **'Menyelesaikan latihan Tujuman dalam {tries} tebakan'**
  String tujumanShareJinyeCaptionPractice(int tries);

  /// Judul header detail share Tujuman
  ///
  /// In id, this message translates to:
  /// **'Tujuman'**
  String get tujumanShareDetailTitle;

  /// CTA dari detail share ke game Tujuman
  ///
  /// In id, this message translates to:
  /// **'Main Tujuman'**
  String get tujumanShareDetailPlay;

  /// Pesan detail share Tujuman tidak ditemukan
  ///
  /// In id, this message translates to:
  /// **'Share Tujuman ini sudah tidak tersedia.'**
  String get tujumanShareDetailNotFound;

  /// Error jaringan/timeout saat buka detail share Tujuman (#512)
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat share Tujuman. Coba lagi ya.'**
  String get tujumanShareDetailLoadFailed;

  /// Tombol masuk mode latihan dari hasil harian
  ///
  /// In id, this message translates to:
  /// **'Latihan'**
  String get tujumanPractice;

  /// Tombol puzzle latihan baru
  ///
  /// In id, this message translates to:
  /// **'Main lagi'**
  String get tujumanPlayAgain;

  /// Judul empty state hub Permainan
  ///
  /// In id, this message translates to:
  /// **'Belum ada permainan'**
  String get permainanEmptyTitle;

  /// Subtitle empty state hub Permainan
  ///
  /// In id, this message translates to:
  /// **'Game Sambas sedang disiapkan. Cek lagi nanti ya.'**
  String get permainanEmptySubtitle;

  /// No description provided for @encyclopediaTitle.
  ///
  /// In id, this message translates to:
  /// **'Ensiklopedia'**
  String get encyclopediaTitle;

  /// Label chip ensiklopedia di beranda (pendek)
  ///
  /// In id, this message translates to:
  /// **'Ensik.'**
  String get encyclopediaChip;

  /// No description provided for @encyclopediaSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Artikel sejarah, budaya, tokoh, dan tradisi Sambas'**
  String get encyclopediaSubtitle;

  /// Semantics label CoverHero daftar ensiklopedia
  ///
  /// In id, this message translates to:
  /// **'Ilustrasi anak-anak belajar budaya di perpustakaan'**
  String get encyclopediaHeroSemantics;

  /// No description provided for @encyclopediaSearchPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Cari artikel ensiklopedia...'**
  String get encyclopediaSearchPlaceholder;

  /// No description provided for @encyclopediaFilterAll.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get encyclopediaFilterAll;

  /// No description provided for @encyclopediaEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada artikel'**
  String get encyclopediaEmptyTitle;

  /// No description provided for @encyclopediaEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Artikel untuk kategori ini belum tersedia.'**
  String get encyclopediaEmptyBody;

  /// No description provided for @encyclopediaLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat ensiklopedia'**
  String get encyclopediaLoadFailed;

  /// No description provided for @encyclopediaRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get encyclopediaRetry;

  /// No description provided for @encyclopediaDetailTitle.
  ///
  /// In id, this message translates to:
  /// **'Detail Artikel'**
  String get encyclopediaDetailTitle;

  /// No description provided for @encyclopediaAuthorBy.
  ///
  /// In id, this message translates to:
  /// **'Oleh'**
  String get encyclopediaAuthorBy;

  /// No description provided for @encyclopediaPublishedAt.
  ///
  /// In id, this message translates to:
  /// **'Diterbitkan'**
  String get encyclopediaPublishedAt;

  /// No description provided for @encyclopediaReferencesTitle.
  ///
  /// In id, this message translates to:
  /// **'Referensi & Sumber'**
  String get encyclopediaReferencesTitle;

  /// CTA buka source_url artikel ensiklopedia di browser eksternal
  ///
  /// In id, this message translates to:
  /// **'Lihat sumber asli'**
  String get encyclopediaViewOriginalSource;

  /// Judul section tautan lintas fitur (content_links)
  ///
  /// In id, this message translates to:
  /// **'Terkait'**
  String get contentRelatedSection;

  /// Judul section artikel terkait di detail lemma
  ///
  /// In id, this message translates to:
  /// **'Artikel terkait'**
  String get contentRelatedArticlesSection;

  /// Hint picker terkait di form usulan ensiklopedia
  ///
  /// In id, this message translates to:
  /// **'Opsional - tautkan lemma, artikel, atau konten lain (maks 12)'**
  String get contentRelatedFormHint;

  /// Tombol tambah tautan terkait di form usulan
  ///
  /// In id, this message translates to:
  /// **'Tambah tautan'**
  String get contentRelatedAdd;

  /// Judul sheet pilih jenis content_links
  ///
  /// In id, this message translates to:
  /// **'Jenis tautan'**
  String get contentRelatedPickKindTitle;

  /// No description provided for @contentRelatedPickKindSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih jenis konten yang mau ditautkan'**
  String get contentRelatedPickKindSubtitle;

  /// Judul sheet cari target tautan
  ///
  /// In id, this message translates to:
  /// **'Cari {kind}'**
  String contentRelatedSearchTitle(String kind);

  /// Hint field cari tautan terkait; daftar default muncul tanpa ketik
  ///
  /// In id, this message translates to:
  /// **'Cari atau gulir daftar…'**
  String get contentRelatedSearchHint;

  /// No description provided for @contentRelatedSearchEmpty.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada hasil. Coba kata lain.'**
  String get contentRelatedSearchEmpty;

  /// No description provided for @contentRelatedKindCuisine.
  ///
  /// In id, this message translates to:
  /// **'Kuliner'**
  String get contentRelatedKindCuisine;

  /// No description provided for @contentRelatedKindLayanan.
  ///
  /// In id, this message translates to:
  /// **'Layanan'**
  String get contentRelatedKindLayanan;

  /// No description provided for @encyclopediaCommentsTitle.
  ///
  /// In id, this message translates to:
  /// **'Komentar'**
  String get encyclopediaCommentsTitle;

  /// No description provided for @encyclopediaCommentPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Tulis komentar kamu...'**
  String get encyclopediaCommentPlaceholder;

  /// No description provided for @encyclopediaCommentSubmit.
  ///
  /// In id, this message translates to:
  /// **'Kirim Komentar'**
  String get encyclopediaCommentSubmit;

  /// No description provided for @encyclopediaCommentEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada komentar. Jadilah yang pertama berkomentar!'**
  String get encyclopediaCommentEmpty;

  /// No description provided for @encyclopediaBookmarkAdded.
  ///
  /// In id, this message translates to:
  /// **'Artikel disimpan ke bookmark'**
  String get encyclopediaBookmarkAdded;

  /// No description provided for @encyclopediaBookmarkRemoved.
  ///
  /// In id, this message translates to:
  /// **'Artikel dihapus dari bookmark'**
  String get encyclopediaBookmarkRemoved;

  /// No description provided for @encyclopediaContributeTitle.
  ///
  /// In id, this message translates to:
  /// **'Usulkan Artikel'**
  String get encyclopediaContributeTitle;

  /// No description provided for @encyclopediaContributeEditTitle.
  ///
  /// In id, this message translates to:
  /// **'Usul Perbaikan Artikel'**
  String get encyclopediaContributeEditTitle;

  /// Tile di detail artikel untuk membuka form usulan perbaikan (mode edit)
  ///
  /// In id, this message translates to:
  /// **'Usulkan perbaikan'**
  String get encyclopediaProposeEdit;

  /// Subtitle tile riwayat perubahan di detail artikel ensiklopedia
  ///
  /// In id, this message translates to:
  /// **'Lihat apa saja yang berubah di artikel ini.'**
  String get encyclopediaHistoryBody;

  /// No description provided for @encyclopediaContributeIntro.
  ///
  /// In id, this message translates to:
  /// **'Bantu melengkapi khazanah Sambas dengan menulis artikel atau mengusulkan perbaikan.'**
  String get encyclopediaContributeIntro;

  /// No description provided for @encyclopediaFieldTitle.
  ///
  /// In id, this message translates to:
  /// **'Judul Artikel'**
  String get encyclopediaFieldTitle;

  /// No description provided for @encyclopediaFieldTitlePlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Contoh: Sejarah Istana Alwatzikoebillah'**
  String get encyclopediaFieldTitlePlaceholder;

  /// No description provided for @encyclopediaFieldCategory.
  ///
  /// In id, this message translates to:
  /// **'Kategori'**
  String get encyclopediaFieldCategory;

  /// No description provided for @encyclopediaFieldCategoryPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Pilih kategori'**
  String get encyclopediaFieldCategoryPlaceholder;

  /// No description provided for @encyclopediaFieldExcerpt.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan Singkat'**
  String get encyclopediaFieldExcerpt;

  /// No description provided for @encyclopediaFieldExcerptPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Tulis 1-2 kalimat ringkasan artikel...'**
  String get encyclopediaFieldExcerptPlaceholder;

  /// No description provided for @encyclopediaFieldTags.
  ///
  /// In id, this message translates to:
  /// **'Tag (pisahkan koma)'**
  String get encyclopediaFieldTags;

  /// No description provided for @encyclopediaFieldTagsPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'sejarah, istana, budaya'**
  String get encyclopediaFieldTagsPlaceholder;

  /// Label field opsional link sumber usulan artikel
  ///
  /// In id, this message translates to:
  /// **'Link sumber'**
  String get encyclopediaFieldSourceUrl;

  /// Hint field link sumber usulan artikel
  ///
  /// In id, this message translates to:
  /// **'kompas.com atau https://... (opsional)'**
  String get encyclopediaFieldSourceUrlHint;

  /// Tombol tempel clipboard di samping field link sumber usulan
  ///
  /// In id, this message translates to:
  /// **'Tempel'**
  String get encyclopediaSourceUrlPaste;

  /// Toast bila tempel link sumber ditekan tapi clipboard kosong
  ///
  /// In id, this message translates to:
  /// **'Clipboard kosong'**
  String get encyclopediaSourceUrlClipboardEmpty;

  /// Validasi link sumber usulan artikel harus https
  ///
  /// In id, this message translates to:
  /// **'Link sumber tidak valid. Coba domain seperti kompas.com'**
  String get encyclopediaFieldSourceUrlHttpsRequired;

  /// Badge status usulan ensiklopedia needs_revision
  ///
  /// In id, this message translates to:
  /// **'Perlu revisi'**
  String get encyclopediaStatusNeedsRevision;

  /// Judul form saat mengedit usulan yang belum diverifikasi
  ///
  /// In id, this message translates to:
  /// **'Ubah Usulan'**
  String get encyclopediaContributeUpdateTitle;

  /// CTA footer saat mengedit usulan pending
  ///
  /// In id, this message translates to:
  /// **'Simpan Perubahan'**
  String get encyclopediaUpdateButton;

  /// Toast/sheet gagal PATCH usulan ensiklopedia
  ///
  /// In id, this message translates to:
  /// **'Gagal menyimpan perubahan usulan'**
  String get encyclopediaUpdateFailed;

  /// Error buka form edit usulan tanpa payload
  ///
  /// In id, this message translates to:
  /// **'Data usulan belum termuat. Tarik untuk refresh lalu coba lagi.'**
  String get encyclopediaEditContributionMissing;

  /// No description provided for @encyclopediaFieldBody.
  ///
  /// In id, this message translates to:
  /// **'Isi Artikel (Markdown)'**
  String get encyclopediaFieldBody;

  /// No description provided for @encyclopediaFieldBodyPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Tulis isi artikel kamu di sini...'**
  String get encyclopediaFieldBodyPlaceholder;

  /// No description provided for @encyclopediaFieldChangeNote.
  ///
  /// In id, this message translates to:
  /// **'Catatan Perubahan'**
  String get encyclopediaFieldChangeNote;

  /// No description provided for @encyclopediaFieldChangeNotePlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Jelaskan apa yang kamu ubah...'**
  String get encyclopediaFieldChangeNotePlaceholder;

  /// No description provided for @encyclopediaFieldRequired.
  ///
  /// In id, this message translates to:
  /// **'Semua kolom wajib diisi'**
  String get encyclopediaFieldRequired;

  /// No description provided for @encyclopediaSubmitButton.
  ///
  /// In id, this message translates to:
  /// **'Kirim Usulan'**
  String get encyclopediaSubmitButton;

  /// No description provided for @encyclopediaSubmitSuccessTitle.
  ///
  /// In id, this message translates to:
  /// **'Usulan Terkirim!'**
  String get encyclopediaSubmitSuccessTitle;

  /// No description provided for @encyclopediaSubmitSuccessBody.
  ///
  /// In id, this message translates to:
  /// **'Terima kasih atas kontribusi kamu. Usulan akan ditinjau oleh tim kurator.'**
  String get encyclopediaSubmitSuccessBody;

  /// No description provided for @encyclopediaMyContributionsTitle.
  ///
  /// In id, this message translates to:
  /// **'Riwayat Usulan Ensiklopedia'**
  String get encyclopediaMyContributionsTitle;

  /// No description provided for @encyclopediaMyContributionsEmpty.
  ///
  /// In id, this message translates to:
  /// **'Kamu belum pernah mengirim usulan artikel ensiklopedia.'**
  String get encyclopediaMyContributionsEmpty;

  /// No description provided for @encyclopediaStatusPending.
  ///
  /// In id, this message translates to:
  /// **'Menunggu Review'**
  String get encyclopediaStatusPending;

  /// No description provided for @encyclopediaStatusApproved.
  ///
  /// In id, this message translates to:
  /// **'Disetujui'**
  String get encyclopediaStatusApproved;

  /// No description provided for @encyclopediaStatusRejected.
  ///
  /// In id, this message translates to:
  /// **'Ditolak'**
  String get encyclopediaStatusRejected;

  /// No description provided for @encyclopediaBookmarkFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memperbarui bookmark'**
  String get encyclopediaBookmarkFailed;

  /// No description provided for @encyclopediaCommentFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengirim komentar'**
  String get encyclopediaCommentFailed;

  /// No description provided for @encyclopediaSubmitFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengirim usulan'**
  String get encyclopediaSubmitFailed;

  /// Error submit suntingan ensiklopedia tanpa article_id ULID
  ///
  /// In id, this message translates to:
  /// **'Data artikel belum termuat. Tutup lalu buka usulan perbaikan lagi.'**
  String get encyclopediaEditArticleMissing;

  /// No description provided for @encyclopediaProposalKindNew.
  ///
  /// In id, this message translates to:
  /// **'Usulan artikel baru'**
  String get encyclopediaProposalKindNew;

  /// No description provided for @encyclopediaProposalKindEdit.
  ///
  /// In id, this message translates to:
  /// **'Usulan perbaikan'**
  String get encyclopediaProposalKindEdit;

  /// No description provided for @encyclopediaBodyEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada isi.'**
  String get encyclopediaBodyEmpty;

  /// Semantics label hero cover di detail artikel ensiklopedia
  ///
  /// In id, this message translates to:
  /// **'Gambar sampul artikel'**
  String get encyclopediaCoverSemantics;

  /// Label grup aksi di detail artikel ensiklopedia
  ///
  /// In id, this message translates to:
  /// **'Aksi'**
  String get encyclopediaDetailActions;

  /// Body sheet login sebelum clap artikel
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk memberi apresiasi pada artikel ini.'**
  String get encyclopediaClapLoginBody;

  /// Semantics tombol clap artikel
  ///
  /// In id, this message translates to:
  /// **'Apresiasi artikel: {total} clap, kamu memberi {mine}'**
  String encyclopediaClapSemantics(String total, String mine);

  /// Label clap yang sudah diberikan user
  ///
  /// In id, this message translates to:
  /// **'({count} dari kamu)'**
  String encyclopediaClapYours(String count);

  /// Tooltip tombol bookmark di hero detail ensiklopedia
  ///
  /// In id, this message translates to:
  /// **'Bookmark artikel'**
  String get encyclopediaBookmarkToggleSemantics;

  /// Judul tile aksi simpan bookmark di detail ensiklopedia
  ///
  /// In id, this message translates to:
  /// **'Simpan ke bookmark'**
  String get encyclopediaBookmarkTileAdd;

  /// Judul tile aksi lepas bookmark di detail ensiklopedia
  ///
  /// In id, this message translates to:
  /// **'Lepas dari bookmark'**
  String get encyclopediaBookmarkTileRemove;

  /// Label field sampul opsional di form usulan ensiklopedia
  ///
  /// In id, this message translates to:
  /// **'Gambar sampul'**
  String get encyclopediaFieldCover;

  /// Hint field sampul opsional di form usulan
  ///
  /// In id, this message translates to:
  /// **'Opsional - tampil sebagai hero di detail artikel'**
  String get encyclopediaFieldCoverHint;

  /// Toast saat submit usulan sementara sampul masih diunggah
  ///
  /// In id, this message translates to:
  /// **'Tunggu upload sampul selesai'**
  String get encyclopediaCoverWaitUpload;

  /// Toast saat submit usulan dengan sampul gagal upload
  ///
  /// In id, this message translates to:
  /// **'Hapus sampul yang gagal diunggah dulu'**
  String get encyclopediaCoverRemoveFailed;

  /// Label chip fallback saat tautan markdown tanpa teks
  ///
  /// In id, this message translates to:
  /// **'Tautan'**
  String get markdownLinkChip;

  /// Semantics label chip tautan markdown
  ///
  /// In id, this message translates to:
  /// **'Buka tautan'**
  String get markdownLinkChipSemantics;

  /// Judul bottomsheet pratinjau tautan markdown
  ///
  /// In id, this message translates to:
  /// **'Tautan'**
  String get markdownLinkSheetTitle;

  /// Tombol buka tautan markdown di browser eksternal
  ///
  /// In id, this message translates to:
  /// **'Buka di browser'**
  String get markdownLinkOpenBrowser;

  /// Semantics tombol info URL terpotong di sheet pratinjau tautan
  ///
  /// In id, this message translates to:
  /// **'Lihat tautan lengkap'**
  String get markdownLinkShowFullSemantics;

  /// Judul bottomsheet menampilkan URL markdown penuh
  ///
  /// In id, this message translates to:
  /// **'Tautan lengkap'**
  String get markdownLinkFullUrlTitle;

  /// Semantics tombol ikon salin di sheet pratinjau tautan
  ///
  /// In id, this message translates to:
  /// **'Salin tautan'**
  String get markdownLinkCopySemantics;

  /// Semantics tombol ikon buka browser di sheet pratinjau tautan
  ///
  /// In id, this message translates to:
  /// **'Buka di browser'**
  String get markdownLinkOpenBrowserSemantics;

  /// Judul sheet wajib login sebelum aksi ensiklopedia
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu ya'**
  String get encyclopediaLoginFirstTitle;

  /// Isi sheet login sebelum bookmark artikel
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk menyimpan artikel ke bookmark.'**
  String get encyclopediaLoginBookmarkBody;

  /// Isi sheet login sebelum komentar artikel
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk menulis komentar di artikel.'**
  String get encyclopediaLoginCommentBody;

  /// Isi sheet login sebelum form usulan artikel
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk mengusulkan artikel ensiklopedia.'**
  String get encyclopediaLoginContributeBody;

  /// Isi sheet login sebelum riwayat usulan ensiklopedia
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk melihat riwayat usulan artikel kamu.'**
  String get encyclopediaLoginMyContributionsBody;

  /// Validasi kategori belum dipilih di form usulan
  ///
  /// In id, this message translates to:
  /// **'Pilih kategori artikel'**
  String get encyclopediaCategoryEmpty;

  /// Label kartu field Isi yang membuka editor Markdown full-screen
  ///
  /// In id, this message translates to:
  /// **'Tulis isi artikel'**
  String get encyclopediaBodyTapToEdit;

  /// Hint kartu Isi saat masih kosong
  ///
  /// In id, this message translates to:
  /// **'Ketuk untuk menulis dengan format Markdown dan sisip gambar'**
  String get encyclopediaBodyTapHint;

  /// Hint kartu Isi bila sudah ada draft markdown
  ///
  /// In id, this message translates to:
  /// **'Ketuk untuk lanjut menulis atau ubah isi'**
  String get encyclopediaBodyHasContentHint;

  /// Judul halaman editor Markdown full-screen
  ///
  /// In id, this message translates to:
  /// **'Tulis isi'**
  String get mdEditorTitle;

  /// CTA footer editor Markdown - kembali ke form dengan isi tersimpan
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get mdEditorDone;

  /// Tombol/mode pratinjau Markdown
  ///
  /// In id, this message translates to:
  /// **'Pratinjau'**
  String get mdEditorPreview;

  /// Tombol/mode kembali ke penulisan Markdown
  ///
  /// In id, this message translates to:
  /// **'Tulis'**
  String get mdEditorWrite;

  /// Semantics tombol bold di toolbar Markdown
  ///
  /// In id, this message translates to:
  /// **'Tebal'**
  String get mdEditorBold;

  /// Semantics tombol italic di toolbar Markdown
  ///
  /// In id, this message translates to:
  /// **'Miring'**
  String get mdEditorItalic;

  /// Semantics tombol heading di toolbar Markdown
  ///
  /// In id, this message translates to:
  /// **'Judul bagian'**
  String get mdEditorHeading;

  /// Judul bottom sheet pilih H1/H2/H3
  ///
  /// In id, this message translates to:
  /// **'Pilih tingkat judul'**
  String get mdEditorHeadingPick;

  /// Opsi heading level 1 di picker Markdown
  ///
  /// In id, this message translates to:
  /// **'Judul besar (H1)'**
  String get mdEditorHeading1;

  /// Opsi heading level 2 di picker Markdown
  ///
  /// In id, this message translates to:
  /// **'Judul bagian (H2)'**
  String get mdEditorHeading2;

  /// Opsi heading level 3 di picker Markdown
  ///
  /// In id, this message translates to:
  /// **'Subjudul (H3)'**
  String get mdEditorHeading3;

  /// Semantics tombol sisip tautan di toolbar Markdown
  ///
  /// In id, this message translates to:
  /// **'Tautan'**
  String get mdEditorLink;

  /// Judul bottom sheet sisip hyperlink Markdown
  ///
  /// In id, this message translates to:
  /// **'Sisip tautan'**
  String get mdEditorLinkSheetTitle;

  /// No description provided for @mdEditorLinkLabel.
  ///
  /// In id, this message translates to:
  /// **'Teks tautan'**
  String get mdEditorLinkLabel;

  /// No description provided for @mdEditorLinkLabelHint.
  ///
  /// In id, this message translates to:
  /// **'Kata yang diketuk pembaca'**
  String get mdEditorLinkLabelHint;

  /// No description provided for @mdEditorLinkUrl.
  ///
  /// In id, this message translates to:
  /// **'Alamat'**
  String get mdEditorLinkUrl;

  /// No description provided for @mdEditorLinkUrlHint.
  ///
  /// In id, this message translates to:
  /// **'kompas.com atau https://...'**
  String get mdEditorLinkUrlHint;

  /// No description provided for @mdEditorLinkInsert.
  ///
  /// In id, this message translates to:
  /// **'Sisipkan'**
  String get mdEditorLinkInsert;

  /// Judul sheet edit tautan Markdown
  ///
  /// In id, this message translates to:
  /// **'Edit tautan'**
  String get mdEditorLinkEditTitle;

  /// Tombol simpan atribut tautan Markdown
  ///
  /// In id, this message translates to:
  /// **'Simpan tautan'**
  String get mdEditorLinkSave;

  /// Tombol hapus span tautan dari markdown
  ///
  /// In id, this message translates to:
  /// **'Hapus tautan'**
  String get mdEditorLinkRemove;

  /// Semantics tombol edit tautan di strip inline
  ///
  /// In id, this message translates to:
  /// **'Edit tautan'**
  String get mdEditorLinkEdit;

  /// No description provided for @mdEditorLinkInvalid.
  ///
  /// In id, this message translates to:
  /// **'Alamat web tidak valid. Coba domain seperti kompas.com'**
  String get mdEditorLinkInvalid;

  /// Semantics tombol daftar di toolbar Markdown
  ///
  /// In id, this message translates to:
  /// **'Daftar'**
  String get mdEditorList;

  /// Judul bottom sheet pilih bullet atau bernomor
  ///
  /// In id, this message translates to:
  /// **'Jenis daftar'**
  String get mdEditorListPick;

  /// Opsi bullet list di picker Markdown
  ///
  /// In id, this message translates to:
  /// **'Daftar poin'**
  String get mdEditorListBullet;

  /// Opsi ordered list di picker Markdown
  ///
  /// In id, this message translates to:
  /// **'Daftar bernomor'**
  String get mdEditorListOrdered;

  /// Semantics tombol sisip tabel di toolbar Markdown
  ///
  /// In id, this message translates to:
  /// **'Tabel'**
  String get mdEditorTable;

  /// Header default kolom 1 skeleton tabel Markdown
  ///
  /// In id, this message translates to:
  /// **'Kolom 1'**
  String get mdEditorTableCol1;

  /// Header default kolom 2 skeleton tabel Markdown
  ///
  /// In id, this message translates to:
  /// **'Kolom 2'**
  String get mdEditorTableCol2;

  /// Tombol tambah baris di editor tabel Markdown
  ///
  /// In id, this message translates to:
  /// **'Tambah baris'**
  String get mdEditorTableAddRow;

  /// Tombol tambah kolom di editor tabel Markdown
  ///
  /// In id, this message translates to:
  /// **'Tambah kolom'**
  String get mdEditorTableAddCol;

  /// Tombol hapus baris terakhir di editor tabel Markdown
  ///
  /// In id, this message translates to:
  /// **'Hapus baris akhir'**
  String get mdEditorTableRemoveRow;

  /// Tombol hapus kolom terakhir di editor tabel Markdown
  ///
  /// In id, this message translates to:
  /// **'Hapus kolom akhir'**
  String get mdEditorTableRemoveCol;

  /// Tombol simpan grid tabel ke markdown
  ///
  /// In id, this message translates to:
  /// **'Simpan tabel'**
  String get mdEditorTableApply;

  /// Tombol buka editor visual saat caret di dalam blok tabel Markdown
  ///
  /// In id, this message translates to:
  /// **'Edit tabel'**
  String get mdEditorTableEdit;

  /// Semantics tombol hapus blok tabel dari markdown
  ///
  /// In id, this message translates to:
  /// **'Hapus tabel'**
  String get mdEditorTableRemove;

  /// Label stepper jumlah baris di editor tabel Markdown
  ///
  /// In id, this message translates to:
  /// **'Baris'**
  String get mdEditorTableRows;

  /// Label stepper jumlah kolom di editor tabel Markdown
  ///
  /// In id, this message translates to:
  /// **'Kolom'**
  String get mdEditorTableColumns;

  /// Badge ukuran tabel (baris × kolom) di overlay/sheet
  ///
  /// In id, this message translates to:
  /// **'{rows} × {cols}'**
  String mdEditorTableSize(int rows, int cols);

  /// Semantics tombol blockquote di toolbar Markdown
  ///
  /// In id, this message translates to:
  /// **'Kutipan'**
  String get mdEditorQuote;

  /// Semantics tombol kode inline/fenced di toolbar Markdown
  ///
  /// In id, this message translates to:
  /// **'Kode'**
  String get mdEditorCode;

  /// Semantics tombol strikethrough di toolbar Markdown
  ///
  /// In id, this message translates to:
  /// **'Coret'**
  String get mdEditorStrike;

  /// Semantics tombol horizontal rule di toolbar Markdown
  ///
  /// In id, this message translates to:
  /// **'Garis pemisah'**
  String get mdEditorHr;

  /// Semantics tombol unggah/sisip gambar di toolbar Markdown
  ///
  /// In id, this message translates to:
  /// **'Sisip gambar'**
  String get mdEditorImage;

  /// Toast bila upload gambar Markdown gagal
  ///
  /// In id, this message translates to:
  /// **'Gagal mengunggah gambar. Coba lagi ya'**
  String get mdEditorUploadFailed;

  /// Alt text default saat menyisipkan ![alt](url) di Markdown
  ///
  /// In id, this message translates to:
  /// **'gambar'**
  String get mdEditorImageAlt;

  /// Judul sheet edit gambar Markdown
  ///
  /// In id, this message translates to:
  /// **'Edit gambar'**
  String get mdEditorImageEditTitle;

  /// Label field alt gambar Markdown
  ///
  /// In id, this message translates to:
  /// **'Teks alt'**
  String get mdEditorImageAltLabel;

  /// Tombol simpan teks alt gambar Markdown
  ///
  /// In id, this message translates to:
  /// **'Simpan alt'**
  String get mdEditorImageSaveAlt;

  /// Tombol ganti file gambar Markdown
  ///
  /// In id, this message translates to:
  /// **'Ganti gambar'**
  String get mdEditorImageReplace;

  /// Tombol hapus span gambar dari markdown
  ///
  /// In id, this message translates to:
  /// **'Hapus gambar'**
  String get mdEditorImageRemove;

  /// Semantics tombol edit gambar di strip inline
  ///
  /// In id, this message translates to:
  /// **'Edit gambar'**
  String get mdEditorImageEdit;

  /// Empty state mode preview Markdown bila body kosong
  ///
  /// In id, this message translates to:
  /// **'Belum ada isi untuk dipratinjau'**
  String get mdEditorEmptyPreview;

  /// Hint TextField di editor Markdown
  ///
  /// In id, this message translates to:
  /// **'Tulis Markdown di sini. Pakai toolbar untuk format, tautan, dan gambar.'**
  String get mdEditorHint;

  /// Semantics tombol undo di toolbar Markdown
  ///
  /// In id, this message translates to:
  /// **'Urungkan'**
  String get mdEditorUndo;

  /// Semantics tombol redo di toolbar Markdown
  ///
  /// In id, this message translates to:
  /// **'Ulangi'**
  String get mdEditorRedo;

  /// Judul sheet saat user keluar editor Markdown dengan perubahan belum disimpan
  ///
  /// In id, this message translates to:
  /// **'Keluar dari editor?'**
  String get mdEditorExitConfirmTitle;

  /// Isi sheet konfirmasi keluar editor Markdown
  ///
  /// In id, this message translates to:
  /// **'Isi yang kamu tulis disimpan sebagai draf.'**
  String get mdEditorExitConfirmBody;

  /// Aksi simpan draf lalu keluar dari editor Markdown
  ///
  /// In id, this message translates to:
  /// **'Keluar dan simpan draf'**
  String get mdEditorExitSave;

  /// Aksi batal keluar, user tetap di editor Markdown
  ///
  /// In id, this message translates to:
  /// **'Tetap di editor'**
  String get mdEditorExitStay;

  /// No description provided for @exploreCategoryKomunitas.
  ///
  /// In id, this message translates to:
  /// **'Komunitas'**
  String get exploreCategoryKomunitas;

  /// No description provided for @exploreCategoryKomunitasSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Grup warga dan kegiatan bersama'**
  String get exploreCategoryKomunitasSubtitle;

  /// Judul kategori silsilah keluarga di Eksplorasi
  ///
  /// In id, this message translates to:
  /// **'Bejelujor'**
  String get exploreCategoryBejelujor;

  /// Subjudul kategori Bejelujor
  ///
  /// In id, this message translates to:
  /// **'Catat silsilah keluarga di perangkatmu'**
  String get exploreCategoryBejelujorSubtitle;

  /// Judul ubin Data & Statistik di Eksplorasi (segera hadir)
  ///
  /// In id, this message translates to:
  /// **'Data & Statistik'**
  String get exploreCategoryDataStatistik;

  /// Subjudul hub Data & Statistik
  ///
  /// In id, this message translates to:
  /// **'Angka dan data kabupaten, kecamatan, dan desa'**
  String get exploreCategoryDataStatistikSubtitle;

  /// Label scope kabupaten di hub/detail statistik
  ///
  /// In id, this message translates to:
  /// **'Kabupaten'**
  String get exploreStatistikKabupatenLabel;

  /// Chip scope kecamatan di hub statistik
  ///
  /// In id, this message translates to:
  /// **'Kecamatan'**
  String get exploreStatistikScopeKecamatan;

  /// Chip scope desa di hub statistik
  ///
  /// In id, this message translates to:
  /// **'Desa'**
  String get exploreStatistikScopeDesa;

  /// Chip tampilkan semua scope di hub statistik
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get exploreStatistikScopeSemua;

  /// CTA output_kind url di detail statistik
  ///
  /// In id, this message translates to:
  /// **'Buka tautan'**
  String get exploreStatistikOpenPayloadLink;

  /// CTA buka halaman dataset (source_page_url / origin_url) di detail statistik
  ///
  /// In id, this message translates to:
  /// **'Buka sumber asli'**
  String get exploreStatistikOpenOrigin;

  /// Isi sheet saat tautan utama ke source_page_url
  ///
  /// In id, this message translates to:
  /// **'Ini halaman dataset asli di portal penyedia, bukan file JSON mentah.'**
  String get exploreStatistikOriginSheetBody;

  /// CTA sekunder ke URL provider saat utama sudah halaman dataset
  ///
  /// In id, this message translates to:
  /// **'Buka situs penyedia'**
  String get exploreStatistikOpenProviderSite;

  /// Judul sheet pilih kecamatan sebelum chart
  ///
  /// In id, this message translates to:
  /// **'Pilih kecamatan'**
  String get exploreStatistikPickerKecamatanTitle;

  /// Judul sheet pilih desa sebelum chart
  ///
  /// In id, this message translates to:
  /// **'Pilih desa'**
  String get exploreStatistikPickerDesaTitle;

  /// Hint cari di sheet pilih wilayah statistik
  ///
  /// In id, this message translates to:
  /// **'Cari nama wilayah'**
  String get exploreStatistikPickerSearchHint;

  /// Kosong hasil cari sheet pilih wilayah
  ///
  /// In id, this message translates to:
  /// **'Wilayah tidak ketemu. Coba kata lain ya.'**
  String get exploreStatistikPickerEmpty;

  /// Judul ubin Bekesah di Eksplorasi (segera hadir)
  ///
  /// In id, this message translates to:
  /// **'Bekesah'**
  String get exploreCategoryBekesah;

  /// Subjudul halaman segera hadir Bekesah
  ///
  /// In id, this message translates to:
  /// **'Berbagi cerita sesama warga'**
  String get exploreCategoryBekesahSubtitle;

  /// Judul hub daftar family tree
  ///
  /// In id, this message translates to:
  /// **'Bejelujor'**
  String get bejelujorHubTitle;

  /// Label aksesibilitas gambar hero halaman Bejelujor
  ///
  /// In id, this message translates to:
  /// **'Ilustrasi keluarga mencatat silsilah di rumah Melayu'**
  String get bejelujorHeroSemantics;

  /// No description provided for @bejelujorEmptyTrees.
  ///
  /// In id, this message translates to:
  /// **'Belum ada silsilah. Buat yang pertama ya.'**
  String get bejelujorEmptyTrees;

  /// Toast setelah hub rehydrate tree online yang hilang dari cache lokal
  ///
  /// In id, this message translates to:
  /// **'{count, plural, =1{1 silsilah online dipulihkan ke perangkat ini} other{{count} silsilah online dipulihkan ke perangkat ini}}'**
  String bejelujorHubRehydratedCount(int count);

  /// Subjudul item daftar silsilah: waktu update dan jumlah orang.
  ///
  /// In id, this message translates to:
  /// **'Diperbarui {date} · {count, plural, =0{belum ada orang} =1{1 orang} other{{count} orang}}'**
  String bejelujorTreeMeta(String date, int count);

  /// Placeholder judul saat daftar silsilah masih loading.
  ///
  /// In id, this message translates to:
  /// **'Nama silsilah'**
  String get bejelujorTreeSkeletonTitle;

  /// Placeholder subjudul saat daftar silsilah masih loading.
  ///
  /// In id, this message translates to:
  /// **'Diperbarui 1 Jan 2026 · 8 orang'**
  String get bejelujorTreeSkeletonMeta;

  /// No description provided for @bejelujorNewTree.
  ///
  /// In id, this message translates to:
  /// **'Silsilah baru'**
  String get bejelujorNewTree;

  /// No description provided for @bejelujorTreeTitleHint.
  ///
  /// In id, this message translates to:
  /// **'Nama silsilah'**
  String get bejelujorTreeTitleHint;

  /// No description provided for @bejelujorFirstPersonHint.
  ///
  /// In id, this message translates to:
  /// **'Nama orang pertama'**
  String get bejelujorFirstPersonHint;

  /// No description provided for @bejelujorFirstPersonNameTooLong.
  ///
  /// In id, this message translates to:
  /// **'Nama maksimal 200 huruf ya.'**
  String get bejelujorFirstPersonNameTooLong;

  /// No description provided for @bejelujorCreateTree.
  ///
  /// In id, this message translates to:
  /// **'Buat'**
  String get bejelujorCreateTree;

  /// No description provided for @bejelujorDeleteTreeTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus silsilah?'**
  String get bejelujorDeleteTreeTitle;

  /// No description provided for @bejelujorDeleteTreeBody.
  ///
  /// In id, this message translates to:
  /// **'Semua orang di silsilah ini ikut terhapus dari perangkat.'**
  String get bejelujorDeleteTreeBody;

  /// No description provided for @bejelujorDeleteTreeConfirm.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get bejelujorDeleteTreeConfirm;

  /// No description provided for @bejelujorDeleteTreeDone.
  ///
  /// In id, this message translates to:
  /// **'Silsilah dihapus.'**
  String get bejelujorDeleteTreeDone;

  /// No description provided for @bejelujorCancel.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get bejelujorCancel;

  /// No description provided for @bejelujorPersonUnknown.
  ///
  /// In id, this message translates to:
  /// **'Tidak diketahui'**
  String get bejelujorPersonUnknown;

  /// Tab pohon graf silsilah di halaman satu tree
  ///
  /// In id, this message translates to:
  /// **'Silsilah'**
  String get bejelujorTabCanvas;

  /// Placeholder kanvas pedigree sebelum layout engine menggambar pohon penuh
  ///
  /// In id, this message translates to:
  /// **'Tampilan silsilah baru sedang disiapkan. Kelola anggota lewat tab Anggota Keluarga dulu ya.'**
  String get bejelujorPedigreeCanvasPreparing;

  /// Tab daftar orang dalam satu tree
  ///
  /// In id, this message translates to:
  /// **'Anggota Keluarga'**
  String get bejelujorTabList;

  /// Judul pencarian orang di silsilah
  ///
  /// In id, this message translates to:
  /// **'Cari anggota'**
  String get bejelujorSearchPersonTitle;

  /// Placeholder field pencarian anggota keluarga
  ///
  /// In id, this message translates to:
  /// **'Ketik nama anggota...'**
  String get bejelujorSearchPersonHint;

  /// Kosong saat filter pencarian tanpa hasil
  ///
  /// In id, this message translates to:
  /// **'Tidak ada anggota yang cocok.'**
  String get bejelujorSearchPersonEmpty;

  /// Aksi kanvas: set orang sebagai fokal layout pedigree
  ///
  /// In id, this message translates to:
  /// **'Jadikan fokus silsilah'**
  String get bejelujorSetFocalPerson;

  /// Chip kanvas: orang yang jadi fokus layout silsilah
  ///
  /// In id, this message translates to:
  /// **'Fokus: {name}'**
  String bejelujorFocalPersonChip(String name);

  /// Hint cabang tersembunyi di kartu pasangan/keluarga saat focal bukan dia
  ///
  /// In id, this message translates to:
  /// **'{count, plural, one{Ada 1 orang tua di fokus silsilah lain.} other{Ada {count} orang tua di fokus silsilah lain.}}'**
  String bejelujorPedigreeCollapsedParents(int count);

  /// Chip +N di kartu leluhur: paman, sepupu, dst disembunyikan; ketuk jadikan leluhur ini sudut pandang
  ///
  /// In id, this message translates to:
  /// **'{count} kerabat lain dilipat. Ketuk untuk buka cabangnya.'**
  String bejelujorPedigreeHiddenRelatives(int count);

  /// No description provided for @bejelujorExportGedcom.
  ///
  /// In id, this message translates to:
  /// **'Export GEDCOM'**
  String get bejelujorExportGedcom;

  /// No description provided for @bejelujorExportSuccess.
  ///
  /// In id, this message translates to:
  /// **'File GEDCOM sudah siap dibagikan'**
  String get bejelujorExportSuccess;

  /// Judul sheet pilihan living mask saat ekspor silsilah.
  ///
  /// In id, this message translates to:
  /// **'Ekspor dan privasi'**
  String get bejelujorExportLivingTitle;

  /// Opsi default: skip orang living di ekspor GEDCOM/PDF.
  ///
  /// In id, this message translates to:
  /// **'Jangan sertakan orang yang masih hidup'**
  String get bejelujorExportLivingSkip;

  /// Opsi konfirmasi: ikutkan orang living di ekspor.
  ///
  /// In id, this message translates to:
  /// **'Sertakan orang yang masih hidup'**
  String get bejelujorExportLivingInclude;

  /// Penjelasan singkat di sheet living mask ekspor.
  ///
  /// In id, this message translates to:
  /// **'Default aman: orang yang masih hidup tidak ikut diekspor.'**
  String get bejelujorExportLivingHint;

  /// Toast/sheet saat living mask mengosongkan fokus ekspor multi-orang.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada orang yang bisa diekspor dengan filter ini. Coba sertakan orang yang masih hidup.'**
  String get bejelujorExportLivingEmpty;

  /// No description provided for @bejelujorImportGedcom.
  ///
  /// In id, this message translates to:
  /// **'Impor GEDCOM'**
  String get bejelujorImportGedcom;

  /// No description provided for @bejelujorImportAdded.
  ///
  /// In id, this message translates to:
  /// **'{count} orang ditambahkan.'**
  String bejelujorImportAdded(int count);

  /// No description provided for @bejelujorImportMerged.
  ///
  /// In id, this message translates to:
  /// **'{count} orang digabung karena nama dan tanggal lahirnya sama.'**
  String bejelujorImportMerged(int count);

  /// No description provided for @bejelujorImportSkipped.
  ///
  /// In id, this message translates to:
  /// **'{count} relasi dilewati karena bentrok di silsilah.'**
  String bejelujorImportSkipped(int count);

  /// No description provided for @bejelujorImportEmpty.
  ///
  /// In id, this message translates to:
  /// **'File ini tidak berisi orang.'**
  String get bejelujorImportEmpty;

  /// No description provided for @bejelujorImportCharset.
  ///
  /// In id, this message translates to:
  /// **'File ini bukan UTF-8. Simpan ulang sebagai UTF-8, lalu impor lagi.'**
  String get bejelujorImportCharset;

  /// No description provided for @bejelujorImportTooLarge.
  ///
  /// In id, this message translates to:
  /// **'File ini terlalu besar. Maksimal 2.000 orang.'**
  String get bejelujorImportTooLarge;

  /// No description provided for @bejelujorImportReadFailed.
  ///
  /// In id, this message translates to:
  /// **'File tidak bisa dibaca. Pilih file .ged berformat UTF-8.'**
  String get bejelujorImportReadFailed;

  /// No description provided for @bejelujorImportProgressTitle.
  ///
  /// In id, this message translates to:
  /// **'Mengimpor {name}'**
  String bejelujorImportProgressTitle(String name);

  /// No description provided for @bejelujorImportProgressRead.
  ///
  /// In id, this message translates to:
  /// **'Membaca file.'**
  String get bejelujorImportProgressRead;

  /// No description provided for @bejelujorImportProgressSave.
  ///
  /// In id, this message translates to:
  /// **'Menyimpan {done} dari {total} orang.'**
  String bejelujorImportProgressSave(int done, int total);

  /// No description provided for @bejelujorImportCreatedNew.
  ///
  /// In id, this message translates to:
  /// **'Ini silsilah baru, bukan tambahan di silsilah yang lama.'**
  String get bejelujorImportCreatedNew;

  /// No description provided for @bejelujorImportDone.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get bejelujorImportDone;

  /// No description provided for @bejelujorImportDuplicateTitle.
  ///
  /// In id, this message translates to:
  /// **'{name} sudah ada'**
  String bejelujorImportDuplicateTitle(String name);

  /// No description provided for @bejelujorImportDuplicateBody.
  ///
  /// In id, this message translates to:
  /// **'Silsilah dengan nama ini sudah diimpor. Gabungkan supaya tidak dobel, atau buat salinan baru.'**
  String get bejelujorImportDuplicateBody;

  /// No description provided for @bejelujorImportDuplicateMerge.
  ///
  /// In id, this message translates to:
  /// **'Gabungkan'**
  String get bejelujorImportDuplicateMerge;

  /// No description provided for @bejelujorImportDuplicateCopy.
  ///
  /// In id, this message translates to:
  /// **'Buat salinan baru'**
  String get bejelujorImportDuplicateCopy;

  /// No description provided for @bejelujorImportAgainTitle.
  ///
  /// In id, this message translates to:
  /// **'Impor lagi ke silsilah ini?'**
  String get bejelujorImportAgainTitle;

  /// No description provided for @bejelujorImportAgainBody.
  ///
  /// In id, this message translates to:
  /// **'Orang yang nama dan tanggal lahirnya sama digabung. Yang tanggal lahirnya kosong akan ditambahkan lagi.'**
  String get bejelujorImportAgainBody;

  /// No description provided for @bejelujorImportAgainConfirm.
  ///
  /// In id, this message translates to:
  /// **'Tetap impor'**
  String get bejelujorImportAgainConfirm;

  /// No description provided for @bejelujorTreeLoading.
  ///
  /// In id, this message translates to:
  /// **'Menyiapkan silsilah. Kalau orangnya banyak, tunggu sebentar ya.'**
  String get bejelujorTreeLoading;

  /// No description provided for @bejelujorTransferFormatImportTitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih format impor'**
  String get bejelujorTransferFormatImportTitle;

  /// No description provided for @bejelujorTransferFormatExportTitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih format ekspor'**
  String get bejelujorTransferFormatExportTitle;

  /// Legacy/fallback note transfer format; prefer import/export note.
  ///
  /// In id, this message translates to:
  /// **'Pilih format. Tidak ada pilihan bawaan.'**
  String get bejelujorTransferFormatNote;

  /// Hint sheet format saat impor silsilah.
  ///
  /// In id, this message translates to:
  /// **'Pilih format impor. GEDCOM 5.5.1 dan 7.0 tersedia; GEDCOM-X segera hadir.'**
  String get bejelujorTransferFormatImportNote;

  /// Hint sheet format saat ekspor silsilah (tanpa default).
  ///
  /// In id, this message translates to:
  /// **'Pilih format ekspor. Tidak ada pilihan bawaan - kamu wajib pilih salah satu.'**
  String get bejelujorTransferFormatExportNote;

  /// No description provided for @bejelujorTransferFormatGedcom551.
  ///
  /// In id, this message translates to:
  /// **'GEDCOM 5.5.1 (.ged)'**
  String get bejelujorTransferFormatGedcom551;

  /// No description provided for @bejelujorTransferFormatGedcom551Desc.
  ///
  /// In id, this message translates to:
  /// **'Standar umum aplikasi silsilah'**
  String get bejelujorTransferFormatGedcom551Desc;

  /// No description provided for @bejelujorTransferFormatGedcom7.
  ///
  /// In id, this message translates to:
  /// **'GEDCOM 7.0 (.ged)'**
  String get bejelujorTransferFormatGedcom7;

  /// Subtitle opsi ekspor GEDCOM 7.0.
  ///
  /// In id, this message translates to:
  /// **'GEDCOM 7 + gelar, marga, dan media terunggah'**
  String get bejelujorTransferFormatGedcom7Desc;

  /// No description provided for @bejelujorTransferFormatGedjson.
  ///
  /// In id, this message translates to:
  /// **'GEDCOM X (.json)'**
  String get bejelujorTransferFormatGedjson;

  /// Subtitle opsi ekspor GEDCOM-X JSON.
  ///
  /// In id, this message translates to:
  /// **'JSON GEDCOM-X + ekstensi SambasKu'**
  String get bejelujorTransferFormatGedjsonDesc;

  /// No description provided for @bejelujorTransferFormatSoon.
  ///
  /// In id, this message translates to:
  /// **'Segera hadir'**
  String get bejelujorTransferFormatSoon;

  /// No description provided for @bejelujorStorageModeTitle.
  ///
  /// In id, this message translates to:
  /// **'Simpan silsilah di mana?'**
  String get bejelujorStorageModeTitle;

  /// No description provided for @bejelujorStorageModeLocal.
  ///
  /// In id, this message translates to:
  /// **'Mode Lokal'**
  String get bejelujorStorageModeLocal;

  /// No description provided for @bejelujorStorageModeLocalDesc.
  ///
  /// In id, this message translates to:
  /// **'Hanya tersimpan di perangkat ini.'**
  String get bejelujorStorageModeLocalDesc;

  /// No description provided for @bejelujorStorageModeOnline.
  ///
  /// In id, this message translates to:
  /// **'Mode Cloud'**
  String get bejelujorStorageModeOnline;

  /// No description provided for @bejelujorStorageModeSoon.
  ///
  /// In id, this message translates to:
  /// **'Segera hadir'**
  String get bejelujorStorageModeSoon;

  /// No description provided for @bejelujorStorageModeOnlineDesc.
  ///
  /// In id, this message translates to:
  /// **'Bisa dibuka dan diubah dari akun ini di HP lain.'**
  String get bejelujorStorageModeOnlineDesc;

  /// No description provided for @bejelujorStorageModeLoginRequired.
  ///
  /// In id, this message translates to:
  /// **'Login dulu untuk membuat silsilah online.'**
  String get bejelujorStorageModeLoginRequired;

  /// No description provided for @bejelujorGoOnlineTooltip.
  ///
  /// In id, this message translates to:
  /// **'Jadikan online'**
  String get bejelujorGoOnlineTooltip;

  /// No description provided for @bejelujorGoOnlineTitle.
  ///
  /// In id, this message translates to:
  /// **'Jadikan online?'**
  String get bejelujorGoOnlineTitle;

  /// No description provided for @bejelujorGoOnlineBody.
  ///
  /// In id, this message translates to:
  /// **'Seluruh isi silsilah dikirim ke server. Setelah itu, perubahan tersinkron otomatis ke akun ini.'**
  String get bejelujorGoOnlineBody;

  /// No description provided for @bejelujorGoOnlineConfirm.
  ///
  /// In id, this message translates to:
  /// **'Jadikan online'**
  String get bejelujorGoOnlineConfirm;

  /// No description provided for @bejelujorGoOnlineDone.
  ///
  /// In id, this message translates to:
  /// **'Silsilah sekarang online.'**
  String get bejelujorGoOnlineDone;

  /// No description provided for @bejelujorGoOnlineErrorNetwork.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada koneksi. Silsilah tetap lokal, coba lagi saat online.'**
  String get bejelujorGoOnlineErrorNetwork;

  /// No description provided for @bejelujorGoOnlineErrorTooLarge.
  ///
  /// In id, this message translates to:
  /// **'Silsilah terlalu besar untuk diunggah (maks 2.000 orang). Silsilah tetap lokal.'**
  String get bejelujorGoOnlineErrorTooLarge;

  /// No description provided for @bejelujorGoOnlineErrorGeneric.
  ///
  /// In id, this message translates to:
  /// **'Gagal menjadikan online. Silsilah tetap lokal dan utuh. Coba lagi nanti.'**
  String get bejelujorGoOnlineErrorGeneric;

  /// Tooltip tombol Cloud ke Mode Lokal.
  ///
  /// In id, this message translates to:
  /// **'Jadikan lokal'**
  String get bejelujorGoOfflineTooltip;

  /// Judul konfirmasi putus sync cloud.
  ///
  /// In id, this message translates to:
  /// **'Jadikan lokal?'**
  String get bejelujorGoOfflineTitle;

  /// Isi konsekuensi Cloud ke Lokal (fallback bila jumlah anggota gagal dimuat).
  ///
  /// In id, this message translates to:
  /// **'Salinan di server dihapus permanen. Anggota lain kehilangan akses cloud. Data di HP ini tetap ada sebagai Mode Lokal.'**
  String get bejelujorGoOfflineBody;

  /// Isi konsekuensi Cloud ke Lokal dengan jumlah anggota non-owner
  ///
  /// In id, this message translates to:
  /// **'{count, plural, =0{Tidak ada anggota lain di cloud. Undangan aktif ikut hilang. Salinan server dihapus permanen. Data di HP ini tetap Mode Lokal.} =1{1 anggota lain kehilangan akses cloud. Undangan aktif ikut hilang. Salinan server dihapus permanen. Data di HP ini tetap Mode Lokal.} other{{count} anggota lain kehilangan akses cloud. Undangan aktif ikut hilang. Salinan server dihapus permanen. Data di HP ini tetap Mode Lokal.}}'**
  String bejelujorGoOfflineBodyWithCount(int count);

  /// Checkbox wajib sebelum konfirmasi jadikan lokal
  ///
  /// In id, this message translates to:
  /// **'Saya paham anggota dan undangan kehilangan akses cloud'**
  String get bejelujorGoOfflineAck;

  /// No description provided for @bejelujorGoOfflineConfirm.
  ///
  /// In id, this message translates to:
  /// **'Jadikan lokal'**
  String get bejelujorGoOfflineConfirm;

  /// No description provided for @bejelujorGoOfflineDone.
  ///
  /// In id, this message translates to:
  /// **'Silsilah sekarang Mode Lokal.'**
  String get bejelujorGoOfflineDone;

  /// No description provided for @bejelujorGoOfflineErrorNetwork.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada koneksi. Mode Cloud belum diubah.'**
  String get bejelujorGoOfflineErrorNetwork;

  /// No description provided for @bejelujorGoOfflineErrorForbidden.
  ///
  /// In id, this message translates to:
  /// **'Hanya pemilik yang bisa menjadikan silsilah lokal.'**
  String get bejelujorGoOfflineErrorForbidden;

  /// No description provided for @bejelujorGoOfflineErrorGeneric.
  ///
  /// In id, this message translates to:
  /// **'Gagal menjadikan lokal. Mode Cloud belum diubah.'**
  String get bejelujorGoOfflineErrorGeneric;

  /// Tooltip aksi gandakan silsilah.
  ///
  /// In id, this message translates to:
  /// **'Gandakan'**
  String get bejelujorForkTooltip;

  /// Judul konfirmasi fork silsilah.
  ///
  /// In id, this message translates to:
  /// **'Gandakan silsilah?'**
  String get bejelujorForkTitle;

  /// Isi konsekuensi fork.
  ///
  /// In id, this message translates to:
  /// **'Salinan mandiri dibuat dengan kamu sebagai pemilik. Relasi dan teks ikut; foto cloud tidak disalin.'**
  String get bejelujorForkBody;

  /// No description provided for @bejelujorForkConfirm.
  ///
  /// In id, this message translates to:
  /// **'Gandakan'**
  String get bejelujorForkConfirm;

  /// No description provided for @bejelujorForkBusy.
  ///
  /// In id, this message translates to:
  /// **'Menggandakan...'**
  String get bejelujorForkBusy;

  /// No description provided for @bejelujorForkDone.
  ///
  /// In id, this message translates to:
  /// **'Salinan silsilah siap.'**
  String get bejelujorForkDone;

  /// No description provided for @bejelujorForkErrorNetwork.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada koneksi. Silsilah belum digandakan.'**
  String get bejelujorForkErrorNetwork;

  /// No description provided for @bejelujorForkErrorGeneric.
  ///
  /// In id, this message translates to:
  /// **'Gagal menggandakan silsilah. Coba lagi nanti.'**
  String get bejelujorForkErrorGeneric;

  /// Judul sheet riwayat push Bejelujor.
  ///
  /// In id, this message translates to:
  /// **'Riwayat edit'**
  String get bejelujorHistoryTitle;

  /// No description provided for @bejelujorHistoryEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada riwayat untuk orang ini.'**
  String get bejelujorHistoryEmpty;

  /// No description provided for @bejelujorHistoryLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Riwayat gagal dimuat. Coba lagi.'**
  String get bejelujorHistoryLoadFailed;

  /// No description provided for @bejelujorHistoryOpCreate.
  ///
  /// In id, this message translates to:
  /// **'Ditambahkan'**
  String get bejelujorHistoryOpCreate;

  /// No description provided for @bejelujorHistoryOpUpdate.
  ///
  /// In id, this message translates to:
  /// **'Diubah'**
  String get bejelujorHistoryOpUpdate;

  /// No description provided for @bejelujorHistoryOpDelete.
  ///
  /// In id, this message translates to:
  /// **'Dihapus'**
  String get bejelujorHistoryOpDelete;

  /// No description provided for @bejelujorHistoryRestoreAction.
  ///
  /// In id, this message translates to:
  /// **'Kembalikan'**
  String get bejelujorHistoryRestoreAction;

  /// No description provided for @bejelujorHistoryRestoreTitle.
  ///
  /// In id, this message translates to:
  /// **'Kembalikan versi ini?'**
  String get bejelujorHistoryRestoreTitle;

  /// Konfirmasi rollback history Bejelujor.
  ///
  /// In id, this message translates to:
  /// **'Perubahan dikirim sebagai edit baru lewat sync. Versi sekarang diganti dengan isi sebelumnya.'**
  String get bejelujorHistoryRestoreBody;

  /// No description provided for @bejelujorHistoryRestoreConfirm.
  ///
  /// In id, this message translates to:
  /// **'Kembalikan'**
  String get bejelujorHistoryRestoreConfirm;

  /// No description provided for @bejelujorHistoryRestoreDone.
  ///
  /// In id, this message translates to:
  /// **'Versi sebelumnya dikembalikan.'**
  String get bejelujorHistoryRestoreDone;

  /// No description provided for @bejelujorHistoryRestoreFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengembalikan versi. Coba lagi.'**
  String get bejelujorHistoryRestoreFailed;

  /// Banner konflik LWW setelah push.
  ///
  /// In id, this message translates to:
  /// **'{count, plural, =1{1 perubahan bertabrakan dengan edit lain} other{{count} perubahan bertabrakan dengan edit lain}}'**
  String bejelujorConflictBanner(int count);

  /// No description provided for @bejelujorConflictBannerHint.
  ///
  /// In id, this message translates to:
  /// **'Ketuk untuk pilih field. Default tetap versi server menang.'**
  String get bejelujorConflictBannerHint;

  /// No description provided for @bejelujorConflictDiffTitle.
  ///
  /// In id, this message translates to:
  /// **'Perubahan bertabrakan'**
  String get bejelujorConflictDiffTitle;

  /// No description provided for @bejelujorDiffMine.
  ///
  /// In id, this message translates to:
  /// **'Dari HP ini'**
  String get bejelujorDiffMine;

  /// No description provided for @bejelujorDiffTheirs.
  ///
  /// In id, this message translates to:
  /// **'Di server'**
  String get bejelujorDiffTheirs;

  /// No description provided for @bejelujorDiffApply.
  ///
  /// In id, this message translates to:
  /// **'Terapkan pilihan'**
  String get bejelujorDiffApply;

  /// Menu orang: buka kandidat merge skor ≥ 70.
  ///
  /// In id, this message translates to:
  /// **'Gabungkan duplikat'**
  String get bejelujorMergeAction;

  /// Judul sheet daftar pasangan orang mirip.
  ///
  /// In id, this message translates to:
  /// **'Kemungkinan duplikat'**
  String get bejelujorMergeCandidatesTitle;

  /// No description provided for @bejelujorMergeCandidatesHint.
  ///
  /// In id, this message translates to:
  /// **'Skor dari nama, tahun lahir, dan orang tua. Gabungan menempel data ke orang yang dipertahankan.'**
  String get bejelujorMergeCandidatesHint;

  /// No description provided for @bejelujorMergeCandidatesEmpty.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada pasangan mirip (skor ≥ 70) untuk orang ini.'**
  String get bejelujorMergeCandidatesEmpty;

  /// Subtitle skor kandidat merge.
  ///
  /// In id, this message translates to:
  /// **'Skor {score}'**
  String bejelujorMergeScore(int score);

  /// No description provided for @bejelujorMergeDiffTitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih data yang dipertahankan'**
  String get bejelujorMergeDiffTitle;

  /// No description provided for @bejelujorMergeConfirmTitle.
  ///
  /// In id, this message translates to:
  /// **'Gabungkan orang ini?'**
  String get bejelujorMergeConfirmTitle;

  /// Konfirmasi merge: keep dipertahankan, discard dihapus.
  ///
  /// In id, this message translates to:
  /// **'{keep} tetap ada. {discard} dihapus; keluarga, peristiwa, dan foto dipindahkan ke {keep}.'**
  String bejelujorMergeConfirmBody(String keep, String discard);

  /// No description provided for @bejelujorMergeConfirmAction.
  ///
  /// In id, this message translates to:
  /// **'Gabungkan'**
  String get bejelujorMergeConfirmAction;

  /// No description provided for @bejelujorMergeDone.
  ///
  /// In id, this message translates to:
  /// **'Orang digabung.'**
  String get bejelujorMergeDone;

  /// No description provided for @bejelujorMergeFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menggabungkan. Coba lagi.'**
  String get bejelujorMergeFailed;

  /// Owner: buat link web publik (living dimask).
  ///
  /// In id, this message translates to:
  /// **'Bagikan Publik'**
  String get bejelujorPublicShareAction;

  /// Penjelasan singkat Bagikan Publik di halaman anggota.
  ///
  /// In id, this message translates to:
  /// **'Siapa pun dapat melihat melalui tautan publik.'**
  String get bejelujorPublicShareHint;

  /// No description provided for @bejelujorPublicShareCreated.
  ///
  /// In id, this message translates to:
  /// **'Tautan publik siap dibagikan'**
  String get bejelujorPublicShareCreated;

  /// No description provided for @bejelujorPublicShareFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal membuat tautan publik. Coba lagi.'**
  String get bejelujorPublicShareFailed;

  /// Peringatan hapus silsilah yang Mode Cloud.
  ///
  /// In id, this message translates to:
  /// **'Salinan cloud ikut dihapus untuk semua anggota. Data di perangkat ini juga ikut terhapus.'**
  String get bejelujorDeleteTreeOnlineBody;

  /// Judul halaman anggota silsilah online.
  ///
  /// In id, this message translates to:
  /// **'Anggota silsilah'**
  String get bejelujorMembersTitle;

  /// No description provided for @bejelujorMembersInviteSection.
  ///
  /// In id, this message translates to:
  /// **'Undang keluarga'**
  String get bejelujorMembersInviteSection;

  /// Judul blok undangan terarah by username.
  ///
  /// In id, this message translates to:
  /// **'Undang lewat username'**
  String get bejelujorMembersInviteByUsername;

  /// No description provided for @bejelujorMembersInviteUsernameHint.
  ///
  /// In id, this message translates to:
  /// **'Username SambasKu (tanpa @)'**
  String get bejelujorMembersInviteUsernameHint;

  /// No description provided for @bejelujorMembersInviteUsernameEmpty.
  ///
  /// In id, this message translates to:
  /// **'Pilih pengguna dulu ya.'**
  String get bejelujorMembersInviteUsernameEmpty;

  /// No description provided for @bejelujorMembersInviteUsernameDone.
  ///
  /// In id, this message translates to:
  /// **'Undangan terkirim ke akun itu'**
  String get bejelujorMembersInviteUsernameDone;

  /// Toast sukses undang multi user
  ///
  /// In id, this message translates to:
  /// **'{count, plural, =1{Undangan terkirim ke 1 akun} other{Undangan terkirim ke {count} akun}}'**
  String bejelujorMembersInviteUsernameDoneCount(int count);

  /// CTA buka bottom sheet multi-pilih username
  ///
  /// In id, this message translates to:
  /// **'Cari & pilih pengguna'**
  String get bejelujorMembersInvitePickAction;

  /// Judul bottom sheet undangan by username
  ///
  /// In id, this message translates to:
  /// **'Pilih pengguna'**
  String get bejelujorMembersInvitePickTitle;

  /// No description provided for @bejelujorMembersInvitePickHint.
  ///
  /// In id, this message translates to:
  /// **'Ketik username...'**
  String get bejelujorMembersInvitePickHint;

  /// No description provided for @bejelujorMembersInvitePickPrompt.
  ///
  /// In id, this message translates to:
  /// **'Ketik minimal 2 huruf untuk mencari.'**
  String get bejelujorMembersInvitePickPrompt;

  /// No description provided for @bejelujorMembersInvitePickEmpty.
  ///
  /// In id, this message translates to:
  /// **'Username tidak ditemukan.'**
  String get bejelujorMembersInvitePickEmpty;

  /// No description provided for @bejelujorMembersInvitePickFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat pencarian. Coba lagi ya.'**
  String get bejelujorMembersInvitePickFailed;

  /// CTA konfirmasi multi-pilih di bottom sheet
  ///
  /// In id, this message translates to:
  /// **'{count, plural, =0{Pilih pengguna} =1{Pilih 1 orang} other{Pilih {count} orang}}'**
  String bejelujorMembersInvitePickConfirm(int count);

  /// Kosongkan daftar user terpilih sebelum undang
  ///
  /// In id, this message translates to:
  /// **'Hapus pilihan'**
  String get bejelujorMembersInvitePickClear;

  /// Judul blok undangan link reusable.
  ///
  /// In id, this message translates to:
  /// **'Atau bagikan tautan'**
  String get bejelujorMembersInviteLinkSection;

  /// Label peran editor di undangan/berbagi.
  ///
  /// In id, this message translates to:
  /// **'Editor'**
  String get bejelujorMembersInviteEditor;

  /// Penjelasan singkat peran Editor.
  ///
  /// In id, this message translates to:
  /// **'Dapat melihat dan mengubah data.'**
  String get bejelujorMembersInviteEditorHint;

  /// Label peran pembaca (viewer) di undangan/berbagi.
  ///
  /// In id, this message translates to:
  /// **'Pembaca'**
  String get bejelujorMembersInviteViewer;

  /// Penjelasan singkat peran Pembaca.
  ///
  /// In id, this message translates to:
  /// **'Hanya dapat melihat data.'**
  String get bejelujorMembersInviteViewerHint;

  /// No description provided for @bejelujorMembersInviteLinkEditor.
  ///
  /// In id, this message translates to:
  /// **'Buat tautan Editor'**
  String get bejelujorMembersInviteLinkEditor;

  /// No description provided for @bejelujorMembersInviteLinkViewer.
  ///
  /// In id, this message translates to:
  /// **'Buat tautan Pembaca'**
  String get bejelujorMembersInviteLinkViewer;

  /// No description provided for @bejelujorMembersInviteCreated.
  ///
  /// In id, this message translates to:
  /// **'Link undangan siap dibagikan'**
  String get bejelujorMembersInviteCreated;

  /// No description provided for @bejelujorMembersListSection.
  ///
  /// In id, this message translates to:
  /// **'Anggota'**
  String get bejelujorMembersListSection;

  /// Tanggal anggota diberi akses
  ///
  /// In id, this message translates to:
  /// **'Akses sejak {date}'**
  String bejelujorMembersJoinedAt(String date);

  /// No description provided for @bejelujorMembersRoleOwner.
  ///
  /// In id, this message translates to:
  /// **'Pemilik'**
  String get bejelujorMembersRoleOwner;

  /// No description provided for @bejelujorMembersRoleEditor.
  ///
  /// In id, this message translates to:
  /// **'Editor'**
  String get bejelujorMembersRoleEditor;

  /// No description provided for @bejelujorMembersRoleViewer.
  ///
  /// In id, this message translates to:
  /// **'Pembaca'**
  String get bejelujorMembersRoleViewer;

  /// Judul halaman daftar undangan terarah untuk penerima.
  ///
  /// In id, this message translates to:
  /// **'Undangan silsilah'**
  String get bejelujorPendingInvitesTitle;

  /// No description provided for @bejelujorPendingInvitesEmpty.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada undangan menunggu.'**
  String get bejelujorPendingInvitesEmpty;

  /// Label entry hub ke daftar undangan pending.
  ///
  /// In id, this message translates to:
  /// **'Undangan'**
  String get bejelujorPendingInvitesHubEntry;

  /// No description provided for @bejelujorPendingInvitesAccept.
  ///
  /// In id, this message translates to:
  /// **'Terima'**
  String get bejelujorPendingInvitesAccept;

  /// No description provided for @bejelujorPendingInvitesDecline.
  ///
  /// In id, this message translates to:
  /// **'Tolak'**
  String get bejelujorPendingInvitesDecline;

  /// No description provided for @bejelujorPendingInvitesDeclined.
  ///
  /// In id, this message translates to:
  /// **'Undangan ditolak'**
  String get bejelujorPendingInvitesDeclined;

  /// No description provided for @bejelujorPendingInvitesInvitedBy.
  ///
  /// In id, this message translates to:
  /// **'Dari {name}'**
  String bejelujorPendingInvitesInvitedBy(String name);

  /// No description provided for @bejelujorPendingInvitesExpires.
  ///
  /// In id, this message translates to:
  /// **'Berlaku sampai {date}'**
  String bejelujorPendingInvitesExpires(String date);

  /// No description provided for @bejelujorMembersRevokeTitle.
  ///
  /// In id, this message translates to:
  /// **'Cabut akses?'**
  String get bejelujorMembersRevokeTitle;

  /// No description provided for @bejelujorMembersRevokeBody.
  ///
  /// In id, this message translates to:
  /// **'Orang ini tidak bisa sync silsilah lagi dari akunnya.'**
  String get bejelujorMembersRevokeBody;

  /// No description provided for @bejelujorMembersRevokeConfirm.
  ///
  /// In id, this message translates to:
  /// **'Cabut'**
  String get bejelujorMembersRevokeConfirm;

  /// No description provided for @bejelujorMembersOfflineOnly.
  ///
  /// In id, this message translates to:
  /// **'Anggota hanya untuk silsilah Mode Cloud.'**
  String get bejelujorMembersOfflineOnly;

  /// Judul blok kaitkan person ke profil anggota
  ///
  /// In id, this message translates to:
  /// **'Profil SambasKu'**
  String get bejelujorPersonProfileSection;

  /// Label person yang sudah dikaitkan ke profil
  ///
  /// In id, this message translates to:
  /// **'@{username}'**
  String bejelujorPersonProfileLinked(String username);

  /// No description provided for @bejelujorPersonProfileOpen.
  ///
  /// In id, this message translates to:
  /// **'Buka profil'**
  String get bejelujorPersonProfileOpen;

  /// CTA memilih anggota pohon untuk dikaitkan ke person
  ///
  /// In id, this message translates to:
  /// **'Kaitkan ke anggota'**
  String get bejelujorPersonProfileLink;

  /// No description provided for @bejelujorPersonProfileUnlink.
  ///
  /// In id, this message translates to:
  /// **'Lepas kaitan'**
  String get bejelujorPersonProfileUnlink;

  /// Judul sheet daftar anggota untuk dikaitkan
  ///
  /// In id, this message translates to:
  /// **'Pilih anggota'**
  String get bejelujorPersonProfilePickTitle;

  /// No description provided for @bejelujorPersonProfileEmptyMembers.
  ///
  /// In id, this message translates to:
  /// **'Belum ada anggota lain yang bisa dikaitkan.'**
  String get bejelujorPersonProfileEmptyMembers;

  /// No description provided for @bejelujorPersonProfileLinkDone.
  ///
  /// In id, this message translates to:
  /// **'Profil sudah dikaitkan'**
  String get bejelujorPersonProfileLinkDone;

  /// No description provided for @bejelujorPersonProfileUnlinkDone.
  ///
  /// In id, this message translates to:
  /// **'Kaitan profil dilepas'**
  String get bejelujorPersonProfileUnlinkDone;

  /// No description provided for @bejelujorPersonProfileError.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengkaitkan profil. Coba lagi nanti ya.'**
  String get bejelujorPersonProfileError;

  /// No description provided for @bejelujorMembersErrorGeneric.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat anggota. Coba lagi nanti ya.'**
  String get bejelujorMembersErrorGeneric;

  /// No description provided for @bejelujorMembersErrorForbidden.
  ///
  /// In id, this message translates to:
  /// **'Hanya pemilik yang bisa mengelola undangan.'**
  String get bejelujorMembersErrorForbidden;

  /// No description provided for @bejelujorMembersInviteExpired.
  ///
  /// In id, this message translates to:
  /// **'Undangan sudah kedaluwarsa. Minta link baru ya.'**
  String get bejelujorMembersInviteExpired;

  /// No description provided for @bejelujorMembersInviteMissing.
  ///
  /// In id, this message translates to:
  /// **'Undangan tidak ditemukan atau sudah dicabut.'**
  String get bejelujorMembersInviteMissing;

  /// Accept directed invite as wrong user
  ///
  /// In id, this message translates to:
  /// **'Undangan ini ditujukan ke akun lain.'**
  String get bejelujorMembersInviteNotForYou;

  /// Accept invite when same tree id already cached under another local account
  ///
  /// In id, this message translates to:
  /// **'Silsilah ini sudah ada di HP untuk akun lain. Login akun itu, atau terima undangan di perangkat lain.'**
  String get bejelujorMembersInviteLocalCollision;

  /// No description provided for @bejelujorMembersLoginRequired.
  ///
  /// In id, this message translates to:
  /// **'Login dulu untuk menerima undangan.'**
  String get bejelujorMembersLoginRequired;

  /// No description provided for @bejelujorMembersAcceptTitle.
  ///
  /// In id, this message translates to:
  /// **'Terima undangan'**
  String get bejelujorMembersAcceptTitle;

  /// Penjelasan singkat sebelum menerima undangan.
  ///
  /// In id, this message translates to:
  /// **'Kamu diundang bergabung ke silsilah keluarga. Setelah diterima, silsilah muncul di daftar kamu.'**
  String get bejelujorMembersAcceptBody;

  /// No description provided for @bejelujorMembersAcceptAction.
  ///
  /// In id, this message translates to:
  /// **'Terima undangan'**
  String get bejelujorMembersAcceptAction;

  /// No description provided for @bejelujorMembersAcceptBusy.
  ///
  /// In id, this message translates to:
  /// **'Menerima...'**
  String get bejelujorMembersAcceptBusy;

  /// No description provided for @bejelujorMembersAcceptDone.
  ///
  /// In id, this message translates to:
  /// **'Kamu sudah bergabung.'**
  String get bejelujorMembersAcceptDone;

  /// No description provided for @bejelujorMembersAlreadyOwner.
  ///
  /// In id, this message translates to:
  /// **'Kamu sudah pemilik silsilah ini.'**
  String get bejelujorMembersAlreadyOwner;

  /// No description provided for @bejelujorSyncSyncing.
  ///
  /// In id, this message translates to:
  /// **'Menyinkronkan'**
  String get bejelujorSyncSyncing;

  /// No description provided for @bejelujorSyncPending.
  ///
  /// In id, this message translates to:
  /// **'{count} perubahan belum terkirim'**
  String bejelujorSyncPending(int count);

  /// Toast saat sync mendapati akses silsilah dicabut/dihapus; cache lokal dibuang, balik ke hub
  ///
  /// In id, this message translates to:
  /// **'Kamu sudah tidak punya akses ke silsilah ini.'**
  String get bejelujorTreeAccessLost;

  /// Item menu titik tiga silsilah cloud: tarik lalu kirim perubahan
  ///
  /// In id, this message translates to:
  /// **'Sinkronkan sekarang'**
  String get bejelujorSyncNowAction;

  /// Semantics hint chip sync silsilah saat ada perubahan tertunda
  ///
  /// In id, this message translates to:
  /// **'Ketuk untuk kirim perubahan ke server'**
  String get bejelujorSyncTapHint;

  /// Pesan error sync manual selain masalah jaringan
  ///
  /// In id, this message translates to:
  /// **'Gagal menyinkronkan silsilah. Coba lagi nanti ya.'**
  String get bejelujorSyncErrorGeneric;

  /// No description provided for @bejelujorLogoutPendingTitle.
  ///
  /// In id, this message translates to:
  /// **'Ada perubahan belum terkirim'**
  String get bejelujorLogoutPendingTitle;

  /// No description provided for @bejelujorLogoutPendingBody.
  ///
  /// In id, this message translates to:
  /// **'{count} perubahan silsilah belum terkirim. Perubahan itu tetap tersimpan di HP ini dan terkirim saat kamu login lagi dengan akun ini, lalu membuka silsilahnya.'**
  String bejelujorLogoutPendingBody(int count);

  /// No description provided for @bejelujorLogoutPendingConfirm.
  ///
  /// In id, this message translates to:
  /// **'Tetap logout'**
  String get bejelujorLogoutPendingConfirm;

  /// No description provided for @bejelujorRenameTreeTitle.
  ///
  /// In id, this message translates to:
  /// **'Ganti nama silsilah'**
  String get bejelujorRenameTreeTitle;

  /// No description provided for @bejelujorRenameTreeSave.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get bejelujorRenameTreeSave;

  /// No description provided for @bejelujorRenameTreeTooLong.
  ///
  /// In id, this message translates to:
  /// **'Nama maksimal 120 huruf ya.'**
  String get bejelujorRenameTreeTooLong;

  /// No description provided for @bejelujorAddRelation.
  ///
  /// In id, this message translates to:
  /// **'Tambah relasi'**
  String get bejelujorAddRelation;

  /// Sheet pilih pasangan saat orang sumber punya lebih dari satu perkawinan
  ///
  /// In id, this message translates to:
  /// **'Anak ini dari pasangan yang mana?'**
  String get bejelujorChildPickPartner;

  /// No description provided for @bejelujorRelationSpouse.
  ///
  /// In id, this message translates to:
  /// **'Pasangan'**
  String get bejelujorRelationSpouse;

  /// No description provided for @bejelujorRelationHusband.
  ///
  /// In id, this message translates to:
  /// **'Suami'**
  String get bejelujorRelationHusband;

  /// No description provided for @bejelujorRelationWife.
  ///
  /// In id, this message translates to:
  /// **'Istri'**
  String get bejelujorRelationWife;

  /// No description provided for @bejelujorRelationSon.
  ///
  /// In id, this message translates to:
  /// **'Anak laki-laki'**
  String get bejelujorRelationSon;

  /// No description provided for @bejelujorRelationDaughter.
  ///
  /// In id, this message translates to:
  /// **'Anak perempuan'**
  String get bejelujorRelationDaughter;

  /// No description provided for @bejelujorRelationChild.
  ///
  /// In id, this message translates to:
  /// **'Anak'**
  String get bejelujorRelationChild;

  /// Shortcut tambah relasi: saudara kandung laki-laki
  ///
  /// In id, this message translates to:
  /// **'Saudara laki-laki'**
  String get bejelujorRelationBrother;

  /// Shortcut tambah relasi: saudara kandung perempuan
  ///
  /// In id, this message translates to:
  /// **'Saudara perempuan'**
  String get bejelujorRelationSister;

  /// No description provided for @bejelujorRelationFather.
  ///
  /// In id, this message translates to:
  /// **'Ayah'**
  String get bejelujorRelationFather;

  /// No description provided for @bejelujorRelationMother.
  ///
  /// In id, this message translates to:
  /// **'Ibu'**
  String get bejelujorRelationMother;

  /// No description provided for @bejelujorRelationParent.
  ///
  /// In id, this message translates to:
  /// **'Orang tua'**
  String get bejelujorRelationParent;

  /// No description provided for @bejelujorNewPerson.
  ///
  /// In id, this message translates to:
  /// **'Buat baru'**
  String get bejelujorNewPerson;

  /// No description provided for @bejelujorPickExisting.
  ///
  /// In id, this message translates to:
  /// **'Pilih yang sudah ada'**
  String get bejelujorPickExisting;

  /// No description provided for @bejelujorPersonNameHint.
  ///
  /// In id, this message translates to:
  /// **'Nama (opsional)'**
  String get bejelujorPersonNameHint;

  /// No description provided for @bejelujorPersonNamePartsShow.
  ///
  /// In id, this message translates to:
  /// **'Lihat bagian nama'**
  String get bejelujorPersonNamePartsShow;

  /// No description provided for @bejelujorPersonNamePartsHide.
  ///
  /// In id, this message translates to:
  /// **'Sembunyikan bagian nama'**
  String get bejelujorPersonNamePartsHide;

  /// No description provided for @bejelujorPersonPrefixHint.
  ///
  /// In id, this message translates to:
  /// **'Awalan (Pak Haji, Datuk)'**
  String get bejelujorPersonPrefixHint;

  /// No description provided for @bejelujorPersonGivenHint.
  ///
  /// In id, this message translates to:
  /// **'Nama depan / given'**
  String get bejelujorPersonGivenHint;

  /// No description provided for @bejelujorPersonSurnameHint.
  ///
  /// In id, this message translates to:
  /// **'Nama belakang / marga'**
  String get bejelujorPersonSurnameHint;

  /// No description provided for @bejelujorPersonSuffixHint.
  ///
  /// In id, this message translates to:
  /// **'Akhiran (Jr., III)'**
  String get bejelujorPersonSuffixHint;

  /// Julukan tunggal sehari-hari. Beda dari petuturan Panggilan (Paklong/Maklong).
  ///
  /// In id, this message translates to:
  /// **'Nama panggilan / julukan'**
  String get bejelujorPersonNicknameHint;

  /// Label pilihan jenis kelamin di form edit orang.
  ///
  /// In id, this message translates to:
  /// **'Jenis kelamin'**
  String get bejelujorSexLabel;

  /// No description provided for @bejelujorSexMale.
  ///
  /// In id, this message translates to:
  /// **'Laki-laki'**
  String get bejelujorSexMale;

  /// No description provided for @bejelujorSexFemale.
  ///
  /// In id, this message translates to:
  /// **'Perempuan'**
  String get bejelujorSexFemale;

  /// No description provided for @bejelujorSexUnknown.
  ///
  /// In id, this message translates to:
  /// **'Tidak diketahui'**
  String get bejelujorSexUnknown;

  /// Judul bagian kontak di form edit orang.
  ///
  /// In id, this message translates to:
  /// **'Kontak'**
  String get bejelujorContactSection;

  /// No description provided for @bejelujorContactManualHint.
  ///
  /// In id, this message translates to:
  /// **'Ketik manual. Aplikasi tidak membaca buku telepon.'**
  String get bejelujorContactManualHint;

  /// No description provided for @bejelujorContactAdd.
  ///
  /// In id, this message translates to:
  /// **'Tambah kontak'**
  String get bejelujorContactAdd;

  /// No description provided for @bejelujorContactValueHint.
  ///
  /// In id, this message translates to:
  /// **'Nomor, email, atau tautan'**
  String get bejelujorContactValueHint;

  /// No description provided for @bejelujorContactRemove.
  ///
  /// In id, this message translates to:
  /// **'Hapus kontak'**
  String get bejelujorContactRemove;

  /// No description provided for @bejelujorContactPhone.
  ///
  /// In id, this message translates to:
  /// **'Telepon'**
  String get bejelujorContactPhone;

  /// No description provided for @bejelujorContactEmail.
  ///
  /// In id, this message translates to:
  /// **'Email'**
  String get bejelujorContactEmail;

  /// No description provided for @bejelujorContactWhatsapp.
  ///
  /// In id, this message translates to:
  /// **'WhatsApp'**
  String get bejelujorContactWhatsapp;

  /// No description provided for @bejelujorContactInstagram.
  ///
  /// In id, this message translates to:
  /// **'Instagram'**
  String get bejelujorContactInstagram;

  /// No description provided for @bejelujorContactFacebook.
  ///
  /// In id, this message translates to:
  /// **'Facebook'**
  String get bejelujorContactFacebook;

  /// No description provided for @bejelujorContactTiktok.
  ///
  /// In id, this message translates to:
  /// **'TikTok'**
  String get bejelujorContactTiktok;

  /// No description provided for @bejelujorContactYoutube.
  ///
  /// In id, this message translates to:
  /// **'YouTube'**
  String get bejelujorContactYoutube;

  /// No description provided for @bejelujorContactWebsite.
  ///
  /// In id, this message translates to:
  /// **'Situs'**
  String get bejelujorContactWebsite;

  /// No description provided for @bejelujorContactOther.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get bejelujorContactOther;

  /// Judul bagian petuturan panggilan kekerabatan Sambas (Paklong, Maklong, dsb.) di form edit orang.
  ///
  /// In id, this message translates to:
  /// **'Panggilan'**
  String get bejelujorAppellationsSection;

  /// Keterangan singkat di atas daftar panggilan
  ///
  /// In id, this message translates to:
  /// **'Petuturan kekerabatan khas Sambas, contoh: Paklong, Maklong, Pakngah. Boleh lebih dari satu.'**
  String get bejelujorAppellationsHint;

  /// Hint input panggilan satu baris
  ///
  /// In id, this message translates to:
  /// **'Panggilan (mis. Paklong)'**
  String get bejelujorAppellationsValueHint;

  /// Tombol tambah panggilan baru
  ///
  /// In id, this message translates to:
  /// **'Tambah panggilan'**
  String get bejelujorAppellationsAdd;

  /// Label semantic hapus satu panggilan
  ///
  /// In id, this message translates to:
  /// **'Hapus panggilan'**
  String get bejelujorAppellationsRemove;

  /// Judul bagian gelar adat (Phase 6C) di form edit orang
  ///
  /// In id, this message translates to:
  /// **'Gelar adat'**
  String get bejelujorPersonTitlesSection;

  /// Keterangan singkat di atas daftar gelar adat
  ///
  /// In id, this message translates to:
  /// **'Gelar adat yang pernah kamu terima, misalnya panglima, datuk. Boleh lebih dari satu, boleh isi tanggal.'**
  String get bejelujorPersonTitlesHint;

  /// Hint input nama gelar adat
  ///
  /// In id, this message translates to:
  /// **'Nama gelar'**
  String get bejelujorPersonTitlesTitleHint;

  /// Hint input pemberi gelar (teks bebas)
  ///
  /// In id, this message translates to:
  /// **'Diberikan oleh (opsional)'**
  String get bejelujorPersonTitlesGrantedByHint;

  /// Hint input catatan gelar adat
  ///
  /// In id, this message translates to:
  /// **'Catatan (opsional)'**
  String get bejelujorPersonTitlesNoteHint;

  /// Tombol tambah baris gelar adat
  ///
  /// In id, this message translates to:
  /// **'Tambah gelar'**
  String get bejelujorPersonTitlesAdd;

  /// Label semantic hapus satu gelar adat
  ///
  /// In id, this message translates to:
  /// **'Hapus gelar'**
  String get bejelujorPersonTitlesRemove;

  /// Judul section marga di sheet orang Bejelujor
  ///
  /// In id, this message translates to:
  /// **'Marga / suku'**
  String get bejelujorClansSection;

  /// Petunjuk singkat di bawah judul section marga
  ///
  /// In id, this message translates to:
  /// **'Marga atau suku yang kamu miliki. Boleh lebih dari satu, misalnya dari lahir dan dari kawin.'**
  String get bejelujorClansHint;

  /// Tombol menambah link marga di sheet orang
  ///
  /// In id, this message translates to:
  /// **'Tambah marga'**
  String get bejelujorClansAdd;

  /// Label semantic melepas link marga dari orang (bukan hapus katalog)
  ///
  /// In id, this message translates to:
  /// **'Hapus dari orang ini'**
  String get bejelujorClansRemove;

  /// Hint field buat marga baru
  ///
  /// In id, this message translates to:
  /// **'Nama marga'**
  String get bejelujorClanNameHint;

  /// Aksi di sheet pilih: buka form buat marga
  ///
  /// In id, this message translates to:
  /// **'Buat marga baru'**
  String get bejelujorClanCreate;

  /// Label jenis perolehan marga: lahir
  ///
  /// In id, this message translates to:
  /// **'Dari lahir'**
  String get bejelujorClanAcquiredBirth;

  /// Label jenis perolehan marga: kawin
  ///
  /// In id, this message translates to:
  /// **'Dari kawin'**
  String get bejelujorClanAcquiredMarriage;

  /// Label jenis perolehan marga: angkat
  ///
  /// In id, this message translates to:
  /// **'Dari angkat'**
  String get bejelujorClanAcquiredAdoption;

  /// Judul sheet pilih atau buat marga
  ///
  /// In id, this message translates to:
  /// **'Pilih marga'**
  String get bejelujorClanPickTitle;

  /// Judul sheet pilih jenis perolehan marga
  ///
  /// In id, this message translates to:
  /// **'Cara memperoleh'**
  String get bejelujorClanAcquiredTitle;

  /// No description provided for @bejelujorSave.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get bejelujorSave;

  /// No description provided for @bejelujorErrorCycle.
  ///
  /// In id, this message translates to:
  /// **'Relasi ini bikin silsilah berputar. Coba orang lain.'**
  String get bejelujorErrorCycle;

  /// No description provided for @bejelujorErrorSelfLink.
  ///
  /// In id, this message translates to:
  /// **'Orang tidak bisa dihubungkan ke dirinya sendiri.'**
  String get bejelujorErrorSelfLink;

  /// Gagal tambah saudara karena from-person tanpa parent di graph
  ///
  /// In id, this message translates to:
  /// **'Orang ini belum punya orang tua di silsilah. Tambah ayah atau ibu dulu baru saudara.'**
  String get bejelujorErrorNoParentsForSibling;

  /// Cegah pasangan antara parent dan child di data
  ///
  /// In id, this message translates to:
  /// **'Orang tua dan anak tidak bisa dijadikan pasangan. Pakai relasi ayah/ibu atau anak.'**
  String get bejelujorErrorParentChildMarriage;

  /// Tolak menambah anak yang sudah punya perkawinan lain dengan orang tua yang sama
  ///
  /// In id, this message translates to:
  /// **'Orang ini sudah anak di pasangan lain. Pilih pasangan yang sama.'**
  String get bejelujorErrorChildOtherMarriage;

  /// Gagal taut relasi karena sex orang existing bertentangan inferensi role
  ///
  /// In id, this message translates to:
  /// **'Jenis kelamin orang ini tidak cocok dengan peran relasi (misalnya ibu tapi tercatat laki-laki). Ubah jenis kelamin di profil orang dulu.'**
  String get bejelujorErrorSexRoleMismatch;

  /// Judul section pilih pasangan ayah-ibu untuk anak (poligami)
  ///
  /// In id, this message translates to:
  /// **'Pasangan ortu'**
  String get bejelujorParentCoupleSectionTitle;

  /// Subjudul section pasangan ortu di person sheet
  ///
  /// In id, this message translates to:
  /// **'Anak dicatat di bawah pasangan ini di pohon.'**
  String get bejelujorParentCoupleSectionHint;

  /// Tombol buka sheet ganti pasangan ortu
  ///
  /// In id, this message translates to:
  /// **'Ganti'**
  String get bejelujorParentCoupleChange;

  /// Badge pasangan ortu yang sedang dipakai untuk anak
  ///
  /// In id, this message translates to:
  /// **'Aktif'**
  String get bejelujorParentCoupleCurrent;

  /// Label satu baris dua nama ortu
  ///
  /// In id, this message translates to:
  /// **'{parent1} · {parent2}'**
  String bejelujorParentCoupleLabel(String parent1, String parent2);

  /// Judul konfirmasi pindah anak ke pasangan ortu lain
  ///
  /// In id, this message translates to:
  /// **'Pindahkan ke pasangan ini?'**
  String get bejelujorReassignChildCoupleTitle;

  /// Isi konfirmasi reassign anak
  ///
  /// In id, this message translates to:
  /// **'Anak akan dicatat di bawah {coupleLabel}. Relasi ke pasangan ortu sebelumnya dilepas.'**
  String bejelujorReassignChildCoupleBody(String coupleLabel);

  /// Tombol setuju pindah anak ke pasangan ortu
  ///
  /// In id, this message translates to:
  /// **'Pindahkan'**
  String get bejelujorReassignChildCoupleConfirm;

  /// No description provided for @bejelujorDeletePersonTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus orang ini?'**
  String get bejelujorDeletePersonTitle;

  /// No description provided for @bejelujorDeletePersonBody.
  ///
  /// In id, this message translates to:
  /// **'Relasi ke orang ini akan dilepas.'**
  String get bejelujorDeletePersonBody;

  /// Judul sheet konfirmasi hapus banyak orang dari daftar
  ///
  /// In id, this message translates to:
  /// **'{count, plural, =1{Hapus 1 orang?} other{Hapus {count} orang?}}'**
  String bejelujorDeletePersonsTitle(int count);

  /// Isi sheet hapus banyak. Keturunan yang tidak dicentang tidak ikut.
  ///
  /// In id, this message translates to:
  /// **'Relasi mereka dilepas. Orang yang tidak dipilih tetap ada.'**
  String get bejelujorDeletePersonsBody;

  /// Tombol hapus di bar pilihan daftar
  ///
  /// In id, this message translates to:
  /// **'{count, plural, =1{Hapus 1 orang} other{Hapus {count} orang}}'**
  String bejelujorDeletePersonsAction(int count);

  /// Label tombol hapus saat proses berjalan
  ///
  /// In id, this message translates to:
  /// **'Menghapus...'**
  String get bejelujorDeletePersonsBusy;

  /// Toast setelah hapus banyak berhasil
  ///
  /// In id, this message translates to:
  /// **'{count, plural, =1{1 orang dihapus.} other{{count} orang dihapus.}}'**
  String bejelujorDeletePersonsDone(int count);

  /// Sheet error bila hapus banyak gagal
  ///
  /// In id, this message translates to:
  /// **'Orang belum terhapus. Coba lagi.'**
  String get bejelujorDeletePersonsFailed;

  /// Tombol centang semua orang yang sedang tampil di daftar
  ///
  /// In id, this message translates to:
  /// **'Pilih semua'**
  String get bejelujorListSelectAll;

  /// No description provided for @bejelujorDataLocalNotice.
  ///
  /// In id, this message translates to:
  /// **'Data silsilah tersimpan di perangkat ini sampai kamu export atau sync nanti.'**
  String get bejelujorDataLocalNotice;

  /// Aksesibilitas foto utama orang di Bejelujor
  ///
  /// In id, this message translates to:
  /// **'Foto utama'**
  String get bejelujorPrimaryPhoto;

  /// Tombol pilih foto utama dari kamera atau galeri
  ///
  /// In id, this message translates to:
  /// **'Ganti foto utama'**
  String get bejelujorChangePrimaryPhoto;

  /// Checkbox status hidup. Jika tidak dicentang, tanggal meninggal bisa diisi.
  ///
  /// In id, this message translates to:
  /// **'Masih hidup'**
  String get bejelujorLivingStatus;

  /// Opsi status perkawinan: bercerai.
  ///
  /// In id, this message translates to:
  /// **'Bercerai'**
  String get bejelujorDivorced;

  /// Judul bottomsheet pilih status perkawinan pasangan.
  ///
  /// In id, this message translates to:
  /// **'Status perkawinan'**
  String get bejelujorSpouseStatusTitle;

  /// Opsi status perkawinan: masih menikah.
  ///
  /// In id, this message translates to:
  /// **'Menikah'**
  String get bejelujorSpouseStatusMarried;

  /// Judul picker cara perkawinan pasangan (Phase 6B).
  ///
  /// In id, this message translates to:
  /// **'Cara kawin'**
  String get bejelujorMarriageKindTitle;

  /// Opsi kosong untuk cara kawin.
  ///
  /// In id, this message translates to:
  /// **'Belum diisi'**
  String get bejelujorMarriageKindUnset;

  /// Cara kawin: resmi/catat negara.
  ///
  /// In id, this message translates to:
  /// **'Resmi'**
  String get bejelujorMarriageKindResmi;

  /// Cara kawin: adat.
  ///
  /// In id, this message translates to:
  /// **'Adat'**
  String get bejelujorMarriageKindAdat;

  /// Cara kawin: siri.
  ///
  /// In id, this message translates to:
  /// **'Siri'**
  String get bejelujorMarriageKindSiri;

  /// Cara kawin: kawin lari.
  ///
  /// In id, this message translates to:
  /// **'Kawin lari'**
  String get bejelujorMarriageKindKawinLari;

  /// Cara kawin: tidak tercatat.
  ///
  /// In id, this message translates to:
  /// **'Tidak tercatat'**
  String get bejelujorMarriageKindTidakTercatat;

  /// No description provided for @bejelujorEventMarriage.
  ///
  /// In id, this message translates to:
  /// **'Menikah'**
  String get bejelujorEventMarriage;

  /// No description provided for @bejelujorAlbumSection.
  ///
  /// In id, this message translates to:
  /// **'Album foto'**
  String get bejelujorAlbumSection;

  /// No description provided for @bejelujorAlbumAdd.
  ///
  /// In id, this message translates to:
  /// **'Tambah foto'**
  String get bejelujorAlbumAdd;

  /// No description provided for @bejelujorAlbumSetPrimary.
  ///
  /// In id, this message translates to:
  /// **'Jadikan foto utama'**
  String get bejelujorAlbumSetPrimary;

  /// No description provided for @bejelujorAlbumDelete.
  ///
  /// In id, this message translates to:
  /// **'Hapus foto'**
  String get bejelujorAlbumDelete;

  /// No description provided for @bejelujorAlbumDeleteTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus foto ini?'**
  String get bejelujorAlbumDeleteTitle;

  /// No description provided for @bejelujorAlbumDeleteBody.
  ///
  /// In id, this message translates to:
  /// **'Foto dihapus dari album. Tindakan ini tidak bisa dibatalkan.'**
  String get bejelujorAlbumDeleteBody;

  /// No description provided for @bejelujorAlbumDeleteConfirm.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get bejelujorAlbumDeleteConfirm;

  /// Aksi album: buka sheet caption/sumber/tempat/tanggal ambil.
  ///
  /// In id, this message translates to:
  /// **'Edit info foto'**
  String get bejelujorMediaMetaAction;

  /// No description provided for @bejelujorMediaMetaTitle.
  ///
  /// In id, this message translates to:
  /// **'Info foto'**
  String get bejelujorMediaMetaTitle;

  /// No description provided for @bejelujorMediaMetaSave.
  ///
  /// In id, this message translates to:
  /// **'Simpan info'**
  String get bejelujorMediaMetaSave;

  /// No description provided for @bejelujorMediaCaptionLabel.
  ///
  /// In id, this message translates to:
  /// **'Keterangan'**
  String get bejelujorMediaCaptionLabel;

  /// No description provided for @bejelujorMediaCaptionHint.
  ///
  /// In id, this message translates to:
  /// **'Misal: resepsi di rumah nenek'**
  String get bejelujorMediaCaptionHint;

  /// No description provided for @bejelujorMediaSourceLabel.
  ///
  /// In id, this message translates to:
  /// **'Sumber'**
  String get bejelujorMediaSourceLabel;

  /// No description provided for @bejelujorMediaSourceHint.
  ///
  /// In id, this message translates to:
  /// **'Misal: koleksi keluarga, studio Udin'**
  String get bejelujorMediaSourceHint;

  /// No description provided for @bejelujorMediaPlaceLabel.
  ///
  /// In id, this message translates to:
  /// **'Tempat ambil'**
  String get bejelujorMediaPlaceLabel;

  /// No description provided for @bejelujorMediaPlaceHint.
  ///
  /// In id, this message translates to:
  /// **'Kota atau desa (teks bebas)'**
  String get bejelujorMediaPlaceHint;

  /// No description provided for @bejelujorMediaTakenHint.
  ///
  /// In id, this message translates to:
  /// **'Tanggal ambil (opsional)'**
  String get bejelujorMediaTakenHint;

  /// Aksi album: pilih siapa yang muncul di foto.
  ///
  /// In id, this message translates to:
  /// **'Tag orang di foto'**
  String get bejelujorMediaTagsAction;

  /// No description provided for @bejelujorMediaTagsTitle.
  ///
  /// In id, this message translates to:
  /// **'Siapa di foto ini?'**
  String get bejelujorMediaTagsTitle;

  /// No description provided for @bejelujorMediaTagsSave.
  ///
  /// In id, this message translates to:
  /// **'Simpan tag'**
  String get bejelujorMediaTagsSave;

  /// Judul halaman galeri silsilah + tooltip tombol overlay.
  ///
  /// In id, this message translates to:
  /// **'Galeri foto'**
  String get bejelujorGalleryTitle;

  /// Empty state grid galeri tree.
  ///
  /// In id, this message translates to:
  /// **'Belum ada foto di silsilah ini. Tambah dari album orang dulu ya.'**
  String get bejelujorGalleryEmpty;

  /// Semantics tile galeri tanpa nama orang.
  ///
  /// In id, this message translates to:
  /// **'Foto silsilah'**
  String get bejelujorGalleryPhotoSemantics;

  /// Tombol menu orang: buka kalkulator relasi.
  ///
  /// In id, this message translates to:
  /// **'Hubungan dengan…'**
  String get bejelujorKinshipAction;

  /// Judul sheet pilih orang untuk bandingkan hubungan.
  ///
  /// In id, this message translates to:
  /// **'Pilih orang kedua'**
  String get bejelujorKinshipPickTitle;

  /// No description provided for @bejelujorKinshipResultTitle.
  ///
  /// In id, this message translates to:
  /// **'Hubungan'**
  String get bejelujorKinshipResultTitle;

  /// No description provided for @bejelujorKinshipSelf.
  ///
  /// In id, this message translates to:
  /// **'Orang yang sama'**
  String get bejelujorKinshipSelf;

  /// A adalah leluhur B.
  ///
  /// In id, this message translates to:
  /// **'{nameA} leluhur {nameB} ({count, plural, =1{1 generasi} other{{count} generasi}} ke atas)'**
  String bejelujorKinshipAncestor(String nameA, String nameB, int count);

  /// A adalah keturunan B.
  ///
  /// In id, this message translates to:
  /// **'{nameA} keturunan {nameB} ({count, plural, =1{1 generasi} other{{count} generasi}} ke bawah)'**
  String bejelujorKinshipDescendant(String nameA, String nameB, int count);

  /// No description provided for @bejelujorKinshipSibling.
  ///
  /// In id, this message translates to:
  /// **'Saudara kandung'**
  String get bejelujorKinshipSibling;

  /// No description provided for @bejelujorKinshipHalfSibling.
  ///
  /// In id, this message translates to:
  /// **'Saudara seayah atau seibu'**
  String get bejelujorKinshipHalfSibling;

  /// degree 1=misan, 2=mindoan; removed teks tambahan atau kosong.
  ///
  /// In id, this message translates to:
  /// **'Sepupu {degree}x{removed}'**
  String bejelujorKinshipCousin(int degree, String removed);

  /// Sisipan removed untuk sepupu.
  ///
  /// In id, this message translates to:
  /// **', {count}x dihilangkan'**
  String bejelujorKinshipCousinRemoved(int count);

  /// No description provided for @bejelujorKinshipCousinMisanHint.
  ///
  /// In id, this message translates to:
  /// **' (misan)'**
  String get bejelujorKinshipCousinMisanHint;

  /// No description provided for @bejelujorKinshipCousinMindoanHint.
  ///
  /// In id, this message translates to:
  /// **' (mindoan)'**
  String get bejelujorKinshipCousinMindoanHint;

  /// No description provided for @bejelujorKinshipUnrelated.
  ///
  /// In id, this message translates to:
  /// **'Belum ada hubungan di silsilah ini'**
  String get bejelujorKinshipUnrelated;

  /// Menu orang: buat markdown Modified Register lalu share.
  ///
  /// In id, this message translates to:
  /// **'Buku keturunan'**
  String get bejelujorDescendantBookAction;

  /// No description provided for @bejelujorDescendantBookShareFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal membuat buku keturunan'**
  String get bejelujorDescendantBookShareFailed;

  /// Menu orang: buka bagan leluhur (ancestor fan chart).
  ///
  /// In id, this message translates to:
  /// **'Bagan leluhur'**
  String get bejelujorFanChartAction;

  /// No description provided for @bejelujorFanChartTitle.
  ///
  /// In id, this message translates to:
  /// **'Bagan leluhur'**
  String get bejelujorFanChartTitle;

  /// Chip kedalaman leluhur di bagan leluhur.
  ///
  /// In id, this message translates to:
  /// **'{count} gen'**
  String bejelujorFanChartGenerations(int count);

  /// No description provided for @bejelujorFanChartMissingFocal.
  ///
  /// In id, this message translates to:
  /// **'Orang fokus tidak ada di silsilah ini'**
  String get bejelujorFanChartMissingFocal;

  /// No description provided for @bejelujorFanChartEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada data untuk digambar'**
  String get bejelujorFanChartEmpty;

  /// Judul section kronologi di person sheet.
  ///
  /// In id, this message translates to:
  /// **'Linimasa'**
  String get bejelujorTimelineSection;

  /// No description provided for @bejelujorTimelineEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada peristiwa bertanggal'**
  String get bejelujorTimelineEmpty;

  /// No description provided for @bejelujorTimelinePhoto.
  ///
  /// In id, this message translates to:
  /// **'Foto'**
  String get bejelujorTimelinePhoto;

  /// Usia saat peristiwa di linimasa.
  ///
  /// In id, this message translates to:
  /// **'usia {years} tahun'**
  String bejelujorTimelineAgeAt(int years);

  /// Aksi share PDF buku keturunan / bagan leluhur.
  ///
  /// In id, this message translates to:
  /// **'Bagikan PDF'**
  String get bejelujorPdfShareAction;

  /// No description provided for @bejelujorPdfShareFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal membuat PDF'**
  String get bejelujorPdfShareFailed;

  /// Tagline footer dokumen PDF Bejelujor.
  ///
  /// In id, this message translates to:
  /// **'Rumah Digital untuk Bahasa dan Budaya Sambas'**
  String get bejelujorPdfBrandTagline;

  /// Menu orang: buat PDF profil (identitas, pasangan, anak, event, galeri).
  ///
  /// In id, this message translates to:
  /// **'Cetak data personal'**
  String get bejelujorPersonProfilePdfAction;

  /// No description provided for @bejelujorPdfSectionIdentity.
  ///
  /// In id, this message translates to:
  /// **'Identitas'**
  String get bejelujorPdfSectionIdentity;

  /// No description provided for @bejelujorPdfSectionParents.
  ///
  /// In id, this message translates to:
  /// **'Orang tua'**
  String get bejelujorPdfSectionParents;

  /// No description provided for @bejelujorPdfSectionSpouses.
  ///
  /// In id, this message translates to:
  /// **'Pasangan'**
  String get bejelujorPdfSectionSpouses;

  /// No description provided for @bejelujorPdfSectionChildren.
  ///
  /// In id, this message translates to:
  /// **'Anak'**
  String get bejelujorPdfSectionChildren;

  /// No description provided for @bejelujorPdfSectionEvents.
  ///
  /// In id, this message translates to:
  /// **'Peristiwa'**
  String get bejelujorPdfSectionEvents;

  /// No description provided for @bejelujorPdfSectionContacts.
  ///
  /// In id, this message translates to:
  /// **'Kontak'**
  String get bejelujorPdfSectionContacts;

  /// No description provided for @bejelujorPdfSectionAppellations.
  ///
  /// In id, this message translates to:
  /// **'Panggilan'**
  String get bejelujorPdfSectionAppellations;

  /// No description provided for @bejelujorPdfSectionGallery.
  ///
  /// In id, this message translates to:
  /// **'Galeri'**
  String get bejelujorPdfSectionGallery;

  /// No description provided for @bejelujorPdfFieldSex.
  ///
  /// In id, this message translates to:
  /// **'Jenis kelamin'**
  String get bejelujorPdfFieldSex;

  /// No description provided for @bejelujorPdfFieldLiving.
  ///
  /// In id, this message translates to:
  /// **'Status hidup'**
  String get bejelujorPdfFieldLiving;

  /// No description provided for @bejelujorPdfEmptySection.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada data'**
  String get bejelujorPdfEmptySection;

  /// No description provided for @bejelujorPdfDeceased.
  ///
  /// In id, this message translates to:
  /// **'Meninggal dunia'**
  String get bejelujorPdfDeceased;

  /// Baris pasangan di PDF profil.
  ///
  /// In id, this message translates to:
  /// **'Menikah dengan {name}'**
  String bejelujorPdfMarriageWith(String name);

  /// Tanda perkawinan kerabat di kartu. Cabang tidak disatukan.
  ///
  /// In id, this message translates to:
  /// **'Pasangan: {name}'**
  String bejelujorKinSpouse(String name);

  /// Semantics tombol shortcut pindah POV ke pasangan kerabat di kartu terpilih.
  ///
  /// In id, this message translates to:
  /// **'Lihat silsilah {name}'**
  String bejelujorKinSpouseGoPov(String name);

  /// No description provided for @bejelujorEventBirth.
  ///
  /// In id, this message translates to:
  /// **'Lahir'**
  String get bejelujorEventBirth;

  /// No description provided for @bejelujorEventDeath.
  ///
  /// In id, this message translates to:
  /// **'Meninggal'**
  String get bejelujorEventDeath;

  /// Section peristiwa hidup GEDCOM (GRAD/OCCU/EVEN) di person sheet.
  ///
  /// In id, this message translates to:
  /// **'Peristiwa'**
  String get bejelujorLifeEventsSection;

  /// No description provided for @bejelujorLifeEventsHint.
  ///
  /// In id, this message translates to:
  /// **'Catat lulus, kerja, penghargaan, atau peristiwa lain.'**
  String get bejelujorLifeEventsHint;

  /// No description provided for @bejelujorEventGraduation.
  ///
  /// In id, this message translates to:
  /// **'Lulus sekolah / kuliah'**
  String get bejelujorEventGraduation;

  /// No description provided for @bejelujorEventOccupation.
  ///
  /// In id, this message translates to:
  /// **'Mulai kerja'**
  String get bejelujorEventOccupation;

  /// No description provided for @bejelujorEventAward.
  ///
  /// In id, this message translates to:
  /// **'Mendapat penghargaan'**
  String get bejelujorEventAward;

  /// No description provided for @bejelujorEventOther.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get bejelujorEventOther;

  /// No description provided for @bejelujorLifeEventTitleHintGrad.
  ///
  /// In id, this message translates to:
  /// **'Nama sekolah / kampus (opsional)'**
  String get bejelujorLifeEventTitleHintGrad;

  /// No description provided for @bejelujorLifeEventTitleHintOccu.
  ///
  /// In id, this message translates to:
  /// **'Nama pekerjaan (opsional)'**
  String get bejelujorLifeEventTitleHintOccu;

  /// No description provided for @bejelujorLifeEventTitleHintEven.
  ///
  /// In id, this message translates to:
  /// **'Jenis peristiwa (wajib)'**
  String get bejelujorLifeEventTitleHintEven;

  /// No description provided for @bejelujorLifeEventTitleRequired.
  ///
  /// In id, this message translates to:
  /// **'Isi judul peristiwa dulu.'**
  String get bejelujorLifeEventTitleRequired;

  /// No description provided for @bejelujorLifeEventsAdd.
  ///
  /// In id, this message translates to:
  /// **'Tambah peristiwa'**
  String get bejelujorLifeEventsAdd;

  /// No description provided for @bejelujorLifeEventsRemove.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get bejelujorLifeEventsRemove;

  /// No description provided for @bejelujorLifeEventsPickType.
  ///
  /// In id, this message translates to:
  /// **'Pilih jenis peristiwa'**
  String get bejelujorLifeEventsPickType;

  /// No description provided for @bejelujorEventDateHint.
  ///
  /// In id, this message translates to:
  /// **'Tanggal (opsional)'**
  String get bejelujorEventDateHint;

  /// Tombol buka pencarian Nominatim untuk tempat event.
  ///
  /// In id, this message translates to:
  /// **'Cari di peta'**
  String get bejelujorPlaceSearchAction;

  /// No description provided for @bejelujorPlaceSearchTitle.
  ///
  /// In id, this message translates to:
  /// **'Cari tempat'**
  String get bejelujorPlaceSearchTitle;

  /// No description provided for @bejelujorPlaceSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Kota, desa, atau daerah'**
  String get bejelujorPlaceSearchHint;

  /// No description provided for @bejelujorPlaceSearchEmpty.
  ///
  /// In id, this message translates to:
  /// **'Ketik minimal 3 huruf untuk mencari.'**
  String get bejelujorPlaceSearchEmpty;

  /// No description provided for @bejelujorPlaceSearchFailed.
  ///
  /// In id, this message translates to:
  /// **'Pencarian gagal. Coba lagi atau ketik manual.'**
  String get bejelujorPlaceSearchFailed;

  /// No description provided for @bejelujorPlaceOsmAttribution.
  ///
  /// In id, this message translates to:
  /// **'Data peta © OpenStreetMap contributors'**
  String get bejelujorPlaceOsmAttribution;

  /// No description provided for @bejelujorPlaceGeocoded.
  ///
  /// In id, this message translates to:
  /// **'Terhubung ke peta'**
  String get bejelujorPlaceGeocoded;

  /// No description provided for @bejelujorPlaceClearGeocode.
  ///
  /// In id, this message translates to:
  /// **'Lepas tautan peta'**
  String get bejelujorPlaceClearGeocode;

  /// No description provided for @bejelujorPlaceSaveFailed.
  ///
  /// In id, this message translates to:
  /// **'Tempat tidak tersimpan. Coba lagi.'**
  String get bejelujorPlaceSaveFailed;

  /// No description provided for @bejelujorDateKindLabel.
  ///
  /// In id, this message translates to:
  /// **'Cara tulis tanggal'**
  String get bejelujorDateKindLabel;

  /// No description provided for @bejelujorDateKindExact.
  ///
  /// In id, this message translates to:
  /// **'Tepat'**
  String get bejelujorDateKindExact;

  /// No description provided for @bejelujorDateKindAbout.
  ///
  /// In id, this message translates to:
  /// **'Sekitar'**
  String get bejelujorDateKindAbout;

  /// No description provided for @bejelujorDateKindBefore.
  ///
  /// In id, this message translates to:
  /// **'Sebelum'**
  String get bejelujorDateKindBefore;

  /// No description provided for @bejelujorDateKindAfter.
  ///
  /// In id, this message translates to:
  /// **'Sesudah'**
  String get bejelujorDateKindAfter;

  /// No description provided for @bejelujorDateKindBetween.
  ///
  /// In id, this message translates to:
  /// **'Antara'**
  String get bejelujorDateKindBetween;

  /// No description provided for @bejelujorDateKindRange.
  ///
  /// In id, this message translates to:
  /// **'Rentang'**
  String get bejelujorDateKindRange;

  /// No description provided for @bejelujorDateKindEstimated.
  ///
  /// In id, this message translates to:
  /// **'Perkiraan'**
  String get bejelujorDateKindEstimated;

  /// No description provided for @bejelujorDateKindCalculated.
  ///
  /// In id, this message translates to:
  /// **'Dihitung'**
  String get bejelujorDateKindCalculated;

  /// No description provided for @bejelujorDateFromHint.
  ///
  /// In id, this message translates to:
  /// **'Dari tanggal'**
  String get bejelujorDateFromHint;

  /// No description provided for @bejelujorDateToHint.
  ///
  /// In id, this message translates to:
  /// **'Sampai tanggal'**
  String get bejelujorDateToHint;

  /// No description provided for @bejelujorDateNoteShow.
  ///
  /// In id, this message translates to:
  /// **'Catatan tanggal mentah'**
  String get bejelujorDateNoteShow;

  /// No description provided for @bejelujorDateNoteHide.
  ///
  /// In id, this message translates to:
  /// **'Sembunyikan catatan'**
  String get bejelujorDateNoteHide;

  /// No description provided for @bejelujorDateNoteHint.
  ///
  /// In id, this message translates to:
  /// **'Mis. sebelum perang Jepang'**
  String get bejelujorDateNoteHint;

  /// No description provided for @bejelujorEventDateFromFile.
  ///
  /// In id, this message translates to:
  /// **'Dari file: {date}'**
  String bejelujorEventDateFromFile(String date);

  /// No description provided for @bejelujorAgeToday.
  ///
  /// In id, this message translates to:
  /// **'Umur hari ini: {age} tahun'**
  String bejelujorAgeToday(int age);

  /// No description provided for @bejelujorEventPlaceHint.
  ///
  /// In id, this message translates to:
  /// **'Tempat (opsional)'**
  String get bejelujorEventPlaceHint;

  /// No description provided for @bejelujorSaveEvents.
  ///
  /// In id, this message translates to:
  /// **'Simpan peristiwa'**
  String get bejelujorSaveEvents;

  /// No description provided for @bejelujorDeletePerson.
  ///
  /// In id, this message translates to:
  /// **'Hapus orang'**
  String get bejelujorDeletePerson;

  /// Tombol dock kanvas: buka menu kipas, PDF, merge, dsb.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get bejelujorPersonMoreActions;

  /// Tombol overflow di overlay bar silsilah.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get bejelujorTreeMoreActions;

  /// Label chip skor kesehatan data di header silsilah.
  ///
  /// In id, this message translates to:
  /// **'Skor {score}'**
  String bejelujorDataHealthChip(int score);

  /// Judul bottom sheet breakdown skor data health.
  ///
  /// In id, this message translates to:
  /// **'Kesehatan data silsilah'**
  String get bejelujorDataHealthTitle;

  /// Ringkasan skor total di sheet data health.
  ///
  /// In id, this message translates to:
  /// **'Skor keseluruhan: {score} dari 100'**
  String bejelujorDataHealthTotal(int score);

  /// No description provided for @bejelujorDataHealthDimName.
  ///
  /// In id, this message translates to:
  /// **'Kelengkapan nama'**
  String get bejelujorDataHealthDimName;

  /// No description provided for @bejelujorDataHealthDimNameHint.
  ///
  /// In id, this message translates to:
  /// **'Orang dengan nama depan dan nama keluarga'**
  String get bejelujorDataHealthDimNameHint;

  /// No description provided for @bejelujorDataHealthDimDates.
  ///
  /// In id, this message translates to:
  /// **'Kelengkapan tanggal'**
  String get bejelujorDataHealthDimDates;

  /// No description provided for @bejelujorDataHealthDimDatesHint.
  ///
  /// In id, this message translates to:
  /// **'Event lahir/wafat/nikah yang punya tanggal'**
  String get bejelujorDataHealthDimDatesHint;

  /// No description provided for @bejelujorDataHealthDimAge.
  ///
  /// In id, this message translates to:
  /// **'Konsistensi usia'**
  String get bejelujorDataHealthDimAge;

  /// No description provided for @bejelujorDataHealthDimAgeHint.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada tanggal bentrok atau umur tidak masuk akal'**
  String get bejelujorDataHealthDimAgeHint;

  /// No description provided for @bejelujorDataHealthDimConnectivity.
  ///
  /// In id, this message translates to:
  /// **'Keterhubungan'**
  String get bejelujorDataHealthDimConnectivity;

  /// No description provided for @bejelujorDataHealthDimConnectivityHint.
  ///
  /// In id, this message translates to:
  /// **'Orang yang terhubung ke keluarga'**
  String get bejelujorDataHealthDimConnectivityHint;

  /// No description provided for @bejelujorDataHealthDimPrivacy.
  ///
  /// In id, this message translates to:
  /// **'Status hidup jelas'**
  String get bejelujorDataHealthDimPrivacy;

  /// No description provided for @bejelujorDataHealthDimPrivacyHint.
  ///
  /// In id, this message translates to:
  /// **'Masih hidup atau meninggal dunia sudah terdeteksi'**
  String get bejelujorDataHealthDimPrivacyHint;

  /// CTA dari lightbox galeri ke sheet profil orang.
  ///
  /// In id, this message translates to:
  /// **'Lihat profil'**
  String get bejelujorOpenPersonProfile;

  /// Tombol menu sheet orang sebelum form edit
  ///
  /// In id, this message translates to:
  /// **'Edit data personal'**
  String get bejelujorPersonMenuEdit;

  /// Konfirmasi hapus bila masih punya keturunan di kanvas
  ///
  /// In id, this message translates to:
  /// **'{count, plural, =1{Keturunan 1 orang di bawahnya ikut terhapus dari perangkat.} other{Keturunan {count} orang di bawahnya ikut terhapus dari perangkat.}}'**
  String bejelujorDeletePersonWithDescendantsBody(int count);

  /// Label baris lahir di kartu kanvas silsilah
  ///
  /// In id, this message translates to:
  /// **'Lahir'**
  String get bejelujorCanvasBirthLabel;

  /// Label baris wafat di kartu kanvas silsilah
  ///
  /// In id, this message translates to:
  /// **'Wafat'**
  String get bejelujorCanvasDeathLabel;

  /// Toast sekali di kanvas: long press menambah relasi
  ///
  /// In id, this message translates to:
  /// **'Tekan lama kartu untuk menambah kerabat.'**
  String get bejelujorCanvasLongPressHint;

  /// Usia singkat di kartu kanvas, di kiri tanggal lahir
  ///
  /// In id, this message translates to:
  /// **'{age} th'**
  String bejelujorCanvasAgeShort(int age);

  /// Chip di sheet orang bila isi belum habis di-scroll
  ///
  /// In id, this message translates to:
  /// **'Gulir ke bawah'**
  String get bejelujorSheetMoreBelow;

  /// Baris kanvas: tanggal lahir + usia
  ///
  /// In id, this message translates to:
  /// **'{dob} · {age} th'**
  String bejelujorCanvasDobAge(String dob, int age);

  /// No description provided for @exploreMapHeroTitle.
  ///
  /// In id, this message translates to:
  /// **'Jelajahi Sambas'**
  String get exploreMapHeroTitle;

  /// No description provided for @exploreMapHeroBody.
  ///
  /// In id, this message translates to:
  /// **'Ketuk untuk buka peta wilayah Kabupaten Sambas.'**
  String get exploreMapHeroBody;

  /// Semantics label CoverHero hub Eksplorasi (Jelajahi Sambas)
  ///
  /// In id, this message translates to:
  /// **'Ilustrasi keluarga menjelajah Istana Alwatzikhoebillah di tepi sungai'**
  String get exploreMapHeroSemantics;

  /// No description provided for @exploreMapPosterTitle.
  ///
  /// In id, this message translates to:
  /// **'Peta Sambas'**
  String get exploreMapPosterTitle;

  /// No description provided for @exploreMapPosterOpen.
  ///
  /// In id, this message translates to:
  /// **'Ketuk untuk membuka peta interaktif.'**
  String get exploreMapPosterOpen;

  /// No description provided for @exploreMapPosterFailed.
  ///
  /// In id, this message translates to:
  /// **'Peta tidak bisa dimuat. Periksa jaringan lalu coba lagi.'**
  String get exploreMapPosterFailed;

  /// No description provided for @exploreMapLoadingSemantics.
  ///
  /// In id, this message translates to:
  /// **'Memuat peta'**
  String get exploreMapLoadingSemantics;

  /// No description provided for @exploreMapLoading.
  ///
  /// In id, this message translates to:
  /// **'Memuat peta...'**
  String get exploreMapLoading;

  /// Judul sheet pilih basemap
  ///
  /// In id, this message translates to:
  /// **'Gaya peta'**
  String get exploreMapStyleTitle;

  /// No description provided for @exploreMapStyleFree.
  ///
  /// In id, this message translates to:
  /// **'Gratis, tanpa API key'**
  String get exploreMapStyleFree;

  /// No description provided for @exploreMapStyleStreet.
  ///
  /// In id, this message translates to:
  /// **'Jalan'**
  String get exploreMapStyleStreet;

  /// No description provided for @exploreMapStyleSatellite.
  ///
  /// In id, this message translates to:
  /// **'Satelit'**
  String get exploreMapStyleSatellite;

  /// No description provided for @exploreMapStyleTerrain.
  ///
  /// In id, this message translates to:
  /// **'Terain'**
  String get exploreMapStyleTerrain;

  /// Judul halaman profil kecamatan
  ///
  /// In id, this message translates to:
  /// **'Kecamatan {name}'**
  String regionKecamatanTitle(String name);

  /// Judul halaman profil desa
  ///
  /// In id, this message translates to:
  /// **'Desa {name}'**
  String regionDesaTitle(String name);

  /// Jumlah desa di kecamatan
  ///
  /// In id, this message translates to:
  /// **'{count} desa'**
  String regionVillageCount(String count);

  /// Header daftar desa di chip Desa halaman kecamatan
  ///
  /// In id, this message translates to:
  /// **'{count} Desa'**
  String regionVillageListHeader(String count);

  /// No description provided for @regionDesaComingSoon.
  ///
  /// In id, this message translates to:
  /// **'Tim kami sedang menyiapkan konten desa agar menjadi sumber info yang lebih lengkap buat kamu.'**
  String get regionDesaComingSoon;

  /// Catatan di profil kecamatan di bawah tombol Wikipedia
  ///
  /// In id, this message translates to:
  /// **'Tim kami sedang menyiapkan konten kecamatan agar menjadi sumber info yang lebih lengkap buat kamu.'**
  String get regionKecamatanComingSoon;

  /// No description provided for @regionAgendaDesa.
  ///
  /// In id, this message translates to:
  /// **'Agenda di Desa {name}'**
  String regionAgendaDesa(String name);

  /// Tab profil di halaman detail kecamatan
  ///
  /// In id, this message translates to:
  /// **'Profil'**
  String get regionTabProfil;

  /// Chip daftar desa di halaman kecamatan
  ///
  /// In id, this message translates to:
  /// **'Desa'**
  String get regionTabDesa;

  /// Empty state chip Desa bila kecamatan tanpa desa
  ///
  /// In id, this message translates to:
  /// **'Belum ada data desa untuk kecamatan ini.'**
  String get regionVillageEmpty;

  /// Semantics baris desa di chip Desa kecamatan
  ///
  /// In id, this message translates to:
  /// **'Buka detail desa {name}'**
  String regionVillageItemSemantics(String name);

  /// Tab statistik Open Data di halaman detail kecamatan
  ///
  /// In id, this message translates to:
  /// **'Data & statistik'**
  String get regionTabStatistik;

  /// Empty state tab Statistik bila master enabled kosong
  ///
  /// In id, this message translates to:
  /// **'Belum ada statistik aktif untuk wilayah ini.'**
  String get regionStatisticEmpty;

  /// Hint kolom cari di tab Statistik profil kecamatan
  ///
  /// In id, this message translates to:
  /// **'Cari statistik'**
  String get regionStatisticSearchHint;

  /// Empty state tab Statistik saat pencarian tanpa hasil
  ///
  /// In id, this message translates to:
  /// **'Tidak ada statistik yang cocok. Coba kata kunci lain ya.'**
  String get regionStatisticSearchEmpty;

  /// Hint pencarian lokal di tabel statistik output_kind table
  ///
  /// In id, this message translates to:
  /// **'Cari nama atau alamat'**
  String get regionStatisticTableSearchHint;

  /// Empty state tabel statistik saat filter lokal tanpa hasil
  ///
  /// In id, this message translates to:
  /// **'Tidak ada baris yang cocok. Coba kata kunci lain ya.'**
  String get regionStatisticTableSearchEmpty;

  /// Chip tampilan grid tabel di detail statistik output_kind table
  ///
  /// In id, this message translates to:
  /// **'Tabel'**
  String get exploreStatistikTableLayoutTable;

  /// Chip tampilan daftar vertikal sederhana di detail statistik table
  ///
  /// In id, this message translates to:
  /// **'Daftar'**
  String get exploreStatistikTableLayoutCards;

  /// Judul bottom sheet metadata satu baris tabel statistik
  ///
  /// In id, this message translates to:
  /// **'Detail baris'**
  String get exploreStatistikTableRowDetailTitle;

  /// Error load daftar statistik di profil kecamatan
  ///
  /// In id, this message translates to:
  /// **'Statistik gagal dimuat. Coba buka lagi nanti ya.'**
  String get regionStatisticLoadError;

  /// Judul panel error HTTP/detail statistik
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat statistik'**
  String get regionStatisticLoadErrorTitle;

  /// Fallback generik detail statistik disabled
  ///
  /// In id, this message translates to:
  /// **'Statistik ini sedang tidak bisa ditampilkan.'**
  String get regionStatisticUnavailable;

  /// Judul panel detail statistik disabled generik
  ///
  /// In id, this message translates to:
  /// **'Statistik tidak tersedia'**
  String get regionStatisticUnavailableTitle;

  /// Judul bila reason UPSTREAM_DOWN
  ///
  /// In id, this message translates to:
  /// **'Sumber data sedang bermasalah'**
  String get regionStatisticUpstreamDownTitle;

  /// Isi bila Open Data / upstream down
  ///
  /// In id, this message translates to:
  /// **'Penyedia data tidak merespons dengan baik. Coba lagi sebentar ya.'**
  String get regionStatisticUpstreamDownBody;

  /// Judul bila reason CONTRACT_BROKEN / envelope invalid
  ///
  /// In id, this message translates to:
  /// **'Data sumber belum cocok'**
  String get regionStatisticContractBrokenTitle;

  /// Isi bila kontrak/envelope/AST probe gagal
  ///
  /// In id, this message translates to:
  /// **'Isi dari penyedia data tidak sesuai yang diharapkan app. Coba lagi nanti ya.'**
  String get regionStatisticContractBrokenBody;

  /// Tombol retry load detail statistik
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get regionStatisticRetry;

  /// Badge di halaman detail bila chart_type belum ada renderer
  ///
  /// In id, this message translates to:
  /// **'Belum didukung'**
  String get regionStatisticChartUnsupportedBadge;

  /// Judul empty state chart type belum didukung di mobile
  ///
  /// In id, this message translates to:
  /// **'Tampilan chart belum siap'**
  String get regionStatisticChartUnsupportedTitle;

  /// Isi empty state chart type belum didukung
  ///
  /// In id, this message translates to:
  /// **'Jenis chart \"{chartType}\" belum bisa digambar di app. Data sumber tetap ada; coba lagi setelah update ya.'**
  String regionStatisticChartUnsupportedBody(String chartType);

  /// Petunjuk tambahan empty state chart unsupported
  ///
  /// In id, this message translates to:
  /// **'Sementara kamu masih bisa buka sumber data lewat kredit di bawah, kalau ada.'**
  String get regionStatisticChartUnsupportedHint;

  /// Judul bila AST join tidak menemukan baris / kontrak gagal
  ///
  /// In id, this message translates to:
  /// **'Data untuk kecamatan ini kosong'**
  String get regionStatisticJoinEmptyTitle;

  /// Isi bila model chart null meski tipe didukung
  ///
  /// In id, this message translates to:
  /// **'Chart tidak bisa disusun dari data yang ada. Coba kecamatan lain atau cek lagi nanti ya.'**
  String get regionStatisticJoinEmptyBody;

  /// Nama provider di dalam kartu kredit (tanpa prefix Sumber)
  ///
  /// In id, this message translates to:
  /// **'{name}'**
  String regionStatisticCredit(String name);

  /// Label di atas kartu provider statistik
  ///
  /// In id, this message translates to:
  /// **'Sumber'**
  String get regionStatisticSourceLabel;

  /// Isi bottom sheet saat tap chip sumber statistik
  ///
  /// In id, this message translates to:
  /// **'Data diambil dari penyedia ini. Kamu bisa buka situsnya di browser dalam aplikasi.'**
  String get regionStatisticSourceSheetBody;

  /// Header container nilai yang di-tap di chart statistik
  ///
  /// In id, this message translates to:
  /// **'{xLabel} {value}'**
  String regionStatisticSelectedAxis(String xLabel, String value);

  /// Petunjuk tap chart statistik (line / bar)
  ///
  /// In id, this message translates to:
  /// **'Tap chart untuk ganti {xLabel}'**
  String regionStatisticTapHint(String xLabel);

  /// Semantics H-scroll chart statistik (line / bar vertikal)
  ///
  /// In id, this message translates to:
  /// **'Chart bisa digeser ke kiri dan kanan. Dibuka di data terbaru.'**
  String get regionStatisticChartHScrollSemantics;

  /// Petunjuk pie multi-tahun di chart statistik
  ///
  /// In id, this message translates to:
  /// **'Pilih {xLabel}, lalu tap potongan pie'**
  String regionStatisticPieYearHint(String xLabel);

  /// Baris total di panel nilai pie statistik
  ///
  /// In id, this message translates to:
  /// **'Total'**
  String get regionStatisticPieTotal;

  /// Label manusiawi chart_type line di list / multi-view
  ///
  /// In id, this message translates to:
  /// **'Garis'**
  String get regionStatisticChartTypeLine;

  /// Label manusiawi chart_type bar_vertical
  ///
  /// In id, this message translates to:
  /// **'Vertikal Bar'**
  String get regionStatisticChartTypeBarVertical;

  /// Label manusiawi chart_type bar_horizontal
  ///
  /// In id, this message translates to:
  /// **'Horizontal Bar'**
  String get regionStatisticChartTypeBarHorizontal;

  /// Label manusiawi chart_type pie
  ///
  /// In id, this message translates to:
  /// **'Lingkaran'**
  String get regionStatisticChartTypePie;

  /// Label multi-view tabel (bukan chart_type API)
  ///
  /// In id, this message translates to:
  /// **'Tabel'**
  String get regionStatisticChartTypeTable;

  /// Header kolom sumbu X di tabel statistik
  ///
  /// In id, this message translates to:
  /// **'{xLabel}'**
  String regionStatisticTableAxisColumn(String xLabel);

  /// CTA buka sheet pilih kecamatan pembanding
  ///
  /// In id, this message translates to:
  /// **'Bandingkan dengan kecamatan lain'**
  String get regionStatisticCompareCta;

  /// CTA ubah daftar kecamatan pembanding
  ///
  /// In id, this message translates to:
  /// **'Ubah pembanding ({count})'**
  String regionStatisticCompareChangeCount(int count);

  /// Hapus semua kecamatan pembanding
  ///
  /// In id, this message translates to:
  /// **'Hapus semua pembanding'**
  String get regionStatisticCompareClear;

  /// Judul bottom sheet pilih kecamatan banding
  ///
  /// In id, this message translates to:
  /// **'Pilih kecamatan pembanding'**
  String get regionStatisticCompareSheetTitle;

  /// Petunjuk multi-select pembanding (overlay)
  ///
  /// In id, this message translates to:
  /// **'Bisa pilih sampai {max} kecamatan. Chart digabung dalam satu tampilan.'**
  String regionStatisticCompareSheetHint(int max);

  /// Petunjuk di bawah CTA saat overlay banding aktif
  ///
  /// In id, this message translates to:
  /// **'Nilai digabung dalam satu chart. Legend: kecamatan · seri.'**
  String get regionStatisticCompareOverlayHint;

  /// Tombol konfirmasi pilihan multi kecamatan
  ///
  /// In id, this message translates to:
  /// **'Terapkan'**
  String get regionStatisticCompareApply;

  /// Judul blok chart kecamatan pembanding
  ///
  /// In id, this message translates to:
  /// **'Pembanding: {name}'**
  String regionStatisticCompareHeading(String name);

  /// Join kosong saat bandingkan statistik
  ///
  /// In id, this message translates to:
  /// **'Chart pembanding tidak bisa disusun untuk kecamatan ini.'**
  String get regionStatisticCompareEmpty;

  /// Semantics item kecamatan di sheet banding
  ///
  /// In id, this message translates to:
  /// **'Pilih {name} sebagai pembanding'**
  String regionStatisticComparePickSemantics(String name);

  /// Toast saat user melewati batas multi-compare
  ///
  /// In id, this message translates to:
  /// **'Maksimal {max} kecamatan untuk dibanding.'**
  String regionStatisticCompareMaxToast(int max);

  /// Semantics: lipat panel nilai tap chart statistik
  ///
  /// In id, this message translates to:
  /// **'Sembunyikan ringkasan nilai'**
  String get regionStatisticTapPanelCollapse;

  /// Semantics: buka panel nilai tap chart statistik
  ///
  /// In id, this message translates to:
  /// **'Tampilkan ringkasan nilai'**
  String get regionStatisticTapPanelExpand;

  /// Semantics label item list statistik wilayah
  ///
  /// In id, this message translates to:
  /// **'Buka statistik {title}'**
  String regionStatisticListItemSemantics(String title);

  /// Tombol buka Wikipedia langsung di in-app browser (profil kecamatan/desa)
  ///
  /// In id, this message translates to:
  /// **'Baca di Wikipedia'**
  String get regionWikipediaButton;

  /// Judul bottom sheet Wikipedia wilayah
  ///
  /// In id, this message translates to:
  /// **'Wikipedia'**
  String get regionWikipediaSheetTitle;

  /// Isi bottom sheet Wikipedia wilayah
  ///
  /// In id, this message translates to:
  /// **'Baca halaman Wikipedia tentang {name}. Dibuka di browser dalam aplikasi.'**
  String regionWikipediaSheetBody(String name);

  /// No description provided for @placeNoCoordinatesTitle.
  ///
  /// In id, this message translates to:
  /// **'Lokasi tempat ini belum tersedia'**
  String get placeNoCoordinatesTitle;

  /// No description provided for @placeNoCoordinatesBody.
  ///
  /// In id, this message translates to:
  /// **'Kami belum punya koordinatnya, jadi belum bisa dibuka di peta.'**
  String get placeNoCoordinatesBody;

  /// No description provided for @placeBookmarkSoonTitle.
  ///
  /// In id, this message translates to:
  /// **'Bookmark tempat belum bisa dipakai'**
  String get placeBookmarkSoonTitle;

  /// No description provided for @placeBookmarkSoonBody.
  ///
  /// In id, this message translates to:
  /// **'Kami sedang berusaha membuatnya jadi lebih baik.'**
  String get placeBookmarkSoonBody;

  /// No description provided for @placeTypeSejarah.
  ///
  /// In id, this message translates to:
  /// **'Sejarah'**
  String get placeTypeSejarah;

  /// No description provided for @placeTypeAlam.
  ///
  /// In id, this message translates to:
  /// **'Alam'**
  String get placeTypeAlam;

  /// No description provided for @placeTypeReligi.
  ///
  /// In id, this message translates to:
  /// **'Religi'**
  String get placeTypeReligi;

  /// No description provided for @placeTypeTirta.
  ///
  /// In id, this message translates to:
  /// **'Tirta'**
  String get placeTypeTirta;

  /// No description provided for @placeTypeAgro.
  ///
  /// In id, this message translates to:
  /// **'Agro'**
  String get placeTypeAgro;

  /// No description provided for @placeTypeBahari.
  ///
  /// In id, this message translates to:
  /// **'Bahari'**
  String get placeTypeBahari;

  /// No description provided for @placeTypeBudaya.
  ///
  /// In id, this message translates to:
  /// **'Budaya'**
  String get placeTypeBudaya;

  /// Label generik destinasi wisata
  ///
  /// In id, this message translates to:
  /// **'Wisata'**
  String get placeTypeWisata;

  /// No description provided for @placeCategoryKuliner.
  ///
  /// In id, this message translates to:
  /// **'Kuliner'**
  String get placeCategoryKuliner;

  /// No description provided for @culinaryStatusOperating.
  ///
  /// In id, this message translates to:
  /// **'Buka'**
  String get culinaryStatusOperating;

  /// No description provided for @culinaryStatusTemporarilyClosed.
  ///
  /// In id, this message translates to:
  /// **'Tutup sementara'**
  String get culinaryStatusTemporarilyClosed;

  /// No description provided for @culinaryStatusPermanentlyClosed.
  ///
  /// In id, this message translates to:
  /// **'Tutup permanen'**
  String get culinaryStatusPermanentlyClosed;

  /// No description provided for @culinaryStatusUnknown.
  ///
  /// In id, this message translates to:
  /// **'Belum diketahui'**
  String get culinaryStatusUnknown;

  /// No description provided for @culinaryPlacesContribute.
  ///
  /// In id, this message translates to:
  /// **'Usulkan usaha'**
  String get culinaryPlacesContribute;

  /// No description provided for @culinaryPlacesSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari penjual atau usaha...'**
  String get culinaryPlacesSearchHint;

  /// No description provided for @culinaryPlacesEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada usaha yang cocok.'**
  String get culinaryPlacesEmpty;

  /// No description provided for @culinaryLoginTitle.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu ya'**
  String get culinaryLoginTitle;

  /// No description provided for @culinaryPlacesLoginBody.
  ///
  /// In id, this message translates to:
  /// **'Klaim, usul status, dan laporan butuh akun supaya bisa ditindak lanjuti.'**
  String get culinaryPlacesLoginBody;

  /// No description provided for @culinaryClaimPlace.
  ///
  /// In id, this message translates to:
  /// **'Klaim usaha ini'**
  String get culinaryClaimPlace;

  /// No description provided for @culinaryClaimPlaceBody.
  ///
  /// In id, this message translates to:
  /// **'Kamu pemilik atau pengelola sah?'**
  String get culinaryClaimPlaceBody;

  /// No description provided for @culinarySuggestEdit.
  ///
  /// In id, this message translates to:
  /// **'Usul perbaikan data'**
  String get culinarySuggestEdit;

  /// No description provided for @culinarySuggestEditPlaceBody.
  ///
  /// In id, this message translates to:
  /// **'Nama, deskripsi, atau alamat salah?'**
  String get culinarySuggestEditPlaceBody;

  /// No description provided for @culinarySuggestOperational.
  ///
  /// In id, this message translates to:
  /// **'Usulkan status buka/tutup'**
  String get culinarySuggestOperational;

  /// No description provided for @culinaryClaimManageTitle.
  ///
  /// In id, this message translates to:
  /// **'Klaim pengelolaan'**
  String get culinaryClaimManageTitle;

  /// No description provided for @culinaryClaimEvidenceHint.
  ///
  /// In id, this message translates to:
  /// **'Nomor WhatsApp atau akun media sosial pengelola'**
  String get culinaryClaimEvidenceHint;

  /// No description provided for @culinaryEvidenceShortTitle.
  ///
  /// In id, this message translates to:
  /// **'Bukti kurang'**
  String get culinaryEvidenceShortTitle;

  /// No description provided for @culinaryEvidenceShortBody.
  ///
  /// In id, this message translates to:
  /// **'Tulis bukti minimal 5 karakter ya.'**
  String get culinaryEvidenceShortBody;

  /// No description provided for @culinaryClaimSent.
  ///
  /// In id, this message translates to:
  /// **'Klaim terkirim'**
  String get culinaryClaimSent;

  /// No description provided for @culinaryClaimPlaceSentBody.
  ///
  /// In id, this message translates to:
  /// **'Admin akan memeriksa buktinya dulu. Kamu bisa pantau statusnya nanti.'**
  String get culinaryClaimPlaceSentBody;

  /// No description provided for @culinaryClaimFailed.
  ///
  /// In id, this message translates to:
  /// **'Klaim gagal'**
  String get culinaryClaimFailed;

  /// No description provided for @culinaryOperationalSent.
  ///
  /// In id, this message translates to:
  /// **'Usulan terkirim'**
  String get culinaryOperationalSent;

  /// No description provided for @culinaryOperationalSentBody.
  ///
  /// In id, this message translates to:
  /// **'Status baru akan tayang setelah admin setujui.'**
  String get culinaryOperationalSentBody;

  /// No description provided for @culinaryProposalFailed.
  ///
  /// In id, this message translates to:
  /// **'Usulan gagal'**
  String get culinaryProposalFailed;

  /// No description provided for @culinaryPlaceReportSentBody.
  ///
  /// In id, this message translates to:
  /// **'Terima kasih. Admin akan memeriksa usaha ini.'**
  String get culinaryPlaceReportSentBody;

  /// No description provided for @culinaryReportFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal melapor'**
  String get culinaryReportFailed;

  /// No description provided for @culinaryReportReasonTitle.
  ///
  /// In id, this message translates to:
  /// **'Apa yang salah?'**
  String get culinaryReportReasonTitle;

  /// No description provided for @culinaryClaimEvidenceBody.
  ///
  /// In id, this message translates to:
  /// **'Tulis bukti bahwa kamu pemilik atau pengelola sah.'**
  String get culinaryClaimEvidenceBody;

  /// No description provided for @culinaryClaimSubmit.
  ///
  /// In id, this message translates to:
  /// **'Kirim klaim'**
  String get culinaryClaimSubmit;

  /// No description provided for @culinaryReasonClosed.
  ///
  /// In id, this message translates to:
  /// **'Tempat sudah tutup'**
  String get culinaryReasonClosed;

  /// No description provided for @culinaryReasonWrongLocation.
  ///
  /// In id, this message translates to:
  /// **'Lokasi tidak sesuai'**
  String get culinaryReasonWrongLocation;

  /// No description provided for @culinaryReasonInvalidContact.
  ///
  /// In id, this message translates to:
  /// **'Kontak tidak valid'**
  String get culinaryReasonInvalidContact;

  /// No description provided for @culinaryReasonMisleading.
  ///
  /// In id, this message translates to:
  /// **'Informasi menyesatkan'**
  String get culinaryReasonMisleading;

  /// No description provided for @culinaryReasonDuplicate.
  ///
  /// In id, this message translates to:
  /// **'Dugaan duplikat'**
  String get culinaryReasonDuplicate;

  /// No description provided for @culinaryReasonAbuse.
  ///
  /// In id, this message translates to:
  /// **'Dugaan pelanggaran'**
  String get culinaryReasonAbuse;

  /// No description provided for @culinaryLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat'**
  String get culinaryLoadFailed;

  /// No description provided for @culinaryConnectionFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal terhubung ke server. Coba lagi dalam beberapa saat.'**
  String get culinaryConnectionFailed;

  /// No description provided for @exploreActionsLoginBody.
  ///
  /// In id, this message translates to:
  /// **'Usul perbaikan dan laporan butuh akun supaya bisa ditindak lanjuti.'**
  String get exploreActionsLoginBody;

  /// No description provided for @exploreReasonSheetPlaceSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Apa yang salah dengan info tempat ini?'**
  String get exploreReasonSheetPlaceSubtitle;

  /// No description provided for @exploreReasonSheetCuisineSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Apa yang salah dengan info kuliner ini?'**
  String get exploreReasonSheetCuisineSubtitle;

  /// No description provided for @exploreEditNoChangeTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada perubahan'**
  String get exploreEditNoChangeTitle;

  /// No description provided for @exploreEditNoChangeBody.
  ///
  /// In id, this message translates to:
  /// **'Ubah minimal satu isian dulu ya.'**
  String get exploreEditNoChangeBody;

  /// No description provided for @exploreEditSent.
  ///
  /// In id, this message translates to:
  /// **'Usulan terkirim'**
  String get exploreEditSent;

  /// No description provided for @exploreEditSentBody.
  ///
  /// In id, this message translates to:
  /// **'Admin akan meninjau dulu. Perubahan tayang setelah disetujui.'**
  String get exploreEditSentBody;

  /// No description provided for @exploreEditFailed.
  ///
  /// In id, this message translates to:
  /// **'Usulan gagal'**
  String get exploreEditFailed;

  /// No description provided for @exploreEditPlaceTitle.
  ///
  /// In id, this message translates to:
  /// **'Usul perbaikan data tempat'**
  String get exploreEditPlaceTitle;

  /// No description provided for @exploreEditCuisineTitle.
  ///
  /// In id, this message translates to:
  /// **'Usul perbaikan data kuliner'**
  String get exploreEditCuisineTitle;

  /// No description provided for @exploreEditIntro.
  ///
  /// In id, this message translates to:
  /// **'Isi yang kamu tahu saja. Tim admin yang memutuskan.'**
  String get exploreEditIntro;

  /// No description provided for @exploreEditPlaceNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama tempat'**
  String get exploreEditPlaceNameLabel;

  /// No description provided for @exploreEditCuisineNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama kuliner'**
  String get exploreEditCuisineNameLabel;

  /// No description provided for @exploreEditDescriptionLabel.
  ///
  /// In id, this message translates to:
  /// **'Deskripsi'**
  String get exploreEditDescriptionLabel;

  /// No description provided for @exploreEditAddressLabel.
  ///
  /// In id, this message translates to:
  /// **'Alamat'**
  String get exploreEditAddressLabel;

  /// No description provided for @exploreEditIngredientsLabel.
  ///
  /// In id, this message translates to:
  /// **'Bahan'**
  String get exploreEditIngredientsLabel;

  /// No description provided for @exploreEditIngredientsHint.
  ///
  /// In id, this message translates to:
  /// **'Pisahkan dengan koma'**
  String get exploreEditIngredientsHint;

  /// No description provided for @exploreEditSubmit.
  ///
  /// In id, this message translates to:
  /// **'Kirim usulan'**
  String get exploreEditSubmit;

  /// No description provided for @exploreNotFoundTitle.
  ///
  /// In id, this message translates to:
  /// **'Konten tidak ditemukan'**
  String get exploreNotFoundTitle;

  /// No description provided for @exploreNotFoundBody.
  ///
  /// In id, this message translates to:
  /// **'Datanya mungkin belum terpasang atau jaringanmu sedang bermasalah.'**
  String get exploreNotFoundBody;

  /// No description provided for @placeCreditAuthor.
  ///
  /// In id, this message translates to:
  /// **'Penulis'**
  String get placeCreditAuthor;

  /// No description provided for @placeSectionActions.
  ///
  /// In id, this message translates to:
  /// **'Aksi'**
  String get placeSectionActions;

  /// No description provided for @placeActionViewOnMap.
  ///
  /// In id, this message translates to:
  /// **'Lihat di peta'**
  String get placeActionViewOnMap;

  /// Judul tile detail wisata bila belum ada koordinat
  ///
  /// In id, this message translates to:
  /// **'Tandai lokasi di peta'**
  String get placeActionMarkOnMap;

  /// Subtitle tile detail wisata yang mengajak mengisi koordinat
  ///
  /// In id, this message translates to:
  /// **'Tempat ini belum punya titik. Bantu tandai koordinatnya.'**
  String get placeActionMarkOnMapBody;

  /// No description provided for @placeActionSuggestEdit.
  ///
  /// In id, this message translates to:
  /// **'Usulkan perubahan'**
  String get placeActionSuggestEdit;

  /// No description provided for @placeActionAddPhoto.
  ///
  /// In id, this message translates to:
  /// **'Tambah foto'**
  String get placeActionAddPhoto;

  /// No description provided for @placeAddPhotoLoginGate.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk ikut mengisi'**
  String get placeAddPhotoLoginGate;

  /// No description provided for @placeActionBookmark.
  ///
  /// In id, this message translates to:
  /// **'Bookmark'**
  String get placeActionBookmark;

  /// No description provided for @placeInfoHours.
  ///
  /// In id, this message translates to:
  /// **'Jam buka'**
  String get placeInfoHours;

  /// No description provided for @placeInfoEmail.
  ///
  /// In id, this message translates to:
  /// **'Email'**
  String get placeInfoEmail;

  /// No description provided for @placeInfoContactNote.
  ///
  /// In id, this message translates to:
  /// **'Kontak'**
  String get placeInfoContactNote;

  /// No description provided for @placePhotoSection.
  ///
  /// In id, this message translates to:
  /// **'Foto'**
  String get placePhotoSection;

  /// No description provided for @placeSourceSection.
  ///
  /// In id, this message translates to:
  /// **'Sumber'**
  String get placeSourceSection;

  /// No description provided for @placeMorePhotos.
  ///
  /// In id, this message translates to:
  /// **'Lihat {count} foto lainnya'**
  String placeMorePhotos(String count);

  /// No description provided for @placeOtherWisataInKecamatan.
  ///
  /// In id, this message translates to:
  /// **'Wisata lain di kecamatan ini'**
  String get placeOtherWisataInKecamatan;

  /// No description provided for @placeOtherWisataInRegion.
  ///
  /// In id, this message translates to:
  /// **'Wisata lain di {region}'**
  String placeOtherWisataInRegion(String region);

  /// No description provided for @placeAgendaTitle.
  ///
  /// In id, this message translates to:
  /// **'Agenda di {name}'**
  String placeAgendaTitle(String name);

  /// No description provided for @exploreMapToggleLight.
  ///
  /// In id, this message translates to:
  /// **'Peta mode terang'**
  String get exploreMapToggleLight;

  /// No description provided for @exploreMapToggleDark.
  ///
  /// In id, this message translates to:
  /// **'Peta mode gelap'**
  String get exploreMapToggleDark;

  /// No description provided for @exploreMapReload.
  ///
  /// In id, this message translates to:
  /// **'Muat ulang peta'**
  String get exploreMapReload;

  /// No description provided for @exploreMapsOpenFailedTitle.
  ///
  /// In id, this message translates to:
  /// **'Google Maps tidak bisa dibuka'**
  String get exploreMapsOpenFailedTitle;

  /// No description provided for @exploreMapsOpenFailedBody.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi sebentar, ya.'**
  String get exploreMapsOpenFailedBody;

  /// No description provided for @exploreOpenInGoogleMaps.
  ///
  /// In id, this message translates to:
  /// **'Lihat di Google Maps'**
  String get exploreOpenInGoogleMaps;

  /// No description provided for @explorePinsEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada tempat di peta'**
  String get explorePinsEmptyTitle;

  /// No description provided for @explorePinsEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Daftar tempat masih kosong, atau datanya gagal dimuat.'**
  String get explorePinsEmptyBody;

  /// No description provided for @exploreMapLoadFailedTitle.
  ///
  /// In id, this message translates to:
  /// **'Peta tidak bisa dimuat'**
  String get exploreMapLoadFailedTitle;

  /// No description provided for @exploreFilterAll.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get exploreFilterAll;

  /// No description provided for @exploreEmptyDestinations.
  ///
  /// In id, this message translates to:
  /// **'Belum ada destinasi yang cocok.'**
  String get exploreEmptyDestinations;

  /// No description provided for @placeSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari destinasi...'**
  String get placeSearchHint;

  /// No description provided for @placeEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada destinasi'**
  String get placeEmptyTitle;

  /// No description provided for @placeEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Konten wisata dan kuliner sedang disiapkan. Balik lagi nanti ya.'**
  String get placeEmptyBody;

  /// No description provided for @cuisineListTitle.
  ///
  /// In id, this message translates to:
  /// **'Kuliner'**
  String get cuisineListTitle;

  /// Subtitle overlay hero daftar kuliner
  ///
  /// In id, this message translates to:
  /// **'Makanan khas Sambas untuk dicoba bersama'**
  String get cuisineListSubtitle;

  /// Label aksesibilitas gambar hero daftar kuliner
  ///
  /// In id, this message translates to:
  /// **'Ilustrasi keluarga menyantap makanan khas di tepi sungai'**
  String get cuisineHeroSemantics;

  /// No description provided for @cuisineListSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari kuliner...'**
  String get cuisineListSearchHint;

  /// No description provided for @cuisineListNoMatch.
  ///
  /// In id, this message translates to:
  /// **'Belum ada kuliner yang cocok.'**
  String get cuisineListNoMatch;

  /// No description provided for @cuisineListEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada kuliner'**
  String get cuisineListEmptyTitle;

  /// No description provided for @cuisineListEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Konten kuliner khas Sambas sedang disiapkan. Balik lagi nanti ya.'**
  String get cuisineListEmptyBody;

  /// No description provided for @cuisinePropose.
  ///
  /// In id, this message translates to:
  /// **'Usulkan kuliner'**
  String get cuisinePropose;

  /// No description provided for @cuisineDetailReportSentBody.
  ///
  /// In id, this message translates to:
  /// **'Terima kasih. Admin akan memeriksa kuliner ini.'**
  String get cuisineDetailReportSentBody;

  /// No description provided for @cuisineDetailIngredients.
  ///
  /// In id, this message translates to:
  /// **'Bahan'**
  String get cuisineDetailIngredients;

  /// No description provided for @cuisineDetailServing.
  ///
  /// In id, this message translates to:
  /// **'Cara menyajikan'**
  String get cuisineDetailServing;

  /// No description provided for @cuisineDetailSource.
  ///
  /// In id, this message translates to:
  /// **'Sumber'**
  String get cuisineDetailSource;

  /// No description provided for @cuisineDetailHelpTitle.
  ///
  /// In id, this message translates to:
  /// **'Bantu lengkapi'**
  String get cuisineDetailHelpTitle;

  /// No description provided for @cuisineDetailSuggestEditBody.
  ///
  /// In id, this message translates to:
  /// **'Salah nama, deskripsi, atau bahan?'**
  String get cuisineDetailSuggestEditBody;

  /// No description provided for @cuisineDetailReportBody.
  ///
  /// In id, this message translates to:
  /// **'Data menyesatkan atau duplikat'**
  String get cuisineDetailReportBody;

  /// CTA tambah foto di detail kuliner (#281)
  ///
  /// In id, this message translates to:
  /// **'Tambah foto'**
  String get cuisineActionAddPhoto;

  /// Subtitle tile tambah foto di detail kuliner
  ///
  /// In id, this message translates to:
  /// **'Kirim foto kuliner yang sudah terbit'**
  String get cuisineAddPhotoBody;

  /// Intro form tambah foto kuliner
  ///
  /// In id, this message translates to:
  /// **'Pilih hingga 5 foto. Foto langsung tayang setelah terkirim.'**
  String get cuisineAddPhotoIntro;

  /// No description provided for @cuisineAddPhotoRequired.
  ///
  /// In id, this message translates to:
  /// **'Pilih minimal satu foto dulu ya.'**
  String get cuisineAddPhotoRequired;

  /// No description provided for @cuisineAddPhotoSentTitle.
  ///
  /// In id, this message translates to:
  /// **'Foto terkirim'**
  String get cuisineAddPhotoSentTitle;

  /// No description provided for @cuisineAddPhotoSentBody.
  ///
  /// In id, this message translates to:
  /// **'Terima kasih. Foto kuliner sudah ditambahkan.'**
  String get cuisineAddPhotoSentBody;

  /// No description provided for @placePhotosNotFoundTitle.
  ///
  /// In id, this message translates to:
  /// **'Foto tidak ditemukan'**
  String get placePhotosNotFoundTitle;

  /// No description provided for @placePhotosNotFoundBody.
  ///
  /// In id, this message translates to:
  /// **'Tempat ini belum punya foto, atau datanya gagal dimuat.'**
  String get placePhotosNotFoundBody;

  /// No description provided for @placePhotosEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada foto untuk tempat ini.'**
  String get placePhotosEmpty;

  /// No description provided for @placePhotosUpload.
  ///
  /// In id, this message translates to:
  /// **'Unggah foto'**
  String get placePhotosUpload;

  /// No description provided for @placePinPickerTitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih titik'**
  String get placePinPickerTitle;

  /// No description provided for @placePinPickerSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari nama atau tempel tautan Maps'**
  String get placePinPickerSearchHint;

  /// No description provided for @placePinPickerTooShort.
  ///
  /// In id, this message translates to:
  /// **'Ketik minimal 3 huruf.'**
  String get placePinPickerTooShort;

  /// No description provided for @placePinPickerSearching.
  ///
  /// In id, this message translates to:
  /// **'Mencari...'**
  String get placePinPickerSearching;

  /// No description provided for @placePinPickerNotFound.
  ///
  /// In id, this message translates to:
  /// **'Tidak ketemu di Kabupaten Sambas.'**
  String get placePinPickerNotFound;

  /// No description provided for @placePinPickerOutOfBounds.
  ///
  /// In id, this message translates to:
  /// **'Titik harus di dalam Kabupaten Sambas.'**
  String get placePinPickerOutOfBounds;

  /// No description provided for @placePinPickerRemove.
  ///
  /// In id, this message translates to:
  /// **'Hapus koordinat'**
  String get placePinPickerRemove;

  /// No description provided for @placePinPickerUsePoint.
  ///
  /// In id, this message translates to:
  /// **'Pakai titik ini'**
  String get placePinPickerUsePoint;

  /// Label fallback hasil Nominatim tanpa display_name
  ///
  /// In id, this message translates to:
  /// **'Titik di Sambas'**
  String get placePinPickerFallbackLabel;

  /// Tombol shortcut membuka Google Maps di luar app
  ///
  /// In id, this message translates to:
  /// **'Buka Google Maps'**
  String get placePinPickerOpenMaps;

  /// Hint saat API resolve URL Google Maps
  ///
  /// In id, this message translates to:
  /// **'Membaca tautan Maps...'**
  String get placePinPickerResolvingUrl;

  /// Hint sukses setelah paste tautan Maps
  ///
  /// In id, this message translates to:
  /// **'Titik dari Google Maps'**
  String get placePinPickerFromMaps;

  /// Error MAPS_URL_INVALID di pin picker
  ///
  /// In id, this message translates to:
  /// **'Tautan itu bukan Google Maps yang kami kenali. Tempel tautan share dari Maps ya.'**
  String get placePinPickerMapsUrlInvalid;

  /// Error MAPS_URL_NO_COORDS di pin picker
  ///
  /// In id, this message translates to:
  /// **'Tautan Maps tidak punya titik. Di Maps, share pin lokasinya lalu tempel lagi.'**
  String get placePinPickerMapsUrlNoCoords;

  /// Error MAPS_URL_OUT_OF_BOUNDS di pin picker
  ///
  /// In id, this message translates to:
  /// **'Titik di tautan di luar Kabupaten Sambas. Pilih lokasi di dalam Sambas ya.'**
  String get placePinPickerMapsUrlOutOfBounds;

  /// Error resolve Maps URL generik / jaringan
  ///
  /// In id, this message translates to:
  /// **'Gagal membaca tautan Maps. Coba lagi sebentar ya.'**
  String get placePinPickerMapsUrlFailed;

  /// Semantics / tooltip tombol X clear field pin picker
  ///
  /// In id, this message translates to:
  /// **'Hapus teks'**
  String get placePinPickerClearField;

  /// Tombol kecil tempel clipboard di pin picker
  ///
  /// In id, this message translates to:
  /// **'Tempel'**
  String get placePinPickerPaste;

  /// Toast bila paste ditekan tapi clipboard kosong
  ///
  /// In id, this message translates to:
  /// **'Clipboard kosong'**
  String get placePinPickerClipboardEmpty;

  /// No description provided for @placeProposalsTitle.
  ///
  /// In id, this message translates to:
  /// **'Usulan wisata'**
  String get placeProposalsTitle;

  /// No description provided for @placeProposalsCancelTitle.
  ///
  /// In id, this message translates to:
  /// **'Batalkan usulan?'**
  String get placeProposalsCancelTitle;

  /// No description provided for @placeProposalsCancelBody.
  ///
  /// In id, this message translates to:
  /// **'Usulan yang dibatalkan tidak dikirim ke peninjau.'**
  String get placeProposalsCancelBody;

  /// No description provided for @placeProposalsCancelAction.
  ///
  /// In id, this message translates to:
  /// **'Batalkan'**
  String get placeProposalsCancelAction;

  /// No description provided for @placeProposalsLoginGate.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk melihat usulan kamu'**
  String get placeProposalsLoginGate;

  /// No description provided for @placeProposalsLoadFailedTitle.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat usulan'**
  String get placeProposalsLoadFailedTitle;

  /// No description provided for @placeProposalsLoadFailedBody.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat usulan. Periksa koneksi lalu coba lagi.'**
  String get placeProposalsLoadFailedBody;

  /// No description provided for @placeProposalsEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada usulan'**
  String get placeProposalsEmptyTitle;

  /// No description provided for @placeProposalsEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Status usulan yang sudah direview akan muncul di sini.'**
  String get placeProposalsEmptyBody;

  /// No description provided for @placeProposalsKindNew.
  ///
  /// In id, this message translates to:
  /// **'Tempat baru'**
  String get placeProposalsKindNew;

  /// No description provided for @placeProposalsKindEdit.
  ///
  /// In id, this message translates to:
  /// **'Suntingan'**
  String get placeProposalsKindEdit;

  /// No description provided for @placeProposalsRejectReason.
  ///
  /// In id, this message translates to:
  /// **'Alasan: {reason}'**
  String placeProposalsRejectReason(String reason);

  /// No description provided for @culinaryFormTitleCuisine.
  ///
  /// In id, this message translates to:
  /// **'Usul kuliner'**
  String get culinaryFormTitleCuisine;

  /// No description provided for @culinaryFormTitlePlace.
  ///
  /// In id, this message translates to:
  /// **'Usul usaha'**
  String get culinaryFormTitlePlace;

  /// No description provided for @culinaryFormTitleLink.
  ///
  /// In id, this message translates to:
  /// **'Tandai penjual'**
  String get culinaryFormTitleLink;

  /// No description provided for @culinaryFormPickBoth.
  ///
  /// In id, this message translates to:
  /// **'Pilih kuliner dan tempatnya dulu ya.'**
  String get culinaryFormPickBoth;

  /// No description provided for @culinaryFormNameTooShort.
  ///
  /// In id, this message translates to:
  /// **'Nama minimal 3 huruf ya.'**
  String get culinaryFormNameTooShort;

  /// Validasi nama usulan kuliner melebihi batas API
  ///
  /// In id, this message translates to:
  /// **'Nama maksimal 120 huruf ya.'**
  String get culinaryFormNameTooLong;

  /// Validasi satu item bahan usulan kuliner melebihi batas API
  ///
  /// In id, this message translates to:
  /// **'Satu bahan maksimal 120 huruf. Pendekkan atau pecah dengan koma.'**
  String get culinaryFormIngredientTooLong;

  /// No description provided for @culinaryFormLinkIntro.
  ///
  /// In id, this message translates to:
  /// **'Bantu hubungkan kuliner dengan tempat yang menjualnya. Wajib masuk dulu.'**
  String get culinaryFormLinkIntro;

  /// No description provided for @culinaryFormIntro.
  ///
  /// In id, this message translates to:
  /// **'Isi yang kamu tahu saja. Nama wajib, sisanya boleh menyusul - admin bisa melengkapi.'**
  String get culinaryFormIntro;

  /// No description provided for @culinaryFormFieldCuisine.
  ///
  /// In id, this message translates to:
  /// **'Kuliner'**
  String get culinaryFormFieldCuisine;

  /// No description provided for @culinaryFormSearchCuisine.
  ///
  /// In id, this message translates to:
  /// **'Cari kuliner'**
  String get culinaryFormSearchCuisine;

  /// No description provided for @culinaryFormFieldPlace.
  ///
  /// In id, this message translates to:
  /// **'Usaha/penjual'**
  String get culinaryFormFieldPlace;

  /// No description provided for @culinaryFormSearchPlace.
  ///
  /// In id, this message translates to:
  /// **'Cari usaha'**
  String get culinaryFormSearchPlace;

  /// No description provided for @culinaryFormNameCuisineLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama kuliner'**
  String get culinaryFormNameCuisineLabel;

  /// No description provided for @culinaryFormNamePlaceLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama usaha'**
  String get culinaryFormNamePlaceLabel;

  /// No description provided for @culinaryFormNamePlaceHint.
  ///
  /// In id, this message translates to:
  /// **'Nama usaha atau penjual'**
  String get culinaryFormNamePlaceHint;

  /// No description provided for @culinaryFormIngredientsOptional.
  ///
  /// In id, this message translates to:
  /// **'Bahan (opsional)'**
  String get culinaryFormIngredientsOptional;

  /// No description provided for @culinaryFormAddressOptional.
  ///
  /// In id, this message translates to:
  /// **'Alamat (opsional)'**
  String get culinaryFormAddressOptional;

  /// No description provided for @culinaryFormAddressHint.
  ///
  /// In id, this message translates to:
  /// **'Jalan, nomor, patokan'**
  String get culinaryFormAddressHint;

  /// No description provided for @culinaryFormLocationHintOptional.
  ///
  /// In id, this message translates to:
  /// **'Patokan lokasi (opsional)'**
  String get culinaryFormLocationHintOptional;

  /// No description provided for @culinaryFormLocationHintHint.
  ///
  /// In id, this message translates to:
  /// **'Depan pasar, sebelah masjid'**
  String get culinaryFormLocationHintHint;

  /// No description provided for @culinaryFormPhotoAttribution.
  ///
  /// In id, this message translates to:
  /// **'Foto akan diatribusikan ke namamu dengan lisensi {license}.'**
  String culinaryFormPhotoAttribution(String license);

  /// No description provided for @culinaryFormSentBody.
  ///
  /// In id, this message translates to:
  /// **'Admin akan meninjau dulu. Terima kasih sudah bantu lengkapi data kuliner Sambas.'**
  String get culinaryFormSentBody;

  /// No description provided for @placeFormTitleCreate.
  ///
  /// In id, this message translates to:
  /// **'Usulkan wisata'**
  String get placeFormTitleCreate;

  /// No description provided for @placeFormPickType.
  ///
  /// In id, this message translates to:
  /// **'Pilih kategori wisata'**
  String get placeFormPickType;

  /// No description provided for @placeFormNameRequired.
  ///
  /// In id, this message translates to:
  /// **'Nama wajib diisi.'**
  String get placeFormNameRequired;

  /// Error saat submit suntingan wisata tanpa place_id (katalog/detail belum siap)
  ///
  /// In id, this message translates to:
  /// **'Data tempat belum termuat. Tutup lalu buka usulan perubahan lagi.'**
  String get placeFormEditPlaceMissing;

  /// No description provided for @placeFormNameInvalid.
  ///
  /// In id, this message translates to:
  /// **'Nama perlu mengandung huruf atau angka.'**
  String get placeFormNameInvalid;

  /// No description provided for @placeFormPointOutside.
  ///
  /// In id, this message translates to:
  /// **'Titik harus di dalam Kabupaten Sambas.'**
  String get placeFormPointOutside;

  /// No description provided for @placeFormPhotoToast.
  ///
  /// In id, this message translates to:
  /// **'Foto langsung tampil'**
  String get placeFormPhotoToast;

  /// No description provided for @placeFormPhotoBody.
  ///
  /// In id, this message translates to:
  /// **'Nama kamu tercantum sebagai kredit. Foto ke tempat yang sudah terbit langsung tampil.'**
  String get placeFormPhotoBody;

  /// Judul info di form usul wisata (kredit kontributor)
  ///
  /// In id, this message translates to:
  /// **'Terima kasih sudah ikut berkontribusi!'**
  String get placeFormProposalThanks;

  /// Isi info kredit kontributor di form usul wisata
  ///
  /// In id, this message translates to:
  /// **'Nama kamu akan dicantumkan sebagai kontributor setelah usulan ditinjau dan disetujui.'**
  String get placeFormProposalBody;

  /// No description provided for @placeFormStepOf.
  ///
  /// In id, this message translates to:
  /// **'Langkah {step} dari {total}: {label}'**
  String placeFormStepOf(int step, int total, String label);

  /// No description provided for @placeFormNext.
  ///
  /// In id, this message translates to:
  /// **'Lanjut'**
  String get placeFormNext;

  /// No description provided for @placeFormSending.
  ///
  /// In id, this message translates to:
  /// **'Mengirim...'**
  String get placeFormSending;

  /// No description provided for @placeFormName.
  ///
  /// In id, this message translates to:
  /// **'Nama'**
  String get placeFormName;

  /// No description provided for @placeFormNameHint.
  ///
  /// In id, this message translates to:
  /// **'Nama tempat'**
  String get placeFormNameHint;

  /// No description provided for @placeFormCategory.
  ///
  /// In id, this message translates to:
  /// **'Kategori'**
  String get placeFormCategory;

  /// No description provided for @placeFormPickCategory.
  ///
  /// In id, this message translates to:
  /// **'Pilih kategori'**
  String get placeFormPickCategory;

  /// No description provided for @placeFormDescription.
  ///
  /// In id, this message translates to:
  /// **'Deskripsi'**
  String get placeFormDescription;

  /// No description provided for @placeFormDescriptionHint.
  ///
  /// In id, this message translates to:
  /// **'Opsional - ceritakan tempat ini'**
  String get placeFormDescriptionHint;

  /// No description provided for @placeFormMapHint.
  ///
  /// In id, this message translates to:
  /// **'Ketuk peta untuk memilih koordinat. Opsional.'**
  String get placeFormMapHint;

  /// No description provided for @placeFormContactHint.
  ///
  /// In id, this message translates to:
  /// **'Nomor, email, atau catatan'**
  String get placeFormContactHint;

  /// No description provided for @placeFormHoursHint.
  ///
  /// In id, this message translates to:
  /// **'Opsional'**
  String get placeFormHoursHint;

  /// Label picker jam mulai operasional wisata
  ///
  /// In id, this message translates to:
  /// **'Buka'**
  String get placeFormHoursOpen;

  /// Label picker jam selesai operasional wisata
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get placeFormHoursClose;

  /// Placeholder dan tombol sheet picker jam buka wisata
  ///
  /// In id, this message translates to:
  /// **'Pilih jam'**
  String get placeFormHoursPick;

  /// Tombol mengosongkan jam buka wisata
  ///
  /// In id, this message translates to:
  /// **'Hapus jam buka'**
  String get placeFormHoursClear;

  /// Jam buka lama yang bukan hasil picker, ditampilkan sampai diganti
  ///
  /// In id, this message translates to:
  /// **'Catatan lama: {hours}. Pilih jam baru kalau mau menggantinya.'**
  String placeFormHoursLegacy(String hours);

  /// No description provided for @placeFormLoginGate.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk mengusulkan tempat. Nama kamu tercantum sebagai kredit.'**
  String get placeFormLoginGate;

  /// No description provided for @placeFormStepInfo.
  ///
  /// In id, this message translates to:
  /// **'Informasi umum'**
  String get placeFormStepInfo;

  /// No description provided for @placeFormStepLocation.
  ///
  /// In id, this message translates to:
  /// **'Lokasi'**
  String get placeFormStepLocation;

  /// No description provided for @placeFormStepContact.
  ///
  /// In id, this message translates to:
  /// **'Kontak'**
  String get placeFormStepContact;

  /// No description provided for @placeFormStepPhoto.
  ///
  /// In id, this message translates to:
  /// **'Foto'**
  String get placeFormStepPhoto;

  /// No description provided for @placeFormSubmitPhoto.
  ///
  /// In id, this message translates to:
  /// **'Kirim foto'**
  String get placeFormSubmitPhoto;

  /// No description provided for @wilayahTapKecamatan.
  ///
  /// In id, this message translates to:
  /// **'Ketuk area kecamatan'**
  String get wilayahTapKecamatan;

  /// No description provided for @wilayahTapKecamatanHint.
  ///
  /// In id, this message translates to:
  /// **'Ketuk salah satu area kecamatan untuk melihat desa di dalamnya.'**
  String get wilayahTapKecamatanHint;

  /// Tooltip/tombol batal seleksi kecamatan di kartu floating Wilayah
  ///
  /// In id, this message translates to:
  /// **'Batalkan pilihan'**
  String get wilayahClearSelection;

  /// Tooltip tombol saat garis batas kecamatan sedang tampil
  ///
  /// In id, this message translates to:
  /// **'Sembunyikan batas kecamatan'**
  String get wilayahToggleBordersHide;

  /// Tooltip tombol saat garis batas kecamatan disembunyikan
  ///
  /// In id, this message translates to:
  /// **'Tampilkan batas kecamatan'**
  String get wilayahToggleBordersShow;

  /// Tooltip tombol saat pin wisata sedang tampil di peta
  ///
  /// In id, this message translates to:
  /// **'Sembunyikan pin wisata'**
  String get wilayahToggleWisataHide;

  /// Tooltip tombol saat pin wisata belum tampil di peta
  ///
  /// In id, this message translates to:
  /// **'Tampilkan pin wisata'**
  String get wilayahToggleWisataShow;

  /// Tooltip tombol saat pin usaha sedang tampil di peta
  ///
  /// In id, this message translates to:
  /// **'Sembunyikan pin usaha'**
  String get wilayahToggleUsahaHide;

  /// Tooltip tombol saat pin usaha belum tampil di peta
  ///
  /// In id, this message translates to:
  /// **'Tampilkan pin usaha'**
  String get wilayahToggleUsahaShow;

  /// No description provided for @wilayahSearchVillageHint.
  ///
  /// In id, this message translates to:
  /// **'Cari desa...'**
  String get wilayahSearchVillageHint;

  /// No description provided for @wilayahDesaCount.
  ///
  /// In id, this message translates to:
  /// **'{count} desa'**
  String wilayahDesaCount(int count);

  /// No description provided for @wilayahWisataCount.
  ///
  /// In id, this message translates to:
  /// **'{count} wisata'**
  String wilayahWisataCount(int count);

  /// No description provided for @wilayahUsahaInKecamatan.
  ///
  /// In id, this message translates to:
  /// **'Usaha di kecamatan ini'**
  String get wilayahUsahaInKecamatan;

  /// No description provided for @wilayahAcaraInKecamatan.
  ///
  /// In id, this message translates to:
  /// **'Acara di kecamatan ini'**
  String get wilayahAcaraInKecamatan;

  /// No description provided for @wilayahVillageListFailed.
  ///
  /// In id, this message translates to:
  /// **'Daftar desa belum bisa dimuat. Coba lagi dalam beberapa saat.'**
  String get wilayahVillageListFailed;

  /// No description provided for @wilayahReload.
  ///
  /// In id, this message translates to:
  /// **'Muat ulang'**
  String get wilayahReload;

  /// No description provided for @wilayahNoWisata.
  ///
  /// In id, this message translates to:
  /// **'Belum ada wisata di kecamatan ini.'**
  String get wilayahNoWisata;

  /// No description provided for @wilayahNoUsaha.
  ///
  /// In id, this message translates to:
  /// **'Belum ada usaha di kecamatan ini.'**
  String get wilayahNoUsaha;

  /// No description provided for @wilayahNoAcara.
  ///
  /// In id, this message translates to:
  /// **'Belum ada acara di kecamatan ini.'**
  String get wilayahNoAcara;

  /// No description provided for @wilayahLoadingUsaha.
  ///
  /// In id, this message translates to:
  /// **'Memuat daftar usaha...'**
  String get wilayahLoadingUsaha;

  /// No description provided for @wilayahLoadingAcara.
  ///
  /// In id, this message translates to:
  /// **'Memuat acara...'**
  String get wilayahLoadingAcara;

  /// No description provided for @wilayahLoadingVillage.
  ///
  /// In id, this message translates to:
  /// **'Memuat desa...'**
  String get wilayahLoadingVillage;

  /// No description provided for @wilayahLoadingVillageList.
  ///
  /// In id, this message translates to:
  /// **'Memuat daftar desa...'**
  String get wilayahLoadingVillageList;

  /// No description provided for @wilayahSearchVillageCta.
  ///
  /// In id, this message translates to:
  /// **'Cari desa'**
  String get wilayahSearchVillageCta;

  /// No description provided for @wilayahSeeArea.
  ///
  /// In id, this message translates to:
  /// **'Lihat area'**
  String get wilayahSeeArea;

  /// No description provided for @wilayahKecamatanProfile.
  ///
  /// In id, this message translates to:
  /// **'Profil Kecamatan'**
  String get wilayahKecamatanProfile;

  /// Tombol di kartu mode desa Wilayah: batalkan desa aktif, balik ke mode kecamatan
  ///
  /// In id, this message translates to:
  /// **'Kembali ke kecamatan'**
  String get wilayahBackToKecamatan;

  /// Tombol di kartu mode desa Wilayah: buka halaman profil desa
  ///
  /// In id, this message translates to:
  /// **'Profil Desa'**
  String get wilayahDesaProfile;

  /// Subjudul kartu mode desa Wilayah: kecamatan induk
  ///
  /// In id, this message translates to:
  /// **'Kec. {name}'**
  String wilayahDesaInKecamatan(String name);

  /// No description provided for @wilayahScrollDown.
  ///
  /// In id, this message translates to:
  /// **'Gulir ke bawah'**
  String get wilayahScrollDown;

  /// No description provided for @exploreUploadImageFailed.
  ///
  /// In id, this message translates to:
  /// **'Unggah foto gagal'**
  String get exploreUploadImageFailed;

  /// No description provided for @exploreSubmitFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengirim. Coba lagi ya.'**
  String get exploreSubmitFailed;

  /// No description provided for @placeSaveFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyimpan. Coba lagi ya.'**
  String get placeSaveFailed;

  /// No description provided for @nominatimSearchFailed.
  ///
  /// In id, this message translates to:
  /// **'Pencarian gagal. Coba lagi sebentar.'**
  String get nominatimSearchFailed;

  /// No description provided for @placeFormPhotoRequired.
  ///
  /// In id, this message translates to:
  /// **'Pilih minimal satu foto.'**
  String get placeFormPhotoRequired;

  /// No description provided for @contributeTitle.
  ///
  /// In id, this message translates to:
  /// **'Usulkan'**
  String get contributeTitle;

  /// No description provided for @contributeCheckFieldsTitle.
  ///
  /// In id, this message translates to:
  /// **'Periksa kembali isian yang ditandai merah'**
  String get contributeCheckFieldsTitle;

  /// No description provided for @contributeSubmitting.
  ///
  /// In id, this message translates to:
  /// **'Mengirim...'**
  String get contributeSubmitting;

  /// No description provided for @contributeSubmitCta.
  ///
  /// In id, this message translates to:
  /// **'Kirim Usulan'**
  String get contributeSubmitCta;

  /// No description provided for @contributeSentPending.
  ///
  /// In id, this message translates to:
  /// **'Setiap kosakata yang diajukan akan melalui proses voting warga untuk ditinjau dan divalidasi bersama, demi menjaga kualitas data komunitas.'**
  String get contributeSentPending;

  /// No description provided for @contributeSentGuest.
  ///
  /// In id, this message translates to:
  /// **'Dikirim sebagai tamu. Katanya sudah tayang, menunggu pengecekan warga.'**
  String get contributeSentGuest;

  /// No description provided for @contributeBulkTitle.
  ///
  /// In id, this message translates to:
  /// **'Usulkan banyak sekaligus'**
  String get contributeBulkTitle;

  /// No description provided for @contributeBulkSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Isi beberapa kata dan terjemahan dalam satu layar'**
  String get contributeBulkSubtitle;

  /// No description provided for @contributeHowToFill.
  ///
  /// In id, this message translates to:
  /// **'Cara mengisi'**
  String get contributeHowToFill;

  /// No description provided for @contributeMultiClassHint.
  ///
  /// In id, this message translates to:
  /// **'Kata bisa punya lebih dari satu kelas (mis. kata benda sekaligus kata kerja)? Aktifkan mode Lengkap, lalu Tambah makna.'**
  String get contributeMultiClassHint;

  /// No description provided for @contributeLemmaLabel.
  ///
  /// In id, this message translates to:
  /// **'Kata / ungkapan Sambas *'**
  String get contributeLemmaLabel;

  /// No description provided for @contributeLemmaHint.
  ///
  /// In id, this message translates to:
  /// **'Isi kata, peribahasa, atau ungkapan'**
  String get contributeLemmaHint;

  /// Label field IPA di form usul kata baru
  ///
  /// In id, this message translates to:
  /// **'Pelafalan (opsional)'**
  String get contributePronunciationLabel;

  /// Info tip field pelafalan di usul kata
  ///
  /// In id, this message translates to:
  /// **'Opsional. Tempel teks IPA dari kamus atau generator. Disimpan tanpa garis miring.'**
  String get contributePronunciationHint;

  /// Hint input IPA di form usul kata
  ///
  /// In id, this message translates to:
  /// **'Contoh: sa.dap atau /sa.dap/'**
  String get contributePronunciationFieldHint;

  /// No description provided for @contributeTranslationLabel.
  ///
  /// In id, this message translates to:
  /// **'Terjemahan Indonesia *'**
  String get contributeTranslationLabel;

  /// No description provided for @contributeTranslationHint.
  ///
  /// In id, this message translates to:
  /// **'Satu kata/frasa setara di Indonesia'**
  String get contributeTranslationHint;

  /// No description provided for @contributeKbbiHint.
  ///
  /// In id, this message translates to:
  /// **'Tekan icon buku untuk mencari definisi di KBBI'**
  String get contributeKbbiHint;

  /// No description provided for @contributeDefinitionLabel.
  ///
  /// In id, this message translates to:
  /// **'Penjelasan arti'**
  String get contributeDefinitionLabel;

  /// No description provided for @contributeDefinitionHint.
  ///
  /// In id, this message translates to:
  /// **'Muncul setelah satu makna dipilih dari KBBI. Tetap jika terjemahan dikosongkan; hilang jika terjemahan diganti kata lain.'**
  String get contributeDefinitionHint;

  /// No description provided for @contributeKindLabel.
  ///
  /// In id, this message translates to:
  /// **'Jenis'**
  String get contributeKindLabel;

  /// No description provided for @contributeKindHint.
  ///
  /// In id, this message translates to:
  /// **'Opsional. Pilih Idiom/Peribahasa/Ungkapan bila usulan berupa frasa; kata tunggal tidak perlu dipilih.'**
  String get contributeKindHint;

  /// Label field kategori topik lemma di form usul kata
  ///
  /// In id, this message translates to:
  /// **'Kategori'**
  String get contributeCategoryLabel;

  /// No description provided for @contributeCategoryHint.
  ///
  /// In id, this message translates to:
  /// **'Opsional. Tag topik lemma (hewan, budaya, buah-buahan). Satu kata boleh lebih dari satu.'**
  String get contributeCategoryHint;

  /// No description provided for @contributeCategoryPick.
  ///
  /// In id, this message translates to:
  /// **'Pilih kategori'**
  String get contributeCategoryPick;

  /// No description provided for @contributeCategorySheetTitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih kategori'**
  String get contributeCategorySheetTitle;

  /// No description provided for @contributeCategorySheetSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Boleh lebih dari satu. Chip muncul di atas detail kata.'**
  String get contributeCategorySheetSubtitle;

  /// No description provided for @contributeCategorySheetDone.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get contributeCategorySheetDone;

  /// No description provided for @contributeCategorySearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari kategori'**
  String get contributeCategorySearchHint;

  /// No description provided for @contributeCategoryEmpty.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada kategori yang cocok'**
  String get contributeCategoryEmpty;

  /// No description provided for @contributeCategoryLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat kategori'**
  String get contributeCategoryLoadFailed;

  /// No description provided for @contributeRegisterLabel.
  ///
  /// In id, this message translates to:
  /// **'Register'**
  String get contributeRegisterLabel;

  /// No description provided for @contributeRegisterHint.
  ///
  /// In id, this message translates to:
  /// **'Opsional. Gaya atau pantangan berbahasa. Halus dan Kasar tidak bisa dipilih bersamaan.'**
  String get contributeRegisterHint;

  /// No description provided for @contributeWarningLabel.
  ///
  /// In id, this message translates to:
  /// **'Peringatan'**
  String get contributeWarningLabel;

  /// No description provided for @contributeWarningHint.
  ///
  /// In id, this message translates to:
  /// **'Opsional. Sensitivitas isi makna.'**
  String get contributeWarningHint;

  /// No description provided for @contributeDialectLabel.
  ///
  /// In id, this message translates to:
  /// **'Dialek'**
  String get contributeDialectLabel;

  /// No description provided for @contributeDialectLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal muat dialek'**
  String get contributeDialectLoadFailed;

  /// No description provided for @contributeDialectPick.
  ///
  /// In id, this message translates to:
  /// **'Pilih dialek…'**
  String get contributeDialectPick;

  /// No description provided for @contributeMeaningLabel.
  ///
  /// In id, this message translates to:
  /// **'Makna *'**
  String get contributeMeaningLabel;

  /// No description provided for @contributeMeaningGuide.
  ///
  /// In id, this message translates to:
  /// **'Satu kata bisa punya beberapa arti.\n\nTiap blok: centang Penjelasan arti dan/atau Terjemahan, isi kelas kata.\n\nKelas kata mengikuti tiap makna - kata bisa jadi kata benda di makna pertama, kata kerja di makna kedua. Pakai Tambah makna.'**
  String get contributeMeaningGuide;

  /// No description provided for @contributeAddMeaning.
  ///
  /// In id, this message translates to:
  /// **'Tambah makna'**
  String get contributeAddMeaning;

  /// No description provided for @contributeMaxMeanings.
  ///
  /// In id, this message translates to:
  /// **'Maksimal {max} makna per usulan.'**
  String contributeMaxMeanings(int max);

  /// No description provided for @contributeCompletenessLabel.
  ///
  /// In id, this message translates to:
  /// **'Kelengkapan'**
  String get contributeCompletenessLabel;

  /// No description provided for @contributeCompletenessHint.
  ///
  /// In id, this message translates to:
  /// **'Opsional: variasi ejaan, sinonim, antonim. Dibuka di bottomsheet.'**
  String get contributeCompletenessHint;

  /// No description provided for @contributeCompletenessHintField.
  ///
  /// In id, this message translates to:
  /// **'Tambah variasi, sinonim, antonim…'**
  String get contributeCompletenessHintField;

  /// No description provided for @contributeImagesLabel.
  ///
  /// In id, this message translates to:
  /// **'Gambar'**
  String get contributeImagesLabel;

  /// No description provided for @contributeImagesHint.
  ///
  /// In id, this message translates to:
  /// **'Opsional. Media Explorer tanpa login; kamera/galeri perlu masuk. Maks 3.'**
  String get contributeImagesHint;

  /// No description provided for @contributeRegisterConflict.
  ///
  /// In id, this message translates to:
  /// **'Halus dan Kasar tidak bisa dipilih bersamaan'**
  String get contributeRegisterConflict;

  /// No description provided for @contributeKbbiFilled.
  ///
  /// In id, this message translates to:
  /// **'{parts} diisi dari KBBI - silakan review'**
  String contributeKbbiFilled(String parts);

  /// No description provided for @contributeTranslationMissingTitle.
  ///
  /// In id, this message translates to:
  /// **'Isi terjemahan bahasa Indonesia'**
  String get contributeTranslationMissingTitle;

  /// No description provided for @contributeMeaningIncomplete.
  ///
  /// In id, this message translates to:
  /// **'Makna {index}: centang dulu Penjelasan arti dan/atau Terjemahan'**
  String contributeMeaningIncomplete(int index);

  /// No description provided for @contributeWaitUpload.
  ///
  /// In id, this message translates to:
  /// **'Tunggu upload gambar selesai'**
  String get contributeWaitUpload;

  /// No description provided for @contributeRemoveFailedImage.
  ///
  /// In id, this message translates to:
  /// **'Hapus gambar yang gagal diunggah dulu'**
  String get contributeRemoveFailedImage;

  /// No description provided for @contributeHistoryRecorded.
  ///
  /// In id, this message translates to:
  /// **'Tercatat di riwayat'**
  String get contributeHistoryRecorded;

  /// No description provided for @contributeSeeHistory.
  ///
  /// In id, this message translates to:
  /// **'Lihat riwayat'**
  String get contributeSeeHistory;

  /// No description provided for @contributeSentTitle.
  ///
  /// In id, this message translates to:
  /// **'Usulan terkirim'**
  String get contributeSentTitle;

  /// No description provided for @contributeSentPublishedBody.
  ///
  /// In id, this message translates to:
  /// **'\"{lemma}\" sudah tayang dengan label Menunggu pengecekan. Tim kami cek kemudian.'**
  String contributeSentPublishedBody(String lemma);

  /// No description provided for @contributeSentPublishedNoLemma.
  ///
  /// In id, this message translates to:
  /// **'Kata sudah tayang dengan label Menunggu pengecekan. Tim kami cek kemudian.'**
  String get contributeSentPublishedNoLemma;

  /// No description provided for @contributeAddAnother.
  ///
  /// In id, this message translates to:
  /// **'Tambah lagi'**
  String get contributeAddAnother;

  /// No description provided for @contributeSeeProposals.
  ///
  /// In id, this message translates to:
  /// **'Lihat usulan'**
  String get contributeSeeProposals;

  /// No description provided for @contributeGoHome.
  ///
  /// In id, this message translates to:
  /// **'Ke beranda'**
  String get contributeGoHome;

  /// No description provided for @contributeChecking.
  ///
  /// In id, this message translates to:
  /// **'Memeriksa ketersediaan kata...'**
  String get contributeChecking;

  /// No description provided for @contributeDuplicateExists.
  ///
  /// In id, this message translates to:
  /// **'Kata ini sudah ada di kamus. Kamu tetap boleh kirim usulan untuk menambah makna baru.'**
  String get contributeDuplicateExists;

  /// No description provided for @contributeLemmaAvailable.
  ///
  /// In id, this message translates to:
  /// **'Kata belum terdaftar di kamus. Silakan lanjut kirim usulan.'**
  String get contributeLemmaAvailable;

  /// No description provided for @contributeMeaningN.
  ///
  /// In id, this message translates to:
  /// **'Makna {index}'**
  String contributeMeaningN(int index);

  /// No description provided for @contributeRemove.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get contributeRemove;

  /// No description provided for @contributeWhatYouKnow.
  ///
  /// In id, this message translates to:
  /// **'Apa yang kamu ketahui? *'**
  String get contributeWhatYouKnow;

  /// No description provided for @contributeWhatYouKnowGuide.
  ///
  /// In id, this message translates to:
  /// **'Centang yang kamu tahu (boleh keduanya).\n\n• Penjelasan arti - uraian makna berbahasa Indonesia.\n• Terjemahan - satu kata/frasa setara.\n\nForm di bawah muncul sesuai centangan.'**
  String get contributeWhatYouKnowGuide;

  /// No description provided for @contributeTranslationSbsLabel.
  ///
  /// In id, this message translates to:
  /// **'Terjemahan Sambas *'**
  String get contributeTranslationSbsLabel;

  /// No description provided for @contributeTranslationSbsHint.
  ///
  /// In id, this message translates to:
  /// **'Satu kata/frasa Sambas yang setara - bukan uraian panjang.'**
  String get contributeTranslationSbsHint;

  /// No description provided for @contributeTranslationIdnGuide.
  ///
  /// In id, this message translates to:
  /// **'Satu kata/frasa Indonesia yang setara dengan kata Sambas.\n\nContoh: “makan”. Beda dari penjelasan arti (“aktivitas memasukkan makanan ke mulut”).'**
  String get contributeTranslationIdnGuide;

  /// No description provided for @contributeTranslationSbsHintField.
  ///
  /// In id, this message translates to:
  /// **'Terjemahan dalam bahasa Sambas'**
  String get contributeTranslationSbsHintField;

  /// No description provided for @contributeWordClassLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal muat kelas kata'**
  String get contributeWordClassLoadFailed;

  /// No description provided for @contributeWordClassLabel.
  ///
  /// In id, this message translates to:
  /// **'Kelas kata *'**
  String get contributeWordClassLabel;

  /// No description provided for @contributeWordClassHint.
  ///
  /// In id, this message translates to:
  /// **'Nomina, verba, adjektiva, dsb. Bisa dibantu isi lewat ikon buku di kolom terjemahan.'**
  String get contributeWordClassHint;

  /// No description provided for @contributeWordClassPick.
  ///
  /// In id, this message translates to:
  /// **'Pilih kelas kata…'**
  String get contributeWordClassPick;

  /// No description provided for @contributeDefinitionFieldLabel.
  ///
  /// In id, this message translates to:
  /// **'Penjelasan arti *'**
  String get contributeDefinitionFieldLabel;

  /// No description provided for @contributeDefinitionGuide.
  ///
  /// In id, this message translates to:
  /// **'Uraian makna berbahasa Indonesia - bukan terjemahan satu kata.\n\nContoh: “aktivitas memasukkan makanan ke mulut”.'**
  String get contributeDefinitionGuide;

  /// No description provided for @contributeDefinitionHintField.
  ///
  /// In id, this message translates to:
  /// **'Jelaskan arti kata ini'**
  String get contributeDefinitionHintField;

  /// No description provided for @contributeDialectLoading.
  ///
  /// In id, this message translates to:
  /// **'Memuat dialek'**
  String get contributeDialectLoading;

  /// No description provided for @contributeRetry.
  ///
  /// In id, this message translates to:
  /// **'Ulangi'**
  String get contributeRetry;

  /// No description provided for @contributeModeSimple.
  ///
  /// In id, this message translates to:
  /// **'Sederhana'**
  String get contributeModeSimple;

  /// No description provided for @contributeModeComplete.
  ///
  /// In id, this message translates to:
  /// **'Lengkap'**
  String get contributeModeComplete;

  /// No description provided for @contributeBulkSentTitle.
  ///
  /// In id, this message translates to:
  /// **'Usulan terkirim'**
  String get contributeBulkSentTitle;

  /// No description provided for @contributeBulkPartialTitle.
  ///
  /// In id, this message translates to:
  /// **'Sebagian terkirim'**
  String get contributeBulkPartialTitle;

  /// No description provided for @contributeBulkSentOne.
  ///
  /// In id, this message translates to:
  /// **'1 kata berhasil dikirim.'**
  String get contributeBulkSentOne;

  /// No description provided for @contributeBulkSentMany.
  ///
  /// In id, this message translates to:
  /// **'{sent} kata berhasil dikirim.'**
  String contributeBulkSentMany(int sent);

  /// No description provided for @contributeBulkPartialBody.
  ///
  /// In id, this message translates to:
  /// **'{sent} terkirim, {failed} gagal. Perbaiki baris yang gagal lalu kirim ulang.'**
  String contributeBulkPartialBody(int sent, int failed);

  /// No description provided for @contributeBulkFix.
  ///
  /// In id, this message translates to:
  /// **'Perbaiki'**
  String get contributeBulkFix;

  /// No description provided for @contributeBulkProgress.
  ///
  /// In id, this message translates to:
  /// **'Mengirim {done}/{total}...'**
  String contributeBulkProgress(int done, int total);

  /// No description provided for @contributeBulkResendPending.
  ///
  /// In id, this message translates to:
  /// **'Kirim ulang yang belum terkirim'**
  String get contributeBulkResendPending;

  /// No description provided for @contributeBulkSendAll.
  ///
  /// In id, this message translates to:
  /// **'Kirim semua'**
  String get contributeBulkSendAll;

  /// No description provided for @contributeBulkHeader.
  ///
  /// In id, this message translates to:
  /// **'Usulkan banyak'**
  String get contributeBulkHeader;

  /// No description provided for @contributeBulkSentPending.
  ///
  /// In id, this message translates to:
  /// **'Setiap kosakata yang diajukan akan melalui proses voting warga untuk ditinjau dan divalidasi bersama, demi menjaga kualitas data komunitas.'**
  String get contributeBulkSentPending;

  /// No description provided for @contributeBulkSentGuest.
  ///
  /// In id, this message translates to:
  /// **'Dikirim sebagai tamu. Kata sudah tayang, menunggu pengecekan warga.'**
  String get contributeBulkSentGuest;

  /// No description provided for @contributeBulkMaxRowsHint.
  ///
  /// In id, this message translates to:
  /// **'Maksimal {max} kata. Isi kata Sambas dan terjemahan Indonesia.'**
  String contributeBulkMaxRowsHint(int max);

  /// No description provided for @contributeBulkAddRow.
  ///
  /// In id, this message translates to:
  /// **'Tambah baris'**
  String get contributeBulkAddRow;

  /// No description provided for @contributeBulkMaxRows.
  ///
  /// In id, this message translates to:
  /// **'Maksimal {max} baris per sesi.'**
  String contributeBulkMaxRows(int max);

  /// No description provided for @contributeBulkColumnSambas.
  ///
  /// In id, this message translates to:
  /// **'Sambas'**
  String get contributeBulkColumnSambas;

  /// No description provided for @contributeBulkColumnIndonesia.
  ///
  /// In id, this message translates to:
  /// **'Indonesia'**
  String get contributeBulkColumnIndonesia;

  /// No description provided for @contributeBulkLemmaField.
  ///
  /// In id, this message translates to:
  /// **'Kata Sambas baris {n}'**
  String contributeBulkLemmaField(int n);

  /// No description provided for @contributeBulkLemmaExists.
  ///
  /// In id, this message translates to:
  /// **'Kata Sambas baris {n}, sudah ada di kamus'**
  String contributeBulkLemmaExists(int n);

  /// No description provided for @contributeBulkTranslationField.
  ///
  /// In id, this message translates to:
  /// **'Terjemahan Indonesia baris {n}'**
  String contributeBulkTranslationField(int n);

  /// No description provided for @contributeBulkRowSent.
  ///
  /// In id, this message translates to:
  /// **'Terkirim'**
  String get contributeBulkRowSent;

  /// No description provided for @contributeBulkRemoveRow.
  ///
  /// In id, this message translates to:
  /// **'Hapus baris {index}'**
  String contributeBulkRemoveRow(int index);

  /// No description provided for @contributeRelationsSummaryVariants.
  ///
  /// In id, this message translates to:
  /// **'{count} variasi'**
  String contributeRelationsSummaryVariants(int count);

  /// No description provided for @contributeRelationsSummarySynonyms.
  ///
  /// In id, this message translates to:
  /// **'{count} sinonim'**
  String contributeRelationsSummarySynonyms(int count);

  /// No description provided for @contributeRelationsSummaryAntonyms.
  ///
  /// In id, this message translates to:
  /// **'{count} antonim'**
  String contributeRelationsSummaryAntonyms(int count);

  /// No description provided for @contributeRelationsSummaryNotes.
  ///
  /// In id, this message translates to:
  /// **'catatan'**
  String get contributeRelationsSummaryNotes;

  /// No description provided for @contributeRelationsEmptySummary.
  ///
  /// In id, this message translates to:
  /// **'Belum ada'**
  String get contributeRelationsEmptySummary;

  /// No description provided for @contributeRelationsMaxItems.
  ///
  /// In id, this message translates to:
  /// **'Maksimal {max} {label}'**
  String contributeRelationsMaxItems(int max, String label);

  /// No description provided for @contributeRelationsDuplicateLemma.
  ///
  /// In id, this message translates to:
  /// **'\"{item}\" sama dengan kata yang diusulkan'**
  String contributeRelationsDuplicateLemma(String item);

  /// No description provided for @contributeRelationsDuplicateItem.
  ///
  /// In id, this message translates to:
  /// **'\"{item}\" tertulis lebih dari sekali'**
  String contributeRelationsDuplicateItem(String item);

  /// No description provided for @contributeRelationsLabelVariants.
  ///
  /// In id, this message translates to:
  /// **'variasi'**
  String get contributeRelationsLabelVariants;

  /// No description provided for @contributeRelationsLabelSynonyms.
  ///
  /// In id, this message translates to:
  /// **'sinonim'**
  String get contributeRelationsLabelSynonyms;

  /// No description provided for @contributeRelationsLabelAntonyms.
  ///
  /// In id, this message translates to:
  /// **'antonim'**
  String get contributeRelationsLabelAntonyms;

  /// No description provided for @contributeRelationsRelatedMax.
  ///
  /// In id, this message translates to:
  /// **'Sinonim + antonim maksimal 5 total'**
  String get contributeRelationsRelatedMax;

  /// No description provided for @contributeRelationsSynAntonymConflict.
  ///
  /// In id, this message translates to:
  /// **'\"{item}\" tidak boleh sinonim dan antonim sekaligus'**
  String contributeRelationsSynAntonymConflict(String item);

  /// No description provided for @contributeRelationsSheetTitle.
  ///
  /// In id, this message translates to:
  /// **'Kelengkapan opsional'**
  String get contributeRelationsSheetTitle;

  /// No description provided for @contributeRelationsSheetIntro.
  ///
  /// In id, this message translates to:
  /// **'Beberapa item: pisahkan dengan koma. Contoh: ketex, kettek, kete\''**
  String get contributeRelationsSheetIntro;

  /// No description provided for @contributeRelationsVariantsLabel.
  ///
  /// In id, this message translates to:
  /// **'Variasi penulisan'**
  String get contributeRelationsVariantsLabel;

  /// No description provided for @contributeRelationsVariantsHint.
  ///
  /// In id, this message translates to:
  /// **'ketex, kettek, kete\' - dipisah koma'**
  String get contributeRelationsVariantsHint;

  /// No description provided for @contributeRelationsSynonymsLabel.
  ///
  /// In id, this message translates to:
  /// **'Sinonim'**
  String get contributeRelationsSynonymsLabel;

  /// No description provided for @contributeRelationsAntonymsLabel.
  ///
  /// In id, this message translates to:
  /// **'Antonim'**
  String get contributeRelationsAntonymsLabel;

  /// No description provided for @contributeRelationsListHint.
  ///
  /// In id, this message translates to:
  /// **'kata1, kata2 - dipisah koma'**
  String get contributeRelationsListHint;

  /// No description provided for @contributeRelationsNotesLabel.
  ///
  /// In id, this message translates to:
  /// **'Catatan'**
  String get contributeRelationsNotesLabel;

  /// No description provided for @contributeRelationsNotesHint.
  ///
  /// In id, this message translates to:
  /// **'Contoh pemakaian, etimologi, dll.'**
  String get contributeRelationsNotesHint;

  /// No description provided for @contributeRelationsSave.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get contributeRelationsSave;

  /// No description provided for @contributeImagesGuestHint.
  ///
  /// In id, this message translates to:
  /// **'Masuk untuk lampirkan gambar (opsional).'**
  String get contributeImagesGuestHint;

  /// No description provided for @contributeImagesStockHint.
  ///
  /// In id, this message translates to:
  /// **'Pilih foto stock lewat Media Explorer (opsional).'**
  String get contributeImagesStockHint;

  /// No description provided for @contributeImagesAltText.
  ///
  /// In id, this message translates to:
  /// **'Foto: {name} / {provider}'**
  String contributeImagesAltText(String name, String provider);

  /// No description provided for @contributeDialectSheetTitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih dialek'**
  String get contributeDialectSheetTitle;

  /// No description provided for @contributeDialectSheetAuto.
  ///
  /// In id, this message translates to:
  /// **'Default otomatis · bisa diganti'**
  String get contributeDialectSheetAuto;

  /// No description provided for @contributeDialectSheetEmpty.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada dialek'**
  String get contributeDialectSheetEmpty;

  /// No description provided for @contributeDuplicateSheetTitle.
  ///
  /// In id, this message translates to:
  /// **'Kata ini sudah ditemukan'**
  String get contributeDuplicateSheetTitle;

  /// No description provided for @contributeDuplicateSheetBody.
  ///
  /// In id, this message translates to:
  /// **'Pilih dukunganmu agar tercatat di riwayat perubahan {lemma}.'**
  String contributeDuplicateSheetBody(String lemma);

  /// No description provided for @contributeDuplicateSheetGuestBody.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk mendukung atau menolak makna yang sudah ada.'**
  String get contributeDuplicateSheetGuestBody;

  /// No description provided for @contributeDuplicateSheetLoginCta.
  ///
  /// In id, this message translates to:
  /// **'Masuk untuk mendukung'**
  String get contributeDuplicateSheetLoginCta;

  /// No description provided for @contributeDuplicateSheetSupport.
  ///
  /// In id, this message translates to:
  /// **'Dukung makna ini'**
  String get contributeDuplicateSheetSupport;

  /// No description provided for @contributeDuplicateSheetOppose.
  ///
  /// In id, this message translates to:
  /// **'Tidak mendukung'**
  String get contributeDuplicateSheetOppose;

  /// No description provided for @contributeKbbiSheetTitle.
  ///
  /// In id, this message translates to:
  /// **'Ambil definisi dari KBBI'**
  String get contributeKbbiSheetTitle;

  /// No description provided for @contributeKbbiSheetIntro.
  ///
  /// In id, this message translates to:
  /// **'Ketik kata Indonesia - hasil muncul otomatis. Pilih satu untuk mengisi form.'**
  String get contributeKbbiSheetIntro;

  /// No description provided for @contributeKbbiSheetSearchHint.
  ///
  /// In id, this message translates to:
  /// **'mis. makan, rumah'**
  String get contributeKbbiSheetSearchHint;

  /// No description provided for @contributeKbbiSheetCount.
  ///
  /// In id, this message translates to:
  /// **'{count} definisi - gulir untuk melihat semua'**
  String contributeKbbiSheetCount(int count);

  /// No description provided for @contributeKbbiSheetPrompt.
  ///
  /// In id, this message translates to:
  /// **'Ketik kata untuk mencari di KBBI'**
  String get contributeKbbiSheetPrompt;

  /// No description provided for @contributeKbbiSheetEmpty.
  ///
  /// In id, this message translates to:
  /// **'Tidak ditemukan di KBBI'**
  String get contributeKbbiSheetEmpty;

  /// No description provided for @contributeKbbiSheetSense.
  ///
  /// In id, this message translates to:
  /// **'makna {homonym}.{sense}'**
  String contributeKbbiSheetSense(int homonym, int sense);

  /// No description provided for @contributeKbbiSheetLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengambil definisi KBBI'**
  String get contributeKbbiSheetLoadFailed;

  /// No description provided for @contributeKbbiSheetSessionExpired.
  ///
  /// In id, this message translates to:
  /// **'Sesi berakhir - masuk lagi untuk memakai KBBI'**
  String get contributeKbbiSheetSessionExpired;

  /// No description provided for @contributeKnowledgeToggleTranslation.
  ///
  /// In id, this message translates to:
  /// **'Terjemahan'**
  String get contributeKnowledgeToggleTranslation;

  /// No description provided for @contributeKnowledgeToggleDefinition.
  ///
  /// In id, this message translates to:
  /// **'Penjelasan arti'**
  String get contributeKnowledgeToggleDefinition;

  /// No description provided for @contributeKnowledgeHintBothMissing.
  ///
  /// In id, this message translates to:
  /// **'Centang Penjelasan arti dan/atau Terjemahan. Form makna muncul setelah itu.'**
  String get contributeKnowledgeHintBothMissing;

  /// No description provided for @contributeKnowledgeHintBoth.
  ///
  /// In id, this message translates to:
  /// **'Isi terjemahan dan penjelasan arti.'**
  String get contributeKnowledgeHintBoth;

  /// No description provided for @contributeKnowledgeHintDefinition.
  ///
  /// In id, this message translates to:
  /// **'Isi uraian makna. Terjemahan bisa dilengkapi nanti.'**
  String get contributeKnowledgeHintDefinition;

  /// No description provided for @contributeKnowledgeHintTranslation.
  ///
  /// In id, this message translates to:
  /// **'Isi terjemahan saja. Penjelasan arti bisa dilengkapi nanti.'**
  String get contributeKnowledgeHintTranslation;

  /// No description provided for @contributeWordClassSheetTitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih kelas kata'**
  String get contributeWordClassSheetTitle;

  /// No description provided for @contributeWordClassSheetCount.
  ///
  /// In id, this message translates to:
  /// **'{count} pilihan - ketuk untuk memilih'**
  String contributeWordClassSheetCount(int count);

  /// No description provided for @contributeWordClassSheetEmpty.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada kelas kata'**
  String get contributeWordClassSheetEmpty;

  /// No description provided for @contributeWordClassFallbackWork.
  ///
  /// In id, this message translates to:
  /// **'kata kerja'**
  String get contributeWordClassFallbackWork;

  /// No description provided for @contributeWordClassFallbackAdj.
  ///
  /// In id, this message translates to:
  /// **'kata sifat'**
  String get contributeWordClassFallbackAdj;

  /// No description provided for @contributeWordClassFallbackNoun.
  ///
  /// In id, this message translates to:
  /// **'kata benda'**
  String get contributeWordClassFallbackNoun;

  /// No description provided for @meaningSourceFromKbbi.
  ///
  /// In id, this message translates to:
  /// **'Dari KBBI'**
  String get meaningSourceFromKbbi;

  /// No description provided for @meaningSourceFromKbbiEdited.
  ///
  /// In id, this message translates to:
  /// **'Dari KBBI (diubah)'**
  String get meaningSourceFromKbbiEdited;

  /// No description provided for @meaningSourceManual.
  ///
  /// In id, this message translates to:
  /// **'Ketik manual'**
  String get meaningSourceManual;

  /// No description provided for @contributeSubmitFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengirim usulan kata'**
  String get contributeSubmitFailed;

  /// No description provided for @contributeSubmitNoWordId.
  ///
  /// In id, this message translates to:
  /// **'Server tidak mengembalikan word_id, coba lagi nanti'**
  String get contributeSubmitNoWordId;

  /// No description provided for @contributeConfirmFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mencatat dukungan'**
  String get contributeConfirmFailed;

  /// No description provided for @contributeConfirmThanks.
  ///
  /// In id, this message translates to:
  /// **'Terima kasih. Kamu tercatat di riwayat perubahan.'**
  String get contributeConfirmThanks;

  /// No description provided for @contributeServerOutdated.
  ///
  /// In id, this message translates to:
  /// **'Server lama merespons. Coba lagi dalam beberapa saat.'**
  String get contributeServerOutdated;

  /// No description provided for @contributeConnectionFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal terhubung ke server. Coba lagi dalam beberapa saat.'**
  String get contributeConnectionFailed;

  /// No description provided for @contributeRateLimited.
  ///
  /// In id, this message translates to:
  /// **'Terlalu banyak usulan dikirim. Coba lagi dalam beberapa saat.'**
  String get contributeRateLimited;

  /// No description provided for @contributeValidationFailed.
  ///
  /// In id, this message translates to:
  /// **'Periksa kembali isianmu (beberapa kolom perlu diperbaiki).'**
  String get contributeValidationFailed;

  /// No description provided for @contributeServerTrouble.
  ///
  /// In id, this message translates to:
  /// **'Server sedang gangguan. Coba lagi dalam beberapa saat.'**
  String get contributeServerTrouble;

  /// No description provided for @contributeGenericFailed.
  ///
  /// In id, this message translates to:
  /// **'Terjadi kesalahan saat mengirim usulan, coba lagi'**
  String get contributeGenericFailed;

  /// No description provided for @contributeUploadTokenFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mendapat token upload'**
  String get contributeUploadTokenFailed;

  /// No description provided for @contributeStorageUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Penyimpanan gambar belum tersedia'**
  String get contributeStorageUnavailable;

  /// No description provided for @contributeImageUploadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengunggah gambar, coba lagi'**
  String get contributeImageUploadFailed;

  /// No description provided for @contributeImageKitEmpty.
  ///
  /// In id, this message translates to:
  /// **'Respons ImageKit kosong'**
  String get contributeImageKitEmpty;

  /// No description provided for @contributeImageKitIncomplete.
  ///
  /// In id, this message translates to:
  /// **'Respons ImageKit tidak lengkap'**
  String get contributeImageKitIncomplete;

  /// No description provided for @discussionLoginFirst.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu ya sebelum mulai diskusi'**
  String get discussionLoginFirst;

  /// No description provided for @discussionClipboardEmpty.
  ///
  /// In id, this message translates to:
  /// **'Clipboard kosong'**
  String get discussionClipboardEmpty;

  /// No description provided for @discussionRecordSheetTitle.
  ///
  /// In id, this message translates to:
  /// **'Rekam untuk diskusi'**
  String get discussionRecordSheetTitle;

  /// No description provided for @discussionRecordSheetSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Maksimal 60 detik. Rekaman dilampirkan setelah deskripsi dikirim.'**
  String get discussionRecordSheetSubtitle;

  /// No description provided for @discussionRecordSheetUse.
  ///
  /// In id, this message translates to:
  /// **'Pakai rekaman'**
  String get discussionRecordSheetUse;

  /// No description provided for @discussionWaitUpload.
  ///
  /// In id, this message translates to:
  /// **'Tunggu upload gambar selesai'**
  String get discussionWaitUpload;

  /// No description provided for @discussionBodyRequired.
  ///
  /// In id, this message translates to:
  /// **'Tulis dulu pertanyaan atau cerita kamu ya'**
  String get discussionBodyRequired;

  /// No description provided for @discussionLinkHttpsRequired.
  ///
  /// In id, this message translates to:
  /// **'Tautan tidak valid. Coba domain seperti kompas.com'**
  String get discussionLinkHttpsRequired;

  /// No description provided for @discussionAllImagesFailed.
  ///
  /// In id, this message translates to:
  /// **'Semua gambar gagal'**
  String get discussionAllImagesFailed;

  /// No description provided for @discussionAllImagesFailedBody.
  ///
  /// In id, this message translates to:
  /// **'Teks tetap bisa dikirim tanpa lampiran. Lanjutkan?'**
  String get discussionAllImagesFailedBody;

  /// No description provided for @discussionSendWithoutImages.
  ///
  /// In id, this message translates to:
  /// **'Kirim tanpa gambar'**
  String get discussionSendWithoutImages;

  /// No description provided for @discussionSentAudioFailed.
  ///
  /// In id, this message translates to:
  /// **'Diskusi terkirim; rekaman gagal dilampirkan'**
  String get discussionSentAudioFailed;

  /// No description provided for @discussionSentPending.
  ///
  /// In id, this message translates to:
  /// **'Permintaan terkirim, menunggu pengecekan'**
  String get discussionSentPending;

  /// Toast setelah create diskusi auto-publish (#338)
  ///
  /// In id, this message translates to:
  /// **'Diskusi tayang'**
  String get discussionSentPublished;

  /// No description provided for @discussionStorageUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Penyimpanan gambar belum tersedia'**
  String get discussionStorageUnavailable;

  /// No description provided for @discussionGenericError.
  ///
  /// In id, this message translates to:
  /// **'Terjadi kesalahan, coba lagi'**
  String get discussionGenericError;

  /// No description provided for @discussionCreateTitle.
  ///
  /// In id, this message translates to:
  /// **'Mulai diskusi'**
  String get discussionCreateTitle;

  /// No description provided for @discussionCreateLoginCta.
  ///
  /// In id, this message translates to:
  /// **'Masuk'**
  String get discussionCreateLoginCta;

  /// No description provided for @discussionCreateBodyLabel.
  ///
  /// In id, this message translates to:
  /// **'Deskripsi'**
  String get discussionCreateBodyLabel;

  /// No description provided for @discussionCreateBodyHint.
  ///
  /// In id, this message translates to:
  /// **'Tulis pertanyaan atau cerita kamu di sini. Semakin jelas konteksnya, semakin mudah warga membantu.'**
  String get discussionCreateBodyHint;

  /// No description provided for @discussionCreatePaste.
  ///
  /// In id, this message translates to:
  /// **'Tempel'**
  String get discussionCreatePaste;

  /// No description provided for @discussionCreateCharCount.
  ///
  /// In id, this message translates to:
  /// **'{count}/1.000'**
  String discussionCreateCharCount(int count);

  /// No description provided for @discussionCreateShareLink.
  ///
  /// In id, this message translates to:
  /// **'Sertakan link dari sosial media'**
  String get discussionCreateShareLink;

  /// No description provided for @discussionCreateLinkLabel.
  ///
  /// In id, this message translates to:
  /// **'Tautan'**
  String get discussionCreateLinkLabel;

  /// No description provided for @discussionCreateLinkHint.
  ///
  /// In id, this message translates to:
  /// **'Tempel link Instagram, TikTok, YouTube, dll. Harus diawali https://'**
  String get discussionCreateLinkHint;

  /// No description provided for @discussionCreateAudioLabel.
  ///
  /// In id, this message translates to:
  /// **'Rekam suara (opsional)'**
  String get discussionCreateAudioLabel;

  /// No description provided for @discussionCreateAudioReady.
  ///
  /// In id, this message translates to:
  /// **'Rekaman siap · {sec}s'**
  String discussionCreateAudioReady(int sec);

  /// No description provided for @discussionCreateRerecord.
  ///
  /// In id, this message translates to:
  /// **'Ulangi'**
  String get discussionCreateRerecord;

  /// No description provided for @discussionCreateRecordCta.
  ///
  /// In id, this message translates to:
  /// **'Rekam suara'**
  String get discussionCreateRecordCta;

  /// No description provided for @discussionCreatePhotoLabel.
  ///
  /// In id, this message translates to:
  /// **'Foto (opsional, maks 4)'**
  String get discussionCreatePhotoLabel;

  /// No description provided for @discussionCreatePhotoLoginHint.
  ///
  /// In id, this message translates to:
  /// **'Masuk untuk lampirkan foto.'**
  String get discussionCreatePhotoLoginHint;

  /// No description provided for @discussionImageUploadFailed.
  ///
  /// In id, this message translates to:
  /// **'Satu gambar gagal diunggah'**
  String get discussionImageUploadFailed;

  /// No description provided for @discussionSending.
  ///
  /// In id, this message translates to:
  /// **'Mengirim...'**
  String get discussionSending;

  /// No description provided for @discussionSendCta.
  ///
  /// In id, this message translates to:
  /// **'Kirim'**
  String get discussionSendCta;

  /// No description provided for @discussionRetryAfter.
  ///
  /// In id, this message translates to:
  /// **'{message} Coba lagi dalam {retry} detik.'**
  String discussionRetryAfter(String message, String retry);

  /// No description provided for @discussionServerOutdated.
  ///
  /// In id, this message translates to:
  /// **'Server lama merespons. Coba lagi dalam beberapa saat.'**
  String get discussionServerOutdated;

  /// No description provided for @discussionConnectionFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal terhubung ke server. Coba lagi dalam beberapa saat.'**
  String get discussionConnectionFailed;

  /// No description provided for @discussionUploadCredsIncomplete.
  ///
  /// In id, this message translates to:
  /// **'Kredensial upload tidak lengkap'**
  String get discussionUploadCredsIncomplete;

  /// No description provided for @discussionResponseIncomplete.
  ///
  /// In id, this message translates to:
  /// **'Response diskusi tidak lengkap'**
  String get discussionResponseIncomplete;

  /// No description provided for @discussionAudioSendFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengirim rekaman suara'**
  String get discussionAudioSendFailed;

  /// No description provided for @discussionFeedLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat diskusi'**
  String get discussionFeedLoadFailed;

  /// No description provided for @discussionHistoryLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat riwayat diskusi'**
  String get discussionHistoryLoadFailed;

  /// No description provided for @discussionDetailIncomplete.
  ///
  /// In id, this message translates to:
  /// **'Detail diskusi tidak lengkap'**
  String get discussionDetailIncomplete;

  /// No description provided for @discussionDetailLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat detail diskusi'**
  String get discussionDetailLoadFailed;

  /// No description provided for @discussionReplyIncomplete.
  ///
  /// In id, this message translates to:
  /// **'Balasan tidak lengkap'**
  String get discussionReplyIncomplete;

  /// No description provided for @discussionReplySendFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengirim balasan'**
  String get discussionReplySendFailed;

  /// No description provided for @discussionReplyAudioIncomplete.
  ///
  /// In id, this message translates to:
  /// **'Balasan suara tidak lengkap'**
  String get discussionReplyAudioIncomplete;

  /// No description provided for @discussionReplyDeleteFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menghapus balasan'**
  String get discussionReplyDeleteFailed;

  /// No description provided for @discussionQueueLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat antrean diskusi'**
  String get discussionQueueLoadFailed;

  /// No description provided for @discussionApproveResponseIncomplete.
  ///
  /// In id, this message translates to:
  /// **'Respons approve tidak lengkap'**
  String get discussionApproveResponseIncomplete;

  /// No description provided for @discussionApproveFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyetujui diskusi'**
  String get discussionApproveFailed;

  /// No description provided for @discussionRejectResponseIncomplete.
  ///
  /// In id, this message translates to:
  /// **'Respons reject tidak lengkap'**
  String get discussionRejectResponseIncomplete;

  /// No description provided for @discussionRejectFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menolak diskusi'**
  String get discussionRejectFailed;

  /// No description provided for @discussionLoginToReply.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk membalas'**
  String get discussionLoginToReply;

  /// No description provided for @discussionLoginToVote.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk memberi vote'**
  String get discussionLoginToVote;

  /// No description provided for @discussionReplySent.
  ///
  /// In id, this message translates to:
  /// **'Balasan terkirim'**
  String get discussionReplySent;

  /// No description provided for @discussionReplyDeleteTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus balasan?'**
  String get discussionReplyDeleteTitle;

  /// No description provided for @discussionReplyDeleteBody.
  ///
  /// In id, this message translates to:
  /// **'Balasan akan dihapus dari thread.'**
  String get discussionReplyDeleteBody;

  /// No description provided for @discussionReplyDeleted.
  ///
  /// In id, this message translates to:
  /// **'Balasan dihapus'**
  String get discussionReplyDeleted;

  /// No description provided for @discussionHelpDetailTitle.
  ///
  /// In id, this message translates to:
  /// **'Detail Bantuan'**
  String get discussionHelpDetailTitle;

  /// No description provided for @discussionRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get discussionRetry;

  /// No description provided for @discussionAlsoCurious.
  ///
  /// In id, this message translates to:
  /// **'Saya juga ingin tahu'**
  String get discussionAlsoCurious;

  /// No description provided for @discussionRepliesLabel.
  ///
  /// In id, this message translates to:
  /// **'Balasan'**
  String get discussionRepliesLabel;

  /// No description provided for @discussionRepliesCount.
  ///
  /// In id, this message translates to:
  /// **'Balasan · {count}'**
  String discussionRepliesCount(int count);

  /// No description provided for @discussionRepliesPendingLocked.
  ///
  /// In id, this message translates to:
  /// **'Balasan dibuka setelah permintaan ditayangkan.'**
  String get discussionRepliesPendingLocked;

  /// No description provided for @discussionRepliesUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Thread balasan tidak tersedia untuk status ini.'**
  String get discussionRepliesUnavailable;

  /// No description provided for @discussionRepliesEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada balasan. Jadilah yang pertama membantu.'**
  String get discussionRepliesEmpty;

  /// No description provided for @discussionRepliesRemovedModerator.
  ///
  /// In id, this message translates to:
  /// **'Balasan dihapus moderator'**
  String get discussionRepliesRemovedModerator;

  /// No description provided for @discussionRepliesRemovedAuthor.
  ///
  /// In id, this message translates to:
  /// **'Balasan dihapus penulis'**
  String get discussionRepliesRemovedAuthor;

  /// No description provided for @discussionPinned.
  ///
  /// In id, this message translates to:
  /// **'Disematkan'**
  String get discussionPinned;

  /// No description provided for @discussionHelpfulQuestion.
  ///
  /// In id, this message translates to:
  /// **'Jawaban membantu?'**
  String get discussionHelpfulQuestion;

  /// No description provided for @discussionReplyLoginCta.
  ///
  /// In id, this message translates to:
  /// **'Masuk untuk membalas'**
  String get discussionReplyLoginCta;

  /// No description provided for @discussionReplyHint.
  ///
  /// In id, this message translates to:
  /// **'Tulis balasan… Tap kata untuk taut lemma.'**
  String get discussionReplyHint;

  /// No description provided for @discussionPhotoTapHintMany.
  ///
  /// In id, this message translates to:
  /// **'Ketuk foto untuk melihat ukuran penuh · geser untuk foto lain'**
  String get discussionPhotoTapHintMany;

  /// No description provided for @discussionPhotoTapHintOne.
  ///
  /// In id, this message translates to:
  /// **'Ketuk foto untuk melihat ukuran penuh'**
  String get discussionPhotoTapHintOne;

  /// No description provided for @discussionFeedTitle.
  ///
  /// In id, this message translates to:
  /// **'Ruang Diskusi'**
  String get discussionFeedTitle;

  /// No description provided for @discussionFeedRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get discussionFeedRetry;

  /// No description provided for @discussionFeedEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada diskusi yang tayang'**
  String get discussionFeedEmpty;

  /// No description provided for @discussionFeedEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Kirim foto atau teks yang sulit diterjemahkan supaya warga bisa membantu.'**
  String get discussionFeedEmptyBody;

  /// No description provided for @discussionFeedNewThread.
  ///
  /// In id, this message translates to:
  /// **'Mulai thread baru…'**
  String get discussionFeedNewThread;

  /// No description provided for @discussionFeedPhotos.
  ///
  /// In id, this message translates to:
  /// **'{count} foto'**
  String discussionFeedPhotos(int count);

  /// No description provided for @discussionFeedAudio.
  ///
  /// In id, this message translates to:
  /// **'Rekaman suara'**
  String get discussionFeedAudio;

  /// No description provided for @discussionFeedSortNewest.
  ///
  /// In id, this message translates to:
  /// **'Terbaru'**
  String get discussionFeedSortNewest;

  /// No description provided for @discussionFeedSortPopular.
  ///
  /// In id, this message translates to:
  /// **'Populer'**
  String get discussionFeedSortPopular;

  /// No description provided for @discussionFeedSortByUpvote.
  ///
  /// In id, this message translates to:
  /// **'Menurut upvote'**
  String get discussionFeedSortByUpvote;

  /// No description provided for @discussionFeedSortByTime.
  ///
  /// In id, this message translates to:
  /// **'Menurut waktu'**
  String get discussionFeedSortByTime;

  /// Chip sort feed diskusi menurut waktu dibuat (#204)
  ///
  /// In id, this message translates to:
  /// **'Dibuat'**
  String get discussionFeedSortCreated;

  /// Chip sort menurut balasan terakhir
  ///
  /// In id, this message translates to:
  /// **'Dibalas'**
  String get discussionFeedSortActivity;

  /// Chip sort menurut jumlah upvote
  ///
  /// In id, this message translates to:
  /// **'Vote'**
  String get discussionFeedSortVotes;

  /// Chip sort menurut jumlah balasan
  ///
  /// In id, this message translates to:
  /// **'Balasan'**
  String get discussionFeedSortReplies;

  /// Semantics tombol arah sort ascending
  ///
  /// In id, this message translates to:
  /// **'Urutan naik'**
  String get discussionFeedSortAsc;

  /// Semantics tombol arah sort descending
  ///
  /// In id, this message translates to:
  /// **'Urutan turun'**
  String get discussionFeedSortDesc;

  /// No description provided for @discussionFeedSortAscShort.
  ///
  /// In id, this message translates to:
  /// **'Naik'**
  String get discussionFeedSortAscShort;

  /// No description provided for @discussionFeedSortDescShort.
  ///
  /// In id, this message translates to:
  /// **'Turun'**
  String get discussionFeedSortDescShort;

  /// No description provided for @discussionStatusAll.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get discussionStatusAll;

  /// No description provided for @discussionStatusPending.
  ///
  /// In id, this message translates to:
  /// **'Menunggu'**
  String get discussionStatusPending;

  /// No description provided for @discussionStatusPublished.
  ///
  /// In id, this message translates to:
  /// **'Tayang'**
  String get discussionStatusPublished;

  /// No description provided for @discussionStatusRejected.
  ///
  /// In id, this message translates to:
  /// **'Ditolak'**
  String get discussionStatusRejected;

  /// No description provided for @discussionStatusTakenDown.
  ///
  /// In id, this message translates to:
  /// **'Diturunkan'**
  String get discussionStatusTakenDown;

  /// No description provided for @discussionMyTitle.
  ///
  /// In id, this message translates to:
  /// **'Bantuan Saya'**
  String get discussionMyTitle;

  /// No description provided for @discussionMyLoginFirst.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk melihat riwayat diskusi kamu'**
  String get discussionMyLoginFirst;

  /// No description provided for @discussionMyHistoryLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat riwayat'**
  String get discussionMyHistoryLoadFailed;

  /// No description provided for @discussionMyEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada diskusi'**
  String get discussionMyEmpty;

  /// No description provided for @discussionMyEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Kirim teks atau foto yang sulit diterjemahkan.'**
  String get discussionMyEmptyBody;

  /// No description provided for @discussionMyStartCta.
  ///
  /// In id, this message translates to:
  /// **'Mulai diskusi'**
  String get discussionMyStartCta;

  /// No description provided for @discussionMyNoText.
  ///
  /// In id, this message translates to:
  /// **'Tanpa teks'**
  String get discussionMyNoText;

  /// No description provided for @discussionReplyRecordTitle.
  ///
  /// In id, this message translates to:
  /// **'Rekam balasan suara'**
  String get discussionReplyRecordTitle;

  /// No description provided for @discussionReplyRecordSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Maksimal 60 detik. Caption teks bisa ditambahkan di kolom balasan sebelum merekam.'**
  String get discussionReplyRecordSubtitle;

  /// No description provided for @discussionReplyRecordSubmit.
  ///
  /// In id, this message translates to:
  /// **'Kirim rekaman'**
  String get discussionReplyRecordSubmit;

  /// No description provided for @discussionImageCensored.
  ///
  /// In id, this message translates to:
  /// **'Gambar disensor. Ketuk untuk menampilkan.'**
  String get discussionImageCensored;

  /// No description provided for @discussionImageViolenceTap.
  ///
  /// In id, this message translates to:
  /// **'Kekerasan · ketuk untuk lihat'**
  String get discussionImageViolenceTap;

  /// No description provided for @discussionImageViolence.
  ///
  /// In id, this message translates to:
  /// **'Konten kekerasan'**
  String get discussionImageViolence;

  /// No description provided for @discussionNotReady.
  ///
  /// In id, this message translates to:
  /// **'Belum siap'**
  String get discussionNotReady;

  /// No description provided for @discussionQuestionPending.
  ///
  /// In id, this message translates to:
  /// **'Pertanyaan belum tayang'**
  String get discussionQuestionPending;

  /// No description provided for @discussionReplyMinLength.
  ///
  /// In id, this message translates to:
  /// **'Balasan minimal 1 karakter'**
  String get discussionReplyMinLength;

  /// No description provided for @eventPickDate.
  ///
  /// In id, this message translates to:
  /// **'Pilih tanggal'**
  String get eventPickDate;

  /// No description provided for @eventPickTime.
  ///
  /// In id, this message translates to:
  /// **'Pilih jam'**
  String get eventPickTime;

  /// No description provided for @eventFormIncomplete.
  ///
  /// In id, this message translates to:
  /// **'Lengkapi dulu ya'**
  String get eventFormIncomplete;

  /// No description provided for @eventFormNameRequired.
  ///
  /// In id, this message translates to:
  /// **'Nama acara wajib diisi.'**
  String get eventFormNameRequired;

  /// No description provided for @eventFormDescRequired.
  ///
  /// In id, this message translates to:
  /// **'Ceritakan singkat acaranya.'**
  String get eventFormDescRequired;

  /// No description provided for @eventFormCategoryRequired.
  ///
  /// In id, this message translates to:
  /// **'Pilih kategori acara dulu.'**
  String get eventFormCategoryRequired;

  /// No description provided for @eventFormStartRequired.
  ///
  /// In id, this message translates to:
  /// **'Tentukan tanggal mulai.'**
  String get eventFormStartRequired;

  /// No description provided for @eventFormEndRequired.
  ///
  /// In id, this message translates to:
  /// **'Tentukan waktu selesai.'**
  String get eventFormEndRequired;

  /// No description provided for @eventFormEndBeforeStart.
  ///
  /// In id, this message translates to:
  /// **'Waktu selesai tidak boleh sebelum waktu mulai.'**
  String get eventFormEndBeforeStart;

  /// No description provided for @eventFormLocationRequired.
  ///
  /// In id, this message translates to:
  /// **'Tuliskan lokasi acaranya.'**
  String get eventFormLocationRequired;

  /// No description provided for @eventFormLinkHttpsRequired.
  ///
  /// In id, this message translates to:
  /// **'Link sumber tidak valid. Coba domain seperti kompas.com'**
  String get eventFormLinkHttpsRequired;

  /// No description provided for @eventFormWaitUpload.
  ///
  /// In id, this message translates to:
  /// **'Tunggu upload poster selesai.'**
  String get eventFormWaitUpload;

  /// No description provided for @eventFormRemoveFailedPoster.
  ///
  /// In id, this message translates to:
  /// **'Hapus poster yang gagal diunggah dulu.'**
  String get eventFormRemoveFailedPoster;

  /// No description provided for @eventContributeTitle.
  ///
  /// In id, this message translates to:
  /// **'Usulkan acara'**
  String get eventContributeTitle;

  /// No description provided for @eventSubmitting.
  ///
  /// In id, this message translates to:
  /// **'Mengirim...'**
  String get eventSubmitting;

  /// No description provided for @eventSubmitCta.
  ///
  /// In id, this message translates to:
  /// **'Kirim usulan'**
  String get eventSubmitCta;

  /// No description provided for @eventFormIntro.
  ///
  /// In id, this message translates to:
  /// **'Isi nama, kategori, dan tanggal mulai. Yang lain boleh dikosongkan. Usulan ditinjau dulu sebelum tayang.'**
  String get eventFormIntro;

  /// No description provided for @eventFormNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama acara'**
  String get eventFormNameLabel;

  /// No description provided for @eventFormDescLabel.
  ///
  /// In id, this message translates to:
  /// **'Deskripsi'**
  String get eventFormDescLabel;

  /// No description provided for @eventFormDescHint.
  ///
  /// In id, this message translates to:
  /// **'Opsional - ceritakan singkat acaranya'**
  String get eventFormDescHint;

  /// No description provided for @eventFormScheduleLabel.
  ///
  /// In id, this message translates to:
  /// **'Jadwal'**
  String get eventFormScheduleLabel;

  /// No description provided for @eventFormStartDateLabel.
  ///
  /// In id, this message translates to:
  /// **'Tanggal mulai'**
  String get eventFormStartDateLabel;

  /// No description provided for @eventFormStartTimeLabel.
  ///
  /// In id, this message translates to:
  /// **'Jam mulai (opsional)'**
  String get eventFormStartTimeLabel;

  /// No description provided for @eventFormEndDateLabel.
  ///
  /// In id, this message translates to:
  /// **'Tanggal selesai (opsional)'**
  String get eventFormEndDateLabel;

  /// No description provided for @eventFormEndTimeLabel.
  ///
  /// In id, this message translates to:
  /// **'Jam selesai (opsional)'**
  String get eventFormEndTimeLabel;

  /// Rentang jadwal acara tanpa jam pasti di salah satu ujung
  ///
  /// In id, this message translates to:
  /// **'{start} - {end}'**
  String eventScheduleRange(String start, String end);

  /// Ringkasan jadwal di form usulan acara
  ///
  /// In id, this message translates to:
  /// **'Pratinjau: {schedule}'**
  String eventFormSchedulePreview(String schedule);

  /// Placeholder jam selesai bila tanggal selesai sudah diisi
  ///
  /// In id, this message translates to:
  /// **'Opsional - sampai tanggal selesai'**
  String get eventFormEndTimePlaceholderThroughEndDate;

  /// No description provided for @eventFormLocationLabel.
  ///
  /// In id, this message translates to:
  /// **'Lokasi'**
  String get eventFormLocationLabel;

  /// No description provided for @eventFormLocationHint.
  ///
  /// In id, this message translates to:
  /// **'Opsional - nama tempat atau alamat'**
  String get eventFormLocationHint;

  /// No description provided for @eventFormMapHint.
  ///
  /// In id, this message translates to:
  /// **'Ketuk peta untuk memilih koordinat. Opsional.'**
  String get eventFormMapHint;

  /// No description provided for @eventFormCoords.
  ///
  /// In id, this message translates to:
  /// **'{lat}, {lng}'**
  String eventFormCoords(String lat, String lng);

  /// No description provided for @eventFormClearCoords.
  ///
  /// In id, this message translates to:
  /// **'Hapus koordinat'**
  String get eventFormClearCoords;

  /// No description provided for @eventFormPosterLabel.
  ///
  /// In id, this message translates to:
  /// **'Poster acara'**
  String get eventFormPosterLabel;

  /// No description provided for @eventFormPosterHint.
  ///
  /// In id, this message translates to:
  /// **'Bisa lebih dari satu foto. Gambar pertama jadi sampul.'**
  String get eventFormPosterHint;

  /// No description provided for @eventFormOrganizerLabel.
  ///
  /// In id, this message translates to:
  /// **'Penyelenggara'**
  String get eventFormOrganizerLabel;

  /// No description provided for @eventFormSourceLabel.
  ///
  /// In id, this message translates to:
  /// **'Sumber resmi'**
  String get eventFormSourceLabel;

  /// No description provided for @eventFormSourceHint.
  ///
  /// In id, this message translates to:
  /// **'Kalau acaranya ada di Facebook, Instagram, atau website, tempel link-nya di sini.'**
  String get eventFormSourceHint;

  /// No description provided for @eventFormSourceLinkLabel.
  ///
  /// In id, this message translates to:
  /// **'Link sumber'**
  String get eventFormSourceLinkLabel;

  /// No description provided for @eventFormSourceLinkHint.
  ///
  /// In id, this message translates to:
  /// **'kompas.com atau https://... (opsional)'**
  String get eventFormSourceLinkHint;

  /// No description provided for @eventFormCreditLabel.
  ///
  /// In id, this message translates to:
  /// **'Kredit penerbit'**
  String get eventFormCreditLabel;

  /// No description provided for @eventFormCreditHint.
  ///
  /// In id, this message translates to:
  /// **'Opsional, mis. nama panitia'**
  String get eventFormCreditHint;

  /// No description provided for @eventProposalTitle.
  ///
  /// In id, this message translates to:
  /// **'Usulan acara'**
  String get eventProposalTitle;

  /// No description provided for @eventProposalSent.
  ///
  /// In id, this message translates to:
  /// **'Usulan kamu sudah terkirim'**
  String get eventProposalSent;

  /// No description provided for @eventProposalSentBody.
  ///
  /// In id, this message translates to:
  /// **'Tim kami akan meninjaunya dulu. Kalau lolos, acaranya tayang di daftar acara.'**
  String get eventProposalSentBody;

  /// No description provided for @eventProposalBack.
  ///
  /// In id, this message translates to:
  /// **'Kembali'**
  String get eventProposalBack;

  /// No description provided for @eventCategoryLabel.
  ///
  /// In id, this message translates to:
  /// **'Kategori'**
  String get eventCategoryLabel;

  /// No description provided for @eventCategoryPickerTitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih kategori acara'**
  String get eventCategoryPickerTitle;

  /// No description provided for @eventCategoryPickerHint.
  ///
  /// In id, this message translates to:
  /// **'Pilih kategori'**
  String get eventCategoryPickerHint;

  /// No description provided for @eventSourcePlatformLabel.
  ///
  /// In id, this message translates to:
  /// **'Platform sumber'**
  String get eventSourcePlatformLabel;

  /// No description provided for @eventSourcePlatformPicker.
  ///
  /// In id, this message translates to:
  /// **'Pilih platform (opsional)'**
  String get eventSourcePlatformPicker;

  /// No description provided for @eventSourcePlatformNone.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada'**
  String get eventSourcePlatformNone;

  /// No description provided for @eventSourcePlatformNoneDesc.
  ///
  /// In id, this message translates to:
  /// **'Acara tanpa tautan asal'**
  String get eventSourcePlatformNoneDesc;

  /// No description provided for @eventProposalsTitle.
  ///
  /// In id, this message translates to:
  /// **'Usulan acara'**
  String get eventProposalsTitle;

  /// No description provided for @eventProposalsLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat usulan. Periksa koneksi lalu coba lagi.'**
  String get eventProposalsLoadFailed;

  /// No description provided for @eventProposalCancelTitle.
  ///
  /// In id, this message translates to:
  /// **'Batalkan usulan?'**
  String get eventProposalCancelTitle;

  /// No description provided for @eventProposalCancelBody.
  ///
  /// In id, this message translates to:
  /// **'Usulan yang dibatalkan tidak dikirim ke peninjau.'**
  String get eventProposalCancelBody;

  /// No description provided for @eventProposalCancelCta.
  ///
  /// In id, this message translates to:
  /// **'Batalkan'**
  String get eventProposalCancelCta;

  /// No description provided for @eventProposalStatusApproved.
  ///
  /// In id, this message translates to:
  /// **'Disetujui'**
  String get eventProposalStatusApproved;

  /// No description provided for @eventProposalStatusRejected.
  ///
  /// In id, this message translates to:
  /// **'Ditolak'**
  String get eventProposalStatusRejected;

  /// No description provided for @eventProposalStatusRevision.
  ///
  /// In id, this message translates to:
  /// **'Perlu revisi'**
  String get eventProposalStatusRevision;

  /// No description provided for @eventProposalStatusPending.
  ///
  /// In id, this message translates to:
  /// **'Menunggu'**
  String get eventProposalStatusPending;

  /// No description provided for @eventProposalsLoginGate.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk melihat usulan kamu'**
  String get eventProposalsLoginGate;

  /// No description provided for @eventProposalsEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada usulan'**
  String get eventProposalsEmpty;

  /// No description provided for @eventProposalsEmptyHint.
  ///
  /// In id, this message translates to:
  /// **'Status usulan yang sudah direview akan muncul di sini.'**
  String get eventProposalsEmptyHint;

  /// No description provided for @eventProposalsLoadFailedShort.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat usulan'**
  String get eventProposalsLoadFailedShort;

  /// Judul bottomsheet daftar acara di tanggal terpilih
  ///
  /// In id, this message translates to:
  /// **'Acara {date}'**
  String eventDaySheetTitle(String date);

  /// Empty state bottomsheet saat tanggal tanpa acara
  ///
  /// In id, this message translates to:
  /// **'Belum ada acara di tanggal ini'**
  String get eventDaySheetEmpty;

  /// Semantics tambahan pada tanggal kalender yang punya indikator acara
  ///
  /// In id, this message translates to:
  /// **'Ada acara'**
  String get eventCalendarDayHasEventsSemantics;

  /// Tombol membuka kalender bulan di daftar acara (default tertutup)
  ///
  /// In id, this message translates to:
  /// **'Tampilkan kalender acara'**
  String get eventCalendarShow;

  /// Tombol menutup kalender bulan di daftar acara
  ///
  /// In id, this message translates to:
  /// **'Sembunyikan kalender'**
  String get eventCalendarHide;

  /// No description provided for @eventListTitle.
  ///
  /// In id, this message translates to:
  /// **'Acara'**
  String get eventListTitle;

  /// Subtitle overlay hero daftar acara
  ///
  /// In id, this message translates to:
  /// **'Festival, pameran, dan kegiatan di Sambas'**
  String get eventListSubtitle;

  /// Label aksesibilitas gambar hero daftar acara
  ///
  /// In id, this message translates to:
  /// **'Ilustrasi keluarga menonton festival budaya di tepi sungai'**
  String get eventHeroSemantics;

  /// No description provided for @eventListSearch.
  ///
  /// In id, this message translates to:
  /// **'Cari acara'**
  String get eventListSearch;

  /// No description provided for @eventListRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get eventListRetry;

  /// No description provided for @eventListFilterAll.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get eventListFilterAll;

  /// No description provided for @eventListEmptyFiltered.
  ///
  /// In id, this message translates to:
  /// **'Belum ada acara yang cocok'**
  String get eventListEmptyFiltered;

  /// No description provided for @eventListEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada acara'**
  String get eventListEmpty;

  /// No description provided for @eventListEmptySearchHint.
  ///
  /// In id, this message translates to:
  /// **'Coba kata lain ya.'**
  String get eventListEmptySearchHint;

  /// No description provided for @eventListEmptyHint.
  ///
  /// In id, this message translates to:
  /// **'Kalau ada acara di sekitarmu, bisa kamu usulkan sendiri.'**
  String get eventListEmptyHint;

  /// No description provided for @eventListProposeCta.
  ///
  /// In id, this message translates to:
  /// **'Usulkan acara'**
  String get eventListProposeCta;

  /// No description provided for @eventListLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat acara'**
  String get eventListLoadFailed;

  /// No description provided for @eventListLoadFailedBody.
  ///
  /// In id, this message translates to:
  /// **'Periksa koneksi internetmu lalu coba lagi ya.'**
  String get eventListLoadFailedBody;

  /// No description provided for @eventStatusUpcoming.
  ///
  /// In id, this message translates to:
  /// **'Akan datang'**
  String get eventStatusUpcoming;

  /// No description provided for @eventStatusOngoing.
  ///
  /// In id, this message translates to:
  /// **'Sedang berlangsung'**
  String get eventStatusOngoing;

  /// No description provided for @eventStatusEnded.
  ///
  /// In id, this message translates to:
  /// **'Sudah selesai'**
  String get eventStatusEnded;

  /// No description provided for @eventStatusCancelled.
  ///
  /// In id, this message translates to:
  /// **'Dibatalkan'**
  String get eventStatusCancelled;

  /// No description provided for @eventPlatformFacebook.
  ///
  /// In id, this message translates to:
  /// **'Facebook'**
  String get eventPlatformFacebook;

  /// No description provided for @eventPlatformInstagram.
  ///
  /// In id, this message translates to:
  /// **'Instagram'**
  String get eventPlatformInstagram;

  /// No description provided for @eventPlatformWebsite.
  ///
  /// In id, this message translates to:
  /// **'Website'**
  String get eventPlatformWebsite;

  /// No description provided for @eventPlatformTiktok.
  ///
  /// In id, this message translates to:
  /// **'TikTok'**
  String get eventPlatformTiktok;

  /// No description provided for @eventPlatformYoutube.
  ///
  /// In id, this message translates to:
  /// **'YouTube'**
  String get eventPlatformYoutube;

  /// No description provided for @eventPlatformWhatsapp.
  ///
  /// In id, this message translates to:
  /// **'WhatsApp'**
  String get eventPlatformWhatsapp;

  /// No description provided for @eventPlatformOther.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get eventPlatformOther;

  /// No description provided for @eventDetailTitle.
  ///
  /// In id, this message translates to:
  /// **'Acara'**
  String get eventDetailTitle;

  /// No description provided for @eventDetailRelatedPlaces.
  ///
  /// In id, this message translates to:
  /// **'Wisata terkait'**
  String get eventDetailRelatedPlaces;

  /// No description provided for @eventDetailOfficialSource.
  ///
  /// In id, this message translates to:
  /// **'Sumber resmi'**
  String get eventDetailOfficialSource;

  /// No description provided for @eventDetailPosterCounter.
  ///
  /// In id, this message translates to:
  /// **'{current}/{total}'**
  String eventDetailPosterCounter(int current, int total);

  /// No description provided for @eventDetailVillage.
  ///
  /// In id, this message translates to:
  /// **'Desa {name}'**
  String eventDetailVillage(String name);

  /// No description provided for @eventDetailOrganizer.
  ///
  /// In id, this message translates to:
  /// **'Diselenggarakan oleh {name}'**
  String eventDetailOrganizer(String name);

  /// No description provided for @eventDetailNotFound.
  ///
  /// In id, this message translates to:
  /// **'Acara ini tidak ditemukan'**
  String get eventDetailNotFound;

  /// No description provided for @eventDetailSeeList.
  ///
  /// In id, this message translates to:
  /// **'Lihat daftar acara'**
  String get eventDetailSeeList;

  /// No description provided for @eventDetailLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat acara'**
  String get eventDetailLoadFailed;

  /// No description provided for @eventChipUpcoming.
  ///
  /// In id, this message translates to:
  /// **'Akan datang'**
  String get eventChipUpcoming;

  /// No description provided for @eventChipOngoing.
  ///
  /// In id, this message translates to:
  /// **'Berlangsung'**
  String get eventChipOngoing;

  /// No description provided for @eventChipEnded.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get eventChipEnded;

  /// No description provided for @eventChipCancelled.
  ///
  /// In id, this message translates to:
  /// **'Dibatalkan'**
  String get eventChipCancelled;

  /// No description provided for @eventDateRange.
  ///
  /// In id, this message translates to:
  /// **'{start} - {end}'**
  String eventDateRange(String start, String end);

  /// No description provided for @eventPosterUploadFailed.
  ///
  /// In id, this message translates to:
  /// **'Unggah poster gagal'**
  String get eventPosterUploadFailed;

  /// No description provided for @eventSaveFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyimpan. Coba lagi.'**
  String get eventSaveFailed;

  /// No description provided for @eventFormOrganizerHint.
  ///
  /// In id, this message translates to:
  /// **'Opsional'**
  String get eventFormOrganizerHint;

  /// No description provided for @analyticsTitle.
  ///
  /// In id, this message translates to:
  /// **'Analitik'**
  String get analyticsTitle;

  /// No description provided for @analyticsForbiddenTitle.
  ///
  /// In id, this message translates to:
  /// **'Akses terbatas'**
  String get analyticsForbiddenTitle;

  /// No description provided for @analyticsForbiddenBody.
  ///
  /// In id, this message translates to:
  /// **'Hanya admin dan root yang boleh membuka analitik.'**
  String get analyticsForbiddenBody;

  /// No description provided for @analyticsStatsLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Statistik gagal dimuat'**
  String get analyticsStatsLoadFailed;

  /// No description provided for @analyticsStatsLoadFailedHint.
  ///
  /// In id, this message translates to:
  /// **'Gagal terhubung ke server. Coba lagi dalam beberapa saat.'**
  String get analyticsStatsLoadFailedHint;

  /// No description provided for @analyticsSeriesContributions.
  ///
  /// In id, this message translates to:
  /// **'Kontribusi'**
  String get analyticsSeriesContributions;

  /// No description provided for @analyticsSeriesVotes.
  ///
  /// In id, this message translates to:
  /// **'Vote'**
  String get analyticsSeriesVotes;

  /// No description provided for @analyticsSeriesComments.
  ///
  /// In id, this message translates to:
  /// **'Komentar'**
  String get analyticsSeriesComments;

  /// No description provided for @analyticsSeriesUsers.
  ///
  /// In id, this message translates to:
  /// **'User baru'**
  String get analyticsSeriesUsers;

  /// No description provided for @analyticsSeriesUsersShort.
  ///
  /// In id, this message translates to:
  /// **'User'**
  String get analyticsSeriesUsersShort;

  /// No description provided for @analyticsSeriesSearches.
  ///
  /// In id, this message translates to:
  /// **'Cari'**
  String get analyticsSeriesSearches;

  /// No description provided for @analyticsKpiWords.
  ///
  /// In id, this message translates to:
  /// **'Kata'**
  String get analyticsKpiWords;

  /// No description provided for @analyticsKpiWordsFallback.
  ///
  /// In id, this message translates to:
  /// **'Total entri kamus'**
  String get analyticsKpiWordsFallback;

  /// Subtul KPI kata terverifikasi; {count} = angka sudah diformat
  ///
  /// In id, this message translates to:
  /// **'Verif {count}'**
  String analyticsKpiVerified(String count);

  /// Subtul KPI kata tayang; {count} = angka sudah diformat
  ///
  /// In id, this message translates to:
  /// **'Tayang {count}'**
  String analyticsKpiPublished(String count);

  /// Subtul KPI kontribusi; {count} = jumlah antrean menunggu review
  ///
  /// In id, this message translates to:
  /// **'{count} menunggu review'**
  String analyticsKpiPendingReview(String count);

  /// No description provided for @analyticsKpiUsers.
  ///
  /// In id, this message translates to:
  /// **'Pengguna'**
  String get analyticsKpiUsers;

  /// Subtul KPI pengguna online 15 menit terakhir; {count} = angka sudah diformat
  ///
  /// In id, this message translates to:
  /// **'Online 15 mnt {count}'**
  String analyticsKpiOnline(String count);

  /// No description provided for @analyticsKpiAuditTitle.
  ///
  /// In id, this message translates to:
  /// **'Mutasi 7 hari'**
  String get analyticsKpiAuditTitle;

  /// No description provided for @analyticsKpiAuditSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Entri audit log'**
  String get analyticsKpiAuditSubtitle;

  /// No description provided for @analyticsVoteUp.
  ///
  /// In id, this message translates to:
  /// **'Vote naik'**
  String get analyticsVoteUp;

  /// No description provided for @analyticsVoteDown.
  ///
  /// In id, this message translates to:
  /// **'Vote turun'**
  String get analyticsVoteDown;

  /// Baris feed analitik untuk diskusi tanpa teks
  ///
  /// In id, this message translates to:
  /// **'(diskusi tanpa teks)'**
  String get analyticsDiscussionEmptyBody;

  /// Copy search-miss di feed analitik; {term} = kata yang dicari warga
  ///
  /// In id, this message translates to:
  /// **'mencari {term} tapi tidak terdapat. Bantu isi.'**
  String analyticsSearchMissTerm(String term);

  /// No description provided for @analyticsAttentionTitle.
  ///
  /// In id, this message translates to:
  /// **'Perlu tindakan'**
  String get analyticsAttentionTitle;

  /// State kosong saat tidak ada antrean menunggu review
  ///
  /// In id, this message translates to:
  /// **'Tidak ada antrean.'**
  String get analyticsNoQueue;

  /// Judul ringkasan metrik hari ini
  ///
  /// In id, this message translates to:
  /// **'Hari ini'**
  String get analyticsTodayHeading;

  /// No description provided for @analyticsAttentionReview.
  ///
  /// In id, this message translates to:
  /// **'Review kata'**
  String get analyticsAttentionReview;

  /// No description provided for @analyticsAttentionReports.
  ///
  /// In id, this message translates to:
  /// **'Laporan'**
  String get analyticsAttentionReports;

  /// No description provided for @analyticsAttentionVerifier.
  ///
  /// In id, this message translates to:
  /// **'Verifikator'**
  String get analyticsAttentionVerifier;

  /// Judul blok GA4 pemakaian app di halaman Analitik
  ///
  /// In id, this message translates to:
  /// **'Pemakaian aplikasi'**
  String get analyticsEngagementTitle;

  /// No description provided for @analyticsEngagementNotConfigured.
  ///
  /// In id, this message translates to:
  /// **'GA4 mobile belum terhubung di server.'**
  String get analyticsEngagementNotConfigured;

  /// No description provided for @analyticsEngagementEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada data pemakaian di rentang ini.'**
  String get analyticsEngagementEmpty;

  /// No description provided for @analyticsEngagementLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Statistik pemakaian app gagal dimuat.'**
  String get analyticsEngagementLoadFailed;

  /// No description provided for @analyticsEngagementSourceGa4.
  ///
  /// In id, this message translates to:
  /// **'Sumber: Google Analytics (zona property).'**
  String get analyticsEngagementSourceGa4;

  /// Judul daftar top user internal 28 hari
  ///
  /// In id, this message translates to:
  /// **'Paling sering buka app (login)'**
  String get analyticsEngagementTopUsersTitle;

  /// No description provided for @analyticsEngagementTopUsersSource.
  ///
  /// In id, this message translates to:
  /// **'Sumber: data sesi internal (WIB), bukan GA4.'**
  String get analyticsEngagementTopUsersSource;

  /// No description provided for @analyticsEngagementMau.
  ///
  /// In id, this message translates to:
  /// **'Pengguna aktif (28 hari)'**
  String get analyticsEngagementMau;

  /// No description provided for @analyticsEngagementAvgDau.
  ///
  /// In id, this message translates to:
  /// **'Rata-rata DAU/hari'**
  String get analyticsEngagementAvgDau;

  /// No description provided for @analyticsEngagementSessions.
  ///
  /// In id, this message translates to:
  /// **'Sesi'**
  String get analyticsEngagementSessions;

  /// No description provided for @analyticsEngagementAvgDuration.
  ///
  /// In id, this message translates to:
  /// **'Durasi rata-rata/sesi'**
  String get analyticsEngagementAvgDuration;

  /// No description provided for @analyticsEngagementStickiness.
  ///
  /// In id, this message translates to:
  /// **'Stickiness'**
  String get analyticsEngagementStickiness;

  /// Judul chart aktivitas; {days} = jendela hari yang ditampilkan
  ///
  /// In id, this message translates to:
  /// **'Aktivitas {days} hari'**
  String analyticsChartTitle(int days);

  /// No description provided for @analyticsChartEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada data.'**
  String get analyticsChartEmpty;

  /// No description provided for @analyticsFeedTitle.
  ///
  /// In id, this message translates to:
  /// **'Aktivitas terbaru'**
  String get analyticsFeedTitle;

  /// No description provided for @analyticsFeedError.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat aktivitas.'**
  String get analyticsFeedError;

  /// No description provided for @analyticsFeedEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada aktivitas.'**
  String get analyticsFeedEmpty;

  /// No description provided for @analyticsStatusHeading.
  ///
  /// In id, this message translates to:
  /// **'Status'**
  String get analyticsStatusHeading;

  /// No description provided for @analyticsTabProblems.
  ///
  /// In id, this message translates to:
  /// **'Masalah'**
  String get analyticsTabProblems;

  /// No description provided for @analyticsWordPendingReview.
  ///
  /// In id, this message translates to:
  /// **'Menunggu review'**
  String get analyticsWordPendingReview;

  /// No description provided for @analyticsWordDraft.
  ///
  /// In id, this message translates to:
  /// **'Draft (tidak tayang)'**
  String get analyticsWordDraft;

  /// No description provided for @analyticsWordPublished.
  ///
  /// In id, this message translates to:
  /// **'Tayang'**
  String get analyticsWordPublished;

  /// No description provided for @analyticsWordRejected.
  ///
  /// In id, this message translates to:
  /// **'Ditolak'**
  String get analyticsWordRejected;

  /// No description provided for @analyticsProblemClosed.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get analyticsProblemClosed;

  /// No description provided for @analyticsProblemBug.
  ///
  /// In id, this message translates to:
  /// **'Laporan bug'**
  String get analyticsProblemBug;

  /// No description provided for @analyticsProblemWord.
  ///
  /// In id, this message translates to:
  /// **'Laporan kata'**
  String get analyticsProblemWord;

  /// No description provided for @analyticsVerifierPending.
  ///
  /// In id, this message translates to:
  /// **'Menunggu'**
  String get analyticsVerifierPending;

  /// No description provided for @analyticsVerifierApproved.
  ///
  /// In id, this message translates to:
  /// **'Disetujui'**
  String get analyticsVerifierApproved;

  /// No description provided for @analyticsVerifierRejected.
  ///
  /// In id, this message translates to:
  /// **'Ditolak'**
  String get analyticsVerifierRejected;

  /// No description provided for @pantunTitle.
  ///
  /// In id, this message translates to:
  /// **'Pantun'**
  String get pantunTitle;

  /// No description provided for @pantunSend.
  ///
  /// In id, this message translates to:
  /// **'Kirim'**
  String get pantunSend;

  /// Label busy tombol Kirim di compose pantun
  ///
  /// In id, this message translates to:
  /// **'Mengirim...'**
  String get pantunSending;

  /// Opsi mode compose pantun: 4 baris teks
  ///
  /// In id, this message translates to:
  /// **'Tulis pantun'**
  String get pantunComposeModeText;

  /// Opsi mode compose pantun: bacaan suara saja
  ///
  /// In id, this message translates to:
  /// **'Rekam suara'**
  String get pantunComposeModeVoice;

  /// Subtitle opsi mode teks di compose pantun
  ///
  /// In id, this message translates to:
  /// **'Empat baris dengan pola rima.'**
  String get pantunComposeTextHint;

  /// Petunjuk singkat di mode suara compose pantun
  ///
  /// In id, this message translates to:
  /// **'Bacaan 7,5 sampai 60 detik, tanpa menulis baris.'**
  String get pantunComposeVoiceHint;

  /// Tombol lampirkan rekaman suara di compose pantun
  ///
  /// In id, this message translates to:
  /// **'Rekam'**
  String get pantunRecordAudio;

  /// Judul sheet rekam audio pantun
  ///
  /// In id, this message translates to:
  /// **'Rekam bacaan pantun'**
  String get pantunRecordAudioTitle;

  /// Petunjuk durasi rekaman pantun di mode suara
  ///
  /// In id, this message translates to:
  /// **'Minimal 7,5 detik, maksimal 60 detik.'**
  String get pantunRecordAudioSubtitle;

  /// Status rekaman terlampir di compose
  ///
  /// In id, this message translates to:
  /// **'Bacaan {seconds} detik siap dikirim'**
  String pantunRecordAudioAttached(int seconds);

  /// Hapus lampiran audio sebelum kirim
  ///
  /// In id, this message translates to:
  /// **'Batalkan'**
  String get pantunRecordAudioRemove;

  /// Semantics / label idle player audio thread
  ///
  /// In id, this message translates to:
  /// **'Putar rekaman'**
  String get threadAudioPlay;

  /// Semantics tombol pause player audio thread
  ///
  /// In id, this message translates to:
  /// **'Jeda rekaman'**
  String get threadAudioPause;

  /// Label error player audio thread
  ///
  /// In id, this message translates to:
  /// **'Gagal memutar, ketuk untuk coba lagi'**
  String get threadAudioRetry;

  /// Status text saat audio thread playing
  ///
  /// In id, this message translates to:
  /// **'Sedang diputar'**
  String get threadAudioPlaying;

  /// Status saat audio thread buffer / setUrl
  ///
  /// In id, this message translates to:
  /// **'Memuat rekaman'**
  String get threadAudioLoading;

  /// Status text saat audio thread idle
  ///
  /// In id, this message translates to:
  /// **'Ketuk untuk putar'**
  String get threadAudioIdle;

  /// No description provided for @pantunWrite.
  ///
  /// In id, this message translates to:
  /// **'Buat pantun'**
  String get pantunWrite;

  /// No description provided for @pantunReply.
  ///
  /// In id, this message translates to:
  /// **'Balas pantun'**
  String get pantunReply;

  /// No description provided for @pantunDelete.
  ///
  /// In id, this message translates to:
  /// **'Hapus pantun'**
  String get pantunDelete;

  /// No description provided for @pantunDeleteConfirm.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get pantunDeleteConfirm;

  /// No description provided for @pantunCancel.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get pantunCancel;

  /// No description provided for @pantunDeletedToast.
  ///
  /// In id, this message translates to:
  /// **'Pantun dihapus'**
  String get pantunDeletedToast;

  /// No description provided for @pantunReplyDeletedToast.
  ///
  /// In id, this message translates to:
  /// **'Balasan dihapus'**
  String get pantunReplyDeletedToast;

  /// No description provided for @pantunLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat pantun. Coba lagi ya.'**
  String get pantunLoadFailed;

  /// No description provided for @pantunLoadFailedShort.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat pantun'**
  String get pantunLoadFailedShort;

  /// No description provided for @pantunSearchFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mencari pantun'**
  String get pantunSearchFailed;

  /// No description provided for @pantunSendFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengirim pantun. Coba lagi sebentar ya.'**
  String get pantunSendFailed;

  /// No description provided for @pantunDeleteFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menghapus pantun. Coba lagi ya.'**
  String get pantunDeleteFailed;

  /// No description provided for @pantunRequestFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memproses permintaan. Coba lagi ya.'**
  String get pantunRequestFailed;

  /// No description provided for @pantunComposeIncomplete.
  ///
  /// In id, this message translates to:
  /// **'Lengkapi keempat baris dulu ya.'**
  String get pantunComposeIncomplete;

  /// Hint field baris 1 di form tulis/balas pantun
  ///
  /// In id, this message translates to:
  /// **'Baris 1 (pembayang)'**
  String get pantunComposeLine1Hint;

  /// Hint field baris 2 di form tulis/balas pantun
  ///
  /// In id, this message translates to:
  /// **'Baris 2 (pembayang)'**
  String get pantunComposeLine2Hint;

  /// Hint field baris 3 di form tulis/balas pantun
  ///
  /// In id, this message translates to:
  /// **'Baris 3 (isi)'**
  String get pantunComposeLine3Hint;

  /// Hint field baris 4 di form tulis/balas pantun
  ///
  /// In id, this message translates to:
  /// **'Baris 4 (isi)'**
  String get pantunComposeLine4Hint;

  /// Label cuplikan pantun/balasan yang sedang dibalas di form
  ///
  /// In id, this message translates to:
  /// **'Membalas'**
  String get pantunComposeReplying;

  /// Judul cuplikan balas; {author} = nama penulis target
  ///
  /// In id, this message translates to:
  /// **'Membalas {author}'**
  String pantunComposeReplyingAuthor(String author);

  /// Aksi hapus draf lokal di form tulis pantun
  ///
  /// In id, this message translates to:
  /// **'Buang draf'**
  String get pantunComposeDiscardDraft;

  /// Judul sheet konfirmasi buang draf
  ///
  /// In id, this message translates to:
  /// **'Buang draf pantun?'**
  String get pantunComposeDiscardDraftTitle;

  /// Isi sheet konfirmasi buang draf
  ///
  /// In id, this message translates to:
  /// **'Baris yang sudah kamu tulis di perangkat ini akan dihapus.'**
  String get pantunComposeDiscardDraftBody;

  /// Tombol konfirmasi buang draf
  ///
  /// In id, this message translates to:
  /// **'Buang'**
  String get pantunComposeDiscardDraftConfirm;

  /// Tooltip ikon reset di header form usulan
  ///
  /// In id, this message translates to:
  /// **'Kosongkan form'**
  String get contributeFormResetTooltip;

  /// Judul sheet konfirmasi reset form usulan
  ///
  /// In id, this message translates to:
  /// **'Kosongkan form usulan?'**
  String get contributeFormResetTitle;

  /// Isi sheet konfirmasi reset form usulan
  ///
  /// In id, this message translates to:
  /// **'Isi yang sudah kamu ketik hilang. Draft halaman lain tidak ikut terhapus.'**
  String get contributeFormResetBody;

  /// Tombol konfirmasi kosongkan form usulan
  ///
  /// In id, this message translates to:
  /// **'Kosongkan'**
  String get contributeFormResetConfirm;

  /// Badge rima cocok tanpa nama skema
  ///
  /// In id, this message translates to:
  /// **'Pola rima cocok'**
  String get pantunComposeRhymeOk;

  /// Badge rima cocok dengan skema ABAB/AAAA
  ///
  /// In id, this message translates to:
  /// **'Pola rima {scheme} cocok'**
  String pantunComposeRhymeOkScheme(String scheme);

  /// Satu pasangan baris yang belum berima
  ///
  /// In id, this message translates to:
  /// **'Baris {a} & {b} belum berima'**
  String pantunComposeRhymeMismatchPair(int a, int b);

  /// Kata akhir baris tidak terdeteksi; {line} 1-based
  ///
  /// In id, this message translates to:
  /// **'Kata akhir baris {line} tidak terdeteksi. Perbaiki ya.'**
  String pantunComposeRhymeLastWordUndetected(int line);

  /// Tooltip/semantics aksi Balas di kartu balasan pantun
  ///
  /// In id, this message translates to:
  /// **'Balas'**
  String get pantunReplyAction;

  /// Indikator singkat bahwa draf lokal sudah ditulis ke perangkat
  ///
  /// In id, this message translates to:
  /// **'Draf tersimpan'**
  String get pantunComposeDraftSaved;

  /// Toast saat quote replyId stale/dihapus di form balas
  ///
  /// In id, this message translates to:
  /// **'Balasan sudah tidak ada. Cuplikan diganti ke pantun induk.'**
  String get pantunComposeQuoteMissing;

  /// Error sheet jika tap Tulis pantun di feed tanpa login
  ///
  /// In id, this message translates to:
  /// **'Login dulu ya sebelum menulis pantun.'**
  String get pantunWriteLoginRequired;

  /// No description provided for @pantunVoteLoginRequired.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk memberi vote'**
  String get pantunVoteLoginRequired;

  /// No description provided for @permainanTitle.
  ///
  /// In id, this message translates to:
  /// **'Permainan'**
  String get permainanTitle;

  /// No description provided for @permainanComingSoon.
  ///
  /// In id, this message translates to:
  /// **'Segera'**
  String get permainanComingSoon;

  /// Subjudul hero hub Permainan
  ///
  /// In id, this message translates to:
  /// **'Asah kosakata Melayu Sambas lewat tebak kata dan teka-teki.'**
  String get permainanHeroSubtitle;

  /// Label semantics gambar hero hub Permainan
  ///
  /// In id, this message translates to:
  /// **'Ilustrasi dua anak bermain puzzle kata di kampung Sambas'**
  String get permainanHeroSemantics;

  /// No description provided for @pantunReplyLoginRequired.
  ///
  /// In id, this message translates to:
  /// **'Login dulu ya sebelum membalas pantun.'**
  String get pantunReplyLoginRequired;

  /// No description provided for @pantunDeleteConfirmTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus pantun?'**
  String get pantunDeleteConfirmTitle;

  /// No description provided for @pantunDeleteConfirmBody.
  ///
  /// In id, this message translates to:
  /// **'Pantun dan seluruh balasannya akan hilang dari feed.'**
  String get pantunDeleteConfirmBody;

  /// No description provided for @pantunDeleteReplyConfirm.
  ///
  /// In id, this message translates to:
  /// **'Hapus balasan?'**
  String get pantunDeleteReplyConfirm;

  /// No description provided for @pantunDeleteReplyConfirmBody.
  ///
  /// In id, this message translates to:
  /// **'Balasan akan dihapus dari thread pantun.'**
  String get pantunDeleteReplyConfirmBody;

  /// No description provided for @pantunReplies.
  ///
  /// In id, this message translates to:
  /// **'Balasan'**
  String get pantunReplies;

  /// Judul daftar balasan; {count} = jumlah balasan
  ///
  /// In id, this message translates to:
  /// **'Balasan · {count}'**
  String pantunRepliesCount(int count);

  /// No description provided for @pantunNoReplies.
  ///
  /// In id, this message translates to:
  /// **'Belum ada balasan. Balas dulu, yuk.'**
  String get pantunNoReplies;

  /// No description provided for @pantunDeleteFeedConfirmBody.
  ///
  /// In id, this message translates to:
  /// **'Pantun akan hilang dari feed. Tindakan ini tidak bisa dibatalkan.'**
  String get pantunDeleteFeedConfirmBody;

  /// No description provided for @pantunSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari pantun atau balasan...'**
  String get pantunSearchHint;

  /// No description provided for @pantunEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada pantun'**
  String get pantunEmptyTitle;

  /// No description provided for @pantunEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Jadi yang pertama menulis pantun Sambas di sini ya.'**
  String get pantunEmptyBody;

  /// No description provided for @pantunSearchEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada pantun yang cocok'**
  String get pantunSearchEmptyTitle;

  /// No description provided for @pantunSearchEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Coba kata lain, mis. nama tempat atau binatang.'**
  String get pantunSearchEmptyBody;

  /// Inisial badge thumbnail foto: S = sudah disensor reviewer
  ///
  /// In id, this message translates to:
  /// **'S'**
  String get reviewDiscussionBadgeCensored;

  /// Inisial badge thumbnail foto: K = ditandai kekerasan
  ///
  /// In id, this message translates to:
  /// **'K'**
  String get reviewDiscussionBadgeViolence;

  /// Bodied rejection; {reason} = alasan penolakan
  ///
  /// In id, this message translates to:
  /// **'Kamu menolak usulan ini. Alasan: {reason}'**
  String eventProposalRejectBody(String reason);

  /// No description provided for @eventProposalRejectTitle.
  ///
  /// In id, this message translates to:
  /// **'Tolak usulan'**
  String get eventProposalRejectTitle;

  /// No description provided for @eventProposalConfirmBody.
  ///
  /// In id, this message translates to:
  /// **'Yakin ingin membatalkan usulan ini?'**
  String get eventProposalConfirmBody;

  /// No description provided for @eventProposalConfirmTitle.
  ///
  /// In id, this message translates to:
  /// **'Batal usulan'**
  String get eventProposalConfirmTitle;

  /// No description provided for @eventProposalSubmitTitle.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk memberi usulan'**
  String get eventProposalSubmitTitle;

  /// No description provided for @eventListAll.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get eventListAll;

  /// No description provided for @eventProposalEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Belum ada usulan acara.'**
  String get eventProposalEmptyBody;

  /// No description provided for @eventProposalEmptyBodyAlt.
  ///
  /// In id, this message translates to:
  /// **'Belum ada usulan acara yang cocok'**
  String get eventProposalEmptyBodyAlt;

  /// No description provided for @eventSearchEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada acara yang cocok'**
  String get eventSearchEmptyTitle;

  /// No description provided for @eventSearchEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Coba kata lain, mis. nama tempat atau binatang.'**
  String get eventSearchEmptyBody;

  /// No description provided for @eventSearchMissTitle.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada acara'**
  String get eventSearchMissTitle;

  /// No description provided for @eventSearchMissBody.
  ///
  /// In id, this message translates to:
  /// **'Acara ini tidak ditemukan. Bantu usahakan'**
  String get eventSearchMissBody;

  /// No description provided for @eventSwipeApprove.
  ///
  /// In id, this message translates to:
  /// **'Disetujui geser kanan'**
  String get eventSwipeApprove;

  /// No description provided for @eventSwipeReject.
  ///
  /// In id, this message translates to:
  /// **'Ditolak geser kiri'**
  String get eventSwipeReject;

  /// No description provided for @eventSwipeSkip.
  ///
  /// In id, this message translates to:
  /// **'Lewati geser ke atas'**
  String get eventSwipeSkip;

  /// No description provided for @eventStart.
  ///
  /// In id, this message translates to:
  /// **'Mulai'**
  String get eventStart;

  /// Label waktu selesai di detail acara (bukan chip status)
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get eventEnd;

  /// Placeholder hero detail acara tanpa poster_urls
  ///
  /// In id, this message translates to:
  /// **'Belum ada poster'**
  String get eventDetailNoPoster;

  /// No description provided for @eventProposalEmptyHint.
  ///
  /// In id, this message translates to:
  /// **'Usulan acara yang kamu kirim akan tampil di sini.'**
  String get eventProposalEmptyHint;

  /// No description provided for @eventProposalLoadFailedHint.
  ///
  /// In id, this message translates to:
  /// **'Periksa koneksi internetmu lalu coba lagi ya.'**
  String get eventProposalLoadFailedHint;

  /// No description provided for @eventListEmptyNoQuery.
  ///
  /// In id, this message translates to:
  /// **'Belum ada acara'**
  String get eventListEmptyNoQuery;

  /// No description provided for @eventListEmptyQuery.
  ///
  /// In id, this message translates to:
  /// **'Belum ada acara yang cocok'**
  String get eventListEmptyQuery;

  /// No description provided for @eventListEmptyTryOther.
  ///
  /// In id, this message translates to:
  /// **'Coba kata lain ya.'**
  String get eventListEmptyTryOther;

  /// No description provided for @eventListEmptyProposePrompt.
  ///
  /// In id, this message translates to:
  /// **'Kalau ada acara di sekitarmu, bisa kamu usulkan sendiri.'**
  String get eventListEmptyProposePrompt;

  /// No description provided for @eventListProposeAction.
  ///
  /// In id, this message translates to:
  /// **'Usulkan acara'**
  String get eventListProposeAction;

  /// No description provided for @eventListLoadFailedSub.
  ///
  /// In id, this message translates to:
  /// **'Periksa koneksi internetmu lalu coba lagi ya.'**
  String get eventListLoadFailedSub;

  /// No description provided for @eventListSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari acara'**
  String get eventListSearchHint;

  /// No description provided for @eventProposalLoadFailedDefault.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat usulan. Periksa koneksi lalu coba lagi.'**
  String get eventProposalLoadFailedDefault;

  /// No description provided for @eventProposalCancelConfirmTitle.
  ///
  /// In id, this message translates to:
  /// **'Batalkan usulan?'**
  String get eventProposalCancelConfirmTitle;

  /// No description provided for @eventProposalCancelConfirmDesc.
  ///
  /// In id, this message translates to:
  /// **'Usulan yang dibatalkan tidak dikirim ke peninjau.'**
  String get eventProposalCancelConfirmDesc;

  /// No description provided for @eventProposalCancelAction.
  ///
  /// In id, this message translates to:
  /// **'Batalkan'**
  String get eventProposalCancelAction;

  /// No description provided for @eventProposalLoginPrompt.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk melihat usulan kamu'**
  String get eventProposalLoginPrompt;

  /// No description provided for @eventProposalEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada usulan'**
  String get eventProposalEmptyTitle;

  /// No description provided for @eventProposalEmptyReviewedHint.
  ///
  /// In id, this message translates to:
  /// **'Status usulan yang sudah direview akan muncul di sini.'**
  String get eventProposalEmptyReviewedHint;

  /// No description provided for @eventProposalLoadFailedTitle.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat usulan'**
  String get eventProposalLoadFailedTitle;

  /// No description provided for @commonGenericError.
  ///
  /// In id, this message translates to:
  /// **'Terjadi kesalahan, coba lagi'**
  String get commonGenericError;

  /// No description provided for @commonOk.
  ///
  /// In id, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonSettings.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get commonSettings;

  /// No description provided for @verifierApplicationTitle.
  ///
  /// In id, this message translates to:
  /// **'Jadi verifikator'**
  String get verifierApplicationTitle;

  /// No description provided for @verifierApplicationRoleTitle.
  ///
  /// In id, this message translates to:
  /// **'Peran verifikator'**
  String get verifierApplicationRoleTitle;

  /// No description provided for @verifierApplicationRoleIntro.
  ///
  /// In id, this message translates to:
  /// **'Baca ringkas apa itu verifikator dan apa saja yang dilakukan sebelum mengajukan diri.'**
  String get verifierApplicationRoleIntro;

  /// No description provided for @verifierApplicationWhatIsTitle.
  ///
  /// In id, this message translates to:
  /// **'Apa itu verifikator'**
  String get verifierApplicationWhatIsTitle;

  /// No description provided for @verifierApplicationWhatIsBody.
  ///
  /// In id, this message translates to:
  /// **'Verifikator adalah anggota komunitas yang memeriksa usulan kata warga sebelum entri dianggap terverifikasi di kamus. Peran ini menjaga arti, contoh, dan terjemahan tetap akurat.'**
  String get verifierApplicationWhatIsBody;

  /// No description provided for @verifierApplicationWhatDoTitle.
  ///
  /// In id, this message translates to:
  /// **'Apa yang dilakukan'**
  String get verifierApplicationWhatDoTitle;

  /// No description provided for @verifierApplicationWhatDoBody.
  ///
  /// In id, this message translates to:
  /// **'Meninjau antrean kontribusi: menyetujui usulan yang tepat, menolak dengan alasan jika kurang layak, atau mengoreksi isi agar entri siap tayang. Keputusan itu menentukan apakah kata tampil sebagai Terverifikasi.'**
  String get verifierApplicationWhatDoBody;

  /// No description provided for @verifierApplicationUnchangedTitle.
  ///
  /// In id, this message translates to:
  /// **'Yang tidak berubah'**
  String get verifierApplicationUnchangedTitle;

  /// No description provided for @verifierApplicationUnchangedBody.
  ///
  /// In id, this message translates to:
  /// **'Kamu tetap bisa mengusulkan kata seperti biasa. Data kontak dan bukti sosial pada pengajuan tidak tampil di profil publik.'**
  String get verifierApplicationUnchangedBody;

  /// No description provided for @verifierApplicationDataTitle.
  ///
  /// In id, this message translates to:
  /// **'Data yang diminta saat ajukan'**
  String get verifierApplicationDataTitle;

  /// No description provided for @verifierApplicationDataBody.
  ///
  /// In id, this message translates to:
  /// **'Nomor HP dan alamat dipakai admin untuk menghubungi dan memastikan pemohon orang nyata dari komunitas. Username media sosial plus tangkapan layar membuktikan akun itu milik pemohon, bukan tautan kosong.'**
  String get verifierApplicationDataBody;

  /// No description provided for @verifierApplicationAfterTitle.
  ///
  /// In id, this message translates to:
  /// **'Setelah disetujui'**
  String get verifierApplicationAfterTitle;

  /// No description provided for @verifierApplicationAfterBody.
  ///
  /// In id, this message translates to:
  /// **'Masuk ulang agar peran Verifikator aktif di aplikasi. Antrean tinjau kemudian muncul di Profil. Kamu akan mendapat notifikasi saat pengajuan diputuskan.'**
  String get verifierApplicationAfterBody;

  /// No description provided for @verifierApplicationApprovedTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengajuan disetujui'**
  String get verifierApplicationApprovedTitle;

  /// No description provided for @verifierApplicationApprovedBody.
  ///
  /// In id, this message translates to:
  /// **'Selamat, kamu resmi jadi verifikator. Login ulang biar perannya aktif di aplikasi.'**
  String get verifierApplicationApprovedBody;

  /// No description provided for @verifierApplicationReLoginCta.
  ///
  /// In id, this message translates to:
  /// **'Masuk ulang'**
  String get verifierApplicationReLoginCta;

  /// No description provided for @verifierApplicationOpeningLogin.
  ///
  /// In id, this message translates to:
  /// **'Membuka halaman masuk...'**
  String get verifierApplicationOpeningLogin;

  /// No description provided for @verifierApplicationPendingTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengajuan sedang ditinjau'**
  String get verifierApplicationPendingTitle;

  /// No description provided for @verifierApplicationPendingBody.
  ///
  /// In id, this message translates to:
  /// **'Tim admin masih meninjau pengajuanmu. Nanti kamu dapat notifikasi begitu ada keputusan.'**
  String get verifierApplicationPendingBody;

  /// No description provided for @verifierApplicationLearnTitle.
  ///
  /// In id, this message translates to:
  /// **'Pelajari peran verifikator'**
  String get verifierApplicationLearnTitle;

  /// No description provided for @verifierApplicationLearnSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Apa itu verifikator dan apa saja yang dilakukan'**
  String get verifierApplicationLearnSubtitle;

  /// No description provided for @verifierApplicationNeedsRevisionTitle.
  ///
  /// In id, this message translates to:
  /// **'Perlu perbaikan'**
  String get verifierApplicationNeedsRevisionTitle;

  /// No description provided for @verifierApplicationRejectedTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengajuan ditolak'**
  String get verifierApplicationRejectedTitle;

  /// No description provided for @verifierApplicationRejectedBody.
  ///
  /// In id, this message translates to:
  /// **'Data kurang lengkap. Perbaiki lalu kirim ulang.'**
  String get verifierApplicationRejectedBody;

  /// No description provided for @verifierApplicationCannotSendTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengajuan belum bisa dikirim'**
  String get verifierApplicationCannotSendTitle;

  /// No description provided for @verifierApplicationPhoneRequired.
  ///
  /// In id, this message translates to:
  /// **'Nomor HP wajib diisi.'**
  String get verifierApplicationPhoneRequired;

  /// No description provided for @verifierApplicationPhoneInvalid.
  ///
  /// In id, this message translates to:
  /// **'Nomor HP tidak valid. Contoh: 81234567890.'**
  String get verifierApplicationPhoneInvalid;

  /// No description provided for @verifierApplicationAddressMin.
  ///
  /// In id, this message translates to:
  /// **'Alamat minimal 10 karakter.'**
  String get verifierApplicationAddressMin;

  /// No description provided for @verifierApplicationSocialMin.
  ///
  /// In id, this message translates to:
  /// **'Tambahkan minimal satu akun media sosial.'**
  String get verifierApplicationSocialMin;

  /// No description provided for @verifierApplicationAccountFirst.
  ///
  /// In id, this message translates to:
  /// **'akun pertama'**
  String get verifierApplicationAccountFirst;

  /// Label baris akun sosial; {n} = nomor baris
  ///
  /// In id, this message translates to:
  /// **'akun ke-{n}'**
  String verifierApplicationAccountNth(int n);

  /// No description provided for @verifierApplicationPickPlatformFor.
  ///
  /// In id, this message translates to:
  /// **'Pilih platform untuk {label}.'**
  String verifierApplicationPickPlatformFor(String label);

  /// No description provided for @verifierApplicationUsernameMinFor.
  ///
  /// In id, this message translates to:
  /// **'Nama atau username {label} minimal 2 karakter.'**
  String verifierApplicationUsernameMinFor(String label);

  /// No description provided for @verifierApplicationWaitUploadFor.
  ///
  /// In id, this message translates to:
  /// **'Tunggu screenshot {label} selesai diunggah.'**
  String verifierApplicationWaitUploadFor(String label);

  /// No description provided for @verifierApplicationUploadFailedFor.
  ///
  /// In id, this message translates to:
  /// **'Screenshot {label} gagal diunggah. Coba lagi.'**
  String verifierApplicationUploadFailedFor(String label);

  /// No description provided for @verifierApplicationUploadRequiredFor.
  ///
  /// In id, this message translates to:
  /// **'Unggah screenshot profil {label}.'**
  String verifierApplicationUploadRequiredFor(String label);

  /// No description provided for @verifierApplicationFullNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama lengkap'**
  String get verifierApplicationFullNameLabel;

  /// No description provided for @verifierApplicationFullNameHint.
  ///
  /// In id, this message translates to:
  /// **'Nama sesuai identitas'**
  String get verifierApplicationFullNameHint;

  /// No description provided for @verifierApplicationFullNameMin.
  ///
  /// In id, this message translates to:
  /// **'Nama lengkap minimal 2 karakter.'**
  String get verifierApplicationFullNameMin;

  /// No description provided for @verifierApplicationPhoneLabel.
  ///
  /// In id, this message translates to:
  /// **'Nomor HP'**
  String get verifierApplicationPhoneLabel;

  /// No description provided for @verifierApplicationPhoneHint.
  ///
  /// In id, this message translates to:
  /// **'81234567890'**
  String get verifierApplicationPhoneHint;

  /// No description provided for @verifierApplicationAddressLabel.
  ///
  /// In id, this message translates to:
  /// **'Alamat'**
  String get verifierApplicationAddressLabel;

  /// No description provided for @verifierApplicationAddressHint.
  ///
  /// In id, this message translates to:
  /// **'Alamat lengkap tempat tinggal/domisili'**
  String get verifierApplicationAddressHint;

  /// No description provided for @verifierApplicationSocialSection.
  ///
  /// In id, this message translates to:
  /// **'Media sosial (minimal 1)'**
  String get verifierApplicationSocialSection;

  /// No description provided for @verifierApplicationAddSocial.
  ///
  /// In id, this message translates to:
  /// **'Tambah lainnya'**
  String get verifierApplicationAddSocial;

  /// No description provided for @verifierApplicationSubmit.
  ///
  /// In id, this message translates to:
  /// **'Kirim pengajuan'**
  String get verifierApplicationSubmit;

  /// No description provided for @verifierApplicationResubmit.
  ///
  /// In id, this message translates to:
  /// **'Kirim ulang'**
  String get verifierApplicationResubmit;

  /// No description provided for @verifierApplicationSubmitting.
  ///
  /// In id, this message translates to:
  /// **'Mengirim...'**
  String get verifierApplicationSubmitting;

  /// No description provided for @verifierApplicationDialectLabel.
  ///
  /// In id, this message translates to:
  /// **'Dialek yang dikuasai'**
  String get verifierApplicationDialectLabel;

  /// No description provided for @verifierApplicationDialectPick.
  ///
  /// In id, this message translates to:
  /// **'Pilih dialek'**
  String get verifierApplicationDialectPick;

  /// No description provided for @verifierApplicationDialectUmum.
  ///
  /// In id, this message translates to:
  /// **'Umum'**
  String get verifierApplicationDialectUmum;

  /// No description provided for @verifierApplicationDialectKota.
  ///
  /// In id, this message translates to:
  /// **'Sambas Kota'**
  String get verifierApplicationDialectKota;

  /// No description provided for @verifierApplicationDialectPesisir.
  ///
  /// In id, this message translates to:
  /// **'Sambas Pesisir'**
  String get verifierApplicationDialectPesisir;

  /// No description provided for @verifierApplicationDialectLainnya.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get verifierApplicationDialectLainnya;

  /// No description provided for @verifierApplicationDialectRequired.
  ///
  /// In id, this message translates to:
  /// **'Pilih dialek yang kamu kuasai.'**
  String get verifierApplicationDialectRequired;

  /// No description provided for @verifierApplicationDialectNoteLabel.
  ///
  /// In id, this message translates to:
  /// **'Catatan dialek'**
  String get verifierApplicationDialectNoteLabel;

  /// No description provided for @verifierApplicationDialectNoteHint.
  ///
  /// In id, this message translates to:
  /// **'Sebutkan dialek atau wilayahnya'**
  String get verifierApplicationDialectNoteHint;

  /// No description provided for @verifierApplicationDialectNoteMin.
  ///
  /// In id, this message translates to:
  /// **'Catatan dialek minimal 10 karakter.'**
  String get verifierApplicationDialectNoteMin;

  /// No description provided for @verifierApplicationReasonLabel.
  ///
  /// In id, this message translates to:
  /// **'Alasan'**
  String get verifierApplicationReasonLabel;

  /// No description provided for @verifierApplicationReasonHint.
  ///
  /// In id, this message translates to:
  /// **'Bahasa atau dialek mana yang kamu kuasai, dan kenapa kamu mau meninjau kata orang lain?'**
  String get verifierApplicationReasonHint;

  /// No description provided for @verifierApplicationReasonMin.
  ///
  /// In id, this message translates to:
  /// **'Alasan minimal 10 karakter.'**
  String get verifierApplicationReasonMin;

  /// No description provided for @verifierApplicationPhotoLabel.
  ///
  /// In id, this message translates to:
  /// **'Foto diri (opsional)'**
  String get verifierApplicationPhotoLabel;

  /// No description provided for @verifierApplicationPhotoHint.
  ///
  /// In id, this message translates to:
  /// **'Wajah jelas. Boleh dikosongkan.'**
  String get verifierApplicationPhotoHint;

  /// No description provided for @verifierApplicationPhotoUploading.
  ///
  /// In id, this message translates to:
  /// **'Tunggu foto diri selesai diunggah.'**
  String get verifierApplicationPhotoUploading;

  /// No description provided for @verifierApplicationPhotoFailed.
  ///
  /// In id, this message translates to:
  /// **'Foto diri gagal diunggah. Coba lagi.'**
  String get verifierApplicationPhotoFailed;

  /// No description provided for @verifierApplicationPhotoRemove.
  ///
  /// In id, this message translates to:
  /// **'Hapus foto'**
  String get verifierApplicationPhotoRemove;

  /// Hint syarat jumlah pengajuan terkirim di form verifikator
  ///
  /// In id, this message translates to:
  /// **'Pengajuan butuh minimal 5 pengajuan yang sudah dikirim (disetujui atau ditolak sama saja).'**
  String get verifierApplicationContributionHint;

  /// Pesan error VERIFIER_SUBMISSIONS_TOO_LOW saat submit
  ///
  /// In id, this message translates to:
  /// **'Kamu perlu minimal 5 pengajuan yang sudah dikirim sebelum mengajukan verifikator.'**
  String get verifierApplicationSubmissionsTooLow;

  /// No description provided for @verifierApplicationRequirementTitle.
  ///
  /// In id, this message translates to:
  /// **'Syarat mengajukan'**
  String get verifierApplicationRequirementTitle;

  /// No description provided for @verifierApplicationRequirementBody.
  ///
  /// In id, this message translates to:
  /// **'Minimal 5 pengajuan yang sudah dikirim (usul kata/kontribusi). Disetujui atau ditolak sama saja. Setelah itu isi formulir; admin yang memutuskan.'**
  String get verifierApplicationRequirementBody;

  /// No description provided for @verifierApplicationBenefitTitle.
  ///
  /// In id, this message translates to:
  /// **'Manfaat jadi verifikator'**
  String get verifierApplicationBenefitTitle;

  /// No description provided for @verifierApplicationBenefitBody.
  ///
  /// In id, this message translates to:
  /// **'Badge verifikator di profil, akses antrean tinjau usulan warga, dan keputusanmu membuat entri tampil sebagai Terverifikasi. Meninjau juga menambah poin Ketelitian di leveling.'**
  String get verifierApplicationBenefitBody;

  /// No description provided for @verifierApplicationPrivacyNote.
  ///
  /// In id, this message translates to:
  /// **'Nomor HP, alamat, dan foto diri hanya untuk admin, tidak tampil di profil publik.'**
  String get verifierApplicationPrivacyNote;

  /// No description provided for @verifierApplicationPickPlatform.
  ///
  /// In id, this message translates to:
  /// **'Pilih platform'**
  String get verifierApplicationPickPlatform;

  /// No description provided for @verifierApplicationPlatformLabel.
  ///
  /// In id, this message translates to:
  /// **'Platform'**
  String get verifierApplicationPlatformLabel;

  /// No description provided for @verifierApplicationPlatformNth.
  ///
  /// In id, this message translates to:
  /// **'Platform {n}'**
  String verifierApplicationPlatformNth(int n);

  /// No description provided for @verifierApplicationUsernameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama / username'**
  String get verifierApplicationUsernameLabel;

  /// No description provided for @verifierApplicationUsernameHintSite.
  ///
  /// In id, this message translates to:
  /// **'nama situs atau akun'**
  String get verifierApplicationUsernameHintSite;

  /// No description provided for @verifierApplicationUsernameHintUser.
  ///
  /// In id, this message translates to:
  /// **'nama atau username'**
  String get verifierApplicationUsernameHintUser;

  /// No description provided for @verifierApplicationScreenshotLabel.
  ///
  /// In id, this message translates to:
  /// **'Screenshot profil'**
  String get verifierApplicationScreenshotLabel;

  /// No description provided for @verifierApplicationRemoveAccount.
  ///
  /// In id, this message translates to:
  /// **'Hapus akun'**
  String get verifierApplicationRemoveAccount;

  /// No description provided for @verifierApplicationCameraGallery.
  ///
  /// In id, this message translates to:
  /// **'Kamera / galeri'**
  String get verifierApplicationCameraGallery;

  /// No description provided for @verifierApplicationImageTooLarge.
  ///
  /// In id, this message translates to:
  /// **'Gambar melebihi {mb} MB'**
  String verifierApplicationImageTooLarge(int mb);

  /// No description provided for @verifierApplicationImageProcessFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memproses gambar'**
  String get verifierApplicationImageProcessFailed;

  /// No description provided for @verifierApplicationLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat pengajuan'**
  String get verifierApplicationLoadFailed;

  /// No description provided for @verifierApplicationSendFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengirim pengajuan'**
  String get verifierApplicationSendFailed;

  /// No description provided for @verifierApplicationNotFound.
  ///
  /// In id, this message translates to:
  /// **'Pengajuan verifikator tidak ditemukan'**
  String get verifierApplicationNotFound;

  /// No description provided for @verifierApplicationSuccessResubmit.
  ///
  /// In id, this message translates to:
  /// **'Pengajuan dikirim ulang. Menunggu review.'**
  String get verifierApplicationSuccessResubmit;

  /// No description provided for @verifierApplicationSuccessSubmit.
  ///
  /// In id, this message translates to:
  /// **'Pengajuan terkirim. Menunggu review.'**
  String get verifierApplicationSuccessSubmit;

  /// No description provided for @achievementTitle.
  ///
  /// In id, this message translates to:
  /// **'Pencapaian'**
  String get achievementTitle;

  /// No description provided for @achievementSeeAll.
  ///
  /// In id, this message translates to:
  /// **'Lihat semua pencapaian'**
  String get achievementSeeAll;

  /// Overlay sel ujung saat lencana profil lebih dari satu baris
  ///
  /// In id, this message translates to:
  /// **'Lihat lainnya'**
  String get achievementSeeMore;

  /// Judul strip lencana di profil publik / profil sendiri
  ///
  /// In id, this message translates to:
  /// **'Lencana'**
  String get profileAchievementBadgesSection;

  /// Pengulangan lencana peringkat mingguan (juara ×3)
  ///
  /// In id, this message translates to:
  /// **'×{count}'**
  String achievementRepeatCount(int count);

  /// No description provided for @achievementBorderUpdated.
  ///
  /// In id, this message translates to:
  /// **'Bingkai profil diperbarui'**
  String get achievementBorderUpdated;

  /// Subtitle sheet ubah bingkai profil
  ///
  /// In id, this message translates to:
  /// **'Pilih bingkai yang sudah kamu miliki'**
  String get achievementBorderPickerSubtitle;

  /// Empty state grid bingkai di sheet picker
  ///
  /// In id, this message translates to:
  /// **'Kamu belum punya bingkai. Ikuti program berikutnya untuk mendapatkannya.'**
  String get achievementBorderEmpty;

  /// No description provided for @achievementBorderLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat bingkai'**
  String get achievementBorderLoadFailed;

  /// No description provided for @achievementLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat pencapaian'**
  String get achievementLoadFailed;

  /// No description provided for @achievementBorderSaveFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyimpan bingkai profil'**
  String get achievementBorderSaveFailed;

  /// No description provided for @achievementEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada pencapaian'**
  String get achievementEmpty;

  /// Subtitle tile achievement yang belum dimiliki
  ///
  /// In id, this message translates to:
  /// **'Belum dibuka'**
  String get achievementLocked;

  /// Progres locked agregat di tile achievement
  ///
  /// In id, this message translates to:
  /// **'{current}/{target}'**
  String achievementProgress(int current, int target);

  /// Info sheet detail achievement yang sudah dimiliki
  ///
  /// In id, this message translates to:
  /// **'Sudah kamu miliki'**
  String get achievementOwned;

  /// Isi sheet detail achievement yang sudah dimiliki
  ///
  /// In id, this message translates to:
  /// **'{description}\n\nSudah kamu miliki'**
  String achievementDetailOwned(String description);

  /// Isi sheet detail achievement yang belum dimiliki
  ///
  /// In id, this message translates to:
  /// **'{description}\n\nBelum dibuka'**
  String achievementDetailLocked(String description);

  /// Isi sheet detail locked dengan progres agregat
  ///
  /// In id, this message translates to:
  /// **'{description}\n\nProgres: {current}/{target}'**
  String achievementDetailLockedProgress(
    String description,
    int current,
    int target,
  );

  /// Judul section lencana owned di halaman pencapaian
  ///
  /// In id, this message translates to:
  /// **'Lencana terbuka'**
  String get achievementOpenBadges;

  /// Judul section katalog owned+locked
  ///
  /// In id, this message translates to:
  /// **'Semua pencapaian'**
  String get achievementCatalogSection;

  /// Judul section achievement yang sudah dimiliki
  ///
  /// In id, this message translates to:
  /// **'Dimiliki'**
  String get achievementOwnedSection;

  /// Judul section achievement yang belum dimiliki
  ///
  /// In id, this message translates to:
  /// **'Belum dibuka'**
  String get achievementLockedSection;

  /// Ringkasan progres katalog pencapaian di halaman /achievements
  ///
  /// In id, this message translates to:
  /// **'{unlocked} dari {total} dibuka'**
  String achievementUnlockSummary(int unlocked, int total);

  /// CTA detail pencapaian owned ke sheet share kartu
  ///
  /// In id, this message translates to:
  /// **'Bagikan kartu'**
  String get achievementShareCta;

  /// Judul bottom sheet preview kartu share pencapaian
  ///
  /// In id, this message translates to:
  /// **'Kartu pencapaian'**
  String get achievementShareSheetTitle;

  /// Tombol utama kirim PNG lewat native share sheet
  ///
  /// In id, this message translates to:
  /// **'Bagikan'**
  String get achievementShareAction;

  /// Caption teks share kartu pencapaian (di luar gambar)
  ///
  /// In id, this message translates to:
  /// **'Aku baru membuka pencapaian \"{title}\" di SambasKu.'**
  String achievementShareCaption(String title);

  /// Chip kategori kartu share pencapaian
  ///
  /// In id, this message translates to:
  /// **'Kohort'**
  String get achievementCategoryKohort;

  /// Chip kategori kartu share pencapaian
  ///
  /// In id, this message translates to:
  /// **'Kontribusi'**
  String get achievementCategoryKontribusi;

  /// Chip kategori kartu share pencapaian
  ///
  /// In id, this message translates to:
  /// **'Komunitas'**
  String get achievementCategoryKomunitas;

  /// Chip kategori kartu share pencapaian
  ///
  /// In id, this message translates to:
  /// **'Kualitas'**
  String get achievementCategoryKualitas;

  /// Chip kategori kartu share pencapaian
  ///
  /// In id, this message translates to:
  /// **'Momen'**
  String get achievementCategoryMomen;

  /// Empty state halaman daftar pencapaian
  ///
  /// In id, this message translates to:
  /// **'Belum ada pencapaian tersedia.'**
  String get achievementCatalogEmpty;

  /// No description provided for @commentSendFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengirim komentar'**
  String get commentSendFailed;

  /// No description provided for @commentDeleteFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menghapus komentar'**
  String get commentDeleteFailed;

  /// No description provided for @commentVoiceFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengirim rekaman suara'**
  String get commentVoiceFailed;

  /// No description provided for @commentRateLimited.
  ///
  /// In id, this message translates to:
  /// **'Terlalu banyak komentar. Coba lagi dalam beberapa saat.'**
  String get commentRateLimited;

  /// No description provided for @voteToggleFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengubah vote'**
  String get voteToggleFailed;

  /// No description provided for @voteCountLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat jumlah vote'**
  String get voteCountLoadFailed;

  /// No description provided for @voteMineLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat vote kamu'**
  String get voteMineLoadFailed;

  /// No description provided for @voteRateLimited.
  ///
  /// In id, this message translates to:
  /// **'Terlalu banyak vote. Coba lagi dalam beberapa saat.'**
  String get voteRateLimited;

  /// No description provided for @voteGenericError.
  ///
  /// In id, this message translates to:
  /// **'Terjadi kesalahan saat memuat vote, coba lagi'**
  String get voteGenericError;

  /// No description provided for @voteFixAction.
  ///
  /// In id, this message translates to:
  /// **'Perbaiki'**
  String get voteFixAction;

  /// No description provided for @voteWordTypeLabel.
  ///
  /// In id, this message translates to:
  /// **'jenis kata'**
  String get voteWordTypeLabel;

  /// No description provided for @linkedAccountsLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat status akun'**
  String get linkedAccountsLoadFailed;

  /// No description provided for @linkedAccountsLinkFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menambahkan ke akun terhubung'**
  String get linkedAccountsLinkFailed;

  /// No description provided for @linkedAccountsUnlinkFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal melepas dari akun terhubung'**
  String get linkedAccountsUnlinkFailed;

  /// No description provided for @linkedAccountsUnlinkSuccess.
  ///
  /// In id, this message translates to:
  /// **'Berhasil dilepas dari akun terhubung.'**
  String get linkedAccountsUnlinkSuccess;

  /// No description provided for @userProfileMentionFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat saran mention'**
  String get userProfileMentionFailed;

  /// No description provided for @userProfileGenericError.
  ///
  /// In id, this message translates to:
  /// **'Terjadi kesalahan saat memuat profil, coba lagi'**
  String get userProfileGenericError;

  /// No description provided for @searchMissPopularLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat daftar pencarian populer'**
  String get searchMissPopularLoadFailed;

  /// No description provided for @searchMissSkeletonLemma.
  ///
  /// In id, this message translates to:
  /// **'kata dicari contoh {n}'**
  String searchMissSkeletonLemma(int n);

  /// No description provided for @searchMissSkeletonMeta.
  ///
  /// In id, this message translates to:
  /// **'Sambas → Indonesia · 12× dicari'**
  String get searchMissSkeletonMeta;

  /// No description provided for @dictCategoryLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat kategori'**
  String get dictCategoryLoadFailed;

  /// No description provided for @dictWordOfDayLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat kata hari ini'**
  String get dictWordOfDayLoadFailed;

  /// No description provided for @dictAudioUploadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengunggah audio'**
  String get dictAudioUploadFailed;

  /// No description provided for @dictAudioUploadFailedRetry.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengunggah audio. Coba lagi dalam beberapa saat.'**
  String get dictAudioUploadFailedRetry;

  /// No description provided for @editProfileSaveFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyimpan profil'**
  String get editProfileSaveFailed;

  /// No description provided for @editProfileSaveSuccess.
  ///
  /// In id, this message translates to:
  /// **'Profil berhasil disimpan.'**
  String get editProfileSaveSuccess;

  /// No description provided for @pantunListSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Berbalas pantun bersama warga sambas'**
  String get pantunListSubtitle;

  /// Label aksesibilitas gambar hero halaman pantun
  ///
  /// In id, this message translates to:
  /// **'Ilustrasi warga berbalas pantun di tepi sungai'**
  String get pantunHeroSemantics;

  /// No description provided for @pantunComingSoon.
  ///
  /// In id, this message translates to:
  /// **'Segera'**
  String get pantunComingSoon;

  /// No description provided for @pantunRateLimited.
  ///
  /// In id, this message translates to:
  /// **'Terlalu banyak permintaan. Coba lagi sebentar.'**
  String get pantunRateLimited;

  /// No description provided for @pantunServerError.
  ///
  /// In id, this message translates to:
  /// **'Server sedang gangguan. Coba lagi sebentar ya.'**
  String get pantunServerError;

  /// No description provided for @reportBugUploadCredsIncomplete.
  ///
  /// In id, this message translates to:
  /// **'Kredensial upload tidak lengkap'**
  String get reportBugUploadCredsIncomplete;

  /// No description provided for @reportBugResponseIncomplete.
  ///
  /// In id, this message translates to:
  /// **'Response laporan tidak lengkap'**
  String get reportBugResponseIncomplete;

  /// No description provided for @paletteNeutral.
  ///
  /// In id, this message translates to:
  /// **'Netral'**
  String get paletteNeutral;

  /// No description provided for @paletteZinc.
  ///
  /// In id, this message translates to:
  /// **'Zinc'**
  String get paletteZinc;

  /// No description provided for @paletteSlate.
  ///
  /// In id, this message translates to:
  /// **'Slate'**
  String get paletteSlate;

  /// No description provided for @paletteBlue.
  ///
  /// In id, this message translates to:
  /// **'Biru'**
  String get paletteBlue;

  /// No description provided for @paletteGreen.
  ///
  /// In id, this message translates to:
  /// **'Hijau'**
  String get paletteGreen;

  /// No description provided for @paletteOrange.
  ///
  /// In id, this message translates to:
  /// **'Oranye'**
  String get paletteOrange;

  /// No description provided for @paletteRed.
  ///
  /// In id, this message translates to:
  /// **'Merah'**
  String get paletteRed;

  /// No description provided for @paletteRose.
  ///
  /// In id, this message translates to:
  /// **'Rose'**
  String get paletteRose;

  /// No description provided for @paletteViolet.
  ///
  /// In id, this message translates to:
  /// **'Violet'**
  String get paletteViolet;

  /// No description provided for @imageSheetCamera.
  ///
  /// In id, this message translates to:
  /// **'Kamera'**
  String get imageSheetCamera;

  /// No description provided for @imageSheetGallery.
  ///
  /// In id, this message translates to:
  /// **'Galeri'**
  String get imageSheetGallery;

  /// No description provided for @imageSheetFile.
  ///
  /// In id, this message translates to:
  /// **'File'**
  String get imageSheetFile;

  /// No description provided for @permissionDeniedTitle.
  ///
  /// In id, this message translates to:
  /// **'Izin Ditolak'**
  String get permissionDeniedTitle;

  /// Subtitle sheet izin galeri/kamera ditolak permanen
  ///
  /// In id, this message translates to:
  /// **'Biar fitur ini jalan, izinkan akses ke galeri atau kamera dari pengaturan aplikasi.'**
  String get permissionGalleryDeniedBody;

  /// No description provided for @wordTypeKata.
  ///
  /// In id, this message translates to:
  /// **'Kata'**
  String get wordTypeKata;

  /// No description provided for @wordTypeIdiom.
  ///
  /// In id, this message translates to:
  /// **'Idiom'**
  String get wordTypeIdiom;

  /// No description provided for @wordTypePeribahasa.
  ///
  /// In id, this message translates to:
  /// **'Peribahasa'**
  String get wordTypePeribahasa;

  /// No description provided for @wordTypeUngkapan.
  ///
  /// In id, this message translates to:
  /// **'Ungkapan'**
  String get wordTypeUngkapan;

  /// No description provided for @wordImagePendingReview.
  ///
  /// In id, this message translates to:
  /// **'Menunggu tinjauan'**
  String get wordImagePendingReview;

  /// No description provided for @wordImageCensoredHint.
  ///
  /// In id, this message translates to:
  /// **'Gambar disensor. Ketuk untuk menampilkan.'**
  String get wordImageCensoredHint;

  /// No description provided for @wordImageNotYet.
  ///
  /// In id, this message translates to:
  /// **'Jangan dulu'**
  String get wordImageNotYet;

  /// No description provided for @wordImageShow.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan'**
  String get wordImageShow;

  /// No description provided for @recordMicPermissionTitle.
  ///
  /// In id, this message translates to:
  /// **'Izin mikrofon diperlukan untuk merekam'**
  String get recordMicPermissionTitle;

  /// No description provided for @recordDone.
  ///
  /// In id, this message translates to:
  /// **'Selesai rekam'**
  String get recordDone;

  /// No description provided for @recordRetry.
  ///
  /// In id, this message translates to:
  /// **'Ulangi'**
  String get recordRetry;

  /// CTA sheet rekam thread saat mode lampiran lokal (belum upload)
  ///
  /// In id, this message translates to:
  /// **'Pakai rekaman'**
  String get recordSheetUseRecording;

  /// No description provided for @threadRecordVoice.
  ///
  /// In id, this message translates to:
  /// **'Rekam suara'**
  String get threadRecordVoice;

  /// Semantics label chip foto di composer thread
  ///
  /// In id, this message translates to:
  /// **'Lampirkan foto ke komentar'**
  String get threadAddPhoto;

  /// No description provided for @threadSend.
  ///
  /// In id, this message translates to:
  /// **'Kirim'**
  String get threadSend;

  /// Shortcut balas di baris komentar/balasan thread (#205)
  ///
  /// In id, this message translates to:
  /// **'Balas'**
  String get threadReply;

  /// Chip composer saat membalas komentar tertentu
  ///
  /// In id, this message translates to:
  /// **'Membalas @{username}'**
  String threadReplyingTo(String username);

  /// Semantics tombol tutup chip Membalas
  ///
  /// In id, this message translates to:
  /// **'Batal balas'**
  String get threadReplyDismiss;

  /// No description provided for @cropAspectFree.
  ///
  /// In id, this message translates to:
  /// **'Bebas'**
  String get cropAspectFree;

  /// No description provided for @cropSkip.
  ///
  /// In id, this message translates to:
  /// **'Lewati'**
  String get cropSkip;

  /// No description provided for @profileStatWords.
  ///
  /// In id, this message translates to:
  /// **'usul kata'**
  String get profileStatWords;

  /// No description provided for @profileStatCorrections.
  ///
  /// In id, this message translates to:
  /// **'perbaikan'**
  String get profileStatCorrections;

  /// Judul default bottom sheet info (bukan error)
  ///
  /// In id, this message translates to:
  /// **'Informasi'**
  String get infoSheetTitle;

  /// No description provided for @infoSheetUnderstood.
  ///
  /// In id, this message translates to:
  /// **'Mengerti'**
  String get infoSheetUnderstood;

  /// No description provided for @phoneCountrySearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari nama atau kode'**
  String get phoneCountrySearchHint;

  /// No description provided for @publicAccountViewProfile.
  ///
  /// In id, this message translates to:
  /// **'Lihat profil {label}'**
  String publicAccountViewProfile(String label);

  /// No description provided for @imageCreditBy.
  ///
  /// In id, this message translates to:
  /// **'Foto oleh '**
  String get imageCreditBy;

  /// Label aksesibilitas titik hijau di avatar user yang sedang membuka aplikasi
  ///
  /// In id, this message translates to:
  /// **'Sedang online'**
  String get presenceOnline;

  /// No description provided for @profilePhotoSemantics.
  ///
  /// In id, this message translates to:
  /// **'Foto profil {name}'**
  String profilePhotoSemantics(String name);

  /// No description provided for @pendingCheckTitle.
  ///
  /// In id, this message translates to:
  /// **'Menunggu pengecekan'**
  String get pendingCheckTitle;

  /// No description provided for @adminAnalyticsSkeletonKata.
  ///
  /// In id, this message translates to:
  /// **'kata'**
  String get adminAnalyticsSkeletonKata;

  /// No description provided for @achievementBorderNone.
  ///
  /// In id, this message translates to:
  /// **'Tanpa bingkai'**
  String get achievementBorderNone;

  /// No description provided for @achievementBorderNoneSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan foto profil polos'**
  String get achievementBorderNoneSubtitle;

  /// No description provided for @paletteYellow.
  ///
  /// In id, this message translates to:
  /// **'Kuning'**
  String get paletteYellow;

  /// No description provided for @wordTypeKataDetail.
  ///
  /// In id, this message translates to:
  /// **'Satu lema. Bukan frasa.'**
  String get wordTypeKataDetail;

  /// No description provided for @wordTypeIdiomDetail.
  ///
  /// In id, this message translates to:
  /// **'Frasa yang artinya tidak sama dengan arti tiap katanya. Contoh: tangan besi.'**
  String get wordTypeIdiomDetail;

  /// No description provided for @wordTypePeribahasaDetail.
  ///
  /// In id, this message translates to:
  /// **'Kalimat kiasan atau nasihat yang sudah lazim.'**
  String get wordTypePeribahasaDetail;

  /// No description provided for @wordTypeUngkapanDetail.
  ///
  /// In id, this message translates to:
  /// **'Kelompok kata yang sudah lazim dipakai bersama.'**
  String get wordTypeUngkapanDetail;

  /// No description provided for @dictActivitySkeletonSubtitle.
  ///
  /// In id, this message translates to:
  /// **'lading'**
  String get dictActivitySkeletonSubtitle;

  /// No description provided for @pendingCheckWordBody.
  ///
  /// In id, this message translates to:
  /// **'Kata ini belum diperiksa tim Sambasku. Makna atau terjemahannya bisa saja kurang tepat.'**
  String get pendingCheckWordBody;

  /// No description provided for @pendingCheckAudioBody.
  ///
  /// In id, this message translates to:
  /// **'Audio ini belum diperiksa tim Sambasku. Pelafalannya bisa saja kurang tepat.'**
  String get pendingCheckAudioBody;

  /// No description provided for @cropPhotoTitle.
  ///
  /// In id, this message translates to:
  /// **'Potong foto'**
  String get cropPhotoTitle;

  /// Petunjuk pan foto di halaman crop rasio tetap
  ///
  /// In id, this message translates to:
  /// **'Geser foto untuk mengatur posisi di bingkai.'**
  String get cropPhotoPanHint;

  /// Petunjuk drag/resize kotak di halaman crop mode Bebas
  ///
  /// In id, this message translates to:
  /// **'Geser atau ubah ukuran kotak potongan.'**
  String get cropPhotoFreeHint;

  /// No description provided for @commonSaving.
  ///
  /// In id, this message translates to:
  /// **'Menyimpan...'**
  String get commonSaving;

  /// No description provided for @imageSheetExplorer.
  ///
  /// In id, this message translates to:
  /// **'Explorer'**
  String get imageSheetExplorer;

  /// No description provided for @imageSheetReset.
  ///
  /// In id, this message translates to:
  /// **'Reset'**
  String get imageSheetReset;

  /// No description provided for @imageSheetCameraOpenFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal membuka kamera'**
  String get imageSheetCameraOpenFailed;

  /// No description provided for @imageSheetGalleryPickFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memilih dari galeri'**
  String get imageSheetGalleryPickFailed;

  /// Toast saat pickMultiImage gagal lalu degrade ke single pick
  ///
  /// In id, this message translates to:
  /// **'Pilih banyak gagal - coba satu foto dulu ya'**
  String get imageSheetGalleryMultiFallback;

  /// No description provided for @imageSheetFilePickFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memilih file'**
  String get imageSheetFilePickFailed;

  /// No description provided for @permissionMicRequiredTitle.
  ///
  /// In id, this message translates to:
  /// **'Izin mikrofon diperlukan'**
  String get permissionMicRequiredTitle;

  /// Subtitle sheet izin mikrofon ditolak permanen
  ///
  /// In id, this message translates to:
  /// **'Akses mikrofon dimatikan untuk SambasKu. Aktifkan di Pengaturan perangkat agar bisa merekam pelafalan kata.'**
  String get permissionMicRequiredBody;

  /// No description provided for @notificationOpenLinkFailed.
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa membuka tautan'**
  String get notificationOpenLinkFailed;

  /// No description provided for @verifiedBadgeSemantics.
  ///
  /// In id, this message translates to:
  /// **'Verifikator, ketuk untuk info'**
  String get verifiedBadgeSemantics;

  /// No description provided for @verifiedBadgeTitle.
  ///
  /// In id, this message translates to:
  /// **'Verifikator'**
  String get verifiedBadgeTitle;

  /// Semantics label ikon handshake lencana sponsor
  ///
  /// In id, this message translates to:
  /// **'Sponsor, ketuk untuk info'**
  String get sponsorBadgeSemantics;

  /// Judul sheet info lencana sponsor tanpa tier
  ///
  /// In id, this message translates to:
  /// **'Sponsor'**
  String get sponsorBadgeTitle;

  /// Isi sheet info lencana sponsor default
  ///
  /// In id, this message translates to:
  /// **'Lencana handshake menandai akun sponsor yang mendukung SambasKu.'**
  String get sponsorBadgeBody;

  /// No description provided for @sponsorBadgeTitlePerak.
  ///
  /// In id, this message translates to:
  /// **'Sponsor Perak'**
  String get sponsorBadgeTitlePerak;

  /// No description provided for @sponsorBadgeBodyPerak.
  ///
  /// In id, this message translates to:
  /// **'Lencana Perak menandai sponsor tingkat Perak yang mendukung SambasKu.'**
  String get sponsorBadgeBodyPerak;

  /// No description provided for @sponsorBadgeTitleEmas.
  ///
  /// In id, this message translates to:
  /// **'Sponsor Emas'**
  String get sponsorBadgeTitleEmas;

  /// No description provided for @sponsorBadgeBodyEmas.
  ///
  /// In id, this message translates to:
  /// **'Lencana Emas menandai sponsor tingkat Emas yang mendukung SambasKu.'**
  String get sponsorBadgeBodyEmas;

  /// No description provided for @sponsorBadgeTitleIntan.
  ///
  /// In id, this message translates to:
  /// **'Sponsor Intan'**
  String get sponsorBadgeTitleIntan;

  /// No description provided for @sponsorBadgeBodyIntan.
  ///
  /// In id, this message translates to:
  /// **'Lencana Intan menandai sponsor tingkat Intan yang mendukung SambasKu.'**
  String get sponsorBadgeBodyIntan;

  /// No description provided for @sponsorBadgeTitleMustika.
  ///
  /// In id, this message translates to:
  /// **'Sponsor Mustika'**
  String get sponsorBadgeTitleMustika;

  /// No description provided for @sponsorBadgeBodyMustika.
  ///
  /// In id, this message translates to:
  /// **'Lencana Mustika menandai sponsor tingkat Mustika yang mendukung SambasKu.'**
  String get sponsorBadgeBodyMustika;

  /// Judul tile pilih lencana peran di Edit profil
  ///
  /// In id, this message translates to:
  /// **'Lencana di nama'**
  String get profileRoleBadgeTitle;

  /// No description provided for @profileRoleBadgeOptionSponsor.
  ///
  /// In id, this message translates to:
  /// **'Sponsor'**
  String get profileRoleBadgeOptionSponsor;

  /// No description provided for @profileRoleBadgeOptionSponsorHint.
  ///
  /// In id, this message translates to:
  /// **'Ikon handshake berwarna tier sponsor'**
  String get profileRoleBadgeOptionSponsorHint;

  /// No description provided for @profileRoleBadgeOptionVerifier.
  ///
  /// In id, this message translates to:
  /// **'Verifikator'**
  String get profileRoleBadgeOptionVerifier;

  /// No description provided for @profileRoleBadgeOptionVerifierHint.
  ///
  /// In id, this message translates to:
  /// **'Ikon centang biru verifikator'**
  String get profileRoleBadgeOptionVerifierHint;

  /// No description provided for @recordStart.
  ///
  /// In id, this message translates to:
  /// **'Mulai rekam'**
  String get recordStart;

  /// Toast batas jumlah lampiran; {count} = maks
  ///
  /// In id, this message translates to:
  /// **'Maksimal {count} gambar'**
  String attachmentMaxImages(int count);

  /// No description provided for @attachmentLoginRequired.
  ///
  /// In id, this message translates to:
  /// **'Masuk untuk lampirkan dari kamera atau galeri'**
  String get attachmentLoginRequired;

  /// Toast batas ukuran; {mb} = MB
  ///
  /// In id, this message translates to:
  /// **'Gambar melebihi {mb} MB'**
  String attachmentImageTooLarge(int mb);

  /// No description provided for @attachmentProcessFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memproses gambar'**
  String get attachmentProcessFailed;

  /// Deskripsi grup inspector UI di overlay staging
  ///
  /// In id, this message translates to:
  /// **'Tool UI lainnya'**
  String get devToolOtherUi;

  /// Gelar leveling L1
  ///
  /// In id, this message translates to:
  /// **'Peninjau'**
  String get levelingTitlePeninjau;

  /// Gelar leveling L2
  ///
  /// In id, this message translates to:
  /// **'Pencatat'**
  String get levelingTitlePencatat;

  /// Gelar leveling L3
  ///
  /// In id, this message translates to:
  /// **'Penyumbang'**
  String get levelingTitlePenyumbang;

  /// Gelar leveling L4
  ///
  /// In id, this message translates to:
  /// **'Pengumpul'**
  String get levelingTitlePengumpul;

  /// Gelar leveling L5
  ///
  /// In id, this message translates to:
  /// **'Penggiat'**
  String get levelingTitlePenggiat;

  /// Gelar leveling L6
  ///
  /// In id, this message translates to:
  /// **'Penjaga Jejak'**
  String get levelingTitlePenjagaJejak;

  /// Gelar leveling L7
  ///
  /// In id, this message translates to:
  /// **'Penghubung'**
  String get levelingTitlePenghubung;

  /// Gelar leveling L8
  ///
  /// In id, this message translates to:
  /// **'Pewaris'**
  String get levelingTitlePewaris;

  /// Gelar leveling L9
  ///
  /// In id, this message translates to:
  /// **'Penjaga Warisan'**
  String get levelingTitlePenjagaWarisan;

  /// Gelar leveling L10
  ///
  /// In id, this message translates to:
  /// **'Sesepuh'**
  String get levelingTitleSesepuh;

  /// Gelar leveling L11
  ///
  /// In id, this message translates to:
  /// **'Tetua'**
  String get levelingTitleTetua;

  /// Gelar leveling L12
  ///
  /// In id, this message translates to:
  /// **'Pengayom'**
  String get levelingTitlePengayom;

  /// Gelar leveling L13
  ///
  /// In id, this message translates to:
  /// **'Pelestari'**
  String get levelingTitlePelestari;

  /// Gelar leveling L14
  ///
  /// In id, this message translates to:
  /// **'Empu'**
  String get levelingTitleEmpu;

  /// Gelar leveling L15
  ///
  /// In id, this message translates to:
  /// **'Legenda'**
  String get levelingTitleLegenda;

  /// Chip level di header profil
  ///
  /// In id, this message translates to:
  /// **'Level {level} - {title}'**
  String levelingChipLabel(int level, String title);

  /// Teks mini di badge lingkaran level (cover profil)
  ///
  /// In id, this message translates to:
  /// **'Lv'**
  String get levelingCircleCaption;

  /// Label level singkat di app bar profil publik
  ///
  /// In id, this message translates to:
  /// **'Lv {level}'**
  String levelingLevelShort(int level);

  /// Progress poin ke level berikutnya
  ///
  /// In id, this message translates to:
  /// **'{points} / {next}'**
  String levelingProgress(int points, int next);

  /// Progress saat Level 15
  ///
  /// In id, this message translates to:
  /// **'Level tertinggi sudah tercapai'**
  String get levelingMaxReached;

  /// Judul bottom sheet leveling
  ///
  /// In id, this message translates to:
  /// **'Level {level} - {title}'**
  String levelingSheetTitle(int level, String title);

  /// Penjelasan singkat leveling di sheet
  ///
  /// In id, this message translates to:
  /// **'Poin dihitung dari karya yang sudah disetujui. Kalau karya dicabut, poin bisa turun.'**
  String get levelingSheetHint;

  /// Streak di sheet leveling
  ///
  /// In id, this message translates to:
  /// **'Streak {days} hari'**
  String levelingStreakDays(int days);

  /// Badge streak kecil di chip
  ///
  /// In id, this message translates to:
  /// **'streak {days}'**
  String levelingStreakBadge(int days);

  /// Penjelasan window streak di sheet leveling
  ///
  /// In id, this message translates to:
  /// **'Streak dihitung dari aktivitas 90 hari terakhir (WIB), dengan 1 hari grace.'**
  String get levelingStreakWindowHint;

  /// Grup preferensi notifikasi di settings
  ///
  /// In id, this message translates to:
  /// **'Notifikasi'**
  String get settingsGroupNotifications;

  /// Toggle notif pengingat streak
  ///
  /// In id, this message translates to:
  /// **'Pengingat streak'**
  String get settingsNotifyStreak;

  /// Subtitle toggle streak
  ///
  /// In id, this message translates to:
  /// **'Ingatkan kalau kamu lama tidak aktif.'**
  String get settingsNotifyStreakHint;

  /// Toggle notif naik level
  ///
  /// In id, this message translates to:
  /// **'Naik level'**
  String get settingsNotifyLevelUp;

  /// Subtitle toggle naik level
  ///
  /// In id, this message translates to:
  /// **'Kabari saat level kamu naik.'**
  String get settingsNotifyLevelUpHint;

  /// Toast sukses simpan preferensi notif
  ///
  /// In id, this message translates to:
  /// **'Preferensi notifikasi disimpan'**
  String get settingsNotifySaved;

  /// Judul sheet edit OP diskusi (#202)
  ///
  /// In id, this message translates to:
  /// **'Sunting diskusi'**
  String get discussionEditTitle;

  /// Tombol simpan edit OP - masuk antrean ulang
  ///
  /// In id, this message translates to:
  /// **'Kirim tinjauan'**
  String get discussionEditSave;

  /// Validasi body edit OP kosong
  ///
  /// In id, this message translates to:
  /// **'Deskripsi tidak boleh kosong'**
  String get discussionEditEmpty;

  /// Error PATCH diskusi OP
  ///
  /// In id, this message translates to:
  /// **'Gagal menyunting diskusi'**
  String get discussionEditFailed;

  /// Response edit OP tanpa data
  ///
  /// In id, this message translates to:
  /// **'Data diskusi tidak lengkap'**
  String get discussionEditIncomplete;

  /// Toast sukses edit OP re-queue pending
  ///
  /// In id, this message translates to:
  /// **'Suntingan dikirim - menunggu tinjauan lagi'**
  String get discussionEditQueued;

  /// Toast setelah edit OP tetap published (#338)
  ///
  /// In id, this message translates to:
  /// **'Suntingan tersimpan - diskusi tetap tayang'**
  String get discussionEditPublished;

  /// Judul sheet riwayat edit OP
  ///
  /// In id, this message translates to:
  /// **'Riwayat sunting diskusi'**
  String get discussionEditHistoryTitle;

  /// Error GET edit-history OP
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat riwayat sunting diskusi'**
  String get discussionEditHistoryFailed;

  /// Response history OP rusak
  ///
  /// In id, this message translates to:
  /// **'Riwayat sunting tidak lengkap'**
  String get discussionEditHistoryIncomplete;

  /// Judul konfirmasi cabut OP (#202)
  ///
  /// In id, this message translates to:
  /// **'Batalkan penayangan?'**
  String get discussionWithdrawTitle;

  /// Isi konfirmasi cabut penayangan OP
  ///
  /// In id, this message translates to:
  /// **'Diskusi hilang dari feed publik. Balasan tetap tersimpan di riwayatmu.'**
  String get discussionWithdrawBody;

  /// Tombol destruktif cabut OP
  ///
  /// In id, this message translates to:
  /// **'Batalkan penayangan'**
  String get discussionWithdrawConfirm;

  /// Error DELETE diskusi OP
  ///
  /// In id, this message translates to:
  /// **'Gagal membatalkan penayangan'**
  String get discussionWithdrawFailed;

  /// Toast sukses cabut OP
  ///
  /// In id, this message translates to:
  /// **'Penayangan dibatalkan'**
  String get discussionWithdrawn;

  /// Label status deleted_by_author OP
  ///
  /// In id, this message translates to:
  /// **'Dibatalkan'**
  String get discussionStatusWithdrawn;

  /// Judul halaman compose (POV pemilik: jiku, bukan Jinye)
  ///
  /// In id, this message translates to:
  /// **'Jiku'**
  String get jinyeCreateTitle;

  /// Aksesibilitas tombol foto di dock bawah compose jiku
  ///
  /// In id, this message translates to:
  /// **'Tambah foto'**
  String get jinyeCreateDockPhotoSemantics;

  /// Aksesibilitas tombol X di strip thumbnail foto compose jiku
  ///
  /// In id, this message translates to:
  /// **'Hapus foto'**
  String get jinyeCreatePhotoStripRemove;

  /// Aksesibilitas tombol warna latar di dock compose jiku
  ///
  /// In id, this message translates to:
  /// **'Ganti warna latar'**
  String get jinyeCreateDockColorSemantics;

  /// Judul sheet pilih warna latar jiku
  ///
  /// In id, this message translates to:
  /// **'Warna latar'**
  String get jinyeCreateColorSheetTitle;

  /// Subjudul sheet warna latar jiku
  ///
  /// In id, this message translates to:
  /// **'Pilih warna di balik teks. Foto menutupi area atas.'**
  String get jinyeCreateColorSheetSubtitle;

  /// Judul sheet gaya warna latar dan teks jiku
  ///
  /// In id, this message translates to:
  /// **'Warna Jiku'**
  String get jinyeCreateStyleSheetTitle;

  /// Subjudul sheet gaya jiku
  ///
  /// In id, this message translates to:
  /// **'Preset cepat atau pilih warna bebas untuk latar dan teks.'**
  String get jinyeCreateStyleSheetSubtitle;

  /// Tombol tutup sheet gaya jiku
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get jinyeCreateStyleSheetDone;

  /// Tab sheet gaya: warna latar
  ///
  /// In id, this message translates to:
  /// **'Latar'**
  String get jinyeCreateColorTabCanvas;

  /// Tab sheet gaya: warna teks
  ///
  /// In id, this message translates to:
  /// **'Teks'**
  String get jinyeCreateColorTabText;

  /// Hint caption overlay saat ada foto di compose jiku
  ///
  /// In id, this message translates to:
  /// **'Ketuk untuk menulis teks di foto'**
  String get jinyeCreatePhotoCaptionHint;

  /// Aksesibilitas satu swatch palet warna jiku
  ///
  /// In id, this message translates to:
  /// **'Warna {index} dari {total}'**
  String jinyeCreateColorSwatchSemantics(int index, int total);

  /// Aksesibilitas tombol suara di dock compose jiku
  ///
  /// In id, this message translates to:
  /// **'Rekam suara'**
  String get jinyeCreateDockAudioSemantics;

  /// Aksesibilitas tombol edit teks caption saat ada foto
  ///
  /// In id, this message translates to:
  /// **'Edit caption'**
  String get jinyeCreateDockCaptionSemantics;

  /// Tooltip/semantics tombol floating Aa setelah foto masuk (#513)
  ///
  /// In id, this message translates to:
  /// **'Tambah teks'**
  String get jinyeComposeAddText;

  /// Label field teks Jinye
  ///
  /// In id, this message translates to:
  /// **'Status kamu'**
  String get jinyeCreateBodyLabel;

  /// Hint field teks Jinye
  ///
  /// In id, this message translates to:
  /// **'Tulis sampai 500 karakter, atau rekam suara / tambah foto.'**
  String get jinyeCreateBodyHint;

  /// Aksesibilitas: area pratinjau story fokus ke komposer teks
  ///
  /// In id, this message translates to:
  /// **'Ketuk pratinjau untuk mengedit teks'**
  String get jinyeCreateTapPreviewToEdit;

  /// Counter karakter field teks Jinye (pola chat publik)
  ///
  /// In id, this message translates to:
  /// **'{current}/{max}'**
  String jinyeCreateBodyCharCount(int current, int max);

  /// CTA kirim Jinye
  ///
  /// In id, this message translates to:
  /// **'Kirim'**
  String get jinyeCreateSubmit;

  /// CTA busy kirim Jinye
  ///
  /// In id, this message translates to:
  /// **'Mengirim…'**
  String get jinyeCreateSubmitting;

  /// Toast sukses create Jinye
  ///
  /// In id, this message translates to:
  /// **'Jimu sudah tayang'**
  String get jinyeCreateSuccess;

  /// Error create Jinye generik
  ///
  /// In id, this message translates to:
  /// **'Gagal mengirim Jinye'**
  String get jinyeCreateFailed;

  /// Error kuota 1 Jinye / 1 jam (tanpa jam reset)
  ///
  /// In id, this message translates to:
  /// **'Kamu sudah membuat Jinye dalam 5 menit terakhir. Coba lagi nanti ya.'**
  String get jinyeCreateRateLimited;

  /// Error kuota Jinye + jam reset lokal (HH:mm)
  ///
  /// In id, this message translates to:
  /// **'Kamu sudah membuat Jinye dalam 5 menit terakhir. Bisa lagi pukul {time}.'**
  String jinyeCreateRateLimitedUntil(String time);

  /// Judul gate kuota di halaman create Jinye
  ///
  /// In id, this message translates to:
  /// **'Jeda buat Jinye baru'**
  String get jinyeCreateQuotaTitle;

  /// Timer MM:SS gate kuota create Jinye
  ///
  /// In id, this message translates to:
  /// **'{minutes}:{seconds}'**
  String jinyeCreateQuotaCountdown(String minutes, String seconds);

  /// Penjelasan mekanisme kuota create di gate halaman compose
  ///
  /// In id, this message translates to:
  /// **'Supaya feed tidak banjir, kamu hanya bisa kirim 1 Jinye baru tiap 5 menit. Quote dengan teks sendiri juga ikut aturan ini. Repost polos tidak dihitung. Timer turun sendiri sampai form bisa dipakai lagi.'**
  String get jinyeCreateQuotaHint;

  /// Kuota habis, form compose aktif
  ///
  /// In id, this message translates to:
  /// **'Sudah bisa buat Jinye lagi'**
  String get jinyeCreateQuotaReady;

  /// Semantics label timer kuota create Jinye
  ///
  /// In id, this message translates to:
  /// **'Bisa buat Jinye lagi dalam {clock}'**
  String jinyeCreateQuotaSemantics(String clock);

  /// Toast wajib login sebelum compose
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk membuat Jinye'**
  String get jinyeLoginFirst;

  /// Response API Jinye rusak
  ///
  /// In id, this message translates to:
  /// **'Data Jinye tidak lengkap'**
  String get jinyeResponseIncomplete;

  /// Judul halaman detail Jinye
  ///
  /// In id, this message translates to:
  /// **'Jinye'**
  String get jinyeDetailTitle;

  /// Banner satu jawaban Jinye yang masih di Periksa Kata
  ///
  /// In id, this message translates to:
  /// **'Kamu sudah menjawab, dan sudah masuk antrian voting warga'**
  String get jinyeAskAnsweredOnePending;

  /// Banner satu jawaban Jinye yang sudah terverifikasi
  ///
  /// In id, this message translates to:
  /// **'Kamu sudah menjawab, dan sudah masuk antrian voting warga'**
  String get jinyeAskAnsweredOneVerified;

  /// Banner satu jawaban Jinye yang ditolak
  ///
  /// In id, this message translates to:
  /// **'Kamu sudah menjawab, dan sudah masuk antrian voting warga'**
  String get jinyeAskAnsweredOneRejected;

  /// Banner beberapa jawaban Jinye, semua masih dicek
  ///
  /// In id, this message translates to:
  /// **'Kamu sudah menjawab {count} kali. Semuanya menunggu pengecekan.'**
  String jinyeAskAnsweredAllPending(int count);

  /// Banner beberapa jawaban Jinye, semua terverifikasi
  ///
  /// In id, this message translates to:
  /// **'Kamu sudah menjawab {count} kali. Semuanya sudah terverifikasi.'**
  String jinyeAskAnsweredAllVerified(int count);

  /// Banner beberapa jawaban Jinye, semua ditolak
  ///
  /// In id, this message translates to:
  /// **'Kamu sudah menjawab {count} kali. Semuanya tidak dipakai.'**
  String jinyeAskAnsweredAllRejected(int count);

  /// Banner jawaban Jinye dengan status campuran
  ///
  /// In id, this message translates to:
  /// **'Kamu sudah menjawab {count} kali. {detail}.'**
  String jinyeAskAnsweredMany(int count, String detail);

  /// Potongan hitungan jawaban terverifikasi
  ///
  /// In id, this message translates to:
  /// **'{count} terverifikasi'**
  String jinyeAskAnsweredVerifiedPart(int count);

  /// Potongan hitungan jawaban yang masih dicek
  ///
  /// In id, this message translates to:
  /// **'{count} menunggu pengecekan'**
  String jinyeAskAnsweredPendingPart(int count);

  /// Tombol mode tanya arti satu lemma Sambas
  ///
  /// In id, this message translates to:
  /// **'Tanya arti'**
  String get jinyeAskMode;

  /// Hint field lemma di mode tanya arti
  ///
  /// In id, this message translates to:
  /// **'Tulis kosakata sambas'**
  String get jinyeAskModeHint;

  /// Alert di layar buat Jinye saat mode tanya arti menyala
  ///
  /// In id, this message translates to:
  /// **'Ini akan aktif pada mode bertanya.'**
  String get jinyeAskModeActiveHint;

  /// Pertanyaan di kartu tanya arti bila nama penanya kosong
  ///
  /// In id, this message translates to:
  /// **'Apa artinya?'**
  String get jinyeAskQuestion;

  /// Lead kartu tanya arti, di atas lemma berkutip. Tanpa nama penanya.
  ///
  /// In id, this message translates to:
  /// **'Nak betanyak, ape ratinye'**
  String get jinyeAskPrompt;

  /// Lead kartu tanya arti. Sama dengan jinyeAskPrompt, nama tidak ditulis.
  ///
  /// In id, this message translates to:
  /// **'Nak betanyak, ape ratinye'**
  String get jinyeAskPromptAnon;

  /// Pratinjau lemma SBS yang belum published atau rejected
  ///
  /// In id, this message translates to:
  /// **'Belum ada di kamus.'**
  String get jinyeAskPreviewMissing;

  /// Pratinjau lemma SBS yang sudah ada
  ///
  /// In id, this message translates to:
  /// **'Sudah ada di kamus.'**
  String get jinyeAskPreviewFound;

  /// Tombol kirim jawaban arti, masuk kamus
  ///
  /// In id, this message translates to:
  /// **'Jawab arti (Bahasa Indonesia)'**
  String get jinyeAskAnswerCta;

  /// Tombol kirim komentar tanpa masuk kamus
  ///
  /// In id, this message translates to:
  /// **'Komentar'**
  String get jinyeAskCommentCta;

  /// Judul sheet sebelum kirim teks di Jinye tanya arti
  ///
  /// In id, this message translates to:
  /// **'Ini makna \"{lemma}\", atau komentar biasa?'**
  String jinyeAskSendIntentTitle(String lemma);

  /// Pilihan sheet: kirim sebagai makna kata
  ///
  /// In id, this message translates to:
  /// **'Ini maknanya'**
  String get jinyeAskSendIntentMeaning;

  /// Pilihan sheet: kirim sebagai komentar, bukan makna
  ///
  /// In id, this message translates to:
  /// **'Komentar biasa'**
  String get jinyeAskSendIntentComment;

  /// Hint field jawaban arti
  ///
  /// In id, this message translates to:
  /// **'Tulis artinya dalam Bahasa Indonesia'**
  String get jinyeAskAnswerHint;

  /// Status jawaban yang masih di Periksa Kata
  ///
  /// In id, this message translates to:
  /// **'Menunggu pengecekan'**
  String get jinyeAskAnswerPending;

  /// Status jawaban yang sudah terverifikasi
  ///
  /// In id, this message translates to:
  /// **'Sudah terverifikasi'**
  String get jinyeAskAnswerVerified;

  /// Status jawaban yang ditolak
  ///
  /// In id, this message translates to:
  /// **'Tidak dipakai'**
  String get jinyeAskAnswerRejected;

  /// Potongan hitungan jawaban yang ditolak
  ///
  /// In id, this message translates to:
  /// **'{count} tidak dipakai'**
  String jinyeAskAnsweredRejectedPart(int count);

  /// Judul strip circle Jinye di beranda, di atas Aktivitas terbaru
  ///
  /// In id, this message translates to:
  /// **'Jinye biak'**
  String get jinyeCircleHeading;

  /// Semantics badge + di ring sendiri saat belum punya Jinye aktif
  ///
  /// In id, this message translates to:
  /// **'Buat Jinye'**
  String get jinyeCircleAddBadgeSemantics;

  /// CTA di viewer circle: buka detail Jinye (bukan label diskusi)
  ///
  /// In id, this message translates to:
  /// **'Lihat Jinye'**
  String get jinyeCircleViewJinye;

  /// CTA ringkas di viewer circle: buat Jinye baru (milik sendiri)
  ///
  /// In id, this message translates to:
  /// **'Baru'**
  String get jinyeCircleCreateNew;

  /// Label semantik komentar di viewer circle
  ///
  /// In id, this message translates to:
  /// **'Komentar'**
  String get jinyeCircleComment;

  /// Hint field komentar inline di footer circle (pola Stories)
  ///
  /// In id, this message translates to:
  /// **'Tulis komentar…'**
  String get jinyeCircleCommentHint;

  /// Judul bottom sheet daftar viewers Jinye circle (author)
  ///
  /// In id, this message translates to:
  /// **'Yang melihat'**
  String get jinyeCircleViewersTitle;

  /// Empty state sheet viewers Jinye circle
  ///
  /// In id, this message translates to:
  /// **'Belum ada yang melihat'**
  String get jinyeCircleViewersEmpty;

  /// Toast saat guest mencoba reaksi Jinye OP
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk bereaksi'**
  String get jinyeReactionLoginFirst;

  /// A11y long-press menu reaksi di detail Jinye
  ///
  /// In id, this message translates to:
  /// **'Tahan untuk bereaksi pada Jinye ini'**
  String get jinyeReactionLongPressHint;

  /// Petunjuk singkat di detail Jinye saat belum ada ringkasan reaksi
  ///
  /// In id, this message translates to:
  /// **'Tahan ❤️ atau isi Jinye untuk pilih emoji lain'**
  String get jinyeReactionRowHint;

  /// Label aksesibilitas tombol reaksi love di detail Jinye
  ///
  /// In id, this message translates to:
  /// **'Bereaksi cinta, tahan untuk emoji lain'**
  String get jinyeReactionLoveSemantics;

  /// Judul sheet daftar pengguna yang bereaksi pada Jinye OP
  ///
  /// In id, this message translates to:
  /// **'Yang bereaksi'**
  String get jinyeReactionReactorsTitle;

  /// Empty state sheet reaksi Jinye
  ///
  /// In id, this message translates to:
  /// **'Belum ada reaksi'**
  String get jinyeReactionReactorsEmpty;

  /// Toast error saat API reaksi Jinye gagal
  ///
  /// In id, this message translates to:
  /// **'Reaksi belum tersimpan, coba lagi'**
  String get jinyeReactionFailed;

  /// A11y indikator jumlah penonton Jinye (author)
  ///
  /// In id, this message translates to:
  /// **'{count, plural, =0{Belum ada yang melihat} other{{count} orang melihat}}'**
  String jinyeViewerCountSemantics(int count);

  /// Petunjuk swipe ke kiri di Jinye terakhir circle viewer
  ///
  /// In id, this message translates to:
  /// **'Lepas untuk keluar'**
  String get jinyeCircleLastReleaseToClose;

  /// Error load detail Jinye
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat Jinye'**
  String get jinyeDetailLoadFailed;

  /// A11y bar preview profil
  ///
  /// In id, this message translates to:
  /// **'Jinye, ketuk untuk baca lengkap'**
  String get jinyeProfilePreviewSemantics;

  /// Label preview Jinye voice-only
  ///
  /// In id, this message translates to:
  /// **'Rekaman suara'**
  String get jinyePreviewVoiceOnly;

  /// Label preview Jinye foto tanpa caption
  ///
  /// In id, this message translates to:
  /// **'Foto'**
  String get jinyePreviewPhotoOnly;

  /// Fallback preview Jinye tanpa teks/media
  ///
  /// In id, this message translates to:
  /// **'Jinye'**
  String get jinyePreviewEmpty;

  /// Label kecil di atas preview Jinye di halaman profil
  ///
  /// In id, this message translates to:
  /// **'Jiku'**
  String get jinyeProfileJikuLabel;

  /// Semantics baris jiku di profil sendiri
  ///
  /// In id, this message translates to:
  /// **'Jiku, ketuk untuk opsi'**
  String get jinyeProfileJikuActionsSemantics;

  /// Sheet jiku profil sendiri - buka detail
  ///
  /// In id, this message translates to:
  /// **'Lihat jiku'**
  String get jinyeSheetViewJiku;

  /// Sheet jiku profil sendiri - sunting teks
  ///
  /// In id, this message translates to:
  /// **'Edit jiku'**
  String get jinyeSheetEditJiku;

  /// CTA sheet profil - fokus reply (legacy)
  ///
  /// In id, this message translates to:
  /// **'Balas'**
  String get jinyeSheetReply;

  /// CTA sheet profil - buka thread (legacy)
  ///
  /// In id, this message translates to:
  /// **'Lihat diskusi'**
  String get jinyeSheetViewDiscussion;

  /// CTA sheet profil sendiri - buka compose Jinye baru
  ///
  /// In id, this message translates to:
  /// **'Jiku baru'**
  String get jinyeSheetCreateNew;

  /// CTA sheet profil sendiri - arsipkan jiku agar hilang dari profil
  ///
  /// In id, this message translates to:
  /// **'Kosongkan jiku'**
  String get jinyeSheetClear;

  /// Judul konfirmasi kosongkan jiku di profil
  ///
  /// In id, this message translates to:
  /// **'Kosongkan jiku?'**
  String get jinyeSheetClearConfirmTitle;

  /// Isi konfirmasi kosongkan jiku di profil
  ///
  /// In id, this message translates to:
  /// **'Jiku di profil kamu hilang. Jinye tetap tersimpan di arsip.'**
  String get jinyeSheetClearConfirmBody;

  /// Tombol konfirmasi destruktif kosongkan Jinye
  ///
  /// In id, this message translates to:
  /// **'Kosongkan'**
  String get jinyeSheetClearConfirmAction;

  /// Toast sukses setelah kosongkan Jinye dari profil
  ///
  /// In id, this message translates to:
  /// **'Jiku dikosongkan'**
  String get jinyeClearedSuccess;

  /// Empty state diskusi Jinye Phase 1
  ///
  /// In id, this message translates to:
  /// **'Belum ada balasan. Komen dan reply menyusul di pembaruan berikutnya.'**
  String get jinyeDiscussionEmpty;

  /// Tooltip ikon compose di profil
  ///
  /// In id, this message translates to:
  /// **'Buat Jinye'**
  String get jinyeComposeEntryTooltip;

  /// Label blok rekam suara di compose Jinye
  ///
  /// In id, this message translates to:
  /// **'Rekaman suara (opsional)'**
  String get jinyeCreateAudioLabel;

  /// Tombol mulai rekam suara Jinye
  ///
  /// In id, this message translates to:
  /// **'Rekam suara'**
  String get jinyeCreateRecordCta;

  /// Tombol rekam ulang suara Jinye
  ///
  /// In id, this message translates to:
  /// **'Rekam ulang'**
  String get jinyeCreateRerecord;

  /// Status rekaman suara siap di compose Jinye
  ///
  /// In id, this message translates to:
  /// **'Rekaman siap · {seconds} dtk'**
  String jinyeCreateAudioReady(int seconds);

  /// Label blok foto di compose Jinye
  ///
  /// In id, this message translates to:
  /// **'Foto (opsional, maks 4)'**
  String get jinyeCreatePhotoLabel;

  /// Hint foto disabled saat belum login
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk menambah foto'**
  String get jinyeCreatePhotoLoginHint;

  /// Judul sheet rekam suara Jinye
  ///
  /// In id, this message translates to:
  /// **'Rekam Jinye'**
  String get jinyeRecordSheetTitle;

  /// Subjudul sheet rekam suara Jinye
  ///
  /// In id, this message translates to:
  /// **'Maksimal 60 detik. Caption teks bisa ditambahkan di form.'**
  String get jinyeRecordSheetSubtitle;

  /// CTA pakai rekaman di sheet Jinye
  ///
  /// In id, this message translates to:
  /// **'Pakai rekaman'**
  String get jinyeRecordSheetUse;

  /// Toast tunggu upload foto Jinye
  ///
  /// In id, this message translates to:
  /// **'Tunggu foto selesai diunggah dulu ya'**
  String get jinyeWaitUpload;

  /// Validasi compose Jinye tanpa konten
  ///
  /// In id, this message translates to:
  /// **'Isi teks, rekam suara, atau tambah foto dulu ya'**
  String get jinyeComposeNeedContent;

  /// Judul sheet semua foto gagal
  ///
  /// In id, this message translates to:
  /// **'Semua foto gagal diunggah'**
  String get jinyeAllImagesFailed;

  /// Isi sheet semua foto gagal
  ///
  /// In id, this message translates to:
  /// **'Kirim tanpa foto, atau coba unggah ulang.'**
  String get jinyeAllImagesFailedBody;

  /// CTA kirim Jinye tanpa foto
  ///
  /// In id, this message translates to:
  /// **'Kirim tanpa foto'**
  String get jinyeSendWithoutImages;

  /// Error ImageKit/storage Jinye
  ///
  /// In id, this message translates to:
  /// **'Penyimpanan foto sedang tidak tersedia'**
  String get jinyeStorageUnavailable;

  /// Error upload satu foto Jinye
  ///
  /// In id, this message translates to:
  /// **'Gagal mengunggah foto'**
  String get jinyeImageUploadFailed;

  /// Toast create OK tapi attach audio gagal
  ///
  /// In id, this message translates to:
  /// **'Jinye terkirim, tapi rekaman suara gagal dilampirkan'**
  String get jinyeSentAudioFailed;

  /// Label foto Jinye pending review
  ///
  /// In id, this message translates to:
  /// **'Foto masih dicek sebelum tayang publik'**
  String get jinyePhotosPendingReview;

  /// Judul section komen di detail Jinye
  ///
  /// In id, this message translates to:
  /// **'Diskusi'**
  String get jinyeCommentsTitle;

  /// Error load list komen Jinye
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat balasan'**
  String get jinyeCommentsLoadFailed;

  /// Hint composer komen Jinye
  ///
  /// In id, this message translates to:
  /// **'Tulis balasan… Tap kata setelah kirim untuk taut lemma.'**
  String get jinyeCommentHint;

  /// CTA kirim komen Jinye
  ///
  /// In id, this message translates to:
  /// **'Kirim'**
  String get jinyeCommentSend;

  /// CTA busy kirim komen Jinye
  ///
  /// In id, this message translates to:
  /// **'Mengirim…'**
  String get jinyeCommentSending;

  /// Toast sukses komen Jinye
  ///
  /// In id, this message translates to:
  /// **'Balasan terkirim'**
  String get jinyeCommentSent;

  /// Error kirim komen Jinye
  ///
  /// In id, this message translates to:
  /// **'Gagal mengirim balasan'**
  String get jinyeCommentFailed;

  /// Chip reply-to di composer Jinye
  ///
  /// In id, this message translates to:
  /// **'Membalas {name}'**
  String jinyeReplyingTo(String name);

  /// CTA laporkan Jinye/komen
  ///
  /// In id, this message translates to:
  /// **'Laporkan'**
  String get reportJinyeAction;

  /// Judul sheet laporan Jinye
  ///
  /// In id, this message translates to:
  /// **'Laporkan Jinye'**
  String get reportJinyeTitle;

  /// Subjudul sheet laporan Jinye
  ///
  /// In id, this message translates to:
  /// **'Laporanmu ditinjau tim Sambasku. Jinye tetap tayang sampai diputuskan.'**
  String get reportJinyeSubtitle;

  /// Alasan laporan Jinye: tidak pantas
  ///
  /// In id, this message translates to:
  /// **'Tidak pantas'**
  String get reportJinyeInappropriate;

  /// Alasan laporan Jinye: seksual
  ///
  /// In id, this message translates to:
  /// **'Konten seksual'**
  String get reportJinyeSexual;

  /// Alasan laporan Jinye: pelecehan
  ///
  /// In id, this message translates to:
  /// **'Pelecehan atau perundungan'**
  String get reportJinyeHarassment;

  /// Alasan laporan Jinye: ujaran kebencian
  ///
  /// In id, this message translates to:
  /// **'Ujaran kebencian'**
  String get reportJinyeHateSpeech;

  /// Alasan laporan Jinye: spam
  ///
  /// In id, this message translates to:
  /// **'Spam'**
  String get reportJinyeSpam;

  /// Alasan laporan Jinye: lainnya
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get reportJinyeOther;

  /// Toast sukses kirim laporan Jinye
  ///
  /// In id, this message translates to:
  /// **'Terima kasih, laporanmu sudah kami terima'**
  String get reportJinyeSent;

  /// Toast wajib login sebelum lapor Jinye
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu ya untuk melaporkan Jinye'**
  String get reportJinyeLoginFirst;

  /// Error generik submit laporan Jinye
  ///
  /// In id, this message translates to:
  /// **'Gagal mengirim laporan'**
  String get jinyeReportFailed;

  /// Judul halaman arsip Jinye
  ///
  /// In id, this message translates to:
  /// **'Arsip Jinye'**
  String get jinyeArchivedTitle;

  /// Empty state arsip Jinye
  ///
  /// In id, this message translates to:
  /// **'Belum ada Jinye di arsip'**
  String get jinyeArchivedEmpty;

  /// Error load arsip Jinye
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat arsip Jinye'**
  String get jinyeArchivedLoadFailed;

  /// CTA pin Jinye ke profil
  ///
  /// In id, this message translates to:
  /// **'Sematkan di profil'**
  String get jinyePinAction;

  /// CTA unpin Jinye
  ///
  /// In id, this message translates to:
  /// **'Lepas dari profil'**
  String get jinyeUnpinAction;

  /// CTA arsipkan Jinye
  ///
  /// In id, this message translates to:
  /// **'Arsipkan'**
  String get jinyeArchiveAction;

  /// CTA unarchive Jinye
  ///
  /// In id, this message translates to:
  /// **'Pulihkan'**
  String get jinyeUnarchiveAction;

  /// Toast sukses pin Jinye
  ///
  /// In id, this message translates to:
  /// **'Jinye disematkan di profil'**
  String get jinyePinSuccess;

  /// Toast sukses unpin Jinye
  ///
  /// In id, this message translates to:
  /// **'Pin Jinye dilepas'**
  String get jinyeUnpinSuccess;

  /// Toast sukses archive Jinye
  ///
  /// In id, this message translates to:
  /// **'Jinye diarsipkan'**
  String get jinyeArchiveSuccess;

  /// Toast sukses unarchive Jinye
  ///
  /// In id, this message translates to:
  /// **'Jinye dipulihkan'**
  String get jinyeUnarchiveSuccess;

  /// Error unarchive Jinye
  ///
  /// In id, this message translates to:
  /// **'Gagal memulihkan Jinye'**
  String get jinyeUnarchiveFailed;

  /// Error generik aksi owner Jinye
  ///
  /// In id, this message translates to:
  /// **'Gagal mengubah Jinye'**
  String get jinyeOwnerActionFailed;

  /// CTA owner tautkan span ke lemma
  ///
  /// In id, this message translates to:
  /// **'Tautkan lemma'**
  String get jinyeLemmaLinkAction;

  /// Judul sheet pilih span lemma
  ///
  /// In id, this message translates to:
  /// **'Pilih teks'**
  String get jinyeLemmaSelectSpanTitle;

  /// Petunjuk pilih token span
  ///
  /// In id, this message translates to:
  /// **'Ketuk kata. Ketuk lagi di kata lain untuk rentang.'**
  String get jinyeLemmaSelectSpanHint;

  /// Body kosong untuk span
  ///
  /// In id, this message translates to:
  /// **'Tidak ada teks yang bisa ditautkan'**
  String get jinyeLemmaSelectSpanEmpty;

  /// Lanjut ke pencarian kata
  ///
  /// In id, this message translates to:
  /// **'Pilih lemma'**
  String get jinyeLemmaSelectSpanContinue;

  /// Judul sheet cari kata
  ///
  /// In id, this message translates to:
  /// **'Pilih lemma'**
  String get jinyeLemmaPickWordTitle;

  /// Intro sheet cari lemma Jinye (pola KBBI compact)
  ///
  /// In id, this message translates to:
  /// **'Ketik kata Sambas yang sudah terverifikasi - hasil muncul otomatis.'**
  String get jinyeLemmaPickWordIntro;

  /// Hint pencarian lemma
  ///
  /// In id, this message translates to:
  /// **'Cari kata Sambas…'**
  String get jinyeLemmaPickWordHint;

  /// Empty sebelum ketik query
  ///
  /// In id, this message translates to:
  /// **'Ketik lemma untuk mencari'**
  String get jinyeLemmaPickWordEmptyHint;

  /// Hasil search kosong
  ///
  /// In id, this message translates to:
  /// **'Tidak ada kata terverifikasi yang cocok'**
  String get jinyeLemmaPickWordNoResult;

  /// Jumlah hasil cari lemma di sheet Jinye
  ///
  /// In id, this message translates to:
  /// **'{count} hasil'**
  String jinyeLemmaPickWordCount(int count);

  /// Toast sukses buat lemma link
  ///
  /// In id, this message translates to:
  /// **'Lemma ditautkan'**
  String get jinyeLemmaLinkSuccess;

  /// Error buat lemma link
  ///
  /// In id, this message translates to:
  /// **'Gagal menautkan lemma'**
  String get jinyeLemmaLinkFailed;

  /// Aksi buka detail kata dari span
  ///
  /// In id, this message translates to:
  /// **'Buka arti'**
  String get jinyeLemmaOpenWord;

  /// Aksi usul koreksi lemma
  ///
  /// In id, this message translates to:
  /// **'Usulkan koreksi'**
  String get jinyeLemmaProposeCorrection;

  /// Aksi hapus lemma link
  ///
  /// In id, this message translates to:
  /// **'Hapus tautan'**
  String get jinyeLemmaDeleteLink;

  /// Verifikator approve koreksi
  ///
  /// In id, this message translates to:
  /// **'Setujui koreksi'**
  String get jinyeLemmaApproveCorrection;

  /// Verifikator reject koreksi
  ///
  /// In id, this message translates to:
  /// **'Tolak koreksi'**
  String get jinyeLemmaRejectCorrection;

  /// Status pending_correction
  ///
  /// In id, this message translates to:
  /// **'Koreksi menunggu tinjauan'**
  String get jinyeLemmaPendingCorrection;

  /// Toast sukses propose
  ///
  /// In id, this message translates to:
  /// **'Usulan koreksi terkirim'**
  String get jinyeLemmaCorrectionSuccess;

  /// Error propose koreksi
  ///
  /// In id, this message translates to:
  /// **'Gagal mengusulkan koreksi'**
  String get jinyeLemmaCorrectionFailed;

  /// Toast sukses resolve
  ///
  /// In id, this message translates to:
  /// **'Koreksi diproses'**
  String get jinyeLemmaResolveSuccess;

  /// Error resolve koreksi
  ///
  /// In id, this message translates to:
  /// **'Gagal memproses koreksi'**
  String get jinyeLemmaResolveFailed;

  /// Toast sukses hapus link
  ///
  /// In id, this message translates to:
  /// **'Tautan lemma dihapus'**
  String get jinyeLemmaDeleteSuccess;

  /// Error hapus lemma link
  ///
  /// In id, this message translates to:
  /// **'Gagal menghapus tautan'**
  String get jinyeLemmaDeleteFailed;

  /// Label arah makna di sheet tap kata Jinye
  ///
  /// In id, this message translates to:
  /// **'Arti (Sambas → Indonesia)'**
  String get jinyeWordMeaningLookupLabel;

  /// Empty state sheet makna kata di Jinye
  ///
  /// In id, this message translates to:
  /// **'Belum ada di kamus'**
  String get jinyeWordMeaningEmpty;

  /// Error load makna di sheet tap kata Jinye
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat makna'**
  String get jinyeWordMeaningLoadFailed;

  /// CTA tautkan span kata Jinye ke lemma kamus
  ///
  /// In id, this message translates to:
  /// **'Hubungkan ke lemma'**
  String get jinyeWordMeaningLinkAction;

  /// CTA buka detail lemma dari span yang sudah tertaut
  ///
  /// In id, this message translates to:
  /// **'Buka lemma'**
  String get jinyeWordMeaningOpenLemma;

  /// Toast guest saat usul/hubungkan lemma dari sheet tap kata Jinye
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk mengusulkan atau menghubungkan lemma'**
  String get jinyeWordMeaningLoginFirst;

  /// CTA owner promote Jinye ke contoh
  ///
  /// In id, this message translates to:
  /// **'Jadikan contoh lemma'**
  String get jinyePromoteExampleAction;

  /// Pilihan promote + audio
  ///
  /// In id, this message translates to:
  /// **'Sertakan rekaman suara'**
  String get jinyePromoteWithAudio;

  /// Pilihan promote tanpa audio
  ///
  /// In id, this message translates to:
  /// **'Teks saja'**
  String get jinyePromoteTextOnly;

  /// Toast sukses promote example
  ///
  /// In id, this message translates to:
  /// **'Usulan contoh terkirim'**
  String get jinyePromoteSuccess;

  /// Error promote example
  ///
  /// In id, this message translates to:
  /// **'Gagal mengajukan jadi contoh'**
  String get jinyePromoteFailed;

  /// CTA promote foto Jinye jadi foto lemma
  ///
  /// In id, this message translates to:
  /// **'Jadikan foto lemma'**
  String get jinyePromoteImageAction;

  /// Judul sheet pilih foto Jinye untuk jadi foto lemma
  ///
  /// In id, this message translates to:
  /// **'Pilih foto'**
  String get jinyePromoteImagePickTitle;

  /// Tombol lanjut setelah pilih foto Jinye
  ///
  /// In id, this message translates to:
  /// **'Lanjut pilih lemma'**
  String get jinyePromoteImagePickConfirm;

  /// Toast promote foto oleh user biasa (pending review)
  ///
  /// In id, this message translates to:
  /// **'Foto terkirim, menunggu dicek verifikator ya'**
  String get jinyePromoteImagePending;

  /// Toast promote foto oleh verifikator (langsung tayang)
  ///
  /// In id, this message translates to:
  /// **'Foto sudah jadi foto lemma'**
  String get jinyePromoteImageDone;

  /// Error promote foto
  ///
  /// In id, this message translates to:
  /// **'Gagal mengajukan jadi foto lemma'**
  String get jinyePromoteImageFailed;

  /// Label atribusi foto lemma hasil promote Jinye
  ///
  /// In id, this message translates to:
  /// **'Foto dari Jinye'**
  String get jinyePromoteImageSourceLabel;

  /// CTA usul terjemahan Jinye
  ///
  /// In id, this message translates to:
  /// **'Usul terjemahan'**
  String get jinyeTranslateAction;

  /// Judul sheet terjemahan Jinye
  ///
  /// In id, this message translates to:
  /// **'Terjemahan Indonesia'**
  String get jinyeTranslateTitle;

  /// Hint field terjemahan Jinye
  ///
  /// In id, this message translates to:
  /// **'Tulis arti dalam bahasa Indonesia…'**
  String get jinyeTranslateHint;

  /// CTA submit terjemahan Jinye
  ///
  /// In id, this message translates to:
  /// **'Kirim usulan'**
  String get jinyeTranslateSubmit;

  /// Toast sukses terjemahan
  ///
  /// In id, this message translates to:
  /// **'Usulan terjemahan terkirim'**
  String get jinyeTranslateSuccess;

  /// Error terjemahan Jinye
  ///
  /// In id, this message translates to:
  /// **'Gagal mengusulkan terjemahan'**
  String get jinyeTranslateFailed;

  /// Menu verifikator buka antrian terjemahan Jinye
  ///
  /// In id, this message translates to:
  /// **'Tinjau usulan terjemahan'**
  String get jinyeTranslateReviewAction;

  /// Judul halaman antrian terjemahan Jinye
  ///
  /// In id, this message translates to:
  /// **'Usulan terjemahan'**
  String get jinyeTranslateReviewTitle;

  /// Empty state antrian terjemahan
  ///
  /// In id, this message translates to:
  /// **'Belum ada usulan di filter ini'**
  String get jinyeTranslateReviewEmpty;

  /// Error load antrian terjemahan
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat usulan terjemahan'**
  String get jinyeTranslateReviewLoadFailed;

  /// Fallback label bila snapshot sumber kosong
  ///
  /// In id, this message translates to:
  /// **'Jinye {id}'**
  String jinyeTranslateReviewSourceId(String id);

  /// Label snapshot teks asli di review terjemahan
  ///
  /// In id, this message translates to:
  /// **'Teks sumber'**
  String get jinyeTranslateReviewSourceLabel;

  /// Label teks terjemahan di review
  ///
  /// In id, this message translates to:
  /// **'Terjemahan'**
  String get jinyeTranslateReviewBodyLabel;

  /// Judul section pending di detail Jinye (verifikator)
  ///
  /// In id, this message translates to:
  /// **'Menunggu tinjauan'**
  String get jinyeTranslatePendingSection;

  /// CTA approve usulan terjemahan
  ///
  /// In id, this message translates to:
  /// **'Terima'**
  String get jinyeTranslateApproveAction;

  /// CTA reject usulan terjemahan
  ///
  /// In id, this message translates to:
  /// **'Tolak'**
  String get jinyeTranslateRejectAction;

  /// Toast sukses approve terjemahan
  ///
  /// In id, this message translates to:
  /// **'Terjemahan diterima'**
  String get jinyeTranslateResolveApproved;

  /// Toast sukses reject terjemahan
  ///
  /// In id, this message translates to:
  /// **'Terjemahan ditolak'**
  String get jinyeTranslateResolveRejected;

  /// Error resolve terjemahan
  ///
  /// In id, this message translates to:
  /// **'Gagal memproses terjemahan'**
  String get jinyeTranslateResolveFailed;

  /// No description provided for @jinyeTranslateStatusPending.
  ///
  /// In id, this message translates to:
  /// **'Menunggu'**
  String get jinyeTranslateStatusPending;

  /// No description provided for @jinyeTranslateStatusAccepted.
  ///
  /// In id, this message translates to:
  /// **'Diterima'**
  String get jinyeTranslateStatusAccepted;

  /// No description provided for @jinyeTranslateStatusRejected.
  ///
  /// In id, this message translates to:
  /// **'Ditolak'**
  String get jinyeTranslateStatusRejected;

  /// CTA owner edit body Jinye
  ///
  /// In id, this message translates to:
  /// **'Sunting'**
  String get jinyeEditAction;

  /// Judul sheet edit Jinye
  ///
  /// In id, this message translates to:
  /// **'Sunting Jinye'**
  String get jinyeEditTitle;

  /// CTA simpan edit Jinye
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get jinyeEditSave;

  /// Toast sukses edit Jinye
  ///
  /// In id, this message translates to:
  /// **'Jinye diperbarui'**
  String get jinyeEditSuccess;

  /// Error edit Jinye
  ///
  /// In id, this message translates to:
  /// **'Gagal menyunting Jinye'**
  String get jinyeEditFailed;

  /// Judul sheet riwayat edit Jinye
  ///
  /// In id, this message translates to:
  /// **'Riwayat sunting'**
  String get jinyeEditHistoryTitle;

  /// Error load edit history Jinye
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat riwayat sunting'**
  String get jinyeEditHistoryFailed;

  /// CTA repost polos Jinye
  ///
  /// In id, this message translates to:
  /// **'Bagikan ulang'**
  String get jinyeRepostAction;

  /// CTA unrepost Jinye
  ///
  /// In id, this message translates to:
  /// **'Batalkan bagikan ulang'**
  String get jinyeUnrepostAction;

  /// Toast sukses repost
  ///
  /// In id, this message translates to:
  /// **'Jinye dibagikan ulang'**
  String get jinyeRepostSuccess;

  /// Toast sukses unrepost
  ///
  /// In id, this message translates to:
  /// **'Bagikan ulang dibatalkan'**
  String get jinyeUnrepostSuccess;

  /// Error repost/unrepost Jinye
  ///
  /// In id, this message translates to:
  /// **'Gagal membagikan ulang'**
  String get jinyeRepostFailed;

  /// CTA quote-repost Jinye
  ///
  /// In id, this message translates to:
  /// **'Kutip'**
  String get jinyeQuoteAction;

  /// Judul sheet quote Jinye
  ///
  /// In id, this message translates to:
  /// **'Kutip Jinye'**
  String get jinyeQuoteTitle;

  /// Hint field quote Jinye
  ///
  /// In id, this message translates to:
  /// **'Tulis kutipanmu…'**
  String get jinyeQuoteHint;

  /// CTA submit quote Jinye
  ///
  /// In id, this message translates to:
  /// **'Kirim kutipan'**
  String get jinyeQuoteSubmit;

  /// Toast sukses quote
  ///
  /// In id, this message translates to:
  /// **'Kutipan terkirim'**
  String get jinyeQuoteSuccess;

  /// Error quote Jinye
  ///
  /// In id, this message translates to:
  /// **'Gagal mengutip Jinye'**
  String get jinyeQuoteFailed;

  /// Label kartu repost polos
  ///
  /// In id, this message translates to:
  /// **'Membagikan ulang'**
  String get jinyeRepostLabel;

  /// CTA buka original dari repost/quote
  ///
  /// In id, this message translates to:
  /// **'Buka Jinye asli'**
  String get jinyeOpenOriginal;

  /// Section title di detail lemma
  ///
  /// In id, this message translates to:
  /// **'Dipakai di Jinye'**
  String get jinyeUsedInWordTitle;

  /// Chip compact attach voice Jinye
  ///
  /// In id, this message translates to:
  /// **'Suara'**
  String get jinyeCreateChipAudio;

  /// Chip voice sudah terrekam
  ///
  /// In id, this message translates to:
  /// **'Suara · {seconds} dtk'**
  String jinyeCreateChipAudioReady(int seconds);

  /// Chip compact attach foto Jinye
  ///
  /// In id, this message translates to:
  /// **'Foto'**
  String get jinyeCreateChipPhoto;

  /// Chip foto dengan jumlah slot
  ///
  /// In id, this message translates to:
  /// **'Foto · {count}'**
  String jinyeCreateChipPhotoCount(int count);

  /// No description provided for @eventAllPhotos.
  ///
  /// In id, this message translates to:
  /// **'Lihat semua foto & unggah'**
  String get eventAllPhotos;

  /// Label tile alamat di detail acara
  ///
  /// In id, this message translates to:
  /// **'Alamat'**
  String get eventDetailAddressLabel;

  /// Label tile penyelenggara di detail acara
  ///
  /// In id, this message translates to:
  /// **'Penyelenggara'**
  String get eventDetailOrganizerLabel;

  /// CTA tandai kehadiran sebelum tanggal acara
  ///
  /// In id, this message translates to:
  /// **'Berencana hadir'**
  String get eventGoingActionPlan;

  /// CTA batal rencana hadir sebelum tanggal acara
  ///
  /// In id, this message translates to:
  /// **'Batal rencana'**
  String get eventGoingCancelPlan;

  /// Jumlah orang yang berencana hadir sebelum tanggal acara
  ///
  /// In id, this message translates to:
  /// **'{count} orang berencana hadir'**
  String eventGoingCountPlan(int count);

  /// CTA tandai hadir pada hari acara dan sesudahnya
  ///
  /// In id, this message translates to:
  /// **'Hadir'**
  String get eventGoingActionAttend;

  /// CTA batal hadir pada hari acara dan sesudahnya
  ///
  /// In id, this message translates to:
  /// **'Batal hadir'**
  String get eventGoingCancelAttend;

  /// Jumlah orang hadir pada hari acara dan sesudahnya
  ///
  /// In id, this message translates to:
  /// **'{count} orang hadir'**
  String eventGoingCountAttend(int count);

  /// CTA tandai pernah singgah di wisata
  ///
  /// In id, this message translates to:
  /// **'Pernah singgah'**
  String get placeVisitAction;

  /// CTA batalkan tandai pernah singgah
  ///
  /// In id, this message translates to:
  /// **'Batal singgah'**
  String get placeVisitCancel;

  /// No description provided for @placeVisitCount.
  ///
  /// In id, this message translates to:
  /// **'{count} orang pernah singgah'**
  String placeVisitCount(int count);

  /// CTA tandai pernah bertransaksi di usaha
  ///
  /// In id, this message translates to:
  /// **'Pernah bertransaksi'**
  String get usahaVisitAction;

  /// CTA batalkan tandai pernah bertransaksi
  ///
  /// In id, this message translates to:
  /// **'Batal transaksi'**
  String get usahaVisitCancel;

  /// No description provided for @usahaVisitCount.
  ///
  /// In id, this message translates to:
  /// **'{count} orang pernah bertransaksi'**
  String usahaVisitCount(int count);

  /// No description provided for @placeCommentsTitle.
  ///
  /// In id, this message translates to:
  /// **'Komentar'**
  String get placeCommentsTitle;

  /// No description provided for @placeCommentsEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada komentar. Jadi yang pertama ya.'**
  String get placeCommentsEmpty;

  /// No description provided for @placeCommentHint.
  ///
  /// In id, this message translates to:
  /// **'Tulis komentar tentang tempat ini'**
  String get placeCommentHint;

  /// No description provided for @usahaCommentsTitle.
  ///
  /// In id, this message translates to:
  /// **'Komentar'**
  String get usahaCommentsTitle;

  /// No description provided for @usahaCommentsEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada komentar. Jadi yang pertama ya.'**
  String get usahaCommentsEmpty;

  /// No description provided for @usahaCommentHint.
  ///
  /// In id, this message translates to:
  /// **'Tulis komentar tentang usaha ini'**
  String get usahaCommentHint;

  /// No description provided for @cuisineCommentsTitle.
  ///
  /// In id, this message translates to:
  /// **'Komentar'**
  String get cuisineCommentsTitle;

  /// No description provided for @cuisineCommentsEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada komentar. Jadi yang pertama ya.'**
  String get cuisineCommentsEmpty;

  /// No description provided for @cuisineCommentHint.
  ///
  /// In id, this message translates to:
  /// **'Tulis komentar tentang kuliner ini'**
  String get cuisineCommentHint;

  /// No description provided for @eventCommentsTitle.
  ///
  /// In id, this message translates to:
  /// **'Komentar'**
  String get eventCommentsTitle;

  /// No description provided for @eventCommentsEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada komentar. Jadi yang pertama ya.'**
  String get eventCommentsEmpty;

  /// No description provided for @eventCommentHint.
  ///
  /// In id, this message translates to:
  /// **'Tulis komentar tentang acara ini'**
  String get eventCommentHint;

  /// No description provided for @karyaCommentsTitle.
  ///
  /// In id, this message translates to:
  /// **'Komentar'**
  String get karyaCommentsTitle;

  /// No description provided for @karyaCommentsEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada komentar. Jadi yang pertama ya.'**
  String get karyaCommentsEmpty;

  /// No description provided for @karyaCommentHint.
  ///
  /// In id, this message translates to:
  /// **'Tulis komentar'**
  String get karyaCommentHint;

  /// Judul sheet komentar foto (#387)
  ///
  /// In id, this message translates to:
  /// **'Komentar foto'**
  String get photoCommentsTitle;

  /// No description provided for @photoCommentsEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada komentar di foto ini. Jadi yang pertama ya.'**
  String get photoCommentsEmpty;

  /// No description provided for @photoCommentHint.
  ///
  /// In id, this message translates to:
  /// **'Tulis komentar tentang foto ini'**
  String get photoCommentHint;

  /// Label aksesibilitas tombol komentar di pratinjau foto
  ///
  /// In id, this message translates to:
  /// **'Buka komentar foto'**
  String get photoCommentsOpen;

  /// Teks tombol komentar di pratinjau foto saat belum ada komentar
  ///
  /// In id, this message translates to:
  /// **'Komentari'**
  String get photoCommentsAction;

  /// Teks tombol komentar di pratinjau foto saat sudah ada komentar
  ///
  /// In id, this message translates to:
  /// **'{count} komentar'**
  String photoCommentsCount(String count);

  /// Judul sheet login sebelum menyukai foto
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu ya'**
  String get photoLoveLoginTitle;

  /// Isi sheet login sebelum menyukai foto
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk menyukai foto ini.'**
  String get photoLoveLoginBody;

  /// Toast gagal toggle suka foto
  ///
  /// In id, this message translates to:
  /// **'Gagal memperbarui suka. Coba lagi ya.'**
  String get photoLoveToggleFailed;

  /// Teks tombol suka di pratinjau foto saat belum ada suka
  ///
  /// In id, this message translates to:
  /// **'Suka'**
  String get photoLoveAction;

  /// Teks tombol suka di pratinjau foto saat sudah ada suka
  ///
  /// In id, this message translates to:
  /// **'{count} suka'**
  String photoLoveCount(String count);

  /// Semantics tombol suka di pratinjau foto
  ///
  /// In id, this message translates to:
  /// **'Suka foto: {count}, kamu menyukai: {loved}'**
  String photoLoveSemantics(String count, String loved);

  /// No description provided for @eventMorePhotos.
  ///
  /// In id, this message translates to:
  /// **'Lihat lainnya ({count} foto)'**
  String eventMorePhotos(int count);

  /// No description provided for @eventPhotoSection.
  ///
  /// In id, this message translates to:
  /// **'Foto'**
  String get eventPhotoSection;

  /// No description provided for @eventPhotoUploadFailed.
  ///
  /// In id, this message translates to:
  /// **'Unggah foto gagal. Coba lagi.'**
  String get eventPhotoUploadFailed;

  /// No description provided for @eventPhotosAddTitle.
  ///
  /// In id, this message translates to:
  /// **'Tambah Foto Acara'**
  String get eventPhotosAddTitle;

  /// No description provided for @eventPhotosEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada foto untuk acara ini.'**
  String get eventPhotosEmpty;

  /// Info batas jumlah foto per submit galeri acara
  ///
  /// In id, this message translates to:
  /// **'Maksimal {count} foto per kiriman.'**
  String eventPhotosMaxInfo(int count);

  /// No description provided for @eventPhotosSubmit.
  ///
  /// In id, this message translates to:
  /// **'Kirim'**
  String get eventPhotosSubmit;

  /// No description provided for @eventPhotosSubmitting.
  ///
  /// In id, this message translates to:
  /// **'Mengirim...'**
  String get eventPhotosSubmitting;

  /// No description provided for @eventPhotosTitle.
  ///
  /// In id, this message translates to:
  /// **'Foto Acara'**
  String get eventPhotosTitle;

  /// No description provided for @eventPhotosUpload.
  ///
  /// In id, this message translates to:
  /// **'Unggah foto'**
  String get eventPhotosUpload;

  /// Placeholder field pencarian daftar layanan publik
  ///
  /// In id, this message translates to:
  /// **'Cari nama layanan atau kecamatan'**
  String get layananSearchPlaceholder;

  /// No description provided for @eventPhotosSuccess.
  ///
  /// In id, this message translates to:
  /// **'Foto acara berhasil ditambahkan.'**
  String get eventPhotosSuccess;

  /// Judul header hub Diskusi (tab Ruang Diskusi + Chat)
  ///
  /// In id, this message translates to:
  /// **'Diskusi'**
  String get discussionHubTitle;

  /// Label tab feed ruang diskusi
  ///
  /// In id, this message translates to:
  /// **'Ruang Diskusi'**
  String get discussionTabRooms;

  /// Label tab chat publik
  ///
  /// In id, this message translates to:
  /// **'Chat'**
  String get discussionTabChat;

  /// Tab Chat dengan jumlah orang presence; (count) hanya jika > 0
  ///
  /// In id, this message translates to:
  /// **'Chat ({count})'**
  String discussionTabChatWithCount(int count);

  /// No description provided for @chatLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat chat'**
  String get chatLoadFailed;

  /// No description provided for @chatRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get chatRetry;

  /// No description provided for @chatEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada pesan'**
  String get chatEmpty;

  /// No description provided for @chatEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Jadi yang pertama menyapa warga di sini.'**
  String get chatEmptyBody;

  /// Penghitung karakter composer chat
  ///
  /// In id, this message translates to:
  /// **'{current}/{max}'**
  String chatComposerCharCount(int current, int max);

  /// No description provided for @chatComposerHint.
  ///
  /// In id, this message translates to:
  /// **'Tulis pesan…'**
  String get chatComposerHint;

  /// No description provided for @chatSend.
  ///
  /// In id, this message translates to:
  /// **'Kirim'**
  String get chatSend;

  /// Judul alert peringatan chat publik tanpa enkripsi
  ///
  /// In id, this message translates to:
  /// **'Peringatan Privasi'**
  String get chatPrivacyWarningTitle;

  /// Isi alert peringatan chat publik tanpa enkripsi
  ///
  /// In id, this message translates to:
  /// **'Ruang chat ini bersifat publik dan tidak dilengkapi enkripsi atau pengamanan khusus. Pastikan kamu tidak mengirimkan informasi pribadi, data sensitif, atau informasi penting lainnya.'**
  String get chatPrivacyWarningBody;

  /// Semantics tombol tutup alert privasi chat
  ///
  /// In id, this message translates to:
  /// **'Tutup peringatan privasi'**
  String get chatPrivacyWarningDismiss;

  /// Satu baris peringatan chat publik. Ketuk untuk baca teks lengkap.
  ///
  /// In id, this message translates to:
  /// **'Chat ini publik. Jangan kirim data pribadi.'**
  String get chatPrivacyWarningHint;

  /// No description provided for @chatLoginToSend.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk ikut chat ya.'**
  String get chatLoginToSend;

  /// No description provided for @chatTombstone.
  ///
  /// In id, this message translates to:
  /// **'Pesan dihapus'**
  String get chatTombstone;

  /// Label kecil di bubble teks yang sudah diedit
  ///
  /// In id, this message translates to:
  /// **'disunting'**
  String get chatEdited;

  /// Semantics tombol kecil loncat ke bawah chat saat scroll naik
  ///
  /// In id, this message translates to:
  /// **'Ke pesan terakhir'**
  String get chatScrollToLatest;

  /// Judul sheet pencarian chat publik
  ///
  /// In id, this message translates to:
  /// **'Cari pesan'**
  String get chatSearchTitle;

  /// Hint field pencarian chat
  ///
  /// In id, this message translates to:
  /// **'Ketik minimal 2 huruf…'**
  String get chatSearchHint;

  /// Empty state sebelum user mengetik query search chat
  ///
  /// In id, this message translates to:
  /// **'Cari teks di chat publik. Minimal 2 huruf.'**
  String get chatSearchPrompt;

  /// Empty state hasil search chat kosong
  ///
  /// In id, this message translates to:
  /// **'Tidak ada pesan yang cocok.'**
  String get chatSearchEmpty;

  /// Tombol halaman berikutnya hasil search chat
  ///
  /// In id, this message translates to:
  /// **'Muat lagi'**
  String get chatSearchLoadMore;

  /// Semantics tombol buka sheet search di header chat
  ///
  /// In id, this message translates to:
  /// **'Cari pesan chat'**
  String get chatSearchAction;

  /// Toast gagal jump ke pesan dari hasil search
  ///
  /// In id, this message translates to:
  /// **'Pesan itu tidak bisa dibuka sekarang. Coba lagi ya.'**
  String get chatSearchJumpFailed;

  /// Chip loncat ke pesan baru saat scroll naik
  ///
  /// In id, this message translates to:
  /// **'{count} chat baru'**
  String chatNewMessages(int count);

  /// Pita reply di atas composer
  ///
  /// In id, this message translates to:
  /// **'Membalas @{username}'**
  String chatReplyBar(String username);

  /// No description provided for @chatReplyCancelSemantics.
  ///
  /// In id, this message translates to:
  /// **'Batalkan balasan'**
  String get chatReplyCancelSemantics;

  /// Semantics ketuk quote reply untuk loncat ke pesan asal
  ///
  /// In id, this message translates to:
  /// **'Lihat pesan yang dibalas'**
  String get chatReplyJumpSemantics;

  /// Toast saat pesan yang dibalas belum termuat di list chat
  ///
  /// In id, this message translates to:
  /// **'Pesan itu belum ada di daftar. Gulir ke atas dulu.'**
  String get chatReplyTargetMissing;

  /// No description provided for @chatDeleteConfirmTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus pesan?'**
  String get chatDeleteConfirmTitle;

  /// No description provided for @chatDeleteConfirmBody.
  ///
  /// In id, this message translates to:
  /// **'Pesan akan diganti jadi \"Pesan dihapus\".'**
  String get chatDeleteConfirmBody;

  /// No description provided for @chatDeleteAction.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get chatDeleteAction;

  /// No description provided for @chatDeleteFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menghapus pesan'**
  String get chatDeleteFailed;

  /// No description provided for @chatLongPressEdit.
  ///
  /// In id, this message translates to:
  /// **'Sunting'**
  String get chatLongPressEdit;

  /// No description provided for @chatLongPressEditHistory.
  ///
  /// In id, this message translates to:
  /// **'Riwayat suntingan'**
  String get chatLongPressEditHistory;

  /// No description provided for @chatEditBarTitle.
  ///
  /// In id, this message translates to:
  /// **'Menyunting pesan'**
  String get chatEditBarTitle;

  /// No description provided for @chatEditCancelSemantics.
  ///
  /// In id, this message translates to:
  /// **'Batalkan sunting'**
  String get chatEditCancelSemantics;

  /// No description provided for @chatEditSave.
  ///
  /// In id, this message translates to:
  /// **'Simpan perubahan'**
  String get chatEditSave;

  /// No description provided for @chatEditSaved.
  ///
  /// In id, this message translates to:
  /// **'Pesan disunting'**
  String get chatEditSaved;

  /// No description provided for @chatEditFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyunting pesan'**
  String get chatEditFailed;

  /// No description provided for @chatEditHistoryTitle.
  ///
  /// In id, this message translates to:
  /// **'Riwayat suntingan'**
  String get chatEditHistoryTitle;

  /// No description provided for @chatEditHistoryFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat riwayat suntingan'**
  String get chatEditHistoryFailed;

  /// No description provided for @chatSendFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengirim pesan'**
  String get chatSendFailed;

  /// No description provided for @chatVoiceSendFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengirim voice note'**
  String get chatVoiceSendFailed;

  /// No description provided for @chatRecordSheetTitle.
  ///
  /// In id, this message translates to:
  /// **'Rekam voice note'**
  String get chatRecordSheetTitle;

  /// No description provided for @chatRecordSheetSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Maksimal 60 detik.'**
  String get chatRecordSheetSubtitle;

  /// No description provided for @chatRecordSheetSubmit.
  ///
  /// In id, this message translates to:
  /// **'Kirim voice note'**
  String get chatRecordSheetSubmit;

  /// No description provided for @chatStickerSheetTitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih stiker'**
  String get chatStickerSheetTitle;

  /// No description provided for @chatStickerSemantics.
  ///
  /// In id, this message translates to:
  /// **'Stiker'**
  String get chatStickerSemantics;

  /// Tab picker stiker: semua kategori
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get stickerTabAll;

  /// Hint field pencarian di sheet stiker (by id slug)
  ///
  /// In id, this message translates to:
  /// **'Cari id stiker'**
  String get stickerSearchHint;

  /// Empty state picker stiker saat filter/search kosong
  ///
  /// In id, this message translates to:
  /// **'Tidak ada stiker yang cocok'**
  String get stickerSearchEmpty;

  /// No description provided for @chatMicSemantics.
  ///
  /// In id, this message translates to:
  /// **'Rekam suara'**
  String get chatMicSemantics;

  /// No description provided for @chatSending.
  ///
  /// In id, this message translates to:
  /// **'Mengirim…'**
  String get chatSending;

  /// No description provided for @chatReplySnippetSticker.
  ///
  /// In id, this message translates to:
  /// **'[stiker]'**
  String get chatReplySnippetSticker;

  /// No description provided for @chatReplySnippetVoice.
  ///
  /// In id, this message translates to:
  /// **'[voice note]'**
  String get chatReplySnippetVoice;

  /// Cuplikan reply untuk pesan system (voice join/leave)
  ///
  /// In id, this message translates to:
  /// **'[sistem]'**
  String get chatReplySnippetSystem;

  /// No description provided for @chatLongPressReply.
  ///
  /// In id, this message translates to:
  /// **'Balas'**
  String get chatLongPressReply;

  /// No description provided for @chatLongPressDelete.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get chatLongPressDelete;

  /// Aksi long-press salin isi pesan chat
  ///
  /// In id, this message translates to:
  /// **'Salin'**
  String get chatLongPressCopy;

  /// Toast setelah teks pesan chat disalin
  ///
  /// In id, this message translates to:
  /// **'Pesan disalin'**
  String get chatMessageCopied;

  /// Toast guest saat react di chat publik
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk bereaksi'**
  String get chatReactionLoginFirst;

  /// Toast gagal PUT/DELETE reaksi chat
  ///
  /// In id, this message translates to:
  /// **'Reaksi belum tersimpan, coba lagi'**
  String get chatReactionFailed;

  /// No description provided for @chatConnectionFailed.
  ///
  /// In id, this message translates to:
  /// **'Koneksi terputus. Coba lagi ya.'**
  String get chatConnectionFailed;

  /// No description provided for @chatServerTimeout.
  ///
  /// In id, this message translates to:
  /// **'Server lambat merespons. Coba lagi ya.'**
  String get chatServerTimeout;

  /// No description provided for @settingsGroupExperiments.
  ///
  /// In id, this message translates to:
  /// **'Eksperimen'**
  String get settingsGroupExperiments;

  /// Toggle opt-in LiveKit voice room di Pengaturan
  ///
  /// In id, this message translates to:
  /// **'Voice room'**
  String get settingsVoiceRoomOptIn;

  /// No description provided for @settingsVoiceRoomOptInSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Gabung obrolan suara di tab Chat (experimental).'**
  String get settingsVoiceRoomOptInSubtitle;

  /// Strip voice: pengamat chat lihat jumlah peserta
  ///
  /// In id, this message translates to:
  /// **'{count} orang di voice room'**
  String voiceStripWatching(int count);

  /// Semantik geser balas chat
  ///
  /// In id, this message translates to:
  /// **'Geser untuk membalas'**
  String get chatSwipeReplyHint;

  /// Label jenis aktivitas ping chat
  ///
  /// In id, this message translates to:
  /// **'Chat publik'**
  String get feedKindChat;

  /// CTA feed menuju chat publik
  ///
  /// In id, this message translates to:
  /// **'Buka chat'**
  String get feedCtaChat;

  /// No description provided for @voiceStripTitle.
  ///
  /// In id, this message translates to:
  /// **'Voice room'**
  String get voiceStripTitle;

  /// No description provided for @voiceStripOptInHint.
  ///
  /// In id, this message translates to:
  /// **'Voice room tersedia. Aktifkan di Pengaturan dulu.'**
  String get voiceStripOptInHint;

  /// No description provided for @voiceStripOpenSettings.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get voiceStripOpenSettings;

  /// Jumlah peserta voice room saat terhubung
  ///
  /// In id, this message translates to:
  /// **'{count} di room'**
  String voiceStripInRoom(int count);

  /// Indikator strip: remote sedang bicara
  ///
  /// In id, this message translates to:
  /// **'Suara: {name}'**
  String voiceStripHearing(String name);

  /// Semantics/indikator mic lokal sedang mengirim suara
  ///
  /// In id, this message translates to:
  /// **'Mic mengirim'**
  String get voiceStripMicSending;

  /// Semantics ikon strip saat remote bicara
  ///
  /// In id, this message translates to:
  /// **'Ada suara masuk'**
  String get voiceStripIncomingHint;

  /// No description provided for @voiceJoin.
  ///
  /// In id, this message translates to:
  /// **'Gabung'**
  String get voiceJoin;

  /// No description provided for @voiceJoining.
  ///
  /// In id, this message translates to:
  /// **'Menghubungkan…'**
  String get voiceJoining;

  /// No description provided for @voiceLeave.
  ///
  /// In id, this message translates to:
  /// **'Keluar'**
  String get voiceLeave;

  /// No description provided for @voiceMute.
  ///
  /// In id, this message translates to:
  /// **'Bisukan'**
  String get voiceMute;

  /// No description provided for @voiceUnmute.
  ///
  /// In id, this message translates to:
  /// **'Bunyikan'**
  String get voiceUnmute;

  /// No description provided for @voiceJoinFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal masuk voice room'**
  String get voiceJoinFailed;

  /// No description provided for @voiceRoomDisabled.
  ///
  /// In id, this message translates to:
  /// **'Voice room sedang dimatikan.'**
  String get voiceRoomDisabled;

  /// No description provided for @voiceUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Voice room belum siap. Coba lagi nanti ya.'**
  String get voiceUnavailable;

  /// No description provided for @voiceMicDenied.
  ///
  /// In id, this message translates to:
  /// **'Izin mikrofon dibutuhkan untuk voice room.'**
  String get voiceMicDenied;

  /// Sheet error saat mute/unmute LiveKit gagal
  ///
  /// In id, this message translates to:
  /// **'Mic tidak bisa diubah. Coba lagi sebentar ya.'**
  String get voiceMuteToggleFailed;

  /// Subtitle mini bar voice room di atas bottom nav
  ///
  /// In id, this message translates to:
  /// **'Ketuk untuk buka Chat'**
  String get voiceMiniBarOpenChat;

  /// Judul sheet daftar peserta voice room
  ///
  /// In id, this message translates to:
  /// **'Peserta voice ({count})'**
  String voiceParticipantsTitle(int count);

  /// No description provided for @voiceParticipantsEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada peserta di room.'**
  String get voiceParticipantsEmpty;

  /// Label peserta lokal di daftar voice
  ///
  /// In id, this message translates to:
  /// **'{name} (kamu)'**
  String voiceParticipantYou(String name);

  /// No description provided for @voiceParticipantSpeaking.
  ///
  /// In id, this message translates to:
  /// **'Sedang bicara'**
  String get voiceParticipantSpeaking;

  /// No description provided for @voiceParticipantMuted.
  ///
  /// In id, this message translates to:
  /// **'Mikrofon dimatikan'**
  String get voiceParticipantMuted;

  /// No description provided for @voiceParticipantListening.
  ///
  /// In id, this message translates to:
  /// **'Mendengarkan'**
  String get voiceParticipantListening;

  /// Aksi buka sheet daftar peserta voice
  ///
  /// In id, this message translates to:
  /// **'Lihat peserta'**
  String get voiceShowParticipants;

  /// Semantics tombol perluas strip avatar voice
  ///
  /// In id, this message translates to:
  /// **'Tampilkan semua peserta voice'**
  String get voiceStripExpand;

  /// Semantics tombol ciutkan strip avatar voice
  ///
  /// In id, this message translates to:
  /// **'Sembunyikan daftar peserta voice'**
  String get voiceStripCollapse;

  /// Semantics avatar peserta yang sedang bicara di voice room
  ///
  /// In id, this message translates to:
  /// **'{name} sedang bicara'**
  String voiceAvatarSpeaking(String name);

  /// Semantics avatar peserta yang baru masuk voice room
  ///
  /// In id, this message translates to:
  /// **'{name} baru bergabung'**
  String voiceAvatarJoined(String name);

  /// Semantics avatar peserta dengan mic mute di voice room
  ///
  /// In id, this message translates to:
  /// **'{name}, mikrofon dimatikan'**
  String voiceAvatarMuted(String name);

  /// Semantics tap avatar untuk profil publik dari voice room
  ///
  /// In id, this message translates to:
  /// **'Buka profil {name}'**
  String voiceAvatarOpenProfile(String name);

  /// Semantics chip plus N peserta di strip compact voice
  ///
  /// In id, this message translates to:
  /// **'{count} peserta lain di voice room'**
  String voiceAvatarOverflow(int count);

  /// Indikator jumlah orang yang sedang buka layar Chat
  ///
  /// In id, this message translates to:
  /// **'{count} orang di chat'**
  String chatPresenceCount(int count);

  /// Nama presence untuk pengunjung belum login di Chat
  ///
  /// In id, this message translates to:
  /// **'Tamu'**
  String get chatPresenceGuestName;

  /// Label tombol ping di baris presence chat
  ///
  /// In id, this message translates to:
  /// **'Ping'**
  String get chatPingAction;

  /// Countdown cooldown ping global (m:ss)
  ///
  /// In id, this message translates to:
  /// **'{minutes}:{seconds}'**
  String chatPingCooldown(String minutes, String seconds);

  /// Toast setelah berhasil kirim ping
  ///
  /// In id, this message translates to:
  /// **'Ping terkirim'**
  String get chatPingSent;

  /// Error saat room LiveKit sudah mencapai 15 peserta
  ///
  /// In id, this message translates to:
  /// **'Voice room penuh (maks 15 orang). Coba lagi nanti ya.'**
  String get voiceRoomFull;

  /// Error 409 VOICE_ALREADY_JOINED - seat voice terikat device lain
  ///
  /// In id, this message translates to:
  /// **'Akun ini sudah gabung voice di device lain. Keluar dulu di device itu ya.'**
  String get voiceAlreadyJoinedOtherDevice;

  /// Error setelah disconnect tak terduga (homelab mati / jaringan)
  ///
  /// In id, this message translates to:
  /// **'Koneksi voice putus. Server lagi bermasalah - coba gabung lagi nanti ya.'**
  String get voiceDisconnected;

  /// Status strip/mini bar saat LiveKit sedang reconnect
  ///
  /// In id, this message translates to:
  /// **'Menyambungkan ulang…'**
  String get voiceReconnecting;

  /// Timeout 20s saat connect ke LiveKit
  ///
  /// In id, this message translates to:
  /// **'Gagal terhubung ke voice server. Coba lagi nanti ya.'**
  String get voiceConnectTimeout;

  /// WebSocketException / upgrade gagal ke LIVEKIT_URL
  ///
  /// In id, this message translates to:
  /// **'Voice server tidak menerima koneksi WebSocket. Cek proxy/Cloudflare (Upgrade) di homelab.'**
  String get voiceWsFailed;

  /// Judul sheet saat tap ping abu-abu
  ///
  /// In id, this message translates to:
  /// **'Ping sedang cooldown'**
  String get chatPingCooldownTitle;

  /// Isi sheet cooldown ping dengan sisa waktu
  ///
  /// In id, this message translates to:
  /// **'Ping baru saja dipakai. Coba lagi dalam {clock}.'**
  String chatPingCooldownBody(String clock);

  /// Teks di bawah timer live di sheet cooldown ping
  ///
  /// In id, this message translates to:
  /// **'Ping baru saja dipakai. Tunggu timer habis, lalu coba lagi.'**
  String get chatPingCooldownSheetHint;

  /// Status di sheet saat countdown ping habis
  ///
  /// In id, this message translates to:
  /// **'Ping siap dipakai lagi'**
  String get chatPingCooldownReady;

  /// Isi sheet cooldown ping tanpa sisa waktu
  ///
  /// In id, this message translates to:
  /// **'Ping baru saja dipakai. Tunggu sebentar lalu coba lagi ya.'**
  String get chatPingCooldownBodyGeneric;

  /// SemanticsLabel ikon ping saat cooldown
  ///
  /// In id, this message translates to:
  /// **'Ping cooldown {clock}'**
  String chatPingCooldownSemantics(String clock);

  /// Aksi setelah nama di baris system join voice
  ///
  /// In id, this message translates to:
  /// **'bergabung'**
  String get chatSystemVoiceJoinAction;

  /// Aksi setelah nama di baris system leave voice
  ///
  /// In id, this message translates to:
  /// **'keluar'**
  String get chatSystemVoiceLeaveAction;

  /// Legacy/opsional; UI system line pakai ikon + nama : PING!!!
  ///
  /// In id, this message translates to:
  /// **'{name} : PING!!!'**
  String chatPingSystemLine(String name);

  /// Satu orang sedang mengetik di chat
  ///
  /// In id, this message translates to:
  /// **'{name} mengetik…'**
  String chatTypingOne(String name);

  /// Dua orang sedang mengetik di chat
  ///
  /// In id, this message translates to:
  /// **'{a} dan {b} mengetik…'**
  String chatTypingTwo(String a, String b);

  /// Tiga atau lebih orang sedang mengetik di chat
  ///
  /// In id, this message translates to:
  /// **'{count} mengetik…'**
  String chatTypingMany(int count);

  /// Lencana singkat di kartu listing usaha yang jadi sponsor
  ///
  /// In id, this message translates to:
  /// **'Sponsor'**
  String get usahaSponsorBadge;

  /// Lencana detail usaha dengan nama tingkat dukungan
  ///
  /// In id, this message translates to:
  /// **'Sponsor {tier}'**
  String usahaSponsorBadgeTier(String tier);

  /// Nama tingkat sponsor Perak
  ///
  /// In id, this message translates to:
  /// **'Perak'**
  String get usahaSponsorTierPerak;

  /// Nama tingkat sponsor Emas
  ///
  /// In id, this message translates to:
  /// **'Emas'**
  String get usahaSponsorTierEmas;

  /// Nama tingkat sponsor Intan
  ///
  /// In id, this message translates to:
  /// **'Intan'**
  String get usahaSponsorTierIntan;

  /// Nama tingkat sponsor Mustika
  ///
  /// In id, this message translates to:
  /// **'Mustika'**
  String get usahaSponsorTierMustika;

  /// Status sesi setelah vote di feed Periksa Kata (arah terlihat di indikator ↑/↓)
  ///
  /// In id, this message translates to:
  /// **'Voting kamu sudah tercatat'**
  String get periksaKataVoted;

  /// Progress Voting Warga saat net >= 0: sisa poin ke verifikasi
  ///
  /// In id, this message translates to:
  /// **'Butuh +{need} poin lagi · net {netLabel} · {unique}/{threshold} pemilih'**
  String voteTrustProgressDetailNeedUp(
    int need,
    String netLabel,
    int unique,
    int threshold,
  );

  /// Progress Voting Warga saat net < 0: sisa poin ke auto-tolak
  ///
  /// In id, this message translates to:
  /// **'Butuh -{need} poin lagi ke penolakan · net {netLabel} · {unique}/{threshold} pemilih'**
  String voteTrustProgressDetailNeedDown(
    int need,
    String netLabel,
    int unique,
    int threshold,
  );

  /// Net sudah >= ambang tapi unique voters masih kurang
  ///
  /// In id, this message translates to:
  /// **'Net sudah cukup · butuh {need} pemilih lagi ({unique}/{threshold})'**
  String voteTrustProgressDetailNeedVoters(int need, int unique, int threshold);

  /// Judul panel vote bawah di detail kata dari feed usulan / Periksa Kata
  ///
  /// In id, this message translates to:
  /// **'Bantu periksa makna kata ini'**
  String get dictCommunityVoteFooterTitle;

  /// Judul konfirmasi batal vote di riwayat Periksa Kata
  ///
  /// In id, this message translates to:
  /// **'Batalkan vote?'**
  String get periksaKataUnvoteTitle;

  /// Isi konfirmasi batal vote di riwayat Periksa Kata
  ///
  /// In id, this message translates to:
  /// **'Vote kamu akan dihapus dari riwayat pemeriksaan untuk kata ini.'**
  String get periksaKataUnvoteBody;

  /// CTA konfirmasi batal vote di riwayat Periksa Kata
  ///
  /// In id, this message translates to:
  /// **'Batalkan vote'**
  String get periksaKataUnvoteConfirm;

  /// periksaKataVoteLockedMeta
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa diubah - makna sudah selesai dicek'**
  String get periksaKataVoteLockedMeta;

  /// periksaKataVoteLockedTitle
  ///
  /// In id, this message translates to:
  /// **'Vote tidak bisa diubah'**
  String get periksaKataVoteLockedTitle;

  /// periksaKataVoteLockedBody
  ///
  /// In id, this message translates to:
  /// **'Makna ini sudah terverifikasi atau ditolak. Vote lama kamu tetap tercatat dan tidak bisa dibatalkan atau diganti.'**
  String get periksaKataVoteLockedBody;

  /// periksaKataPriorVoteMeta
  ///
  /// In id, this message translates to:
  /// **'Vote sebelumnya masih aktif - tap tombol yang sama untuk batal'**
  String get periksaKataPriorVoteMeta;

  /// periksaKataUnvoteDone
  ///
  /// In id, this message translates to:
  /// **'Vote dibatalkan'**
  String get periksaKataUnvoteDone;

  /// CTA fallback ke Periksa Kata dari detail lemma
  ///
  /// In id, this message translates to:
  /// **'Buka Periksa Kata'**
  String get dictCommunityVoteOpenPeriksa;

  /// Penjelasan fallback CTA vote di detail lemma
  ///
  /// In id, this message translates to:
  /// **'Makna menunggu tidak tampil di sini. Lanjut di Periksa Kata untuk vote.'**
  String get dictCommunityVoteNoPendingBody;

  /// Judul layar riwayat EXP dan poin mingguan
  ///
  /// In id, this message translates to:
  /// **'Riwayat EXP'**
  String get expHistoryTitle;

  /// Subjudul riwayat EXP
  ///
  /// In id, this message translates to:
  /// **'Pergerakan poin mingguan dan snapshot EXP akun.'**
  String get expHistorySubtitle;

  /// Pesan ketika belum ada data riwayat minggu selesai
  ///
  /// In id, this message translates to:
  /// **'Belum ada riwayat mingguan yang tercatat.'**
  String get expHistoryEmpty;

  /// Total poin yang didapat pada minggu tersebut
  ///
  /// In id, this message translates to:
  /// **'+{points} poin minggu ini'**
  String expHistoryWeeklyPoints(String points);

  /// Nilai EXP pada akhir minggu penutupan
  ///
  /// In id, this message translates to:
  /// **'EXP akumulasi: {xp}'**
  String expHistoryWeekEndXp(int xp);

  /// Rincian asal perolehan poin mingguan
  ///
  /// In id, this message translates to:
  /// **'+{submitted} usul · +{approved} acc · +{verif} verif'**
  String expHistoryBreakdown(int submitted, int approved, int verif);

  /// Tombol aksi membuka layar riwayat EXP dari bottom sheet level
  ///
  /// In id, this message translates to:
  /// **'Lihat Riwayat EXP'**
  String get expHistoryViewAll;

  /// Label kontak konfirmasi pesanan Baleho
  ///
  /// In id, this message translates to:
  /// **'No. HP / WhatsApp'**
  String get balehoBookPhoneLabel;

  /// Hint kontak Baleho
  ///
  /// In id, this message translates to:
  /// **'Untuk konfirmasi pembayaran'**
  String get balehoBookPhoneHint;

  /// Validasi nomor Baleho
  ///
  /// In id, this message translates to:
  /// **'Isi nomor HP/WA format internasional 62… atau 60…'**
  String get balehoValidationPhone;

  /// Tile jadwal mulai Baleho
  ///
  /// In id, this message translates to:
  /// **'Tanggal mulai tayang'**
  String get balehoStartDateLabel;

  /// Tile jadwal berakhir Baleho
  ///
  /// In id, this message translates to:
  /// **'Tanggal berakhir tayang'**
  String get balehoEndDateLabel;

  /// Ringkasan durasi setelah pilih tanggal
  ///
  /// In id, this message translates to:
  /// **'Durasi: {days} hari'**
  String balehoDurationDaysCount(int days);

  /// Hint composer komen Jinye - lemma span
  ///
  /// In id, this message translates to:
  /// **'Setelah kirim, tap kata di komentar untuk tautkan ke kamus.'**
  String get jinyeCommentLemmaHint;

  /// Hint balasan diskusi - lemma span
  ///
  /// In id, this message translates to:
  /// **'Tap kata di balasan untuk tautkan ke kamus.'**
  String get discussionReplyLemmaHint;

  /// Chip filter komunitas: semua kategori
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get communityCategoryAll;

  /// Chip filter komunitas kategori seni
  ///
  /// In id, this message translates to:
  /// **'Seni & Budaya'**
  String get communityCategorySeni;

  /// Chip filter komunitas kategori bahasa
  ///
  /// In id, this message translates to:
  /// **'Bahasa'**
  String get communityCategoryBahasa;

  /// Chip filter komunitas kategori pendidikan
  ///
  /// In id, this message translates to:
  /// **'Pendidikan'**
  String get communityCategoryPendidikan;

  /// Chip filter komunitas kategori usaha mikro
  ///
  /// In id, this message translates to:
  /// **'UKM'**
  String get communityCategoryUkm;

  /// Chip filter komunitas kategori lainnya
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get communityCategoryLain;

  /// Hint textfield cari komunitas
  ///
  /// In id, this message translates to:
  /// **'Cari nama komunitas…'**
  String get communitySearchHint;

  /// Empty state daftar komunitas
  ///
  /// In id, this message translates to:
  /// **'Belum ada komunitas terdaftar'**
  String get communityOrgEmpty;

  /// Hint empty list komunitas tanpa filter
  ///
  /// In id, this message translates to:
  /// **'Punya komunitas atau tahu komunitas di Sambas? Boleh kamu usulkan.'**
  String get communityOrgEmptyHint;

  /// Judul empty list komunitas saat search/filter
  ///
  /// In id, this message translates to:
  /// **'Belum ada komunitas yang cocok'**
  String get communityOrgEmptyQuery;

  /// Hint empty list komunitas saat search/filter
  ///
  /// In id, this message translates to:
  /// **'Coba kata atau kategori lain ya.'**
  String get communityOrgEmptyQueryHint;

  /// Subtitle error load daftar komunitas
  ///
  /// In id, this message translates to:
  /// **'Periksa koneksi lalu coba lagi.'**
  String get communityLoadFailedBody;

  /// Tombol hubungi komunitas di bottom sheet
  ///
  /// In id, this message translates to:
  /// **'Hubungi'**
  String get communityOrgContact;

  /// Judul form usul komunitas
  ///
  /// In id, this message translates to:
  /// **'Usul Komunitas'**
  String get communityContributeTitle;

  /// Label field nama komunitas
  ///
  /// In id, this message translates to:
  /// **'Nama Komunitas'**
  String get communityContributeName;

  /// Hint field nama komunitas
  ///
  /// In id, this message translates to:
  /// **'cth: Komunitas Melayu Sambas'**
  String get communityContributeNameHint;

  /// Validasi nama kosong atau terlalu pendek
  ///
  /// In id, this message translates to:
  /// **'Nama komunitas minimal 2 huruf ya'**
  String get communityContributeNameRequired;

  /// Hint area logo placeholder
  ///
  /// In id, this message translates to:
  /// **'Logo (opsional, menyusul)'**
  String get communityContributeLogoHint;

  /// Catatan alur review usulan
  ///
  /// In id, this message translates to:
  /// **'Usulanmu akan ditinjau tim sebelum tampil di daftar komunitas.'**
  String get communityContributeNote;

  /// Tombol kirim usulan komunitas
  ///
  /// In id, this message translates to:
  /// **'Kirim Usulan'**
  String get communityContributeSubmit;

  /// Judul halaman usulan komunitas milik user
  ///
  /// In id, this message translates to:
  /// **'Usulan Saya'**
  String get communityProposalsTitle;

  /// Gate login halaman usulan komunitas
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk lihat usulan komunitasmu'**
  String get communityProposalsLoginGate;

  /// Judul empty state usulan komunitas
  ///
  /// In id, this message translates to:
  /// **'Belum ada usulan komunitas'**
  String get communityProposalsEmpty;

  /// Hint empty state usulan komunitas
  ///
  /// In id, this message translates to:
  /// **'Usulan yang kamu kirim akan tampil di sini setelah ditinjau.'**
  String get communityProposalsEmptyHint;

  /// CTA empty state ke form usul komunitas
  ///
  /// In id, this message translates to:
  /// **'Usul Komunitas'**
  String get communityProposalsEmptyCta;

  /// Toast sukses submit usulan
  ///
  /// In id, this message translates to:
  /// **'Usulan terkirim, terima kasih!'**
  String get communityContributeSuccess;

  /// Badge mitra resmi di detail komunitas
  ///
  /// In id, this message translates to:
  /// **'Mitra Resmi'**
  String get communityBadgeOfficialPartner;

  /// Label tile kategori di detail komunitas
  ///
  /// In id, this message translates to:
  /// **'Kategori'**
  String get communityDetailCategory;

  /// Label tile kecamatan di detail komunitas
  ///
  /// In id, this message translates to:
  /// **'Kecamatan'**
  String get communityDetailDistrict;

  /// Subtitle hero halaman listing komunitas
  ///
  /// In id, this message translates to:
  /// **'Komunitas, organisasi, dan perkumpulan di Sambas'**
  String get communityListSubtitle;

  /// Label aksesibilitas gambar hero daftar komunitas
  ///
  /// In id, this message translates to:
  /// **'Ilustrasi warga berkumpul di komunitas Sambas'**
  String get communityHeroSemantics;

  /// Label kecil baris top 2 komunitas
  ///
  /// In id, this message translates to:
  /// **'Sorotan'**
  String get communityFeaturedSection;

  /// Label field kategori usulan komunitas
  ///
  /// In id, this message translates to:
  /// **'Kategori'**
  String get communityContributeCategory;

  /// Label field deskripsi komunitas
  ///
  /// In id, this message translates to:
  /// **'Deskripsi'**
  String get communityContributeDesc;

  /// Hint field deskripsi komunitas
  ///
  /// In id, this message translates to:
  /// **'Ceritakan singkat tentang komunitas ini'**
  String get communityContributeDescHint;

  /// Validasi deskripsi kosong/terlalu pendek
  ///
  /// In id, this message translates to:
  /// **'Deskripsi minimal 10 huruf ya'**
  String get communityContributeDescRequired;

  /// Label tap untuk pilih logo
  ///
  /// In id, this message translates to:
  /// **'Ganti Logo'**
  String get communityContributePickLogo;

  /// Pesan gagal memuat daftar/detail komunitas
  ///
  /// In id, this message translates to:
  /// **'Komunitas belum bisa dimuat. Coba lagi ya'**
  String get communityLoadFailed;

  /// Fallback gagal submit komunitas
  ///
  /// In id, this message translates to:
  /// **'Usulan komunitas belum bisa disimpan. Coba lagi ya'**
  String get communitySaveFailed;

  /// Fallback gagal upload logo komunitas
  ///
  /// In id, this message translates to:
  /// **'Logo belum bisa diunggah. Coba pilih gambar lain ya'**
  String get communityUploadLogoFailed;

  /// Judul sheet gagal submit usulan komunitas
  ///
  /// In id, this message translates to:
  /// **'Usulan belum terkirim'**
  String get communityContributeFailed;

  /// Label CTA saat submit usulan komunitas
  ///
  /// In id, this message translates to:
  /// **'Mengirim usulan'**
  String get communityContributeSubmitting;

  /// Gate login form usul komunitas
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk mengusulkan komunitas'**
  String get communityContributeLoginGate;

  /// Pesan gagal memuat usulan komunitas
  ///
  /// In id, this message translates to:
  /// **'Usulan komunitasmu belum bisa dimuat. Coba lagi ya'**
  String get communityProposalsLoadFailed;

  /// Judul sheet konfirmasi batal usulan komunitas
  ///
  /// In id, this message translates to:
  /// **'Batalkan usulan ini?'**
  String get communityProposalCancelTitle;

  /// Isi sheet konfirmasi batal usulan komunitas
  ///
  /// In id, this message translates to:
  /// **'Usulan yang dibatalkan tidak akan masuk antrean tinjauan tim.'**
  String get communityProposalCancelBody;

  /// Aksi batal usulan komunitas
  ///
  /// In id, this message translates to:
  /// **'Batalkan'**
  String get communityProposalCancelAction;

  /// Opsi untuk tidak membatalkan usulan komunitas
  ///
  /// In id, this message translates to:
  /// **'Biarkan tetap antre'**
  String get communityProposalCancelKeepTitle;

  /// Tombol batal aksi pembatalan usulan komunitas
  ///
  /// In id, this message translates to:
  /// **'Tidak jadi'**
  String get communityProposalCancelKeepAction;

  /// Judul sheet gagal membatalkan usulan komunitas
  ///
  /// In id, this message translates to:
  /// **'Usulan belum bisa dibatalkan'**
  String get communityProposalCancelFailed;

  /// Label status usulan komunitas pending
  ///
  /// In id, this message translates to:
  /// **'Menunggu'**
  String get communityProposalStatusPending;

  /// Label status usulan komunitas approved
  ///
  /// In id, this message translates to:
  /// **'Disetujui'**
  String get communityProposalStatusApproved;

  /// Label status usulan komunitas rejected
  ///
  /// In id, this message translates to:
  /// **'Ditolak'**
  String get communityProposalStatusRejected;

  /// Label status usulan komunitas cancelled
  ///
  /// In id, this message translates to:
  /// **'Dibatalkan'**
  String get communityProposalStatusCancelled;

  /// Pembuka section contoh hitungan poin
  ///
  /// In id, this message translates to:
  /// **'Ini simulasi sederhana: kamu bantu lengkapi kamus selama satu minggu.'**
  String get balehoPointsGuideExampleIntro;

  /// Langkah 1: usul kata. Selaraskan angka dengan konstanta LEADERBOARD_* di api.
  ///
  /// In id, this message translates to:
  /// **'Kamu mengusulkan 1 kata baru'**
  String get balehoPointsGuideExampleLine1;

  /// Detail langkah 1
  ///
  /// In id, this message translates to:
  /// **'Begitu dikirim, poin usul langsung masuk.'**
  String get balehoPointsGuideExampleLine1Detail;

  /// Langkah 2: usulan diterima. Selaraskan angka dengan konstanta LEADERBOARD_* di api.
  ///
  /// In id, this message translates to:
  /// **'Usulan kata itu disetujui verifikator'**
  String get balehoPointsGuideExampleLine2;

  /// Detail langkah 2
  ///
  /// In id, this message translates to:
  /// **'Kamu dapat bonus karena usulan kamu lolos.'**
  String get balehoPointsGuideExampleLine2Detail;

  /// Langkah 3: usul perbaikan. Selaraskan angka dengan konstanta LEADERBOARD_* di api.
  ///
  /// In id, this message translates to:
  /// **'Kamu mengusulkan 1 perbaikan makna kata'**
  String get balehoPointsGuideExampleLine3;

  /// Detail langkah 3
  ///
  /// In id, this message translates to:
  /// **'Poin usul perbaikan masuk saat dikirim.'**
  String get balehoPointsGuideExampleLine3Detail;

  /// Langkah 4: verifikasi. Selaraskan angka dengan konstanta LEADERBOARD_* di api.
  ///
  /// In id, this message translates to:
  /// **'Kamu memverifikasi 2 usulan orang lain'**
  String get balehoPointsGuideExampleLine4;

  /// Detail langkah 4
  ///
  /// In id, this message translates to:
  /// **'Setiap keputusan verifikasi = 2 poin (bukan usulan sendiri).'**
  String get balehoPointsGuideExampleLine4Detail;

  /// Ringkasan subtotal usul pada contoh simulasi.
  ///
  /// In id, this message translates to:
  /// **'Dari usul kamu (kata baru, bonus, perbaikan): {subtotal} poin'**
  String balehoPointsGuideExampleSubtotalWords(String subtotal);

  /// Ringkasan subtotal verifikasi pada contoh.
  ///
  /// In id, this message translates to:
  /// **'Dari verifikasi: {subtotal} poin ({count} × 2)'**
  String balehoPointsGuideExampleSubtotalVerify(String subtotal, int count);

  /// Label baris total contoh
  ///
  /// In id, this message translates to:
  /// **'Total poin minggu ini'**
  String get balehoPointsGuideExampleTotalLabel;

  /// Total poin pada contoh simulasi.
  ///
  /// In id, this message translates to:
  /// **'{total} poin'**
  String balehoPointsGuideExampleTotal(String total);

  /// Keluar mode gabung kata
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get lemmaMergeCancel;

  /// Lanjut ke pilih lemma utama
  ///
  /// In id, this message translates to:
  /// **'Lanjut'**
  String get lemmaMergeContinue;

  /// Jumlah kata terpilih untuk digabung
  ///
  /// In id, this message translates to:
  /// **'{count} terpilih'**
  String lemmaMergeSelectedCount(int count);

  /// Judul sheet gabung lemma
  ///
  /// In id, this message translates to:
  /// **'Gabung kata'**
  String get lemmaMergeSheetTitle;

  /// Petunjuk pilih penjaga
  ///
  /// In id, this message translates to:
  /// **'Pilih lemma utama. Sisanya jadi variasi penulisan.'**
  String get lemmaMergePickPrimary;

  /// Hint alasan gabung
  ///
  /// In id, this message translates to:
  /// **'Kenapa ini satu kata?'**
  String get lemmaMergeReasonHint;

  /// Validasi alasan gabung
  ///
  /// In id, this message translates to:
  /// **'Alasan min 10 karakter'**
  String get lemmaMergeReasonTooShort;

  /// CTA kirim usulan gabung
  ///
  /// In id, this message translates to:
  /// **'Kirim'**
  String get lemmaMergeSubmit;

  /// Label tombol kirim usulan gabung saat request sedang berjalan
  ///
  /// In id, this message translates to:
  /// **'Mengirim...'**
  String get lemmaMergeSubmitting;

  /// Gabung kata butuh login
  ///
  /// In id, this message translates to:
  /// **'Login dulu untuk gabung kata.'**
  String get lemmaMergeNeedLogin;

  /// Semantics long-press gabung
  ///
  /// In id, this message translates to:
  /// **'Tahan untuk gabung: {lemma}'**
  String lemmaMergeHoldHint(String lemma);

  /// Label tab/shortcut stiker favorit di deck stiker
  ///
  /// In id, this message translates to:
  /// **'Favorit'**
  String get stickerTabFavorites;

  /// Label tab custom stiker milik user di deck stiker
  ///
  /// In id, this message translates to:
  /// **'Milikku'**
  String get stickerTabMine;

  /// Empty state tab favorit stiker
  ///
  /// In id, this message translates to:
  /// **'Belum ada stiker favorit. Ketuk stiker di chat atau komentar untuk menambahkannya.'**
  String get stickerFavoritesEmpty;

  /// Pesan saat guest membuka tab favorit stiker
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk menyimpan dan melihat stiker favorit kamu.'**
  String get stickerFavoritesLoginHint;

  /// Empty state tab custom stiker milik user
  ///
  /// In id, this message translates to:
  /// **'Belum ada stiker buatan kamu. Buat stiker sendiri dari galeri.'**
  String get stickerMineEmpty;

  /// Pesan saat guest membuka tab stiker milikku
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk membuat dan mengelola stiker buatan kamu.'**
  String get stickerMineLoginHint;

  /// Tombol menambah stiker ke favorit
  ///
  /// In id, this message translates to:
  /// **'Tambah ke favorit'**
  String get stickerAddToFavorites;

  /// Tombol menghapus stiker dari favorit
  ///
  /// In id, this message translates to:
  /// **'Hapus dari favorit'**
  String get stickerRemoveFromFavorites;

  /// Toast sukses tambah stiker favorit
  ///
  /// In id, this message translates to:
  /// **'Stiker ditambahkan ke favorit'**
  String get stickerAddedToFavorites;

  /// Toast sukses hapus stiker favorit
  ///
  /// In id, this message translates to:
  /// **'Stiker dihapus dari favorit'**
  String get stickerRemovedFromFavorites;

  /// Pesan saat kuota favorit stiker penuh
  ///
  /// In id, this message translates to:
  /// **'Favorit stiker kamu sudah penuh (maksimal 50). Hapus beberapa dulu ya.'**
  String get stickerFavoriteLimitReached;

  /// Pesan error umum saat toggle favorit stiker
  ///
  /// In id, this message translates to:
  /// **'Gagal memperbarui favorit stiker. Coba lagi ya.'**
  String get stickerFavoriteActionFailed;

  /// Tombol kirim stiker langsung dari detail sheet
  ///
  /// In id, this message translates to:
  /// **'Kirim stiker ini'**
  String get stickerSendNow;

  /// Tombol membuka sheet buat custom stiker
  ///
  /// In id, this message translates to:
  /// **'Buat stiker'**
  String get stickerCreateButton;

  /// Judul sheet buat custom stiker
  ///
  /// In id, this message translates to:
  /// **'Buat stiker sendiri'**
  String get stickerCreateTitle;

  /// Subjudul penjelasan privasi custom stiker
  ///
  /// In id, this message translates to:
  /// **'Hanya tampil di deck kamu. Pengguna lain bisa memfavoritkannya saat kamu kirim.'**
  String get stickerCreateSubtitle;

  /// Tombol memilih file gambar/GIF dari galeri
  ///
  /// In id, this message translates to:
  /// **'Pilih gambar atau GIF'**
  String get stickerCreatePickImage;

  /// Tombol mengganti gambar stiker yang sudah dipilih
  ///
  /// In id, this message translates to:
  /// **'Ganti gambar'**
  String get stickerCreateChangeImage;

  /// Label field nama custom stiker
  ///
  /// In id, this message translates to:
  /// **'Nama stiker (opsional)'**
  String get stickerCreateNameLabel;

  /// Hint field nama custom stiker
  ///
  /// In id, this message translates to:
  /// **'Contoh: Kopi pagi'**
  String get stickerCreateNameHint;

  /// CTA simpan custom stiker
  ///
  /// In id, this message translates to:
  /// **'Simpan stiker'**
  String get stickerCreateSubmit;

  /// Label CTA saat custom stiker sedang diunggah
  ///
  /// In id, this message translates to:
  /// **'Menyimpan...'**
  String get stickerCreateSubmitting;

  /// Toast sukses membuat custom stiker
  ///
  /// In id, this message translates to:
  /// **'Stiker kamu berhasil dibuat'**
  String get stickerCreateSuccess;

  /// Validasi saat user belum memilih gambar
  ///
  /// In id, this message translates to:
  /// **'Pilih gambar atau GIF dulu ya'**
  String get stickerCreateImageRequired;

  /// Validasi saat ukuran file GIF melebihi 2 MB
  ///
  /// In id, this message translates to:
  /// **'Ukuran GIF maksimal 2 MB'**
  String get stickerCreateGifTooLarge;

  /// Tombol untuk membuka editor teks di form buat stiker
  ///
  /// In id, this message translates to:
  /// **'Tambahkan teks'**
  String get stickerTextButton;

  /// Judul sheet editor teks
  ///
  /// In id, this message translates to:
  /// **'Tambahkan teks'**
  String get stickerTextEditorTitle;

  /// Label kolom teks baris atas di editor teks stiker
  ///
  /// In id, this message translates to:
  /// **'Teks atas'**
  String get stickerTextTopLabel;

  /// Label kolom teks baris bawah di editor teks stiker
  ///
  /// In id, this message translates to:
  /// **'Teks bawah'**
  String get stickerTextBottomLabel;

  /// Tab untuk mengedit teks atas
  ///
  /// In id, this message translates to:
  /// **'Atas'**
  String get stickerTextTabTop;

  /// Tab untuk mengedit teks bawah
  ///
  /// In id, this message translates to:
  /// **'Bawah'**
  String get stickerTextTabBottom;

  /// Label semantik tombol rata kiri teks
  ///
  /// In id, this message translates to:
  /// **'Rata kiri'**
  String get stickerTextAlignLeft;

  /// Label semantik tombol rata tengah teks
  ///
  /// In id, this message translates to:
  /// **'Rata tengah'**
  String get stickerTextAlignCenter;

  /// Label semantik tombol rata kanan teks
  ///
  /// In id, this message translates to:
  /// **'Rata kanan'**
  String get stickerTextAlignRight;

  /// Hint untuk field teks yang boleh dikosongkan
  ///
  /// In id, this message translates to:
  /// **'Kosongkan kalau tidak perlu'**
  String get stickerTextInputHint;

  /// Tombol simpan teks ke gambar stiker
  ///
  /// In id, this message translates to:
  /// **'Pakai teks'**
  String get stickerTextApply;

  /// Label baris pilihan warna teks
  ///
  /// In id, this message translates to:
  /// **'Warna teks'**
  String get stickerTextColorLabel;

  /// Label baris pilihan warna border (outline) teks
  ///
  /// In id, this message translates to:
  /// **'Warna border'**
  String get stickerTextBorderColorLabel;

  /// Nama warna putih untuk pilihan teks
  ///
  /// In id, this message translates to:
  /// **'Putih'**
  String get stickerTextColorWhite;

  /// Nama warna hitam untuk pilihan teks
  ///
  /// In id, this message translates to:
  /// **'Hitam'**
  String get stickerTextColorBlack;

  /// Nama warna kuning untuk pilihan teks
  ///
  /// In id, this message translates to:
  /// **'Kuning'**
  String get stickerTextColorYellow;

  /// Nama warna merah untuk pilihan teks
  ///
  /// In id, this message translates to:
  /// **'Merah'**
  String get stickerTextColorRed;

  /// Nama warna biru untuk pilihan teks
  ///
  /// In id, this message translates to:
  /// **'Biru'**
  String get stickerTextColorBlue;

  /// Label semantik tombol warna bebas (color picker) di editor teks stiker
  ///
  /// In id, this message translates to:
  /// **'Warna lain'**
  String get stickerTextColorCustom;

  /// Label semantik area pilih saturasi dan kecerahan warna
  ///
  /// In id, this message translates to:
  /// **'Saturasi dan kecerahan'**
  String get stickerTextColorPickerArea;

  /// Label semantik strip pilih corak warna (hue)
  ///
  /// In id, this message translates to:
  /// **'Corak warna'**
  String get stickerTextColorPickerHue;

  /// Label slider ukuran huruf di editor teks stiker
  ///
  /// In id, this message translates to:
  /// **'Ukuran huruf'**
  String get stickerTextFontSizeLabel;

  /// Label slider posisi vertikal teks di editor stiker
  ///
  /// In id, this message translates to:
  /// **'Posisi vertikal'**
  String get stickerTextVerticalPositionLabel;

  /// Pesan saat kuota custom stiker penuh
  ///
  /// In id, this message translates to:
  /// **'Custom stiker kamu sudah penuh (maksimal 20). Hapus stiker lama dulu ya.'**
  String get stickerCreateLimitReached;

  /// Pesan error umum saat membuat custom stiker
  ///
  /// In id, this message translates to:
  /// **'Gagal membuat stiker. Coba lagi ya.'**
  String get stickerCreateFailed;

  /// Judul konfirmasi hapus custom stiker
  ///
  /// In id, this message translates to:
  /// **'Hapus stiker ini?'**
  String get stickerDeleteMineTitle;

  /// Isi konfirmasi hapus custom stiker
  ///
  /// In id, this message translates to:
  /// **'Stiker akan dihapus dari deck kamu dan tidak bisa dikirim lagi.'**
  String get stickerDeleteMineBody;

  /// Tombol konfirmasi hapus custom stiker
  ///
  /// In id, this message translates to:
  /// **'Hapus stiker'**
  String get stickerDeleteMineConfirm;

  /// Toast sukses hapus custom stiker
  ///
  /// In id, this message translates to:
  /// **'Stiker berhasil dihapus'**
  String get stickerDeleteMineSuccess;

  /// Pesan error gagal hapus custom stiker
  ///
  /// In id, this message translates to:
  /// **'Gagal menghapus stiker. Coba lagi ya.'**
  String get stickerDeleteMineFailed;

  /// Badge penanda stiker buatan user
  ///
  /// In id, this message translates to:
  /// **'Custom'**
  String get stickerCustomBadge;

  /// Tombol masuk pada empty state stiker untuk guest
  ///
  /// In id, this message translates to:
  /// **'Masuk'**
  String get stickerLoginAction;

  /// Tombol shortcut untuk mengusulkan makna baru pada lemma yang sudah ada
  ///
  /// In id, this message translates to:
  /// **'Usulkan makna baru'**
  String get dictAddMeaningCta;

  /// Label seksi daftar makna tunggal pada detail lemma
  ///
  /// In id, this message translates to:
  /// **'Makna'**
  String get dictMeaningsSection;

  /// Label seksi daftar multi-makna pada detail lemma
  ///
  /// In id, this message translates to:
  /// **'Makna ({count})'**
  String dictMeaningsSectionCount(int count);

  /// No description provided for @historyLoadMore.
  ///
  /// In id, this message translates to:
  /// **'Muat lebih banyak'**
  String get historyLoadMore;

  /// No description provided for @historyShowMoreChanges.
  ///
  /// In id, this message translates to:
  /// **'Lihat {count} perubahan lain'**
  String historyShowMoreChanges(int count);

  /// No description provided for @historyShowLess.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan lebih sedikit'**
  String get historyShowLess;

  /// No description provided for @historySuggestedBy.
  ///
  /// In id, this message translates to:
  /// **'Usulan dari {name}'**
  String historySuggestedBy(String name);

  /// No description provided for @historyReasonLine.
  ///
  /// In id, this message translates to:
  /// **'Alasan: {reason}'**
  String historyReasonLine(String reason);

  /// No description provided for @historyReviewerNoteLine.
  ///
  /// In id, this message translates to:
  /// **'Catatan reviewer: {note}'**
  String historyReviewerNoteLine(String note);

  /// No description provided for @historyEntityNotFound.
  ///
  /// In id, this message translates to:
  /// **'Data tidak ditemukan'**
  String get historyEntityNotFound;

  /// No description provided for @historyEmptyHintEntity.
  ///
  /// In id, this message translates to:
  /// **'Perubahan yang terjadi mulai sekarang akan muncul di sini.'**
  String get historyEmptyHintEntity;

  /// Label blok nilai sebelum perubahan di kartu diff riwayat
  ///
  /// In id, this message translates to:
  /// **'Sebelum'**
  String get historyLabelBefore;

  /// Label blok nilai sesudah perubahan di kartu diff riwayat
  ///
  /// In id, this message translates to:
  /// **'Sesudah'**
  String get historyLabelAfter;

  /// Label status penambahan konten di kartu diff riwayat
  ///
  /// In id, this message translates to:
  /// **'Ditambahkan'**
  String get historyBadgeAdded;

  /// Label status penghapusan konten di kartu diff riwayat
  ///
  /// In id, this message translates to:
  /// **'Dihapus'**
  String get historyBadgeRemoved;

  /// No description provided for @historyFieldUsageLabels.
  ///
  /// In id, this message translates to:
  /// **'Label penggunaan'**
  String get historyFieldUsageLabels;

  /// No description provided for @historyFieldGroups.
  ///
  /// In id, this message translates to:
  /// **'Kelompok makna'**
  String get historyFieldGroups;

  /// No description provided for @historyFieldCreatedWords.
  ///
  /// In id, this message translates to:
  /// **'Kata baru'**
  String get historyFieldCreatedWords;

  /// Tombol perluas teks panjang di kartu diff riwayat
  ///
  /// In id, this message translates to:
  /// **'Selengkapnya'**
  String get historyExpandText;

  /// Tombol ringkas teks panjang di kartu diff riwayat
  ///
  /// In id, this message translates to:
  /// **'Ringkas'**
  String get historyCollapseText;

  /// No description provided for @placeHistoryBody.
  ///
  /// In id, this message translates to:
  /// **'Lihat apa saja yang berubah di data wisata ini.'**
  String get placeHistoryBody;

  /// No description provided for @cuisineHistoryBody.
  ///
  /// In id, this message translates to:
  /// **'Lihat apa saja yang berubah di data kuliner ini.'**
  String get cuisineHistoryBody;

  /// No description provided for @usahaHistoryBody.
  ///
  /// In id, this message translates to:
  /// **'Lihat apa saja yang berubah di data usaha ini.'**
  String get usahaHistoryBody;

  /// No description provided for @eventHistoryBody.
  ///
  /// In id, this message translates to:
  /// **'Lihat apa saja yang berubah di data acara ini.'**
  String get eventHistoryBody;

  /// No description provided for @karyaHistoryBody.
  ///
  /// In id, this message translates to:
  /// **'Lihat apa saja yang berubah di data karya ini.'**
  String get karyaHistoryBody;

  /// No description provided for @layananHistoryBody.
  ///
  /// In id, this message translates to:
  /// **'Lihat apa saja yang berubah di data layanan ini.'**
  String get layananHistoryBody;

  /// No description provided for @communityHistoryBody.
  ///
  /// In id, this message translates to:
  /// **'Lihat apa saja yang berubah di data komunitas ini.'**
  String get communityHistoryBody;

  /// Tooltip ikon panduan di header Periksa Kata
  ///
  /// In id, this message translates to:
  /// **'Panduan Periksa Kata'**
  String get periksaKataGuideOpenTooltip;

  /// Judul halaman panduan
  ///
  /// In id, this message translates to:
  /// **'Cara kerja Periksa Kata'**
  String get periksaKataGuideTitle;

  /// Judul hero halaman panduan Periksa Kata
  ///
  /// In id, this message translates to:
  /// **'Jaga mutu kamus bersama'**
  String get periksaKataGuideHeroTitle;

  /// Subjudul hero halaman panduan Periksa Kata
  ///
  /// In id, this message translates to:
  /// **'Cara kerja Periksa Kata dan simulasi Voting Warga.'**
  String get periksaKataGuideHeroBody;

  /// Semantics label gambar hero
  ///
  /// In id, this message translates to:
  /// **'Ilustrasi warga memeriksa makna bersama'**
  String get periksaKataGuideHeroSemantics;

  /// Judul seksi langkah di halaman panduan
  ///
  /// In id, this message translates to:
  /// **'Cara memeriksa kata'**
  String get periksaKataGuideStepsTitle;

  /// Langkah 1 judul
  ///
  /// In id, this message translates to:
  /// **'Baca makna secara utuh'**
  String get periksaKataGuideStep1Title;

  /// Langkah 1 isi
  ///
  /// In id, this message translates to:
  /// **'Cek lemma, terjemahan, dan definisinya. Ketuk kartu untuk melihat detail kata.'**
  String get periksaKataGuideStep1Body;

  /// Langkah 2 judul
  ///
  /// In id, this message translates to:
  /// **'Beri voting'**
  String get periksaKataGuideStep2Title;

  /// Langkah 2 isi
  ///
  /// In id, this message translates to:
  /// **'Pilih Sudah pas atau Perlu dicek ulang. Satu akun satu voting - ketuk lagi untuk batal.'**
  String get periksaKataGuideStep2Body;

  /// Langkah 3 judul
  ///
  /// In id, this message translates to:
  /// **'Lewati jika ragu'**
  String get periksaKataGuideStep3Title;

  /// Langkah 3 isi
  ///
  /// In id, this message translates to:
  /// **'Geser kartu ke kiri untuk melewati tanpa memilih.'**
  String get periksaKataGuideStep3Body;

  /// Judul seksi ambang keputusan
  ///
  /// In id, this message translates to:
  /// **'Aturan keputusan'**
  String get periksaKataGuideRulesTitle;

  /// Aturan terverifikasi judul
  ///
  /// In id, this message translates to:
  /// **'Terverifikasi otomatis'**
  String get periksaKataGuideRuleVerifyTitle;

  /// Aturan terverifikasi isi
  ///
  /// In id, this message translates to:
  /// **'Selisih voting Sudah pas minimal +5 dari sedikitnya 5 pemilih.'**
  String get periksaKataGuideRuleVerifyBody;

  /// Aturan ditolak judul
  ///
  /// In id, this message translates to:
  /// **'Ditolak otomatis'**
  String get periksaKataGuideRuleRejectTitle;

  /// Aturan ditolak isi
  ///
  /// In id, this message translates to:
  /// **'Selisih voting Perlu dicek ulang minimal -5 dari sedikitnya 5 pemilih.'**
  String get periksaKataGuideRuleRejectBody;

  /// Aturan menunggu judul
  ///
  /// In id, this message translates to:
  /// **'Tetap menunggu'**
  String get periksaKataGuideRuleWaitTitle;

  /// Aturan menunggu isi
  ///
  /// In id, this message translates to:
  /// **'Pemilih < 5 atau selisih -4 sampai +4. Voting terbanyak tampil teratas agar cepat selesai.'**
  String get periksaKataGuideRuleWaitBody;

  /// Judul seksi simulasi
  ///
  /// In id, this message translates to:
  /// **'Simulasi Voting Warga'**
  String get periksaKataGuideSimTitle;

  /// Penjelasan simulasi
  ///
  /// In id, this message translates to:
  /// **'Ketuk kartu atau tombol di bawah untuk lihat perubahan status di ambang +5 / -5. Tidak mengubah data asli.'**
  String get periksaKataGuideSimBody;

  /// Tombol simulasi setuju
  ///
  /// In id, this message translates to:
  /// **'+1 Sudah pas'**
  String get periksaKataGuideSimAgree;

  /// Tombol simulasi tidak setuju
  ///
  /// In id, this message translates to:
  /// **'+1 Perlu dicek ulang'**
  String get periksaKataGuideSimDisagree;

  /// Tombol reset simulasi
  ///
  /// In id, this message translates to:
  /// **'Ulangi simulasi'**
  String get periksaKataGuideSimReset;

  /// Status simulasi terverifikasi
  ///
  /// In id, this message translates to:
  /// **'Terverifikasi otomatis'**
  String get periksaKataGuideSimVerified;

  /// Status simulasi ditolak
  ///
  /// In id, this message translates to:
  /// **'Ditolak otomatis'**
  String get periksaKataGuideSimRejected;

  /// Status simulasi menunggu
  ///
  /// In id, this message translates to:
  /// **'Masih menunggu. {voters} pemilih, selisih {net}. Ambang +{threshold} atau -{threshold}.'**
  String periksaKataGuideSimWaiting(int voters, int threshold, int net);

  /// Subjudul banner panduan di feed Periksa Kata
  ///
  /// In id, this message translates to:
  /// **'Pahami cara kerja & coba simulasi voting'**
  String get periksaKataGuideBannerText;

  /// Judul CTA banner panduan di feed Periksa Kata
  ///
  /// In id, this message translates to:
  /// **'Lihat panduan'**
  String get periksaKataGuideBannerAction;

  /// Tombol tutup banner panduan
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get periksaKataGuideBannerDismiss;

  /// Lemma contoh kartu simulasi panduan
  ///
  /// In id, this message translates to:
  /// **'lestari'**
  String get periksaKataGuideSampleLemma;

  /// Terjemahan contoh kartu simulasi panduan
  ///
  /// In id, this message translates to:
  /// **'sustainable'**
  String get periksaKataGuideSampleTranslation;

  /// Definisi contoh kartu simulasi panduan
  ///
  /// In id, this message translates to:
  /// **'tetap terjaga dan bisa bertahan lama'**
  String get periksaKataGuideSampleDefinition;

  /// Paragraf pengantar redaksi di halaman panduan Periksa Kata
  ///
  /// In id, this message translates to:
  /// **'Setiap kosakata atau makna dari usulan warga akan masuk ke area voting terlebih dahulu sebelum terverifikasi. Lewat voting bersama, makna yang tepat segera disahkan dan yang keliru cepat tersaring.'**
  String get periksaKataGuideIntro;

  /// Judul kartu CTA kritik dan saran di halaman Eksplorasi
  ///
  /// In id, this message translates to:
  /// **'Punya kritik atau saran?'**
  String get exploreFeedbackCtaTitle;

  /// Subjudul kartu CTA kritik dan saran di halaman Eksplorasi
  ///
  /// In id, this message translates to:
  /// **'Bantu kami membuat pengalaman menggunakan SambasKu jadi lebih nyaman untukmu!'**
  String get exploreFeedbackCtaSubtitle;

  /// Judul halaman kirim kritik dan saran
  ///
  /// In id, this message translates to:
  /// **'Kritik & Saran'**
  String get feedbackTitle;

  /// Label aksesibilitas ilustrasi hero di halaman Kritik & Saran
  ///
  /// In id, this message translates to:
  /// **'Ilustrasi kirim kritik dan saran untuk SambasKu'**
  String get feedbackHeroSemantics;

  /// Teks pengantar singkat di bawah ilustrasi halaman Kritik & Saran
  ///
  /// In id, this message translates to:
  /// **'Punya ide fitur, masukan, atau hal yang kurang pas? Ceritakan di sini ya.'**
  String get feedbackIntro;

  /// Info pengiriman anonim untuk pengguna yang belum login di halaman Kritik & Saran
  ///
  /// In id, this message translates to:
  /// **'Masukan kamu dikirim sebagai Anonim'**
  String get feedbackGuestAnonymous;

  /// Petunjuk login agar bisa melampirkan gambar di halaman Kritik & Saran
  ///
  /// In id, this message translates to:
  /// **'Login kalau mau melampirkan gambar pendukung'**
  String get feedbackGuestLoginHint;

  /// Label kolom teks utama di halaman Kritik & Saran
  ///
  /// In id, this message translates to:
  /// **'Kritik atau saran'**
  String get feedbackDescriptionLabel;

  /// Hint kolom teks utama di halaman Kritik & Saran
  ///
  /// In id, this message translates to:
  /// **'Tulis ide, saran perbaikan, atau hal yang kamu harapkan di SambasKu'**
  String get feedbackDescriptionHint;

  /// Label tombol kirim di halaman Kritik & Saran
  ///
  /// In id, this message translates to:
  /// **'Kirim Masukan'**
  String get feedbackSubmit;

  /// Label tombol saat proses kirim berlangsung di halaman Kritik & Saran
  ///
  /// In id, this message translates to:
  /// **'Mengirim...'**
  String get feedbackSubmitting;

  /// Toast sukses setelah kirim kritik dan saran
  ///
  /// In id, this message translates to:
  /// **'Terima kasih, masukan kamu sudah kami terima'**
  String get feedbackThanks;

  /// Label jenis aktivitas share kemenangan Tujuman
  ///
  /// In id, this message translates to:
  /// **'Tujuman'**
  String get feedKindTujuman;

  /// CTA tile feed untuk membuka detail share Tujuman (#488)
  ///
  /// In id, this message translates to:
  /// **'Lihat Tujuman'**
  String get feedCtaPlayTujuman;

  /// Chip/label jenis aktivitas Bejelujor di feed
  ///
  /// In id, this message translates to:
  /// **'Silsilah'**
  String get feedKindBejelujor;

  /// CTA tile feed untuk event Bejelujor
  ///
  /// In id, this message translates to:
  /// **'Lihat silsilah'**
  String get feedCtaSeeBejelujor;

  /// Label jenis aktivitas ubah foto profil di feed
  ///
  /// In id, this message translates to:
  /// **'Foto profil'**
  String get feedKindAvatarUpdate;

  /// Judul bottom sheet pilihan visibilitas saat mengunggah foto profil
  ///
  /// In id, this message translates to:
  /// **'Tampilkan di feed publik?'**
  String get profileAvatarVisibilitySheetTitle;

  /// Penjelasan singkat pilihan visibilitas foto profil di feed
  ///
  /// In id, this message translates to:
  /// **'Jika dimatikan, riwayat ubah foto profil ini hanya terlihat olehmu.'**
  String get profileAvatarVisibilitySheetSubtitle;

  /// Label switch untuk menampilkan riwayat ubah foto profil ke publik
  ///
  /// In id, this message translates to:
  /// **'Tampilkan di feed publik'**
  String get profileAvatarVisibilityPublicSwitch;

  /// Tombol konfirmasi simpan foto profil pada bottom sheet visibilitas
  ///
  /// In id, this message translates to:
  /// **'Simpan foto'**
  String get profileAvatarVisibilitySaveCta;

  /// Badge penanda item aktivitas hanya terlihat oleh pemilik akun
  ///
  /// In id, this message translates to:
  /// **'Hanya saya'**
  String get profileAvatarVisibilityOwnerOnlyBadge;

  /// Judul bottom sheet ubah visibilitas per item di timeline profil
  ///
  /// In id, this message translates to:
  /// **'Visibilitas riwayat foto profil'**
  String get profileAvatarVisibilityActionTitle;

  /// Aksi menyembunyikan riwayat ubah foto profil dari publik
  ///
  /// In id, this message translates to:
  /// **'Sembunyikan dari publik'**
  String get profileAvatarVisibilityHideAction;

  /// Aksi menampilkan kembali riwayat ubah foto profil ke publik
  ///
  /// In id, this message translates to:
  /// **'Tampilkan ke publik'**
  String get profileAvatarVisibilityShowAction;

  /// Toast sukses mengubah visibilitas riwayat foto profil menjadi publik
  ///
  /// In id, this message translates to:
  /// **'Riwayat foto profil ditampilkan ke publik'**
  String get profileAvatarVisibilityUpdatedPublic;

  /// Toast sukses menyembunyikan riwayat foto profil dari publik
  ///
  /// In id, this message translates to:
  /// **'Riwayat foto profil disembunyikan dari publik'**
  String get profileAvatarVisibilityUpdatedPrivate;

  /// Toast gagal mengubah visibilitas riwayat foto profil
  ///
  /// In id, this message translates to:
  /// **'Gagal mengubah visibilitas. Coba lagi ya.'**
  String get profileAvatarVisibilityUpdateFailed;

  /// Label field deskripsi Markdown pada form layanan publik
  ///
  /// In id, this message translates to:
  /// **'Deskripsi lengkap (opsional)'**
  String get layananFormDescription;

  /// Hint field deskripsi Markdown pada form layanan publik
  ///
  /// In id, this message translates to:
  /// **'Tulis informasi lengkap layanan, jam operasional, atau syarat layanan'**
  String get layananFormDescriptionHint;

  /// Label field deskripsi Markdown pada form karya
  ///
  /// In id, this message translates to:
  /// **'Deskripsi (opsional)'**
  String get karyaFormDescription;

  /// Hint field deskripsi Markdown pada form karya
  ///
  /// In id, this message translates to:
  /// **'Ceritakan latar belakang, sinopsis, atau catatan karya ini'**
  String get karyaFormDescriptionHint;

  /// Hint field bahan kuliner dalam format Markdown
  ///
  /// In id, this message translates to:
  /// **'Tulis daftar bahan dalam format Markdown (mis. - Ketan)'**
  String get culinaryFormIngredientsMdHint;

  /// Judul sheet laporan UGC generik
  ///
  /// In id, this message translates to:
  /// **'Laporkan konten'**
  String get contentReportTitle;

  /// Subjudul sheet laporan UGC generik
  ///
  /// In id, this message translates to:
  /// **'Laporanmu ditinjau tim Sambasku. Konten tetap tayang sampai diputuskan.'**
  String get contentReportSubtitle;

  /// Alasan laporan UGC: tidak pantas
  ///
  /// In id, this message translates to:
  /// **'Tidak pantas'**
  String get contentReportInappropriate;

  /// Alasan laporan UGC: seksual
  ///
  /// In id, this message translates to:
  /// **'Konten seksual'**
  String get contentReportSexual;

  /// Alasan laporan UGC: pelecehan
  ///
  /// In id, this message translates to:
  /// **'Pelecehan atau perundungan'**
  String get contentReportHarassment;

  /// Alasan laporan UGC: ujaran kebencian
  ///
  /// In id, this message translates to:
  /// **'Ujaran kebencian'**
  String get contentReportHateSpeech;

  /// Alasan laporan UGC: spam
  ///
  /// In id, this message translates to:
  /// **'Spam'**
  String get contentReportSpam;

  /// Alasan laporan UGC: lainnya
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get contentReportOther;

  /// Toast sukses kirim laporan UGC
  ///
  /// In id, this message translates to:
  /// **'Terima kasih, laporanmu sudah kami terima'**
  String get contentReportSent;

  /// Toast wajib login sebelum lapor UGC
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu ya untuk melaporkan konten'**
  String get contentReportLoginFirst;

  /// Error generik submit laporan UGC
  ///
  /// In id, this message translates to:
  /// **'Gagal mengirim laporan'**
  String get contentReportFailed;

  /// Semantics/label aksi laporkan di thread
  ///
  /// In id, this message translates to:
  /// **'Laporkan'**
  String get contentReportAction;

  /// Tooltip menu titik vertikal di profil publik
  ///
  /// In id, this message translates to:
  /// **'Laporkan, blokir, dan lainnya'**
  String get profileSafetyMenuSemantics;

  /// Judul sheet konfirmasi blokir
  ///
  /// In id, this message translates to:
  /// **'Blokir pengguna?'**
  String get userBlockConfirmTitle;

  /// Isi sheet konfirmasi blokir
  ///
  /// In id, this message translates to:
  /// **'{name} tidak lagi muncul di feed dan notifikasi kamu. Mereka tidak diberi tahu.'**
  String userBlockConfirmBody(String name);

  /// Tombol konfirmasi blokir
  ///
  /// In id, this message translates to:
  /// **'Blokir'**
  String get userBlockConfirmAction;

  /// Toast sukses blokir
  ///
  /// In id, this message translates to:
  /// **'Pengguna diblokir'**
  String get userBlockSent;

  /// Toast wajib login sebelum blokir
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu ya untuk memblokir pengguna'**
  String get userBlockLoginFirst;

  /// Toast tolak blokir diri sendiri
  ///
  /// In id, this message translates to:
  /// **'Kamu tidak bisa memblokir akun sendiri'**
  String get userBlockSelfDenied;

  /// Error generik blokir
  ///
  /// In id, this message translates to:
  /// **'Gagal memblokir pengguna'**
  String get userBlockFailed;

  /// Error generik unblock
  ///
  /// In id, this message translates to:
  /// **'Gagal membuka blokir'**
  String get userUnblockFailed;

  /// Error muat daftar pengguna diblokir
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat daftar blokir'**
  String get userBlockListFailed;

  /// Semantics/label aksi blokir di thread/profil
  ///
  /// In id, this message translates to:
  /// **'Blokir'**
  String get userBlockAction;

  /// Tile pengaturan daftar blokir
  ///
  /// In id, this message translates to:
  /// **'Pengguna diblokir'**
  String get settingsBlockedUsers;

  /// Judul halaman daftar blokir
  ///
  /// In id, this message translates to:
  /// **'Pengguna diblokir'**
  String get settingsBlockedUsersTitle;

  /// Empty state daftar blokir
  ///
  /// In id, this message translates to:
  /// **'Belum ada pengguna yang kamu blokir'**
  String get settingsBlockedUsersEmpty;

  /// Tombol unblock di daftar
  ///
  /// In id, this message translates to:
  /// **'Buka blokir'**
  String get settingsBlockedUsersUnblock;

  /// Toast sukses unblock
  ///
  /// In id, this message translates to:
  /// **'Blokir dibuka'**
  String get settingsBlockedUsersUnblocked;

  /// Label grup pengaturan keamanan/blokir
  ///
  /// In id, this message translates to:
  /// **'Keamanan'**
  String get settingsGroupSafety;

  /// Placeholder baris thread/feed penulis diblokir
  ///
  /// In id, this message translates to:
  /// **'Konten dari pengguna yang kamu blokir'**
  String get blockedAuthorPlaceholder;

  /// Gagal join karena deny remint setelah kick (~15 menit)
  ///
  /// In id, this message translates to:
  /// **'Kamu baru saja dikeluarkan dari voice. Coba lagi nanti ya.'**
  String get voiceKickedDenied;

  /// Aksi verifikator mute mic peserta voice
  ///
  /// In id, this message translates to:
  /// **'Bisukan mic'**
  String get voiceModMuteAction;

  /// Aksi verifikator kick peserta voice
  ///
  /// In id, this message translates to:
  /// **'Keluarkan'**
  String get voiceModKickAction;

  /// Judul sheet konfirmasi kick voice
  ///
  /// In id, this message translates to:
  /// **'Keluarkan dari voice?'**
  String get voiceModKickConfirmTitle;

  /// Isi sheet konfirmasi kick voice
  ///
  /// In id, this message translates to:
  /// **'{name} keluar dari room dan tidak bisa gabung lagi sekitar 15 menit.'**
  String voiceModKickConfirmBody(String name);

  /// Tombol konfirmasi kick
  ///
  /// In id, this message translates to:
  /// **'Keluarkan'**
  String get voiceModKickConfirm;

  /// Toast sukses kick
  ///
  /// In id, this message translates to:
  /// **'Peserta dikeluarkan'**
  String get voiceModKickSent;

  /// Toast sukses mute remote
  ///
  /// In id, this message translates to:
  /// **'Mic peserta dibisukan'**
  String get voiceModMuteSent;

  /// Error moderasi self
  ///
  /// In id, this message translates to:
  /// **'Kamu tidak bisa memoderasi diri sendiri'**
  String get voiceModSelfDenied;

  /// Error moderasi sesama verifikator
  ///
  /// In id, this message translates to:
  /// **'Sesama moderator tidak bisa di-kick atau di-mute'**
  String get voiceModModeratorDenied;

  /// Error mute tanpa track audio
  ///
  /// In id, this message translates to:
  /// **'Peserta belum menyalakan mic, atau sudah keluar'**
  String get voiceModNoAudio;

  /// Error 403 bukan verifikator
  ///
  /// In id, this message translates to:
  /// **'Hanya verifikator yang bisa memoderasi voice'**
  String get voiceModForbidden;

  /// Error 404 target moderasi
  ///
  /// In id, this message translates to:
  /// **'Pengguna tidak ditemukan'**
  String get voiceModUserMissing;

  /// Error generik moderasi voice
  ///
  /// In id, this message translates to:
  /// **'Gagal memoderasi peserta voice'**
  String get voiceModFailed;

  /// Label saat request kick/mute jalan
  ///
  /// In id, this message translates to:
  /// **'Sedang memproses...'**
  String get voiceModBusy;

  /// Judul sheet aksi peserta voice
  ///
  /// In id, this message translates to:
  /// **'Peserta'**
  String get voiceParticipantActionsTitle;

  /// Label chip Tutur Adat di ActionChipsRow (Home/Kontribusi)
  ///
  /// In id, this message translates to:
  /// **'Tutur Adat'**
  String get tuturAdatChip;

  /// No description provided for @tuturAdatTitle.
  ///
  /// In id, this message translates to:
  /// **'Tutur Adat'**
  String get tuturAdatTitle;

  /// No description provided for @tuturAdatSearchPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Cari tutur adat...'**
  String get tuturAdatSearchPlaceholder;

  /// No description provided for @tuturAdatFilterAll.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get tuturAdatFilterAll;

  /// No description provided for @tuturAdatEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada entri'**
  String get tuturAdatEmptyTitle;

  /// No description provided for @tuturAdatEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Belum ada Tutur Adat di kategori ini. Kamu bisa mengusulkan yang pertama.'**
  String get tuturAdatEmptyBody;

  /// No description provided for @tuturAdatLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat Tutur Adat'**
  String get tuturAdatLoadFailed;

  /// No description provided for @tuturAdatRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get tuturAdatRetry;

  /// No description provided for @tuturAdatDetailTitle.
  ///
  /// In id, this message translates to:
  /// **'Detail Tutur Adat'**
  String get tuturAdatDetailTitle;

  /// No description provided for @tuturAdatDetailActions.
  ///
  /// In id, this message translates to:
  /// **'Aksi'**
  String get tuturAdatDetailActions;

  /// CTA usul perbaikan di detail Tutur Adat
  ///
  /// In id, this message translates to:
  /// **'Usulkan perbaikan'**
  String get tuturAdatProposeEdit;

  /// No description provided for @tuturAdatBodyEmpty.
  ///
  /// In id, this message translates to:
  /// **'Isi belum tersedia'**
  String get tuturAdatBodyEmpty;

  /// No description provided for @tuturAdatCommentsTitle.
  ///
  /// In id, this message translates to:
  /// **'Komentar'**
  String get tuturAdatCommentsTitle;

  /// No description provided for @tuturAdatCommentPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Tulis komentar kamu...'**
  String get tuturAdatCommentPlaceholder;

  /// No description provided for @tuturAdatCommentEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada komentar. Jadilah yang pertama berkomentar!'**
  String get tuturAdatCommentEmpty;

  /// No description provided for @tuturAdatContributeTitle.
  ///
  /// In id, this message translates to:
  /// **'Usulkan Tutur Adat'**
  String get tuturAdatContributeTitle;

  /// No description provided for @tuturAdatContributeEditTitle.
  ///
  /// In id, this message translates to:
  /// **'Usul Perbaikan Tutur Adat'**
  String get tuturAdatContributeEditTitle;

  /// No description provided for @tuturAdatContributeUpdateTitle.
  ///
  /// In id, this message translates to:
  /// **'Ubah Usulan'**
  String get tuturAdatContributeUpdateTitle;

  /// No description provided for @tuturAdatFieldTitle.
  ///
  /// In id, this message translates to:
  /// **'Judul'**
  String get tuturAdatFieldTitle;

  /// No description provided for @tuturAdatFieldTitlePlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Contoh: Serapah membuka majlis'**
  String get tuturAdatFieldTitlePlaceholder;

  /// No description provided for @tuturAdatFieldCategory.
  ///
  /// In id, this message translates to:
  /// **'Kategori'**
  String get tuturAdatFieldCategory;

  /// No description provided for @tuturAdatFieldCategoryPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Pilih kategori'**
  String get tuturAdatFieldCategoryPlaceholder;

  /// No description provided for @tuturAdatFieldTags.
  ///
  /// In id, this message translates to:
  /// **'Tag (pisahkan koma)'**
  String get tuturAdatFieldTags;

  /// No description provided for @tuturAdatFieldTagsPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'adat, majlis, serapah'**
  String get tuturAdatFieldTagsPlaceholder;

  /// No description provided for @tuturAdatFieldBody.
  ///
  /// In id, this message translates to:
  /// **'Isi'**
  String get tuturAdatFieldBody;

  /// No description provided for @tuturAdatBodyTapHint.
  ///
  /// In id, this message translates to:
  /// **'Ketuk untuk menulis isi...'**
  String get tuturAdatBodyTapHint;

  /// No description provided for @tuturAdatBodyHasContentHint.
  ///
  /// In id, this message translates to:
  /// **'Isi sudah tersimpan di draft lokal'**
  String get tuturAdatBodyHasContentHint;

  /// No description provided for @tuturAdatFieldRequired.
  ///
  /// In id, this message translates to:
  /// **'Judul, kategori, dan isi wajib diisi'**
  String get tuturAdatFieldRequired;

  /// No description provided for @tuturAdatCategoryEmpty.
  ///
  /// In id, this message translates to:
  /// **'Pilih kategori dulu'**
  String get tuturAdatCategoryEmpty;

  /// No description provided for @tuturAdatSubmitButton.
  ///
  /// In id, this message translates to:
  /// **'Kirim Usulan'**
  String get tuturAdatSubmitButton;

  /// No description provided for @tuturAdatUpdateButton.
  ///
  /// In id, this message translates to:
  /// **'Simpan Perubahan'**
  String get tuturAdatUpdateButton;

  /// No description provided for @tuturAdatSubmitFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengirim usulan Tutur Adat'**
  String get tuturAdatSubmitFailed;

  /// No description provided for @tuturAdatUpdateFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyimpan perubahan usulan'**
  String get tuturAdatUpdateFailed;

  /// No description provided for @tuturAdatEditEntryMissing.
  ///
  /// In id, this message translates to:
  /// **'Data entri belum termuat. Tarik untuk refresh lalu coba lagi.'**
  String get tuturAdatEditEntryMissing;

  /// No description provided for @tuturAdatMyContributionsTitle.
  ///
  /// In id, this message translates to:
  /// **'Usulan Tutur Adat Saya'**
  String get tuturAdatMyContributionsTitle;

  /// No description provided for @tuturAdatMyContributionsEmpty.
  ///
  /// In id, this message translates to:
  /// **'Kamu belum pernah mengirim usulan Tutur Adat.'**
  String get tuturAdatMyContributionsEmpty;

  /// No description provided for @tuturAdatProposalKindNew.
  ///
  /// In id, this message translates to:
  /// **'Entri baru'**
  String get tuturAdatProposalKindNew;

  /// No description provided for @tuturAdatProposalKindEdit.
  ///
  /// In id, this message translates to:
  /// **'Perbaikan'**
  String get tuturAdatProposalKindEdit;

  /// No description provided for @tuturAdatStatusApproved.
  ///
  /// In id, this message translates to:
  /// **'Disetujui'**
  String get tuturAdatStatusApproved;

  /// No description provided for @tuturAdatStatusRejected.
  ///
  /// In id, this message translates to:
  /// **'Ditolak'**
  String get tuturAdatStatusRejected;

  /// No description provided for @tuturAdatStatusNeedsRevision.
  ///
  /// In id, this message translates to:
  /// **'Perlu revisi'**
  String get tuturAdatStatusNeedsRevision;

  /// No description provided for @tuturAdatStatusPending.
  ///
  /// In id, this message translates to:
  /// **'Menunggu'**
  String get tuturAdatStatusPending;

  /// No description provided for @tuturAdatLoginFirstTitle.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu'**
  String get tuturAdatLoginFirstTitle;

  /// No description provided for @tuturAdatLoginContributeBody.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk mengusulkan Tutur Adat.'**
  String get tuturAdatLoginContributeBody;

  /// No description provided for @tuturAdatLoginMyContributionsBody.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk melihat usulan Tutur Adat kamu.'**
  String get tuturAdatLoginMyContributionsBody;

  /// Body sheet login sebelum clap Tutur Adat
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk memberi apresiasi pada entri ini.'**
  String get tuturAdatClapLoginBody;

  /// Semantics tombol clap Tutur Adat
  ///
  /// In id, this message translates to:
  /// **'Apresiasi Tutur Adat: {total} clap, kamu memberi {mine}'**
  String tuturAdatClapSemantics(String total, String mine);

  /// Label clap yang sudah diberikan user pada Tutur Adat
  ///
  /// In id, this message translates to:
  /// **'({count} dari kamu)'**
  String tuturAdatClapYours(String count);

  /// No description provided for @tuturAdatReportTitle.
  ///
  /// In id, this message translates to:
  /// **'Laporkan Tutur Adat'**
  String get tuturAdatReportTitle;

  /// No description provided for @tuturAdatReportBody.
  ///
  /// In id, this message translates to:
  /// **'Pilih alasan laporan. Kami akan meninjau.'**
  String get tuturAdatReportBody;

  /// Alasan laporan misinformation khusus Tutur Adat
  ///
  /// In id, this message translates to:
  /// **'Informasi keliru'**
  String get tuturAdatReportMisinformation;

  /// Label jenis aktivitas Tutur Adat di feed
  ///
  /// In id, this message translates to:
  /// **'Tutur Adat'**
  String get feedKindTuturAdat;

  /// CTA buka detail Tutur Adat dari feed
  ///
  /// In id, this message translates to:
  /// **'Lihat Tutur Adat'**
  String get feedCtaSeeTuturAdat;

  /// Subtitle CoverHero halaman Tutur Adat
  ///
  /// In id, this message translates to:
  /// **'Catatan adat, peribahasa, dan idiom Melayu Sambas.'**
  String get tuturAdatHeroSubtitle;

  /// Label aksesibilitas gambar hero daftar Tutur Adat
  ///
  /// In id, this message translates to:
  /// **'Ilustrasi warga menjaga tutur adat Melayu Sambas'**
  String get tuturAdatHeroSemantics;

  /// Chip aksi usul entri Tutur Adat baru di hub; pecah 2 baris di kolom 48px
  ///
  /// In id, this message translates to:
  /// **'Tambah\nTuturan'**
  String get tuturAdatChipCatatanBaru;

  /// Label chip hub: pecah suku kata agar muat 2 baris di kolom 48px
  ///
  /// In id, this message translates to:
  /// **'Peri-\nBahasa'**
  String get tuturAdatChipPeribahasa;

  /// Label chip hub Pantang Larang (coming soon)
  ///
  /// In id, this message translates to:
  /// **'Pantang\nLarang'**
  String get tuturAdatChipPantangLarang;

  /// Label chip hub Pepatah (coming soon)
  ///
  /// In id, this message translates to:
  /// **'Pepatah'**
  String get tuturAdatChipPepatah;

  /// Badge kecil pada chip Tutur Adat yang belum dibuka
  ///
  /// In id, this message translates to:
  /// **'Soon'**
  String get tuturAdatChipSoon;

  /// Placeholder search listing phrase
  ///
  /// In id, this message translates to:
  /// **'Cari {type}...'**
  String tuturAdatPhraseSearchPlaceholder(String type);

  /// No description provided for @tuturAdatPhraseLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat daftar'**
  String get tuturAdatPhraseLoadFailed;

  /// Judul empty state listing phrase
  ///
  /// In id, this message translates to:
  /// **'Belum ada {type}'**
  String tuturAdatPhraseEmptyTitle(String type);

  /// Body empty state listing phrase
  ///
  /// In id, this message translates to:
  /// **'Belum ada {type} di sini. Kamu bisa mengusulkan yang pertama.'**
  String tuturAdatPhraseEmptyBody(String type);

  /// Body sheet login sebelum usul peribahasa/idiom
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk mengusulkan entri ini.'**
  String get tuturAdatPhraseLoginContributeBody;

  /// Judul form usul phrase generik
  ///
  /// In id, this message translates to:
  /// **'Usulkan {type}'**
  String tuturAdatPhraseContributeTitle(String type);

  /// Hint field teks entri phrase
  ///
  /// In id, this message translates to:
  /// **'Tulis {type} di sini'**
  String tuturAdatPhraseEntryPlaceholder(String type);

  /// No description provided for @tuturAdatPhraseMaknaLabel.
  ///
  /// In id, this message translates to:
  /// **'Makna'**
  String get tuturAdatPhraseMaknaLabel;

  /// No description provided for @tuturAdatPhraseMaknaPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Arti atau penjelasan singkat'**
  String get tuturAdatPhraseMaknaPlaceholder;

  /// No description provided for @tuturAdatPhraseFieldRequired.
  ///
  /// In id, this message translates to:
  /// **'Teks entri dan makna wajib diisi'**
  String get tuturAdatPhraseFieldRequired;

  /// No description provided for @tuturAdatPhraseSubmitting.
  ///
  /// In id, this message translates to:
  /// **'Mengirim...'**
  String get tuturAdatPhraseSubmitting;

  /// No description provided for @tuturAdatPhraseSubmitSuccess.
  ///
  /// In id, this message translates to:
  /// **'Usulan terkirim. Menunggu tinjauan.'**
  String get tuturAdatPhraseSubmitSuccess;

  /// No description provided for @tuturAdatPhraseSubmitFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengirim usulan. Coba lagi ya.'**
  String get tuturAdatPhraseSubmitFailed;

  /// Judul sheet konfirmasi mute Jinye
  ///
  /// In id, this message translates to:
  /// **'Bisukan Jinye?'**
  String get jinyeMuteConfirmTitle;

  /// Isi sheet konfirmasi mute Jinye
  ///
  /// In id, this message translates to:
  /// **'Jinye dari {name} tidak muncul di list, circle, dan activity Jinye kamu. Chat tetap ada. Mereka tidak diberi tahu.'**
  String jinyeMuteConfirmBody(String name);

  /// CTA konfirmasi mute Jinye
  ///
  /// In id, this message translates to:
  /// **'Bisukan Jinye'**
  String get jinyeMuteConfirmAction;

  /// Toast sukses mute Jinye
  ///
  /// In id, this message translates to:
  /// **'Jinye author dibisukan'**
  String get jinyeMuteSent;

  /// Toast wajib login sebelum mute Jinye
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu ya untuk membisukan Jinye'**
  String get jinyeMuteLoginFirst;

  /// Toast self-mute ditolak
  ///
  /// In id, this message translates to:
  /// **'Kamu tidak bisa membisukan akun sendiri'**
  String get jinyeMuteSelfDenied;

  /// Toast gagal mute Jinye
  ///
  /// In id, this message translates to:
  /// **'Gagal membisukan Jinye'**
  String get jinyeMuteFailed;

  /// Toast gagal unmute Jinye
  ///
  /// In id, this message translates to:
  /// **'Gagal membuka bisu Jinye'**
  String get jinyeUnmuteFailed;

  /// Error muat list mute Jinye
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat daftar bisu Jinye'**
  String get jinyeMuteListFailed;

  /// Label tombol mute di detail Jinye
  ///
  /// In id, this message translates to:
  /// **'Bisukan Jinye'**
  String get jinyeMuteAction;

  /// Tile pengaturan daftar mute Jinye
  ///
  /// In id, this message translates to:
  /// **'Jinye dibisukan'**
  String get settingsMutedJinyeUsers;

  /// Judul halaman daftar mute Jinye
  ///
  /// In id, this message translates to:
  /// **'Jinye dibisukan'**
  String get settingsMutedJinyeUsersTitle;

  /// Empty state daftar mute Jinye
  ///
  /// In id, this message translates to:
  /// **'Belum ada author Jinye yang kamu bisukan'**
  String get settingsMutedJinyeUsersEmpty;

  /// Tombol unmute di settings
  ///
  /// In id, this message translates to:
  /// **'Buka bisu'**
  String get settingsMutedJinyeUsersUnmute;

  /// Toast sukses unmute Jinye
  ///
  /// In id, this message translates to:
  /// **'Bisu Jinye dibuka'**
  String get settingsMutedJinyeUsersUnmuted;

  /// Toast saat bereaksi pantun tanpa login
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk bereaksi'**
  String get pantunReactionLoginFirst;

  /// Semantics long-press reaksi pantun
  ///
  /// In id, this message translates to:
  /// **'Tahan untuk bereaksi pada pantun ini'**
  String get pantunReactionLongPressHint;

  /// Hint bar reaksi pantun kosong
  ///
  /// In id, this message translates to:
  /// **'Tahan ❤️ untuk pilih emoji lain'**
  String get pantunReactionRowHint;

  /// Semantics tombol love pantun
  ///
  /// In id, this message translates to:
  /// **'Bereaksi cinta, tahan untuk emoji lain'**
  String get pantunReactionLoveSemantics;

  /// Toast gagal simpan reaksi pantun
  ///
  /// In id, this message translates to:
  /// **'Reaksi belum tersimpan, coba lagi'**
  String get pantunReactionFailed;

  /// Toast guest sebelum react komentar
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk bereaksi'**
  String get commentReactionLoginFirst;

  /// Semantics tombol love reaksi komentar
  ///
  /// In id, this message translates to:
  /// **'Bereaksi cinta, tahan untuk emoji lain'**
  String get commentReactionLoveSemantics;

  /// Toast gagal simpan reaksi komentar
  ///
  /// In id, this message translates to:
  /// **'Reaksi belum tersimpan, coba lagi'**
  String get commentReactionFailed;

  /// Banner saat poll rev server lebih baru dari cache lokal.
  ///
  /// In id, this message translates to:
  /// **'Ada perubahan dari anggota lain'**
  String get bejelujorRemoteChangesBanner;

  /// Subtitle banner remote changes.
  ///
  /// In id, this message translates to:
  /// **'Ketuk Muat ulang untuk menarik perubahan terbaru.'**
  String get bejelujorRemoteChangesHint;

  /// CTA banner remote changes: pull+flush.
  ///
  /// In id, this message translates to:
  /// **'Muat ulang'**
  String get bejelujorRemoteChangesReload;

  /// Semantics tombol titik tiga di header sidebar landscape; buka menu aksi tab (tema, notifikasi, refresh, dll)
  ///
  /// In id, this message translates to:
  /// **'Aksi lainnya'**
  String get shellMoreActions;

  /// No description provided for @shellActionRefresh.
  ///
  /// In id, this message translates to:
  /// **'Muat ulang'**
  String get shellActionRefresh;

  /// No description provided for @shellActionThemeToLight.
  ///
  /// In id, this message translates to:
  /// **'Mode terang'**
  String get shellActionThemeToLight;

  /// No description provided for @shellActionThemeToDark.
  ///
  /// In id, this message translates to:
  /// **'Mode gelap'**
  String get shellActionThemeToDark;

  /// Tile Cari di menu titik tiga sidebar landscape (#518)
  ///
  /// In id, this message translates to:
  /// **'Cari'**
  String get shellActionSearch;

  /// Judul halaman hub pencarian (#518)
  ///
  /// In id, this message translates to:
  /// **'Cari'**
  String get searchHubTitle;

  /// Semantics tombol cari di header beranda (#518)
  ///
  /// In id, this message translates to:
  /// **'Cari'**
  String get searchHeaderSemantics;

  /// Hint field hub pencarian (#518)
  ///
  /// In id, this message translates to:
  /// **'Cari tag, orang, kata, sosial, atau eksplorasi'**
  String get searchHubHint;

  /// No description provided for @searchHubChipAll.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get searchHubChipAll;

  /// No description provided for @searchHubChipHashtag.
  ///
  /// In id, this message translates to:
  /// **'Hashtag'**
  String get searchHubChipHashtag;

  /// No description provided for @searchHubChipPeople.
  ///
  /// In id, this message translates to:
  /// **'Warga'**
  String get searchHubChipPeople;

  /// No description provided for @searchHubChipWord.
  ///
  /// In id, this message translates to:
  /// **'Kamus'**
  String get searchHubChipWord;

  /// Chip kind content = Jinye/chat/diskusi (label Sosial)
  ///
  /// In id, this message translates to:
  /// **'Sosial'**
  String get searchHubChipContent;

  /// Chip kind explore = domain eksplorasi (#518)
  ///
  /// In id, this message translates to:
  /// **'Eksplorasi'**
  String get searchHubChipExplore;

  /// Judul drawer filter jenis hasil hub Cari
  ///
  /// In id, this message translates to:
  /// **'Filter'**
  String get searchHubFilterDrawerTitle;

  /// Judul section jenis hasil di drawer filter hub Cari
  ///
  /// In id, this message translates to:
  /// **'Hasil pencarian untuk:'**
  String get searchHubFilterKindSection;

  /// Semantics tombol buka drawer filter hub Cari
  ///
  /// In id, this message translates to:
  /// **'Filter jenis pencarian'**
  String get searchHubFilterOpen;

  /// Label ringkas filter aktif di bawah field Cari
  ///
  /// In id, this message translates to:
  /// **'Filter: {kind}'**
  String searchHubFilterActiveLabel(String kind);

  /// No description provided for @searchHubSectionHashtag.
  ///
  /// In id, this message translates to:
  /// **'Hashtag'**
  String get searchHubSectionHashtag;

  /// No description provided for @searchHubSectionPeople.
  ///
  /// In id, this message translates to:
  /// **'Warga'**
  String get searchHubSectionPeople;

  /// No description provided for @searchHubSectionWord.
  ///
  /// In id, this message translates to:
  /// **'Kamus'**
  String get searchHubSectionWord;

  /// No description provided for @searchHubSectionContent.
  ///
  /// In id, this message translates to:
  /// **'Sosial'**
  String get searchHubSectionContent;

  /// Judul section kind explore di hasil Semua
  ///
  /// In id, this message translates to:
  /// **'Eksplorasi'**
  String get searchHubSectionExplore;

  /// Judul fallback item explore tanpa preview
  ///
  /// In id, this message translates to:
  /// **'Eksplorasi'**
  String get searchHubExploreFallback;

  /// Judul daftar trending di empty hub (#518)
  ///
  /// In id, this message translates to:
  /// **'Sedang dibicarakan'**
  String get searchHubTrendingTitle;

  /// Empty hub saat belum ada snapshot trending (#518)
  ///
  /// In id, this message translates to:
  /// **'Belum ada hal menarik yang dibahas warga'**
  String get searchHubEmptyTrending;

  /// Empty hasil pencarian hub (#518)
  ///
  /// In id, this message translates to:
  /// **'Tidak ketemu. Coba kata lain.'**
  String get searchHubEmptyResults;

  /// Error hub pencarian / trending (#518)
  ///
  /// In id, this message translates to:
  /// **'Pencarian gagal dimuat. Coba lagi sebentar.'**
  String get searchHubError;

  /// Tombol retry hub pencarian (#518)
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get searchHubRetry;

  /// CTA ganti chip kind dari preview Semua (#518)
  ///
  /// In id, this message translates to:
  /// **'Lihat semua'**
  String get searchHubSeeAll;

  /// Subtitle item trending; count = recent_authors
  ///
  /// In id, this message translates to:
  /// **'{count} warga baru-baru ini'**
  String searchHubTrendingAuthors(int count);

  /// Judul fallback item content tanpa preview (#518)
  ///
  /// In id, this message translates to:
  /// **'Konten'**
  String get searchHubContentFallback;

  /// Tooltip tombol pegman di peta wilayah
  ///
  /// In id, this message translates to:
  /// **'Seret ke peta untuk Street View'**
  String get exploreStreetViewTooltip;

  /// Toast saat tombol pegman cuma di-tap
  ///
  /// In id, this message translates to:
  /// **'Tahan lalu seret ke jalan di peta, lepas untuk buka Street View.'**
  String get exploreStreetViewHint;

  /// Judul bottom sheet setelah pegman dilepas
  ///
  /// In id, this message translates to:
  /// **'Lihat sekitar'**
  String get exploreStreetViewSheetTitle;

  /// Judul baris Street View, Maps, dan Rute di sheet pegman
  ///
  /// In id, this message translates to:
  /// **'Google Maps'**
  String get exploreStreetViewMapsLabel;

  /// Tombol buka Street View. Judul baris sudah menyebut Google Maps.
  ///
  /// In id, this message translates to:
  /// **'Street View'**
  String get exploreStreetViewOpen;

  /// Tombol buka titik di peta Google Maps, bukan panorama
  ///
  /// In id, this message translates to:
  /// **'Maps'**
  String get exploreStreetViewOpenMap;

  /// Tombol buka petunjuk arah Google Maps ke titik terpilih
  ///
  /// In id, this message translates to:
  /// **'Rute'**
  String get exploreStreetViewOpenRoute;

  /// Label grup aksi usul di sheet titik pegman
  ///
  /// In id, this message translates to:
  /// **'Usulkan dari titik ini'**
  String get exploreStreetViewProposeLabel;

  /// Tombol usul wisata di sheet titik pegman. Label pendek, sama menu Eksplorasi.
  ///
  /// In id, this message translates to:
  /// **'Wisata'**
  String get exploreStreetViewProposePlace;

  /// Tombol usul usaha di sheet titik pegman. Label pendek, sama menu Eksplorasi.
  ///
  /// In id, this message translates to:
  /// **'Usaha'**
  String get exploreStreetViewProposeUsaha;

  /// Atribusi ODbL data jalan bundel untuk snap Street View
  ///
  /// In id, this message translates to:
  /// **'Data jalan: (c) kontributor OpenStreetMap'**
  String get exploreStreetViewOsmCredit;

  /// Toast data jalan bundel gagal dibaca
  ///
  /// In id, this message translates to:
  /// **'Data jalan gagal dimuat. Coba lagi sebentar.'**
  String get exploreStreetViewLoadFailed;

  /// Toast launch Google Maps gagal
  ///
  /// In id, this message translates to:
  /// **'Google Maps tidak bisa dibuka. Coba lagi nanti.'**
  String get exploreStreetViewOpenFailed;

  /// Isi bottom sheet konfirmasi Street View; meters = jarak snap ke jalan dalam meter
  ///
  /// In id, this message translates to:
  /// **'Street View dibuka di jalan terdekat, sekitar {meters} m dari titik ini.'**
  String exploreStreetViewSheetBody(int meters);

  /// Isi bottom sheet Street View saat titik lepas jauh dari jalan (mis. area wisata); meters = jarak ke jalan terdekat
  ///
  /// In id, this message translates to:
  /// **'Lokasi ini berjarak sekitar {meters} m dari jalan terdekat.'**
  String exploreStreetViewSheetFarBody(int meters);

  /// Badge dengan spinner di peta Wilayah saat batas desa kecamatan terpilih sedang dimuat
  ///
  /// In id, this message translates to:
  /// **'Memuat batas desa'**
  String get wilayahDesaBoundaryLoading;

  /// Judul header timeline hashtag; tag tanpa #
  ///
  /// In id, this message translates to:
  /// **'#{tag}'**
  String hashtagTimelineTitle(String tag);

  /// Empty state timeline hashtag
  ///
  /// In id, this message translates to:
  /// **'Belum ada unggahan dengan tag ini.'**
  String get hashtagTimelineEmpty;

  /// Error state timeline hashtag
  ///
  /// In id, this message translates to:
  /// **'Timeline gagal dimuat. Coba lagi sebentar.'**
  String get hashtagTimelineError;

  /// Tombol retry timeline hashtag
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get hashtagTimelineRetry;

  /// Label jenis item timeline: jinye
  ///
  /// In id, this message translates to:
  /// **'Jinye'**
  String get hashtagTimelineKindJinye;

  /// Label jenis item timeline: chat publik
  ///
  /// In id, this message translates to:
  /// **'Obrolan'**
  String get hashtagTimelineKindChat;

  /// Label jenis item timeline: komentar
  ///
  /// In id, this message translates to:
  /// **'Komentar'**
  String get hashtagTimelineKindComment;

  /// Label jenis item timeline: pantun
  ///
  /// In id, this message translates to:
  /// **'Pantun'**
  String get hashtagTimelineKindPantun;

  /// Label jenis item timeline: balasan pantun
  ///
  /// In id, this message translates to:
  /// **'Balasan pantun'**
  String get hashtagTimelineKindPantunReply;

  /// Label jenis item timeline: diskusi
  ///
  /// In id, this message translates to:
  /// **'Diskusi'**
  String get hashtagTimelineKindDiscussion;

  /// Label jenis item timeline: balasan diskusi
  ///
  /// In id, this message translates to:
  /// **'Balasan diskusi'**
  String get hashtagTimelineKindDiscussionReply;

  /// Label jenis item timeline: Bekesah
  ///
  /// In id, this message translates to:
  /// **'Bekesah'**
  String get hashtagTimelineKindBekesah;

  /// Tombol ikuti di profil orang lain
  ///
  /// In id, this message translates to:
  /// **'Ikuti'**
  String get profileFollowAction;

  /// Tombol saat sudah mengikuti; ketuk untuk berhenti
  ///
  /// In id, this message translates to:
  /// **'Mengikuti'**
  String get profileFollowingAction;

  /// Label hitungan pengikut di profil
  ///
  /// In id, this message translates to:
  /// **'pengikut'**
  String get profileFollowersLabel;

  /// Label hitungan akun yang diikuti di profil
  ///
  /// In id, this message translates to:
  /// **'mengikuti'**
  String get profileFollowingLabel;

  /// Judul sheet konfirmasi berhenti mengikuti
  ///
  /// In id, this message translates to:
  /// **'Berhenti mengikuti?'**
  String get profileUnfollowConfirmTitle;

  /// Isi sheet konfirmasi berhenti mengikuti
  ///
  /// In id, this message translates to:
  /// **'Kamu tidak akan lagi mengikuti {name}.'**
  String profileUnfollowConfirmBody(String name);

  /// Tombol konfirmasi berhenti mengikuti
  ///
  /// In id, this message translates to:
  /// **'Berhenti mengikuti'**
  String get profileUnfollowConfirmAction;

  /// Judul saklar notifikasi Bekesah saat mengikuti
  ///
  /// In id, this message translates to:
  /// **'Notifikasi Bekesah'**
  String get profileFollowNotifyTitle;

  /// Subjudul singkat saklar notifikasi Bekesah
  ///
  /// In id, this message translates to:
  /// **'Kabari saat ada Bekesah baru'**
  String get profileFollowNotifySubtitle;

  /// Tombol lonceng+gear di app bar profil publik (sudah mengikuti)
  ///
  /// In id, this message translates to:
  /// **'Atur notifikasi dari profil ini'**
  String get profileFollowNotifyAppBarSemantics;

  /// Toast wajib login sebelum ikuti
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu ya untuk mengikuti'**
  String get profileFollowLoginFirst;

  /// Error generik ikuti pengguna
  ///
  /// In id, this message translates to:
  /// **'Gagal mengikuti. Coba lagi.'**
  String get profileFollowFailed;

  /// Error generik berhenti mengikuti
  ///
  /// In id, this message translates to:
  /// **'Gagal berhenti mengikuti. Coba lagi.'**
  String get profileUnfollowFailed;

  /// Error generik ubah notifikasi Bekesah
  ///
  /// In id, this message translates to:
  /// **'Gagal mengubah notifikasi Bekesah. Coba lagi.'**
  String get profileFollowNotifyFailed;

  /// No description provided for @bekesahTitle.
  ///
  /// In id, this message translates to:
  /// **'Bekesah'**
  String get bekesahTitle;

  /// No description provided for @bekesahComposeTitle.
  ///
  /// In id, this message translates to:
  /// **'Tulis Bekesah'**
  String get bekesahComposeTitle;

  /// Empty state feed Bekesah saat daftar following kosong
  ///
  /// In id, this message translates to:
  /// **'Ikuti seseorang dulu supaya Bekesah-nya muncul di sini'**
  String get bekesahEmptyFollowing;

  /// Guest CTA di chip Bekesah beranda
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk melihat Bekesah dari orang yang kamu ikuti'**
  String get bekesahLoginRequired;

  /// No description provided for @bekesahComposeCta.
  ///
  /// In id, this message translates to:
  /// **'Kirim'**
  String get bekesahComposeCta;

  /// No description provided for @bekesahSending.
  ///
  /// In id, this message translates to:
  /// **'Mengirim...'**
  String get bekesahSending;

  /// Hint field tulis Bekesah: tagar dan tebal markdown
  ///
  /// In id, this message translates to:
  /// **'Tulis di sini. Pakai #tag dan **tebal**.'**
  String get bekesahComposeHint;

  /// No description provided for @bekesahLocationAdd.
  ///
  /// In id, this message translates to:
  /// **'Tambah lokasi'**
  String get bekesahLocationAdd;

  /// No description provided for @bekesahLocationOptional.
  ///
  /// In id, this message translates to:
  /// **'Opsional'**
  String get bekesahLocationOptional;

  /// No description provided for @bekesahLocationPinned.
  ///
  /// In id, this message translates to:
  /// **'Lokasi dipilih'**
  String get bekesahLocationPinned;

  /// No description provided for @bekesahLocationLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama tempat'**
  String get bekesahLocationLabel;

  /// No description provided for @bekesahLocationLabelHint.
  ///
  /// In id, this message translates to:
  /// **'Opsional, mis. nama pasar'**
  String get bekesahLocationLabelHint;

  /// Aksi sheet: buka ulang picker pin lokasi Bekesah
  ///
  /// In id, this message translates to:
  /// **'Ubah pin'**
  String get bekesahLocationChangePin;

  /// Aksi sheet: edit nama tempat opsional Bekesah
  ///
  /// In id, this message translates to:
  /// **'Edit label'**
  String get bekesahLocationEditLabel;

  /// Aksi sheet: hapus pin lokasi dari draft Bekesah
  ///
  /// In id, this message translates to:
  /// **'Hapus pin'**
  String get bekesahLocationRemovePin;

  /// No description provided for @bekesahHasImage.
  ///
  /// In id, this message translates to:
  /// **'Ada gambar'**
  String get bekesahHasImage;

  /// Judul sheet konfirmasi hapus Bekesah milik sendiri
  ///
  /// In id, this message translates to:
  /// **'Hapus Bekesah ini?'**
  String get bekesahDeleteTitle;

  /// No description provided for @bekesahDeleteBody.
  ///
  /// In id, this message translates to:
  /// **'Bekesah ini tidak akan tampil lagi.'**
  String get bekesahDeleteBody;

  /// No description provided for @bekesahDeleted.
  ///
  /// In id, this message translates to:
  /// **'Bekesah dihapus.'**
  String get bekesahDeleted;

  /// No description provided for @bekesahDeleteFailed.
  ///
  /// In id, this message translates to:
  /// **'Bekesah belum terhapus. Coba lagi ya.'**
  String get bekesahDeleteFailed;

  /// No description provided for @bekesahLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Bekesah belum bisa dimuat. Coba lagi ya.'**
  String get bekesahLoadFailed;

  /// No description provided for @bekesahSendFailed.
  ///
  /// In id, this message translates to:
  /// **'Bekesah belum terkirim. Coba lagi ya.'**
  String get bekesahSendFailed;

  /// No description provided for @bekesahResponseIncomplete.
  ///
  /// In id, this message translates to:
  /// **'Respons Bekesah tidak lengkap.'**
  String get bekesahResponseIncomplete;

  /// No description provided for @bekesahConnectionFailed.
  ///
  /// In id, this message translates to:
  /// **'Koneksi gagal. Coba lagi ya.'**
  String get bekesahConnectionFailed;

  /// No description provided for @bekesahRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get bekesahRetry;

  /// No description provided for @bekesahOpenMap.
  ///
  /// In id, this message translates to:
  /// **'Buka lokasi di peta'**
  String get bekesahOpenMap;

  /// No description provided for @bekesahValidationBodyMax.
  ///
  /// In id, this message translates to:
  /// **'Teks maksimal 4000 karakter.'**
  String get bekesahValidationBodyMax;

  /// No description provided for @bekesahValidationLabelMax.
  ///
  /// In id, this message translates to:
  /// **'Label lokasi maksimal 80 karakter.'**
  String get bekesahValidationLabelMax;

  /// No description provided for @bekesahValidationPair.
  ///
  /// In id, this message translates to:
  /// **'Latitude dan longitude harus diisi bersamaan.'**
  String get bekesahValidationPair;

  /// No description provided for @bekesahValidationCoords.
  ///
  /// In id, this message translates to:
  /// **'Koordinat lokasi tidak valid.'**
  String get bekesahValidationCoords;

  /// No description provided for @bekesahValidationLabelNeedsPin.
  ///
  /// In id, this message translates to:
  /// **'Label lokasi butuh pin di peta.'**
  String get bekesahValidationLabelNeedsPin;

  /// No description provided for @bekesahValidationHtml.
  ///
  /// In id, this message translates to:
  /// **'HTML dan skrip tidak boleh dipakai di Bekesah.'**
  String get bekesahValidationHtml;

  /// No description provided for @bekesahValidationHeading.
  ///
  /// In id, this message translates to:
  /// **'Judul dan tabel belum bisa dipakai di Bekesah.'**
  String get bekesahValidationHeading;

  /// No description provided for @bekesahValidationImageHost.
  ///
  /// In id, this message translates to:
  /// **'Ada URL gambar yang tidak didukung.'**
  String get bekesahValidationImageHost;

  /// No description provided for @bekesahValidationEmpty.
  ///
  /// In id, this message translates to:
  /// **'Isi teks, gambar, atau pin lokasi dulu ya.'**
  String get bekesahValidationEmpty;

  /// Label footer yang membuka sheet komentar Bekesah
  ///
  /// In id, this message translates to:
  /// **'{count, plural, =0{Komentar} other{Komentar ({count})}}'**
  String bekesahCommentsEntry(int count);

  /// No description provided for @bekesahCommentsEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada komentar.'**
  String get bekesahCommentsEmpty;

  /// No description provided for @bekesahCommentHint.
  ///
  /// In id, this message translates to:
  /// **'Tulis komentar'**
  String get bekesahCommentHint;

  /// No description provided for @bekesahCommentEmpty.
  ///
  /// In id, this message translates to:
  /// **'Isi komentar dulu ya.'**
  String get bekesahCommentEmpty;

  /// No description provided for @bekesahCommentTooLong.
  ///
  /// In id, this message translates to:
  /// **'Komentar maksimal 500 karakter.'**
  String get bekesahCommentTooLong;

  /// No description provided for @bekesahCommentFailed.
  ///
  /// In id, this message translates to:
  /// **'Komentar belum terkirim. Coba lagi ya.'**
  String get bekesahCommentFailed;

  /// No description provided for @bekesahReactionLogin.
  ///
  /// In id, this message translates to:
  /// **'Masuk dulu untuk bereaksi.'**
  String get bekesahReactionLogin;

  /// No description provided for @bekesahReactionFailed.
  ///
  /// In id, this message translates to:
  /// **'Reaksi belum tersimpan. Coba lagi ya.'**
  String get bekesahReactionFailed;

  /// No description provided for @bekesahReactionLove.
  ///
  /// In id, this message translates to:
  /// **'Suka'**
  String get bekesahReactionLove;

  /// No description provided for @bekesahReactionHint.
  ///
  /// In id, this message translates to:
  /// **'Tahan untuk pilih reaksi'**
  String get bekesahReactionHint;

  /// No description provided for @bekesahRepost.
  ///
  /// In id, this message translates to:
  /// **'Bagikan ulang'**
  String get bekesahRepost;

  /// No description provided for @bekesahUnrepost.
  ///
  /// In id, this message translates to:
  /// **'Batalkan bagikan ulang'**
  String get bekesahUnrepost;

  /// No description provided for @bekesahReposted.
  ///
  /// In id, this message translates to:
  /// **'Bekesah dibagikan ulang.'**
  String get bekesahReposted;

  /// No description provided for @bekesahUnreposted.
  ///
  /// In id, this message translates to:
  /// **'Bagikan ulang dibatalkan.'**
  String get bekesahUnreposted;

  /// No description provided for @bekesahRepostFailed.
  ///
  /// In id, this message translates to:
  /// **'Belum bisa membagikan ulang. Coba lagi ya.'**
  String get bekesahRepostFailed;

  /// No description provided for @bekesahAlreadyReposted.
  ///
  /// In id, this message translates to:
  /// **'Kamu sudah membagikan ulang Bekesah ini.'**
  String get bekesahAlreadyReposted;

  /// No description provided for @bekesahIsRepost.
  ///
  /// In id, this message translates to:
  /// **'Membagikan ulang'**
  String get bekesahIsRepost;

  /// No description provided for @bekesahOpenOriginal.
  ///
  /// In id, this message translates to:
  /// **'Lihat Bekesah asli'**
  String get bekesahOpenOriginal;

  /// No description provided for @notificationTypeBekesah.
  ///
  /// In id, this message translates to:
  /// **'Bekesah baru'**
  String get notificationTypeBekesah;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'id':
      {
        switch (locale.countryCode) {
          case 'SBS':
            return AppLocalizationsIdSbs();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
