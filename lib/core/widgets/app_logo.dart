import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Brand mark ported from Figma's `.brand-mark`: a flat ink square holding
/// the lime "fan" glyph — the app's signature "what's hit the fan" icon.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 34, this.radius});

  final double size;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(radius ?? size * 0.26),
      ),
      padding: EdgeInsets.all(size * 0.2),
      child: FanMark(size: size * 0.6, color: AppColors.lime),
    );
  }
}

/// The three-bladed "fan" glyph used as the brand mark and as a decorative
/// motif on hero panels, ported from Figma's `Icon.tsx` `fan` icon.
class FanMark extends StatelessWidget {
  const FanMark({super.key, this.size = 24, this.color = AppColors.lime});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _FanPainter(color)),
    );
  }
}

class _FanPainter extends CustomPainter {
  const _FanPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final paint = Paint()..color = color;
    final center = Offset(12 * s, 12 * s);

    Path blade() {
      final path = Path();
      path.moveTo(11.2 * s, 9.5 * s);
      path.cubicTo(9.3 * s, 7.4 * s, 8.9 * s, 3 * s, 11.3 * s, 2.4 * s);
      path.cubicTo(14.1 * s, 1.7 * s, 17.6 * s, 3.7 * s, 16.4 * s, 6.2 * s);
      path.cubicTo(15.8 * s, 7.6 * s, 14.2 * s, 8.4 * s, 13.4 * s, 9.7 * s);
      path.close();
      return path;
    }

    for (final angle in [0, 120, 240]) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle * math.pi / 180);
      canvas.translate(-center.dx, -center.dy);
      canvas.drawPath(blade(), paint);
      canvas.restore();
    }
    canvas.drawCircle(center, 1.8 * s, paint);
  }

  @override
  bool shouldRepaint(covariant _FanPainter oldDelegate) => oldDelegate.color != color;
}
