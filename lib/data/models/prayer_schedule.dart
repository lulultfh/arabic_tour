class PrayerScheduleModel {
  final String? id;
  final String city;
  final String country;
  final String timezone;
  final DateTime scheduleDate;
  final String fajr;
  final String? sunrise;
  final String dhuhr;
  final String asr;
  final String maghrib;
  final String isha;
  final String? calculationMethod;
  final String? source;
  final String? profileId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  PrayerScheduleModel({
    this.id,
    required this.city,
    required this.country,
    required this.timezone,
    required this.scheduleDate,
    required this.fajr,
    this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    this.calculationMethod,
    this.source,
    this.profileId,
    this.createdAt,
    this.updatedAt,
  });

// ntar formattime dibuat component aja
  static String _formatTime(String? time) {
    if (time == null || time.isEmpty) return '';
    return time.split(':').take(2).join(':');
  }

  factory PrayerScheduleModel.fromJson(Map<String, dynamic> json) {
    return PrayerScheduleModel(
      id: json['id'],
      city: json['city'] ?? '',
      country: json['country'] ?? '',
      timezone: json['timezone'] ?? '',
      scheduleDate: json['schedule_date'] != null
          ? DateTime.parse(json['schedule_date'])
          : DateTime.now(),
      fajr: _formatTime(json['fajr']),
      sunrise: _formatTime(json['sunrise']),
      dhuhr: _formatTime(json['dhuhr']),
      asr: _formatTime(json['asr']),
      maghrib: _formatTime(json['maghrib']),
      isha: _formatTime(json['isha']),
      calculationMethod: json['calculation_method'],
      source: json['source'],
      profileId: json['profile_id'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'city': city,
      'country': country,
      'timezone': timezone,
      'schedule_date': scheduleDate.toIso8601String().split('T')[0],
      'fajr': fajr,
      'sunrise': sunrise,
      'dhuhr': dhuhr,
      'asr': asr,
      'maghrib': maghrib,
      'isha': isha,
      'calculation_method': calculationMethod,
      'source': source,
      'profile_id': profileId,
    };
  }
}