import 'package:arabic_tour/data/models/hotel_menu_item_models.dart';
import 'package:arabic_tour/data/models/hotel_model.dart';
import 'package:equatable/equatable.dart';

abstract class HotelState extends Equatable {
  const HotelState();

  @override
  List<Object?> get props => const [];
}

class HotelInitial extends HotelState {
  const HotelInitial();
}

class HotelLoading extends HotelState {
  const HotelLoading();
}

/// State ketika daftar hotel berhasil dimuat.
class HotelsLoaded extends HotelState {
  final List<HotelModel> hotels;

  const HotelsLoaded(this.hotels);

  @override
  List<Object?> get props => [hotels];
}

/// State ketika detail hotel dan menu halal berhasil dimuat sekaligus.
class HotelDetailLoaded extends HotelState {
  final HotelModel hotel;
  final List<HotelMenuItemModel> menuItems;

  const HotelDetailLoaded({
    required this.hotel,
    required this.menuItems,
  });

  @override
  List<Object?> get props => [hotel, menuItems];
}

/// State ketika daftar hotel favorit milik user berhasil dimuat.
class FavoriteHotelsLoaded extends HotelState {
  final List<HotelModel> hotels;

  const FavoriteHotelsLoaded(this.hotels);

  @override
  List<Object?> get props => [hotels];
}

/// State ketika aksi admin (tambah/edit/hapus hotel atau menu) berhasil.
class HotelActionSuccess extends HotelState {
  final String actionKey;

  const HotelActionSuccess(this.actionKey);

  @override
  List<Object?> get props => [actionKey];
}

/// State ketika terjadi error (menyimpan objek error asli untuk diterjemahkan lewat AppErrorMessage + l10n).
class HotelError extends HotelState {
  final Object error;

  const HotelError(this.error);

  @override
  List<Object?> get props => [error];
}