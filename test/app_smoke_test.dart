// The smoke test of the whole app. It starts ASL Coms, walks through all
// six tabs and opens and closes every screen that can be pushed on top of
// them. It fails if any of that throws an exception or leaves a timer
// running, which makes it the quickest check that the app still works.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:final_project/app.dart';
import 'package:final_project/data/auth_store.dart';
import 'package:final_project/screens/alerts/alert_overlay_screen.dart';
import 'package:final_project/screens/connect/call_screen.dart';
import 'package:final_project/screens/connect/chat_screen.dart';
import 'package:final_project/screens/connect/register_screen.dart';
import 'package:final_project/screens/dictionary/compare_screen.dart';
import 'package:final_project/screens/dictionary/find_by_camera_screen.dart';
import 'package:final_project/screens/dictionary/sign_detail_screen.dart';
import 'package:final_project/screens/learn/camera_practice_screen.dart';
import 'package:final_project/screens/learn/lesson_screen.dart';
import 'package:final_project/screens/learn/quiz_result_screen.dart';
import 'package:final_project/screens/profile/profile_screen.dart';
import 'package:final_project/screens/shared/fingerspell_screen.dart';
import 'package:final_project/screens/shared/large_text_screen.dart';

import 'test_helpers.dart';

void main() {
  setUp(clearAllStores);

  testWidgets('the app opens on the Dictionary tab and all six tabs work', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(const AslComsApp());
    await tester.pumpAndSettle();

    expect(find.text('ASL Dictionary'), findsOneWidget);

    await openTab(tester, 'Connect');
    expect(find.text('Communication Hub'), findsOneWidget);

    await openTab(tester, 'Translate');
    expect(find.text('Live Translator'), findsOneWidget);

    await openTab(tester, 'Learn');
    expect(find.text('Learn & Practice'), findsOneWidget);

    await openTab(tester, 'SOS');
    expect(find.text('Emergency Communicator'), findsOneWidget);

    await openTab(tester, 'Alerts');
    expect(find.text('Sound Alerts'), findsOneWidget);

    await openTab(tester, 'Dictionary');
    expect(find.text('ASL Dictionary'), findsOneWidget);
  });

  testWidgets('Quick help and Profile open and close on every tab', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(const AslComsApp());
    await tester.pumpAndSettle();

    List<String> tabs = [
      'Connect',
      'Translate',
      'Learn',
      'Dictionary',
      'SOS',
      'Alerts',
    ];
    for (String tab in tabs) {
      await openTab(tester, tab);

      await tester.tap(find.text('Quick help'));
      await tester.pumpAndSettle();
      expect(find.text('Quick help'), findsNWidgets(2));
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.byType(ProfileScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('every Dictionary screen opens and closes', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(const AslComsApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Find by camera'));
    await tester.pumpAndSettle();
    expect(find.byType(FindByCameraScreen), findsOneWidget);
    await tester.tap(find.text('Back to dictionary'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Compare'));
    await tester.pumpAndSettle();
    expect(find.byType(CompareScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('A').first);
    await tester.pumpAndSettle();
    expect(find.byType(SignDetailScreen), findsOneWidget);

    await tester.tap(find.text('Compare with similar'));
    await tester.pumpAndSettle();
    expect(find.byType(CompareScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Try this sign'));
    await tester.pumpAndSettle();
    expect(find.byType(CameraPracticeScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('ASL Dictionary'), findsOneWidget);
  });

  testWidgets('every Learn screen opens and closes', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(const AslComsApp());
    await tester.pumpAndSettle();
    await openTab(tester, 'Learn');

    await tester.tap(find.text('Greetings'));
    await tester.pumpAndSettle();
    expect(find.byType(LessonScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Camera Practice'));
    await tester.pumpAndSettle();
    expect(find.text('Letter 1 of 26'), findsOneWidget);

    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start quiz'));
    await tester.pumpAndSettle();
    await answerWholeQuiz(tester);
    expect(find.byType(QuizResultScreen), findsOneWidget);

    await tester.tap(find.text('Review mistakes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open dictionary'));
    await tester.pumpAndSettle();
    // Open dictionary goes back to the shell and switches the tab.
    expect(find.text('ASL Dictionary'), findsOneWidget);

    await openTab(tester, 'Learn');
    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Quizzes taken'), findsOneWidget);
  });

  testWidgets('every Translate screen opens and closes', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(const AslComsApp());
    await tester.pumpAndSettle();
    await openTab(tester, 'Translate');

    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'A').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Accept letter'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Show large'));
    await tester.pumpAndSettle();
    expect(find.byType(LargeTextScreen), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).last, 'See you');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show in ASL'));
    await tester.pumpAndSettle();
    expect(find.byType(FingerspellScreen), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Live Translator'), findsOneWidget);
  });

  testWidgets('every SOS screen opens and closes', (WidgetTester tester) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(const AslComsApp());
    await tester.pumpAndSettle();
    await openTab(tester, 'SOS');

    await tester.tap(find.text('I use ASL'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Full screen'));
    await tester.pumpAndSettle();
    expect(find.byType(LargeTextScreen), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Show in ASL'));
    await tester.pumpAndSettle();
    expect(find.byType(FingerspellScreen), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Emergency'));
    await tester.pumpAndSettle();
    expect(find.text('Call 1122 (Rescue)'), findsOneWidget);
    await tester.tapAt(const Offset(220, 40));
    await tester.pumpAndSettle();
    expect(find.text('Emergency Communicator'), findsOneWidget);
  });

  testWidgets('the Alerts overlay opens and closes', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(const AslComsApp());
    await tester.pumpAndSettle();
    await openTab(tester, 'Alerts');

    await tester.tap(find.text('Test alert').last);
    await tester.pumpAndSettle();
    expect(find.byType(AlertOverlayScreen), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Dismiss'));
    await tester.pumpAndSettle();
    expect(find.text('Sound Alerts'), findsOneWidget);
    expect(find.text('No sounds yet.'), findsNothing);
  });

  testWidgets('every Connect screen opens and closes', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(const AslComsApp());
    await tester.pumpAndSettle();
    await openTab(tester, 'Connect');

    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(find.byType(RegisterScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).first,
      'aaiz@example.com',
    );
    await tester.enterText(find.byType(TextFormField).last, 'secret123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(AuthStore.instance.isSignedIn, isTrue);

    await tester.tap(find.text('Sara'));
    await tester.pumpAndSettle();
    expect(find.byType(ChatScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Video call'));
    await tester.pumpAndSettle();
    expect(find.byType(CallScreen), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('End call'));
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Communication Hub'), findsOneWidget);

    await tester.tap(find.text('Calls'));
    await tester.pumpAndSettle();
    expect(find.text('Sara · Video call'), findsOneWidget);
  });
}

/// Taps one tab of the bottom navigation bar.
Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

/// Answers all five quiz questions by always tapping the first answer.
Future<void> answerWholeQuiz(WidgetTester tester) async {
  for (int question = 0; question < 5; question++) {
    await tester.tap(
      find
          .descendant(
            of: find.byType(GridView),
            matching: find.byType(ElevatedButton),
          )
          .at(0),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit answer'));
    await tester.pumpAndSettle();
    if (question < 4) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }
  }
  await tester.tap(find.text('See result'));
  await tester.pumpAndSettle();
}
