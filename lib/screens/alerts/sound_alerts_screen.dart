// The Alerts tab: the listening switch, the level meter, the six sound
// switches, the alert style settings, the Test alert button and the log of
// recent alerts. Nothing listens to the microphone yet, so the page says
// so with a Preview tag and the meter stays flat instead of faking levels.

import 'package:flutter/material.dart';

import 'package:final_project/data/alert_store.dart';
import 'package:final_project/data/sound_categories.dart';
import 'package:final_project/models/sound_event.dart';
import 'package:final_project/screens/alerts/alert_overlay_screen.dart';
import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/app_card.dart';
import 'package:final_project/widgets/asl_header.dart';
import 'package:final_project/widgets/outlined_action_button.dart';
import 'package:final_project/widgets/section_label.dart';
import 'package:final_project/widgets/sound_meter.dart';
import 'package:final_project/widgets/tag_pill.dart';

/// The flat levels the meter shows while nothing is listening. They are
/// all the same, because a moving bar would pretend to hear something.
const List<double> restingSoundLevels = [
  0.05,
  0.05,
  0.05,
  0.05,
  0.05,
  0.05,
  0.05,
  0.05,
  0.05,
  0.05,
  0.05,
  0.05,
  0.05,
  0.05,
  0.05,
  0.05,
  0.05,
  0.05,
  0.05,
  0.05,
];

/// The Sound Alerts page.
class SoundAlertsScreen extends StatefulWidget {
  const SoundAlertsScreen({super.key});

  @override
  State<SoundAlertsScreen> createState() => _SoundAlertsScreenState();
}

/// Holds which test sound is chosen and redraws the page after a change.
class _SoundAlertsScreenState extends State<SoundAlertsScreen> {
  /// Which category the Test alert button will show.
  String _testCategoryId = soundCategories[0].id;

  /// Switches listening on and off.
  void _toggleListening() {
    setState(() {
      AlertStore.instance.isListening = !AlertStore.instance.isListening;
    });
  }

  /// Switches one sound category on or off.
  void _onCategoryToggled(String categoryId, bool isEnabled) {
    setState(() {
      AlertStore.instance.setCategoryEnabled(categoryId, isEnabled);
    });
  }

  /// Keeps the vibration strength the slider was moved to.
  void _onVibrationChanged(double strength) {
    setState(() {
      AlertStore.instance.vibrationStrength = strength;
    });
  }

  /// Keeps the flash speed the slider was moved to.
  void _onFlashSpeedChanged(double speed) {
    setState(() {
      AlertStore.instance.flashSpeed = speed;
    });
  }

  /// Switches the screen flash on and off.
  void _onScreenFlashToggled(bool isOn) {
    setState(() {
      AlertStore.instance.screenFlashOn = isOn;
    });
  }

  /// Switches the category of the Test alert menu.
  void _onTestCategoryChanged(String? categoryId) {
    if (categoryId == null) {
      return;
    }
    setState(() {
      _testCategoryId = categoryId;
    });
  }

