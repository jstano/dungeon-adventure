enum ItemType { weapon, armor, consumable }

class ItemDef {
  final String id;
  final String name;
  final ItemType type;
  final int weaponDice;
  final int weaponAdds;
  final int armorValue;
  final int cost;
  final String description;
  final bool requiresWarrior;

  const ItemDef({
    required this.id,
    required this.name,
    required this.type,
    this.weaponDice = 0,
    this.weaponAdds = 0,
    this.armorValue = 0,
    required this.cost,
    required this.description,
    this.requiresWarrior = false,
  });
}

const List<ItemDef> allItems = [
  // Weapons
  ItemDef(
    id: 'dagger',
    name: 'Dagger',
    type: ItemType.weapon,
    weaponDice: 2,
    weaponAdds: 0,
    cost: 10,
    description: '2d6 — a short blade, easy to conceal.',
  ),
  ItemDef(
    id: 'short_sword',
    name: 'Short Sword',
    type: ItemType.weapon,
    weaponDice: 3,
    weaponAdds: 1,
    cost: 25,
    description: '3d6+1 — reliable and quick.',
  ),
  ItemDef(
    id: 'broad_sword',
    name: 'Broad Sword',
    type: ItemType.weapon,
    weaponDice: 5,
    weaponAdds: 2,
    cost: 75,
    description: '5d6+2 — a proper soldier\'s blade.',
    requiresWarrior: true,
  ),
  ItemDef(
    id: 'battle_axe',
    name: 'Battle Axe',
    type: ItemType.weapon,
    weaponDice: 5,
    weaponAdds: 3,
    cost: 80,
    description: '5d6+3 — heavy and brutal.',
    requiresWarrior: true,
  ),
  // Armor
  ItemDef(
    id: 'leather_armor',
    name: 'Leather Armor',
    type: ItemType.armor,
    armorValue: 6,
    cost: 50,
    description: 'Absorbs 6 hits per round.',
  ),
  ItemDef(
    id: 'chain_mail',
    name: 'Chain Mail',
    type: ItemType.armor,
    armorValue: 14,
    cost: 150,
    description: 'Absorbs 14 hits per round.',
    requiresWarrior: true,
  ),
  ItemDef(
    id: 'plate_armor',
    name: 'Plate Armor',
    type: ItemType.armor,
    armorValue: 22,
    cost: 400,
    description: 'Absorbs 22 hits per round.',
    requiresWarrior: true,
  ),
  // Consumables
  ItemDef(
    id: 'healing_potion',
    name: 'Healing Potion',
    type: ItemType.consumable,
    cost: 30,
    description: 'Restores 2d6 CON.',
  ),
];

ItemDef? itemById(String id) {
  try {
    return allItems.firstWhere((i) => i.id == id);
  } catch (_) {
    return null;
  }
}
