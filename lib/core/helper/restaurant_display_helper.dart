import 'package:arabic_tour/data/models/restaurant_model.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';

String localizedHalalLabel(
  RestaurantModel restaurant,
  AppLocalizations l10n,
) {
  switch (restaurant.halalStatus.toLowerCase()) {
    case 'certified':
      return l10n.halalCertified;
    case 'self_claimed':
      return l10n.halalSelfClaimed;
    default:
      return '';
  }
}

String localizedRestaurantHours(
  RestaurantModel restaurant,
  AppLocalizations l10n,
) {
  final openingHours = restaurant.openingHours;
  final status = restaurant.isOpenNow
      ? l10n.restaurantOpenShort
      : l10n.restaurantClosedShort;

  if (openingHours.isEmpty) return status;
  if (openingHours['is_24_hours'] == true) return l10n.open24Hours;

  const dayKeys = [
    'monday',
    'tuesday',
    'wednesday',
    'thursday',
    'friday',
    'saturday',
    'sunday',
  ];
  const shortKeys = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];
  final dayIndex = DateTime.now().weekday - 1;
  final dayData =
      openingHours[dayKeys[dayIndex]] ?? openingHours[shortKeys[dayIndex]];

  if (dayData is Map && dayData['open'] != null && dayData['close'] != null) {
    return '$status • ${dayData['open']} - ${dayData['close']}';
  }
  if (dayData is String && dayData.contains('-')) {
    return '$status • $dayData';
  }
  return status;
}
