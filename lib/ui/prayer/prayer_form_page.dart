import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:latlong2/latlong.dart';
import 'package:arabic_tour/bloc/maps/maps_bloc.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/data/models/prayer_schedule.dart';
import 'package:arabic_tour/data/repositories/prayer_repository.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

typedef GpsPlace = ({String city, String country});

Future<GpsPlace> reverseGeocodeCity(LatLng position) async {
  try {
    final placemarks = await Geocoding().placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );
    if (placemarks.isNotEmpty) {
      final p = placemarks.first;
      final city = p.subAdministrativeArea?.isNotEmpty == true
          ? p.subAdministrativeArea!
          : (p.locality ?? '');
      return (city: city, country: p.country ?? '');
    }
  } catch (_) {}
  return (city: '', country: '');
}

/// Tombol pill transparan dengan teks dan border putih.
/// Dibuat lokal agar GlassPill yang dipakai halaman lain tidak berubah.
class _AddPill extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;

  const _AddPill({required this.child, this.onTap});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(20);
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: radius,
        border: Border.all(color: Colors.white.withOpacity(0.6)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [child],
            ),
          ),
        ),
      ),
    );
  }
}

class PrayerFormPage extends StatefulWidget {
  // Diisi kalau jadwal berasal dari pencarian Aladhan
  final PrayerScheduleModel? initialSchedule;

  const PrayerFormPage({super.key, this.initialSchedule});

  @override
  State<PrayerFormPage> createState() => _PrayerFormPageState();
}

