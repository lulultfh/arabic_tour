import 'package:arabic_tour/data/models/qibla.dart';

abstract class QiblaState {}

class QiblaInitial extends QiblaState {}

class QiblaLoading extends QiblaState {}

class QiblaLoaded extends QiblaState {
  final QiblaModel qibla;
  QiblaLoaded(this.qibla);
}

class QiblaError extends QiblaState {
  final String message;
  QiblaError(this.message);
}
