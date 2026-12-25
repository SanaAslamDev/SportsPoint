import 'dart:math' as math;
import 'package:flutter/material.dart';


class SportsIllustration extends StatelessWidget {
  const SportsIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 300,
      height: 240,
      child: CustomPaint(painter: _IllustrationPainter()),
    );
  }
}

class _IllustrationPainter extends CustomPainter {
  const _IllustrationPainter();

  @override
  void paint(Canvas canvas, Size size) {
    _ring(canvas);
    _podium(canvas);
    _basketball(canvas, const Offset(150, 92), 60);
    _tennisBall(canvas, const Offset(92, 160), 27);
    _cricketBall(canvas, const Offset(205, 155), 33);
  }


  Paint _sphere(Offset c, double r, Color light, Color dark) {
    return Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.4, -0.5),
        colors: [light, dark],
      ).createShader(Rect.fromCircle(center: c, radius: r));
  }

  void _shadow(Canvas canvas, Offset c, double r) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(c.dx, c.dy + r), width: r * 1.8, height: r * 0.4),
      Paint()..color = const Color(0x55000000),
    );
  }

  void _ring(Canvas canvas) {
    canvas.save();
    canvas.translate(150, 105);
    canvas.rotate(-0.25);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 285, height: 85),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = Colors.white,
    );
    canvas.restore();
  }

  void _podium(Canvas canvas) {
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(150, 205), width: 270, height: 56),
      Paint()..color = const Color(0xFF1E4F25),
    );
    canvas.drawRect(const Rect.fromLTWH(15, 180, 270, 25), Paint()..color = const Color(0xFF2A6230));
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(150, 180), width: 270, height: 56),
      Paint()..color = const Color(0xFF3D8040),
    );
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..color = Colors.white70;
    canvas.drawOval(Rect.fromCenter(center: const Offset(150, 180), width: 220, height: 42), line);
    canvas.drawLine(const Offset(150, 152), const Offset(150, 208), line);
  }

  void _basketball(Canvas canvas, Offset c, double r) {
    canvas.drawCircle(c, r, _sphere(c, r, const Color(0xFFE0603A), const Color(0xFF8F2A12)));
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: c, radius: r)));
    final seam = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = const Color(0xFF4A150A);
    canvas.drawLine(Offset(c.dx, c.dy - r), Offset(c.dx, c.dy + r), seam);
    canvas.drawLine(Offset(c.dx - r, c.dy), Offset(c.dx + r, c.dy), seam);
    for (final s in [-1.0, 1.0]) {
      final p = Path()
        ..moveTo(c.dx + s * r * 0.62, c.dy - r)
        ..quadraticBezierTo(c.dx + s * r * 1.25, c.dy, c.dx + s * r * 0.62, c.dy + r);
      canvas.drawPath(p, seam);
    }
    canvas.restore();
  }

  void _tennisBall(Canvas canvas, Offset c, double r) {
    _shadow(canvas, c, r);
    canvas.drawCircle(c, r, _sphere(c, r, const Color(0xFFFFE066), const Color(0xFFD9A400)));
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: c, radius: r)));
    final seam = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = Colors.white;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(c.dx - r * 1.1, c.dy), radius: r * 0.9),
      -0.9, 1.8, false, seam,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(c.dx + r * 1.1, c.dy), radius: r * 0.9),
      math.pi - 0.9, 1.8, false, seam,
    );
    canvas.restore();
  }

  void _cricketBall(Canvas canvas, Offset c, double r) {
    _shadow(canvas, c, r);
    canvas.drawCircle(c, r, _sphere(c, r, const Color(0xFFF7F0E4), const Color(0xFFC9BBA0)));
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: c, radius: r)));
    final seamPath = Path()
      ..moveTo(c.dx - r, c.dy - r * 0.25)
      ..quadraticBezierTo(c.dx, c.dy + r * 0.55, c.dx + r, c.dy - r * 0.25);
    final seam = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..color = const Color(0xFFB3342A);
    canvas.drawPath(seamPath, seam);
    // Seam par chhote stitches
    final stitch = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = const Color(0xFFB3342A);
    for (final metric in seamPath.computeMetrics()) {
      for (double d = 4; d < metric.length; d += 7) {
        final t = metric.getTangentForOffset(d);
        if (t == null) continue;
        final normal = Offset(-t.vector.dy, t.vector.dx);
        canvas.drawLine(t.position - normal * 5, t.position + normal * 5, stitch);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}