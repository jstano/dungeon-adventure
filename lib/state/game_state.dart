import 'dart:math';
import 'package:flutter/foundation.dart';
import '../game/character.dart';
import '../game/dungeon.dart';
import '../game/monsters.dart';
import '../game/combat.dart';
import '../game/spells.dart';
import '../data/item_data.dart';

sealed class GamePhase {}
class PhaseCharCreate extends GamePhase {}
class PhaseExploring extends GamePhase {}
class PhaseCombat extends GamePhase {}
class PhaseInventory extends GamePhase {}
class PhaseGameOver extends GamePhase {}
class PhaseVictory extends GamePhase {}

class GameState extends ChangeNotifier {
  GamePhase phase = PhaseCharCreate();

  Character? player;
  DungeonMap dungeon = buildStarterDungeon();
  Position playerPos = const Position(1, 1);
  // Facing angle in radians (0 = east/+x)
  double facingAngle = 0.0;
  int dungeonLevel = 1;

  Monster? currentMonster;
  final List<String> messageLog = [];

  // inventory (item IDs)
  final List<String> inventory = [];

  void log(String msg) {
    messageLog.insert(0, msg);
    if (messageLog.length > 50) messageLog.removeLast();
    notifyListeners();
  }

  // ─── Character Creation ───────────────────────────────────────────────────

  void startGame(Character c) {
    player = c;
    // Give starting gear by class
    switch (c.charClass) {
      case CharClass.warrior:
        c.weaponDice = 3;
        c.weaponAdds = 1;
        c.armor = 6;
        inventory.addAll(['short_sword', 'leather_armor']);
        break;
      case CharClass.wizard:
        c.weaponDice = 2;
        c.weaponAdds = 0;
        inventory.add('dagger');
        break;
      case CharClass.rogue:
        c.weaponDice = 2;
        c.weaponAdds = 1;
        inventory.add('dagger');
        break;
    }
    playerPos = const Position(1, 1);
    facingAngle = 0.0;
    phase = PhaseExploring();
    log('Welcome, ${c.name} the ${c.kindred.label} ${c.charClass.label}!');
    log('You stand at the entrance to the dungeon. Your personal adds: ${c.personalAdds}');
    notifyListeners();
  }

  // ─── Movement ─────────────────────────────────────────────────────────────

  static const double _turnAngle = pi / 2;

  void turnLeft() {
    facingAngle = (facingAngle - _turnAngle) % (2 * pi);
    notifyListeners();
  }

  void turnRight() {
    facingAngle = (facingAngle + _turnAngle) % (2 * pi);
    notifyListeners();
  }

  void moveForward() => _move(cos(facingAngle).round(), sin(facingAngle).round());
  void moveBackward() => _move(-cos(facingAngle).round(), -sin(facingAngle).round());

  void _move(int dx, int dy) {
    if (phase is! PhaseExploring) return;
    final np = playerPos.move(dx, dy);
    if (!dungeon.isWalkable(np.x, np.y)) {
      log('A wall blocks your path.');
      return;
    }
    playerPos = np;

    if (dungeon.cell(np.x, np.y) == CellType.stairs) {
      log('You descend deeper into the dungeon...');
      dungeonLevel++;
      dungeon = buildStarterDungeon(); // TODO: level-gen
      playerPos = const Position(1, 1);
      notifyListeners();
      return;
    }

    final monster = rollEncounter(dungeonLevel);
    if (monster != null) {
      currentMonster = monster;
      phase = PhaseCombat();
      log('A ${monster.name} blocks your path! (MR: ${monster.currentMr})');
    }
    notifyListeners();
  }

  // ─── Combat ───────────────────────────────────────────────────────────────

  void combatAttack() {
    if (phase is! PhaseCombat || currentMonster == null || player == null) return;
    final result = resolveRound(player!, currentMonster!);
    log(result.log);
    if (result.playerDied) {
      phase = PhaseGameOver();
      log('You have been slain. Game over.');
    } else if (result.playerWon) {
      _combatVictory();
    }
    notifyListeners();
  }

