// A rounded box with a dashed border, used where a camera frame or an
// image will appear later. The dashes are drawn by a small CustomPainter
// in this file, because this build adds no outside packages.

// PathMetric is the drawing helper that lets us walk along the border line.
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import 'package:final_project/theme/app_colors.dart';

/// A rounded box with a dashed border around its child.
class DashedBox extends StatelessWidget {
  const DashedBox({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.borderRadius = 16,
  });

  /// The content shown inside the dashed border.
  final Widget child;

  /// The space between the border and the content.
  final EdgeInsets padding;

  /// How round the corners of the box are.
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedBorderPainter(borderRadius: borderRadius),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Draws the dashed rounded border of a DashedBox.
class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.borderRadius});

  /// How round the corners of the box are.
  final double borderRadius;

  /// How long one dash is, in pixels.
  final double dashLength = 6;

  /// How big the gap between two dashes is, in pixels.
  final double gapLength = 5;

  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint();
    paint.color = AppColors.border;
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 1.5;

    RRect roundedRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(borderRadius),
    );
    Path borderPath = Path();
    borderPath.addRRect(roundedRect);

    // computeMetrics() lets us walk along the border line, so we can draw a
    // short piece, skip a gap, and repeat until we reach the end.
    for (PathMetric metric in borderPath.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        double dashEnd = distance + dashLength;
        if (dashEnd > metric.length) {
          dashEnd = metric.length;
        }
        canvas.drawPath(metric.extractPath(distance, dashEnd), paint);
        distance = dashEnd + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) {
    return oldDelegate.borderRadius != borderRadius;
  }
}
