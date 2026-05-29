import 'character.dart';
import 'monsters.dart';
import 'dice.dart';

class CombatResult {
  final bool playerWon;
  final bool playerFled;
  final bool playerDied;
  final int playerRoll;
  final int monsterRoll;
  final int damage;
  final String log;

  const CombatResult({
    required this.playerWon,
    required this.playerFled,
    required this.playerDied,
    required this.playerRoll,
    required this.monsterRoll,
    required this.damage,
    required this.log,
  });
}

CombatResult resolveRound(Character player, Monster monster) {
  // Player attack roll
  final pDice = rollNd6(player.weaponDice);
  final pTotal = pDice + player.weaponAdds + player.personalAdds;

  // Monster attack roll
  final mInfo = mrDice(monster.currentMr);
  final mDice = rollNd6(mInfo.dice);
  final mTotal = mDice + mInfo.adds;

  final buf = StringBuffer();
  buf.write('You roll $pTotal (${player.weaponDice}d6+${player.weaponAdds + player.personalAdds}). ');
  buf.write('${monster.name} rolls $mTotal (${mInfo.dice}d6+${mInfo.adds}). ');

  if (pTotal >= mTotal) {
    final diff = pTotal - mTotal;
    monster.takeDamage(diff);
    buf.write('You deal $diff damage! (MR: ${monster.currentMr})');
    if (!monster.isAlive) {
      buf.write(' ${monster.name} is slain!');
    }
    return CombatResult(
      playerWon: !monster.isAlive,
      playerFled: false,
      playerDied: false,
      playerRoll: pTotal,
      monsterRoll: mTotal,
      damage: diff,
      log: buf.toString(),
    );
  } else {
    final diff = mTotal - pTotal;
    final beforeCon = player.stats.con;
    player.takeDamage(diff);
    final actualDmg = beforeCon - player.stats.con;
    buf.write('${monster.name} deals $actualDmg damage! (HP: ${player.stats.con}/${player.maxCon})');
    return CombatResult(
      playerWon: false,
      playerFled: false,
      playerDied: !player.isAlive,
      playerRoll: pTotal,
      monsterRoll: mTotal,
      damage: actualDmg,
      log: buf.toString(),
    );
  }
}

/// Saving throw: 2d6 + LUK vs spite number. Returns true on success.
bool savingThrow(Character player, int spiteNumber) {
  final roll = roll2d6() + player.stats.luk;
  return roll >= spiteNumber;
}

/// Attempt to flee: saving throw vs spite 15.
/// Returns log message.
String attemptFlee(Character player) {
  final success = savingThrow(player, 15);
  if (success) {
    return 'You flee successfully!';
  } else {
    // Take spite damage: 1d6
    final spite = rollNd6(1);
    player.takeDamage(spite);
    return 'You fail to flee and take $spite spite damage! (HP: ${player.stats.con}/${player.maxCon})';
  }
}
