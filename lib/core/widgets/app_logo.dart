import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Brand mark: a gradient rounded square with a shield and two overlapping
/// figures, standing in for "ready" + "together" until a real asset exists.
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
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(radius ?? size * 0.26),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.35),
            blurRadius: size * 0.3,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
      child: CustomPaint(painter: _LogoPainter(), size: Size(size, size)),
    );
  }
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final shieldPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.06
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final shield = Path()
      ..moveTo(w * 0.5, h * 0.16)
      ..lineTo(w * 0.78, h * 0.27)
      ..lineTo(w * 0.78, h * 0.52)
      ..cubicTo(w * 0.78, h * 0.72, w * 0.65, h * 0.82, w * 0.5, h * 0.86)
      ..cubicTo(w * 0.35, h * 0.82, w * 0.22, h * 0.72, w * 0.22, h * 0.52)
      ..lineTo(w * 0.22, h * 0.27)
      ..close();
    canvas.drawPath(shield, shieldPaint);

    final limePaint = Paint()..color = AppColors.lime;
    canvas.drawCircle(Offset(w * 0.41, h * 0.44), w * 0.085, limePaint);
    final whitePaint = Paint()..color = Colors.white.withValues(alpha: 0.9);
    canvas.drawCircle(Offset(w * 0.6, h * 0.44), w * 0.085, whitePaint);

    final bodyPath = Path()
      ..moveTo(w * 0.28, h * 0.65)
      ..quadraticBezierTo(w * 0.41, h * 0.52, w * 0.54, h * 0.65)
      ..lineTo(w * 0.5, h * 0.7)
      ..quadraticBezierTo(w * 0.41, h * 0.62, w * 0.32, h * 0.7)
      ..close();
    canvas.drawPath(bodyPath, limePaint);

    final bodyPath2 = Path()
      ..moveTo(w * 0.47, h * 0.65)
      ..quadraticBezierTo(w * 0.6, h * 0.52, w * 0.73, h * 0.65)
      ..lineTo(w * 0.69, h * 0.7)
      ..quadraticBezierTo(w * 0.6, h * 0.62, w * 0.51, h * 0.7)
      ..close();
    canvas.drawPath(bodyPath2, whitePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
