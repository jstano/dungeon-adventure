import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'state/game_state.dart';
import 'renderer/raycaster_painter.dart';
import 'renderer/minimap_painter.dart';
import 'ui/hud_panel.dart';
import 'ui/message_log.dart';
import 'ui/action_bar.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusNode.requestFocus());
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _handleKey(KeyEvent event) {
    if (event is! KeyDownEvent) return;
    final gs = context.read<GameState>();
    if (gs.phase is! PhaseExploring) return;

    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowUp:
      case LogicalKeyboardKey.keyW:
        gs.moveForward();
        break;
      case LogicalKeyboardKey.arrowDown:
      case LogicalKeyboardKey.keyS:
        gs.moveBackward();
        break;
      case LogicalKeyboardKey.arrowLeft:
      case LogicalKeyboardKey.keyA:
        gs.turnLeft();
        break;
      case LogicalKeyboardKey.arrowRight:
      case LogicalKeyboardKey.keyD:
        gs.turnRight();
        break;
      case LogicalKeyboardKey.keyR:
        gs.rest();
        break;
      case LogicalKeyboardKey.keyI:
        gs.openInventory();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final gs = context.watch<GameState>();

    return KeyboardListener(
      focusNode: _focusNode,
      onKeyEvent: _handleKey,
      child: Column(
        children: [
          // Main game area
          Expanded(
            flex: 7,
            child: Row(
              children: [
                // Dungeon view (left, ~62%)
                Expanded(
                  flex: 62,
                  child: _DungeonView(gs: gs),
                ),
                // HUD panel (right, ~38%)
                Expanded(
                  flex: 38,
                  child: const HudPanel(),
                ),
              ],
            ),
          ),
          // Message log
          SizedBox(
            height: 90,
            child: const MessageLog(),
          ),
          // Action bar
          const ActionBar(),
        ],
      ),
    );
  }
}

class _DungeonView extends StatelessWidget {
  final GameState gs;
  const _DungeonView({required this.gs});

  @override
  Widget build(BuildContext context) {
    final pos = gs.playerPos;
    // Player position as double (center of tile)
    final px = pos.x + 0.5;
    final py = pos.y + 0.5;

    return ClipRect(
      child: Stack(
        children: [
          // Raycaster fills the panel
          Positioned.fill(
            child: CustomPaint(
              painter: RaycasterPainter(
                dungeon: gs.dungeon,
                px: px,
                py: py,
                angle: gs.facingAngle,
              ),
            ),
          ),
          // Mini-map overlay (bottom-left)
          Positioned(
            left: 8,
            bottom: 8,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF445566)),
                color: const Color(0xCC000000),
              ),
              child: CustomPaint(
                painter: MinimapPainter(
                  dungeon: gs.dungeon,
                  px: px,
                  py: py,
                  angle: gs.facingAngle,
                ),
              ),
            ),
          ),
          // Compass / facing label
          Positioned(
            top: 8,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                _compassLabel(gs.facingAngle),
                style: const TextStyle(
                  color: Color(0x99FFFFFF),
                  fontFamily: 'monospace',
                  fontSize: 11,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _compassLabel(double angle) {
    const dirs = ['E', 'SE', 'S', 'SW', 'W', 'NW', 'N', 'NE'];
    final idx = ((angle / (pi * 2 / 8)).round() % 8 + 8) % 8;
    return dirs[idx];
  }
}
