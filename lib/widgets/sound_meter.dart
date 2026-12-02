// The level meter of the Alerts page. It draws one bar per value in the
// levels list with a small CustomPainter. The Alerts page passes low flat
// values for now, because nothing is listening to the microphone yet. The
// same widget will show real levels once the microphone is added.

import 'package:flutter/material.dart';

import 'package:final_project/theme/app_colors.dart';

/// A row of bars that shows how loud the room is.
class SoundMeter extends StatelessWidget {
  const SoundMeter({super.key, required this.levels, this.height = 56});

  /// One value per bar, each from 0 for silent to 1 for very loud.
  final List<double> levels;

  /// How tall the meter is.
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: CustomPaint(painter: _SoundMeterPainter(levels: levels)),
    );
  }
}

/// Draws the bars of a SoundMeter.
class _SoundMeterPainter extends CustomPainter {
  _SoundMeterPainter({required this.levels});

  /// One value per bar, each from 0 to 1.
  final List<double> levels;

  /// The smallest part of the height a bar always fills, so an empty meter
  /// still looks like a meter and not like an empty box.
  final double minimumBarPart = 0.06;

  @override
  void paint(Canvas canvas, Size size) {
    if (levels.isEmpty) {
      return;
    }
    Paint barPaint = Paint();
    barPaint.color = AppColors.primary;
    barPaint.style = PaintingStyle.fill;

    double slotWidth = size.width / levels.length;
    double barWidth = slotWidth * 0.55;
    for (int index = 0; index < levels.length; index++) {
      double level = levels[index];
      if (level < minimumBarPart) {
        level = minimumBarPart;
      }
      if (level > 1) {
        level = 1;
      }
      double barHeight = size.height * level;
      double left = index * slotWidth + (slotWidth - barWidth) / 2;
      double top = size.height - barHeight;
      RRect bar = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, barWidth, barHeight),
        const Radius.circular(2),
      );
      canvas.drawRRect(bar, barPaint);
    }
  }

  @override
  bool shouldRepaint(_SoundMeterPainter oldDelegate) {
    return oldDelegate.levels != levels;
  }
}
