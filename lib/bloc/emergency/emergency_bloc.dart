import 'package:arabic_tour/data/models/emergency.dart';
import 'package:arabic_tour/data/repositories/emergency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'emergency_event.dart';
part 'emergency_state.dart';

class EmergencyBloc extends Bloc<EmergencyEvent, EmergencyState> {
  final EmergencyRepository _repository;

  /// Kota hasil GPS untuk mode pengguna.
  String? _city;

  /// true = mode admin (semua kota + nonaktif). false = mode pengguna.
  bool _adminMode = false;

  EmergencyBloc({required EmergencyRepository repository})
      : _repository = repository,
        super(const EmergencyInitial()) {
    on<LoadEmergencyContacts>(_onLoad);
    on<LoadAdminEmergencyContacts>(_onLoadAdmin);
    on<RefreshEmergencyContacts>(_onRefresh);
    on<AddEmergencyContactRequested>(_onAdd);
    on<UpdateEmergencyContactRequested>(_onUpdate);
    on<DeleteEmergencyContactRequested>(_onDelete);
  }

  Future<void> _onLoad(
    LoadEmergencyContacts event,
    Emitter<EmergencyState> emit,
  ) async {
    _adminMode = false;
    _city = event.city;
    emit(const EmergencyLoading());
    await _fetch(emit);
  }

  Future<void> _onLoadAdmin(
    LoadAdminEmergencyContacts event,
    Emitter<EmergencyState> emit,
  ) async {
    _adminMode = true;
    emit(const EmergencyLoading());
    await _fetch(emit);
  }

  Future<void> _onRefresh(
    RefreshEmergencyContacts event,
    Emitter<EmergencyState> emit,
  ) {
    // Tanpa Loading supaya list tidak berkedip saat pull-to-refresh.
    return _fetch(emit);
  }

  Future<void> _onAdd(
    AddEmergencyContactRequested event,
    Emitter<EmergencyState> emit,
  ) {
    return _write(
      emit,
      message: 'Kontak darurat ditambahkan.',
      action: () => _repository.addContact(
        event.contact,
        latitude: event.latitude,
        longitude: event.longitude,
      ),
    );
  }

  Future<void> _onUpdate(
    UpdateEmergencyContactRequested event,
    Emitter<EmergencyState> emit,
  ) {
    return _write(
      emit,
      message: 'Kontak darurat diperbarui.',
      action: () => _repository.updateContact(
        event.id,
        event.contact,
        latitude: event.latitude,
        longitude: event.longitude,
      ),
    );
  }

  Future<void> _onDelete(
    DeleteEmergencyContactRequested event,
    Emitter<EmergencyState> emit,
  ) {
    return _write(
      emit,
      message: 'Kontak darurat dihapus.',
      action: () => _repository.deleteContact(event.id),
    );
  }

  /// Jalankan aksi tulis, lalu muat ulang daftar.
  Future<void> _write(
    Emitter<EmergencyState> emit, {
    required String message,
    required Future<void> Function() action,
  }) async {
    try {
      await action();
    } catch (e) {
      emit(EmergencyError(_clean(e)));
      return;
    }
    emit(EmergencyActionSuccess(message));
    await _fetch(emit);
  }

  Future<void> _fetch(Emitter<EmergencyState> emit) async {
    try {
      final contacts = _adminMode
          ? await _repository.getAllContacts()
          : await _repository.getContactsForCity(city: _city);
      emit(EmergencyLoaded(contacts: contacts));
    } catch (e) {
      emit(EmergencyError(_clean(e)));
    }
  }

  String _clean(Object e) => e.toString().replaceFirst('Exception: ', '');
}