import 'dart:math' as math;
import 'package:arabic_tour/data/models/prayer_schedule.dart';
import 'package:latlong2/latlong.dart';

class NextPrayerInfo {
  final String name;
  final String timeStr;
  final Duration remaining;
  const NextPrayerInfo({
    required this.name,
    required this.timeStr,
    required this.remaining,
  });
}

class PrayerTimeResolver {
  static const defaultLocation = LatLng(-7.7956, 110.3695);

  static Map<String, String> resolveTimes({
    required PrayerScheduleModel? schedule,
    required DateTime date,
    required LatLng location,
  }) {
    return _fromSchedule(schedule) ?? _calculateOffline(date, location);
  }

  static String? sunriseFrom(PrayerScheduleModel? schedule) {
    if (schedule == null) return null;
    final t = _cleanTime(schedule.sunrise);
    return t == '--:--' ? null : t;
  }

   static Map<String, String> withSunrise(
    Map<String, String> times,
    String? sunrise,
  ) {
    if (sunrise == null) return times;
    final out = <String, String>{};
    times.forEach((key, value) {
      out[key] = value;
      if (key == 'Subuh') out['Syuruq'] = sunrise;
    });
    return out;
  }

  static NextPrayerInfo nextPrayer(Map<String, String> times, DateTime now) {
    for (final entry in times.entries) {
      final parts = entry.value.split(':');
      if (parts.length != 2) continue;
      final target = DateTime(
        now.year,
        now.month,
        now.day,
        int.tryParse(parts[0]) ?? 0,
        int.tryParse(parts[1]) ?? 0,
      );
      if (target.isAfter(now)) {
        return NextPrayerInfo(
          name: entry.key,
          timeStr: entry.value,
          remaining: target.difference(now),
        );
      }
    }

    final fajr = times['Subuh'] ?? '04:15';
    final parts = fajr.split(':');
    final tomorrowFajr = DateTime(
      now.year,
      now.month,
      now.day + 1,
      int.tryParse(parts[0]) ?? 4,
      int.tryParse(parts[1]) ?? 15,
    );
    return NextPrayerInfo(
      name: 'Subuh',
      timeStr: fajr,
      remaining: tomorrowFajr.difference(now),
    );
  }

  static String _cleanTime(dynamic value) {
    final raw = value?.toString().trim() ?? '';
    final match = RegExp(r'(\d{1,2}:\d{2})').firstMatch(raw);
    if (match != null) {
      final parts = match.group(1)!.split(':');
      return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';
    }
    return raw.isEmpty ? '--:--' : raw;
  }

  static Map<String, String>? _fromSchedule(PrayerScheduleModel? schedule) {
    if (schedule == null) return null;
    final json = schedule.toJson();

    final fajr = _cleanTime(json['fajr'] ?? json['subuh']);
    final dhuhr = _cleanTime(json['dhuhr'] ?? json['zuhur'] ?? json['dzuhur']);
    if (fajr == '--:--' || dhuhr == '--:--') return null;

    return {
      'Subuh': fajr,
      'Zuhur': dhuhr,
      'Asar': _cleanTime(json['asr'] ?? json['asar'] ?? json['ashar']),
      'Maghrib': _cleanTime(json['maghrib']),
      'Isya': _cleanTime(json['isha'] ?? json['isya']),
    };
  }

  static Map<String, String> _calculateOffline(DateTime date, LatLng loc) {
    final tzOffset = date.timeZoneOffset.inMinutes / 60.0;
    final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays + 1;

    final gamma = (2 * math.pi / 365.0) * (dayOfYear - 1);
    final eqTime =
        229.18 *
        (0.000075 +
            0.001868 * math.cos(gamma) -
            0.032077 * math.sin(gamma) -
            0.014615 * math.cos(2 * gamma) -
            0.040849 * math.sin(2 * gamma));

    final decl =
        0.006918 -
        0.399912 * math.cos(gamma) +
        0.070257 * math.sin(gamma) -
        0.006758 * math.cos(2 * gamma) +
        0.000907 * math.sin(2 * gamma) -
        0.002697 * math.cos(3 * gamma) +
        0.00148 * math.sin(3 * gamma);

    final latRad = loc.latitude * math.pi / 180.0;
    final dhuhrHours =
        12.0 + tzOffset - (loc.longitude / 15.0) - (eqTime / 60.0);

    double hourAngle(double angleDeg) {
      final rad = angleDeg * math.pi / 180.0;
      final cosH =
          (-math.sin(rad) - math.sin(latRad) * math.sin(decl)) /
          (math.cos(latRad) * math.cos(decl));
      final clamped = cosH.clamp(-1.0, 1.0);
      return (math.acos(clamped) * 180.0 / math.pi) / 15.0;
    }

    final asrAngle =
        -math.atan(1.0 / (1.0 + math.tan((latRad - decl).abs()))) *
        180.0 /
        math.pi;

    String fmt(double hours) {
      final normalized = (hours + 24.0) % 24.0;
      final totalMinutes = (normalized * 60).round();
      final h = (totalMinutes ~/ 60) % 24;
      final m = totalMinutes % 60;
      return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
    }

    return {
      'Subuh': fmt(dhuhrHours - hourAngle(20.0) + (2 / 60.0)),
      'Zuhur': fmt(dhuhrHours + (3 / 60.0)),
      'Asar': fmt(dhuhrHours + hourAngle(asrAngle) + (2 / 60.0)),
      'Maghrib': fmt(dhuhrHours + hourAngle(0.833) + (2 / 60.0)),
      'Isya': fmt(dhuhrHours + hourAngle(18.0) + (2 / 60.0)),
    };
  }
}