import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arabic_tour/data/repositories/mosque_repository.dart';
import 'mosque_event.dart';
import 'mosque_state.dart';

class MosqueBloc extends Bloc<MosqueEvent, MosqueState> {
  final MosqueRepository repository;
  final int _pageSize = 10;

  // Dipakai ulang saat refresh & paginasi agar filter aktif/nonaktif tidak berubah
  bool _onlyActive = true;

  MosqueBloc({required this.repository}) : super(MosqueInitial()) {
    on<FetchAllMosques>((event, emit) async {
      _onlyActive = event.onlyActive;
      emit(MosqueLoading());
      try {
        final mosques = await repository.getAllMosques(
          onlyActive: _onlyActive,
          page: 0,
          pageSize: _pageSize,
        );
        emit(MosqueLoaded(
          mosques: mosques,
          hasMore: mosques.length == _pageSize,
          currentPage: 0,
        ));
      } catch (e) {
        emit(MosqueError('Gagal mengambil data masjid: $e'));
      }
    });

    on<LoadMoreMosques>((event, emit) async {
      final current = state;
      if (current is! MosqueLoaded || !current.hasMore) return;

      try {
        final nextPage = current.currentPage + 1;
        final more = await repository.getAllMosques(
          onlyActive: _onlyActive,
          page: nextPage,
          pageSize: _pageSize,
        );
        emit(MosqueLoaded(
          mosques: [...current.mosques, ...more],
          currentPage: nextPage,
          hasMore: more.length == _pageSize,
        ));
      } catch (e) {
        emit(MosqueError('Gagal memuat lebih banyak masjid: $e'));
      }
    });

    on<SearchMosquesEvent>((event, emit) async {
      emit(MosqueLoading());
      try {
        final mosques = await repository.searchMosques(event.query);
        emit(MosqueLoaded(mosques: mosques, hasMore: false));
      } catch (e) {
        emit(MosqueError('Pencarian masjid gagal: $e'));
      }
    });

    on<AddMosqueEvent>((event, emit) async {
      emit(MosqueLoading());
      try {
        await repository.addMosque(event.mosque);
        emit(MosqueActionSuccess('Masjid berhasil ditambahkan'));
        add(FetchAllMosques(onlyActive: _onlyActive));
      } catch (e) {
        emit(MosqueError('Gagal menambah masjid: $e'));
      }
    });

    on<UpdateMosqueEvent>((event, emit) async {
      emit(MosqueLoading());
      try {
        await repository.updateMosque(event.id, event.mosque);
        emit(MosqueActionSuccess('Masjid berhasil diperbarui'));
        add(FetchAllMosques(onlyActive: _onlyActive));
      } catch (e) {
        emit(MosqueError('Gagal memperbarui masjid: $e'));
      }
    });

    on<DeleteMosqueEvent>((event, emit) async {
      emit(MosqueLoading());
      try {
        await repository.deleteMosque(event.id);
        emit(MosqueActionSuccess('Masjid berhasil dihapus'));
        add(FetchAllMosques(onlyActive: _onlyActive));
      } catch (e) {
        emit(MosqueError('Gagal menghapus masjid: $e'));
      }
    });

    on<DeleteMultipleMosquesEvent>((event, emit) async {
      emit(MosqueLoading());
      try {
        await repository.deleteMultipleMosques(event.ids);
        emit(MosqueActionSuccess('${event.ids.length} masjid berhasil dihapus'));
        add(FetchAllMosques(onlyActive: _onlyActive));
      } catch (e) {
        emit(MosqueError('Gagal menghapus masjid: $e'));
      }
    });
  }
}
