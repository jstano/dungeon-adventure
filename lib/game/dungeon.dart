import 'dart:math';
import '../data/monster_data.dart';
import 'monsters.dart';

const int kMapSize = 20;

class Position {
  final int x, y;
  const Position(this.x, this.y);

  Position move(int dx, int dy) => Position(x + dx, y + dy);

  @override
  bool operator ==(Object other) =>
      other is Position && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);
}

enum CellType { wall, floor, door, stairs }

class DungeonMap {
  final List<List<CellType>> grid;
  final int width;
  final int height;

  DungeonMap(this.grid)
      : width = grid[0].length,
        height = grid.length;

  CellType cell(int x, int y) {
    if (x < 0 || y < 0 || x >= width || y >= height) return CellType.wall;
    return grid[y][x];
  }

  bool isWalkable(int x, int y) {
    final c = cell(x, y);
    return c == CellType.floor || c == CellType.door || c == CellType.stairs;
  }
}

/// Returns the starter 20×20 dungeon. 0=wall, 1=floor, 2=door, 3=stairs.
DungeonMap buildStarterDungeon() {
  final raw = [
    [1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1],
    [1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1],
    [1,0,1,1,1,1,1,1,0,1,1,1,1,1,0,1,1,1,0,1],
    [1,0,1,0,0,0,0,1,0,1,0,0,0,1,0,1,0,0,0,1],
    [1,0,1,0,1,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1],
    [1,0,2,0,0,0,0,2,0,2,0,1,0,2,0,2,0,1,0,1],
    [1,0,1,0,1,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1],
    [1,0,1,0,0,0,0,1,0,1,0,0,0,1,0,1,0,0,0,1],
    [1,0,1,1,1,1,1,1,0,1,1,1,1,1,0,1,1,1,0,1],
    [1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1],
    [1,0,1,1,1,1,1,1,0,1,1,1,1,1,0,1,1,1,1,1],
    [1,0,1,0,0,0,0,1,0,1,0,0,0,1,0,0,0,0,0,1],
    [1,0,1,0,1,1,0,1,0,1,0,1,0,1,1,1,0,1,0,1],
    [1,0,2,0,0,0,0,2,0,2,0,0,0,2,0,0,0,1,0,1],
    [1,0,1,0,1,1,0,1,0,1,0,1,0,1,1,1,0,1,0,1],
    [1,0,1,0,0,0,0,1,0,1,0,0,0,1,0,0,0,0,0,1],
    [1,0,1,1,1,1,1,1,0,1,1,1,1,1,0,1,1,1,1,1],
    [1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1],
    [1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,3,1],
    [1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1],
  ];

  final grid = raw.map((row) {
    return row.map((v) {
      switch (v) {
        case 0: return CellType.wall;
        case 2: return CellType.door;
        case 3: return CellType.stairs;
        default: return CellType.floor;
      }
    }).toList();
  }).toList();

  return DungeonMap(grid);
}

/// Rolls a random encounter (20% chance per step).
Monster? rollEncounter(int dungeonLevel) {
  final rng = Random();
  if (rng.nextDouble() > 0.20) return null;

  // Filter monsters appropriate to level
  final eligible = allMonsters.where((m) {
    if (dungeonLevel == 1) return m.baseMr <= 30;
    if (dungeonLevel == 2) return m.baseMr <= 50;
    return true;
  }).toList();

  if (eligible.isEmpty) return null;
  final def = eligible[rng.nextInt(eligible.length)];
  return Monster(def);
}
