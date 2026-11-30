// Holds every fixed color used by ASL Coms in one place.
// Screens and widgets never write a raw hex value, they read a name from here,
// so the whole app can be re-styled by editing this one file.

import 'package:flutter/material.dart';

/// The color palette of ASL Coms, taken from our mockups.
class AppColors {
  // This class only holds constants, so it is never created.
  AppColors._();

  /// Dark teal at the top of the page header gradient.
  static const Color headerDark = Color(0xFF1B3A3D);

  /// Lighter teal at the bottom of the page header gradient.
  static const Color headerLight = Color(0xFF2C5559);

  /// Main teal used by filled buttons.
  static const Color primary = Color(0xFF3B8689);

  /// Darker teal used by selected chips and selected cards.
  static const Color primaryDark = Color(0xFF1F4A4D);

  /// Very light teal used behind placeholder sign images.
  static const Color primaryLight = Color(0xFFE6F0F0);

  /// Page background behind the cards.
  static const Color background = Color(0xFFF4F6F6);

  /// Card and sheet background.
  static const Color surface = Color(0xFFFFFFFF);

  /// Thin outline around cards and buttons.
  static const Color border = Color(0xFFD9DEDF);

  /// Main text color.
  static const Color textPrimary = Color(0xFF16211F);

  /// Hints, captions and helper text.
  static const Color textMuted = Color(0xFF5F6B6A);

  /// SOS tab, errors and the I AM DEAF badge.
  static const Color danger = Color(0xFFC62828);

  /// "Saved" and other success confirmations.
  static const Color success = Color(0xFF2E7D32);
}
