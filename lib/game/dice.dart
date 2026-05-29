import 'dart:math';

final _rng = Random();

int _d6() => _rng.nextInt(6) + 1;

/// Roll a single die with T&T "explosion": if all dice match, roll again and add.
int roll3d6() {
  final a = _d6(), b = _d6(), c = _d6();
  int total = a + b + c;
  if (a == b && b == c) total += roll3d6();
  return total;
}

int rollNd6(int n) {
  int total = 0;
  for (int i = 0; i < n; i++) { total += _d6(); }
  return total;
}

int roll2d6() => _d6() + _d6();

/// Monster Rating dice: floor(MR/10)+1 dice, adds = floor(MR/2)
({int dice, int adds}) mrDice(int mr) =>
    (dice: mr ~/ 10 + 1, adds: mr ~/ 2);
