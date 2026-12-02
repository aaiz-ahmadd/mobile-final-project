// Checks that every screen with a running Timer cleans it up. Each test
// starts the screen, lets the timer tick, then throws the whole widget
// tree away and lets a lot of time pass. A timer that was not cancelled
// would either stay pending, which fails the test, or call setState on a
// dead screen, which throws.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:final_project/data/chat_store.dart';
import 'package:final_project/data/sign_data.dart';
import 'package:final_project/models/contact.dart';
import 'package:final_project/models/sign.dart';
import 'package:final_project/screens/alerts/alert_overlay_screen.dart';
import 'package:final_project/screens/connect/call_screen.dart';
import 'package:final_project/screens/dictionary/sign_detail_screen.dart';
import 'package:final_project/screens/shared/fingerspell_screen.dart';
import 'package:final_project/data/sound_categories.dart';

import 'test_helpers.dart';

void main() {
  setUp(clearAllStores);

  /// Throws the widget tree away and lets ten seconds pass, which is long
  /// enough for every timer in the app to fire several times.
  Future<void> disposeAndWait(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  }

  testWidgets('the fingerspell slideshow cancels its timer', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(
      wrapPage(const FingerspellScreen(text: 'ABCDEF', pageKey: 'sos')),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('2 of 6'), findsOneWidget);

    await disposeAndWait(tester);
  });

  testWidgets('the sign detail replay cancels its timer', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    Sign? wordSign = findSignById('thank_you');
    // The sign is one of our twenty words, so it is always there.
    await tester.pumpWidget(wrapPage(SignDetailScreen(sign: wordSign!)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Replay'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Frame 2 of 3'), findsOneWidget);

    await disposeAndWait(tester);
  });

  testWidgets('the flashing alert cancels its timer', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(
      wrapPage(AlertOverlayScreen(category: soundCategories[1])),
    );
    await tester.pump(const Duration(milliseconds: 500));

    await disposeAndWait(tester);
  });

  testWidgets('the call screen cancels its timer', (WidgetTester tester) async {
    useTallTestScreen(tester);
    Contact? sara = ChatStore.instance.findContact('sara');
    // Sara is one of the four sample contacts, so she is always there.
    await tester.pumpWidget(
      wrapPage(CallScreen(contact: sara!, isVideo: true)),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Sara · Simulated connection · 00:01'), findsOneWidget);

    await disposeAndWait(tester);
    // Leaving the screen still counts as the end of the call.
    expect(ChatStore.instance.callRecords.length, 1);
  });

  testWidgets('a replay that reached its last frame leaves no timer', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    Sign? wordSign = findSignById('hello');
    // The sign is one of our twenty words, so it is always there.
    await tester.pumpWidget(wrapPage(SignDetailScreen(sign: wordSign!)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Replay'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Frame 3 of 3'), findsOneWidget);

    await disposeAndWait(tester);
  });

  testWidgets('a finished fingerspell slideshow leaves no timer', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(
      wrapPage(const FingerspellScreen(text: 'AB', pageKey: 'translate')),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('2 of 2'), findsOneWidget);

    await disposeAndWait(tester);
  });
}
