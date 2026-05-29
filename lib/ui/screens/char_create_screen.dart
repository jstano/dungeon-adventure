import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../game/character.dart';
import '../../state/game_state.dart';

class CharCreateScreen extends StatefulWidget {
  const CharCreateScreen({super.key});

  @override
  State<CharCreateScreen> createState() => _CharCreateScreenState();
}

class _CharCreateScreenState extends State<CharCreateScreen> {
  Stats? _stats;
  Kindred _kindred = Kindred.human;
  CharClass _class = CharClass.warrior;
  final _nameCtrl = TextEditingController(text: 'Thorin');

  @override
  void initState() {
    super.initState();
    _rollStats();
  }

  void _rollStats() {
    setState(() => _stats = Stats.roll());
  }

  Stats get _appliedStats {
    final s = _stats!.copy();
    s.applyKindred(_kindred);
    return s;
  }

  int get _personalAdds {
    final s = _appliedStats;
    int adds = 0;
    for (final stat in [s.str, s.dex, s.luk, s.spd]) {
      if (stat > 12) adds += stat - 12;
      if (stat < 9) adds += stat - 9;
    }
    return adds;
  }

  @override
  Widget build(BuildContext context) {
    if (_stats == null) return const SizedBox.shrink();
    final applied = _appliedStats;

    return Scaffold(
      backgroundColor: const Color(0xFF000011),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 500),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Title
              const Text(
                'DUNGEON ADVENTURE',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFFFFDD00),
                  fontFamily: 'monospace',
                  fontSize: 22,
                  letterSpacing: 4,
                ),
              ),
              const Text(
                'CHARACTER CREATION',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF8888FF),
                  fontFamily: 'monospace',
                  fontSize: 14,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 20),

              // Name
              TextField(
                controller: _nameCtrl,
                style: const TextStyle(color: Colors.white, fontFamily: 'monospace'),
                decoration: const InputDecoration(
                  labelText: 'NAME',
                  labelStyle: TextStyle(color: Colors.grey, fontFamily: 'monospace'),
                  enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.blueGrey)),
                  focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.blue)),
                ),
              ),
              const SizedBox(height: 16),

              // Kindred & Class row
              Row(children: [
                Expanded(child: _buildDropdown<Kindred>(
                  label: 'KINDRED',
                  value: _kindred,
                  values: Kindred.values,
                  labelOf: (k) => k.label,
                  onChanged: (k) => setState(() => _kindred = k!),
                )),
                const SizedBox(width: 12),
                Expanded(child: _buildDropdown<CharClass>(
                  label: 'CLASS',
                  value: _class,
                  values: CharClass.values,
                  labelOf: (c) => c.label,
                  onChanged: (c) => setState(() => _class = c!),
                )),
              ]),
              const SizedBox(height: 16),

              // Stats grid
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFF334466)),
                  color: const Color(0xFF050518),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('STATS (3d6, explosions)',
                            style: TextStyle(color: Colors.grey, fontFamily: 'monospace', fontSize: 11)),
                        Text('Personal Adds: +$_personalAdds',
                            style: TextStyle(
                                color: _personalAdds >= 0 ? const Color(0xFF44FF44) : Colors.red,
                                fontFamily: 'monospace',
                                fontSize: 11)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _statsGrid(applied),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _rollStats,
                icon: const Icon(Icons.casino, color: Colors.yellow, size: 16),
                label: const Text('REROLL STATS',
                    style: TextStyle(color: Colors.yellow, fontFamily: 'monospace')),
              ),
              const SizedBox(height: 16),

              // Confirm
              ElevatedButton(
                onPressed: _confirm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF223366),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: Color(0xFF4466AA)),
                ),
                child: const Text(
                  'ENTER THE DUNGEON',
                  style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 15,
                      color: Colors.white,
                      letterSpacing: 2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statsGrid(Stats s) {
    final entries = [
      ('STR', s.str, _stats!.str),
      ('INT', s.intel, _stats!.intel),
      ('LUK', s.luk, _stats!.luk),
      ('CON', s.con, _stats!.con),
      ('DEX', s.dex, _stats!.dex),
      ('CHR', s.chr, _stats!.chr),
      ('WIZ', s.wiz, _stats!.wiz),
      ('SPD', s.spd, _stats!.spd),
    ];
    return Wrap(
      spacing: 12,
      runSpacing: 6,
      children: entries.map((e) {
        final changed = e.$2 != e.$3;
        return SizedBox(
          width: 80,
          child: Row(children: [
            Text('${e.$1}:', style: const TextStyle(color: Colors.grey, fontFamily: 'monospace', fontSize: 12)),
            const SizedBox(width: 4),
            Text(
              '${e.$2}',
              style: TextStyle(
                color: changed
                    ? (e.$2 > e.$3 ? const Color(0xFF44FF44) : const Color(0xFFFF4444))
                    : Colors.white,
                fontFamily: 'monospace',
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ]),
        );
      }).toList(),
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T value,
    required List<T> values,
    required String Function(T) labelOf,
    required ValueChanged<T?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontFamily: 'monospace', fontSize: 11)),
        const SizedBox(height: 4),
        DropdownButtonFormField<T>(
          initialValue: value,
          dropdownColor: const Color(0xFF0A0A22),
          style: const TextStyle(color: Colors.white, fontFamily: 'monospace'),
          decoration: const InputDecoration(
            enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.blueGrey)),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          items: values
              .map((v) => DropdownMenuItem(
                    value: v,
                    child: Text(labelOf(v)),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  void _confirm() {
    if (_nameCtrl.text.trim().isEmpty) return;
    final stats = _appliedStats;
    final char = Character(
      name: _nameCtrl.text.trim(),
      kindred: _kindred,
      charClass: _class,
      stats: stats,
    );
    context.read<GameState>().startGame(char);
  }
}
