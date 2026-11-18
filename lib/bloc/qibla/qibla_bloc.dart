import 'package:arabic_tour/data/repositories/qibla_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'qibla_event.dart';
import 'qibla_state.dart';

class QiblaBloc extends Bloc<QiblaEvent, QiblaState> {
  final QiblaRepository repository;

  QiblaBloc({required this.repository}) : super(QiblaInitial()) {
    on<FetchQibla>((event, emit) async {
      emit(QiblaLoading());
      try {
        final qibla = await repository.fetchQibla(
          latitude: event.latitude,
          longitude: event.longitude,
          city: event.city,
          country: event.country,
        );
        emit(QiblaLoaded(qibla));
      } catch (_) {
        emit(QiblaError('Gagal memuat arah kiblat. Periksa koneksi internet.'));
      }
    });
  }
}
