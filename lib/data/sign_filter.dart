// The search and filter logic of the Dictionary page.
// It is a plain function with no widgets in it, so it can be tested on its
// own in test/sign_filter_test.dart and explained line by line.

import 'package:final_project/models/sign.dart';

/// Returns the signs that match the search text, the category chip,
/// the hands dropdown and, for the Favorites chip, the saved ids.
List<Sign> filterSigns(
  List<Sign> signs,
  String searchText,
  String category,
  String hands,
  List<String> favoriteIds,
) {
  List<Sign> results = [];
  String query = searchText.trim().toLowerCase();
  for (Sign sign in signs) {
    bool matchesSearch = sign.label.toLowerCase().contains(query);
    bool matchesCategory = _matchesCategory(sign, category, favoriteIds);
    bool matchesHands = (hands == 'any') || (sign.hands == hands);
    if (matchesSearch && matchesCategory && matchesHands) {
      results.add(sign);
    }
  }
  return results;
}

/// Checks one sign against the All, Alphabet, Words or Favorites chip.
bool _matchesCategory(Sign sign, String category, List<String> favoriteIds) {
  if (category == 'alphabet') {
    return sign.category == 'alphabet';
  }
  if (category == 'words') {
    // "Words" means everything that is not a single letter.
    return sign.category == 'greetings' || sign.category == 'everyday';
  }
  if (category == 'favorites') {
    return favoriteIds.contains(sign.id);
  }
  return true;
}
