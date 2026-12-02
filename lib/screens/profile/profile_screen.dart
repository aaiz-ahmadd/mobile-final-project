// The Profile page: the summary card, the form with the name, hearing
// status, ID badge text and emergency contact, the speech settings, the
// developer switch and the About card. Saving writes the values into
// ProfileStore, which keeps them while the app is open.

import 'package:flutter/material.dart';

import 'package:final_project/data/auth_store.dart';
import 'package:final_project/data/profile_store.dart';
import 'package:final_project/data/team_data.dart';
import 'package:final_project/models/user_profile.dart';
import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/app_card.dart';
import 'package:final_project/widgets/asl_header.dart';
import 'package:final_project/widgets/outlined_action_button.dart';
import 'package:final_project/widgets/primary_button.dart';
import 'package:final_project/widgets/section_label.dart';
import 'package:final_project/widgets/tag_pill.dart';

/// The Profile page of ASL Coms.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

/// Holds the text fields and the chosen values of the profile form.
class _ProfileScreenState extends State<ProfileScreen> {
  /// The key that lets the Save button run every field validator.
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  /// The text the user types in each of the four text fields.
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _badgeController = TextEditingController();
  final TextEditingController _contactNameController = TextEditingController();
  final TextEditingController _contactPhoneController = TextEditingController();

  /// The badge text as it is being typed, used by the live preview.
  String _badgeText = '';

  /// The answer chosen in the hearing status dropdown.
  String _hearingStatus = 'Deaf';

  /// The language chosen in the speech dropdown.
  String _speechLanguage = 'English (en-US)';

  /// The position of the speech rate slider.
  double _speechRate = 0.5;

  /// Whether developer mode is switched on.
  bool _developerMode = false;

  @override
  void initState() {
    super.initState();
    _loadProfileIntoForm();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _badgeController.dispose();
    _contactNameController.dispose();
    _contactPhoneController.dispose();
    super.dispose();
  }

  /// Fills the form with the profile that is currently saved.
  void _loadProfileIntoForm() {
    UserProfile profile = ProfileStore.instance.currentProfile;
    _nameController.text = profile.name;
    _badgeController.text = profile.badgeText;
    _contactNameController.text = profile.emergencyContactName;
    _contactPhoneController.text = profile.emergencyContactPhone;
    _badgeText = profile.badgeText;
    _hearingStatus = profile.hearingStatus;
    _speechLanguage = profile.speechLanguage;
    _speechRate = profile.speechRate;
    _developerMode = profile.developerMode;
  }

  /// Keeps the badge preview in step with the badge text field.
  void _onBadgeTextChanged(String text) {
    setState(() {
      _badgeText = text;
    });
  }

  /// Stores the hearing status. The dropdown hands us a nullable value.
  void _onHearingStatusChanged(String? status) {
    if (status == null) {
      return;
    }
    setState(() {
      _hearingStatus = status;
    });
  }

  /// Stores the speech language.
  void _onSpeechLanguageChanged(String? language) {
    if (language == null) {
      return;
    }
    setState(() {
      _speechLanguage = language;
    });
  }

  /// Stores the new position of the speech rate slider.
  void _onSpeechRateChanged(double rate) {
    setState(() {
      _speechRate = rate;
    });
  }

  /// Stores the new position of the developer mode switch.
  void _onDeveloperModeChanged(bool isOn) {
    setState(() {
      _developerMode = isOn;
    });
  }

  /// Checks the name field: it is required and needs two characters.
  String? _validateName(String? value) {
    String name = '';
    if (value != null) {
      name = value.trim();
    }
    if (name.isEmpty) {
      return 'Please enter your name.';
    }
    if (name.length < 2) {
      return 'Your name needs at least 2 characters.';
    }
    return null;
  }

  /// Checks the badge text: it is required and at most 80 characters.
  String? _validateBadgeText(String? value) {
    String text = '';
    if (value != null) {
      text = value.trim();
    }
    if (text.isEmpty) {
      return 'Please enter the badge text.';
    }
    if (text.length > 80) {
      return 'Please keep the badge text under 80 characters.';
    }
    return null;
  }

  /// Checks the contact name: only required once a phone number is given.
  String? _validateContactName(String? value) {
    String contactName = '';
    if (value != null) {
      contactName = value.trim();
    }
    String phone = _contactPhoneController.text.trim();
    if (phone.isNotEmpty && contactName.isEmpty) {
      return 'Please add the name of this contact.';
    }
    return null;
  }

