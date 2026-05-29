import 'character.dart';
import 'monsters.dart';
import 'dice.dart';
import '../data/spell_data.dart';

class SpellResult {
  final bool success;
  final bool fled;
  final String log;
  const SpellResult({required this.success, required this.fled, required this.log});
}

SpellResult castSpell(String spellId, Character caster, Monster? target) {
  final spell = spellById(spellId);
  if (spell == null) return SpellResult(success: false, fled: false, log: 'Unknown spell.');

  if (caster.stats.wiz < spell.wizCost) {
    return SpellResult(
      success: false,
      fled: false,
      log: 'Not enough WIZ to cast ${spell.name}! (need ${spell.wizCost}, have ${caster.stats.wiz})',
    );
  }

  caster.spendWiz(spell.wizCost);

  switch (spell.effect) {
    case 'flee':
      return SpellResult(
        success: true,
        fled: true,
        log: '${spell.name}! The ${target?.name ?? 'monster'} loses interest. You escape! (-${spell.wizCost} WIZ)',
      );

    case 'heal':
      final healed = rollNd6(1) + (caster.stats.wiz ~/ 4);
      caster.heal(healed);
      return SpellResult(
        success: true,
        fled: false,
        log: '${spell.name}! You heal $healed CON. (HP: ${caster.stats.con}/${caster.maxCon}) (-${spell.wizCost} WIZ)',
      );

    case 'damage':
      if (target == null) {
        return SpellResult(success: false, fled: false, log: 'No target for ${spell.name}.');
      }
      final dmg = caster.stats.wiz;
      target.takeDamage(dmg);
      final extra = target.isAlive
          ? '(MR: ${target.currentMr})'
          : '${target.name} is slain!';
      return SpellResult(
        success: true,
        fled: false,
        log: '${spell.name}! You deal $dmg damage to ${target.name}. $extra (-${spell.wizCost} WIZ)',
      );

    default:
      return SpellResult(success: false, fled: false, log: 'Unknown spell effect.');
  }
}
