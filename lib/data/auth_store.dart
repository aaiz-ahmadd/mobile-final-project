// The one shared copy of the sign-in state of the Connect tab.
// There is no real account system in this build: any valid email and
// password are accepted, and the Connect page says so on screen. Real
// sign-in arrives with Firebase in a later version.

/// Keeps who is signed in while the app is open.
class AuthStore {
  // The one shared copy of the sign-in state for the whole app.
  static final AuthStore instance = AuthStore._internal();
  AuthStore._internal();

  /// True while somebody is signed in.
  bool isSignedIn = false;

  /// The email that was used to sign in, or '' when nobody is signed in.
  String email = '';

  /// The name the user gave when registering, or '' when they only
  /// signed in with an email.
  String name = '';

  /// Signs the user in with this email and name.
  void signIn(String email, String name) {
    this.email = email;
    this.name = name;
    isSignedIn = true;
  }

  /// Signs the user out and forgets the email and the name.
  void signOut() {
    isSignedIn = false;
    email = '';
    name = '';
  }

  /// The same as signing out. The tests call this in setUp so one test
  /// cannot leave the next one signed in.
  void clearAll() {
    signOut();
  }
}
