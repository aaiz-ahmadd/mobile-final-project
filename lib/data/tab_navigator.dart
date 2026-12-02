// The one place that knows how to switch the bottom navigation bar tabs.
// HomeShell puts its own tab switching method in here when it starts, so a
// pushed screen can send the user to another tab without HomeShell having
// to pass a callback down through every widget in between.

/// Lets any screen ask the app shell to open another tab.
class TabNavigator {
  // The one shared copy. HomeShell gives it the function that switches tabs.
  static final TabNavigator instance = TabNavigator._internal();
  TabNavigator._internal();

  /// The function HomeShell stores here. It is null before the app shell
  /// has been built, so every caller checks it first.
  void Function(int index)? goToTab;
}
