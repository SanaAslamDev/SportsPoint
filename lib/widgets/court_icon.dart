import 'package:flutter/material.dart';
import '../app_theme.dart';


class CourtIcon extends StatelessWidget {
  final double size;
  const CourtIcon({super.key, this.size = 56});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: const CustomPaint(painter: _CourtIconPainter()),
    );
  }
}

class _CourtIconPainter extends CustomPainter {
  const _CourtIconPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;


    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, s, s), Radius.circular(s * 0.2)),
      Paint()..color = AppColors.darkGreen,
    );


    final court = Rect.fromLTWH(s * 0.16, s * 0.24, s * 0.68, s * 0.52);
    canvas.drawRect(court, Paint()..color = AppColors.green);
    canvas.drawRect(
      court,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.045
        ..color = const Color(0xFFC8452A),
    );


    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.03
      ..color = Colors.white;
    final inner = court.deflate(s * 0.07);
    canvas.drawRect(inner, line);
    canvas.drawLine(Offset(s / 2, inner.top), Offset(s / 2, inner.bottom), line);
    canvas.drawLine(Offset(inner.left, s / 2), Offset(inner.right, s / 2), line);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}