// Widget tests for the call screen: the timer, the draft that becomes a
// caption, the in-call chat, the control switches, and the call record and
// transcript that a finished call leaves behind.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:final_project/data/auth_store.dart';
import 'package:final_project/data/chat_store.dart';
import 'package:final_project/models/call_record.dart';
import 'package:final_project/models/chat_message.dart';
import 'package:final_project/models/contact.dart';
import 'package:final_project/screens/connect/call_screen.dart';
import 'package:final_project/screens/connect/chat_screen.dart';

import 'test_helpers.dart';

void main() {
  setUp(clearAllStores);

  /// Returns the contact the call tests use.
  Contact saraContact() {
    Contact? sara = ChatStore.instance.findContact('sara');
    // Sara is one of the four sample contacts, so she is always there.
    return sara!;
  }

  /// Opens a call screen with Sara.
  Future<void> openCall(WidgetTester tester, bool isVideo) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(
      wrapPage(CallScreen(contact: saraContact(), isVideo: isVideo)),
    );
    await tester.pump();
  }

  testWidgets('the video call shows both video placeholders', (
    WidgetTester tester,
  ) async {
    await openCall(tester, true);

    expect(find.text('Video call'), findsOneWidget);
    expect(find.text('Remote video placeholder'), findsOneWidget);
    expect(find.text('My camera'), findsOneWidget);
    expect(find.text('Sara · Simulated connection · 00:00'), findsOneWidget);

    // Three seconds of the call pass, so the timer must move.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Sara · Simulated connection · 00:03'), findsOneWidget);

    await tester.tap(find.text('End call'));
    await tester.pumpAndSettle();
  });

  testWidgets('the voice call hides the video and shows the avatar', (
    WidgetTester tester,
  ) async {
    await openCall(tester, false);

    expect(find.text('Voice call'), findsWidgets);
    expect(find.text('Remote video placeholder'), findsNothing);
    expect(find.text('My camera'), findsNothing);
    expect(find.text('Sara'), findsWidgets);

    await tester.tap(find.text('End call'));
    await tester.pumpAndSettle();
  });

  testWidgets('the draft becomes a caption with Confirm and Share', (
    WidgetTester tester,
  ) async {
    await openCall(tester, true);

    expect(find.text('Mode: Alphabet · Recognizing…'), findsOneWidget);
    expect(find.text('Sara (speech): Hi Alex, how are you?'), findsOneWidget);
    expect(find.text('Sample caption'), findsOneWidget);
    expect(find.text('Demo'), findsOneWidget);

    await tester.tap(find.text('Confirm & Share'));
    await tester.pump();
    expect(find.text('The draft is empty'), findsOneWidget);
    await clearSnackBars(tester);

    await tester.enterText(find.widgetWithText(TextField, 'Draft'), 'HELLO');
    await tester.pumpAndSettle();
    expect(find.text('Mode: Alphabet · Draft ready'), findsOneWidget);

    await tester.tap(find.text('Confirm & Share'));
    await tester.pumpAndSettle();
    expect(find.text('Mode: Alphabet · Sent ✓'), findsOneWidget);
    expect(find.text('You (signs): HELLO'), findsOneWidget);

    await tester.tap(find.text('End call'));
    await tester.pumpAndSettle();
  });

  testWidgets('the controls switch the two cards on and off', (
    WidgetTester tester,
  ) async {
    await openCall(tester, true);

    expect(find.text('Mic On'), findsOneWidget);
    expect(find.text('Video On'), findsOneWidget);
    expect(find.text('Signs: On'), findsOneWidget);
    expect(find.text('Captions: On'), findsOneWidget);

    await tester.tap(find.text('Signs: On'));
    await tester.pumpAndSettle();
    expect(find.text('Signs: Off'), findsOneWidget);
    expect(find.text('My recognition'), findsNothing);

    await tester.tap(find.text('Captions: On'));
    await tester.pumpAndSettle();
    expect(find.text('Captions: Off'), findsOneWidget);
    expect(find.text('Sara · Speech captions'), findsNothing);

    await tester.tap(find.text('Mic On'));
    await tester.pumpAndSettle();
    expect(find.text('Mic Off'), findsOneWidget);

    await tester.tap(find.text('Video On'));
    await tester.pumpAndSettle();
    expect(find.text('Video Off'), findsOneWidget);
    expect(find.text('Camera off'), findsOneWidget);

    await tester.tap(find.text('Flip'));
    await tester.pump();
    expect(find.text('Camera is coming soon'), findsOneWidget);
    await clearSnackBars(tester);

    await tester.tap(find.text('End call'));
    await tester.pumpAndSettle();
  });

  testWidgets('the in-call chat writes into the same chat thread', (
    WidgetTester tester,
  ) async {
    await openCall(tester, true);

    await tester.tap(find.text('Chat during call'));
    await tester.pumpAndSettle();
    expect(find.text('10:17 You: Yes, at the library.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Type a message…'),
      'I can see you',
    );
    await tester.tap(find.byTooltip('Send in call'));
    await tester.pumpAndSettle();
    expect(ChatStore.instance.lastMessageText('sara'), 'I can see you');

    await tester.tap(find.text('End call'));
    await tester.pumpAndSettle();
  });

  testWidgets('ending the call saves a record and a transcript', (
    WidgetTester tester,
  ) async {
    await openCall(tester, true);

    await tester.enterText(find.widgetWithText(TextField, 'Draft'), 'HELLO');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm & Share'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    await tester.tap(find.text('End call'));
    await tester.pumpAndSettle();

    expect(ChatStore.instance.callRecords.length, 1);
    CallRecord record = ChatStore.instance.callRecords[0];
    expect(record.contactId, 'sara');
    expect(record.isVideo, isTrue);
    expect(record.isOutgoing, isTrue);
    expect(record.durationSeconds >= 2, isTrue);

    List<ChatMessage> messages = ChatStore.instance.messagesFor('sara');
    ChatMessage summary = messages[messages.length - 1];
    expect(summary.type, messageTypeCallSummary);
    expect(summary.isVideoCall, isTrue);
    expect(summary.transcriptLines.length, 2);
    expect(
      summary.transcriptLines[0],
      '00:00 Sara (speech): Hi Alex, how are you?',
    );
    expect(summary.transcriptLines[1].contains('You (signs): HELLO'), isTrue);
  });

  testWidgets('the chat call buttons open the call screen', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    AuthStore.instance.signIn('aaiz@example.com', 'Aaiz');
    await tester.pumpWidget(wrapPage(ChatScreen(contact: saraContact())));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Voice call'));
    await tester.pumpAndSettle();
    expect(find.byType(CallScreen), findsOneWidget);
    expect(find.text('Remote video placeholder'), findsNothing);
    await tester.tap(find.text('End call'));
    await tester.pumpAndSettle();

    // The finished call leaves its summary in the chat.
    expect(find.text('View transcript'), findsOneWidget);

    await tester.tap(find.byTooltip('Video call'));
    await tester.pumpAndSettle();
    expect(find.text('Remote video placeholder'), findsOneWidget);
    await tester.tap(find.text('End call'));
    await tester.pumpAndSettle();

    expect(ChatStore.instance.callRecords.length, 2);
  });

  testWidgets('the Calls tab of Connect lists a finished call', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    AuthStore.instance.signIn('aaiz@example.com', 'Aaiz');
    await tester.pumpWidget(wrapPage(ChatScreen(contact: saraContact())));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Video call'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('End call'));
    await tester.pumpAndSettle();

    CallRecord record = ChatStore.instance.callRecords[0];
    expect(record.kindText(), 'Video call');
    expect(record.directionText(), 'Outgoing');
    expect(record.durationSeconds >= 1, isTrue);
    expect(record.lengthText().startsWith('00:0'), isTrue);
  });
}
