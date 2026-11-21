import 'package:arabic_tour/data/models/destination_model.dart';

class FavoriteState {
  final Set<String> favoriteIds;
  final List<DestinationModel> favoriteDestinations;
  final bool isLoading;
  final Object? error;

  const FavoriteState({
    this.favoriteIds = const {},
    this.favoriteDestinations = const [],
    this.isLoading = false,
    this.error,
  });

  bool isFavorite(String destinationId) => favoriteIds.contains(destinationId);

  FavoriteState copyWith({
    Set<String>? favoriteIds,
    List<DestinationModel>? favoriteDestinations,
    bool? isLoading,
    Object? error,
    bool clearError = false,
  }) {
    return FavoriteState(
      favoriteIds: favoriteIds ?? this.favoriteIds,
      favoriteDestinations: favoriteDestinations ?? this.favoriteDestinations,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}