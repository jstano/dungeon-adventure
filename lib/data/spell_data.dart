class SpellDef {
  final String id;
  final String name;
  final int wizCost;
  final String description;
  final String effect; // 'flee', 'heal', 'damage'
  final int power;

  const SpellDef({
    required this.id,
    required this.name,
    required this.wizCost,
    required this.description,
    required this.effect,
    required this.power,
  });
}

const List<SpellDef> allSpells = [
  SpellDef(
    id: 'oh_go_away',
    name: 'Oh Go Away',
    wizCost: 4,
    description: 'Magically compels the monster to lose interest in you.',
    effect: 'flee',
    power: 0,
  ),
  SpellDef(
    id: 'poor_baby',
    name: 'Poor Baby',
    wizCost: 4,
    description: 'Heals 1d6 + WIZ/4 points of CON.',
    effect: 'heal',
    power: 6,
  ),
  SpellDef(
    id: 'take_that_you_fiend',
    name: 'Take That You Fiend',
    wizCost: 6,
    description: 'Blasts the monster with arcane force equal to your WIZ.',
    effect: 'damage',
    power: 0, // actual damage = caster WIZ
  ),
];

SpellDef? spellById(String id) {
  try {
    return allSpells.firstWhere((s) => s.id == id);
  } catch (_) {
    return null;
  }
}
