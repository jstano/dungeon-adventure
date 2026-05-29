import 'package:flutter/material.dart';
import '../game/monsters.dart';

class PortraitPainter extends CustomPainter {
  final MonsterAppearance appearance;
  final String name;
  final int currentMr;
  final int maxMr;

  PortraitPainter({
    required this.appearance,
    required this.name,
    required this.currentMr,
    required this.maxMr,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final bodyPaint = Paint()..color = appearance.bodyColor;
    final eyePaint = Paint()..color = appearance.eyeColor;
    final outlinePaint = Paint()
      ..color = const Color(0xFFCCCCCC)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final bgPaint = Paint()..color = const Color(0xFF0A0A1A);

    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bgPaint);

    switch (appearance.shape) {
      case MonsterShape.humanoid:
        _drawHumanoid(canvas, w, h, bodyPaint, eyePaint, outlinePaint);
      case MonsterShape.beast:
        _drawBeast(canvas, w, h, bodyPaint, eyePaint, outlinePaint);
      case MonsterShape.undead:
        _drawUndead(canvas, w, h, bodyPaint, eyePaint, outlinePaint);
      case MonsterShape.drake:
        _drawDrake(canvas, w, h, bodyPaint, eyePaint, outlinePaint);
    }
  }

  void _drawHumanoid(Canvas c, double w, double h, Paint body, Paint eye, Paint outline) {
    // Head
    c.drawOval(Rect.fromLTWH(w * 0.25, h * 0.05, w * 0.5, h * 0.3), body);
    c.drawOval(Rect.fromLTWH(w * 0.25, h * 0.05, w * 0.5, h * 0.3), outline);
    // Eyes
    c.drawCircle(Offset(w * 0.37, h * 0.17), w * 0.05, eye);
    c.drawCircle(Offset(w * 0.63, h * 0.17), w * 0.05, eye);
    // Mouth
    c.drawLine(Offset(w * 0.35, h * 0.28), Offset(w * 0.65, h * 0.28), outline);
    // Torso
    c.drawRect(Rect.fromLTWH(w * 0.2, h * 0.35, w * 0.6, h * 0.3), body);
    c.drawRect(Rect.fromLTWH(w * 0.2, h * 0.35, w * 0.6, h * 0.3), outline);
    // Arms
    c.drawRect(Rect.fromLTWH(w * 0.05, h * 0.36, w * 0.14, h * 0.28), body);
    c.drawRect(Rect.fromLTWH(w * 0.81, h * 0.36, w * 0.14, h * 0.28), body);
    // Legs
    c.drawRect(Rect.fromLTWH(w * 0.23, h * 0.66, w * 0.22, h * 0.28), body);
    c.drawRect(Rect.fromLTWH(w * 0.55, h * 0.66, w * 0.22, h * 0.28), body);
  }

  void _drawBeast(Canvas c, double w, double h, Paint body, Paint eye, Paint outline) {
    // Body oval
    c.drawOval(Rect.fromLTWH(w * 0.1, h * 0.3, w * 0.8, h * 0.4), body);
    c.drawOval(Rect.fromLTWH(w * 0.1, h * 0.3, w * 0.8, h * 0.4), outline);
    // Head
    c.drawOval(Rect.fromLTWH(w * 0.6, h * 0.1, w * 0.35, h * 0.3), body);
    c.drawOval(Rect.fromLTWH(w * 0.6, h * 0.1, w * 0.35, h * 0.3), outline);
    // Eyes
    c.drawCircle(Offset(w * 0.72, h * 0.22), w * 0.055, eye);
    c.drawCircle(Offset(w * 0.88, h * 0.22), w * 0.055, eye);
    // Snout
    c.drawOval(Rect.fromLTWH(w * 0.72, h * 0.32, w * 0.2, h * 0.1), body);
    // Legs
    for (int i = 0; i < 4; i++) {
      c.drawRect(Rect.fromLTWH(w * (0.15 + i * 0.2), h * 0.68, w * 0.1, h * 0.26), body);
    }
    // Tail
    c.drawLine(Offset(w * 0.1, h * 0.5), Offset(w * 0.0, h * 0.25), outline..strokeWidth = 3);
  }

  void _drawUndead(Canvas c, double w, double h, Paint body, Paint eye, Paint outline) {
    // Skull
    c.drawOval(Rect.fromLTWH(w * 0.2, h * 0.05, w * 0.6, h * 0.38), body);
    c.drawOval(Rect.fromLTWH(w * 0.2, h * 0.05, w * 0.6, h * 0.38), outline);
    // Eye sockets (hollow)
    c.drawCircle(Offset(w * 0.35, h * 0.18), w * 0.09, Paint()..color = const Color(0xFF000000));
    c.drawCircle(Offset(w * 0.65, h * 0.18), w * 0.09, Paint()..color = const Color(0xFF000000));
    c.drawCircle(Offset(w * 0.35, h * 0.18), w * 0.06, eye);
    c.drawCircle(Offset(w * 0.65, h * 0.18), w * 0.06, eye);
    // Jaw
    c.drawRect(Rect.fromLTWH(w * 0.25, h * 0.36, w * 0.5, h * 0.1), body);
    // Teeth
    for (int i = 0; i < 5; i++) {
      c.drawRect(Rect.fromLTWH(w * (0.28 + i * 0.09), h * 0.38, w * 0.06, h * 0.08),
          Paint()..color = const Color(0xFFEEEEDD));
    }
    // Ribcage
    c.drawRect(Rect.fromLTWH(w * 0.3, h * 0.48, w * 0.4, h * 0.28), body);
    for (int i = 0; i < 4; i++) {
      c.drawLine(Offset(w * 0.3, h * (0.52 + i * 0.07)),
          Offset(w * 0.7, h * (0.52 + i * 0.07)), outline..strokeWidth = 1);
    }
  }

  void _drawDrake(Canvas c, double w, double h, Paint body, Paint eye, Paint outline) {
    // Body
    c.drawOval(Rect.fromLTWH(w * 0.15, h * 0.35, w * 0.6, h * 0.35), body);
    // Head
    c.drawOval(Rect.fromLTWH(w * 0.58, h * 0.1, w * 0.38, h * 0.28), body);
    c.drawOval(Rect.fromLTWH(w * 0.58, h * 0.1, w * 0.38, h * 0.28), outline);
    c.drawCircle(Offset(w * 0.82, h * 0.2), w * 0.06, eye);
    // Wing
    final path = Path()
      ..moveTo(w * 0.4, h * 0.38)
      ..lineTo(w * 0.05, h * 0.1)
      ..lineTo(w * 0.25, h * 0.38);
    c.drawPath(path, body..style = PaintingStyle.fill);
    c.drawPath(path, outline..style = PaintingStyle.stroke);
    // Tail
    c.drawLine(Offset(w * 0.18, h * 0.55), Offset(w * 0.0, h * 0.8),
        outline..strokeWidth = 4..style = PaintingStyle.stroke);
  }

  @override
  bool shouldRepaint(PortraitPainter old) =>
      old.currentMr != currentMr || old.name != name;
}
