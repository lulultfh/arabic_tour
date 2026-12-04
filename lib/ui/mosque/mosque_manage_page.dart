import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arabic_tour/bloc/language/language_bloc.dart';
import 'package:arabic_tour/bloc/mosque/mosque_bloc.dart';
import 'package:arabic_tour/bloc/mosque/mosque_event.dart';
import 'package:arabic_tour/bloc/mosque/mosque_state.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/widget/mosque_card.dart';
import 'package:arabic_tour/data/models/mosque.dart';
import 'package:arabic_tour/data/repositories/mosque_repository.dart';
import 'package:arabic_tour/ui/mosque/mosque_detail_page.dart';
import 'package:arabic_tour/ui/mosque/mosque_search_page.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';

/// Menerjemahkan jenis pesan masjid dari bloc ke teks sesuai bahasa aktif.
String mosqueMessageText(
  AppLocalizations l10n,
  MosqueMessage kind, {
  int count = 0,
}) {
  return switch (kind) {
    MosqueMessage.addSuccess => l10n.mosqueAddSuccess,
    MosqueMessage.addFailed => l10n.mosqueAddFailed,
    MosqueMessage.updateSuccess => l10n.mosqueUpdateSuccess,
    MosqueMessage.updateFailed => l10n.mosqueUpdateFailed,
    MosqueMessage.deleteSuccess => l10n.mosqueDeleteSuccess,
    MosqueMessage.deleteFailed => l10n.mosqueDeleteFailed,
    MosqueMessage.deleteMultipleSuccess => l10n.mosquesDeleteSuccess(count),
    MosqueMessage.fetchFailed => l10n.mosqueFetchFailed,
    MosqueMessage.loadMoreFailed => l10n.mosqueLoadMoreFailed,
    MosqueMessage.searchFailed => l10n.mosqueSearchFailed,
  };
}

/// Halaman masjid untuk admin ("Kelola Masjid": tambah, pilih, hapus) dan
/// user ("Cari Masjid": hanya melihat masjid aktif).
class MosqueManagePage extends StatelessWidget {
  final bool isAdmin;

  const MosqueManagePage({super.key, required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MosqueBloc(repository: MosqueRepository())
        ..add(FetchAllMosques(onlyActive: !isAdmin)),
      child: _MosqueManageView(isAdmin: isAdmin),
    );
  }
}

class _MosqueManageView extends StatefulWidget {
  final bool isAdmin;

  const _MosqueManageView({required this.isAdmin});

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

  List<MosqueModel> _visible(String langCode) {
    if (_query.isEmpty) return _all;
    final q = _query.toLowerCase();
    return _all
        .where((m) =>
            m.localizedName(langCode).toLowerCase().contains(q) ||
            m.nameAr.toLowerCase().contains(q) ||
            (m.nameEn ?? '').toLowerCase().contains(q) ||
            (m.nameId ?? '').toLowerCase().contains(q) ||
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
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(mosqueMessageText(l10n, state.kind, count: state.count)),
      ));
    } else if (state is MosqueError) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(mosqueMessageText(l10n, state.kind)),
      ));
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
    final l10n = AppLocalizations.of(context)!;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteMosquesTitle),
        content: Text(l10n.deleteMosquesConfirmation(_selectedIds.length)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancelAction),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              l10n.deleteAction,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    context
        .read<MosqueBloc>()
        .add(DeleteMultipleMosquesEvent(_selectedIds.toList()));
  }

  Widget _buildCard(MosqueModel item, MosqueBloc bloc) {
    final id = item.id;
    return MosqueCard(
      mosque: item,
      isSelected: id != null && _selectedIds.contains(id),
      onLongPress:
          id == null || !widget.isAdmin ? null : () => _toggleSelection(id),
      onTap: () {
        if (_isSelectionMode) {
          if (id != null) _toggleSelection(id);
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MosqueDetailPage(mosque: item, mosqueBloc: bloc),
            ),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bloc = context.read<MosqueBloc>();
    final langCode =
        context.watch<LanguageBloc>().state.locale.languageCode.toLowerCase();
    final visible = _visible(langCode);
    final showLoadMore = _query.isEmpty && _hasMore;
    // Dua card per baris
    final rowCount = (visible.length + 1) ~/ 2;

    return BlocConsumer<MosqueBloc, MosqueState>(
      listener: _onBlocState,
      builder: (context, state) {
        final isLoading = state is MosqueLoading && _all.isEmpty;

        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: AppBar(
            backgroundColor: AppColors.darkOlive,
            foregroundColor: AppColors.white,
            elevation: 0,
            scrolledUnderElevation: 0,
            title: _isSelectionMode
                ? Text(l10n.selectedItemsCount(_selectedIds.length))
                : Text(
                    widget.isAdmin ? l10n.manageMosques : l10n.searchMosques,
                  ),
            leading: _isSelectionMode
                ? IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(_selectedIds.clear),
                  )
                : null,
            actions: [
              if (widget.isAdmin && !_isSelectionMode)
                IconButton(
                  tooltip: l10n.addMosque,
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
                  tooltip: l10n.deleteAction,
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
                    hintText: l10n.mosqueSearchHint,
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
                                  ? mosqueMessageText(l10n, state.kind)
                                  : l10n.noMosquesSaved,
                              textAlign: TextAlign.center,
                            ),
                          )
                        : ListView.builder(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: rowCount + (showLoadMore ? 1 : 0),
                            itemBuilder: (context, index) {
                              if (index == rowCount) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: TextButton(
                                    onPressed: () => bloc.add(LoadMoreMosques()),
                                    child: Text(l10n.loadMore),
                                  ),
                                );
                              }

                              final left = visible[index * 2];
                              final rightIndex = index * 2 + 1;
                              final right =
                                  rightIndex < visible.length ? visible[rightIndex] : null;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(child: _buildCard(left, bloc)),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: right == null
                                          ? const SizedBox()
                                          : _buildCard(right, bloc),
                                    ),
                                  ],
                                ),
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
