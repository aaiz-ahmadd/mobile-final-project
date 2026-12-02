// The one shared copy of the contacts, the chats and the call history.
// All of it is sample data in this build, because there is no server yet,
// and the Connect page labels it as sample data on screen. The Translate
// page and the Dictionary also write into these chats when the user shares
// a message or a sign.

import 'package:final_project/models/call_record.dart';
import 'package:final_project/models/chat_message.dart';
import 'package:final_project/models/contact.dart';

/// Keeps the contacts, their messages and the finished calls.
class ChatStore {
  // The one shared copy of the chats for the whole app.
  static final ChatStore instance = ChatStore._internal();
  ChatStore._internal();

  /// The people the user can chat with.
  final List<Contact> contacts = buildSampleContacts();

  /// The messages of each chat, keyed by contact id, oldest first.
  final Map<String, List<ChatMessage>> messagesByContactId =
      buildSampleMessages();

  /// The finished calls, newest first.
  final List<CallRecord> callRecords = [];

  /// Returns the contact with this id, or null when the id is unknown.
  Contact? findContact(String contactId) {
    for (Contact contact in contacts) {
      if (contact.id == contactId) {
        return contact;
      }
    }
    return null;
  }

  /// Returns the messages of one chat, oldest first. A chat that has no
  /// messages yet gets an empty list, so the screens never see null.
  List<ChatMessage> messagesFor(String contactId) {
    List<ChatMessage>? messages = messagesByContactId[contactId];
    if (messages != null) {
      return messages;
    }
    List<ChatMessage> newMessages = [];
    messagesByContactId[contactId] = newMessages;
    return newMessages;
  }

  /// Adds one message to the end of a chat.
  void addMessage(String contactId, ChatMessage message) {
    messagesFor(contactId).add(message);
  }

  /// Returns the text of the newest message of a chat, or '' when the chat
  /// is still empty. The chat list shows it under the name.
  String lastMessageText(String contactId) {
    List<ChatMessage> messages = messagesFor(contactId);
    if (messages.isEmpty) {
      return '';
    }
    ChatMessage last = messages[messages.length - 1];
    if (last.type == messageTypeAslCard) {
      return 'Sign card: ${last.text}';
    }
    if (last.type == messageTypeCallSummary) {
      return last.callSummaryTitle();
    }
    return last.text;
  }

  /// Returns the time of the newest message, or '' for an empty chat.
  String lastMessageTime(String contactId) {
    List<ChatMessage> messages = messagesFor(contactId);
    if (messages.isEmpty) {
      return '';
    }
    return messages[messages.length - 1].clockTime();
  }

  /// Adds a new contact to the end of the list.
  void addContact(Contact contact) {
    contacts.add(contact);
  }

  /// Tells whether a contact with this email already exists.
  bool hasContactWithEmail(String email) {
    String wanted = email.trim().toLowerCase();
    for (Contact contact in contacts) {
      if (contact.email.toLowerCase() == wanted) {
        return true;
      }
    }
    return false;
  }

  /// Saves one finished call at the top of the call history.
  void addCallRecord(CallRecord record) {
    callRecords.insert(0, record);
  }

  /// Puts the contacts, the messages and the calls back to the sample data
  /// they start with. The tests call this in setUp.
  void clearAll() {
    contacts.clear();
    for (Contact contact in buildSampleContacts()) {
      contacts.add(contact);
    }
    messagesByContactId.clear();
    Map<String, List<ChatMessage>> sampleMessages = buildSampleMessages();
    for (String contactId in sampleMessages.keys) {
      List<ChatMessage>? messages = sampleMessages[contactId];
      if (messages != null) {
        messagesByContactId[contactId] = messages;
      }
    }
    callRecords.clear();
  }
}

/// Builds the four sample contacts of our storyboard.
List<Contact> buildSampleContacts() {
  return [
    const Contact(
      id: 'sara',
      name: 'Sara',
      email: 'sara@example.com',
      hearingStatus: 'Hearing',
      statusLine: 'Online',
    ),
    const Contact(
      id: 'ayesha',
      name: 'Ayesha',
      email: 'ayesha@example.com',
      hearingStatus: 'Deaf',
      statusLine: 'Last seen 10:20',
    ),
    const Contact(
      id: 'hamza',
      name: 'Hamza',
      email: 'hamza@example.com',
      hearingStatus: 'Hard of hearing',
      statusLine: 'Online',
    ),
    const Contact(
      id: 'maryam',
      name: 'Maryam',
      email: 'maryam@example.com',
      hearingStatus: 'Deaf',
      statusLine: 'Last seen 09:40',
    ),
  ];
}

/// Builds the sample messages. Only the chat with Sara starts with the two
/// lines from our storyboard, so the other chats show their empty state.
Map<String, List<ChatMessage>> buildSampleMessages() {
  return {
    'sara': [
      ChatMessage(
        type: messageTypeText,
        text: 'Shall we meet tomorrow?',
        isMine: false,
        time: DateTime(2026, 5, 4, 10, 15),
      ),
      ChatMessage(
        type: messageTypeText,
        text: 'Yes, at the library.',
        isMine: true,
        time: DateTime(2026, 5, 4, 10, 17),
      ),
    ],
    'ayesha': [],
    'hamza': [],
    'maryam': [],
  };
}
