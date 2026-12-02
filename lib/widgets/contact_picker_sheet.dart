// The bottom sheet that asks which contact something should be sent to.
// The Translate page uses it for Share to chat and the Dictionary uses it
// for Send to chat. Sharing needs an account, so the sheet sends the user
// to the Connect tab when nobody is signed in.

import 'package:flutter/material.dart';

import 'package:final_project/data/auth_store.dart';
import 'package:final_project/data/chat_store.dart';
import 'package:final_project/models/contact.dart';
import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/section_label.dart';

/// Asks the user to pick a contact and returns the one they tapped, or
/// null when they close the sheet or are not signed in.
Future<Contact?> showContactPicker(BuildContext context) async {
  if (!AuthStore.instance.isSignedIn) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sign in on the Connect tab first')),
    );
    return null;
  }
  Contact? chosen = await showModalBottomSheet<Contact>(
    context: context,
    backgroundColor: AppColors.surface,
    builder: (BuildContext sheetContext) {
      return const _ContactPickerSheet();
    },
  );
  return chosen;
}

/// The list of contacts inside the picker sheet.
class _ContactPickerSheet extends StatelessWidget {
  const _ContactPickerSheet();

  /// Closes the sheet and hands the contact back to the caller.
  void _pickContact(BuildContext context, Contact contact) {
    Navigator.pop(context, contact);
  }

  /// Builds one row of the contact list.
  Widget _buildContactRow(BuildContext context, Contact contact) {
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
      subtitle: Text(contact.hearingStatus),
      onTap: () => _pickContact(context, contact),
    );
  }

  /// Builds the message shown when there is nobody to send to.
  Widget _buildEmptyState() {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Text(
        'No contacts yet. Add one on the Connect tab.',
        style: TextStyle(color: AppColors.textMuted, fontSize: 14),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Contact> contacts = ChatStore.instance.contacts;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: SectionLabel(text: 'Send to'),
          ),
          if (contacts.isEmpty) _buildEmptyState(),
          if (contacts.isNotEmpty)
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: contacts.length,
                itemBuilder: (BuildContext listContext, int index) {
                  return _buildContactRow(context, contacts[index]);
                },
              ),
            ),
        ],
      ),
    );
  }
}
