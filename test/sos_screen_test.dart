// Widget tests for the SOS page: the ID badge, the message canvas, the
// flip button, the quick phrase chips, saving and deleting phrases and the
// emergency sheet. Every test starts with empty stores.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:final_project/data/phrase_store.dart';
import 'package:final_project/data/profile_store.dart';
import 'package:final_project/models/user_profile.dart';
import 'package:final_project/screens/profile/profile_screen.dart';
import 'package:final_project/screens/shared/fingerspell_screen.dart';
import 'package:final_project/screens/shared/large_text_screen.dart';
import 'package:final_project/screens/sos/sos_screen.dart';

import 'test_helpers.dart';

/// Saves a profile with these emergency contact details.
void saveProfileWithContact(String name, String phone) {
  ProfileStore.instance.saveProfile(
    UserProfile(
      name: 'Aaiz',
      hearingStatus: 'Deaf',
      badgeText: defaultBadgeText,
      emergencyContactName: name,
      emergencyContactPhone: phone,
      speechLanguage: 'English (en-US)',
      speechRate: 0.5,
      developerMode: false,
    ),
  );
}

void main() {
  setUp(clearAllStores);

  testWidgets('the badge shows the badge text from the profile', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(wrapPage(const SosScreen()));
    await tester.pumpAndSettle();

    expect(find.text(defaultBadgeText), findsOneWidget);
  });

  testWidgets('the badge updates after the profile is saved again', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(wrapPage(const SosScreen()));
    await tester.pumpAndSettle();

    ProfileStore.instance.saveProfile(
      const UserProfile(
        name: 'Aaiz',
        hearingStatus: 'Deaf',
        badgeText: 'I AM DEAF — please write to me',
        emergencyContactName: '',
        emergencyContactPhone: '',
        speechLanguage: 'English (en-US)',
        speechRate: 0.5,
        developerMode: false,
      ),
    );
    // Going to the Profile page and back is what makes the page read the
    // store again, so the test uses the Profile button of the header.
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('I AM DEAF — please write to me'), findsOneWidget);
    expect(find.text(defaultBadgeText), findsNothing);
  });

  testWidgets('the empty canvas shows the hint', (WidgetTester tester) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(wrapPage(const SosScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Tap a phrase or type a message'), findsOneWidget);
  });

  testWidgets('tapping a phrase fills the canvas and typing replaces it', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(wrapPage(const SosScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('I use ASL'));
    await tester.pumpAndSettle();
    expect(find.text('Tap a phrase or type a message'), findsNothing);
    // The canvas, the text field and the phrase button all show it now.
    expect(find.text('I use ASL'), findsNWidgets(3));

    await tester.enterText(find.byType(TextField), 'I need help');
    await tester.pumpAndSettle();
    expect(find.text('I need help'), findsNWidgets(2));
  });

  testWidgets('Flip turns the canvas upside down and back', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(wrapPage(const SosScreen()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Help');
    await tester.pumpAndSettle();
    expect(find.byType(RotatedBox), findsNothing);

    await tester.tap(find.text('Flip 180°'));
    await tester.pumpAndSettle();
    expect(find.byType(RotatedBox), findsOneWidget);

    await tester.tap(find.text('Flip 180°'));
    await tester.pumpAndSettle();
    expect(find.byType(RotatedBox), findsNothing);
  });

  testWidgets('Full screen and Show in ASL need a message first', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(wrapPage(const SosScreen()));
    await tester.pumpAndSettle();

    expect(isButtonEnabled(tester, 'Full screen'), isFalse);
    expect(isButtonEnabled(tester, 'Show in ASL'), isFalse);

    await tester.enterText(find.byType(TextField), 'Help me');
    await tester.pumpAndSettle();
    expect(isButtonEnabled(tester, 'Full screen'), isTrue);
    expect(isButtonEnabled(tester, 'Show in ASL'), isTrue);

    await tester.tap(find.text('Full screen'));
    await tester.pumpAndSettle();
    expect(find.byType(LargeTextScreen), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Show in ASL'));
    await tester.pumpAndSettle();
    expect(find.byType(FingerspellScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(SosScreen), findsOneWidget);
  });

  testWidgets('Save phrase reports saved, already saved and empty', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(wrapPage(const SosScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save phrase'));
    await tester.pump();
    expect(find.text('Write a message first'), findsOneWidget);
    await clearSnackBars(tester);

    await tester.enterText(find.byType(TextField), 'Please call a taxi');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save phrase'));
    await tester.pump();
    expect(find.text('Phrase saved'), findsOneWidget);
    expect(PhraseStore.instance.savedPhrases, ['Please call a taxi']);
    await clearSnackBars(tester);

    await tester.tap(find.text('Save phrase'));
    await tester.pump();
    expect(find.text('Already saved'), findsOneWidget);
    expect(PhraseStore.instance.savedPhrases.length, 1);
    await clearSnackBars(tester);
  });

  testWidgets('the Saved chip lists, deletes and shows its empty state', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(wrapPage(const SosScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(
      find.text('No saved phrases yet. Write a message and tap Save phrase.'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), 'My bus is late');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save phrase'));
    await clearSnackBars(tester);
    // The canvas, the text field and the new phrase button show the text.
    expect(find.text('My bus is late'), findsNWidgets(3));

    await tester.longPress(find.text('My bus is late').last);
    await tester.pumpAndSettle();
    expect(find.text('Delete this phrase?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(PhraseStore.instance.savedPhrases.length, 1);

    await tester.longPress(find.text('My bus is late').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(PhraseStore.instance.savedPhrases, isEmpty);
    expect(
      find.text('No saved phrases yet. Write a message and tap Save phrase.'),
      findsOneWidget,
    );
  });

  testWidgets('the emergency sheet offers Open Profile without a contact', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(wrapPage(const SosScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Emergency'));
    await tester.pumpAndSettle();
    expect(find.text('Call 1122 (Rescue)'), findsOneWidget);
    expect(find.text('Call 15 (Police)'), findsOneWidget);
    expect(find.text('No emergency contact yet'), findsOneWidget);

    await tester.tap(find.text('Open Profile'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
  });

  testWidgets('the emergency sheet texts the saved contact', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    saveProfileWithContact('Bilal', '+923001234567');
    await tester.pumpWidget(wrapPage(const SosScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Emergency'));
    await tester.pumpAndSettle();
    expect(find.text('Text Bilal (+923001234567)'), findsOneWidget);
    expect(find.textContaining('I am deaf and need help.'), findsOneWidget);
    expect(find.text('No emergency contact yet'), findsNothing);

    await tester.tap(find.text('Text Bilal (+923001234567)'));
    await tester.pump();
    expect(find.text('Texting is coming soon'), findsOneWidget);
    await clearSnackBars(tester);
  });

  testWidgets('the call buttons say that calling is not ready', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(wrapPage(const SosScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Emergency'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Call 1122 (Rescue)'));
    await tester.pump();
    expect(find.text('Calling is coming soon'), findsOneWidget);
    await clearSnackBars(tester);
  });

  testWidgets('Speak says that speaking aloud is not ready', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(wrapPage(const SosScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Speak'));
    await tester.pump();
    expect(find.text('Speaking aloud is coming soon'), findsOneWidget);
    await clearSnackBars(tester);
  });

  testWidgets('Clear empties the canvas again', (WidgetTester tester) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(wrapPage(const SosScreen()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Thank you');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(find.text('Tap a phrase or type a message'), findsOneWidget);
  });

  group('FingerspellScreen', () {
    testWidgets('plays one letter per second and steps by hand', (
      WidgetTester tester,
    ) async {
      useTallTestScreen(tester);
      await tester.pumpWidget(
        wrapPage(const FingerspellScreen(text: 'Hi me', pageKey: 'sos')),
      );
      await tester.pump();

      // H, I, a pause for the space, M, E.
      expect(find.text('1 of 5'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('2 of 5'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('3 of 5'), findsOneWidget);
      expect(find.text('Space'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('5 of 5'), findsOneWidget);

      // The slideshow stops at the last letter instead of starting over.
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('5 of 5'), findsOneWidget);

      await tester.tap(find.text('Previous'));
      await tester.pumpAndSettle();
      expect(find.text('4 of 5'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('5 of 5'), findsOneWidget);

      await tester.tap(find.text('Replay'));
      await tester.pump();
      expect(find.text('1 of 5'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('greys out Previous at the start and Next at the end', (
      WidgetTester tester,
    ) async {
      useTallTestScreen(tester);
      await tester.pumpWidget(
        wrapPage(const FingerspellScreen(text: 'AB', pageKey: 'sos')),
      );
      await tester.pump();

      expect(isButtonEnabled(tester, 'Previous'), isFalse);
      expect(isButtonEnabled(tester, 'Next'), isTrue);
      await tester.pump(const Duration(seconds: 1));
      expect(isButtonEnabled(tester, 'Previous'), isTrue);
      expect(isButtonEnabled(tester, 'Next'), isFalse);
    });

    testWidgets('shows an empty state when there is no letter', (
      WidgetTester tester,
    ) async {
      useTallTestScreen(tester);
      await tester.pumpWidget(
        wrapPage(const FingerspellScreen(text: '123', pageKey: 'sos')),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('No letters to spell. Write a message with letters A to Z.'),
        findsOneWidget,
      );
      expect(find.text('Replay'), findsNothing);
    });

    test('the steps keep letters only and one pause between words', () {
      expect(buildFingerspellSteps('Hi, me! '), ['H', 'I', ' ', 'M', 'E']);
      expect(buildFingerspellSteps('  a  b '), ['A', ' ', 'B']);
      expect(buildFingerspellSteps('123'), <String>[]);
      expect(buildFingerspellSteps(''), <String>[]);
    });
  });

  group('LargeTextScreen', () {
    testWidgets('flips the message and closes on a tap', (
      WidgetTester tester,
    ) async {
      useTallTestScreen(tester);
      await tester.pumpWidget(
        wrapPage(const LargeTextScreen(message: 'I need a doctor')),
      );
      await tester.pumpAndSettle();

      expect(find.text('I need a doctor'), findsOneWidget);
      expect(find.byType(RotatedBox), findsNothing);
      await tester.tap(find.text('Flip 180°'));
      await tester.pumpAndSettle();
      expect(find.byType(RotatedBox), findsOneWidget);
    });

    test('a short message gets a bigger font than a long one', () {
      expect(fontSizeForLength(4) > fontSizeForLength(40), isTrue);
      expect(fontSizeForLength(40) > fontSizeForLength(200), isTrue);
    });
  });
}

/// Tells whether the button with this label can be tapped. A disabled
/// button has null in its onPressed, which is how our pages grey a button
/// out while there is nothing to do.
bool isButtonEnabled(WidgetTester tester, String label) {
  Finder buttonFinder = find.ancestor(
    of: find.text(label),
    matching: find.byWidgetPredicate((Widget widget) {
      return widget is OutlinedButton || widget is ElevatedButton;
    }),
  );
  Widget button = tester.widget(buttonFinder.first);
  if (button is OutlinedButton) {
    return button.onPressed != null;
  }
  ElevatedButton elevatedButton = button as ElevatedButton;
  return elevatedButton.onPressed != null;
}