  /// Checks the contact phone, which may be left empty.
  String? _validateContactPhone(String? value) {
    String phone = '';
    if (value != null) {
      phone = value.trim();
    }
    if (phone.isEmpty) {
      return null;
    }
    // The pattern allows one optional + at the start, then 10 to 13
    // digits, which covers both 03001234567 and +923001234567.
    RegExp phonePattern = RegExp(r'^\+?[0-9]{10,13}$');
    if (!phonePattern.hasMatch(phone)) {
      return 'Enter 10 to 13 digits, with an optional + in front.';
    }
    return null;
  }

  /// Validates the form and saves the profile when everything is correct.
  void _saveProfile() {
    FormState? formState = _formKey.currentState;
    if (formState == null) {
      return;
    }
    if (!formState.validate()) {
      // The wrong fields now show their own red message.
      return;
    }
    UserProfile profile = UserProfile(
      name: _nameController.text.trim(),
      hearingStatus: _hearingStatus,
      badgeText: _badgeController.text.trim(),
      emergencyContactName: _contactNameController.text.trim(),
      emergencyContactPhone: _contactPhoneController.text.trim(),
      speechLanguage: _speechLanguage,
      speechRate: _speechRate,
      developerMode: _developerMode,
    );
    ProfileStore.instance.saveProfile(profile);
    // The summary card at the top reads the store, so it refreshes here.
    setState(() {});
    _showMessage('Profile saved');
  }

