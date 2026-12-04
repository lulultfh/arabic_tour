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
        emit(MosqueError(MosqueMessage.fetchFailed));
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
        emit(MosqueError(MosqueMessage.loadMoreFailed));
      }
    });

    on<SearchMosquesEvent>((event, emit) async {
      emit(MosqueLoading());
      try {
        final mosques = await repository.searchMosques(event.query);
        emit(MosqueLoaded(mosques: mosques, hasMore: false));
      } catch (e) {
        emit(MosqueError(MosqueMessage.searchFailed));
      }
    });

    on<AddMosqueEvent>((event, emit) async {
      emit(MosqueLoading());
      try {
        await repository.addMosque(event.mosque);
        emit(MosqueActionSuccess(MosqueMessage.addSuccess));
        add(FetchAllMosques(onlyActive: _onlyActive));
      } catch (e) {
        emit(MosqueError(MosqueMessage.addFailed));
      }
    });

    on<UpdateMosqueEvent>((event, emit) async {
      emit(MosqueLoading());
      try {
        await repository.updateMosque(event.id, event.mosque);
        emit(MosqueActionSuccess(MosqueMessage.updateSuccess));
        add(FetchAllMosques(onlyActive: _onlyActive));
      } catch (e) {
        emit(MosqueError(MosqueMessage.updateFailed));
      }
    });

    on<DeleteMosqueEvent>((event, emit) async {
      emit(MosqueLoading());
      try {
        await repository.deleteMosque(event.id);
        emit(MosqueActionSuccess(MosqueMessage.deleteSuccess));
        add(FetchAllMosques(onlyActive: _onlyActive));
      } catch (e) {
        emit(MosqueError(MosqueMessage.deleteFailed));
      }
    });

    on<DeleteMultipleMosquesEvent>((event, emit) async {
      emit(MosqueLoading());
      try {
        await repository.deleteMultipleMosques(event.ids);
        emit(MosqueActionSuccess(
          MosqueMessage.deleteMultipleSuccess,
          count: event.ids.length,
        ));
        add(FetchAllMosques(onlyActive: _onlyActive));
      } catch (e) {
        emit(MosqueError(MosqueMessage.deleteFailed));
      }
    });
  }
}
