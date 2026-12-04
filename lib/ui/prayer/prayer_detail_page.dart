import 'package:flutter/material.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/data/models/prayer_schedule.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';

class PrayerDetailPage extends StatelessWidget {
  final PrayerScheduleModel schedule;

  const PrayerDetailPage({super.key, required this.schedule});

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  String _valueOrDash(String? value) {
    return (value == null || value.isEmpty) ? '-' : value;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColors.darkOlive,
        foregroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(l10n.prayerScheduleDetailTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _header(),
          const SizedBox(height: 20),
          _sectionTitle(l10n.prayerTimesSection),
          const SizedBox(height: 12),
          _card([
            _infoRow(Icons.nights_stay_outlined, l10n.prayerFajr, _valueOrDash(schedule.fajr)),
            _infoRow(Icons.wb_twilight_outlined, l10n.prayerSunrise, _valueOrDash(schedule.sunrise)),
            _infoRow(Icons.wb_sunny_outlined, l10n.prayerDhuhr, _valueOrDash(schedule.dhuhr)),
            _infoRow(Icons.sunny_snowing, l10n.prayerAsr, _valueOrDash(schedule.asr)),
            _infoRow(Icons.wb_twilight, l10n.prayerMaghrib, _valueOrDash(schedule.maghrib)),
            _infoRow(Icons.nightlight_outlined, l10n.prayerIsha, _valueOrDash(schedule.isha)),
          ]),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _header() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.mosque_outlined, color: AppColors.mediumBrown, size: 32),
          const SizedBox(height: 12),
          Text(
            '${schedule.city}, ${schedule.country}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20,
              color: AppColors.darkOlive,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${_formatDate(schedule.scheduleDate)} • ${schedule.timezone}',
            style: const TextStyle(fontSize: 13, color: AppColors.mediumBrown),
          ),
        ],
      ),
    );
  }

  Widget _card(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(children: children),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: AppColors.mediumBrown, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, color: Colors.black87),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.darkOlive,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.darkOlive,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
