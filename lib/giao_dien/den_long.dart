import 'package:flutter/material.dart';

class DenLong extends StatelessWidget {
  final double size;
  const DenLong({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size * 1.35),
      painter: _DenLongPainter(),
    );
  }
}

class _DenLongPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final rope = Paint()
      ..color = Colors.white.withOpacity(0.65)
      ..strokeWidth = 2;
    canvas.drawLine(Offset(w * 0.5, 0), Offset(w * 0.5, h * 0.12), rope);

    final rect = Rect.fromLTWH(w * 0.18, h * 0.12, w * 0.64, h * 0.72);
    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFF3D00), Color(0xFFD50000)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(rect);

    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(w * 0.22));
    canvas.drawRRect(rrect, bodyPaint);

    final hiPaint = Paint()..color = Colors.white.withOpacity(0.10);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.26, h * 0.18, w * 0.10, h * 0.54),
        Radius.circular(w * 0.12),
      ),
      hiPaint,
    );

    final capPaint = Paint()..color = const Color(0xFFFFD54F).withOpacity(0.95);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.24, h * 0.10, w * 0.52, h * 0.10),
        Radius.circular(10),
      ),
      capPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.24, h * 0.78, w * 0.52, h * 0.10),
        Radius.circular(10),
      ),
      capPaint,
    );

    final tasselPaint = Paint()
      ..color = const Color(0xFFFFD54F).withOpacity(0.9)
      ..strokeWidth = 2;

    canvas.drawLine(Offset(w * 0.5, h * 0.88), Offset(w * 0.5, h * 1.10), tasselPaint);

    for (int i = -2; i <= 2; i++) {
      canvas.drawLine(
        Offset(w * 0.5, h * 1.02),
        Offset(w * 0.5 + i * (w * 0.04), h * 1.20),
        tasselPaint..color = const Color(0xFFFFD54F).withOpacity(0.55),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
