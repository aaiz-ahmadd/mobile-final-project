// The one shared copy of the Alerts settings and the sound log.
// The Alerts page writes the switches, the sliders and the log here, and
// the flashing alert screen reads the flash speed and the vibration
// strength from it. Everything lives in memory only.

import 'package:final_project/data/sound_categories.dart';
import 'package:final_project/models/sound_event.dart';

/// How many log entries we keep.
const int maximumLoggedEvents = 50;

/// Keeps the alert settings and the recent sounds.
class AlertStore {
  // The one shared copy of the alert settings for the whole app.
  static final AlertStore instance = AlertStore._internal();
  AlertStore._internal();

  /// True while the user has switched listening on.
  bool isListening = false;

  /// Which categories are switched on, keyed by category id.
  final Map<String, bool> enabledCategories = _buildEnabledCategories();

  /// How strongly the phone should buzz, from 0 to 1.
  double vibrationStrength = 0.5;

  /// How fast the alert screen should flash, from 0 to 1.
  double flashSpeed = 0.5;

  /// True while the alert screen may flash the whole screen.
  bool screenFlashOn = true;

  /// The last alerts, newest first.
  final List<SoundEvent> recentEvents = [];

  /// Builds the first switch values: every sound starts switched on.
  static Map<String, bool> _buildEnabledCategories() {
    Map<String, bool> values = {};
    for (SoundCategory category in soundCategories) {
      values[category.id] = true;
    }
    return values;
  }

  /// Tells whether this category is switched on.
  bool isCategoryEnabled(String categoryId) {
    bool? isEnabled = enabledCategories[categoryId];
    if (isEnabled != null) {
      return isEnabled;
    }
    return false;
  }

  /// Switches one category on or off.
  void setCategoryEnabled(String categoryId, bool isEnabled) {
    enabledCategories[categoryId] = isEnabled;
  }

  /// Adds one alert to the top of the log and drops the oldest entries,
  /// so the list never grows past 50.
  void addEvent(SoundEvent event) {
    recentEvents.insert(0, event);
    while (recentEvents.length > maximumLoggedEvents) {
      recentEvents.removeLast();
    }
  }

  /// Empties the log, which the Clear log button does.
  void clearLog() {
    recentEvents.clear();
  }

  /// Puts every setting back to its start value and empties the log. The
  /// tests call this in setUp so one test cannot affect the next one.
  void clearAll() {
    isListening = false;
    vibrationStrength = 0.5;
    flashSpeed = 0.5;
    screenFlashOn = true;
    recentEvents.clear();
    for (SoundCategory category in soundCategories) {
      enabledCategories[category.id] = true;
    }
  }
}

/// Returns the word for a vibration strength value.
String vibrationStrengthLabel(double strength) {
  if (strength < 0.34) {
    return 'Light';
  }
  if (strength < 0.67) {
    return 'Medium';
  }
  return 'Strong';
}

/// Returns the word for a flash speed value.
String flashSpeedLabel(double speed) {
  if (speed < 0.34) {
    return 'Slow';
  }
  if (speed < 0.67) {
    return 'Normal';
  }
  return 'Fast';
}

/// Returns how long one flash lasts. A faster speed means a shorter time
/// between the color and the white background.
Duration flashInterval(double speed) {
  if (speed < 0.34) {
    return const Duration(milliseconds: 700);
  }
  if (speed < 0.67) {
    return const Duration(milliseconds: 450);
  }
  return const Duration(milliseconds: 250);
}