  void combatFlee() {
    if (phase is! PhaseCombat || player == null) return;
    final msg = attemptFlee(player!);
    log(msg);
    if (msg.contains('successfully')) {
      _endCombat();
    } else if (!player!.isAlive) {
      phase = PhaseGameOver();
      log('You have been slain. Game over.');
    }
    notifyListeners();
  }

  void castSpellInCombat(String spellId) {
    if (phase is! PhaseCombat || player == null) return;
    final result = castSpell(spellId, player!, currentMonster);
    log(result.log);
    if (result.fled) {
      _endCombat();
    } else if (currentMonster != null && !currentMonster!.isAlive) {
      _combatVictory();
    } else if (!player!.isAlive) {
      phase = PhaseGameOver();
    }
    notifyListeners();
  }

  void _combatVictory() {
    log('Victory! You defeated ${currentMonster!.name}.');
    // XP/reward: restore some WIZ
    if (player != null) {
      final restore = (currentMonster!.def.baseMr ~/ 10).clamp(1, 5);
      player!.restoreWiz(restore);
      log('You recover $restore WIZ from the effort.');
    }
    _endCombat();
    // Check win condition
    if (dungeonLevel >= 3) {
      phase = PhaseVictory();
      log('You have conquered the dungeon! You are a legend.');
    }
  }

  void _endCombat() {
    currentMonster = null;
    phase = PhaseExploring();
  }

  // ─── Rest ─────────────────────────────────────────────────────────────────

  void rest() {
    if (phase is! PhaseExploring || player == null) return;
    final p = player!;
    p.heal((p.maxCon * 0.25).round().clamp(1, 99));
    p.restoreWiz((p.maxWiz * 0.5).round().clamp(1, 99));
    log('You rest. HP: ${p.stats.con}/${p.maxCon}  WIZ: ${p.stats.wiz}/${p.maxWiz}');
    // 30% chance of ambush while resting
    final ambush = rollEncounter(dungeonLevel);
    if (ambush != null) {
      currentMonster = ambush;
      phase = PhaseCombat();
      log('Ambushed! A ${ambush.name} attacks while you rest!');
    }
    notifyListeners();
  }

  // ─── Inventory ────────────────────────────────────────────────────────────

  void openInventory() {
    if (phase is! PhaseExploring) return;
    phase = PhaseInventory();
    notifyListeners();
  }

  void closeInventory() {
    phase = PhaseExploring();
    notifyListeners();
  }

  void useItem(String itemId) {
    if (player == null) return;
    final def = itemById(itemId);
    if (def == null) return;

    switch (def.type) {
      case ItemType.consumable:
        if (def.id == 'healing_potion') {
          final healed = (Random().nextInt(6) + 1) + (Random().nextInt(6) + 1);
          player!.heal(healed);
          inventory.remove(itemId);
          log('You drink the ${def.name} and heal $healed CON. (HP: ${player!.stats.con}/${player!.maxCon})');
        }
        break;
      case ItemType.weapon:
        player!.weaponDice = def.weaponDice;
        player!.weaponAdds = def.weaponAdds;
        log('You equip the ${def.name}. (${def.weaponDice}d6+${def.weaponAdds})');
        break;
      case ItemType.armor:
        player!.armor = def.armorValue;
        log('You equip ${def.name}. (Absorbs ${def.armorValue} hits)');
        break;
    }
    notifyListeners();
  }

  // ─── New game ─────────────────────────────────────────────────────────────

  void newGame() {
    player = null;
    dungeon = buildStarterDungeon();
    playerPos = const Position(1, 1);
    facingAngle = 0.0;
    dungeonLevel = 1;
    currentMonster = null;
    messageLog.clear();
    inventory.clear();
    phase = PhaseCharCreate();
    notifyListeners();
  }
}
