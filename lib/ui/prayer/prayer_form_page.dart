import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:latlong2/latlong.dart';
import 'package:arabic_tour/bloc/maps/maps_bloc.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/widget/custom_button.dart';
import 'package:arabic_tour/core/widget/custom_textfield.dart';
import 'package:arabic_tour/data/repositories/prayer_repository.dart';
import 'package:arabic_tour/data/models/prayer_schedule.dart';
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

class PrayerFormPage extends StatefulWidget {
  final PrayerScheduleModel? initialSchedule; // Dari search Aladhan
  final PrayerScheduleModel? existingSchedule; // Dari DB (edit)

  const PrayerFormPage({super.key, this.initialSchedule, this.existingSchedule});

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
    final schedule = widget.existingSchedule ?? widget.initialSchedule;
    _scheduleDate = schedule?.scheduleDate ?? DateTime.now();
    _cityController = TextEditingController(text: schedule?.city);
    _countryController = TextEditingController(text: schedule?.country ?? 'Indonesia');
    _timezoneController = TextEditingController(text: schedule?.timezone ?? 'Asia/Jakarta');
    _dateController = TextEditingController(text: _formatDate(_scheduleDate));
    _calculationMethodController = TextEditingController(text: schedule?.calculationMethod ?? 'Kementerian Agama Republik Indonesia');
    _sourceController = TextEditingController(text: schedule?.source ?? 'Manual');
    _timeControllers = {
      'fajr': TextEditingController(text: schedule?.fajr),
      'sunrise': TextEditingController(text: schedule?.sunrise),
      'dhuhr': TextEditingController(text: schedule?.dhuhr),
      'asr': TextEditingController(text: schedule?.asr),
      'maghrib': TextEditingController(text: schedule?.maghrib),
      'isha': TextEditingController(text: schedule?.isha),
    };
  }

  @override
  void dispose() {
    for (final c in [_cityController, _countryController, _timezoneController, _dateController, _calculationMethodController, _sourceController, ..._timeControllers.values]) {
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
        if (place.city.isNotEmpty) _cityController.text = place.city.replaceFirst(RegExp(r'^(Kota|Kabupaten|Kab\.?)\s+', caseSensitive: false), '');
        if (place.country.isNotEmpty) _countryController.text = place.country;
      });
    } else if (state is MapsLoadFailure) {
      setState(() => _waitingForGps = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.errorMessage)));
    }
  }

  Future<void> _selectDate() async {
    final selected = await showDatePicker(context: context, initialDate: _scheduleDate, firstDate: DateTime(2020), lastDate: DateTime(2100));
    if (selected == null) return;
    setState(() {
      _scheduleDate = selected;
      _dateController.text = _formatDate(selected);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('User tidak login')));
      setState(() => _isSaving = false);
      return;
    }

    final schedule = PrayerScheduleModel(
      id: widget.existingSchedule?.id,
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
      if (widget.existingSchedule != null) {
        await _repo.updatePrayerSchedule(widget.existingSchedule!.id!, schedule);
      } else {
        await _repo.addPrayerSchedule(schedule);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingSchedule != null;

    return BlocListener<MapsBloc, MapsState>(
      listener: _onMapsState,
      child: Scaffold(
        backgroundColor: AppColors.lightSage,
        appBar: AppBar(
          backgroundColor: AppColors.darkRed,
          foregroundColor: AppColors.white,
          title: Text(isEditing ? 'Edit Jadwal' : 'Simpan Jadwal'),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _sectionTitle('Informasi jadwal'),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: OutlinedButton.icon(
                  onPressed: _waitingForGps ? null : _useCurrentLocation,
                  icon: _waitingForGps ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.my_location),
                  label: Text(_waitingForGps ? 'Mencari lokasi...' : 'Gunakan lokasi saya (GPS)'),
                  style: OutlinedButton.styleFrom(foregroundColor: AppColors.darkOlive, minimumSize: const Size.fromHeight(48)),
                ),
              ),
              _field(_cityController, 'Nama kota', Icons.location_city_outlined),
              _field(_countryController, 'Negara', Icons.public_outlined),
              _field(
                _timezoneController,
                'Timezone, contoh: Asia/Jakarta',
                Icons.schedule,
              ),
              GestureDetector(
                onTap: _selectDate,
                child: AbsorbPointer(
                  child: _field(
                    _dateController,
                    'Tanggal jadwal',
                    Icons.calendar_today_outlined,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              _sectionTitle('Waktu sholat'),
              const SizedBox(height: 12),
              ..._timeFields(),
              const SizedBox(height: 10),
              _sectionTitle('Sumber data'),
              const SizedBox(height: 12),
              _field(
                _calculationMethodController,
                'Metode kalkulasi',
                Icons.calculate_outlined,
              ),
              _field(_sourceController, 'Source', Icons.source_outlined),
              const SizedBox(height: 14),
              PrimaryButton(
                text: isEditing ? 'Simpan Perubahan' : 'Tambah Jadwal',
                icon: Icons.check,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController controller, String hint, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: CustomTextField(
        controller: controller,
        hintText: hint,
        prefixIcon: icon,
        validator: _required,
      ),
    );
  }

  List<Widget> _timeFields() {
    const fields = [
      ('fajr', 'Subuh', Icons.nights_stay_outlined),
      ('sunrise', 'Syuruq', Icons.wb_twilight_outlined),
      ('dhuhr', 'Zuhur', Icons.wb_sunny_outlined),
      ('asr', 'Asar', Icons.sunny_snowing),
      ('maghrib', 'Maghrib', Icons.wb_twilight),
      ('isha', 'Isya', Icons.nightlight_outlined),
    ];

    return fields
        .map(
          (field) => _field(
            _timeControllers[field.$1]!,
            'Waktu ${field.$2}, contoh: 04:18',
            field.$3,
          ),
        )
        .toList();
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) return 'Bagian ini wajib diisi';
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
