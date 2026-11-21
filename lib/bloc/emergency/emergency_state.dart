part of 'emergency_bloc.dart';

abstract class EmergencyState extends Equatable {
  const EmergencyState();

  @override
  List<Object?> get props => [];
}

class EmergencyInitial extends EmergencyState {
  const EmergencyInitial();
}

class EmergencyLoading extends EmergencyState {
  const EmergencyLoading();
}

class EmergencyLoaded extends EmergencyState {
  final List<EmergencyContactModel> contacts;

  const EmergencyLoaded({required this.contacts});

  bool get isEmpty => contacts.isEmpty;

  @override
  List<Object?> get props => [contacts];
}

/// Aksi tulis (tambah/ubah/hapus) berhasil. Daftar di-refresh setelahnya.
class EmergencyActionSuccess extends EmergencyState {
  final String message;

  const EmergencyActionSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class EmergencyError extends EmergencyState {
  final String message;

  const EmergencyError(this.message);

  @override
  List<Object?> get props => [message];
}