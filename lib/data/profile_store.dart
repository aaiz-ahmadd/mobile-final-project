// The one shared copy of the user's profile for the whole app.
// The Profile page reads it when it opens and writes to it when the user
// taps Save. It lives in memory only, so the values stay while the app is
// open and go back to the defaults after a restart.

import 'package:final_project/models/user_profile.dart';

/// Keeps the profile the user saved.
class ProfileStore {
  // The one shared copy of the profile for the whole app.
  static final ProfileStore instance = ProfileStore._internal();
  ProfileStore._internal();

  /// The profile shown everywhere in the app.
  UserProfile currentProfile = buildDefaultProfile();

  /// Replaces the saved profile with the one from the form.
  void saveProfile(UserProfile profile) {
    currentProfile = profile;
  }

  /// Puts every value back to what a new user starts with.
  void resetToDefaults() {
    currentProfile = buildDefaultProfile();
  }

  /// The same reset under the name every store uses. There is one shared
  /// copy of this store, so the tests call this in setUp to make sure one
  /// test cannot affect the next one.
  void clearAll() {
    resetToDefaults();
  }
}
