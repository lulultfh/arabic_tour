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
