import 'package:arabic_tour/ui/prayer/prayer_form_page.dart';
import 'package:flutter/material.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/data/models/prayer_schedule.dart';
import 'package:arabic_tour/data/repositories/prayer_repository.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';

class PrayerSearchPage extends StatefulWidget {
  const PrayerSearchPage({super.key});

  @override
  State<PrayerSearchPage> createState() => _PrayerSearchPageState();
}

class _PrayerSearchPageState extends State<PrayerSearchPage> {
  final _repo = PrayerRepository();
  final _controller = TextEditingController();
  List<PrayerScheduleModel> _results = [];
  bool _isLoading = false;
  String? _error;

  Future<void> _search() async {
    final query = _controller.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _isLoading = true;
      _error = null;
      _results = [];
    });

    try {
      // Cari berdasarkan nama kota (asumsi country default Indonesia, bisa dikembangkan)
      // Aladhan butuh country. Kita bisa gunakan "Indonesia" default atau biarkan user pilih.
      // Untuk simplifikasi, kita coba fetch dengan city=query, country=Indonesia dulu.
      // Jika gagal, coba tanpa country (tapi Aladhan butuh country).
      // Alternatif: gunakan endpoint /v1/timingsByCity dengan country=Indonesia.
      
      final schedule = await _repo.fetchFromAladhanByCity(
        city: query,
        country: 'Indonesia', // Bisa dibuat dinamis nanti
        date: DateTime.now(),
      );
      
      setState(() {
        _results = schedule == null ? [] : [schedule];
        _error = schedule == null
            ? AppLocalizations.of(context)!.cityNotFound
            : null;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = AppLocalizations.of(context)!.citySearchFailed;
        _isLoading = false;
      });
    }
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
        centerTitle: true,
        title: Text(l10n.searchCityTitle),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: l10n.searchCityHint,
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                    onSubmitted: (_) => _search(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _search,
                  icon: const Icon(Icons.search),
                  style: IconButton.styleFrom(backgroundColor: AppColors.darkOlive),
                ),
              ],
            ),
          ),
          if (_isLoading) const Center(child: CircularProgressIndicator()),
          if (_error != null) Padding(
            padding: const EdgeInsets.all(16),
            child: Text(_error!, style: const TextStyle(color: Colors.red)),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _results.length,
              itemBuilder: (context, index) {
                final item = _results[index];
                return Card(
                  color: Colors.white,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text('${item.city}, ${item.country}'),
                    subtitle: Text(
                      '${l10n.prayerFajr} ${item.fajr} • '
                      '${l10n.prayerDhuhr} ${item.dhuhr}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      // Buka form untuk konfirmasi & simpan
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PrayerFormPage(initialSchedule: item),
                        ),
                      );
                      if (result == true) Navigator.pop(context, true); // Kembali ke kelola
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}