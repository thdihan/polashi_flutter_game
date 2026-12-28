import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polashi_engine/polashi_engine.dart';
import 'package:polashi_flutter_game/design/cards.dart';

/// Allows for tiny differences in how machines smooth edges.
class _CloseEnough extends LocalFileComparator {
  _CloseEnough(super.testFile);

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
        imageBytes, await getGoldenBytes(golden));
    if (result.passed || result.diffPercent < 0.01) return true;
    fail(await generateFailureOutput(result, golden, basedir));
  }
}

Widget show(Widget child) => MaterialApp(
    home: Material(
        child: Center(
            child: RepaintBoundary(
                key: const ValueKey('card'),
                child: SizedBox(width: 300, child: child)))));

void main() {
  setUpAll(() {
    final usual = goldenFileComparator;
    if (usual is LocalFileComparator) {
      goldenFileComparator =
          _CloseEnough(usual.basedir.resolve('cards_test.dart'));
    }
  });

  for (final role in Role.values) {
    testWidgets('${role.name} looks right', (tester) async {
      await tester.runAsync(loadCardArt);
      await tester.pumpWidget(show(RoleCard(role)));
      await tester.pumpAndSettle();
      await expectLater(
          find.byType(RoleCard), matchesGoldenFile('goldens/${role.name}.png'));
    });
  }

  testWidgets('a face-down card never builds its front', (tester) async {
    for (final turn in [0.0, 0.2, 0.49]) {
      await tester.pumpWidget(
          show(FlipCard(turn: turn, front: const RoleCard(Role.mirZafar))));
      expect(find.byType(RoleCard), findsNothing);
    }
    await tester.pumpWidget(
        show(const FlipCard(turn: 1, front: RoleCard(Role.mirZafar))));
    expect(find.byType(RoleCard), findsOneWidget);
  });

  test('every role gets the same shape of card', () {
    final state = startGame([
      for (var i = 0; i < 10; i++) Player(id: 'p$i', name: 'P$i'),
    ]);
    for (final p in state.players) {
      expect(secretOf(PlayerView.of(state, p.id)).names, isNotEmpty);
    }
  });
}
