// Draws every screen at three real phone sizes, from a small old phone to
// a large modern one, and fails if Flutter reports any layout problem such
// as a row that is too wide. The other test files use one tall window so
// that taps always land; this file is the opposite check, that nothing
// breaks on a screen the size of a real phone.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:final_project/app.dart';
import 'package:final_project/data/alert_store.dart';
import 'package:final_project/data/auth_store.dart';
import 'package:final_project/data/chat_store.dart';
import 'package:final_project/data/phrase_store.dart';
import 'package:final_project/data/profile_store.dart';
import 'package:final_project/data/progress_store.dart';
import 'package:final_project/data/sign_data.dart';
import 'package:final_project/data/sound_categories.dart';
import 'package:final_project/models/chat_message.dart';
import 'package:final_project/models/contact.dart';
import 'package:final_project/models/quiz_question.dart';
import 'package:final_project/models/sign.dart';
import 'package:final_project/models/user_profile.dart';
import 'package:final_project/screens/alerts/alert_overlay_screen.dart';
import 'package:final_project/screens/connect/call_screen.dart';
import 'package:final_project/screens/connect/chat_screen.dart';
import 'package:final_project/screens/connect/connect_screen.dart';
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

/// One phone size to draw every screen at.
class PhoneSize {
  const PhoneSize({required this.name, required this.width, this.height = 760});

  /// The name shown in the test output.
  final String name;

  /// How wide the screen is, in logical pixels.
  final double width;

  /// How tall the screen is, in logical pixels.
  final double height;
}

/// The two biggest system text sizes an Android phone offers. Phones of
/// deaf and hard of hearing users often have the text turned up.
const List<double> largeTextScales = [1.5, 2.0];

/// A small old phone, a very common size, and a large modern phone.
const List<PhoneSize> phoneSizes = [
  PhoneSize(name: 'small 320x568', width: 320, height: 568),
  PhoneSize(name: 'common 360x800', width: 360, height: 800),
  PhoneSize(name: 'large 412x915', width: 412, height: 915),
];

