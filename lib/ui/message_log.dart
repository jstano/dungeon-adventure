import 'package:flutter/material.dart';
import '../state/game_state.dart';
import 'package:provider/provider.dart';

class MessageLog extends StatelessWidget {
  const MessageLog({super.key});

  @override
  Widget build(BuildContext context) {
    final log = context.watch<GameState>().messageLog;
    return Container(
      color: const Color(0xFF0A0A0A),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListView.builder(
        reverse: true,
        itemCount: log.length,
        itemBuilder: (_, i) => Text(
          log[i],
          style: const TextStyle(
            color: Color(0xFFCCCCCC),
            fontSize: 12,
            fontFamily: 'monospace',
          ),
        ),
      ),
    );
  }
}
