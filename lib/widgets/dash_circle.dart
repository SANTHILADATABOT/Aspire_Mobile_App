// Custom painter for dashed outline circular avatar picker
import 'package:flutter/cupertino.dart';

class DashedCirclePainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final int dashes;
  final double gapSize;

  DashedCirclePainter({
    this.color = const Color(0xFF8A99AD),
    this.strokeWidth = 2,
    this.dashes = 30,
    this.gapSize = 3,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final double radius = size.width / 2;
    final Offset center = Offset(size.width / 2, size.height / 2);

    final double totalAngle = 2 * 3.141592653589793;
    final double dashAngle = totalAngle / dashes;
    final double gapAngle = gapSize / radius;

    for (int i = 0; i < dashes; i++) {
      final double startAngle = i * dashAngle;
      final double endAngle = startAngle + dashAngle - gapAngle;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        endAngle - startAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant DashedCirclePainter oldDelegate) => false;
}