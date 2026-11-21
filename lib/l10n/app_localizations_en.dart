// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get myProfile => 'My Profile';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get favourites => 'Favourites';

  @override
  String get downloads => 'Downloads';

  @override
  String get subscription => 'Subscription';

  @override
  String get manageSubscription => 'Manage your subscription plan';

  @override
  String get preferences => 'Preferences';

  @override
  String get language => 'Language';

  @override
  String get location => 'Location';

  @override
  String get support => 'Support';

  @override
  String get helpFaq => 'Help Center & FAQ';

  @override
  String get aboutTerms => 'About Us & Terms';

  @override
  String get appData => 'App Data';

  @override
  String get clearCache => 'Clear Cache';

  @override
  String get clearHistory => 'Clear History';

  @override
  String get logout => 'Log out';

  @override
  String get fullName => 'Full Name';

  @override
  String get enterYourName => 'Enter your name';

  @override
  String get nameRequired => 'Name cannot be empty';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get emailAddress => 'E-mail Address';

  @override
  String get nationality => 'Nationality';

  @override
  String get selectNationality => 'Select nationality';

  @override
  String get nationalityRequired => 'Please select your nationality';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get profileUpdated => 'Profile successfully updated!';

  @override
  String get changeProfilePicture => 'Change Profile Picture';

  @override
  String get searchCountry => 'Search country';

  @override
  String get aboutUsHeading => 'About Us';

  @override
  String get aboutUsContent =>
      'Welcome to Arabic Tour. We are a digital travel guide application designed to accompany and facilitate your journey in exploring interesting destinations with accurate and reliable information. Through this application, we are committed to providing a seamless navigation experience, tourism services, and user-friendly information access for anyone who wants to enjoy a practical and pleasant travel experience.';

  @override
  String get termsHeading => 'Terms & Conditions';

  @override
  String get termsContent =>
      'By downloading, registering, or using the Arabic Tour application, you are deemed to have read, understood, and agreed to all applicable terms and conditions. You are fully responsible for the confidentiality of your account and personal data while using our services. We always strive to maintain information security and provide the best service, but Arabic Tour is not responsible for issues beyond our reasonable control. These terms may be updated from time to time to enhance user comfort and security within the application.';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get continueLabel => 'Continue';

  @override
  String get languageChangeLater => 'You can change this anytime in Settings.';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingDiscoverTitle => 'Discover Indonesia';

  @override
  String get onboardingDiscoverDesc =>
      'Explore top destinations, nearby attractions, and local favorites in one place.';

  @override
  String get onboardingHalalTitle => 'Travel Muslim-Friendly';

  @override
  String get onboardingHalalDesc =>
      'Find halal food, mosques, prayer times, and Qibla direction wherever you go.';

  @override
  String get onboardingStartTitle => 'Start Your Journey';

  @override
  String get onboardingStartDesc =>
      'Sign in to save your favorites, or explore as a guest.';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get continueWithEmail => 'Continue with Email';

  @override
  String get browseAsGuest => 'Browse as Guest';

  @override
  String get loginTitle => 'Sign in to your account';

  @override
  String get loginSubtitle => 'Enter your email and password to continue.';

  @override
  String get emailRequired => 'Email is required';

  @override
  String get invalidEmailFormat => 'Please enter a valid email address';

  @override
  String get password => 'Password';

  @override
  String get passwordRequired => 'Password is required';

  @override
  String get passwordMinLength => 'Password must be at least 6 characters';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get noAccount => 'Don\'t have an account? ';

  @override
  String get signIn => 'Sign in';

  @override
  String get signUp => 'Sign up';

  @override
  String loginSuccess(Object name) {
    return 'Welcome back, $name!';
  }

  @override
  String get registerTitle => 'Create an account';

  @override
  String get registerSubtitle => 'Join us to save your favorite destinations.';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get confirmPasswordRequired => 'Please confirm your password';

  @override
  String get passwordMismatch => 'Passwords do not match';

  @override
  String get alreadyHaveAccount => 'Already have an account? ';

  @override
  String get registrationSuccess => 'Registration successful!';

  @override
  String get nameTooShort => 'Name must be at least 2 characters';

  @override
  String get invalidPhoneNumber => 'Phone number must be at least 10 digits';

  @override
  String get errorHotelNotFound => 'Hotel not found.';

  @override
  String get errorHotelLoadFailed =>
      'Failed to load hotel data. Please try again.';

  @override
  String get errorMenuLoadFailed =>
      'Failed to load hotel menu. Please try again.';

  @override
  String get errorDestinationNotFound => 'Destination not found.';

  @override
  String get errorDestinationLoadFailed =>
      'Failed to load destination data. Please try again.';

  @override
  String get errorUnauthorized =>
      'You do not have permission to access this data.';

  @override
  String get errorDataUnavailable => 'Data is not yet available.';

  @override
  String get errorDataStructure => 'A data structure error occurred.';

  @override
  String get errorInvalidLocation => 'Invalid location data.';

  @override
  String get errorNoInternet => 'No internet connection.';

  @override
  String get errorServerConnection => 'Unable to connect to the server.';

  @override
  String get errorConnectionTimeout => 'Request timeout. Please try again.';

  @override
  String get errorDataFormat => 'Invalid data format.';

  @override
  String get errorGeneric => 'An error occurred. Please try again.';

  @override
  String get hotelsTitle => 'Hotels';

  @override
  String get hotelsSubtitle => 'Muslim-friendly stays near you';

  @override
  String get searchHotelOrCity => 'Search hotel or city';

  @override
  String hotelsAvailableCount(int count) {
    return '$count hotels available';
  }

  @override
  String get sortFeaturedFirst => 'Featured first';

  @override
  String get sortHighestRating => 'Highest rating';

  @override
  String get sortNewestFirst => 'Newest first';

  @override
  String get muslimFriendlyFilters => 'Muslim-friendly filters';

  @override
  String get reset => 'Reset';

  @override
  String get applyFilters => 'Apply filters';

  @override
  String get halalBreakfast => 'Halal breakfast';

  @override
  String get prayerRoom => 'Prayer room';

  @override
  String get familyRoom => 'Family';

  @override
  String get featuredBadge => 'Featured';

  @override
  String get noHotelsFound => 'No hotels found';

  @override
  String get tryAdjustingSearchOrFilter =>
      'Try adjusting your search or filter.';

  @override
  String get retry => 'Retry';

  @override
  String get featuredDestinations => 'Featured Destinations';

  @override
  String get seeAll => 'See all';

  @override
  String get noFeaturedDestinations => 'No featured destinations yet';

  @override
  String get nearbyFromYou => 'Nearby from You';

  @override
  String get quickMenuDestination => 'Destination';

  @override
  String get quickMenuRestaurant => 'Restaurant';

  @override
  String get quickMenuHotels => 'Hotels';

  @override
  String get quickMenuMasjid => 'Masjid';

  @override
  String get quickMenuQibla => 'Qibla';
}
