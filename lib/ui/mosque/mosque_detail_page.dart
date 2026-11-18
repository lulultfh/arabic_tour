import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arabic_tour/bloc/mosque/mosque_bloc.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/data/models/mosque.dart';
import 'package:arabic_tour/ui/mosque/mosque_form_page.dart';

class MosqueDetailPage extends StatelessWidget {
  final MosqueModel mosque;
  final MosqueBloc mosqueBloc;

  const MosqueDetailPage({
    super.key,
    required this.mosque,
    required this.mosqueBloc,
  });

  String _valueOrDash(String? value) {
    return (value == null || value.isEmpty) ? '-' : value;
  }

  String _yesNo(bool value) => value ? 'Ada' : 'Tidak ada';

  Future<void> _edit(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: mosqueBloc,
          child: MosqueFormPage(existingMosque: mosque),
        ),
      ),
    );
    if (result == true && context.mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightSage,
      appBar: AppBar(
        backgroundColor: AppColors.darkRed,
        foregroundColor: AppColors.white,
        title: const Text('Detail Masjid'),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _edit(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _header(),
          const SizedBox(height: 20),
          _sectionTitle('Lokasi'),
          const SizedBox(height: 12),
          _card([
            _infoRow(Icons.place_outlined, 'Alamat', _valueOrDash(mosque.address)),
            _infoRow(Icons.location_city_outlined, 'Kota', _valueOrDash(mosque.city)),
            _infoRow(Icons.map_outlined, 'Provinsi', _valueOrDash(mosque.province)),
            _infoRow(Icons.public_outlined, 'Negara', _valueOrDash(mosque.country)),
            _infoRow(Icons.directions_outlined, 'Navigasi',
                _valueOrDash(mosque.navigationUrl)),
          ]),
          const SizedBox(height: 16),
          _sectionTitle('Fasilitas'),
          const SizedBox(height: 12),
          _card([
            _infoRow(Icons.woman_outlined, 'Area sholat wanita',
                _yesNo(mosque.womenPrayerArea)),
            _infoRow(Icons.water_drop_outlined, 'Tempat wudhu',
                _yesNo(mosque.ablutionFacility)),
            _infoRow(Icons.check_circle_outline, 'Status',
                mosque.isActive ? 'Aktif' : 'Nonaktif'),
          ]),
          if (mosque.descriptionId != null &&
              mosque.descriptionId!.isNotEmpty) ...[
            const SizedBox(height: 16),
            _sectionTitle('Deskripsi'),
            const SizedBox(height: 12),
            _card([
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  mosque.descriptionId!,
                  style: const TextStyle(fontSize: 14, color: Colors.black87),
                ),
              ),
            ]),
          ],
          const SizedBox(height: 80),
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
            mosque.displayName,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20,
              color: AppColors.darkOlive,
            ),
          ),
          if (mosque.nameAr.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              mosque.nameAr,
              textDirection: TextDirection.rtl,
              style: const TextStyle(fontSize: 16, color: AppColors.mediumBrown),
            ),
          ],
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.mediumBrown, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, color: Colors.black87),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.darkOlive,
              ),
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
