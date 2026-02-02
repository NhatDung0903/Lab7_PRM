import 'dart:math';
import 'package:flutter/material.dart';

class NenTet extends StatelessWidget {
  const NenTet({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFFB71C1C),
                Color(0xFFD32F2F),
                Color(0xFFFF6F00),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),

        Positioned.fill(child: CustomPaint(painter: _BokehPainter())),

        Positioned.fill(
          child: Opacity(
            opacity: 0.65,
            child: CustomPaint(painter: _HoaTetPainter()),
          ),
        ),

        Positioned(
          left: -60,
          right: -60,
          bottom: -80,
          child: Container(
            height: 260,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(300),
              gradient: RadialGradient(
                colors: [
                  Colors.white.withOpacity(0.20),
                  Colors.transparent,
                ],
                radius: 0.9,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BokehPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rnd = Random(7);
    for (int i = 0; i < 18; i++) {
      final r = rnd.nextDouble() * 50 + 18;
      final dx = rnd.nextDouble() * size.width;
      final dy = rnd.nextDouble() * size.height;
      final paint = Paint()
        ..color = Colors.white.withOpacity(0.05 + rnd.nextDouble() * 0.06)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
      canvas.drawCircle(Offset(dx, dy), r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HoaTetPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rnd = Random(12);
    for (int i = 0; i < 36; i++) {
      final x = rnd.nextDouble() * size.width;
      final y = rnd.nextDouble() * size.height;
      final s = rnd.nextDouble() * 10 + 8;
      final isPeach = rnd.nextBool();

      _veHoa(
        canvas,
        Offset(x, y),
        s,
        petalColor: isPeach ? const Color(0xFFFFC1D6) : const Color(0xFFFFF2A6),
        centerColor: const Color(0xFFFFD54F),
      );
    }
  }

  void _veHoa(
      Canvas canvas,
      Offset c,
      double size, {
        required Color petalColor,
        required Color centerColor,
      }) {
    final petalPaint = Paint()..color = petalColor.withOpacity(0.55);
    final centerPaint = Paint()..color = centerColor.withOpacity(0.65);

    for (int i = 0; i < 5; i++) {
      final angle = (2 * pi / 5) * i;
      final dx = cos(angle) * size * 0.55;
      final dy = sin(angle) * size * 0.55;

      final rect = Rect.fromCenter(
        center: Offset(c.dx + dx, c.dy + dy),
        width: size * 0.95,
        height: size * 1.25,
      );

      canvas.save();
      canvas.translate(rect.center.dx, rect.center.dy);
      canvas.rotate(angle);
      canvas.translate(-rect.center.dx, -rect.center.dy);

      final rrect = RRect.fromRectAndRadius(rect, Radius.circular(size));
      canvas.drawRRect(rrect, petalPaint);

      canvas.restore();
    }

    canvas.drawCircle(c, size * 0.35, centerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
