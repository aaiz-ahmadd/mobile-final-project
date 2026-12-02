// The one shared list of favorite signs for the whole app.
// The detail page adds and removes ids here and the Dictionary page reads
// them for the Favorites chip. The list lives in memory only, so it starts
// empty again every time the app is restarted.

/// Keeps the ids of the signs the user marked as favorites.
class FavoritesStore {
  // The one shared copy of the favorites list for the whole app.
  static final FavoritesStore instance = FavoritesStore._internal();
  FavoritesStore._internal();

  /// The ids of the saved signs, for example 'a' or 'thank_you'.
  final List<String> favoriteSignIds = [];

  /// Tells whether this sign is already a favorite.
  bool isFavorite(String signId) {
    return favoriteSignIds.contains(signId);
  }

  /// Adds or removes a sign and returns true when it is now a favorite.
  bool toggleFavorite(String signId) {
    if (favoriteSignIds.contains(signId)) {
      favoriteSignIds.remove(signId);
      return false;
    }
    favoriteSignIds.add(signId);
    return true;
  }

  /// Empties the list. There is one shared copy of this store, so the tests
  /// call this in setUp to make sure one test cannot affect the next one.
  void clearAll() {
    favoriteSignIds.clear();
  }
}
