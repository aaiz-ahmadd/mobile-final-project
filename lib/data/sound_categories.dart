// The six sounds the Alerts page can warn about, each with its own icon
// and color. The switches, the test alert menu, the log and the flashing
// alert screen all read this one list.

import 'package:flutter/material.dart';

import 'package:final_project/theme/app_colors.dart';

/// One kind of sound the app can alert about.
class SoundCategory {
  const SoundCategory({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
  });

  /// A short unique name, for example 'doorbell'.
  final String id;

  /// The text shown to the user, for example 'Doorbell'.
  final String label;

  /// The icon shown in the list and on the flashing alert screen.
  final IconData icon;

  /// The color of the flashing alert screen for this sound.
  final Color color;
}

/// The six sound categories, in the order they appear on the page.
const List<SoundCategory> soundCategories = [
  SoundCategory(
    id: 'smoke',
    label: 'Smoke / Fire alarm',
    icon: Icons.local_fire_department,
    color: AppColors.danger,
  ),
  SoundCategory(
    id: 'siren',
    label: 'Siren',
    icon: Icons.emergency,
    color: AppColors.phrasePolice,
  ),
  SoundCategory(
    id: 'doorbell',
    label: 'Doorbell',
    icon: Icons.notifications_active,
    color: AppColors.primary,
  ),
  SoundCategory(
    id: 'knocking',
    label: 'Knocking',
    icon: Icons.door_front_door,
    color: AppColors.phraseFood,
  ),
  SoundCategory(
    id: 'baby',
    label: 'Baby crying',
    icon: Icons.child_care,
    color: AppColors.phraseTravel,
  ),
  SoundCategory(
    id: 'shouting',
    label: 'Shouting',
    icon: Icons.campaign,
    color: AppColors.warning,
  ),
];

/// Returns the category with this id, or null when the id is unknown.
SoundCategory? findSoundCategory(String categoryId) {
  for (SoundCategory category in soundCategories) {
    if (category.id == categoryId) {
      return category;
    }
  }
  return null;
}

/// Returns the label of a category id, or the id when it is unknown.
String soundCategoryLabel(String categoryId) {
  SoundCategory? category = findSoundCategory(categoryId);
  if (category != null) {
    return category.label;
  }
  return categoryId;
}
