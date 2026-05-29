import 'package:flutter/painting.dart';

enum MonsterShape { humanoid, beast, undead, drake }

class MonsterAppearance {
  final Color bodyColor;
  final Color eyeColor;
  final MonsterShape shape;
  const MonsterAppearance(this.bodyColor, this.eyeColor, this.shape);
}

class MonsterDef {
  final String id;
  final String name;
  final int baseMr;
  final MonsterAppearance appearance;
  final String flavorText;

  const MonsterDef({
    required this.id,
    required this.name,
    required this.baseMr,
    required this.appearance,
    required this.flavorText,
  });
}

class Monster {
  final MonsterDef def;
  int currentMr;

  Monster(this.def) : currentMr = def.baseMr;

  String get name => def.name;
  MonsterAppearance get appearance => def.appearance;
  bool get isAlive => currentMr > 0;

  void takeDamage(int dmg) {
    currentMr = (currentMr - dmg).clamp(0, def.baseMr);
  }
}
