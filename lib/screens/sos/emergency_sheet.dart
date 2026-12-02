// The bottom sheet that opens from the red Emergency button on the SOS page.
// It holds the two Pakistan emergency numbers and the button that would text
// the emergency contact from the Profile page. Calling and texting need a
// package we are not allowed to add yet, so both show a short message.

import 'package:flutter/material.dart';

import 'package:final_project/data/profile_store.dart';
import 'package:final_project/models/user_profile.dart';
import 'package:final_project/screens/profile/profile_screen.dart';
import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/outlined_action_button.dart';
import 'package:final_project/widgets/primary_button.dart';
import 'package:final_project/widgets/section_label.dart';

/// The message that will be sent to the emergency contact later.
const String emergencyTextPreview = 'I am deaf and need help.';

/// Opens the emergency bottom sheet and waits until it is closed, so the
/// SOS page can refresh the ID badge afterwards.
Future<void> showEmergencySheet(BuildContext context) async {
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    builder: (BuildContext sheetContext) {
      return const EmergencySheet();
    },
  );
}

/// The content of the emergency bottom sheet.
class EmergencySheet extends StatefulWidget {
  const EmergencySheet({super.key});

  @override
  State<EmergencySheet> createState() => _EmergencySheetState();
}

/// Redraws the sheet after the user adds a contact on the Profile page.
class _EmergencySheetState extends State<EmergencySheet> {
  /// Shows one short message at the bottom of the screen.
  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  /// Opens the Profile page, where the emergency contact is set, and then
  /// rebuilds this sheet so a new contact appears straight away.
  Future<void> _openProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (BuildContext routeContext) {
          return const ProfileScreen();
        },
      ),
    );
    if (!mounted) {
      return;
    }
    setState(() {});
  }

  /// Builds one big emergency call button.
  Widget _buildCallButton(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () => _showMessage('Calling is coming soon'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.danger,
            foregroundColor: Colors.white,
            elevation: 0,
            minimumSize: const Size(0, 56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          icon: const Icon(Icons.call),
          label: Text(label),
        ),
      ),
    );
  }

  /// Builds the part that texts the emergency contact from the Profile page.
  Widget _buildContactSection() {
    UserProfile profile = ProfileStore.instance.currentProfile;
    if (profile.emergencyContactPhone.isEmpty) {
      return _buildNoContactSection();
    }
    return _buildTextContactSection(profile);
  }

  /// Builds the section shown when the Profile page has a contact phone.
  Widget _buildTextContactSection(UserProfile profile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: OutlinedActionButton(
            label: _textContactLabel(profile),
            icon: Icons.sms_outlined,
            onPressed: () => _showMessage('Texting is coming soon'),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Message: "$emergencyTextPreview"',
          style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
        ),
      ],
    );
  }

  /// Returns the button text, for example "Text Ali (+923001234567)".
  String _textContactLabel(UserProfile profile) {
    String name = profile.emergencyContactName;
    if (name.isEmpty) {
      // The Profile form asks for a name with a phone, but an older saved
      // profile can still have an empty name.
      name = 'emergency contact';
    }
    return 'Text $name (${profile.emergencyContactPhone})';
  }

  /// Builds the section shown when no emergency contact is saved yet.
  Widget _buildNoContactSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'No emergency contact yet',
          style: TextStyle(color: AppColors.textMuted, fontSize: 14),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: PrimaryButton(
            label: 'Open Profile',
            icon: Icons.person_outline,
            onPressed: _openProfile,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionLabel(text: 'Emergency'),
            const SizedBox(height: 4),
            const Text(
              'Pakistan emergency numbers.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
            const SizedBox(height: 12),
            _buildCallButton('Call 1122 (Rescue)'),
            _buildCallButton('Call 15 (Police)'),
            const SizedBox(height: 4),
            const SectionLabel(text: 'Text emergency contact'),
            const SizedBox(height: 10),
            _buildContactSection(),
          ],
        ),
      ),
    );
  }
}
