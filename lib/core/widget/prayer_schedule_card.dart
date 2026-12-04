import 'package:flutter/material.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/data/models/prayer_schedule.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';

class PrayerScheduleCard extends StatelessWidget {
  final PrayerScheduleModel schedule;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const PrayerScheduleCard({
    super.key,
    required this.schedule,
    required this.isSelected,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: isSelected ? AppColors.darkOlive.withOpacity(0.1) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: isSelected ? AppColors.darkOlive : Colors.transparent, width: 2),
      ),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              if (isSelected)
                const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: Icon(Icons.check_circle, color: AppColors.darkOlive),
                )
              else
                const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: Icon(Icons.mosque_outlined, color: AppColors.mediumBrown),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${schedule.city}, ${schedule.country}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.darkOlive),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${schedule.scheduleDate.day}/${schedule.scheduleDate.month}/${schedule.scheduleDate.year} • ${schedule.timezone}',
                      style: const TextStyle(fontSize: 12, color: AppColors.mediumBrown),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${l10n.prayerFajr} ${schedule.fajr} • ${l10n.prayerDhuhr} ${schedule.dhuhr} • ${l10n.prayerAsr} ${schedule.asr}',
                      style: const TextStyle(fontSize: 12, color: Colors.black87),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}