  /// Opens the flashing alert page, then refreshes the log underneath.
  Future<void> _openTestAlert() async {
    SoundCategory? category = findSoundCategory(_testCategoryId);
    if (category == null) {
      return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (BuildContext routeContext) {
          // category is not null here, because of the check above.
          return AlertOverlayScreen(category: category);
        },
      ),
    );
    if (!mounted) {
      return;
    }
    // The alert page added a line to the log, so the list is redrawn.
    setState(() {});
  }

  /// Asks the user to confirm before the log is emptied.
  void _confirmClearLog() {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Clear the log?'),
          content: const Text('This removes every sound from the list.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => _clearLog(dialogContext),
              child: const Text('Clear'),
            ),
          ],
        );
      },
    );
  }

  /// Closes the dialog and empties the log.
  void _clearLog(BuildContext dialogContext) {
    Navigator.pop(dialogContext);
    AlertStore.instance.clearLog();
    // The list reads the store, so an empty setState redraws it.
    setState(() {});
  }

  /// Returns the status line under the listening button.
  String _listeningStatus() {
    if (AlertStore.instance.isListening) {
      return 'Listening…';
    }
    return 'Not listening';
  }

  /// Returns the text of the listening button.
  String _listeningButtonLabel() {
    if (AlertStore.instance.isListening) {
      return 'Stop listening';
    }
    return 'Start listening';
  }

  /// Builds the big listening button and its Preview tag.
  Widget _buildListeningCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: SectionLabel(text: 'Sound detection')),
              const TagPill(text: 'Preview'),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _toggleListening,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                minimumSize: const Size(0, 64),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              icon: const Icon(Icons.hearing),
              label: Text(_listeningButtonLabel()),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _listeningStatus(),
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Microphone detection comes in a later version.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }

  /// Builds the level meter card.
  Widget _buildMeterCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel(text: 'Sound level'),
          const SizedBox(height: 10),
          const SoundMeter(levels: restingSoundLevels),
          const SizedBox(height: 8),
          const Text(
            'Live level appears when sound detection is added.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }

  /// Builds one switch row of the category list.
  Widget _buildCategorySwitch(SoundCategory category) {
    return SwitchListTile(
      value: AlertStore.instance.isCategoryEnabled(category.id),
      onChanged: (bool isEnabled) => _onCategoryToggled(category.id, isEnabled),
      title: Text(category.label),
      secondary: Icon(category.icon, color: category.color),
      contentPadding: EdgeInsets.zero,
    );
  }

  /// Builds the card with one switch per sound category.
  Widget _buildCategoriesCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel(text: 'Sounds to watch'),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: soundCategories.length,
            itemBuilder: (BuildContext listContext, int index) {
              return _buildCategorySwitch(soundCategories[index]);
            },
          ),
        ],
      ),
    );
  }

  /// Builds one labelled slider of the alert style card.
  Widget _buildSliderRow(
    String title,
    String valueLabel,
    double value,
    void Function(double) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              valueLabel,
              style: const TextStyle(
                color: AppColors.primaryDark,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        Slider(value: value, onChanged: onChanged),
      ],
    );
  }

  /// Builds the alert style card with the sliders and the two switches.
  Widget _buildAlertStyleCard() {
    AlertStore store = AlertStore.instance;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel(text: 'Alert style'),
          const SizedBox(height: 6),
          _buildSliderRow(
            'Vibration strength',
            vibrationStrengthLabel(store.vibrationStrength),
            store.vibrationStrength,
            _onVibrationChanged,
          ),
          _buildSliderRow(
            'Flash speed',
            flashSpeedLabel(store.flashSpeed),
            store.flashSpeed,
            _onFlashSpeedChanged,
          ),
          SwitchListTile(
            value: store.screenFlashOn,
            onChanged: _onScreenFlashToggled,
            title: const Text('Screen flash'),
            contentPadding: EdgeInsets.zero,
          ),
          // onChanged is null, which greys the switch out. The torch needs
          // a package we are not allowed to add yet.
          const SwitchListTile(
            value: false,
            onChanged: null,
            title: Text('Flashlight'),
            subtitle: Text('Comes with the sound detection update'),
            contentPadding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  /// Builds the menu entries of the Test alert dropdown.
  List<DropdownMenuItem<String>> _buildTestCategoryItems() {
    List<DropdownMenuItem<String>> items = [];
    for (SoundCategory category in soundCategories) {
      items.add(
        DropdownMenuItem<String>(
          value: category.id,
          child: Text(category.label),
        ),
      );
    }
    return items;
  }

  /// Builds the Test alert card.
  Widget _buildTestAlertCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel(text: 'Test alert'),
          const SizedBox(height: 4),
          const Text(
            'See and feel what an alert looks like before you need it.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: 10),
          Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: DropdownButton<String>(
              value: _testCategoryId,
              onChanged: _onTestCategoryChanged,
              items: _buildTestCategoryItems(),
              isExpanded: true,
              underline: const SizedBox.shrink(),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedActionButton(
              label: 'Test alert',
              icon: Icons.notifications_active_outlined,
              onPressed: _openTestAlert,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds one line of the recent sounds log.
  Widget _buildLogRow(SoundEvent event) {
    SoundCategory? category = findSoundCategory(event.categoryId);
    IconData icon = Icons.volume_up_outlined;
    Color color = AppColors.textMuted;
    if (category != null) {
      // The category is known, so its own icon and color are used.
      icon = category.icon;
      color = category.color;
    }
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: color),
      title: Text(soundCategoryLabel(event.categoryId)),
      subtitle: Text(event.clockTime()),
      trailing: _buildLogTag(event),
    );
  }

  /// Builds the small tag that says a line came from a test alert.
  Widget _buildLogTag(SoundEvent event) {
    if (event.isTest) {
      return const TagPill(text: 'Test');
    }
    return const TagPill(text: 'Sound');
  }

  /// Builds the recent sounds log card.
  Widget _buildLogCard() {
    List<SoundEvent> events = AlertStore.instance.recentEvents;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel(text: 'Recent sounds'),
          const SizedBox(height: 4),
          if (events.isEmpty)
            const Text(
              'No sounds yet.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 14),
            ),
          if (events.isNotEmpty)
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: events.length,
              separatorBuilder: (BuildContext listContext, int index) {
                return const Divider();
              },
              itemBuilder: (BuildContext listContext, int index) {
                return _buildLogRow(events[index]);
              },
            ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedActionButton(
              label: 'Clear log',
              icon: Icons.delete_outline,
              onPressed: _confirmClearLog,
            ),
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
          _buildListeningCard(),
          const SizedBox(height: 12),
          _buildMeterCard(),
          const SizedBox(height: 12),
          _buildCategoriesCard(),
          const SizedBox(height: 12),
          _buildAlertStyleCard(),
          const SizedBox(height: 12),
          _buildTestAlertCard(),
          const SizedBox(height: 12),
          _buildLogCard(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const AslHeader(title: 'Sound Alerts', pageKey: 'alerts'),
        Expanded(child: _buildBody()),
      ],
    );
  }
}
