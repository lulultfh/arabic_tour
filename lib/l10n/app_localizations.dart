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
