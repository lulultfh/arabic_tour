import 'package:arabic_tour/data/models/destination_model.dart';

class FavoriteState {
  final Set<String> favoriteIds;
  final List<DestinationModel> favoriteDestinations;
  final bool isLoading;
  final String? errorMessage;

  const FavoriteState({
    this.favoriteIds = const {},
    this.favoriteDestinations = const [],
    this.isLoading = false,
    this.errorMessage,
  });
  
  bool isFavorite(String destinationId) => favoriteIds.contains(destinationId);

  FavoriteState copyWith({
    Set<String>? favoriteIds,
    List<DestinationModel>? favoriteDestinations,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return FavoriteState(
      favoriteIds: favoriteIds ?? this.favoriteIds,
      favoriteDestinations: favoriteDestinations ?? this.favoriteDestinations,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}