class _PrayerFormPageState extends State<PrayerFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _repo = PrayerRepository();

  late final TextEditingController _cityController;
  late final TextEditingController _countryController;
  late final TextEditingController _timezoneController;
  late final TextEditingController _dateController;
  late final TextEditingController _calculationMethodController;
  late final TextEditingController _sourceController;
  late final Map<String, TextEditingController> _timeControllers;

  late DateTime _scheduleDate;
  bool _waitingForGps = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final s = widget.initialSchedule;
    _scheduleDate = s?.scheduleDate ?? DateTime.now();

    _cityController = TextEditingController(text: s?.city);
    _countryController = TextEditingController(text: s?.country ?? 'Indonesia');
    _timezoneController = TextEditingController(text: s?.timezone ?? 'Asia/Jakarta');
    _dateController = TextEditingController(text: _formatDate(_scheduleDate));
    _calculationMethodController = TextEditingController(
      text: s?.calculationMethod ?? 'Kementerian Agama Republik Indonesia',
    );
    _sourceController = TextEditingController(text: s?.source ?? 'Manual');
    _timeControllers = {
      'fajr': TextEditingController(text: s?.fajr),
      'sunrise': TextEditingController(text: s?.sunrise),
      'dhuhr': TextEditingController(text: s?.dhuhr),
      'asr': TextEditingController(text: s?.asr),
      'maghrib': TextEditingController(text: s?.maghrib),
      'isha': TextEditingController(text: s?.isha),
    };
  }

  @override
  void dispose() {
    for (final c in [
      _cityController,
      _countryController,
      _timezoneController,
      _dateController,
      _calculationMethodController,
      _sourceController,
      ..._timeControllers.values,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _useCurrentLocation() {
    setState(() => _waitingForGps = true);
    context.read<MapsBloc>().add(const LoadMapsData());
  }

  Future<void> _onMapsState(BuildContext context, MapsState state) async {
    if (!_waitingForGps) return;
    if (state is MapsLoadSuccess) {
      final place = await reverseGeocodeCity(state.userLocation);
      if (!mounted) return;
      setState(() {
        _waitingForGps = false;
        if (place.city.isNotEmpty) {
          _cityController.text = place.city.replaceFirst(
            RegExp(r'^(Kota|Kabupaten|Kab\.?)\s+', caseSensitive: false),
            '',
          );
        }
        if (place.country.isNotEmpty) _countryController.text = place.country;
      });
    } else if (state is MapsLoadFailure) {
      setState(() => _waitingForGps = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.errorMessage)),
      );
    }
  }

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _scheduleDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (selected == null) return;
    setState(() {
      _scheduleDate = selected;
      _dateController.text = _formatDate(selected);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context)!;

    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.loginRequired)),
      );
      return;
    }

    setState(() => _isSaving = true);

    final schedule = PrayerScheduleModel(
      city: _cityController.text.trim(),
      country: _countryController.text.trim(),
      timezone: _timezoneController.text.trim(),
      scheduleDate: _scheduleDate,
      fajr: _timeControllers['fajr']!.text.trim(),
      sunrise: _timeControllers['sunrise']!.text.trim(),
      dhuhr: _timeControllers['dhuhr']!.text.trim(),
      asr: _timeControllers['asr']!.text.trim(),
      maghrib: _timeControllers['maghrib']!.text.trim(),
      isha: _timeControllers['isha']!.text.trim(),
      calculationMethod: _calculationMethodController.text.trim(),
      source: _sourceController.text.trim(),
      profileId: user.id,
    );

    try {
      await _repo.addPrayerSchedule(schedule);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.prayerScheduleSaveFailed(e.toString()))),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocListener<MapsBloc, MapsState>(
      listener: _onMapsState,
      child: Scaffold(
        backgroundColor: AppColors.pageBackground,
        appBar: AppBar(
          backgroundColor: AppColors.darkOlive,
          foregroundColor: AppColors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
          title: Text(l10n.prayerScheduleTitle),
         actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: _AddPill(
                onTap: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        l10n.addPrayerSchedule,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ),
        ],
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _sectionTitle(l10n.locationAndDate),
              const SizedBox(height: 12),
              _card([
                _row(
                  Icons.location_city_outlined,
                  l10n.city,
                  _cityController,
                  l10n: l10n,
                  hint: l10n.city,
                ),
                _row(
                  Icons.public_outlined,
                  l10n.countryLabel,
                  _countryController,
                  l10n: l10n,
                  hint: l10n.countryLabel,
                ),
                _row(
                  Icons.schedule,
                  l10n.timezoneLabel,
                  _timezoneController,
                  l10n: l10n,
                  hint: 'Asia/Jakarta',
                ),
                _row(
                  Icons.calendar_today_outlined,
                  l10n.dateLabel,
                  _dateController,
                  l10n: l10n,
                  readOnly: true,
                  onTap: _selectDate,
                ),
              ]),
              const SizedBox(height: 14),
              _sectionTitle(l10n.prayerTimesSection),
              const SizedBox(height: 12),
              _card([
                _row(Icons.nights_stay_outlined, l10n.prayerFajr, _timeControllers['fajr']!,
                    l10n: l10n, hint: '04:18', timeField: true),
                _row(Icons.wb_twilight_outlined, l10n.prayerSunrise, _timeControllers['sunrise']!,
                    l10n: l10n, hint: '05:30', timeField: true),
                _row(Icons.wb_sunny_outlined, l10n.prayerDhuhr, _timeControllers['dhuhr']!,
                    l10n: l10n, hint: '11:52', timeField: true),
                _row(Icons.sunny_snowing, l10n.prayerAsr, _timeControllers['asr']!,
                    l10n: l10n, hint: '15:12', timeField: true),
                _row(Icons.wb_twilight, l10n.prayerMaghrib, _timeControllers['maghrib']!,
                    l10n: l10n, hint: '17:58', timeField: true),
                _row(Icons.nightlight_outlined, l10n.prayerIsha, _timeControllers['isha']!,
                    l10n: l10n, hint: '19:10', timeField: true),
              ]),
              const SizedBox(height: 14),
              _sectionTitle(l10n.prayerDataSource),
              const SizedBox(height: 12),
              _card([
                _row(
                  Icons.calculate_outlined,
                  l10n.calculationMethodLabel,
                  _calculationMethodController,
                  l10n: l10n,
                  hint: l10n.calculationMethodLabel,
                ),
                _row(
                  Icons.source_outlined,
                  l10n.sourceLabel,
                  _sourceController,
                  l10n: l10n,
                  hint: 'Manual',
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(children: _withDividers(children)),
    );
  }

  List<Widget> _withDividers(List<Widget> rows) {
    final out = <Widget>[];
    for (var i = 0; i < rows.length; i++) {
      out.add(rows[i]);
      if (i < rows.length - 1) {
        out.add(const Divider(height: 1, indent: 48, color: Color(0xFFEDEBE4)));
      }
    }
    return out;
  }

  // Satu baris: ikon dan label di kiri, isian di kanan (gaya halaman detail)
  Widget _row(
    IconData icon,
    String label,
    TextEditingController controller, {
    required AppLocalizations l10n,
    String? hint,
    bool readOnly = false,
    bool timeField = false,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          children: [
            Icon(icon, color: AppColors.mediumBrown, size: 20),
            const SizedBox(width: 12),
            SizedBox(
              width: 80,
              child: Text(
                label,
                style: const TextStyle(fontSize: 14, color: Colors.black87),
              ),
            ),
            Expanded(
              child: TextFormField(
                controller: controller,
                readOnly: readOnly,
                onTap: onTap,
                textAlign: TextAlign.end,
                keyboardType: timeField ? TextInputType.datetime : TextInputType.text,
                validator: (value) => _required(value, l10n),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkOlive,
                ),
                decoration: InputDecoration(
                  hintText: hint,
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _required(String? value, AppLocalizations l10n) {
    if (value == null || value.trim().isEmpty) return l10n.fieldRequired;
    return null;
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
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