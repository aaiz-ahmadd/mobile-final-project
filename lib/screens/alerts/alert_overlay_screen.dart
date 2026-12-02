// The full screen alert. The background flashes between the color of the
// sound and white, and the phone buzzes on the same beat, so a deaf user
// notices it without any sound. Test alert opens this page today; once the
// microphone and the sound model are added, a real sound will open exactly
// the same page.

// Timer comes from dart:async and drives the flashing and the buzzing.
import 'dart:async';

// HapticFeedback comes from flutter/services.dart and buzzes the phone.
import 'package:flutter/services.dart';

import 'package:flutter/material.dart';

import 'package:final_project/data/alert_store.dart';
import 'package:final_project/data/sound_categories.dart';
import 'package:final_project/models/sound_event.dart';
import 'package:final_project/theme/app_colors.dart';

/// The flashing alert page for one sound.
class AlertOverlayScreen extends StatefulWidget {
  const AlertOverlayScreen({
    super.key,
    required this.category,
    this.isTest = true,
  });

  /// Which sound is being alerted about.
  final SoundCategory category;

  /// True when the alert came from the Test alert button.
  final bool isTest;

  @override
  State<AlertOverlayScreen> createState() => _AlertOverlayScreenState();
}

/// Holds the flashing state of the alert while it is on screen.
class _AlertOverlayScreenState extends State<AlertOverlayScreen> {
  /// The timer that flashes the background and buzzes the phone.
  Timer? _flashTimer;

  /// True while the background shows the color of the sound.
  bool _showColor = true;

  /// The time written on the page and in the log.
  final DateTime _alertTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    AlertStore.instance.addEvent(
      SoundEvent(
        categoryId: widget.category.id,
        isTest: widget.isTest,
        time: _alertTime,
      ),
    );
    _startFlashing();
  }

  @override
  void dispose() {
    _stopFlashing();
    super.dispose();
  }

  /// Stops the flash timer if one is running.
  void _stopFlashing() {
    if (_flashTimer != null) {
      // The timer exists here, so it is safe to use it.
      _flashTimer!.cancel();
      _flashTimer = null;
    }
  }

  /// Starts the flashing and the buzzing on the same beat.
  void _startFlashing() {
    Duration interval = flashInterval(AlertStore.instance.flashSpeed);
    _flashTimer = Timer.periodic(interval, (Timer timer) {
      _buzzPhone();
      setState(() {
        _showColor = !_showColor;
      });
    });
  }

  /// Buzzes the phone as strongly as the user asked for in the settings.
  void _buzzPhone() {
    double strength = AlertStore.instance.vibrationStrength;
    if (strength < 0.34) {
      HapticFeedback.lightImpact();
      return;
    }
    if (strength < 0.67) {
      HapticFeedback.mediumImpact();
      return;
    }
    HapticFeedback.heavyImpact();
  }

  /// Closes the alert and goes back to the page underneath.
  void _dismiss() {
    Navigator.pop(context);
  }

  /// Returns the background color of this moment. With the screen flash
  /// switched off the page keeps one solid color instead of flashing.
  Color _backgroundColor() {
    if (!AlertStore.instance.screenFlashOn) {
      return widget.category.color;
    }
    if (_showColor) {
      return widget.category.color;
    }
    return Colors.white;
  }

  /// Returns the text color that can be read on the current background.
  Color _foregroundColor() {
    if (_backgroundColor() == Colors.white) {
      return AppColors.textPrimary;
    }
    return Colors.white;
  }

  /// Returns the time of the alert as hh:mm.
  String _clockTime() {
    SoundEvent event = SoundEvent(
      categoryId: widget.category.id,
      isTest: widget.isTest,
      time: _alertTime,
    );
    return event.clockTime();
  }

  /// Builds the Dismiss button at the bottom of the page.
  Widget _buildDismissButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _dismiss,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          minimumSize: const Size(0, 64),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          side: const BorderSide(color: AppColors.border),
          textStyle: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
        ),
        child: const Text('Dismiss'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Color foreground = _foregroundColor();
    return Scaffold(
      backgroundColor: _backgroundColor(),
      // The page has no header, because an alert must fill the screen.
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(widget.category.icon, size: 120, color: foreground),
                    const SizedBox(height: 20),
                    Text(
                      widget.category.label.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: foreground,
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _clockTime(),
                      style: TextStyle(color: foreground, fontSize: 22),
                    ),
                    if (widget.isTest) const SizedBox(height: 8),
                    if (widget.isTest)
                      Text(
                        'Test alert',
                        style: TextStyle(color: foreground, fontSize: 16),
                      ),
                  ],
                ),
              ),
              _buildDismissButton(),
            ],
          ),
        ),
      ),
    );
  }
}
