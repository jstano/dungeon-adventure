import 'dice.dart';

enum Kindred {
  human('Human'),
  elf('Elf'),
  dwarf('Dwarf'),
  hobb('Hobb');

  const Kindred(this.label);
  final String label;
}

enum CharClass {
  warrior('Warrior'),
  wizard('Wizard'),
  rogue('Rogue');

  const CharClass(this.label);
  final String label;
}

class Stats {
  int str, intel, luk, con, dex, chr, wiz, spd;

  Stats({
    required this.str,
    required this.intel,
    required this.luk,
    required this.con,
    required this.dex,
    required this.chr,
    required this.wiz,
    required this.spd,
  });

  static Stats roll() => Stats(
        str: roll3d6(),
        intel: roll3d6(),
        luk: roll3d6(),
        con: roll3d6(),
        dex: roll3d6(),
        chr: roll3d6(),
        wiz: roll3d6(),
        spd: roll3d6(),
      );

  /// Apply kindred multipliers (rounded down, minimum 3)
  void applyKindred(Kindred k) {
    switch (k) {
      case Kindred.human:
        break;
      case Kindred.elf:
        intel = (intel * 1.5).floor().clamp(3, 999);
        dex = (dex * 1.5).floor().clamp(3, 999);
        chr = (chr * 1.5).floor().clamp(3, 999);
        con = (con * 0.75).floor().clamp(3, 999);
        break;
      case Kindred.dwarf:
        str = (str * 2).floor().clamp(3, 999);
        con = (con * 2).floor().clamp(3, 999);
        chr = (chr * 0.75).floor().clamp(3, 999);
        break;
      case Kindred.hobb:
        luk = (luk * 1.5).floor().clamp(3, 999);
        dex = (dex * 1.5).floor().clamp(3, 999);
        str = (str * 0.75).floor().clamp(3, 999);
        break;
    }
  }

  Stats copy() => Stats(
        str: str,
        intel: intel,
        luk: luk,
        con: con,
        dex: dex,
        chr: chr,
        wiz: wiz,
        spd: spd,
      );
}

int _adds(int stat) {
  if (stat > 12) return stat - 12;
  if (stat < 9) return stat - 9;
  return 0;
}

class Character {
  final String name;
  final Kindred kindred;
  final CharClass charClass;
  final Stats stats;

  // Base stats (for HP/WIZ tracking)
  final int maxCon;
  final int maxWiz;

  // Equipment
  int weaponDice;
  int weaponAdds;
  int armor; // damage absorbed per round

  // Spells known (for wizards/rogues)
  final List<String> spellsKnown;

  Character({
    required this.name,
    required this.kindred,
    required this.charClass,
    required this.stats,
    this.weaponDice = 2,
    this.weaponAdds = 0,
    this.armor = 0,
  })  : maxCon = stats.con,
        maxWiz = stats.wiz,
        spellsKnown = _defaultSpells(charClass);

  static List<String> _defaultSpells(CharClass c) {
    if (c == CharClass.wizard) {
      return ['oh_go_away', 'poor_baby', 'take_that_you_fiend'];
    }
    if (c == CharClass.rogue) return ['oh_go_away'];
    return [];
  }

  int get personalAdds =>
      _adds(stats.str) +
      _adds(stats.dex) +
      _adds(stats.luk) +
      _adds(stats.spd);

  bool get isAlive => stats.con > 0;

  void takeDamage(int dmg) {
    final effective = (dmg - armor).clamp(0, 9999);
    stats.con = (stats.con - effective).clamp(0, maxCon);
  }

  void heal(int amount) {
    stats.con = (stats.con + amount).clamp(0, maxCon);
  }

  void spendWiz(int amount) {
    stats.wiz = (stats.wiz - amount).clamp(0, maxWiz);
  }

  void restoreWiz(int amount) {
    stats.wiz = (stats.wiz + amount).clamp(0, maxWiz);
  }
}