void main() {
  setUp(clearAllStores);

  /// Sets the window to one phone size.
  void usePhone(WidgetTester tester, PhoneSize phone) {
    tester.view.physicalSize = Size(phone.width, phone.height);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  /// Returns the sign with this id. Every id used here is in our data.
  Sign signOf(String signId) {
    Sign? sign = findSignById(signId);
    return sign!;
  }

  /// Returns the contact with this id. Every id used here is sample data.
  Contact contactOf(String contactId) {
    Contact? contact = ChatStore.instance.findContact(contactId);
    return contact!;
  }

  /// Fills the stores, so the pages are drawn with content and not only
  /// with their empty states.
  void fillStores() {
    AuthStore.instance.signIn('aaiz@example.com', 'Aaiz');
    PhraseStore.instance.addSavedPhrase('Please write it down for me');
    ProfileStore.instance.saveProfile(
      const UserProfile(
        name: 'Muhammad Bilal',
        hearingStatus: 'Hard of hearing',
        badgeText:
            'I AM DEAF — Please write or type to communicate with me, '
            'or show me your phone screen',
        emergencyContactName: 'Ahmar Hammad',
        emergencyContactPhone: '+923001234567',
        speechLanguage: 'Urdu (ur-PK)',
        speechRate: 0.75,
        developerMode: true,
      ),
    );
    ProgressStore.instance.addAttempt(
      const QuizAttempt(
        category: 'alphabet',
        difficulty: 'intermediate',
        score: 3,
        total: 5,
      ),
    );
    ProgressStore.instance.addMistake('understand');
    ProgressStore.instance.addMistake('good_morning');
    ChatStore.instance.addMessage(
      'sara',
      ChatMessage(
        type: messageTypeAslCard,
        text: 'Good morning',
        isMine: false,
        time: DateTime(2026, 5, 4, 10, 20),
        signId: 'good_morning',
      ),
    );
    ChatStore.instance.addMessage(
      'sara',
      ChatMessage(
        type: messageTypeText,
        text:
            'This is a long message that has to wrap inside its bubble '
            'without pushing anything off the side of the screen.',
        isMine: true,
        time: DateTime(2026, 5, 4, 10, 22),
        replyToText: 'Shall we meet tomorrow?',
      ),
    );
    ChatStore.instance.addMessage(
      'sara',
      ChatMessage(
        type: messageTypeCallSummary,
        text: 'Call with Sara',
        isMine: true,
        time: DateTime(2026, 5, 4, 10, 30),
        isVideoCall: true,
        callDurationSeconds: 134,
        transcriptLines: ['00:00 Sara (speech): Hi Alex, how are you?'],
      ),
    );
  }

  /// Returns the pushed screens with the longest text we have, because
  /// long words are what makes a row too wide.
  Map<String, Widget> pushedScreens() {
    return {
      'Profile': const ProfileScreen(),
      'Sign detail letter': SignDetailScreen(sign: signOf('a')),
      'Sign detail word': SignDetailScreen(sign: signOf('good_morning')),
      'Compare': CompareScreen(
        leftSign: signOf('good_morning'),
        rightSign: signOf('understand'),
      ),
      'Find by camera': const FindByCameraScreen(),
      'Lesson alphabet': const LessonScreen(category: 'alphabet'),
      'Lesson everyday': const LessonScreen(category: 'everyday'),
      'Camera practice': const CameraPracticeScreen(letter: 'W'),
      'Quiz result': QuizResultScreen(
        score: 3,
        total: 5,
        mistakes: [
          QuizQuestion(
            sign: signOf('good_morning'),
            options: const ['Good morning', 'Goodbye', 'Thank you', 'Please'],
            correctIndex: 0,
          ),
        ],
      ),
      'Large text short': const LargeTextScreen(message: 'HELP'),
      'Large text long': const LargeTextScreen(
        message:
            'I am deaf and I need help. Please write your answer here '
            'or type it on your phone so that I can read it.',
      ),
      'Fingerspell': const FingerspellScreen(
        text: 'Good morning',
        pageKey: 'sos',
      ),
      'Register': const RegisterScreen(),
      'Connect signed in': const ConnectScreen(),
      'Chat': ChatScreen(contact: contactOf('sara')),
      'Call video': CallScreen(contact: contactOf('sara'), isVideo: true),
      'Call voice': CallScreen(contact: contactOf('sara'), isVideo: false),
    };
  }

  for (PhoneSize phone in phoneSizes) {
    testWidgets('all six tabs are drawn on a ${phone.name} screen', (
      WidgetTester tester,
    ) async {
      usePhone(tester, phone);
      fillStores();
      await tester.pumpWidget(const AslComsApp());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      List<String> tabs = [
        'Connect',
        'Translate',
        'Learn',
        'Dictionary',
        'SOS',
        'Alerts',
      ];
      for (String tab in tabs) {
        await tester.tap(find.text(tab));
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'the $tab tab broke on a ${phone.name} screen',
        );
      }
    });

    testWidgets('every Learn tab is drawn on a ${phone.name} screen', (
      WidgetTester tester,
    ) async {
      usePhone(tester, phone);
      fillStores();
      await tester.pumpWidget(const AslComsApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Learn'));
      await tester.pumpAndSettle();

      List<String> learnTabs = [
        'Quiz',
        'Camera Practice',
        'Progress',
        'Lessons',
      ];
      for (String learnTab in learnTabs) {
        await tester.tap(find.text(learnTab));
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'the $learnTab tab broke on a ${phone.name} screen',
        );
      }

      await tester.tap(find.text('Quiz'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start quiz'));
      await tester.pumpAndSettle();
      expect(
        tester.takeException(),
        isNull,
        reason: 'a quiz question broke on a ${phone.name} screen',
      );
    });

    testWidgets('every pushed screen is drawn on a ${phone.name} screen', (
      WidgetTester tester,
    ) async {
      usePhone(tester, phone);
      fillStores();
      Map<String, Widget> screens = pushedScreens();
      for (String name in screens.keys) {
        Widget? screen = screens[name];
        if (screen == null) {
          continue;
        }
        await tester.pumpWidget(wrapPage(screen));
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: '$name broke on a ${phone.name} screen',
        );
        // The screen is thrown away before the next one, so its timers
        // and controllers are cleaned up.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      }
    });

    testWidgets('every alert overlay is drawn on a ${phone.name} screen', (
      WidgetTester tester,
    ) async {
      usePhone(tester, phone);
      for (SoundCategory category in soundCategories) {
        await tester.pumpWidget(
          wrapPage(AlertOverlayScreen(category: category)),
        );
        await tester.pump(const Duration(milliseconds: 400));
        expect(
          tester.takeException(),
          isNull,
          reason: 'the ${category.label} alert broke on a ${phone.name} screen',
        );
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      }
    });
  }

  for (double textScale in largeTextScales) {
    testWidgets('the six tabs are drawn at ${textScale}x system text', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      fillStores();

      await tester.pumpWidget(const AslComsApp());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      List<String> tabs = [
        'Connect',
        'Translate',
        'Learn',
        'Dictionary',
        'SOS',
        'Alerts',
      ];
      for (String tab in tabs) {
        await tester.tap(find.text(tab));
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'the $tab tab broke at ${textScale}x text',
        );
      }
    });

    testWidgets('the pushed screens are drawn at ${textScale}x system text', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      fillStores();

      Map<String, Widget> screens = pushedScreens();
      for (String name in screens.keys) {
        Widget? screen = screens[name];
        if (screen == null) {
          continue;
        }
        await tester.pumpWidget(wrapPage(screen));
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: '$name broke at ${textScale}x text',
        );
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      }
    });
  }

  testWidgets('the keyboard does not break the pages that have one', (
    WidgetTester tester,
  ) async {
    // A 300 pixel keyboard is about what a phone shows. The pages must
    // scroll instead of breaking.
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.reset);
    fillStores();

    Map<String, Widget> keyboardPages = {
      'Chat': ChatScreen(contact: contactOf('sara')),
      'Call': CallScreen(contact: contactOf('sara'), isVideo: true),
      'Register': const RegisterScreen(),
      'Profile': const ProfileScreen(),
    };
    for (String name in keyboardPages.keys) {
      Widget? page = keyboardPages[name];
      if (page == null) {
        continue;
      }
      await tester.pumpWidget(wrapPage(page));
      await tester.pumpAndSettle();
      expect(
        tester.takeException(),
        isNull,
        reason: '$name broke while the keyboard was open',
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    }
  });

  testWidgets('the SOS page is drawn with a very long badge and message', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    fillStores();
    AlertStore.instance.clearAll();

    await tester.pumpWidget(const AslComsApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('SOS'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Please write down what you are saying'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Flip 180°'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Emergency'));
    await tester.pumpAndSettle();
    expect(
      tester.takeException(),
      isNull,
      reason: 'the emergency sheet broke on a small screen',
    );
  });
}
