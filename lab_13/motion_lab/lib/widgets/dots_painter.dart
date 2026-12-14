import 'dart:math' as math;
import 'package:flutter/material.dart';

class DotsPainter extends CustomPainter {
  DotsPainter(this.progress, this.color) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final gap = size.width / 3;

    for (var i = 0; i < 3; i++) {
      // sine runs from -1 to 1; map it to 0..1, then to a radius of 6..16
      final s = math.sin((progress.value + i / 3) * 2 * math.pi);
      final radius = 6 + (s + 1) / 2 * 10;
      final center = Offset(gap * (i + 0.5), size.height / 2);
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(DotsPainter oldDelegate) => oldDelegate.color != color;
}