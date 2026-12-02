// The Connect page of a signed-in user: the search box, the Chats and
// Calls tabs and the button that adds a contact. The contacts and the
// messages are sample data kept on this phone, which the page says in its
// Sample data caption.

import 'package:flutter/material.dart';

import 'package:final_project/data/chat_store.dart';
import 'package:final_project/models/call_record.dart';
import 'package:final_project/models/contact.dart';
import 'package:final_project/screens/connect/chat_screen.dart';
import 'package:final_project/screens/connect/login_screen.dart';
import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/asl_header.dart';
import 'package:final_project/widgets/tag_pill.dart';

/// The hearing status we give a contact the user adds by email, because
/// there is no server that could tell us the real one.
const String unknownHearingStatus = 'Unknown';

/// The Communication Hub page.
class ConnectHomeScreen extends StatefulWidget {
  const ConnectHomeScreen({super.key, required this.onProfileClosed});

  /// Called after the Profile page is closed, because the Sign out button
  /// lives there and the Connect tab has to go back to the sign-in form.
  final VoidCallback onProfileClosed;

  @override
  State<ConnectHomeScreen> createState() => _ConnectHomeScreenState();
}

// SingleTickerProviderStateMixin is required by Flutter for a
// TabController, because the tab indicator is an animation that needs a
// ticker. The controller is used so the page can rebuild when the tab
// changes and show fresh messages and calls.
class _ConnectHomeScreenState extends State<ConnectHomeScreen>
    with SingleTickerProviderStateMixin {
  /// The controller behind the Chats and Calls tabs.
  late TabController _tabController;

  /// Holds the text of the search box.
  final TextEditingController _searchController = TextEditingController();

  /// Holds the email typed in the Add contact dialog.
  final TextEditingController _addEmailController = TextEditingController();

  /// Checks the email field of the Add contact dialog.
  final GlobalKey<FormState> _addContactFormKey = GlobalKey<FormState>();

  /// The current search text.
  String _searchText = '';

  @override
  void initState() {
    super.initState();
    // late is used here, because the controller needs this state object.
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_onTabChanged);
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    _searchController.dispose();
    _addEmailController.dispose();
    super.dispose();
  }

  /// Rebuilds the page when the other tab opens, so it reads fresh data.
  void _onTabChanged() {
    setState(() {});
  }

  /// Keeps the search text and filters the contact list.
  void _onSearchChanged(String text) {
    setState(() {
      _searchText = text;
    });
  }

  /// Shows one short message at the bottom of the screen.
  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  /// Returns the contacts whose name or email matches the search text.
  List<Contact> _filteredContacts() {
    List<Contact> results = [];
    String query = _searchText.trim().toLowerCase();
    for (Contact contact in ChatStore.instance.contacts) {
      bool matchesName = contact.name.toLowerCase().contains(query);
      bool matchesEmail = contact.email.toLowerCase().contains(query);
      if (matchesName || matchesEmail) {
        results.add(contact);
      }
    }
    return results;
  }

  /// Opens the chat of one contact and refreshes the list afterwards.
  Future<void> _openChat(Contact contact) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (BuildContext routeContext) {
          return ChatScreen(contact: contact);
        },
      ),
    );
    if (!mounted) {
      return;
    }
    // The chat may have new messages or a new call, so both lists are
    // drawn again.
    setState(() {});
  }

  /// Opens the dialog that adds a contact by email.
  void _openAddContactDialog() {
    _addEmailController.clear();
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Add contact'),
          content: Form(
            key: _addContactFormKey,
            child: TextFormField(
              controller: _addEmailController,
              validator: validateEmail,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                hintText: 'friend@example.com',
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => _addContact(dialogContext),
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  /// Adds the contact when the email is valid and new.
  void _addContact(BuildContext dialogContext) {
    FormState? form = _addContactFormKey.currentState;
    if (form == null) {
      return;
    }
    // The form exists here, so its field can be validated.
    if (!form.validate()) {
      return;
    }
    String email = _addEmailController.text.trim();
    if (ChatStore.instance.hasContactWithEmail(email)) {
      Navigator.pop(dialogContext);
      _showMessage('That contact is already in your list');
      return;
    }
    String name = nameFromEmail(email);
    ChatStore.instance.addContact(
      Contact(
        id: email.toLowerCase(),
        name: name,
        email: email,
        hearingStatus: unknownHearingStatus,
        statusLine: 'Added on this phone',
      ),
    );
    Navigator.pop(dialogContext);
    setState(() {});
    _showMessage('$name added');
  }

  /// Builds the search box above the tabs.
  Widget _buildSearchBox() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: TextField(
        controller: _searchController,
        onChanged: _onSearchChanged,
        decoration: const InputDecoration(
          hintText: 'Search a contact…',
          prefixIcon: Icon(Icons.search, color: AppColors.textMuted),
        ),
      ),
    );
  }

  /// Builds the caption that says the contacts are only sample data.
  Widget _buildSampleDataBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Row(
        children: [
          const TagPill(text: 'Sample data'),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'These four contacts are examples for our demo.',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the two tab titles.
  Widget _buildTabBar() {
    return Container(
      color: AppColors.surface,
      child: TabBar(
        controller: _tabController,
        labelColor: AppColors.primaryDark,
        unselectedLabelColor: AppColors.textMuted,
        indicatorColor: AppColors.primary,
        tabs: const [
          Tab(text: 'Chats'),
          Tab(text: 'Calls'),
        ],
      ),
    );
  }

  /// Builds one row of the chat list.
  Widget _buildChatRow(Contact contact) {
    String lastMessage = ChatStore.instance.lastMessageText(contact.id);
    if (lastMessage.isEmpty) {
      lastMessage = 'No messages yet';
    }
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: AppColors.primaryLight,
        child: Text(
          contact.initials(),
          style: const TextStyle(
            color: AppColors.primaryDark,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      title: Text(contact.name),
      subtitle: Text(lastMessage, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: _buildChatRowTrailing(contact),
      onTap: () => _openChat(contact),
    );
  }

  /// Builds the time and the hearing status at the end of a chat row. The
  /// FittedBox shrinks both of them together when the phone is set to a
  /// very large text size, because a list tile gives its trailing widget
  /// only as much height as the row itself.
  Widget _buildChatRowTrailing(Contact contact) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            ChatStore.instance.lastMessageTime(contact.id),
            style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
          ),
          const SizedBox(height: 4),
          TagPill(text: contact.hearingStatus),
        ],
      ),
    );
  }

  /// Builds the Chats tab.
  Widget _buildChatsTab() {
    List<Contact> contacts = _filteredContacts();
    if (contacts.isEmpty) {
      return _buildEmptyState('No contact matches your search.');
    }
    return ListView.separated(
      itemCount: contacts.length,
      separatorBuilder: (BuildContext listContext, int index) {
        return const Divider(height: 1);
      },
      itemBuilder: (BuildContext listContext, int index) {
        return _buildChatRow(contacts[index]);
      },
    );
  }

  /// Builds one row of the call history.
  Widget _buildCallRow(CallRecord record) {
    Contact? contact = ChatStore.instance.findContact(record.contactId);
    String name = record.contactId;
    if (contact != null) {
      // The contact is still in the list, so their name is shown.
      name = contact.name;
    }
    return ListTile(
      leading: Icon(_callIcon(record), color: AppColors.primary),
      title: Text('$name · ${record.kindText()}'),
      subtitle: Text(
        '${record.directionText()} · ${record.lengthText()} · '
        '${record.clockTime()}',
      ),
    );
  }

  /// Returns the icon of one call history row.
  IconData _callIcon(CallRecord record) {
    if (record.isVideo) {
      return Icons.videocam_outlined;
    }
    return Icons.call_outlined;
  }

  /// Builds the Calls tab.
  Widget _buildCallsTab() {
    List<CallRecord> records = ChatStore.instance.callRecords;
    if (records.isEmpty) {
      return _buildEmptyState('No calls yet. Open a chat to call somebody.');
    }
    return ListView.separated(
      itemCount: records.length,
      separatorBuilder: (BuildContext listContext, int index) {
        return const Divider(height: 1);
      },
      itemBuilder: (BuildContext listContext, int index) {
        return _buildCallRow(records[index]);
      },
    );
  }

  /// Builds the message shown when a list is empty.
  Widget _buildEmptyState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          AslHeader(
            title: 'Communication Hub',
            pageKey: 'connect',
            onProfileClosed: widget.onProfileClosed,
          ),
          _buildSearchBox(),
          _buildSampleDataBar(),
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [_buildChatsTab(), _buildCallsTab()],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddContactDialog,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        tooltip: 'Add contact',
        child: const Icon(Icons.person_add_alt),
      ),
    );
  }
}
