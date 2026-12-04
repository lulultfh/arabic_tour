import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('ar'),
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @myProfile.
  ///
  /// In id, this message translates to:
  /// **'Profil Saya'**
  String get myProfile;

  /// No description provided for @editProfile.
  ///
  /// In id, this message translates to:
  /// **'Edit Profil'**
  String get editProfile;

  /// No description provided for @favourites.
  ///
  /// In id, this message translates to:
  /// **'Favorit'**
  String get favourites;

  /// No description provided for @downloads.
  ///
  /// In id, this message translates to:
  /// **'Unduhan'**
  String get downloads;

  /// No description provided for @myReviews.
  ///
  /// In id, this message translates to:
  /// **'Ulasan Saya'**
  String get myReviews;

  /// No description provided for @noReviewsYet.
  ///
  /// In id, this message translates to:
  /// **'Kamu belum punya ulasan.'**
  String get noReviewsYet;

  /// No description provided for @subscription.
  ///
  /// In id, this message translates to:
  /// **'Langganan'**
  String get subscription;

  /// No description provided for @manageSubscription.
  ///
  /// In id, this message translates to:
  /// **'Kelola paket langgananmu'**
  String get manageSubscription;

  /// No description provided for @preferences.
  ///
  /// In id, this message translates to:
  /// **'Preferensi'**
  String get preferences;

  /// No description provided for @language.
  ///
  /// In id, this message translates to:
  /// **'Bahasa'**
  String get language;

  /// No description provided for @location.
  ///
  /// In id, this message translates to:
  /// **'Lokasi'**
  String get location;

  /// No description provided for @support.
  ///
  /// In id, this message translates to:
  /// **'Bantuan'**
  String get support;

  /// No description provided for @helpFaq.
  ///
  /// In id, this message translates to:
  /// **'Pusat Bantuan & FAQ'**
  String get helpFaq;

  /// No description provided for @aboutTerms.
  ///
  /// In id, this message translates to:
  /// **'Tentang Kami & Syarat Ketentuan'**
  String get aboutTerms;

  /// No description provided for @appData.
  ///
  /// In id, this message translates to:
  /// **'Data Aplikasi'**
  String get appData;

  /// No description provided for @clearCache.
  ///
  /// In id, this message translates to:
  /// **'Hapus Cache'**
  String get clearCache;

  /// No description provided for @clearHistory.
  ///
  /// In id, this message translates to:
  /// **'Hapus Riwayat'**
  String get clearHistory;

  /// No description provided for @clearCacheDescription.
  ///
  /// In id, this message translates to:
  /// **'Hapus cache gambar sementara yang tersimpan di memori aplikasi. Data akun tidak akan terpengaruh.'**
  String get clearCacheDescription;

  /// No description provided for @confirmClearCache.
  ///
  /// In id, this message translates to:
  /// **'Cache gambar sementara akan dihapus. Lanjutkan?'**
  String get confirmClearCache;

  /// No description provided for @cacheClearedMessage.
  ///
  /// In id, this message translates to:
  /// **'Cache gambar berhasil dihapus.'**
  String get cacheClearedMessage;

  /// No description provided for @clearHistoryDescription.
  ///
  /// In id, this message translates to:
  /// **'Daftar ini berisi halaman destinasi, hotel, restoran yang pernah dibuka dan kata pencarian.'**
  String get clearHistoryDescription;

  /// No description provided for @confirmClearHistory.
  ///
  /// In id, this message translates to:
  /// **'Semua riwayat halaman yang dibuka dan pencarian akan dihapus dari perangkat ini.'**
  String get confirmClearHistory;

  /// No description provided for @historyClearedMessage.
  ///
  /// In id, this message translates to:
  /// **'Riwayat berhasil dihapus.'**
  String get historyClearedMessage;

  /// No description provided for @noHistoryEntries.
  ///
  /// In id, this message translates to:
  /// **'Belum ada riwayat halaman atau pencarian.'**
  String get noHistoryEntries;

  /// No description provided for @searchHistoryLabel.
  ///
  /// In id, this message translates to:
  /// **'Pencarian'**
  String get searchHistoryLabel;

  /// No description provided for @visitedPageLabel.
  ///
  /// In id, this message translates to:
  /// **'Halaman dibuka'**
  String get visitedPageLabel;

  /// No description provided for @logout.
  ///
  /// In id, this message translates to:
  /// **'Keluar'**
  String get logout;

  /// No description provided for @fullName.
  ///
  /// In id, this message translates to:
  /// **'Nama Lengkap'**
  String get fullName;

  /// No description provided for @enterYourName.
  ///
  /// In id, this message translates to:
  /// **'Masukkan nama Anda'**
  String get enterYourName;

  /// No description provided for @nameRequired.
  ///
  /// In id, this message translates to:
  /// **'Nama tidak boleh kosong'**
  String get nameRequired;

  /// No description provided for @phoneNumber.
  ///
  /// In id, this message translates to:
  /// **'Nomor Telepon'**
  String get phoneNumber;

  /// No description provided for @emailAddress.
  ///
  /// In id, this message translates to:
  /// **'Alamat E-mail'**
  String get emailAddress;

  /// No description provided for @nationality.
  ///
  /// In id, this message translates to:
  /// **'Kewarganegaraan'**
  String get nationality;

  /// No description provided for @selectNationality.
  ///
  /// In id, this message translates to:
  /// **'Pilih kewarganegaraan'**
  String get selectNationality;

  /// No description provided for @nationalityRequired.
  ///
  /// In id, this message translates to:
  /// **'Silakan pilih kewarganegaraan'**
  String get nationalityRequired;

  /// No description provided for @saveChanges.
  ///
  /// In id, this message translates to:
  /// **'Simpan Perubahan'**
  String get saveChanges;

  /// No description provided for @profileUpdated.
  ///
  /// In id, this message translates to:
  /// **'Profil berhasil diperbarui!'**
  String get profileUpdated;

  /// No description provided for @changeProfilePicture.
  ///
  /// In id, this message translates to:
  /// **'Ubah Foto Profil'**
  String get changeProfilePicture;

  /// No description provided for @searchCountry.
  ///
  /// In id, this message translates to:
  /// **'Cari negara'**
  String get searchCountry;

  /// No description provided for @aboutUsHeading.
  ///
  /// In id, this message translates to:
  /// **'Tentang Kami'**
  String get aboutUsHeading;

  /// No description provided for @aboutUsContent.
  ///
  /// In id, this message translates to:
  /// **'Selamat datang di Arabic Tour. Kami adalah aplikasi panduan wisata digital yang dirancang untuk menemani dan memudahkan perjalanan Anda dalam mengeksplorasi berbagai destinasi menarik dengan informasi yang akurat dan terpercaya. Melalui aplikasi ini, kami berkomitmen untuk memberikan pengalaman navigasi, layanan wisata, serta kemudahan akses informasi yang ramah pengguna bagi siapa saja yang ingin menikmati perjalanan wisata secara praktis dan menyenangkan.'**
  String get aboutUsContent;

  /// No description provided for @termsHeading.
  ///
  /// In id, this message translates to:
  /// **'Syarat & Ketentuan'**
  String get termsHeading;

  /// No description provided for @termsContent.
  ///
  /// In id, this message translates to:
  /// **'Dengan mengunduh, mendaftar, atau menggunakan aplikasi Arabic Tour, Anda dianggap telah membaca, memahami, dan menyetujui seluruh syarat dan ketentuan yang berlaku. Anda bertanggung jawab penuh atas kerahasiaan akun dan data pribadi Anda selama menggunakan layanan kami. Kami senantiasa berupaya menjaga keamanan informasi serta memberikan layanan terbaik, namun Arabic Tour tidak bertanggung jawab atas kendala di luar kendali wajar kami. Ketentuan ini dapat diperbarui sewaktu-waktu demi meningkatkan kenyamanan dan keamanan pengguna di dalam aplikasi.'**
  String get termsContent;

  /// No description provided for @chooseLanguage.
  ///
  /// In id, this message translates to:
  /// **'Pilih bahasa'**
  String get chooseLanguage;

  /// No description provided for @continueLabel.
  ///
  /// In id, this message translates to:
  /// **'Lanjutkan'**
  String get continueLabel;

  /// No description provided for @languageChangeLater.
  ///
  /// In id, this message translates to:
  /// **'Kamu bisa mengubahnya kapan saja di Pengaturan.'**
  String get languageChangeLater;

  /// No description provided for @onboardingSkip.
  ///
  /// In id, this message translates to:
  /// **'Lewati'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In id, this message translates to:
  /// **'Berikutnya'**
  String get onboardingNext;

  /// No description provided for @onboardingDiscoverTitle.
  ///
  /// In id, this message translates to:
  /// **'Jelajahi Indonesia'**
  String get onboardingDiscoverTitle;

  /// No description provided for @onboardingDiscoverDesc.
  ///
  /// In id, this message translates to:
  /// **'Temukan destinasi populer, atraksi terdekat, dan favorit lokal dalam satu tempat.'**
  String get onboardingDiscoverDesc;

  /// No description provided for @onboardingHalalTitle.
  ///
  /// In id, this message translates to:
  /// **'Wisata Ramah Muslim'**
  String get onboardingHalalTitle;

  /// No description provided for @onboardingHalalDesc.
  ///
  /// In id, this message translates to:
  /// **'Temukan makanan halal, masjid, jadwal salat, dan arah kiblat di mana pun kamu berada.'**
  String get onboardingHalalDesc;

  /// No description provided for @onboardingStartTitle.
  ///
  /// In id, this message translates to:
  /// **'Mulai Perjalananmu'**
  String get onboardingStartTitle;

  /// No description provided for @onboardingStartDesc.
  ///
  /// In id, this message translates to:
  /// **'Masuk untuk menyimpan favoritmu, atau jelajahi sebagai tamu.'**
  String get onboardingStartDesc;

  /// No description provided for @continueWithGoogle.
  ///
  /// In id, this message translates to:
  /// **'Lanjutkan dengan Google'**
  String get continueWithGoogle;

  /// No description provided for @continueWithApple.
  ///
  /// In id, this message translates to:
  /// **'Lanjutkan dengan Apple'**
  String get continueWithApple;

  /// No description provided for @continueWithEmail.
  ///
  /// In id, this message translates to:
  /// **'Lanjutkan dengan Email'**
  String get continueWithEmail;

  /// No description provided for @browseAsGuest.
  ///
  /// In id, this message translates to:
  /// **'Jelajahi sebagai Tamu'**
  String get browseAsGuest;

  /// No description provided for @loginTitle.
  ///
  /// In id, this message translates to:
  /// **'Masuk ke akun Anda'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Masukkan email dan kata sandi untuk melanjutkan.'**
  String get loginSubtitle;

  /// No description provided for @emailRequired.
  ///
  /// In id, this message translates to:
  /// **'Email tidak boleh kosong'**
  String get emailRequired;

  /// No description provided for @invalidEmailFormat.
  ///
  /// In id, this message translates to:
  /// **'Format email tidak valid'**
  String get invalidEmailFormat;

  /// No description provided for @password.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi'**
  String get password;

  /// No description provided for @passwordRequired.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi tidak boleh kosong'**
  String get passwordRequired;

  /// No description provided for @passwordMinLength.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi minimal 6 karakter'**
  String get passwordMinLength;

  /// No description provided for @forgotPassword.
  ///
  /// In id, this message translates to:
  /// **'Lupa kata sandi?'**
  String get forgotPassword;

  /// No description provided for @noAccount.
  ///
  /// In id, this message translates to:
  /// **'Belum punya akun? '**
  String get noAccount;

  /// No description provided for @signIn.
  ///
  /// In id, this message translates to:
  /// **'Masuk'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In id, this message translates to:
  /// **'Daftar'**
  String get signUp;

  /// No description provided for @loginSuccess.
  ///
  /// In id, this message translates to:
  /// **'Selamat datang kembali, {name}!'**
  String loginSuccess(Object name);

  /// No description provided for @registerTitle.
  ///
  /// In id, this message translates to:
  /// **'Buat akun'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Bergabung untuk menyimpan destinasi favoritmu.'**
  String get registerSubtitle;

  /// No description provided for @confirmPassword.
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi kata sandi'**
  String get confirmPassword;

  /// No description provided for @confirmPasswordRequired.
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi kata sandi tidak boleh kosong'**
  String get confirmPasswordRequired;

  /// No description provided for @passwordMismatch.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi tidak cocok'**
  String get passwordMismatch;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In id, this message translates to:
  /// **'Sudah punya akun? '**
  String get alreadyHaveAccount;

  /// No description provided for @registrationSuccess.
  ///
  /// In id, this message translates to:
  /// **'Registrasi berhasil!'**
  String get registrationSuccess;

  /// No description provided for @nameTooShort.
  ///
  /// In id, this message translates to:
  /// **'Nama minimal 2 karakter'**
  String get nameTooShort;

  /// No description provided for @invalidPhoneNumber.
  ///
  /// In id, this message translates to:
  /// **'Nomor telepon minimal 10 digit'**
  String get invalidPhoneNumber;

  /// No description provided for @errorHotelNotFound.
  ///
  /// In id, this message translates to:
  /// **'Hotel tidak ditemukan.'**
  String get errorHotelNotFound;

  /// No description provided for @errorHotelLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat data hotel. Silakan coba lagi.'**
  String get errorHotelLoadFailed;

  /// No description provided for @errorMenuLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat menu makanan hotel. Silakan coba lagi.'**
  String get errorMenuLoadFailed;

  /// No description provided for @errorDestinationNotFound.
  ///
  /// In id, this message translates to:
  /// **'Destinasi tidak ditemukan.'**
  String get errorDestinationNotFound;

  /// No description provided for @errorDestinationLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat data destinasi. Silakan coba lagi.'**
  String get errorDestinationLoadFailed;

  /// No description provided for @errorUnauthorized.
  ///
  /// In id, this message translates to:
  /// **'Kamu tidak memiliki izin mengakses data ini.'**
  String get errorUnauthorized;

  /// No description provided for @errorDataUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Data belum tersedia.'**
  String get errorDataUnavailable;

  /// No description provided for @errorDataStructure.
  ///
  /// In id, this message translates to:
  /// **'Terjadi kesalahan pada struktur data.'**
  String get errorDataStructure;

  /// No description provided for @errorInvalidLocation.
  ///
  /// In id, this message translates to:
  /// **'Data lokasi tidak valid.'**
  String get errorInvalidLocation;

  /// No description provided for @errorNoInternet.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada koneksi internet.'**
  String get errorNoInternet;

  /// No description provided for @errorServerConnection.
  ///
  /// In id, this message translates to:
  /// **'Tidak dapat terhubung ke server.'**
  String get errorServerConnection;

  /// No description provided for @errorConnectionTimeout.
  ///
  /// In id, this message translates to:
  /// **'Permintaan melebihi batas waktu. Silakan coba lagi.'**
  String get errorConnectionTimeout;

  /// No description provided for @errorDataFormat.
  ///
  /// In id, this message translates to:
  /// **'Format data tidak valid.'**
  String get errorDataFormat;

  /// No description provided for @errorGeneric.
  ///
  /// In id, this message translates to:
  /// **'Terjadi kesalahan. Silakan coba lagi.'**
  String get errorGeneric;

  /// No description provided for @hotelsTitle.
  ///
  /// In id, this message translates to:
  /// **'Hotel'**
  String get hotelsTitle;

  /// No description provided for @hotelsSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Penginapan ramah Muslim di sekitarmu'**
  String get hotelsSubtitle;

  /// No description provided for @searchHotelOrCity.
  ///
  /// In id, this message translates to:
  /// **'Cari hotel atau kota'**
  String get searchHotelOrCity;

  /// No description provided for @hotelsAvailableCount.
  ///
  /// In id, this message translates to:
  /// **'{count} hotel tersedia'**
  String hotelsAvailableCount(int count);

  /// No description provided for @sortFeaturedFirst.
  ///
  /// In id, this message translates to:
  /// **'Unggulan dulu'**
  String get sortFeaturedFirst;

  /// No description provided for @sortHighestRating.
  ///
  /// In id, this message translates to:
  /// **'Rating tertinggi'**
  String get sortHighestRating;

  /// No description provided for @sortNewestFirst.
  ///
  /// In id, this message translates to:
  /// **'Terbaru dulu'**
  String get sortNewestFirst;

  /// No description provided for @muslimFriendlyFilters.
  ///
  /// In id, this message translates to:
  /// **'Filter Ramah Muslim'**
  String get muslimFriendlyFilters;

  /// No description provided for @reset.
  ///
  /// In id, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @applyFilters.
  ///
  /// In id, this message translates to:
  /// **'Terapkan Filter'**
  String get applyFilters;

  /// No description provided for @halalBreakfast.
  ///
  /// In id, this message translates to:
  /// **'Sarapan halal'**
  String get halalBreakfast;

  /// No description provided for @prayerRoom.
  ///
  /// In id, this message translates to:
  /// **'Ruang salat'**
  String get prayerRoom;

  /// No description provided for @familyRoom.
  ///
  /// In id, this message translates to:
  /// **'Keluarga'**
  String get familyRoom;

  /// No description provided for @featuredBadge.
  ///
  /// In id, this message translates to:
  /// **'Unggulan'**
  String get featuredBadge;

  /// No description provided for @noHotelsFound.
  ///
  /// In id, this message translates to:
  /// **'Hotel tidak ditemukan'**
  String get noHotelsFound;

  /// No description provided for @tryAdjustingSearchOrFilter.
  ///
  /// In id, this message translates to:
  /// **'Coba ubah kata kunci pencarian atau filter.'**
  String get tryAdjustingSearchOrFilter;

  /// No description provided for @retry.
  ///
  /// In id, this message translates to:
  /// **'Coba Lagi'**
  String get retry;

  /// No description provided for @featuredDestinations.
  ///
  /// In id, this message translates to:
  /// **'Destinasi Unggulan'**
  String get featuredDestinations;

  /// No description provided for @seeAll.
  ///
  /// In id, this message translates to:
  /// **'Lihat semua'**
  String get seeAll;

  /// No description provided for @noFeaturedDestinations.
  ///
  /// In id, this message translates to:
  /// **'Belum ada destinasi unggulan'**
  String get noFeaturedDestinations;

  /// No description provided for @nearbyFromYou.
  ///
  /// In id, this message translates to:
  /// **'Terdekat dari Kamu'**
  String get nearbyFromYou;

  /// No description provided for @quickMenuDestination.
  ///
  /// In id, this message translates to:
  /// **'Destinasi'**
  String get quickMenuDestination;

  /// No description provided for @quickMenuRestaurant.
  ///
  /// In id, this message translates to:
  /// **'Restoran'**
  String get quickMenuRestaurant;

  /// No description provided for @quickMenuHotels.
  ///
  /// In id, this message translates to:
  /// **'Hotel'**
  String get quickMenuHotels;

  /// No description provided for @quickMenuMasjid.
  ///
  /// In id, this message translates to:
  /// **'Masjid'**
  String get quickMenuMasjid;

  /// No description provided for @quickMenuQibla.
  ///
  /// In id, this message translates to:
  /// **'Kiblat'**
  String get quickMenuQibla;

  /// No description provided for @hotelCoordinatesUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Koordinat lokasi hotel belum tersedia untuk rute.'**
  String get hotelCoordinatesUnavailable;

  /// No description provided for @hotelShareCopied.
  ///
  /// In id, this message translates to:
  /// **'Info \"{name}\" disalin untuk dibagikan.'**
  String hotelShareCopied(Object name);

  /// No description provided for @restaurantMenuTitle.
  ///
  /// In id, this message translates to:
  /// **'Menu restoran'**
  String get restaurantMenuTitle;

  /// No description provided for @hotelMenuEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada menu makanan hotel tersedia.'**
  String get hotelMenuEmpty;

  /// No description provided for @halalBreakfastMenuLabel.
  ///
  /// In id, this message translates to:
  /// **'Menu sarapan halal'**
  String get halalBreakfastMenuLabel;

  /// No description provided for @muslimFriendlySectionTitle.
  ///
  /// In id, this message translates to:
  /// **'Ramah Muslim'**
  String get muslimFriendlySectionTitle;

  /// No description provided for @certifiedHalalBuffetAvailable.
  ///
  /// In id, this message translates to:
  /// **'Tersedia prasmanan bersertifikat halal'**
  String get certifiedHalalBuffetAvailable;

  /// No description provided for @halalBreakfastInfoUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Info sarapan halal belum tersedia'**
  String get halalBreakfastInfoUnavailable;

  /// No description provided for @familyRoomsTitle.
  ///
  /// In id, this message translates to:
  /// **'Kamar keluarga'**
  String get familyRoomsTitle;

  /// No description provided for @connectingRoomsForFamilies.
  ///
  /// In id, this message translates to:
  /// **'Tersedia kamar terhubung untuk keluarga'**
  String get connectingRoomsForFamilies;

  /// No description provided for @familyRoomInfoUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Info kamar keluarga belum tersedia'**
  String get familyRoomInfoUnavailable;

  /// No description provided for @prayerFacilitiesTitle.
  ///
  /// In id, this message translates to:
  /// **'Fasilitas salat'**
  String get prayerFacilitiesTitle;

  /// No description provided for @prayerRoomAvailable.
  ///
  /// In id, this message translates to:
  /// **'Tersedia ruang salat'**
  String get prayerRoomAvailable;

  /// No description provided for @qiblaWithDegree.
  ///
  /// In id, this message translates to:
  /// **'Kiblat {deg}°'**
  String qiblaWithDegree(int deg);

  /// No description provided for @qiblaDirectionTitle.
  ///
  /// In id, this message translates to:
  /// **'Arah kiblat'**
  String get qiblaDirectionTitle;

  /// No description provided for @qiblaArrowInEveryRoom.
  ///
  /// In id, this message translates to:
  /// **'Penunjuk arah kiblat di setiap kamar'**
  String get qiblaArrowInEveryRoom;

  /// No description provided for @aboutSectionTitle.
  ///
  /// In id, this message translates to:
  /// **'Tentang'**
  String get aboutSectionTitle;

  /// No description provided for @hotelDefaultDescription.
  ///
  /// In id, this message translates to:
  /// **'Hotel ramah Muslim dengan hidangan halal dan fasilitas keluarga yang nyaman.'**
  String get hotelDefaultDescription;

  /// No description provided for @showLess.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan lebih sedikit'**
  String get showLess;

  /// No description provided for @readMore.
  ///
  /// In id, this message translates to:
  /// **'Baca selengkapnya'**
  String get readMore;

  /// No description provided for @viewRouteOnMap.
  ///
  /// In id, this message translates to:
  /// **'Lihat rute di peta'**
  String get viewRouteOnMap;

  /// No description provided for @getDirections.
  ///
  /// In id, this message translates to:
  /// **'Petunjuk arah'**
  String get getDirections;

  /// No description provided for @currentLocationError.
  ///
  /// In id, this message translates to:
  /// **'Gagal mendapatkan lokasi Anda saat ini.'**
  String get currentLocationError;

  /// No description provided for @osmRouteLoadError.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat rute OSM: {error}'**
  String osmRouteLoadError(Object error);

  /// No description provided for @findingBestRoute.
  ///
  /// In id, this message translates to:
  /// **'Mencari rute terbaik...'**
  String get findingBestRoute;

  /// No description provided for @distanceLabel.
  ///
  /// In id, this message translates to:
  /// **'Jarak {distance}'**
  String distanceLabel(Object distance);

  /// No description provided for @centerRouteTooltip.
  ///
  /// In id, this message translates to:
  /// **'Pusatkan rute'**
  String get centerRouteTooltip;

  /// No description provided for @routeOptionLabel.
  ///
  /// In id, this message translates to:
  /// **'Rute {index} · {duration} ({distance})'**
  String routeOptionLabel(int index, Object duration, Object distance);

  /// No description provided for @editHotel.
  ///
  /// In id, this message translates to:
  /// **'Edit hotel'**
  String get editHotel;

  /// No description provided for @addHotel.
  ///
  /// In id, this message translates to:
  /// **'Tambah hotel'**
  String get addHotel;

  /// No description provided for @save.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get save;

  /// No description provided for @saveHotel.
  ///
  /// In id, this message translates to:
  /// **'Simpan hotel'**
  String get saveHotel;

  /// No description provided for @deleteHotel.
  ///
  /// In id, this message translates to:
  /// **'Hapus hotel'**
  String get deleteHotel;

  /// No description provided for @confirmDeleteHotel.
  ///
  /// In id, this message translates to:
  /// **'Hapus \"{name}\" secara permanen?'**
  String confirmDeleteHotel(Object name);

  /// No description provided for @photos.
  ///
  /// In id, this message translates to:
  /// **'Foto'**
  String get photos;

  /// No description provided for @addPhoto.
  ///
  /// In id, this message translates to:
  /// **'Tambah foto'**
  String get addPhoto;

  /// No description provided for @cover.
  ///
  /// In id, this message translates to:
  /// **'Sampul'**
  String get cover;

  /// No description provided for @photoCoverHint.
  ///
  /// In id, this message translates to:
  /// **'Foto pertama menjadi sampul. Ketuk foto untuk menjadikannya sampul.'**
  String get photoCoverHint;

  /// No description provided for @details.
  ///
  /// In id, this message translates to:
  /// **'Detail'**
  String get details;

  /// No description provided for @hotelName.
  ///
  /// In id, this message translates to:
  /// **'Nama hotel'**
  String get hotelName;

  /// No description provided for @requiredField.
  ///
  /// In id, this message translates to:
  /// **'Kolom ini wajib diisi'**
  String get requiredField;

  /// No description provided for @category.
  ///
  /// In id, this message translates to:
  /// **'Kategori'**
  String get category;

  /// No description provided for @description.
  ///
  /// In id, this message translates to:
  /// **'Deskripsi'**
  String get description;

  /// No description provided for @pickLocationOnMap.
  ///
  /// In id, this message translates to:
  /// **'Pilih lokasi di peta'**
  String get pickLocationOnMap;

  /// No description provided for @changeLocation.
  ///
  /// In id, this message translates to:
  /// **'Ubah lokasi ({lat}, {lng})'**
  String changeLocation(Object lat, Object lng);

  /// No description provided for @address.
  ///
  /// In id, this message translates to:
  /// **'Alamat'**
  String get address;

  /// No description provided for @city.
  ///
  /// In id, this message translates to:
  /// **'Kota'**
  String get city;

  /// No description provided for @province.
  ///
  /// In id, this message translates to:
  /// **'Provinsi'**
  String get province;

  /// No description provided for @muslimFriendly.
  ///
  /// In id, this message translates to:
  /// **'Ramah Muslim'**
  String get muslimFriendly;

  /// No description provided for @familyRoomSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Tersedia kamar terhubung'**
  String get familyRoomSubtitle;

  /// No description provided for @halalBreakfastSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Prasmanan bersertifikat halal'**
  String get halalBreakfastSubtitle;

  /// No description provided for @noteOptional.
  ///
  /// In id, this message translates to:
  /// **'Catatan (opsional)'**
  String get noteOptional;

  /// No description provided for @prayerFacilities.
  ///
  /// In id, this message translates to:
  /// **'Fasilitas salat'**
  String get prayerFacilities;

  /// No description provided for @qiblaDirection.
  ///
  /// In id, this message translates to:
  /// **'Arah kiblat (0–359°)'**
  String get qiblaDirection;

  /// No description provided for @qiblaRangeError.
  ///
  /// In id, this message translates to:
  /// **'Masukkan 0–359'**
  String get qiblaRangeError;

  /// No description provided for @general.
  ///
  /// In id, this message translates to:
  /// **'Umum'**
  String get general;

  /// No description provided for @pricePerNightIdr.
  ///
  /// In id, this message translates to:
  /// **'Harga per malam (IDR)'**
  String get pricePerNightIdr;

  /// No description provided for @navigationUrl.
  ///
  /// In id, this message translates to:
  /// **'URL navigasi'**
  String get navigationUrl;

  /// No description provided for @featured.
  ///
  /// In id, this message translates to:
  /// **'Unggulan'**
  String get featured;

  /// No description provided for @featuredSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan di urutan teratas'**
  String get featuredSubtitle;

  /// No description provided for @active.
  ///
  /// In id, this message translates to:
  /// **'Aktif'**
  String get active;

  /// No description provided for @inactive.
  ///
  /// In id, this message translates to:
  /// **'Nonaktif'**
  String get inactive;

  /// No description provided for @activeSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Terlihat oleh wisatawan'**
  String get activeSubtitle;

  /// No description provided for @saveFailedWithError.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyimpan: {error}'**
  String saveFailedWithError(Object error);

  /// No description provided for @manageHotels.
  ///
  /// In id, this message translates to:
  /// **'Kelola hotel'**
  String get manageHotels;

  /// No description provided for @hidden.
  ///
  /// In id, this message translates to:
  /// **'Tersembunyi'**
  String get hidden;

  /// No description provided for @editHotelSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Foto, detail, lokasi, fasilitas'**
  String get editHotelSubtitle;

  /// No description provided for @viewDetail.
  ///
  /// In id, this message translates to:
  /// **'Lihat detail'**
  String get viewDetail;

  /// No description provided for @viewDetailSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Lihat tampilan seperti wisatawan'**
  String get viewDetailSubtitle;

  /// No description provided for @hideFromTravelers.
  ///
  /// In id, this message translates to:
  /// **'Sembunyikan dari wisatawan'**
  String get hideFromTravelers;

  /// No description provided for @hideFromTravelersSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Simpan data, hapus dari daftar'**
  String get hideFromTravelersSubtitle;

  /// No description provided for @showToTravelers.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan ke wisatawan'**
  String get showToTravelers;

  /// No description provided for @showToTravelersSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan kembali di daftar hotel'**
  String get showToTravelersSubtitle;

  /// No description provided for @removeFromFeatured.
  ///
  /// In id, this message translates to:
  /// **'Hapus dari unggulan'**
  String get removeFromFeatured;

  /// No description provided for @removeFromFeaturedSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Berhenti menampilkan di urutan teratas'**
  String get removeFromFeaturedSubtitle;

  /// No description provided for @setAsFeatured.
  ///
  /// In id, this message translates to:
  /// **'Jadikan unggulan'**
  String get setAsFeatured;

  /// No description provided for @setAsFeaturedSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan di urutan teratas daftar'**
  String get setAsFeaturedSubtitle;

  /// No description provided for @deleteHotelSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Permanen. Item menu juga ikut terhapus.'**
  String get deleteHotelSubtitle;

  /// No description provided for @filters.
  ///
  /// In id, this message translates to:
  /// **'Filter'**
  String get filters;

  /// No description provided for @distanceFromYou.
  ///
  /// In id, this message translates to:
  /// **'Jarak dari Anda'**
  String get distanceFromYou;

  /// No description provided for @withinKm.
  ///
  /// In id, this message translates to:
  /// **'Dalam {km} km'**
  String withinKm(Object km);

  /// No description provided for @priceRange.
  ///
  /// In id, this message translates to:
  /// **'Rentang harga'**
  String get priceRange;

  /// No description provided for @facilities.
  ///
  /// In id, this message translates to:
  /// **'Fasilitas'**
  String get facilities;

  /// No description provided for @showHotelsCount.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan {count} hotel'**
  String showHotelsCount(Object count);

  /// No description provided for @searchStreetOrDestination.
  ///
  /// In id, this message translates to:
  /// **'Cari nama jalan / destinasi...'**
  String get searchStreetOrDestination;

  /// No description provided for @failedGetGpsLocation.
  ///
  /// In id, this message translates to:
  /// **'Gagal mendapatkan lokasi GPS'**
  String get failedGetGpsLocation;

  /// No description provided for @locationNotFound.
  ///
  /// In id, this message translates to:
  /// **'Lokasi tidak ditemukan'**
  String get locationNotFound;

  /// No description provided for @failedSearchLocation.
  ///
  /// In id, this message translates to:
  /// **'Gagal mencari lokasi'**
  String get failedSearchLocation;

  /// No description provided for @fetchingAddressDetails.
  ///
  /// In id, this message translates to:
  /// **'Mengambil detail alamat...'**
  String get fetchingAddressDetails;

  /// No description provided for @tapMapToPinLocation.
  ///
  /// In id, this message translates to:
  /// **'Tap pada peta untuk menandai titik lokasi'**
  String get tapMapToPinLocation;

  /// No description provided for @useThisLocation.
  ///
  /// In id, this message translates to:
  /// **'Gunakan lokasi ini'**
  String get useThisLocation;

  /// No description provided for @whereDoYouWantToGo.
  ///
  /// In id, this message translates to:
  /// **'Mau pergi ke mana?'**
  String get whereDoYouWantToGo;

  /// No description provided for @searchingLocation.
  ///
  /// In id, this message translates to:
  /// **'Mencari lokasi...'**
  String get searchingLocation;

  /// No description provided for @searchDestination.
  ///
  /// In id, this message translates to:
  /// **'Cari destinasi'**
  String get searchDestination;

  /// No description provided for @destinationQueryNotFound.
  ///
  /// In id, this message translates to:
  /// **'Destinasi \"{query}\" tidak ditemukan.'**
  String destinationQueryNotFound(Object query);

  /// No description provided for @dataNotFound.
  ///
  /// In id, this message translates to:
  /// **'Data tidak ditemukan.'**
  String get dataNotFound;

  /// No description provided for @editDestination.
  ///
  /// In id, this message translates to:
  /// **'Edit Destinasi'**
  String get editDestination;

  /// No description provided for @addDestination.
  ///
  /// In id, this message translates to:
  /// **'Tambah Destinasi'**
  String get addDestination;

  /// No description provided for @destinationPhotos.
  ///
  /// In id, this message translates to:
  /// **'Foto Destinasi'**
  String get destinationPhotos;

  /// No description provided for @chooseDestinationPhotos.
  ///
  /// In id, this message translates to:
  /// **'Pilih Foto Destinasi'**
  String get chooseDestinationPhotos;

  /// No description provided for @pickMultiplePhotosHint.
  ///
  /// In id, this message translates to:
  /// **'Bisa memilih beberapa foto sekaligus (maks. {max})'**
  String pickMultiplePhotosHint(Object max);

  /// No description provided for @maxPhotosReached.
  ///
  /// In id, this message translates to:
  /// **'Maksimal {max} foto per destinasi'**
  String maxPhotosReached(Object max);

  /// No description provided for @photoCoverCounterHint.
  ///
  /// In id, this message translates to:
  /// **'{current}/{max} foto · Foto pertama menjadi sampul. Ketuk foto lain untuk menjadikannya sampul.'**
  String photoCoverCounterHint(Object current, Object max);

  /// No description provided for @minOneDestinationPhoto.
  ///
  /// In id, this message translates to:
  /// **'Tambahkan minimal 1 foto destinasi'**
  String get minOneDestinationPhoto;

  /// No description provided for @confirmSaveChangesTitle.
  ///
  /// In id, this message translates to:
  /// **'Simpan Perubahan'**
  String get confirmSaveChangesTitle;

  /// No description provided for @confirmUpdateDestinationContent.
  ///
  /// In id, this message translates to:
  /// **'Apakah Anda yakin ingin mengubah data destinasi ini?'**
  String get confirmUpdateDestinationContent;

  /// No description provided for @confirmYesUpdate.
  ///
  /// In id, this message translates to:
  /// **'Ya, Ubah'**
  String get confirmYesUpdate;

  /// No description provided for @basicInformation.
  ///
  /// In id, this message translates to:
  /// **'Informasi Dasar'**
  String get basicInformation;

  /// No description provided for @destinationName.
  ///
  /// In id, this message translates to:
  /// **'Nama Destinasi'**
  String get destinationName;

  /// No description provided for @describeDestinationHint.
  ///
  /// In id, this message translates to:
  /// **'Ceritakan daya tarik destinasi ini...'**
  String get describeDestinationHint;

  /// No description provided for @typeGeneralDestination.
  ///
  /// In id, this message translates to:
  /// **'Destinasi Umum'**
  String get typeGeneralDestination;

  /// No description provided for @typeAttraction.
  ///
  /// In id, this message translates to:
  /// **'Wisata'**
  String get typeAttraction;

  /// No description provided for @typeCultural.
  ///
  /// In id, this message translates to:
  /// **'Budaya & Sejarah'**
  String get typeCultural;

  /// No description provided for @typeNature.
  ///
  /// In id, this message translates to:
  /// **'Alam'**
  String get typeNature;

  /// No description provided for @typeReligious.
  ///
  /// In id, this message translates to:
  /// **'Religi'**
  String get typeReligious;

  /// No description provided for @typeShopping.
  ///
  /// In id, this message translates to:
  /// **'Belanja'**
  String get typeShopping;

  /// No description provided for @typeCulinary.
  ///
  /// In id, this message translates to:
  /// **'Kuliner'**
  String get typeCulinary;

  /// No description provided for @locationAndAddress.
  ///
  /// In id, this message translates to:
  /// **'Lokasi & Alamat'**
  String get locationAndAddress;

  /// No description provided for @coordinatesSelected.
  ///
  /// In id, this message translates to:
  /// **'Titik Koordinat Dipilih'**
  String get coordinatesSelected;

  /// No description provided for @pickOnOpenStreetMap.
  ///
  /// In id, this message translates to:
  /// **'Pilih Titik Lokasi di OpenStreetMap'**
  String get pickOnOpenStreetMap;

  /// No description provided for @coordinatesLatLng.
  ///
  /// In id, this message translates to:
  /// **'Lat: {lat}, Lng: {lng}'**
  String coordinatesLatLng(Object lat, Object lng);

  /// No description provided for @tapMapToFillAddressHint.
  ///
  /// In id, this message translates to:
  /// **'Tap untuk menandai titik peta & isi alamat otomatis'**
  String get tapMapToFillAddressHint;

  /// No description provided for @streetAddressRequired.
  ///
  /// In id, this message translates to:
  /// **'Alamat jalan tidak boleh kosong'**
  String get streetAddressRequired;

  /// No description provided for @ticketsAndOpeningHours.
  ///
  /// In id, this message translates to:
  /// **'Tiket & Jam Buka'**
  String get ticketsAndOpeningHours;

  /// No description provided for @entranceTicketPriceIdr.
  ///
  /// In id, this message translates to:
  /// **'Harga Tiket Masuk (Rp)'**
  String get entranceTicketPriceIdr;

  /// No description provided for @ticketFreeHint.
  ///
  /// In id, this message translates to:
  /// **'0 (Kosongkan jika gratis)'**
  String get ticketFreeHint;

  /// No description provided for @openingHours.
  ///
  /// In id, this message translates to:
  /// **'Jam Operasional'**
  String get openingHours;

  /// No description provided for @hours24.
  ///
  /// In id, this message translates to:
  /// **'24 Jam'**
  String get hours24;

  /// No description provided for @setHours.
  ///
  /// In id, this message translates to:
  /// **'Atur Jam'**
  String get setHours;

  /// No description provided for @operationalDays.
  ///
  /// In id, this message translates to:
  /// **'Hari Operasional'**
  String get operationalDays;

  /// No description provided for @everyDay.
  ///
  /// In id, this message translates to:
  /// **'Setiap Hari'**
  String get everyDay;

  /// No description provided for @mondayToSunday.
  ///
  /// In id, this message translates to:
  /// **'Senin - Minggu'**
  String get mondayToSunday;

  /// No description provided for @mondayToFriday.
  ///
  /// In id, this message translates to:
  /// **'Senin - Jumat'**
  String get mondayToFriday;

  /// No description provided for @saturdayToSunday.
  ///
  /// In id, this message translates to:
  /// **'Sabtu - Minggu'**
  String get saturdayToSunday;

  /// No description provided for @openTime.
  ///
  /// In id, this message translates to:
  /// **'Jam Buka'**
  String get openTime;

  /// No description provided for @closeTime.
  ///
  /// In id, this message translates to:
  /// **'Jam Tutup'**
  String get closeTime;

  /// No description provided for @settings.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get settings;

  /// No description provided for @showToUsers.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan ke pengguna'**
  String get showToUsers;

  /// No description provided for @hideTemporarilySubtitle.
  ///
  /// In id, this message translates to:
  /// **'Matikan untuk menyembunyikan destinasi sementara'**
  String get hideTemporarilySubtitle;

  /// No description provided for @featuredDestination.
  ///
  /// In id, this message translates to:
  /// **'Destinasi unggulan'**
  String get featuredDestination;

  /// No description provided for @deleteDestination.
  ///
  /// In id, this message translates to:
  /// **'Hapus Destinasi'**
  String get deleteDestination;

  /// No description provided for @confirmDeleteDestination.
  ///
  /// In id, this message translates to:
  /// **'Apakah Anda yakin ingin menghapus \"{name}\" secara permanen? Tindakan ini tidak dapat dibatalkan.'**
  String confirmDeleteDestination(Object name);

  /// No description provided for @gpsServiceDisabled.
  ///
  /// In id, this message translates to:
  /// **'Aktifkan layanan GPS terlebih dahulu.'**
  String get gpsServiceDisabled;

  /// No description provided for @locationPermissionPermanentlyDenied.
  ///
  /// In id, this message translates to:
  /// **'Izin lokasi diblokir permanen. Aktifkan di pengaturan perangkat.'**
  String get locationPermissionPermanentlyDenied;

  /// No description provided for @stopTracking.
  ///
  /// In id, this message translates to:
  /// **'Hentikan Tracking'**
  String get stopTracking;

  /// No description provided for @startTracking.
  ///
  /// In id, this message translates to:
  /// **'Mulai Tracking'**
  String get startTracking;

  /// No description provided for @restaurantAndParkingAvailable.
  ///
  /// In id, this message translates to:
  /// **'Restoran & area parkir tersedia'**
  String get restaurantAndParkingAvailable;

  /// No description provided for @liveTracking.
  ///
  /// In id, this message translates to:
  /// **'Live Tracking'**
  String get liveTracking;

  /// No description provided for @locationPermissionNotGranted.
  ///
  /// In id, this message translates to:
  /// **'Izin lokasi belum diberikan. Aktifkan di pengaturan perangkat.'**
  String get locationPermissionNotGranted;

  /// No description provided for @roadRoute.
  ///
  /// In id, this message translates to:
  /// **'Rute Jalan'**
  String get roadRoute;

  /// No description provided for @removeFromFavorites.
  ///
  /// In id, this message translates to:
  /// **'Hapus dari favorit'**
  String get removeFromFavorites;

  /// No description provided for @saveToFavorites.
  ///
  /// In id, this message translates to:
  /// **'Simpan ke favorit'**
  String get saveToFavorites;

  /// No description provided for @navigationActiveWithDuration.
  ///
  /// In id, this message translates to:
  /// **'Navigasi Aktif • {duration}'**
  String navigationActiveWithDuration(Object duration);

  /// No description provided for @estimatedDurationWithDistance.
  ///
  /// In id, this message translates to:
  /// **'Estimasi {duration} ({distance})'**
  String estimatedDurationWithDistance(Object duration, Object distance);

  /// No description provided for @remainingDistance.
  ///
  /// In id, this message translates to:
  /// **'Sisa jarak {distance}'**
  String remainingDistance(Object distance);

  /// No description provided for @tapBadgeToSwitchRoute.
  ///
  /// In id, this message translates to:
  /// **'Tap badge di peta untuk ganti rute'**
  String get tapBadgeToSwitchRoute;

  /// No description provided for @openNowStatus.
  ///
  /// In id, this message translates to:
  /// **'Buka Saat Ini'**
  String get openNowStatus;

  /// No description provided for @noDestinationDescription.
  ///
  /// In id, this message translates to:
  /// **'Belum ada deskripsi untuk destinasi ini.'**
  String get noDestinationDescription;

  /// No description provided for @facilityPrayerRoom.
  ///
  /// In id, this message translates to:
  /// **'Mushola'**
  String get facilityPrayerRoom;

  /// No description provided for @facilityRestaurant.
  ///
  /// In id, this message translates to:
  /// **'Restoran'**
  String get facilityRestaurant;

  /// No description provided for @facilityParkingArea.
  ///
  /// In id, this message translates to:
  /// **'Area Parkir'**
  String get facilityParkingArea;

  /// No description provided for @searchHalalRestaurant.
  ///
  /// In id, this message translates to:
  /// **'Cari restoran halal...'**
  String get searchHalalRestaurant;

  /// No description provided for @halalChip.
  ///
  /// In id, this message translates to:
  /// **'Halal'**
  String get halalChip;

  /// No description provided for @openNowChip.
  ///
  /// In id, this message translates to:
  /// **'Buka sekarang'**
  String get openNowChip;

  /// No description provided for @nearestChip.
  ///
  /// In id, this message translates to:
  /// **'Terdekat'**
  String get nearestChip;

  /// No description provided for @noMatchingRestaurants.
  ///
  /// In id, this message translates to:
  /// **'Belum ada restoran yang sesuai'**
  String get noMatchingRestaurants;

  /// No description provided for @editRestaurant.
  ///
  /// In id, this message translates to:
  /// **'Edit Restoran'**
  String get editRestaurant;

  /// No description provided for @addRestaurant.
  ///
  /// In id, this message translates to:
  /// **'Tambah Restoran'**
  String get addRestaurant;

  /// No description provided for @restaurantPhotos.
  ///
  /// In id, this message translates to:
  /// **'Foto Restoran'**
  String get restaurantPhotos;

  /// No description provided for @chooseRestaurantPhotos.
  ///
  /// In id, this message translates to:
  /// **'Pilih Foto Restoran'**
  String get chooseRestaurantPhotos;

  /// No description provided for @maxPhotosPerRestaurant.
  ///
  /// In id, this message translates to:
  /// **'Maksimal {max} foto per restoran'**
  String maxPhotosPerRestaurant(Object max);

  /// No description provided for @minOneRestaurantPhoto.
  ///
  /// In id, this message translates to:
  /// **'Tambahkan minimal 1 foto restoran'**
  String get minOneRestaurantPhoto;

  /// No description provided for @confirmUpdateRestaurantContent.
  ///
  /// In id, this message translates to:
  /// **'Apakah Anda yakin ingin mengubah data restoran ini?'**
  String get confirmUpdateRestaurantContent;

  /// No description provided for @restaurantName.
  ///
  /// In id, this message translates to:
  /// **'Nama Restoran'**
  String get restaurantName;

  /// No description provided for @restaurantNameRequired.
  ///
  /// In id, this message translates to:
  /// **'Nama restoran tidak boleh kosong'**
  String get restaurantNameRequired;

  /// No description provided for @halalStatus.
  ///
  /// In id, this message translates to:
  /// **'Status Halal'**
  String get halalStatus;

  /// No description provided for @halalCertified.
  ///
  /// In id, this message translates to:
  /// **'Tersertifikasi Halal'**
  String get halalCertified;

  /// No description provided for @halalSelfClaimed.
  ///
  /// In id, this message translates to:
  /// **'Klaim Halal'**
  String get halalSelfClaimed;

  /// No description provided for @halalUnknown.
  ///
  /// In id, this message translates to:
  /// **'Belum Diketahui'**
  String get halalUnknown;

  /// No description provided for @halalCertificateNumberHint.
  ///
  /// In id, this message translates to:
  /// **'Nomor Sertifikat Halal MUI / BPJPH (Opsional)'**
  String get halalCertificateNumberHint;

  /// No description provided for @describeRestaurantHint.
  ///
  /// In id, this message translates to:
  /// **'Ceritakan menu andalan & suasana restoran...'**
  String get describeRestaurantHint;

  /// No description provided for @restaurantMenuListTitle.
  ///
  /// In id, this message translates to:
  /// **'Daftar Menu Restoran'**
  String get restaurantMenuListTitle;

  /// No description provided for @menusAddedCount.
  ///
  /// In id, this message translates to:
  /// **'{count} Menu Ditambahkan'**
  String menusAddedCount(Object count);

  /// No description provided for @addAndManageRestaurantMenu.
  ///
  /// In id, this message translates to:
  /// **'Tambah & Kelola Menu Restoran'**
  String get addAndManageRestaurantMenu;

  /// No description provided for @tapToOpenMenuListHint.
  ///
  /// In id, this message translates to:
  /// **'Tap untuk membuka halaman daftar & pengisian menu'**
  String get tapToOpenMenuListHint;

  /// No description provided for @priceRangeAndOpeningHours.
  ///
  /// In id, this message translates to:
  /// **'Kisaran Harga & Jam Buka'**
  String get priceRangeAndOpeningHours;

  /// No description provided for @priceCategoryPerPersonOptional.
  ///
  /// In id, this message translates to:
  /// **'Kategori Harga per Orang (Opsional)'**
  String get priceCategoryPerPersonOptional;

  /// No description provided for @priceTierBudget.
  ///
  /// In id, this message translates to:
  /// **'Terjangkau (< Rp 25rb)'**
  String get priceTierBudget;

  /// No description provided for @priceTierMid.
  ///
  /// In id, this message translates to:
  /// **'Menengah (Rp 25rb–75rb)'**
  String get priceTierMid;

  /// No description provided for @priceTierUpper.
  ///
  /// In id, this message translates to:
  /// **'Atas (Rp 75rb–150rb)'**
  String get priceTierUpper;

  /// No description provided for @priceTierLuxury.
  ///
  /// In id, this message translates to:
  /// **'Mewah (> Rp 150rb)'**
  String get priceTierLuxury;

  /// No description provided for @hideRestaurantTemporarilySubtitle.
  ///
  /// In id, this message translates to:
  /// **'Matikan untuk menyembunyikan restoran sementara'**
  String get hideRestaurantTemporarilySubtitle;

  /// No description provided for @featuredRestaurant.
  ///
  /// In id, this message translates to:
  /// **'Restoran unggulan'**
  String get featuredRestaurant;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In id, this message translates to:
  /// **'Izin akses lokasi ditolak.'**
  String get locationPermissionDenied;

  /// No description provided for @photoGalleryWithCount.
  ///
  /// In id, this message translates to:
  /// **'Galeri Foto ({count})'**
  String photoGalleryWithCount(Object count);

  /// No description provided for @manageMenu.
  ///
  /// In id, this message translates to:
  /// **'Kelola Menu'**
  String get manageMenu;

  /// No description provided for @viewAllMenu.
  ///
  /// In id, this message translates to:
  /// **'Lihat Semua Menu'**
  String get viewAllMenu;

  /// No description provided for @noMenuForRestaurant.
  ///
  /// In id, this message translates to:
  /// **'Belum ada daftar menu untuk restoran ini.'**
  String get noMenuForRestaurant;

  /// No description provided for @manageAllMenuWithCount.
  ///
  /// In id, this message translates to:
  /// **'Kelola Semua Menu ({count})'**
  String manageAllMenuWithCount(Object count);

  /// No description provided for @viewAllMenuWithCount.
  ///
  /// In id, this message translates to:
  /// **'Lihat Semua Menu ({count})'**
  String viewAllMenuWithCount(Object count);

  /// No description provided for @freePrice.
  ///
  /// In id, this message translates to:
  /// **'Gratis'**
  String get freePrice;

  /// No description provided for @menuAvailable.
  ///
  /// In id, this message translates to:
  /// **'Tersedia'**
  String get menuAvailable;

  /// No description provided for @menuSoldOut.
  ///
  /// In id, this message translates to:
  /// **'Habis'**
  String get menuSoldOut;

  /// No description provided for @restaurantOpenShort.
  ///
  /// In id, this message translates to:
  /// **'Buka'**
  String get restaurantOpenShort;

  /// No description provided for @restaurantClosedShort.
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get restaurantClosedShort;

  /// No description provided for @defaultMenuDescription.
  ///
  /// In id, this message translates to:
  /// **'Menu pilihan dari {restaurantName}.'**
  String defaultMenuDescription(Object restaurantName);

  /// No description provided for @servedAtRestaurant.
  ///
  /// In id, this message translates to:
  /// **'Disajikan di {restaurantName}'**
  String servedAtRestaurant(Object restaurantName);

  /// No description provided for @portionTimesPrice.
  ///
  /// In id, this message translates to:
  /// **'{count} porsi × {price}'**
  String portionTimesPrice(Object count, Object price);

  /// No description provided for @viewRestaurant.
  ///
  /// In id, this message translates to:
  /// **'Lihat Restoran'**
  String get viewRestaurant;

  /// No description provided for @editMenu.
  ///
  /// In id, this message translates to:
  /// **'Edit Menu'**
  String get editMenu;

  /// No description provided for @addMenu.
  ///
  /// In id, this message translates to:
  /// **'Tambah Menu'**
  String get addMenu;

  /// No description provided for @addMenuPhotoOptional.
  ///
  /// In id, this message translates to:
  /// **'Tambah Foto Menu (Opsional)'**
  String get addMenuPhotoOptional;

  /// No description provided for @menuCategory.
  ///
  /// In id, this message translates to:
  /// **'Kategori Menu'**
  String get menuCategory;

  /// No description provided for @menuCategoryFood.
  ///
  /// In id, this message translates to:
  /// **'Makanan'**
  String get menuCategoryFood;

  /// No description provided for @menuCategoryDrink.
  ///
  /// In id, this message translates to:
  /// **'Minuman'**
  String get menuCategoryDrink;

  /// No description provided for @menuCategorySnack.
  ///
  /// In id, this message translates to:
  /// **'Snack'**
  String get menuCategorySnack;

  /// No description provided for @menuNameHint.
  ///
  /// In id, this message translates to:
  /// **'Nama Menu (contoh: Nasi Kebuli Kambing)'**
  String get menuNameHint;

  /// No description provided for @menuNameRequired.
  ///
  /// In id, this message translates to:
  /// **'Nama menu wajib diisi'**
  String get menuNameRequired;

  /// No description provided for @menuPriceHint.
  ///
  /// In id, this message translates to:
  /// **'Harga Menu (contoh: 35.000)'**
  String get menuPriceHint;

  /// No description provided for @menuPriceRequired.
  ///
  /// In id, this message translates to:
  /// **'Harga menu wajib diisi'**
  String get menuPriceRequired;

  /// No description provided for @menuShortDescOptionalHint.
  ///
  /// In id, this message translates to:
  /// **'Deskripsi singkat menu (Opsional)'**
  String get menuShortDescOptionalHint;

  /// No description provided for @saveMenu.
  ///
  /// In id, this message translates to:
  /// **'Simpan Menu'**
  String get saveMenu;

  /// No description provided for @menuListTitle.
  ///
  /// In id, this message translates to:
  /// **'Daftar Menu'**
  String get menuListTitle;

  /// No description provided for @menuListUpdated.
  ///
  /// In id, this message translates to:
  /// **'Daftar menu berhasil diperbarui'**
  String get menuListUpdated;

  /// No description provided for @searchMenuHint.
  ///
  /// In id, this message translates to:
  /// **'Cari nama menu...'**
  String get searchMenuHint;

  /// No description provided for @filterCategoryTooltip.
  ///
  /// In id, this message translates to:
  /// **'Filter Kategori'**
  String get filterCategoryTooltip;

  /// No description provided for @menuNotFound.
  ///
  /// In id, this message translates to:
  /// **'Menu tidak ditemukan'**
  String get menuNotFound;

  /// No description provided for @emptyMenuAdminHint.
  ///
  /// In id, this message translates to:
  /// **'Tekan tombol + untuk menambah menu atau ubah filter pencarian.'**
  String get emptyMenuAdminHint;

  /// No description provided for @deleteMenuTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus Menu'**
  String get deleteMenuTitle;

  /// No description provided for @confirmDeleteMenuContent.
  ///
  /// In id, this message translates to:
  /// **'Yakin ingin menghapus \"{name}\" dari daftar menu?'**
  String confirmDeleteMenuContent(Object name);

  /// No description provided for @cancelAction.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get cancelAction;

  /// No description provided for @deleteAction.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get deleteAction;

  /// No description provided for @logoutConfirmMessage.
  ///
  /// In id, this message translates to:
  /// **'Kamu yakin ingin keluar dari akun ini?'**
  String get logoutConfirmMessage;

  /// No description provided for @emergency.
  ///
  /// In id, this message translates to:
  /// **'Darurat'**
  String get emergency;

  /// No description provided for @roleTraveler.
  ///
  /// In id, this message translates to:
  /// **'Traveler'**
  String get roleTraveler;

  /// No description provided for @roleAdmin.
  ///
  /// In id, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @guestName.
  ///
  /// In id, this message translates to:
  /// **'Tamu'**
  String get guestName;

  /// No description provided for @guestProfileDesc.
  ///
  /// In id, this message translates to:
  /// **'Masuk untuk menyimpan favorit dan mengelola profilmu.'**
  String get guestProfileDesc;

  /// No description provided for @guestAccessPrompt.
  ///
  /// In id, this message translates to:
  /// **'Masuk untuk melihat detail destinasi dan menggunakan fitur favorit.'**
  String get guestAccessPrompt;

  /// No description provided for @personalInfo.
  ///
  /// In id, this message translates to:
  /// **'Informasi Pribadi'**
  String get personalInfo;

  /// No description provided for @contactInfo.
  ///
  /// In id, this message translates to:
  /// **' Kontak'**
  String get contactInfo;

  /// No description provided for @emailCannotChange.
  ///
  /// In id, this message translates to:
  /// **'Email tidak dapat diubah'**
  String get emailCannotChange;

  /// No description provided for @deleteContactTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus kontak?'**
  String get deleteContactTitle;

  /// No description provided for @confirmDeleteContactContent.
  ///
  /// In id, this message translates to:
  /// **'{name} ({phone}) akan dihapus.'**
  String confirmDeleteContactContent(Object name, Object phone);

  /// No description provided for @addContactTooltip.
  ///
  /// In id, this message translates to:
  /// **'Tambah kontak'**
  String get addContactTooltip;

  /// No description provided for @noEmergencyContacts.
  ///
  /// In id, this message translates to:
  /// **'Belum ada kontak darurat.'**
  String get noEmergencyContacts;

  /// No description provided for @inactiveStatus.
  ///
  /// In id, this message translates to:
  /// **'Nonaktif'**
  String get inactiveStatus;

  /// No description provided for @edit.
  ///
  /// In id, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @editContact.
  ///
  /// In id, this message translates to:
  /// **'Edit Kontak'**
  String get editContact;

  /// No description provided for @addContact.
  ///
  /// In id, this message translates to:
  /// **'Tambah Kontak'**
  String get addContact;

  /// No description provided for @contactNameIdHint.
  ///
  /// In id, this message translates to:
  /// **'Nama'**
  String get contactNameIdHint;

  /// No description provided for @fieldRequired.
  ///
  /// In id, this message translates to:
  /// **'Bagian ini wajib diisi'**
  String get fieldRequired;

  /// No description provided for @rateThisPlace.
  ///
  /// In id, this message translates to:
  /// **'Beri Rating'**
  String get rateThisPlace;

  /// No description provided for @updateYourRating.
  ///
  /// In id, this message translates to:
  /// **'Ubah Rating Kamu'**
  String get updateYourRating;

  /// No description provided for @yourRatingLabel.
  ///
  /// In id, this message translates to:
  /// **'Rating kamu: {rating}'**
  String yourRatingLabel(Object rating);

  /// No description provided for @tapStarToRate.
  ///
  /// In id, this message translates to:
  /// **'Ketuk bintang untuk memberi penilaian'**
  String get tapStarToRate;

  /// No description provided for @ratingCommentHint.
  ///
  /// In id, this message translates to:
  /// **'Tulis ulasan singkat (opsional)...'**
  String get ratingCommentHint;

  /// No description provided for @submitRating.
  ///
  /// In id, this message translates to:
  /// **'Kirim Rating'**
  String get submitRating;

  /// No description provided for @ratingSubmittedSuccess.
  ///
  /// In id, this message translates to:
  /// **'Terima kasih! Rating berhasil disimpan.'**
  String get ratingSubmittedSuccess;

  /// No description provided for @loginRequiredToRate.
  ///
  /// In id, this message translates to:
  /// **'Silakan masuk terlebih dahulu untuk memberi rating.'**
  String get loginRequiredToRate;

  /// No description provided for @reviewsCountLabel.
  ///
  /// In id, this message translates to:
  /// **'({count} ulasan)'**
  String reviewsCountLabel(int count);

  /// No description provided for @navHome.
  ///
  /// In id, this message translates to:
  /// **'Beranda'**
  String get navHome;

  /// No description provided for @navExplore.
  ///
  /// In id, this message translates to:
  /// **'Jelajah'**
  String get navExplore;

  /// No description provided for @navPrayer.
  ///
  /// In id, this message translates to:
  /// **'Salat'**
  String get navPrayer;

  /// No description provided for @navFavorites.
  ///
  /// In id, this message translates to:
  /// **'Favorit'**
  String get navFavorites;

  /// No description provided for @navProfile.
  ///
  /// In id, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @greetingMorning.
  ///
  /// In id, this message translates to:
  /// **'Selamat pagi'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In id, this message translates to:
  /// **'Selamat siang'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In id, this message translates to:
  /// **'Selamat sore'**
  String get greetingEvening;

  /// No description provided for @greetingNight.
  ///
  /// In id, this message translates to:
  /// **'Selamat malam'**
  String get greetingNight;

  /// No description provided for @travelerFallback.
  ///
  /// In id, this message translates to:
  /// **'Pelancong'**
  String get travelerFallback;

  /// No description provided for @searchInExplore.
  ///
  /// In id, this message translates to:
  /// **'Cari di Eksplorasi'**
  String get searchInExplore;

  /// No description provided for @searchHotelsAction.
  ///
  /// In id, this message translates to:
  /// **'Cari Hotel'**
  String get searchHotelsAction;

  /// No description provided for @clearSearchTooltip.
  ///
  /// In id, this message translates to:
  /// **'Hapus pencarian'**
  String get clearSearchTooltip;

  /// No description provided for @exploreFilterTooltip.
  ///
  /// In id, this message translates to:
  /// **'Filter destinasi'**
  String get exploreFilterTooltip;

  /// No description provided for @allLabel.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get allLabel;

  /// No description provided for @favoritesAllCount.
  ///
  /// In id, this message translates to:
  /// **'Semua ({count})'**
  String favoritesAllCount(int count);

  /// No description provided for @favoritesDestinationsCount.
  ///
  /// In id, this message translates to:
  /// **'Destinasi ({count})'**
  String favoritesDestinationsCount(int count);

  /// No description provided for @favoritesRestaurantsCount.
  ///
  /// In id, this message translates to:
  /// **'Restoran ({count})'**
  String favoritesRestaurantsCount(int count);

  /// No description provided for @favoritesHotelsCount.
  ///
  /// In id, this message translates to:
  /// **'Hotel ({count})'**
  String favoritesHotelsCount(int count);

  /// No description provided for @selectedItemsCount.
  ///
  /// In id, this message translates to:
  /// **'{count} dipilih'**
  String selectedItemsCount(int count);

  /// No description provided for @menuCount.
  ///
  /// In id, this message translates to:
  /// **'{count} menu'**
  String menuCount(int count);

  /// No description provided for @menuLabel.
  ///
  /// In id, this message translates to:
  /// **'Menu'**
  String get menuLabel;

  /// No description provided for @countryIndonesia.
  ///
  /// In id, this message translates to:
  /// **'Indonesia'**
  String get countryIndonesia;

  /// No description provided for @womenPrayerArea.
  ///
  /// In id, this message translates to:
  /// **'Area salat wanita'**
  String get womenPrayerArea;

  /// No description provided for @ablutionFacility.
  ///
  /// In id, this message translates to:
  /// **'Tempat wudhu'**
  String get ablutionFacility;

  /// No description provided for @destinationCopiedToClipboard.
  ///
  /// In id, this message translates to:
  /// **'{name} disalin ke clipboard'**
  String destinationCopiedToClipboard(Object name);

  /// No description provided for @destinationInformationFacilities.
  ///
  /// In id, this message translates to:
  /// **'Informasi & Fasilitas'**
  String get destinationInformationFacilities;

  /// No description provided for @visitorPrayerAreaAvailable.
  ///
  /// In id, this message translates to:
  /// **'Tersedia area ibadah untuk pengunjung muslim'**
  String get visitorPrayerAreaAvailable;

  /// No description provided for @restaurantCopiedToClipboard.
  ///
  /// In id, this message translates to:
  /// **'{name} disalin ke clipboard'**
  String restaurantCopiedToClipboard(Object name);

  /// No description provided for @restaurantMenuTagline.
  ///
  /// In id, this message translates to:
  /// **'Pilihan hidangan halal & favorit pengunjung'**
  String get restaurantMenuTagline;

  /// No description provided for @deviceLocationStatus.
  ///
  /// In id, this message translates to:
  /// **'Status lokasi perangkat:'**
  String get deviceLocationStatus;

  /// No description provided for @refreshLocation.
  ///
  /// In id, this message translates to:
  /// **'Perbarui lokasi'**
  String get refreshLocation;

  /// No description provided for @checkingLocationPermission.
  ///
  /// In id, this message translates to:
  /// **'Memeriksa izin lokasi...'**
  String get checkingLocationPermission;

  /// No description provided for @gpsServiceUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Layanan GPS tidak aktif. Harap nyalakan GPS Anda.'**
  String get gpsServiceUnavailable;

  /// No description provided for @locationPermissionDeniedByUser.
  ///
  /// In id, this message translates to:
  /// **'Izin akses lokasi ditolak oleh pengguna.'**
  String get locationPermissionDeniedByUser;

  /// No description provided for @locationCoordinates.
  ///
  /// In id, this message translates to:
  /// **'Lat: {latitude}, Lng: {longitude}'**
  String locationCoordinates(Object latitude, Object longitude);

  /// No description provided for @nextPrayerLabel.
  ///
  /// In id, this message translates to:
  /// **'Salat berikutnya'**
  String get nextPrayerLabel;

  /// No description provided for @nextLabel.
  ///
  /// In id, this message translates to:
  /// **'Berikutnya'**
  String get nextLabel;

  /// No description provided for @qiblaLabel.
  ///
  /// In id, this message translates to:
  /// **'Kiblat'**
  String get qiblaLabel;

  /// No description provided for @offlinePrayerEstimate.
  ///
  /// In id, this message translates to:
  /// **'Perkiraan offline'**
  String get offlinePrayerEstimate;

  /// No description provided for @countryLabel.
  ///
  /// In id, this message translates to:
  /// **'Negara'**
  String get countryLabel;

  /// No description provided for @timezoneLabel.
  ///
  /// In id, this message translates to:
  /// **'Zona waktu'**
  String get timezoneLabel;

  /// No description provided for @dateLabel.
  ///
  /// In id, this message translates to:
  /// **'Tanggal'**
  String get dateLabel;

  /// No description provided for @calculationMethodLabel.
  ///
  /// In id, this message translates to:
  /// **'Metode kalkulasi'**
  String get calculationMethodLabel;

  /// No description provided for @prayerDataSource.
  ///
  /// In id, this message translates to:
  /// **'Sumber data'**
  String get prayerDataSource;

  /// No description provided for @loginRequired.
  ///
  /// In id, this message translates to:
  /// **'Silakan masuk terlebih dahulu.'**
  String get loginRequired;

  /// No description provided for @mosqueAddressLookupFailed.
  ///
  /// In id, this message translates to:
  /// **'Alamat otomatis gagal diambil, lengkapi manual.'**
  String get mosqueAddressLookupFailed;

  /// No description provided for @mosqueDescriptionOptional.
  ///
  /// In id, this message translates to:
  /// **'Deskripsi (opsional)'**
  String get mosqueDescriptionOptional;

  /// No description provided for @mosqueActiveVisible.
  ///
  /// In id, this message translates to:
  /// **'Aktif (tampil ke pengguna)'**
  String get mosqueActiveVisible;

  /// No description provided for @backAction.
  ///
  /// In id, this message translates to:
  /// **'Kembali'**
  String get backAction;

  /// No description provided for @facilityUnavailable.
  ///
  /// In id, this message translates to:
  /// **'{facility} (tidak tersedia)'**
  String facilityUnavailable(Object facility);

  /// No description provided for @mapsPageTitle.
  ///
  /// In id, this message translates to:
  /// **'Peta Wisata & Fasilitas'**
  String get mapsPageTitle;

  /// No description provided for @currentLocationLabel.
  ///
  /// In id, this message translates to:
  /// **'Lokasi saat ini'**
  String get currentLocationLabel;

  /// No description provided for @qiblaFromNorth.
  ///
  /// In id, this message translates to:
  /// **'Arah kiblat dari utara'**
  String get qiblaFromNorth;

  /// No description provided for @qiblaAlignedMessage.
  ///
  /// In id, this message translates to:
  /// **'Anda sudah menghadap kiblat'**
  String get qiblaAlignedMessage;

  /// No description provided for @qiblaRotateDeviceMessage.
  ///
  /// In id, this message translates to:
  /// **'Putar perangkat sampai ikon masjid berada di atas'**
  String get qiblaRotateDeviceMessage;

  /// No description provided for @qiblaCompassUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Sensor kompas tidak tersedia. Ikuti arah ikon masjid dari arah utara peta.'**
  String get qiblaCompassUnavailable;

  /// No description provided for @compassNorthShort.
  ///
  /// In id, this message translates to:
  /// **'U'**
  String get compassNorthShort;

  /// No description provided for @compassSouthShort.
  ///
  /// In id, this message translates to:
  /// **'S'**
  String get compassSouthShort;

  /// No description provided for @compassEastShort.
  ///
  /// In id, this message translates to:
  /// **'T'**
  String get compassEastShort;

  /// No description provided for @compassWestShort.
  ///
  /// In id, this message translates to:
  /// **'B'**
  String get compassWestShort;

  /// No description provided for @searchResultsCount.
  ///
  /// In id, this message translates to:
  /// **'Hasil pencarian ({count})'**
  String searchResultsCount(int count);

  /// No description provided for @closeAction.
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get closeAction;

  /// No description provided for @noFavoritesTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada item favorit'**
  String get noFavoritesTitle;

  /// No description provided for @noFavoritesHint.
  ///
  /// In id, this message translates to:
  /// **'Ketuk ikon hati pada destinasi, restoran, atau hotel untuk menyimpannya'**
  String get noFavoritesHint;

  /// No description provided for @halalGuarantee.
  ///
  /// In id, this message translates to:
  /// **'Jaminan Halal'**
  String get halalGuarantee;

  /// No description provided for @open24Hours.
  ///
  /// In id, this message translates to:
  /// **'Buka 24 Jam'**
  String get open24Hours;

  /// No description provided for @failedGetCoordinates.
  ///
  /// In id, this message translates to:
  /// **'Gagal mendapatkan koordinat: {error}'**
  String failedGetCoordinates(Object error);

  /// No description provided for @manualMosqueInput.
  ///
  /// In id, this message translates to:
  /// **'Input manual'**
  String get manualMosqueInput;

  /// No description provided for @searchNearestMosque.
  ///
  /// In id, this message translates to:
  /// **'Cari masjid terdekat dari lokasi saya'**
  String get searchNearestMosque;

  /// No description provided for @mosqueSearchInstructions.
  ///
  /// In id, this message translates to:
  /// **'Cari masjid terdekat dari lokasi Anda, atau ketik nama kota.\nData dari OpenStreetMap. Tekan + untuk input manual.'**
  String get mosqueSearchInstructions;

  /// No description provided for @noNearbyMosques.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada masjid ditemukan di area ini.'**
  String get noNearbyMosques;

  /// No description provided for @automaticAddressFailed.
  ///
  /// In id, this message translates to:
  /// **'Alamat otomatis gagal diambil, lengkapi manual.'**
  String get automaticAddressFailed;

  /// No description provided for @mosqueCoordinatesMissing.
  ///
  /// In id, this message translates to:
  /// **'Koordinat masjid ini belum diatur.'**
  String get mosqueCoordinatesMissing;

  /// No description provided for @deleteMosquesTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus Masjid?'**
  String get deleteMosquesTitle;

  /// No description provided for @deleteMosquesConfirmation.
  ///
  /// In id, this message translates to:
  /// **'{count} masjid akan dihapus permanen.'**
  String deleteMosquesConfirmation(int count);

  /// No description provided for @manageMosques.
  ///
  /// In id, this message translates to:
  /// **'Kelola Masjid'**
  String get manageMosques;

  /// No description provided for @searchMosques.
  ///
  /// In id, this message translates to:
  /// **'Cari Masjid'**
  String get searchMosques;

  /// No description provided for @manualInputTooltip.
  ///
  /// In id, this message translates to:
  /// **'Input manual'**
  String get manualInputTooltip;

  /// No description provided for @mosqueFetchFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengambil data masjid.'**
  String get mosqueFetchFailed;

  /// No description provided for @mosqueLoadMoreFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat lebih banyak masjid.'**
  String get mosqueLoadMoreFailed;

  /// No description provided for @mosqueSearchFailed.
  ///
  /// In id, this message translates to:
  /// **'Pencarian masjid gagal.'**
  String get mosqueSearchFailed;

  /// No description provided for @mosqueAddSuccess.
  ///
  /// In id, this message translates to:
  /// **'Masjid berhasil ditambahkan'**
  String get mosqueAddSuccess;

  /// No description provided for @mosqueAddFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menambah masjid.'**
  String get mosqueAddFailed;

  /// No description provided for @mosqueUpdateSuccess.
  ///
  /// In id, this message translates to:
  /// **'Masjid berhasil diperbarui'**
  String get mosqueUpdateSuccess;

  /// No description provided for @mosqueUpdateFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memperbarui masjid.'**
  String get mosqueUpdateFailed;

  /// No description provided for @mosqueDeleteSuccess.
  ///
  /// In id, this message translates to:
  /// **'Masjid berhasil dihapus'**
  String get mosqueDeleteSuccess;

  /// No description provided for @mosqueDeleteFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menghapus masjid.'**
  String get mosqueDeleteFailed;

  /// No description provided for @mosquesDeleteSuccess.
  ///
  /// In id, this message translates to:
  /// **'{count} masjid berhasil dihapus'**
  String mosquesDeleteSuccess(int count);

  /// No description provided for @mapsOsmMosqueSearchFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mencari masjid di OpenStreetMap.'**
  String get mapsOsmMosqueSearchFailed;

  /// No description provided for @mapsNearbyMosqueSearchFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mencari masjid terdekat.'**
  String get mapsNearbyMosqueSearchFailed;

  /// No description provided for @addMosque.
  ///
  /// In id, this message translates to:
  /// **'Tambah Masjid'**
  String get addMosque;

  /// No description provided for @mosqueSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari nama atau kota...'**
  String get mosqueSearchHint;

  /// No description provided for @loadMore.
  ///
  /// In id, this message translates to:
  /// **'Muat lebih banyak'**
  String get loadMore;

  /// No description provided for @noMosquesSaved.
  ///
  /// In id, this message translates to:
  /// **'Belum ada masjid tersimpan.'**
  String get noMosquesSaved;

  /// No description provided for @editMosqueTitle.
  ///
  /// In id, this message translates to:
  /// **'Edit Masjid'**
  String get editMosqueTitle;

  /// No description provided for @mosqueName.
  ///
  /// In id, this message translates to:
  /// **'Nama masjid'**
  String get mosqueName;

  /// No description provided for @mosqueNameIndonesian.
  ///
  /// In id, this message translates to:
  /// **'Nama (Indonesia) *'**
  String get mosqueNameIndonesian;

  /// No description provided for @mosqueNameTranslationHint.
  ///
  /// In id, this message translates to:
  /// **'Cukup isi nama dalam bahasa Indonesia. Inggris dan Arab diterjemahkan otomatis.'**
  String get mosqueNameTranslationHint;

  /// No description provided for @mosqueDescriptionTranslationHint.
  ///
  /// In id, this message translates to:
  /// **'Deskripsi diterjemahkan otomatis ke Inggris dan Arab.'**
  String get mosqueDescriptionTranslationHint;

  /// No description provided for @activeAndVisible.
  ///
  /// In id, this message translates to:
  /// **'Aktif (tampil ke pengguna)'**
  String get activeAndVisible;

  /// No description provided for @selectedLocationPoint.
  ///
  /// In id, this message translates to:
  /// **'Titik lokasi dipilih'**
  String get selectedLocationPoint;

  /// No description provided for @chooseMosquePoint.
  ///
  /// In id, this message translates to:
  /// **'Pilih titik di peta'**
  String get chooseMosquePoint;

  /// No description provided for @tapToChooseMosquePoint.
  ///
  /// In id, this message translates to:
  /// **'Tap untuk memilih lokasi masjid di peta'**
  String get tapToChooseMosquePoint;

  /// No description provided for @prayerScheduleDetailTitle.
  ///
  /// In id, this message translates to:
  /// **'Detail Jadwal'**
  String get prayerScheduleDetailTitle;

  /// No description provided for @prayerScheduleTitle.
  ///
  /// In id, this message translates to:
  /// **'Jadwal salat'**
  String get prayerScheduleTitle;

  /// No description provided for @managePrayerSchedules.
  ///
  /// In id, this message translates to:
  /// **'Kelola Jadwal Salat'**
  String get managePrayerSchedules;

  /// No description provided for @prayerTimesSection.
  ///
  /// In id, this message translates to:
  /// **'Waktu salat'**
  String get prayerTimesSection;

  /// No description provided for @addPrayerSchedule.
  ///
  /// In id, this message translates to:
  /// **'Tambah jadwal'**
  String get addPrayerSchedule;

  /// No description provided for @locationAndDate.
  ///
  /// In id, this message translates to:
  /// **'Lokasi dan tanggal'**
  String get locationAndDate;

  /// No description provided for @dataSourceLabel.
  ///
  /// In id, this message translates to:
  /// **'Sumber data'**
  String get dataSourceLabel;

  /// No description provided for @methodLabel.
  ///
  /// In id, this message translates to:
  /// **'Metode'**
  String get methodLabel;

  /// No description provided for @sourceLabel.
  ///
  /// In id, this message translates to:
  /// **'Sumber'**
  String get sourceLabel;

  /// No description provided for @manualSource.
  ///
  /// In id, this message translates to:
  /// **'Manual'**
  String get manualSource;

  /// No description provided for @signInRequiredForSchedule.
  ///
  /// In id, this message translates to:
  /// **'Silakan masuk untuk menambahkan jadwal salat.'**
  String get signInRequiredForSchedule;

  /// No description provided for @prayerScheduleSaveFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyimpan: {error}'**
  String prayerScheduleSaveFailed(Object error);

  /// No description provided for @prayerScheduleLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat jadwal: {error}'**
  String prayerScheduleLoadFailed(Object error);

  /// No description provided for @prayerScheduleDeleteFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menghapus jadwal: {error}'**
  String prayerScheduleDeleteFailed(Object error);

  /// No description provided for @deletePrayerSchedulesTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus Jadwal?'**
  String get deletePrayerSchedulesTitle;

  /// No description provided for @deletePrayerSchedulesConfirmation.
  ///
  /// In id, this message translates to:
  /// **'{count} jadwal akan dihapus permanen.'**
  String deletePrayerSchedulesConfirmation(int count);

  /// No description provided for @searchCityTitle.
  ///
  /// In id, this message translates to:
  /// **'Cari Kota'**
  String get searchCityTitle;

  /// No description provided for @enterCityHint.
  ///
  /// In id, this message translates to:
  /// **'Masukkan nama kota (contoh: Bali)'**
  String get enterCityHint;

  /// No description provided for @cityNotFound.
  ///
  /// In id, this message translates to:
  /// **'Kota tidak ditemukan.'**
  String get cityNotFound;

  /// No description provided for @citySearchFailed.
  ///
  /// In id, this message translates to:
  /// **'Kota tidak ditemukan atau gagal memuat.'**
  String get citySearchFailed;

  /// No description provided for @searchCityHint.
  ///
  /// In id, this message translates to:
  /// **'Cari kota...'**
  String get searchCityHint;

  /// No description provided for @noPrayerSchedulesSaved.
  ///
  /// In id, this message translates to:
  /// **'Belum ada jadwal tersimpan.'**
  String get noPrayerSchedulesSaved;

  /// No description provided for @prayerFajr.
  ///
  /// In id, this message translates to:
  /// **'Subuh'**
  String get prayerFajr;

  /// No description provided for @prayerSunrise.
  ///
  /// In id, this message translates to:
  /// **'Syuruq'**
  String get prayerSunrise;

  /// No description provided for @prayerDhuhr.
  ///
  /// In id, this message translates to:
  /// **'Zuhur'**
  String get prayerDhuhr;

  /// No description provided for @prayerAsr.
  ///
  /// In id, this message translates to:
  /// **'Asar'**
  String get prayerAsr;

  /// No description provided for @prayerMaghrib.
  ///
  /// In id, this message translates to:
  /// **'Maghrib'**
  String get prayerMaghrib;

  /// No description provided for @prayerIsha.
  ///
  /// In id, this message translates to:
  /// **'Isya'**
  String get prayerIsha;

  /// No description provided for @cachedPrayerScheduleUpdating.
  ///
  /// In id, this message translates to:
  /// **'Jadwal tersimpan, sedang diperbarui...'**
  String get cachedPrayerScheduleUpdating;

  /// No description provided for @estimatedOffline.
  ///
  /// In id, this message translates to:
  /// **'Perkiraan offline'**
  String get estimatedOffline;

  /// No description provided for @sourceNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Sumber: {source}'**
  String sourceNameLabel(Object source);

  /// No description provided for @locationFound.
  ///
  /// In id, this message translates to:
  /// **'Lokasi ditemukan'**
  String get locationFound;

  /// No description provided for @locationUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Gagal mendapatkan lokasi'**
  String get locationUnavailable;

  /// No description provided for @lessThanMinute.
  ///
  /// In id, this message translates to:
  /// **'Kurang dari 1 menit lagi'**
  String get lessThanMinute;

  /// No description provided for @timeRemainingHoursMinutes.
  ///
  /// In id, this message translates to:
  /// **'Sisa {hours} jam {minutes} menit'**
  String timeRemainingHoursMinutes(int hours, int minutes);

  /// No description provided for @timeRemainingMinutes.
  ///
  /// In id, this message translates to:
  /// **'Sisa {minutes} menit'**
  String timeRemainingMinutes(int minutes);

  /// No description provided for @itemCountLabel.
  ///
  /// In id, this message translates to:
  /// **'{count} item'**
  String itemCountLabel(int count);

  /// No description provided for @priceVaries.
  ///
  /// In id, this message translates to:
  /// **'Harga bervariasi'**
  String get priceVaries;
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
      <String>['ar', 'en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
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
