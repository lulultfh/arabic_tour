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

class MosqueActionSuccess extends MosqueState {
  final String message;
  MosqueActionSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class MosqueError extends MosqueState {
  final String message;
  MosqueError(this.message);

  @override
  List<Object?> get props => [message];
}