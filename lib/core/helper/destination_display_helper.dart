import 'package:arabic_tour/data/models/destination_model.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';

String localizedDestinationType(
  AppLocalizations l10n,
  String destinationType,
) {
  switch (destinationType.trim().toLowerCase()) {
    case 'destination':
      return l10n.typeGeneralDestination;
    case 'attraction':
      return l10n.typeAttraction;
    case 'cultural':
      return l10n.typeCultural;
    case 'nature':
      return l10n.typeNature;
    case 'religious':
      return l10n.typeReligious;
    case 'shopping':
      return l10n.typeShopping;
    case 'culinary':
      return l10n.typeCulinary;
    default:
      final raw = destinationType.replaceAll('_', ' ').trim();
      if (raw.isEmpty) return '';
      return raw[0].toUpperCase() + raw.substring(1);
  }
}

String localizedDestinationPrice(
  AppLocalizations l10n,
  DestinationModel destination,
) {
  if (destination.ticketPrice <= 0) return l10n.freePrice;

  final amount = destination.ticketPrice.round().toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  final symbol = destination.currency == 'IDR'
      ? 'Rp '
      : '${destination.currency} ';
  return '$symbol$amount';
}
