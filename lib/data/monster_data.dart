import 'package:flutter/painting.dart';
import '../game/monsters.dart';

const List<MonsterDef> allMonsters = [
  MonsterDef(
    id: 'goblin',
    name: 'Goblin',
    baseMr: 20,
    appearance: MonsterAppearance(
      Color(0xFF4A7C3F),
      Color(0xFFFF4400),
      MonsterShape.humanoid,
    ),
    flavorText: 'A sneering green goblin with a rusty knife.',
  ),
  MonsterDef(
    id: 'giant_rat',
    name: 'Giant Rat',
    baseMr: 14,
    appearance: MonsterAppearance(
      Color(0xFF7A6050),
      Color(0xFFFF0000),
      MonsterShape.beast,
    ),
    flavorText: 'A rat the size of a dog, teeth yellow and sharp.',
  ),
  MonsterDef(
    id: 'skeleton',
    name: 'Skeleton',
    baseMr: 24,
    appearance: MonsterAppearance(
      Color(0xFFE0D8C8),
      Color(0xFF00AAFF),
      MonsterShape.undead,
    ),
    flavorText: 'Bones held together by dark magic, eye sockets glowing blue.',
  ),
  MonsterDef(
    id: 'troll',
    name: 'Cave Troll',
    baseMr: 50,
    appearance: MonsterAppearance(
      Color(0xFF3A5A2A),
      Color(0xFFFFAA00),
      MonsterShape.humanoid,
    ),
    flavorText: 'A massive troll, knuckles dragging on the stone floor.',
  ),
  MonsterDef(
    id: 'dark_elf',
    name: 'Dark Elf',
    baseMr: 36,
    appearance: MonsterAppearance(
      Color(0xFF2A1A4A),
      Color(0xFFFF00FF),
      MonsterShape.humanoid,
    ),
    flavorText: 'A lithe dark elf with a poisoned blade and cold smile.',
  ),
  MonsterDef(
    id: 'cave_bear',
    name: 'Cave Bear',
    baseMr: 60,
    appearance: MonsterAppearance(
      Color(0xFF5A3A1A),
      Color(0xFFFF6600),
      MonsterShape.beast,
    ),
    flavorText: 'A hulking cave bear, swiping claws like meat hooks.',
  ),
];
