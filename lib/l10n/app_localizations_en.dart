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
  String get myReviews => 'My Reviews';

  @override
  String get noReviewsYet => 'You haven\'t written any reviews yet.';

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
  String get clearCacheDescription =>
      'Clear temporary image data stored in the app\'s memory. Account data will not be affected.';

  @override
  String get confirmClearCache =>
      'Temporary image cache will be cleared. Continue?';

  @override
  String get cacheClearedMessage => 'Image cache cleared.';

  @override
  String get clearHistoryDescription =>
      'This list contains opened destinations, hotels, restaurants, and search terms.';

  @override
  String get confirmClearHistory =>
      'All opened-page and search history will be removed from this device.';

  @override
  String get historyClearedMessage => 'History cleared.';

  @override
  String get noHistoryEntries => 'There is no page or search history yet.';

  @override
  String get searchHistoryLabel => 'Search';

  @override
  String get visitedPageLabel => 'Page viewed';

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

  @override
  String get hotelCoordinatesUnavailable =>
      'Hotel location coordinates are not available for routing.';

  @override
  String hotelShareCopied(Object name) {
    return '\"$name\" info copied to share.';
  }

  @override
  String get restaurantMenuTitle => 'Restaurant menu';

  @override
  String get hotelMenuEmpty => 'No hotel food menu available yet.';

  @override
  String get halalBreakfastMenuLabel => 'Halal breakfast menu';

  @override
  String get muslimFriendlySectionTitle => 'Muslim-friendly';

  @override
  String get certifiedHalalBuffetAvailable =>
      'Certified halal buffet available';

  @override
  String get halalBreakfastInfoUnavailable =>
      'Halal breakfast info unavailable';

  @override
  String get familyRoomsTitle => 'Family rooms';

  @override
  String get connectingRoomsForFamilies => 'Connecting rooms for families';

  @override
  String get familyRoomInfoUnavailable => 'Family room info unavailable';

  @override
  String get prayerFacilitiesTitle => 'Prayer facilities';

  @override
  String get prayerRoomAvailable => 'Prayer room available';

  @override
  String qiblaWithDegree(int deg) {
    return 'Qibla $deg°';
  }

  @override
  String get qiblaDirectionTitle => 'Qibla direction';

  @override
  String get qiblaArrowInEveryRoom => 'Arrow in every room';

  @override
  String get aboutSectionTitle => 'About';

  @override
  String get hotelDefaultDescription =>
      'Muslim-friendly hotel with halal dining and comfortable family facilities.';

  @override
  String get showLess => 'Show less';

  @override
  String get readMore => 'Read more';

  @override
  String get viewRouteOnMap => 'View route on map';

  @override
  String get getDirections => 'Get directions';

  @override
  String get currentLocationError => 'Failed to get your current location.';

  @override
  String osmRouteLoadError(Object error) {
    return 'Failed to load OSM route: $error';
  }

  @override
  String get findingBestRoute => 'Finding best route...';

  @override
  String distanceLabel(Object distance) {
    return 'Distance $distance';
  }

  @override
  String get centerRouteTooltip => 'Center route';

  @override
  String routeOptionLabel(int index, Object duration, Object distance) {
    return 'Route $index · $duration ($distance)';
  }

  @override
  String get editHotel => 'Edit hotel';

  @override
  String get addHotel => 'Add hotel';

  @override
  String get save => 'Save';

  @override
  String get saveHotel => 'Save hotel';

  @override
  String get deleteHotel => 'Delete hotel';

  @override
  String confirmDeleteHotel(Object name) {
    return 'Delete \"$name\" permanently?';
  }

  @override
  String get photos => 'Photos';

  @override
  String get addPhoto => 'Add photo';

  @override
  String get cover => 'Cover';

  @override
  String get photoCoverHint =>
      'First photo is cover. Tap a photo to set cover.';

  @override
  String get details => 'Details';

  @override
  String get hotelName => 'Hotel name';

  @override
  String get requiredField => 'This field is required';

  @override
  String get category => 'Category';

  @override
  String get description => 'Description';

  @override
  String get pickLocationOnMap => 'Pick location on map';

  @override
  String changeLocation(Object lat, Object lng) {
    return 'Change location ($lat, $lng)';
  }

  @override
  String get address => 'Address';

  @override
  String get city => 'City';

  @override
  String get province => 'Province';

  @override
  String get muslimFriendly => 'Muslim-friendly';

  @override
  String get familyRoomSubtitle => 'Connecting rooms available';

  @override
  String get halalBreakfastSubtitle => 'Certified halal buffet';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get prayerFacilities => 'Prayer facilities';

  @override
  String get qiblaDirection => 'Qibla direction (0–359°)';

  @override
  String get qiblaRangeError => 'Enter 0–359';

  @override
  String get general => 'General';

  @override
  String get pricePerNightIdr => 'Price per night (IDR)';

  @override
  String get navigationUrl => 'Navigation URL';

  @override
  String get featured => 'Featured';

  @override
  String get featuredSubtitle => 'Show first on the home list';

  @override
  String get active => 'Active';

  @override
  String get inactive => 'Inactive';

  @override
  String get activeSubtitle => 'Visible to travelers';

  @override
  String saveFailedWithError(Object error) {
    return 'Failed to save: $error';
  }

  @override
  String get manageHotels => 'Manage hotels';

  @override
  String get hidden => 'Hidden';

  @override
  String get editHotelSubtitle => 'Photos, details, location, facilities';

  @override
  String get viewDetail => 'View detail';

  @override
  String get viewDetailSubtitle => 'See it as a traveler does';

  @override
  String get hideFromTravelers => 'Hide from travelers';

  @override
  String get hideFromTravelersSubtitle =>
      'Keep the data, remove it from the list';

  @override
  String get showToTravelers => 'Show to travelers';

  @override
  String get showToTravelersSubtitle => 'Make it visible on the hotel list';

  @override
  String get removeFromFeatured => 'Remove from featured';

  @override
  String get removeFromFeaturedSubtitle =>
      'Stop showing it first on the home list';

  @override
  String get setAsFeatured => 'Set as featured';

  @override
  String get setAsFeaturedSubtitle => 'Highlight it first on the home list';

  @override
  String get deleteHotelSubtitle => 'Permanent. Menu items are deleted too.';

  @override
  String get filters => 'Filters';

  @override
  String get distanceFromYou => 'Distance from you';

  @override
  String withinKm(Object km) {
    return 'Within $km km';
  }

  @override
  String get priceRange => 'Price range';

  @override
  String get facilities => 'Facilities';

  @override
  String showHotelsCount(Object count) {
    return 'Show $count hotels';
  }

  @override
  String get searchStreetOrDestination => 'Search street or destination...';

  @override
  String get failedGetGpsLocation => 'Failed to get GPS location';

  @override
  String get locationNotFound => 'Location not found';

  @override
  String get failedSearchLocation => 'Failed to search location';

  @override
  String get fetchingAddressDetails => 'Fetching address details...';

  @override
  String get tapMapToPinLocation => 'Tap on the map to pin a location';

  @override
  String get useThisLocation => 'Use this location';

  @override
  String get whereDoYouWantToGo => 'Where do you want to go?';

  @override
  String get searchingLocation => 'Searching location...';

  @override
  String get searchDestination => 'Search destination';

  @override
  String destinationQueryNotFound(Object query) {
    return 'Destination \"$query\" not found.';
  }

  @override
  String get dataNotFound => 'Data not found.';

  @override
  String get editDestination => 'Edit Destination';

  @override
  String get addDestination => 'Add Destination';

  @override
  String get destinationPhotos => 'Destination Photos';

  @override
  String get chooseDestinationPhotos => 'Choose Destination Photos';

  @override
  String pickMultiplePhotosHint(Object max) {
    return 'You can select multiple photos at once (max. $max)';
  }

  @override
  String maxPhotosReached(Object max) {
    return 'Maximum $max photos per destination';
  }

  @override
  String photoCoverCounterHint(Object current, Object max) {
    return '$current/$max photos · First photo is cover. Tap another photo to set as cover.';
  }

  @override
  String get minOneDestinationPhoto => 'Add at least 1 destination photo';

  @override
  String get confirmSaveChangesTitle => 'Save Changes';

  @override
  String get confirmUpdateDestinationContent =>
      'Are you sure you want to update this destination?';

  @override
  String get confirmYesUpdate => 'Yes, Update';

  @override
  String get basicInformation => 'Basic Information';

  @override
  String get destinationName => 'Destination Name';

  @override
  String get describeDestinationHint =>
      'Describe what makes this destination special...';

  @override
  String get typeGeneralDestination => 'General Destination';

  @override
  String get typeAttraction => 'Attraction';

  @override
  String get typeCultural => 'Culture & History';

  @override
  String get typeNature => 'Nature';

  @override
  String get typeReligious => 'Religious';

  @override
  String get typeShopping => 'Shopping';

  @override
  String get typeCulinary => 'Culinary';

  @override
  String get locationAndAddress => 'Location & Address';

  @override
  String get coordinatesSelected => 'Coordinates Selected';

  @override
  String get pickOnOpenStreetMap => 'Pick Location on OpenStreetMap';

  @override
  String coordinatesLatLng(Object lat, Object lng) {
    return 'Lat: $lat, Lng: $lng';
  }

  @override
  String get tapMapToFillAddressHint =>
      'Tap to pin map location & fill address automatically';

  @override
  String get streetAddressRequired => 'Street address cannot be empty';

  @override
  String get ticketsAndOpeningHours => 'Tickets & Opening Hours';

  @override
  String get entranceTicketPriceIdr => 'Entrance Ticket Price (IDR)';

  @override
  String get ticketFreeHint => '0 (Leave blank if free)';

  @override
  String get openingHours => 'Opening Hours';

  @override
  String get hours24 => '24 Hours';

  @override
  String get setHours => 'Set Hours';

  @override
  String get operationalDays => 'Operational Days';

  @override
  String get everyDay => 'Every Day';

  @override
  String get mondayToSunday => 'Monday - Sunday';

  @override
  String get mondayToFriday => 'Monday - Friday';

  @override
  String get saturdayToSunday => 'Saturday - Sunday';

  @override
  String get openTime => 'Opening Time';

  @override
  String get closeTime => 'Closing Time';

  @override
  String get settings => 'Settings';

  @override
  String get showToUsers => 'Show to users';

  @override
  String get hideTemporarilySubtitle =>
      'Turn off to temporarily hide the destination';

  @override
  String get featuredDestination => 'Featured destination';

  @override
  String get deleteDestination => 'Delete Destination';

  @override
  String confirmDeleteDestination(Object name) {
    return 'Are you sure you want to permanently delete \"$name\"? This action cannot be undone.';
  }

  @override
  String get gpsServiceDisabled => 'Please enable GPS service first.';

  @override
  String get locationPermissionPermanentlyDenied =>
      'Location permission is permanently denied. Enable it in device settings.';

  @override
  String get stopTracking => 'Stop Tracking';

  @override
  String get startTracking => 'Start Tracking';

  @override
  String get restaurantAndParkingAvailable =>
      'Restaurant & parking area available';

  @override
  String get liveTracking => 'Live Tracking';

  @override
  String get locationPermissionNotGranted =>
      'Location permission has not been granted. Turn it on in device settings.';

  @override
  String get roadRoute => 'Road Route';

  @override
  String get removeFromFavorites => 'Remove from favorites';

  @override
  String get saveToFavorites => 'Save to favorites';

  @override
  String navigationActiveWithDuration(Object duration) {
    return 'Navigation Active • $duration';
  }

  @override
  String estimatedDurationWithDistance(Object duration, Object distance) {
    return 'Estimated $duration ($distance)';
  }

  @override
  String remainingDistance(Object distance) {
    return 'Remaining distance $distance';
  }

  @override
  String get tapBadgeToSwitchRoute => 'Tap badge on map to switch route';

  @override
  String get openNowStatus => 'Open Now';

  @override
  String get noDestinationDescription =>
      'No description available for this destination yet.';

  @override
  String get facilityPrayerRoom => 'Prayer Room';

  @override
  String get facilityRestaurant => 'Restaurant';

  @override
  String get facilityParkingArea => 'Parking Area';

  @override
  String get searchHalalRestaurant => 'Search halal restaurant...';

  @override
  String get halalChip => 'Halal';

  @override
  String get openNowChip => 'Open now';

  @override
  String get nearestChip => 'Nearest';

  @override
  String get noMatchingRestaurants => 'No matching restaurants found';

  @override
  String get editRestaurant => 'Edit Restaurant';

  @override
  String get addRestaurant => 'Add Restaurant';

  @override
  String get restaurantPhotos => 'Restaurant Photos';

  @override
  String get chooseRestaurantPhotos => 'Choose Restaurant Photos';

  @override
  String maxPhotosPerRestaurant(Object max) {
    return 'Maximum $max photos per restaurant';
  }

  @override
  String get minOneRestaurantPhoto => 'Add at least 1 restaurant photo';

  @override
  String get confirmUpdateRestaurantContent =>
      'Are you sure you want to update this restaurant?';

  @override
  String get restaurantName => 'Restaurant Name';

  @override
  String get restaurantNameRequired => 'Restaurant name cannot be empty';

  @override
  String get halalStatus => 'Halal Status';

  @override
  String get halalCertified => 'Halal Certified';

  @override
  String get halalSelfClaimed => 'Self-Claimed Halal';

  @override
  String get halalUnknown => 'Unknown';

  @override
  String get halalCertificateNumberHint =>
      'MUI / BPJPH Halal Certificate Number (Optional)';

  @override
  String get describeRestaurantHint =>
      'Describe signature dishes & restaurant ambiance...';

  @override
  String get restaurantMenuListTitle => 'Restaurant Menu List';

  @override
  String menusAddedCount(Object count) {
    return '$count Menus Added';
  }

  @override
  String get addAndManageRestaurantMenu => 'Add & Manage Restaurant Menu';

  @override
  String get tapToOpenMenuListHint => 'Tap to open the menu list & entry page';

  @override
  String get priceRangeAndOpeningHours => 'Price Range & Opening Hours';

  @override
  String get priceCategoryPerPersonOptional =>
      'Price Category per Person (Optional)';

  @override
  String get priceTierBudget => 'Budget (< IDR 25k)';

  @override
  String get priceTierMid => 'Mid-range (IDR 25k–75k)';

  @override
  String get priceTierUpper => 'Upper-mid (IDR 75k–150k)';

  @override
  String get priceTierLuxury => 'Fine dining (> IDR 150k)';

  @override
  String get hideRestaurantTemporarilySubtitle =>
      'Turn off to temporarily hide the restaurant';

  @override
  String get featuredRestaurant => 'Featured restaurant';

  @override
  String get locationPermissionDenied => 'Location permission denied.';

  @override
  String photoGalleryWithCount(Object count) {
    return 'Photo Gallery ($count)';
  }

  @override
  String get manageMenu => 'Manage Menu';

  @override
  String get viewAllMenu => 'View All Menu';

  @override
  String get noMenuForRestaurant =>
      'No menu list available for this restaurant yet.';

  @override
  String manageAllMenuWithCount(Object count) {
    return 'Manage All Menu ($count)';
  }

  @override
  String viewAllMenuWithCount(Object count) {
    return 'View All Menu ($count)';
  }

  @override
  String get freePrice => 'Free';

  @override
  String get menuAvailable => 'Available';

  @override
  String get menuSoldOut => 'Sold Out';

  @override
  String get restaurantOpenShort => 'Open';

  @override
  String get restaurantClosedShort => 'Closed';

  @override
  String defaultMenuDescription(Object restaurantName) {
    return 'Featured menu from $restaurantName.';
  }

  @override
  String servedAtRestaurant(Object restaurantName) {
    return 'Served at $restaurantName';
  }

  @override
  String portionTimesPrice(Object count, Object price) {
    return '$count portions × $price';
  }

  @override
  String get viewRestaurant => 'View Restaurant';

  @override
  String get editMenu => 'Edit Menu';

  @override
  String get addMenu => 'Add Menu';

  @override
  String get addMenuPhotoOptional => 'Add Menu Photo (Optional)';

  @override
  String get menuCategory => 'Menu Category';

  @override
  String get menuCategoryFood => 'Food';

  @override
  String get menuCategoryDrink => 'Drink';

  @override
  String get menuCategorySnack => 'Snack';

  @override
  String get menuNameHint => 'Menu Name (e.g., Lamb Kebuli Rice)';

  @override
  String get menuNameRequired => 'Menu name is required';

  @override
  String get menuPriceHint => 'Menu Price (e.g., 35.000)';

  @override
  String get menuPriceRequired => 'Menu price is required';

  @override
  String get menuShortDescOptionalHint => 'Short menu description (Optional)';

  @override
  String get saveMenu => 'Save Menu';

  @override
  String get menuListTitle => 'Menu List';

  @override
  String get menuListUpdated => 'Menu list updated successfully';

  @override
  String get searchMenuHint => 'Search menu name...';

  @override
  String get filterCategoryTooltip => 'Filter Category';

  @override
  String get menuNotFound => 'Menu not found';

  @override
  String get emptyMenuAdminHint =>
      'Tap the + button to add a menu or adjust search filters.';

  @override
  String get deleteMenuTitle => 'Delete Menu';

  @override
  String confirmDeleteMenuContent(Object name) {
    return 'Are you sure you want to delete \"$name\" from the menu list?';
  }

  @override
  String get cancelAction => 'Cancel';

  @override
  String get deleteAction => 'Delete';

  @override
  String get logoutConfirmMessage => 'Are you sure you want to log out?';

  @override
  String get emergency => 'Emergency';

  @override
  String get roleTraveler => 'Traveler';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get guestName => 'Tamu';

  @override
  String get guestProfileDesc =>
      'Sign in to save favorites and manage your profile.';

  @override
  String get guestAccessPrompt =>
      'Sign in to view destination details and use features like favorites.';

  @override
  String get personalInfo => 'Personal Information';

  @override
  String get contactInfo => ' Contact';

  @override
  String get emailCannotChange => 'Email cannot be changed';

  @override
  String get deleteContactTitle => 'Delete contact?';

  @override
  String confirmDeleteContactContent(Object name, Object phone) {
    return '$name ($phone) will be deleted.';
  }

  @override
  String get addContactTooltip => 'Add contact';

  @override
  String get noEmergencyContacts => 'No emergency contacts yet.';

  @override
  String get inactiveStatus => 'Inactive';

  @override
  String get edit => 'Edit';

  @override
  String get editContact => 'Edit Contact';

  @override
  String get addContact => 'Add Contact';

  @override
  String get contactNameIdHint => 'Name';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get rateThisPlace => 'Rate This Place';

  @override
  String get updateYourRating => 'Update Your Rating';

  @override
  String yourRatingLabel(Object rating) {
    return 'Your rating: $rating';
  }

  @override
  String get tapStarToRate => 'Tap a star to give your rating';

  @override
  String get ratingCommentHint => 'Write a short review (optional)...';

  @override
  String get submitRating => 'Submit Rating';

  @override
  String get ratingSubmittedSuccess => 'Thank you! Your rating has been saved.';

  @override
  String get loginRequiredToRate => 'Please sign in first to leave a rating.';

  @override
  String reviewsCountLabel(int count) {
    return '($count reviews)';
  }

  @override
  String get navHome => 'Home';

  @override
  String get navExplore => 'Explore';

  @override
  String get navPrayer => 'Prayer';

  @override
  String get navFavorites => 'Favorites';

  @override
  String get navProfile => 'Profile';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get greetingNight => 'Good night';

  @override
  String get travelerFallback => 'Traveler';

  @override
  String get searchInExplore => 'Search destinations';

  @override
  String get searchHotelsAction => 'Search hotels';

  @override
  String get clearSearchTooltip => 'Clear search';

  @override
  String get exploreFilterTooltip => 'Explore filters';

  @override
  String get allLabel => 'All';

  @override
  String favoritesAllCount(int count) {
    return 'All ($count)';
  }

  @override
  String favoritesDestinationsCount(int count) {
    return 'Destinations ($count)';
  }

  @override
  String favoritesRestaurantsCount(int count) {
    return 'Restaurants ($count)';
  }

  @override
  String favoritesHotelsCount(int count) {
    return 'Hotels ($count)';
  }

  @override
  String selectedItemsCount(int count) {
    return '$count selected';
  }

  @override
  String menuCount(int count) {
    return '$count menus';
  }

  @override
  String get menuLabel => 'Menu';

  @override
  String get countryIndonesia => 'Indonesia';

  @override
  String get womenPrayerArea => 'Women\'s prayer area';

  @override
  String get ablutionFacility => 'Ablution facility';

  @override
  String destinationCopiedToClipboard(Object name) {
    return '$name copied to clipboard';
  }

  @override
  String get destinationInformationFacilities => 'Information & Facilities';

  @override
  String get visitorPrayerAreaAvailable =>
      'A prayer area is available for Muslim visitors';

  @override
  String restaurantCopiedToClipboard(Object name) {
    return '$name copied to clipboard';
  }

  @override
  String get restaurantMenuTagline => 'Halal dishes and guest favorites';

  @override
  String get deviceLocationStatus => 'Device location status:';

  @override
  String get refreshLocation => 'Refresh location';

  @override
  String get checkingLocationPermission => 'Checking location permission...';

  @override
  String get gpsServiceUnavailable => 'GPS service is off. Please turn on GPS.';

  @override
  String get locationPermissionDeniedByUser => 'Location access was denied.';

  @override
  String locationCoordinates(Object latitude, Object longitude) {
    return 'Lat: $latitude, Lng: $longitude';
  }

  @override
  String get nextPrayerLabel => 'Next prayer';

  @override
  String get nextLabel => 'Next';

  @override
  String get qiblaLabel => 'Qibla';

  @override
  String get offlinePrayerEstimate => 'Offline estimate';

  @override
  String get countryLabel => 'Country';

  @override
  String get timezoneLabel => 'Time zone';

  @override
  String get dateLabel => 'Date';

  @override
  String get calculationMethodLabel => 'Calculation method';

  @override
  String get prayerDataSource => 'Data source';

  @override
  String get loginRequired => 'Please log in first.';

  @override
  String get mosqueAddressLookupFailed =>
      'Could not retrieve the address automatically. Enter it manually.';

  @override
  String get mosqueDescriptionOptional => 'Description (optional)';

  @override
  String get mosqueActiveVisible => 'Active (visible to users)';

  @override
  String get backAction => 'Back';

  @override
  String facilityUnavailable(Object facility) {
    return '$facility (unavailable)';
  }

  @override
  String get mapsPageTitle => 'Tourism & Facilities Map';

  @override
  String get currentLocationLabel => 'Current location';

  @override
  String get qiblaFromNorth => 'Qibla direction from north';

  @override
  String get qiblaAlignedMessage => 'You are facing the Qibla';

  @override
  String get qiblaRotateDeviceMessage =>
      'Rotate your device until the mosque icon points upward';

  @override
  String get qiblaCompassUnavailable =>
      'The compass sensor is unavailable. Follow the mosque icon from the map\'s north direction.';

  @override
  String get compassNorthShort => 'N';

  @override
  String get compassSouthShort => 'S';

  @override
  String get compassEastShort => 'E';

  @override
  String get compassWestShort => 'W';

  @override
  String searchResultsCount(int count) {
    return 'Search results ($count)';
  }

  @override
  String get closeAction => 'Close';

  @override
  String get noFavoritesTitle => 'No favorite items yet';

  @override
  String get noFavoritesHint =>
      'Tap the heart icon on a destination, restaurant, or hotel to save it';

  @override
  String get halalGuarantee => 'Halal assurance';

  @override
  String get open24Hours => 'Open 24 hours';

  @override
  String failedGetCoordinates(Object error) {
    return 'Failed to get coordinates: $error';
  }

  @override
  String get manualMosqueInput => 'Enter manually';

  @override
  String get searchNearestMosque => 'Find mosques near my location';

  @override
  String get mosqueSearchInstructions =>
      'Find nearby mosques or enter a city name.\nData from OpenStreetMap. Tap + to add a mosque manually.';

  @override
  String get noNearbyMosques => 'No mosques found in this area.';

  @override
  String get automaticAddressFailed =>
      'Could not get the address automatically. Enter it manually.';

  @override
  String get mosqueCoordinatesMissing =>
      'Coordinates for this mosque have not been set.';

  @override
  String get deleteMosquesTitle => 'Delete mosques?';

  @override
  String deleteMosquesConfirmation(int count) {
    return '$count mosques will be permanently deleted.';
  }

  @override
  String get manageMosques => 'Manage Mosques';

  @override
  String get searchMosques => 'Search Mosques';

  @override
  String get manualInputTooltip => 'Manual input';

  @override
  String get mosqueFetchFailed => 'Failed to load mosques.';

  @override
  String get mosqueLoadMoreFailed => 'Failed to load more mosques.';

  @override
  String get mosqueSearchFailed => 'Mosque search failed.';

  @override
  String get mosqueAddSuccess => 'Mosque added successfully.';

  @override
  String get mosqueAddFailed => 'Failed to add mosque.';

  @override
  String get mosqueUpdateSuccess => 'Mosque updated successfully.';

  @override
  String get mosqueUpdateFailed => 'Failed to update mosque.';

  @override
  String get mosqueDeleteSuccess => 'Mosque deleted successfully.';

  @override
  String get mosqueDeleteFailed => 'Failed to delete mosque.';

  @override
  String mosquesDeleteSuccess(int count) {
    return '$count mosques deleted successfully.';
  }

  @override
  String get mapsOsmMosqueSearchFailed =>
      'Failed to search mosques on OpenStreetMap.';

  @override
  String get mapsNearbyMosqueSearchFailed => 'Failed to find nearby mosques.';

  @override
  String get addMosque => 'Add Mosque';

  @override
  String get mosqueSearchHint => 'Search by name or city...';

  @override
  String get loadMore => 'Load more';

  @override
  String get noMosquesSaved => 'No mosques saved yet.';

  @override
  String get editMosqueTitle => 'Edit Mosque';

  @override
  String get mosqueName => 'Mosque name';

  @override
  String get mosqueNameIndonesian => 'Name (Indonesian) *';

  @override
  String get mosqueNameTranslationHint =>
      'Enter the name in Indonesian only. English and Arabic are translated automatically.';

  @override
  String get mosqueDescriptionTranslationHint =>
      'The description is translated automatically into English and Arabic.';

  @override
  String get activeAndVisible => 'Active (visible to users)';

  @override
  String get selectedLocationPoint => 'Location point selected';

  @override
  String get chooseMosquePoint => 'Choose a point on the map';

  @override
  String get tapToChooseMosquePoint =>
      'Tap to choose the mosque\'s location on the map';

  @override
  String get prayerScheduleDetailTitle => 'Schedule Details';

  @override
  String get prayerScheduleTitle => 'Prayer Schedule';

  @override
  String get managePrayerSchedules => 'Manage Prayer Schedules';

  @override
  String get prayerTimesSection => 'Prayer Times';

  @override
  String get addPrayerSchedule => 'Add schedule';

  @override
  String get locationAndDate => 'Location and date';

  @override
  String get dataSourceLabel => 'Data source';

  @override
  String get methodLabel => 'Method';

  @override
  String get sourceLabel => 'Source';

  @override
  String get manualSource => 'Manual';

  @override
  String get signInRequiredForSchedule =>
      'Please sign in to add a prayer schedule.';

  @override
  String prayerScheduleSaveFailed(Object error) {
    return 'Failed to save: $error';
  }

  @override
  String prayerScheduleLoadFailed(Object error) {
    return 'Failed to load schedules: $error';
  }

  @override
  String prayerScheduleDeleteFailed(Object error) {
    return 'Failed to delete schedules: $error';
  }

  @override
  String get deletePrayerSchedulesTitle => 'Delete schedules?';

  @override
  String deletePrayerSchedulesConfirmation(int count) {
    return '$count schedules will be permanently deleted.';
  }

  @override
  String get searchCityTitle => 'Search City';

  @override
  String get enterCityHint => 'Enter a city name (e.g. Bali)';

  @override
  String get cityNotFound => 'City not found.';

  @override
  String get citySearchFailed => 'City not found or failed to load.';

  @override
  String get searchCityHint => 'Search city...';

  @override
  String get noPrayerSchedulesSaved => 'No saved schedules yet.';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerSunrise => 'Sunrise';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String get cachedPrayerScheduleUpdating => 'Saved schedule; updating...';

  @override
  String get estimatedOffline => 'Offline estimate';

  @override
  String sourceNameLabel(Object source) {
    return 'Source: $source';
  }

  @override
  String get locationFound => 'Location found';

  @override
  String get locationUnavailable => 'Could not get location';

  @override
  String get lessThanMinute => 'Less than 1 minute away';

  @override
  String timeRemainingHoursMinutes(int hours, int minutes) {
    return '$hours hr $minutes min remaining';
  }

  @override
  String timeRemainingMinutes(int minutes) {
    return '$minutes min remaining';
  }

  @override
  String itemCountLabel(int count) {
    return '$count items';
  }

  @override
  String get priceVaries => 'Price varies';
}
