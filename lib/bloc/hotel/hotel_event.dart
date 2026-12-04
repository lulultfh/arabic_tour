import 'package:equatable/equatable.dart';

enum HotelSortOption {
  newest,
  featuredFirst,
  highestRating,
}

abstract class HotelEvent extends Equatable {
  const HotelEvent();

  @override
  List<Object?> get props => const [];
}

class FetchHotels extends HotelEvent {
  final String? profileId;
  final HotelSortOption sortOption;
  final bool includeInactive;

  const FetchHotels({
    this.profileId,
    this.sortOption = HotelSortOption.featuredFirst,
    this.includeInactive = false,
  });

  @override
  List<Object?> get props => [profileId, sortOption, includeInactive];
}
/// Event untuk mencari dan memfilter daftar hotel.
class SearchAndFilterHotels extends HotelEvent {
  final String? profileId;
  final String? searchQuery;
  final String? city;
  final double? maxDistanceKm;
  final Set<String> priceRanges; // contoh: {'$', '$$', '$$$', '$$$$'}
  final String? category; // contoh: null (All), 'Syariah', '4-Star', 'Resort'
  final bool? halalBreakfastOnly;
  final bool? familyRoomOnly;
  final bool? prayerFacilitiesOnly;
  final HotelSortOption sortOption;

  const SearchAndFilterHotels({
    this.profileId,
    this.searchQuery,
    this.city,
    this.maxDistanceKm,
    this.priceRanges = const {},
    this.category,
    this.halalBreakfastOnly,
    this.familyRoomOnly,
    this.prayerFacilitiesOnly,
    this.sortOption = HotelSortOption.newest,
  });

  @override
  List<Object?> get props => [
        profileId,
        searchQuery,
        city,
        maxDistanceKm,
        priceRanges,
        category,
        halalBreakfastOnly,
        familyRoomOnly,
        prayerFacilitiesOnly,
        sortOption,
      ];
}
/// Event untuk mengambil detail hotel beserta menu makanan halalnya berdasarkan ID.
class FetchHotelDetail extends HotelEvent {
  final String hotelId;
  final String? profileId;

  const FetchHotelDetail(
    this.hotelId, {
    this.profileId,
  });

  @override
  List<Object?> get props => [hotelId, profileId];
}

/// Event untuk mengubah status favorit (tambah/hapus) hotel.
class ToggleHotelFavorite extends HotelEvent {
  final String hotelId;
  final bool currentlyFavorite;
  final String? profileId;

  const ToggleHotelFavorite({
    required this.hotelId,
    required this.currentlyFavorite,
    this.profileId,
  });

  @override
  List<Object?> get props => [hotelId, currentlyFavorite, profileId];
}

/// Event untuk mengambil daftar hotel favorit milik user.
class FetchFavoriteHotels extends HotelEvent {
  final String? profileId;

  const FetchFavoriteHotels({this.profileId});

  @override
  List<Object?> get props => [profileId];
}

/// [Admin] Menambahkan hotel baru.
class CreateHotelEvent extends HotelEvent {
  final Map<String, dynamic> hotelData;

  const CreateHotelEvent(this.hotelData);

  @override
  List<Object?> get props => [hotelData];
}

/// [Admin] Mengubah data hotel yang sudah ada.
class UpdateHotelEvent extends HotelEvent {
  final String hotelId;
  final Map<String, dynamic> hotelData;

  const UpdateHotelEvent({
    required this.hotelId,
    required this.hotelData,
  });

  @override
  List<Object?> get props => [hotelId, hotelData];
}

/// [Admin] Menghapus hotel berdasarkan ID.
class DeleteHotelEvent extends HotelEvent {
  final String hotelId;

  const DeleteHotelEvent(this.hotelId);

  @override
  List<Object?> get props => [hotelId];
}

/// [Admin] Menambahkan item menu makanan/restoran hotel.
class CreateHotelMenuItemEvent extends HotelEvent {
  final Map<String, dynamic> menuData;

  const CreateHotelMenuItemEvent(this.menuData);

  @override
  List<Object?> get props => [menuData];
}

/// [Admin] Mengubah item menu makanan/restoran hotel.
class UpdateHotelMenuItemEvent extends HotelEvent {
  final String menuItemId;
  final String hotelId;
  final Map<String, dynamic> menuData;

  const UpdateHotelMenuItemEvent({
    required this.menuItemId,
    required this.hotelId,
    required this.menuData,
  });

  @override
  List<Object?> get props => [menuItemId, hotelId, menuData];
}

/// [Admin] Menghapus item menu makanan/restoran hotel.
class DeleteHotelMenuItemEvent extends HotelEvent {
  final String menuItemId;
  final String hotelId;

  const DeleteHotelMenuItemEvent({
    required this.menuItemId,
    required this.hotelId,
  });

  @override
  List<Object?> get props => [menuItemId, hotelId];
}