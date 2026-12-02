import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/brand.dart';

/// Progress drawn as the thread from the app icon: what is still to do is a
/// coil of loops, what is done is a straight line, and the end is a check
/// that fills in when everything is done.
class ThreadProgress extends StatelessWidget {
  const ThreadProgress({
    super.key,
    required this.progress,
    this.color = Colors.white,
    this.checkColor = Brand.violet,
    this.height = 44,
  });

  final double progress;
  final Color color;
  final Color checkColor;
  final double height;

  @override
  Widget build(BuildContext context) {
    final value = progress.clamp(0.0, 1.0);
    return Semantics(
      label: 'Progress',
      value: '${(value * 100).round()} percent',
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: value),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder:
            (context, animated, _) => SizedBox(
              height: height,
              width: double.infinity,
              child: CustomPaint(
                painter: _ThreadPainter(
                  progress: animated,
                  color: color,
                  checkColor: checkColor,
                ),
              ),
            ),
      ),
    );
  }
}

class _ThreadPainter extends CustomPainter {
  _ThreadPainter({
    required this.progress,
    required this.color,
    required this.checkColor,
  });

  final double progress;
  final Color color;
  final Color checkColor;

  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height / 2;
    final r = size.height * 0.36;
    final checkCx = size.width - r - 1;
    final end = checkCx - r - 6;
    final done = end * progress;

    final stroke =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;

    final path = Path()..moveTo(0, cy);
    path.lineTo(done, cy);

    final remaining = end - done;
    if (remaining > 1) {
      // Prolate cycloid: x = a t - b sin t, y = -b (1 - cos t) -> loops.
      final loops = math.max(1, (remaining / 30).round());
      final a = remaining / (2 * math.pi * loops);
      final maxB = cy - 3;
      for (var i = 1; i <= loops * 32; i++) {
        final t = i / 32 * 2 * math.pi;
        // Slightly uneven loops read as hand drawn, like the icon.
        final b = math.min(maxB, a * 2.2 * (1 + 0.16 * math.sin(1.7 * t)));
        final x = done + a * t - b * math.sin(t);
        final y = cy - b * (1 - math.cos(t)) * 0.9;
        path.lineTo(x, y);
      }
    }
    path.lineTo(end, cy);
    canvas.drawPath(path, stroke);

    final center = Offset(checkCx, cy);
    final complete = progress >= 0.999;
    if (complete) {
      canvas.drawCircle(center, r, Paint()..color = color);
    } else {
      canvas.drawCircle(center, r, stroke);
    }
    final check =
        Path()
          ..moveTo(checkCx - r * 0.42, cy + r * 0.02)
          ..lineTo(checkCx - r * 0.12, cy + r * 0.32)
          ..lineTo(checkCx + r * 0.44, cy - r * 0.3);
    canvas.drawPath(
      check,
      Paint()
        ..color = complete ? checkColor : color.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = complete ? 3.6 : 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_ThreadPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.checkColor != checkColor;
}
