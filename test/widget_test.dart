import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:dungeon_adventure/main.dart';
import 'package:dungeon_adventure/state/game_state.dart';

void main() {
  testWidgets('App launches and shows char create screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => GameState(),
        child: const DungeonApp(),
      ),
    );
    expect(find.text('DUNGEON ADVENTURE'), findsOneWidget);
  });
}
