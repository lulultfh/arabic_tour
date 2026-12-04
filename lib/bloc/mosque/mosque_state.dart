import 'package:arabic_tour/data/models/mosque.dart';
import 'package:equatable/equatable.dart';

abstract class MosqueState extends Equatable {
  @override
  List<Object?> get props => [];
}

class MosqueInitial extends MosqueState {}

class MosqueLoading extends MosqueState {}

class MosqueLoaded extends MosqueState {
  final List<MosqueModel> mosques;
  final bool hasMore;
  final int currentPage;

  MosqueLoaded({
    required this.mosques,
    this.hasMore = true,
    this.currentPage = 0,
  });

  @override
  List<Object?> get props => [mosques, hasMore, currentPage];
}

/// Jenis pesan untuk aksi masjid. Teksnya diterjemahkan di UI
/// (lihat core/helper/mosque_message_helper.dart), bukan di bloc.
enum MosqueMessage {
  addSuccess,
  addFailed,
  updateSuccess,
  updateFailed,
  deleteSuccess,
  deleteFailed,
  deleteMultipleSuccess,
  fetchFailed,
  loadMoreFailed,
  searchFailed,
}

class MosqueActionSuccess extends MosqueState {
  final MosqueMessage kind;
  /// Jumlah item, dipakai untuk pesan hapus banyak.
  final int count;
  MosqueActionSuccess(this.kind, {this.count = 0});

  @override
  List<Object?> get props => [kind, count];
}

class MosqueError extends MosqueState {
  final MosqueMessage kind;
  MosqueError(this.kind);

  @override
  List<Object?> get props => [kind];
}