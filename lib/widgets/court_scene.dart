import 'package:flutter/material.dart';


class CourtScene extends StatelessWidget {
  final double height;
  const CourtScene({super.key, this.height = 170});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: const CustomPaint(painter: _CourtPainter()),
    );
  }
}

class _CourtPainter extends CustomPainter {
  const _CourtPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final topY = h * 0.30;


    double left(double t) => w * 0.30 * (1 - t);
    double right(double t) => w * (0.70 + 0.30 * t);
    double y(double t) => topY + (h - topY) * t;


    final bounds = Rect.fromLTWH(0, 0, w, h);
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2E5A2A), Color(0xFF3F6B34), Color(0xFFB4533A), Color(0xFF9A4631)],
          stops: [0.0, 0.3, 0.45, 1.0],
        ).createShader(bounds),
    );


    for (int i = 0; i < 9; i++) {
      final color = i.isEven ? const Color(0xFF2A5226) : const Color(0xFF356030);
      canvas.drawCircle(
        Offset(w * i / 8, topY * 0.35 + (i % 2) * 6),
        22.0 + (i % 3) * 5,
        Paint()..color = color,
      );
    }


    final court = Path()
      ..moveTo(left(0), y(0))
      ..lineTo(right(0), y(0))
      ..lineTo(right(1), y(1))
      ..lineTo(left(1), y(1))
      ..close();
    canvas.drawPath(
      court,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1B5330), Color(0xFF2A6B3B)],
        ).createShader(bounds),
    );


    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = Colors.white.withValues(alpha: 0.9);
    canvas.drawPath(court, line);
    for (final t in [0.28, 0.82]) {
      canvas.drawLine(Offset(left(t), y(t)), Offset(right(t), y(t)), line);
    }
    canvas.drawLine(Offset(w / 2, y(0.28)), Offset(w / 2, y(0.82)), line);


    for (final side in [-1.0, 1.0]) {
      double edge(double t) => side < 0 ? left(t) : right(t);
      double wallHeight(double t) => 28 + 60 * t;

      final wall = Path()
        ..moveTo(edge(0), y(0))
        ..lineTo(edge(0), y(0) - wallHeight(0))
        ..lineTo(edge(1), y(1) - wallHeight(1))
        ..lineTo(edge(1), y(1))
        ..close();
      canvas.drawPath(wall, Paint()..color = const Color(0xFF0C2417).withValues(alpha: 0.55));

      final post = Paint()
        ..strokeWidth = 2
        ..color = const Color(0xFF0A1A10).withValues(alpha: 0.8);
      for (final t in [0.0, 0.2, 0.4, 0.6, 0.8]) {
        canvas.drawLine(Offset(edge(t), y(t)), Offset(edge(t), y(t) - wallHeight(t)), post);
      }
    }


    const netT = 0.5;
    canvas.drawLine(
      Offset(left(netT) - 8, y(netT) + 3),
      Offset(right(netT) + 8, y(netT) + 3),
      Paint()
        ..strokeWidth = 6
        ..color = Colors.black.withValues(alpha: 0.25),
    );
    canvas.drawLine(
      Offset(left(netT) - 8, y(netT)),
      Offset(right(netT) + 8, y(netT)),
      Paint()
        ..strokeWidth = 4
        ..color = const Color(0xFFE9EEF0),
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}