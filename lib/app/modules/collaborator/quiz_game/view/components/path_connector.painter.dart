import 'dart:ui';

import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:flutter/material.dart';

import 'quiz_colors.dart';

/// Dotted curve linking the path nodes. A segment is green once the section it
/// leaves from was completed, grey otherwise.
class PathConnectorPainter extends CustomPainter {
  final List<Offset> centers;
  final List<bool> completed;

  PathConnectorPainter({required this.centers, required this.completed});

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < centers.length - 1; i++) {
      final from = centers[i];
      final to = centers[i + 1];
      final midY = (from.dy + to.dy) / 2;
      final path = Path()
        ..moveTo(from.dx, from.dy)
        ..cubicTo(from.dx, midY, to.dx, midY, to.dx, to.dy);
      final paint = Paint()
        ..color = completed[i]
            ? QuizColors.primary.withValues(alpha: 0.18)
            : AppColor.neutral3
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      _dotted(canvas, path, paint);
    }
  }

  void _dotted(Canvas canvas, Path path, Paint paint) {
    const dash = 2.0;
    const gap = 16.0;
    for (final PathMetric metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + dash), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant PathConnectorPainter oldDelegate) =>
      oldDelegate.centers != centers || oldDelegate.completed != completed;
}
