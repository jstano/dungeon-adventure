import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/game_state.dart';

class GameOverScreen extends StatelessWidget {
  final bool victory;
  const GameOverScreen({super.key, required this.victory});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              victory ? 'VICTORY!' : 'YOU HAVE DIED',
              style: TextStyle(
                color: victory ? const Color(0xFFFFDD00) : const Color(0xFFFF2200),
                fontFamily: 'monospace',
                fontSize: 36,
                letterSpacing: 6,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              victory
                  ? 'You have conquered the dungeon.\nLegends will sing of your deeds.'
                  : 'The dungeon claims another victim.\nDarkness closes in.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFFAAAAAA),
                fontFamily: 'monospace',
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => context.read<GameState>().newGame(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF223366),
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              ),
              child: const Text(
                'PLAY AGAIN',
                style: TextStyle(
                    fontFamily: 'monospace', fontSize: 16, letterSpacing: 2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
