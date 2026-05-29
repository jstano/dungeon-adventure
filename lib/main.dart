import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state/game_state.dart';
import 'game_screen.dart';
import 'ui/screens/char_create_screen.dart';
import 'ui/screens/game_over_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => GameState(),
      child: const DungeonApp(),
    ),
  );
}

class DungeonApp extends StatelessWidget {
  const DungeonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dungeon Adventure',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF000011),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF3355AA),
          secondary: Color(0xFF8844AA),
        ),
      ),
      home: const _RootRouter(),
    );
  }
}

class _RootRouter extends StatelessWidget {
  const _RootRouter();

  @override
  Widget build(BuildContext context) {
    final phase = context.watch<GameState>().phase;

    return switch (phase) {
      PhaseCharCreate() => const CharCreateScreen(),
      PhaseGameOver() => const GameOverScreen(victory: false),
      PhaseVictory() => const GameOverScreen(victory: true),
      _ => const Scaffold(
          backgroundColor: Color(0xFF000011),
          body: GameScreen(),
        ),
    };
  }
}
