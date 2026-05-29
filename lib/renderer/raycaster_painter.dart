import 'dart:math';
import 'package:flutter/material.dart';
import '../game/dungeon.dart';

class RaycasterPainter extends CustomPainter {
  final DungeonMap dungeon;
  final double px, py, angle;

  static const int numRays = 120;
  static const double fov = pi / 2.5; // ~72 degrees
  static const double maxDepth = 20.0;

  // EGA-inspired palette
  static const Color _ceiling = Color(0xFF000088);
  static const Color _floor = Color(0xFF553300);

  RaycasterPainter({
    required this.dungeon,
    required this.px,
    required this.py,
    required this.angle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Draw ceiling
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h / 2),
      Paint()..color = _ceiling,
    );
    // Draw floor
    canvas.drawRect(
      Rect.fromLTWH(0, h / 2, w, h / 2),
      Paint()..color = _floor,
    );

    final sliceWidth = w / numRays;

    for (int i = 0; i < numRays; i++) {
      final rayAngle = angle - fov / 2 + (i / numRays) * fov;
      final (dist, cellType) = _castRay(rayAngle);

      // Fish-eye correction
      final corrDist = dist * cos(rayAngle - angle);

      final sliceH = (h / corrDist).clamp(0.0, h * 4);
      final top = (h - sliceH) / 2;

      final paint = Paint()
        ..color = _wallColor(cellType, corrDist);

      canvas.drawRect(
        Rect.fromLTWH(i * sliceWidth, top, sliceWidth + 1, sliceH),
        paint,
      );
    }
  }

  (double, CellType) _castRay(double rayAngle) {
    final cosA = cos(rayAngle);
    final sinA = sin(rayAngle);

    // DDA algorithm
    double dist = 0;
    const double step = 0.05;

    while (dist < maxDepth) {
      dist += step;
      final rx = px + cosA * dist;
      final ry = py + sinA * dist;
      final cx = rx.floor();
      final cy = ry.floor();
      final cell = dungeon.cell(cx, cy);
      if (cell == CellType.wall || cell == CellType.door) {
        return (dist, cell);
      }
    }
    return (maxDepth, CellType.wall);
  }

  Color _wallColor(CellType cellType, double dist) {
    final brightness = (1.0 - (dist / maxDepth)).clamp(0.1, 1.0);
    if (cellType == CellType.door) {
      // Doors: dark brown
      return Color.fromARGB(
        255,
        (0x88 * brightness).round(),
        (0x44 * brightness).round(),
        (0x11 * brightness).round(),
      );
    }
    // Regular walls: gray
    final v = (0xAA * brightness).round().clamp(0, 255);
    return Color.fromARGB(255, v, v, v);
  }

  @override
  bool shouldRepaint(RaycasterPainter old) =>
      old.px != px || old.py != py || old.angle != angle;
}