  /// Asks the user before throwing their profile away.
  void _confirmReset() {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Reset profile?'),
          content: const Text(
            'This puts every field back to its default value.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _resetProfile();
              },
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );
  }

  /// Puts the store and the form back to the default values.
  void _resetProfile() {
    ProfileStore.instance.resetToDefaults();
    setState(() {
      _loadProfileIntoForm();
    });
    _showMessage('Profile reset');
  }

  /// Shows one short message at the bottom of the screen.
  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  /// Returns up to two initials for the avatar, or '?' when there is no name.
  String _initialsFromName(String name) {
    String trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      return '?';
    }
    List<String> parts = trimmedName.split(' ');
    String initials = '';
    for (String part in parts) {
      if (part.isNotEmpty && initials.length < 2) {
        initials = initials + part[0].toUpperCase();
      }
    }
    return initials;
  }

  /// Returns the name for the summary card, or a hint when it is empty.
  String _summaryName(String name) {
    if (name.trim().isEmpty) {
      return 'Your name';
    }
    return name;
  }

  /// Turns the slider value into a word the user understands.
  String _speechRateLabel(double rate) {
    if (rate < 0.45) {
      return 'Slow';
    }
    if (rate <= 0.7) {
      return 'Normal';
    }
    return 'Fast';
  }

  /// Builds the menu entries of a dropdown from a list of texts.
  List<DropdownMenuItem<String>> _buildMenuItems(List<String> options) {
    List<DropdownMenuItem<String>> items = [];
    for (String option in options) {
      items.add(DropdownMenuItem<String>(value: option, child: Text(option)));
    }
    return items;
  }

  /// Builds one labelled dropdown inside a bordered box.
  Widget _buildDropdownField(
    String title,
    String value,
    List<String> options,
    ValueChanged<String?> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(text: title),
        const SizedBox(height: 6),
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border),
          ),
          child: DropdownButton<String>(
            value: value,
            onChanged: onChanged,
            items: _buildMenuItems(options),
            isExpanded: true,
            underline: const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }

  /// Builds the card at the top with the avatar, the name and the status.
  Widget _buildSummaryCard() {
    UserProfile profile = ProfileStore.instance.currentProfile;
    return AppCard(
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: AppColors.primaryDark,
            child: Text(
              _initialsFromName(profile.name),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _summaryName(profile.name),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                TagPill(text: profile.hearingStatus),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the red card that previews the ID badge as the user types.
  Widget _buildBadgePreview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel(text: 'Shown on the SOS page'),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.danger,
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(16),
          child: Text(
            _badgeText,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  /// Builds the form with the name, the badge text and the contact.
  Widget _buildFormCard() {
    return AppCard(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionLabel(text: 'Name'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _nameController,
              validator: _validateName,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(hintText: 'Your full name'),
            ),
            const SizedBox(height: 12),
            _buildDropdownField(
              'Hearing status',
              _hearingStatus,
              hearingStatusOptions,
              _onHearingStatusChanged,
            ),
            const SizedBox(height: 12),
            const SectionLabel(text: 'ID badge text'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _badgeController,
              validator: _validateBadgeText,
              onChanged: _onBadgeTextChanged,
              maxLines: 3,
              maxLength: 80,
              decoration: const InputDecoration(
                hintText: 'What hearing people should read',
              ),
            ),
            const SizedBox(height: 4),
            _buildBadgePreview(),
            const SizedBox(height: 12),
            const SectionLabel(text: 'Emergency contact name'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _contactNameController,
              validator: _validateContactName,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(hintText: 'Optional'),
            ),
            const SizedBox(height: 12),
            const SectionLabel(text: 'Emergency contact phone'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _contactPhoneController,
              validator: _validateContactPhone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(hintText: 'Optional'),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the speech language dropdown and the speech rate slider.
  Widget _buildSpeechCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDropdownField(
            'Speech language',
            _speechLanguage,
            speechLanguageOptions,
            _onSpeechLanguageChanged,
          ),
          const SizedBox(height: 12),
          SectionLabel(text: 'Speech rate: ${_speechRateLabel(_speechRate)}'),
          Slider(
            value: _speechRate,
            min: minimumSpeechRate,
            max: maximumSpeechRate,
            divisions: 15,
            label: _speechRateLabel(_speechRate),
            onChanged: _onSpeechRateChanged,
          ),
          const Text(
            'Used by text-to-speech in a later version.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
        ],
      ),
    );
  }

  /// Builds the developer mode switch.
  Widget _buildDeveloperCard() {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: SwitchListTile(
        value: _developerMode,
        onChanged: _onDeveloperModeChanged,
        title: const Text('Developer mode'),
        subtitle: const Text(
          'Shows model confidence on camera screens (later)',
        ),
      ),
    );
  }

  /// Builds the Save and Reset buttons.
  Widget _buildSaveButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: PrimaryButton(label: 'Save profile', onPressed: _saveProfile),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedActionButton(
            label: 'Reset to defaults',
            onPressed: _confirmReset,
          ),
        ),
      ],
    );
  }

  /// Builds the account row: who is signed in on the Connect tab, with a
  /// Sign out button, or a line that points at the Connect tab.
  Widget _buildAccountCard() {
    if (!AuthStore.instance.isSignedIn) {
      return AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: const ListTile(
          leading: Icon(Icons.lock_outline),
          title: Text('Sign in on the Connect tab'),
          subtitle: Text('Chat and calls need an account.'),
        ),
      );
    }
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text('Signed in as ${AuthStore.instance.email}'),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedActionButton(
                label: 'Sign out',
                icon: Icons.logout,
                onPressed: _confirmSignOut,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Asks the user to confirm before signing out.
  void _confirmSignOut() {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Sign out?'),
          content: const Text('You can sign in again on the Connect tab.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => _signOut(dialogContext),
              child: const Text('Sign out'),
            ),
          ],
        );
      },
    );
  }

  /// Closes the dialog and signs the user out.
  void _signOut(BuildContext dialogContext) {
    Navigator.pop(dialogContext);
    AuthStore.instance.signOut();
    // The card reads the store, so an empty setState redraws it.
    setState(() {});
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Signed out')));
  }

  /// Builds one team member row, with a divider under all but the last.
  Widget _buildTeamRow(int index) {
    TeamMember member = teamMembers[index];
    bool isLast = index == teamMembers.length - 1;
    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(
            backgroundColor: AppColors.primaryLight,
            child: Text(
              _initialsFromName(member.name),
              style: const TextStyle(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          title: Text(member.name),
          subtitle: Text(member.rollNumber),
        ),
        if (!isLast) const Divider(height: 1),
      ],
    );
  }

  /// Builds the About card with the version and the team credits.
  Widget _buildAboutCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel(text: 'About'),
          const SizedBox(height: 8),
          const Text(
            'ASL Coms',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text(
            'Version 1.0.0 (frontend preview)',
            style: TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 8),
          const Text(
            'We remove everyday communication barriers for deaf and hard '
            'of hearing people.',
            style: TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 12),
          const SectionLabel(text: 'Group 18'),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: teamMembers.length,
            itemBuilder: (BuildContext context, int index) {
              return _buildTeamRow(index);
            },
          ),
        ],
      ),
    );
  }

  /// Builds the scrolling body under the page header.
  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSummaryCard(),
          const SizedBox(height: 12),
          _buildFormCard(),
          const SizedBox(height: 12),
          _buildSpeechCard(),
          const SizedBox(height: 12),
          _buildDeveloperCard(),
          const SizedBox(height: 12),
          _buildSaveButtons(),
          const SizedBox(height: 12),
          _buildAccountCard(),
          const SizedBox(height: 12),
          _buildAboutCard(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // This page is pushed on top of the shell, so it shows a back
          // button and hides the Profile button we arrived from.
          const AslHeader(
            title: 'Profile',
            pageKey: 'profile',
            showBackButton: true,
            showProfileButton: false,
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }
}
