import 'dart:math';
import 'package:flutter/material.dart';
import '../game/dungeon.dart';

class MinimapPainter extends CustomPainter {
  final DungeonMap dungeon;
  final double px, py, angle;

  static const Color _wallColor = Color(0xFF444444);
  static const Color _floorColor = Color(0xFF111111);
  static const Color _doorColor = Color(0xFF774422);
  static const Color _stairsColor = Color(0xFFAA8800);
  static const Color _playerColor = Color(0xFFFFFF00);

  MinimapPainter({
    required this.dungeon,
    required this.px,
    required this.py,
    required this.angle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cellW = size.width / dungeon.width;
    final cellH = size.height / dungeon.height;

    final wallPaint = Paint()..color = _wallColor;
    final floorPaint = Paint()..color = _floorColor;
    final doorPaint = Paint()..color = _doorColor;
    final stairsPaint = Paint()..color = _stairsColor;

    for (int y = 0; y < dungeon.height; y++) {
      for (int x = 0; x < dungeon.width; x++) {
        final rect = Rect.fromLTWH(x * cellW, y * cellH, cellW, cellH);
        switch (dungeon.cell(x, y)) {
          case CellType.wall:
            canvas.drawRect(rect, wallPaint);
          case CellType.floor:
            canvas.drawRect(rect, floorPaint);
          case CellType.door:
            canvas.drawRect(rect, doorPaint);
          case CellType.stairs:
            canvas.drawRect(rect, stairsPaint);
        }
      }
    }

    // Player dot
    final dotX = px * cellW;
    final dotY = py * cellH;
    final dotR = cellW * 0.8;
    canvas.drawCircle(
      Offset(dotX, dotY),
      dotR,
      Paint()..color = _playerColor,
    );

    // Direction indicator
    final lineLen = cellW * 1.8;
    canvas.drawLine(
      Offset(dotX, dotY),
      Offset(dotX + cos(angle) * lineLen, dotY + sin(angle) * lineLen),
      Paint()
        ..color = _playerColor
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(MinimapPainter old) =>
      old.px != px || old.py != py || old.angle != angle;
}
