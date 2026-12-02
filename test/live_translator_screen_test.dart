// Widget tests for the Translate page: the Start and Pause status, spelling
// HELLO with the demo strip, Accept, Alternative, Space, Del, Undo, Clear,
// the word suggestions, Save and the reply card.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:final_project/data/auth_store.dart';
import 'package:final_project/data/chat_store.dart';
import 'package:final_project/data/phrase_store.dart';
import 'package:final_project/screens/shared/fingerspell_screen.dart';
import 'package:final_project/screens/shared/large_text_screen.dart';
import 'package:final_project/screens/translate/live_translator_screen.dart';

import 'test_helpers.dart';

void main() {
  setUp(clearAllStores);

  /// Opens the page and presses Start, which is where most tests begin.
  Future<void> openStartedPage(WidgetTester tester) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(wrapPage(const LiveTranslatorScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
  }

  testWidgets('Start and Pause switch the status badge only', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(wrapPage(const LiveTranslatorScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Paused'), findsOneWidget);
    expect(find.text('Camera preview coming soon'), findsOneWidget);
    expect(find.text('Words (soon)'), findsOneWidget);

    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(find.text('Ready'), findsOneWidget);
    expect(find.text('Pause'), findsOneWidget);

    await tester.tap(find.text('Pause'));
    await tester.pumpAndSettle();
    expect(find.text('Paused'), findsOneWidget);
  });

  testWidgets('the demo strip asks for Start first', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(wrapPage(const LiveTranslatorScreen()));
    await tester.pumpAndSettle();

    await tapDemoKey(tester, 'H');
    expect(find.text('Press Start first'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
    await clearSnackBars(tester);
  });

  testWidgets('spells HELLO with the demo strip and Accept letter', (
    WidgetTester tester,
  ) async {
    await openStartedPage(tester);

    await spellWord(tester, 'HELLO');

    expect(messageText(tester), 'HELLO');
  });

  testWidgets('Space, Del and Undo change the message', (
    WidgetTester tester,
  ) async {
    await openStartedPage(tester);

    await spellWord(tester, 'HI');
    await tapDemoKey(tester, 'Space');
    expect(messageText(tester), 'HI ');

    await spellWord(tester, 'ME');
    expect(messageText(tester), 'HI ME');

    await tapDemoKey(tester, 'Del');
    expect(messageText(tester), 'HI M');

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(messageText(tester), 'HI ME');

    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(messageText(tester), '');

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(messageText(tester), 'HI ME');
  });

  testWidgets('Undo says when there is nothing to undo', (
    WidgetTester tester,
  ) async {
    await openStartedPage(tester);

    await tester.tap(find.text('Undo'));
    await tester.pump();
    expect(find.text('Nothing to undo'), findsOneWidget);
    await clearSnackBars(tester);
  });

  testWidgets('Alternative offers a look-alike letter', (
    WidgetTester tester,
  ) async {
    await openStartedPage(tester);

    // M belongs to the look-alike group A, S, E, T, M, N.
    await tapDemoKey(tester, 'M');
    expect(find.text('Alternative: N'), findsOneWidget);

    await tester.tap(find.text('Alternative: N'));
    await tester.pumpAndSettle();
    expect(messageText(tester), 'N');
  });

  testWidgets('a letter without look-alikes hides Alternative', (
    WidgetTester tester,
  ) async {
    await openStartedPage(tester);

    // B has no look-alike group in our sign data.
    await tapDemoKey(tester, 'B');
    expect(find.textContaining('Alternative:'), findsNothing);
  });

  testWidgets('Accept letter is greyed out without a prediction', (
    WidgetTester tester,
  ) async {
    await openStartedPage(tester);

    expect(isButtonEnabled(tester, 'Accept letter'), isFalse);
    await tapDemoKey(tester, 'A');
    expect(isButtonEnabled(tester, 'Accept letter'), isTrue);
  });

  testWidgets('word suggestions appear and finish the word', (
    WidgetTester tester,
  ) async {
    await openStartedPage(tester);

    await spellWord(tester, 'HEL');
    expect(find.text('HELLO'), findsOneWidget);
    expect(find.text('HELP'), findsOneWidget);

    await tester.tap(find.text('HELP'));
    await tester.pumpAndSettle();
    expect(messageText(tester), 'HELP ');
    // The word is finished, so there is nothing left to suggest.
    expect(find.text('Word suggestions'), findsNothing);
  });

  testWidgets('the situation changes the suggestions and the phrases', (
    WidgetTester tester,
  ) async {
    await openStartedPage(tester);

    expect(find.text('Hello'), findsOneWidget);
    await tester.tap(find.text('General').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Restaurant').last);
    await tester.pumpAndSettle();

    expect(find.text('Can I see the menu?'), findsOneWidget);
    await spellWord(tester, 'ME');
    expect(find.text('MENU'), findsOneWidget);
  });

  testWidgets('a situation phrase goes into the message', (
    WidgetTester tester,
  ) async {
    await openStartedPage(tester);

    await tester.tap(find.text('Thank you'));
    await tester.pumpAndSettle();
    expect(messageText(tester), 'Thank you');
  });

  testWidgets('Show large opens the full screen page', (
    WidgetTester tester,
  ) async {
    await openStartedPage(tester);

    expect(isButtonEnabled(tester, 'Show large'), isFalse);
    await spellWord(tester, 'HI');
    expect(isButtonEnabled(tester, 'Show large'), isTrue);

    await tester.tap(find.text('Show large'));
    await tester.pumpAndSettle();
    expect(find.byType(LargeTextScreen), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(LiveTranslatorScreen), findsOneWidget);
  });

  testWidgets('Save keeps the message as a phrase for the SOS page', (
    WidgetTester tester,
  ) async {
    await openStartedPage(tester);

    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Write a message first'), findsOneWidget);
    await clearSnackBars(tester);

    await spellWord(tester, 'HI');
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(
      find.text('Saved. Find it on the SOS page under Saved'),
      findsOneWidget,
    );
    expect(PhraseStore.instance.savedPhrases, ['HI']);
    await clearSnackBars(tester);

    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Already saved'), findsOneWidget);
    await clearSnackBars(tester);
  });

  testWidgets('Speak and Flip camera say coming soon', (
    WidgetTester tester,
  ) async {
    await openStartedPage(tester);

    await tester.tap(find.text('Speak'));
    await tester.pump();
    expect(find.text('Speaking aloud is coming soon'), findsOneWidget);
    await clearSnackBars(tester);

    await tester.tap(find.text('Flip camera'));
    await tester.pump();
    expect(find.text('Camera is coming soon'), findsOneWidget);
    await clearSnackBars(tester);
  });

  testWidgets('Share to chat needs a message and an account', (
    WidgetTester tester,
  ) async {
    await openStartedPage(tester);

    await tester.tap(find.text('Share to chat'));
    await tester.pump();
    expect(find.text('Write a message first'), findsOneWidget);
    await clearSnackBars(tester);

    await spellWord(tester, 'HI');
    await tester.tap(find.text('Share to chat'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in on the Connect tab first'), findsOneWidget);
    await clearSnackBars(tester);
  });

  testWidgets('Share to chat sends the message to the chosen chat', (
    WidgetTester tester,
  ) async {
    AuthStore.instance.signIn('aaiz@example.com', 'Aaiz');
    await openStartedPage(tester);

    await spellWord(tester, 'HI');
    await tester.tap(find.text('Share to chat'));
    await tester.pumpAndSettle();
    expect(find.text('Send to'), findsOneWidget);

    await tester.tap(find.text('Sara'));
    await tester.pumpAndSettle();
    expect(find.text('Sent to Sara'), findsOneWidget);
    expect(ChatStore.instance.lastMessageText('sara'), 'HI');
    await clearSnackBars(tester);
  });

  testWidgets('a typed reply shows a card with Show in ASL', (
    WidgetTester tester,
  ) async {
    await openStartedPage(tester);

    expect(find.text('Show in ASL'), findsNothing);
    await tester.enterText(find.byType(TextField).last, 'See you at six');
    await tester.pumpAndSettle();
    expect(find.text('Show in ASL'), findsOneWidget);

    await tester.tap(find.text('Show in ASL'));
    await tester.pumpAndSettle();
    expect(find.byType(FingerspellScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
  });

  testWidgets('the reply microphone says speech to text is coming soon', (
    WidgetTester tester,
  ) async {
    await openStartedPage(tester);

    await tester.tap(find.byTooltip('Speak the reply'));
    await tester.pump();
    expect(find.text('Speech to text is coming soon'), findsOneWidget);
    await clearSnackBars(tester);
  });
}

/// Returns the finder of one demo strip key.
Finder demoKey(String key) {
  return find.descendant(
    of: find.byType(ListView),
    matching: find.widgetWithText(OutlinedButton, key),
  );
}

/// Returns the finder of the demo strip itself.
Finder demoStrip() {
  return find.descendant(
    of: find.byType(ListView),
    matching: find.byType(Scrollable),
  );
}

/// Taps one key of the demo strip. The strip is a lazy horizontal list, so
/// a key such as M is not in the widget tree until the strip is scrolled
/// to it. The strip is first pulled back to A, then scrolled forward.
Future<void> tapDemoKey(WidgetTester tester, String key) async {
  await tester.drag(demoStrip(), const Offset(3000, 0));
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(demoKey(key), 120, scrollable: demoStrip());
  await tester.pumpAndSettle();
  await tester.tap(demoKey(key));
  await tester.pumpAndSettle();
}

/// Taps every letter of a word on the demo strip and accepts it.
Future<void> spellWord(WidgetTester tester, String word) async {
  for (int index = 0; index < word.length; index++) {
    await tapDemoKey(tester, word[index]);
    await tester.tap(find.text('Accept letter'));
    await tester.pumpAndSettle();
  }
}

/// Returns the text that is in the confirmed message box.
String messageText(WidgetTester tester) {
  TextField field = tester.widget<TextField>(find.byType(TextField).first);
  TextEditingController? controller = field.controller;
  if (controller == null) {
    return '';
  }
  return controller.text;
}

/// Tells whether the button with this label can be tapped.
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
