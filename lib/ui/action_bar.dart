import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/game_state.dart';
import '../data/spell_data.dart';

class ActionBar extends StatelessWidget {
  const ActionBar({super.key});

  @override
  Widget build(BuildContext context) {
    final gs = context.watch<GameState>();

    if (gs.phase is PhaseExploring) {
      return _ExploreBar();
    } else if (gs.phase is PhaseCombat) {
      return _CombatBar();
    } else if (gs.phase is PhaseInventory) {
      return _InventoryBar();
    }
    return const SizedBox.shrink();
  }
}

class _ExploreBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final gs = context.read<GameState>();
    return Container(
      color: const Color(0xFF111111),
      padding: const EdgeInsets.all(6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _btn('↺', () => gs.turnLeft(), tooltip: 'Turn Left'),
          _btn('↑', () => gs.moveForward(), tooltip: 'Move Forward'),
          _btn('↻', () => gs.turnRight(), tooltip: 'Turn Right'),
          _btn('↓', () => gs.moveBackward(), tooltip: 'Move Backward'),
          const VerticalDivider(color: Colors.grey),
          _btn('Rest', () => gs.rest(), color: Colors.teal),
          _btn('Inv', () => gs.openInventory(), color: Colors.blueGrey),
        ],
      ),
    );
  }
}

class _CombatBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final gs = context.watch<GameState>();
    final player = gs.player;
    final spells = player?.spellsKnown ?? [];

    return Container(
      color: const Color(0xFF1A0000),
      padding: const EdgeInsets.all(6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _btn('Attack', () => context.read<GameState>().combatAttack(),
              color: Colors.red),
          _btn('Flee', () => context.read<GameState>().combatFlee(),
              color: Colors.orange),
          ...spells.map((id) {
            final spell = spellById(id);
            if (spell == null) return const SizedBox.shrink();
            return _btn(
              spell.name,
              () => context.read<GameState>().castSpellInCombat(id),
              color: Colors.purple,
              tooltip: '${spell.description} (${spell.wizCost} WIZ)',
            );
          }),
        ],
      ),
    );
  }
}

class _InventoryBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final gs = context.watch<GameState>();
    return Container(
      color: const Color(0xFF001111),
      padding: const EdgeInsets.all(6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          _btn('Close', () => gs.closeInventory(), color: Colors.grey),
          const SizedBox(width: 8),
          ...gs.inventory.map((id) => Padding(
                padding: const EdgeInsets.only(right: 6),
                child: _btn(id, () => gs.useItem(id), color: Colors.blueGrey),
              )),
          if (gs.inventory.isEmpty)
            const Text('  (empty)', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}

Widget _btn(String label, VoidCallback onTap,
    {Color color = Colors.grey, String? tooltip}) {
  final btn = ElevatedButton(
    onPressed: onTap,
    style: ElevatedButton.styleFrom(
      backgroundColor: color.withValues(alpha: 0.3),
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      textStyle: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
      side: BorderSide(color: color.withValues(alpha: 0.6)),
    ),
    child: Text(label),
  );
  if (tooltip != null) {
    return Tooltip(message: tooltip, child: btn);
  }
  return btn;
}
