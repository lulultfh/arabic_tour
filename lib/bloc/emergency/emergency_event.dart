part of 'emergency_bloc.dart';

abstract class EmergencyEvent extends Equatable {
  const EmergencyEvent();

  @override
  List<Object?> get props => [];
}

/// Muat kontak aktif untuk pengguna berdasarkan kota GPS.
/// city null/kosong = hanya kontak nasional (city IS NULL).
class LoadEmergencyContacts extends EmergencyEvent {
  final String? city;

  const LoadEmergencyContacts({this.city});

  @override
  List<Object?> get props => [city];
}

/// Muat semua kontak (semua kota, termasuk nonaktif) untuk halaman admin.
class LoadAdminEmergencyContacts extends EmergencyEvent {
  const LoadAdminEmergencyContacts();
}

/// Muat ulang dengan mode dan kota terakhir (pull-to-refresh).
class RefreshEmergencyContacts extends EmergencyEvent {
  const RefreshEmergencyContacts();
}

/// Tambah kontak (admin). Lat/long opsional, dikirim sebagai kolom `location`.
class AddEmergencyContactRequested extends EmergencyEvent {
  final EmergencyContactModel contact;
  final double? latitude;
  final double? longitude;

  const AddEmergencyContactRequested(
    this.contact, {
    this.latitude,
    this.longitude,
  });

  @override
  List<Object?> get props => [contact, latitude, longitude];
}

/// Ubah kontak (admin).
class UpdateEmergencyContactRequested extends EmergencyEvent {
  final String id;
  final EmergencyContactModel contact;
  final double? latitude;
  final double? longitude;

  const UpdateEmergencyContactRequested(
    this.id,
    this.contact, {
    this.latitude,
    this.longitude,
  });

  @override
  List<Object?> get props => [id, contact, latitude, longitude];
}

/// Hapus kontak (admin).
class DeleteEmergencyContactRequested extends EmergencyEvent {
  final String id;

  const DeleteEmergencyContactRequested(this.id);

  @override
  List<Object?> get props => [id];
}