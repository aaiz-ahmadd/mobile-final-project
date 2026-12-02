// Small helpers shared by our widget tests.
// They give every test a tall phone sized window, wrap a page in the real
// app theme, and empty the shared stores, so no test depends on another.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:final_project/data/alert_store.dart';
import 'package:final_project/data/auth_store.dart';
import 'package:final_project/data/chat_store.dart';
import 'package:final_project/data/favorites_store.dart';
import 'package:final_project/data/phrase_store.dart';
import 'package:final_project/data/profile_store.dart';
import 'package:final_project/data/progress_store.dart';
import 'package:final_project/theme/app_theme.dart';

/// Gives the test a tall window, so a long page is not cut off and taps
/// land on the button the test is aiming at. The size is put back after
/// the test by addTearDown.
void useTallTestScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(440, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

/// Wraps one page in a MaterialApp with our theme, the way the real app
/// does, so pushed screens and SnackBars work inside a test.
Widget wrapPage(Widget page) {
  return MaterialApp(
    theme: AppTheme.buildLightTheme(),
    home: Scaffold(body: page),
  );
}

/// Removes any SnackBar that is still on screen. Flutter keeps the next
/// SnackBar in a queue behind the one before it, so a test that checks
/// several messages in a row has to clear each one first.
Future<void> clearSnackBars(WidgetTester tester) async {
  ScaffoldMessengerState messenger = tester.state<ScaffoldMessengerState>(
    find.byType(ScaffoldMessenger).first,
  );
  messenger.clearSnackBars();
  await tester.pumpAndSettle();
}

/// Empties every shared store. Tests call this in setUp, because a
/// singleton keeps its values for the whole test run otherwise.
void clearAllStores() {
  AlertStore.instance.clearAll();
  AuthStore.instance.clearAll();
  ChatStore.instance.clearAll();
  FavoritesStore.instance.clearAll();
  PhraseStore.instance.clearAll();
  ProfileStore.instance.clearAll();
  ProgressStore.instance.clearAll();
}
