import 'package:arabic_tour/ui/prayer/prayer_detail_page.dart';
import 'package:arabic_tour/ui/prayer/prayer_search_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/widget/prayer_schedule_card.dart';
import 'package:arabic_tour/data/models/prayer_schedule.dart';
import 'package:arabic_tour/data/repositories/prayer_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ManagePrayerPage extends StatefulWidget {
  const ManagePrayerPage({super.key});

  @override
  State<ManagePrayerPage> createState() => _ManagePrayerPageState();
}

class _ManagePrayerPageState extends State<ManagePrayerPage> {
  final _repo = PrayerRepository();
  final _searchController = TextEditingController();
  List<PrayerScheduleModel> _schedules = [];
  List<PrayerScheduleModel> _filtered = [];
  final Set<String> _selectedIds = {};
  bool _isLoading = true;
  bool _isSelectionMode = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    try {
      final data = await _repo.getMyPrayerSchedules(user.id);
      setState(() {
        _schedules = data;
        _filtered = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal memuat: $e')));
    }
  }

  void _filter(String query) {
    setState(() {
      _filtered = _schedules.where((s) => 
        s.city.toLowerCase().contains(query.toLowerCase()) || 
        s.country.toLowerCase().contains(query.toLowerCase())
      ).toList();
    });
  }

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
        if (_selectedIds.isEmpty) _isSelectionMode = false;
      } else {
        _selectedIds.add(id);
        _isSelectionMode = true;
      }
    });
  }

  Future<void> _deleteSelected() async {
    if (_selectedIds.isEmpty) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Jadwal?'),
        content: Text('${_selectedIds.length} jadwal akan dihapus permanen.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      await _repo.deleteMultiplePrayerSchedules(_selectedIds.toList());
      _selectedIds.clear();
      _isSelectionMode = false;
      _loadData();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menghapus: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColors.darkOlive,
        foregroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: _isSelectionMode 
            ? Text('${_selectedIds.length} dipilih')
            : const Text('Kelola Jadwal Sholat'),
        leading: _isSelectionMode 
            ? IconButton(icon: const Icon(Icons.close), onPressed: () {
                setState(() { _isSelectionMode = false; _selectedIds.clear(); });
              })
            : null,
        actions: [
          if (!_isSelectionMode)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PrayerSearchPage()),
                );
                if (result == true) _loadData();
              },
            ),
          if (_isSelectionMode)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.white),
              onPressed: _deleteSelected,
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: _filter,
              decoration: InputDecoration(
                hintText: 'Cari kota...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filtered.isEmpty
                    ? const Center(child: Text('Belum ada jadwal tersimpan.'))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _filtered.length,
                        itemBuilder: (context, index) {
                          final item = _filtered[index];
                          final isSelected = _selectedIds.contains(item.id);
                          return PrayerScheduleCard(
                            schedule: item,
                            isSelected: isSelected,
                            onLongPress: () => _toggleSelection(item.id!),
                            onTap: () {
                              if (_isSelectionMode) {
                                _toggleSelection(item.id!);
                              } else {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => PrayerDetailPage(schedule: item),
                                  ),
                                );
                              }
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}