import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arabic_tour/bloc/mosque/mosque_bloc.dart';
import 'package:arabic_tour/bloc/mosque/mosque_event.dart';
import 'package:arabic_tour/bloc/mosque/mosque_state.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/widget/mosque_card.dart';
import 'package:arabic_tour/data/models/mosque.dart';
import 'package:arabic_tour/data/repositories/mosque_repository.dart';
import 'package:arabic_tour/ui/mosque/mosque_detail_page.dart';
import 'package:arabic_tour/ui/mosque/mosque_search_page.dart';

class MosqueManagePage extends StatelessWidget {
  const MosqueManagePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MosqueBloc(repository: MosqueRepository())
        ..add(FetchAllMosques(onlyActive: false)),
      child: const _MosqueManageView(),
    );
  }
}

class _MosqueManageView extends StatefulWidget {
  const _MosqueManageView();

  @override
  State<_MosqueManageView> createState() => _MosqueManageViewState();
}

class _MosqueManageViewState extends State<_MosqueManageView> {
  final _searchController = TextEditingController();
  // Daftar terakhir yang berhasil dimuat, supaya list tidak kosong saat loading
  List<MosqueModel> _all = [];
  bool _hasMore = false;
  String _query = '';
  final Set<String> _selectedIds = {};

  bool get _isSelectionMode => _selectedIds.isNotEmpty;

  List<MosqueModel> get _visible {
    if (_query.isEmpty) return _all;
    final q = _query.toLowerCase();
    return _all
        .where((m) =>
            m.displayName.toLowerCase().contains(q) ||
            m.city.toLowerCase().contains(q) ||
            m.country.toLowerCase().contains(q))
        .toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onBlocState(BuildContext context, MosqueState state) {
    if (state is MosqueLoaded) {
      setState(() {
        _all = state.mosques;
        _hasMore = state.hasMore;
      });
    } else if (state is MosqueActionSuccess) {
      setState(() => _selectedIds.clear());
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(state.message)));
    } else if (state is MosqueError) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(state.message)));
    }
  }

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  Future<void> _deleteSelected() async {
    if (_selectedIds.isEmpty) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Masjid?'),
        content: Text('${_selectedIds.length} masjid akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    context
        .read<MosqueBloc>()
        .add(DeleteMultipleMosquesEvent(_selectedIds.toList()));
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<MosqueBloc>();
    final visible = _visible;
    final showLoadMore = _query.isEmpty && _hasMore;

    return BlocConsumer<MosqueBloc, MosqueState>(
      listener: _onBlocState,
      builder: (context, state) {
        final isLoading = state is MosqueLoading && _all.isEmpty;

        return Scaffold(
          backgroundColor: AppColors.lightSage,
          appBar: AppBar(
            backgroundColor: AppColors.darkRed,
            foregroundColor: AppColors.white,
            title: _isSelectionMode
                ? Text('${_selectedIds.length} dipilih')
                : const Text('Kelola Masjid'),
            leading: _isSelectionMode
                ? IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(_selectedIds.clear),
                  )
                : null,
            actions: [
              if (!_isSelectionMode)
                IconButton(
                  tooltip: 'Tambah masjid',
                  icon: const Icon(Icons.add),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MosqueSearchPage(mosqueBloc: bloc),
                    ),
                  ),
                ),
              if (_isSelectionMode)
                IconButton(
                  tooltip: 'Hapus',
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
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'Cari nama atau kota...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : visible.isEmpty
                        ? Center(
                            child: Text(
                              state is MosqueError
                                  ? state.message
                                  : 'Belum ada masjid tersimpan.',
                              textAlign: TextAlign.center,
                            ),
                          )
                        : ListView.builder(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: visible.length + (showLoadMore ? 1 : 0),
                            itemBuilder: (context, index) {
                              if (index == visible.length) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: TextButton(
                                    onPressed: () => bloc.add(LoadMoreMosques()),
                                    child: const Text('Muat lebih banyak'),
                                  ),
                                );
                              }

                              final item = visible[index];
                              final id = item.id;
                              return MosqueCard(
                                mosque: item,
                                isSelected:
                                    id != null && _selectedIds.contains(id),
                                onLongPress: id == null
                                    ? null
                                    : () => _toggleSelection(id),
                                onTap: () {
                                  if (_isSelectionMode) {
                                    if (id != null) _toggleSelection(id);
                                  } else {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => MosqueDetailPage(
                                          mosque: item,
                                          mosqueBloc: bloc,
                                        ),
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
      },
    );
  }
}
