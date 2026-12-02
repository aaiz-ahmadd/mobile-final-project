// Widget tests for the Connect tab: the sign-in and register forms with
// their validation, the contact list and its search, adding a contact, the
// chat with replies, copying, sign cards and saved phrases, and the
// Sign out button on the Profile page.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:final_project/data/auth_store.dart';
import 'package:final_project/data/chat_store.dart';
import 'package:final_project/data/phrase_store.dart';
import 'package:final_project/models/chat_message.dart';
import 'package:final_project/data/sign_data.dart';
import 'package:final_project/models/contact.dart';
import 'package:final_project/models/sign.dart';
import 'package:final_project/screens/connect/chat_screen.dart';
import 'package:final_project/screens/connect/connect_home_screen.dart';
import 'package:final_project/screens/connect/connect_screen.dart';
import 'package:final_project/screens/connect/register_screen.dart';
import 'package:final_project/screens/dictionary/sign_detail_screen.dart';
import 'package:final_project/screens/profile/profile_screen.dart';

import 'test_helpers.dart';

void main() {
  setUp(clearAllStores);

  /// Opens the Connect tab already signed in.
  Future<void> openSignedInConnect(WidgetTester tester) async {
    useTallTestScreen(tester);
    AuthStore.instance.signIn('aaiz@example.com', 'Aaiz');
    await tester.pumpWidget(wrapPage(const ConnectScreen()));
    await tester.pumpAndSettle();
  }

  /// Opens the chat with Sara, already signed in.
  Future<void> openSaraChat(WidgetTester tester) async {
    await openSignedInConnect(tester);
    await tester.tap(find.text('Sara'));
    await tester.pumpAndSettle();
  }

  group('Sign in', () {
    testWidgets('shows the preview note and the two fields', (
      WidgetTester tester,
    ) async {
      useTallTestScreen(tester);
      await tester.pumpWidget(wrapPage(const ConnectScreen()));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Preview: no real account yet'),
        findsOneWidget,
      );
      expect(find.text('Sign in'), findsWidgets);
      expect(find.text('Create account'), findsOneWidget);
    });

    testWidgets('refuses a bad email and a short password', (
      WidgetTester tester,
    ) async {
      useTallTestScreen(tester);
      await tester.pumpWidget(wrapPage(const ConnectScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Enter your email'), findsOneWidget);
      expect(find.text('Use at least 6 characters'), findsOneWidget);
      expect(AuthStore.instance.isSignedIn, isFalse);

      await tester.enterText(find.byType(TextFormField).first, 'not-an-email');
      await tester.enterText(find.byType(TextFormField).last, '12345');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign in'));
      await tester.pumpAndSettle();
      expect(
        find.text('Enter a valid email, for example you@example.com'),
        findsOneWidget,
      );
      expect(AuthStore.instance.isSignedIn, isFalse);
    });

    testWidgets('signs in with a valid email and password', (
      WidgetTester tester,
    ) async {
      useTallTestScreen(tester);
      await tester.pumpWidget(wrapPage(const ConnectScreen()));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).first,
        'aaiz@example.com',
      );
      await tester.enterText(find.byType(TextFormField).last, 'secret123');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign in'));
      await tester.pumpAndSettle();

      expect(AuthStore.instance.isSignedIn, isTrue);
      expect(AuthStore.instance.email, 'aaiz@example.com');
      expect(find.byType(ConnectHomeScreen), findsOneWidget);
      expect(find.text('Sara'), findsOneWidget);
    });
  });

  group('Create account', () {
    testWidgets('refuses two different passwords', (WidgetTester tester) async {
      useTallTestScreen(tester);
      await tester.pumpWidget(wrapPage(const ConnectScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();
      expect(find.byType(RegisterScreen), findsOneWidget);

      await tester.enterText(nthField(tester, 0), 'A');
      await tester.enterText(nthField(tester, 1), 'aaiz@example.com');
      await tester.enterText(nthField(tester, 2), 'secret123');
      await tester.enterText(nthField(tester, 3), 'secret999');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Create account'));
      await tester.pumpAndSettle();

      expect(
        find.text('Enter your name, at least 2 characters'),
        findsOneWidget,
      );
      expect(find.text('The two passwords are not the same'), findsOneWidget);
      expect(AuthStore.instance.isSignedIn, isFalse);
    });

    testWidgets('signs the new account in and goes back to the chats', (
      WidgetTester tester,
    ) async {
      useTallTestScreen(tester);
      await tester.pumpWidget(wrapPage(const ConnectScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();
      await tester.enterText(nthField(tester, 0), 'Aaiz');
      await tester.enterText(nthField(tester, 1), 'aaiz@example.com');
      await tester.enterText(nthField(tester, 2), 'secret123');
      await tester.enterText(nthField(tester, 3), 'secret123');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Create account'));
      await tester.pumpAndSettle();

      expect(AuthStore.instance.isSignedIn, isTrue);
      expect(AuthStore.instance.name, 'Aaiz');
      expect(find.byType(ConnectHomeScreen), findsOneWidget);
    });
  });

  group('Contacts', () {
    testWidgets('lists the sample contacts with the storyboard chat', (
      WidgetTester tester,
    ) async {
      await openSignedInConnect(tester);

      expect(find.text('Sample data'), findsOneWidget);
      expect(find.text('Sara'), findsOneWidget);
      expect(find.text('Ayesha'), findsOneWidget);
      expect(find.text('Hamza'), findsOneWidget);
      expect(find.text('Maryam'), findsOneWidget);
      expect(find.text('Yes, at the library.'), findsOneWidget);
      expect(find.text('No messages yet'), findsNWidgets(3));
    });

    testWidgets('the search box filters the contacts', (
      WidgetTester tester,
    ) async {
      await openSignedInConnect(tester);

      await tester.enterText(find.byType(TextField).first, 'ay');
      await tester.pumpAndSettle();
      expect(find.text('Ayesha'), findsOneWidget);
      expect(find.text('Sara'), findsNothing);

      await tester.enterText(find.byType(TextField).first, 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('No contact matches your search.'), findsOneWidget);
    });

    testWidgets('Add contact validates the email and adds the person', (
      WidgetTester tester,
    ) async {
      await openSignedInConnect(tester);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(find.text('Add contact'), findsWidgets);

      await tester.enterText(find.byType(TextFormField), 'nope');
      await tester.tap(find.widgetWithText(TextButton, 'Add'));
      await tester.pumpAndSettle();
      expect(
        find.text('Enter a valid email, for example you@example.com'),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextFormField), 'bilal@example.com');
      await tester.tap(find.widgetWithText(TextButton, 'Add'));
      await tester.pumpAndSettle();
      expect(find.text('Bilal added'), findsOneWidget);
      expect(ChatStore.instance.contacts.length, 5);
      await clearSnackBars(tester);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'bilal@example.com');
      await tester.tap(find.widgetWithText(TextButton, 'Add'));
      await tester.pumpAndSettle();
      expect(find.text('That contact is already in your list'), findsOneWidget);
      expect(ChatStore.instance.contacts.length, 5);
      await clearSnackBars(tester);
    });

    testWidgets('the Calls tab is empty until a call is made', (
      WidgetTester tester,
    ) async {
      await openSignedInConnect(tester);

      await tester.tap(find.text('Calls'));
      await tester.pumpAndSettle();
      expect(
        find.text('No calls yet. Open a chat to call somebody.'),
        findsOneWidget,
      );
    });
  });

  group('Chat', () {
    testWidgets('shows the two storyboard messages', (
      WidgetTester tester,
    ) async {
      await openSaraChat(tester);

      expect(find.byType(ChatScreen), findsOneWidget);
      expect(find.text('Shall we meet tomorrow?'), findsOneWidget);
      expect(find.text('Yes, at the library.'), findsOneWidget);
      expect(find.text('Online'), findsOneWidget);
    });

    testWidgets('shows an empty state for a chat without messages', (
      WidgetTester tester,
    ) async {
      await openSignedInConnect(tester);

      await tester.tap(find.text('Hamza'));
      await tester.pumpAndSettle();
      expect(find.text('No messages yet. Say hello.'), findsOneWidget);
    });

    testWidgets('sends a typed message and refuses an empty one', (
      WidgetTester tester,
    ) async {
      await openSaraChat(tester);

      await tester.tap(find.byTooltip('Send'));
      await tester.pump();
      expect(find.text('Write a message first'), findsOneWidget);
      await clearSnackBars(tester);

      await tester.enterText(find.byType(TextField), 'See you there');
      await tester.tap(find.byTooltip('Send'));
      await tester.pumpAndSettle();
      expect(find.text('See you there'), findsOneWidget);
      expect(ChatStore.instance.lastMessageText('sara'), 'See you there');
    });

    testWidgets('long press offers Reply, Read aloud and Copy', (
      WidgetTester tester,
    ) async {
      await openSaraChat(tester);

      await tester.longPress(find.text('Shall we meet tomorrow?'));
      await tester.pumpAndSettle();
      expect(find.text('Reply'), findsOneWidget);
      expect(find.text('Read aloud'), findsOneWidget);
      expect(find.text('Copy'), findsOneWidget);

      await tester.tap(find.text('Reply'));
      await tester.pumpAndSettle();
      expect(find.text('Replying to: Shall we meet tomorrow?'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Yes');
      await tester.tap(find.byTooltip('Send'));
      await tester.pumpAndSettle();
      List<ChatMessage> messages = ChatStore.instance.messagesFor('sara');
      ChatMessage last = messages[messages.length - 1];
      expect(last.text, 'Yes');
      expect(last.replyToText, 'Shall we meet tomorrow?');
      expect(find.textContaining('Replying to:'), findsNothing);
    });

    testWidgets('Copy puts the message on the clipboard', (
      WidgetTester tester,
    ) async {
      await openSaraChat(tester);

      await tester.longPress(find.text('Shall we meet tomorrow?'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Copy'));
      await tester.pumpAndSettle();
      expect(find.text('Copied'), findsOneWidget);
      await clearSnackBars(tester);
    });

    testWidgets('Read aloud says that speaking is coming soon', (
      WidgetTester tester,
    ) async {
      await openSaraChat(tester);

      await tester.longPress(find.text('Shall we meet tomorrow?'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Read aloud'));
      await tester.pumpAndSettle();
      expect(find.text('Speaking aloud is coming soon'), findsOneWidget);
      await clearSnackBars(tester);
    });

    testWidgets('Attach shares a sign card that opens the dictionary', (
      WidgetTester tester,
    ) async {
      await openSaraChat(tester);

      await tester.tap(find.byTooltip('Attach'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Share ASL card'));
      await tester.pumpAndSettle();
      expect(find.text('Pick a sign'), findsOneWidget);

      await tester.tap(find.text('A').first);
      await tester.pumpAndSettle();
      expect(find.text('Sign card: A'), findsOneWidget);

      List<ChatMessage> messages = ChatStore.instance.messagesFor('sara');
      ChatMessage last = messages[messages.length - 1];
      expect(last.type, messageTypeAslCard);
      expect(last.signId, 'a');

      await tester.tap(find.text('Sign card: A'));
      await tester.pumpAndSettle();
      expect(find.byType(SignDetailScreen), findsOneWidget);
    });

    testWidgets('Attach shares a saved phrase, or says there is none', (
      WidgetTester tester,
    ) async {
      await openSaraChat(tester);

      await tester.tap(find.byTooltip('Attach'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Share saved phrase'));
      await tester.pumpAndSettle();
      expect(
        find.text('No saved phrases yet. Save one on the SOS page.'),
        findsOneWidget,
      );
      await tester.tapAt(const Offset(220, 40));
      await tester.pumpAndSettle();

      PhraseStore.instance.addSavedPhrase('I use ASL');
      await tester.tap(find.byTooltip('Attach'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Share saved phrase'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('I use ASL'));
      await tester.pumpAndSettle();
      expect(ChatStore.instance.lastMessageText('sara'), 'I use ASL');
    });

    testWidgets('a call summary shows its transcript', (
      WidgetTester tester,
    ) async {
      useTallTestScreen(tester);
      AuthStore.instance.signIn('aaiz@example.com', 'Aaiz');
      ChatStore.instance.addMessage(
        'sara',
        ChatMessage(
          type: messageTypeCallSummary,
          text: 'Video call',
          isMine: true,
          time: DateTime(2026, 5, 4, 11, 30),
          isVideoCall: true,
          callDurationSeconds: 134,
          transcriptLines: ['11:30 You (signs): HELLO'],
        ),
      );
      Contact? sara = ChatStore.instance.findContact('sara');
      await tester.pumpWidget(wrapPage(ChatScreen(contact: sara!)));
      await tester.pumpAndSettle();

      expect(find.text('Video call · 02:14'), findsOneWidget);
      await tester.tap(find.text('View transcript'));
      await tester.pumpAndSettle();
      expect(find.text('Call transcript'), findsOneWidget);
      expect(find.text('11:30 You (signs): HELLO'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
    });
  });

  group('Profile account card', () {
    testWidgets('points at the Connect tab when nobody is signed in', (
      WidgetTester tester,
    ) async {
      useTallTestScreen(tester);
      await tester.pumpWidget(wrapPage(const ProfileScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Sign in on the Connect tab'), findsOneWidget);
      expect(find.text('Sign out'), findsNothing);
    });

    testWidgets('shows the email and signs out after a confirm', (
      WidgetTester tester,
    ) async {
      useTallTestScreen(tester);
      AuthStore.instance.signIn('aaiz@example.com', 'Aaiz');
      await tester.pumpWidget(wrapPage(const ProfileScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Signed in as aaiz@example.com'), findsOneWidget);

      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();
      expect(find.text('Sign out?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(AuthStore.instance.isSignedIn, isTrue);

      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Sign out'));
      await tester.pumpAndSettle();
      expect(AuthStore.instance.isSignedIn, isFalse);
      expect(find.text('Sign in on the Connect tab'), findsOneWidget);
      await clearSnackBars(tester);
    });
  });

  group('Dictionary Send to chat', () {
    testWidgets('asks for sign-in first, then sends a sign card', (
      WidgetTester tester,
    ) async {
      useTallTestScreen(tester);
      await tester.pumpWidget(
        wrapPage(SignDetailScreen(sign: findTestSign('thank_you'))),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Send to chat'));
      await tester.pumpAndSettle();
      expect(find.text('Sign in on the Connect tab first'), findsOneWidget);
      await clearSnackBars(tester);

      AuthStore.instance.signIn('aaiz@example.com', 'Aaiz');
      await tester.tap(find.text('Send to chat'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ayesha'));
      await tester.pumpAndSettle();
      expect(find.text('Sent to Ayesha'), findsOneWidget);
      expect(
        ChatStore.instance.lastMessageText('ayesha'),
        'Sign card: Thank you',
      );
      await clearSnackBars(tester);
    });
  });
}

/// Returns the text form field at this position on the page.
Finder nthField(WidgetTester tester, int index) {
  return find.byType(TextFormField).at(index);
}

/// Returns one sign of the dictionary for a test.
Sign findTestSign(String signId) {
  Sign? sign = findSignById(signId);
  // Every sign id used in these tests is in the dictionary.
  return sign!;
}
