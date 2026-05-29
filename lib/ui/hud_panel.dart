import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/game_state.dart';
import '../renderer/portrait_painter.dart';

class HudPanel extends StatelessWidget {
  const HudPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final gs = context.watch<GameState>();
    final player = gs.player;

    return Container(
      color: const Color(0xFF050510),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Monster portrait or dungeon floor label
          Expanded(
            flex: 5,
            child: _PortraitArea(gs: gs),
          ),
          const Divider(color: Colors.grey, height: 1),
          // Character stats
          Expanded(
            flex: 5,
            child: player == null
                ? const SizedBox.shrink()
                : _StatPanel(player: player, gs: gs),
          ),
        ],
      ),
    );
  }
}

class _PortraitArea extends StatelessWidget {
  final GameState gs;
  const _PortraitArea({required this.gs});

  @override
  Widget build(BuildContext context) {
    final monster = gs.currentMonster;
    if (monster == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'DUNGEON LEVEL ${gs.dungeonLevel}',
              style: const TextStyle(
                color: Color(0xFF5566AA),
                fontFamily: 'monospace',
                fontSize: 11,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 8),
            const Icon(Icons.location_on, color: Color(0xFF334477), size: 40),
          ],
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(4),
          child: Text(
            monster.name.toUpperCase(),
            style: const TextStyle(
              color: Color(0xFFFF4444),
              fontFamily: 'monospace',
              fontSize: 12,
              letterSpacing: 1,
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: CustomPaint(
              painter: PortraitPainter(
                appearance: monster.appearance,
                name: monster.name,
                currentMr: monster.currentMr,
                maxMr: monster.def.baseMr,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('MR:', style: TextStyle(color: Colors.grey, fontSize: 11)),
              _Bar(current: monster.currentMr, max: monster.def.baseMr, color: Colors.red),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatPanel extends StatelessWidget {
  final dynamic player;
  final GameState gs;
  const _StatPanel({required this.player, required this.gs});

  @override
  Widget build(BuildContext context) {
    final p = player;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${p.name}',
            style: const TextStyle(
              color: Color(0xFFFFDD44),
              fontFamily: 'monospace',
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            '${p.kindred.label} ${p.charClass.label}',
            style: const TextStyle(color: Color(0xFF8899AA), fontSize: 11, fontFamily: 'monospace'),
          ),
          const SizedBox(height: 6),
          Row(children: [
            const Text('HP ', style: TextStyle(color: Colors.grey, fontSize: 11)),
            Expanded(child: _Bar(current: p.stats.con, max: p.maxCon, color: Colors.green)),
            const SizedBox(width: 4),
            Text('${p.stats.con}/${p.maxCon}',
                style: const TextStyle(color: Colors.white, fontSize: 10, fontFamily: 'monospace')),
          ]),
          if (p.maxWiz > 0) ...[
            const SizedBox(height: 2),
            Row(children: [
              const Text('WIZ', style: TextStyle(color: Colors.grey, fontSize: 11)),
              Expanded(child: _Bar(current: p.stats.wiz, max: p.maxWiz, color: Colors.blue)),
              const SizedBox(width: 4),
              Text('${p.stats.wiz}/${p.maxWiz}',
                  style: const TextStyle(color: Colors.white, fontSize: 10, fontFamily: 'monospace')),
            ]),
          ],
          const SizedBox(height: 6),
          _statGrid(p),
        ],
      ),
    );
  }

  Widget _statGrid(dynamic p) {
    final stats = [
      ('STR', p.stats.str), ('INT', p.stats.intel), ('LUK', p.stats.luk),
      ('CON', p.stats.con), ('DEX', p.stats.dex), ('CHR', p.stats.chr),
      ('WIZ', p.stats.wiz), ('SPD', p.stats.spd),
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 2,
      children: stats.map((s) => Text(
        '${s.$1}:${s.$2}',
        style: TextStyle(
          color: s.$2 >= 15
              ? const Color(0xFFFFDD44)
              : s.$2 <= 6
                  ? const Color(0xFFFF4444)
                  : const Color(0xFFAABBCC),
          fontSize: 10,
          fontFamily: 'monospace',
        ),
      )).toList(),
    );
  }
}

class _Bar extends StatelessWidget {
  final int current, max;
  final Color color;
  const _Bar({required this.current, required this.max, required this.color});

  @override
  Widget build(BuildContext context) {
    final fraction = max > 0 ? (current / max).clamp(0.0, 1.0) : 0.0;
    return LayoutBuilder(builder: (_, constraints) {
      return Container(
        height: 10,
        width: constraints.maxWidth,
        decoration: BoxDecoration(
          color: const Color(0xFF222222),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: FractionallySizedBox(
          widthFactor: fraction,
          alignment: Alignment.centerLeft,
          child: Container(color: color.withValues(alpha: 0.8)),
        ),
      );
    });
  }
}
