import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:azpire_new/utils/apptext.dart';
import 'package:azpire_new/utils/apptextstyle.dart';

class AddGuardianButton extends StatefulWidget {
  final VoidCallback onPressed;
  final String? text;
  final IconData? icon;
  final Color? color;
  final Color? pressedColor;
  final double maxWidth;
  final double height;
  final bool isPharmacist;

  const AddGuardianButton({
    Key? key,
    required this.onPressed,
    this.text,
    this.icon,
    this.color,
    this.pressedColor,
    this.maxWidth = 360.0,
    this.height = 50.0,
    this.isPharmacist = false,
  }) : super(key: key);

  @override
  State<AddGuardianButton> createState() => _AddGuardianButtonState();
}

class _AddGuardianButtonState extends State<AddGuardianButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final Color normalColor = widget.color ?? Color(0xFF365C7F);
    final Color pressedColor = widget.pressedColor ??  Color(0xFF0F3661);

    final Color currentBgColor = _isPressed ? pressedColor : Colors.transparent;
    final Color currentBorderColor = normalColor;
    final Color currentTextColor = _isPressed ? Colors.white : normalColor;
    final Color currentIconColor = _isPressed ? Colors.white : normalColor;

    final Orientation orientation = MediaQuery.of(context).orientation;
    final double maxW = orientation == Orientation.landscape ? double.infinity : widget.maxWidth;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxW,
        ),
        child: SizedBox(
          width: double.infinity,
          height: widget.height,
          child: GestureDetector(
            onTapDown: (_) {
              setState(() {
                _isPressed = true;
              });
            },
            onTapUp: (_) {
              setState(() {
                _isPressed = false;
              });
              widget.onPressed();
            },
            onTapCancel: () {
              setState(() {
                _isPressed = false;
              });
            },
            child: CustomPaint(
              painter: widget.isPharmacist && !_isPressed
                  ? DashedRoundedRectPainter(
                      color: currentBorderColor,
                      borderRadius: 12,
                    )
                  : null,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 100),
                decoration: widget.isPharmacist && !_isPressed
                    ? BoxDecoration(
                        color: currentBgColor,
                        borderRadius: BorderRadius.circular(widget.height / 2),
                      )
                    : BoxDecoration(
                        color: currentBgColor,
                        border: Border.all(color: currentBorderColor, width: 1.5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      widget.icon ?? Icons.add,
                      color: currentIconColor,
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      widget.text ?? AppText.addnew_guardian,
                      style: Apptextstyle.s14wbcothers1.copyWith(
                        color: currentTextColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DashedRoundedRectPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double borderRadius;
  final double dashWidth;
  final double dashGap;

  DashedRoundedRectPainter({
    this.color = const Color(0xFF0F3661),
    this.strokeWidth = 1.5,
    this.borderRadius = 25,
    this.dashWidth = 5,
    this.dashGap = 3,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final RRect rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(borderRadius),
    );

    final Path path = Path()..addRRect(rrect);
    final Path dashedPath = _buildDashedPath(path, dashWidth, dashGap);
    canvas.drawPath(dashedPath, paint);
  }

  Path _buildDashedPath(Path source, double dashWidth, double dashGap) {
    final Path dest = Path();
    for (final PathMetric metric in source.computeMetrics()) {
      double distance = 0.0;
      bool draw = true;
      while (distance < metric.length) {
        final double length = draw ? dashWidth : dashGap;
        if (distance + length >= metric.length) {
          dest.addPath(
            metric.extractPath(distance, metric.length),
            Offset.zero,
          );
          break;
        }
        if (draw) {
          dest.addPath(
            metric.extractPath(distance, distance + length),
            Offset.zero,
          );
        }
        distance += length;
        draw = !draw;
      }
    }
    return dest;
  }

  @override
  bool shouldRepaint(covariant DashedRoundedRectPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.borderRadius != borderRadius ||
        oldDelegate.dashWidth != dashWidth ||
        oldDelegate.dashGap != dashGap;
  }
}
