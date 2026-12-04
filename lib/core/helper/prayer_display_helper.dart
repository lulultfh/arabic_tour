import 'package:arabic_tour/l10n/app_localizations.dart';

String localizedPrayerName(String name, AppLocalizations l10n) {
  return switch (name) {
    'Subuh' => l10n.prayerFajr,
    'Syuruq' => l10n.prayerSunrise,
    'Zuhur' => l10n.prayerDhuhr,
    'Asar' => l10n.prayerAsr,
    'Maghrib' => l10n.prayerMaghrib,
    'Isya' => l10n.prayerIsha,
    _ => name,
  };
}
