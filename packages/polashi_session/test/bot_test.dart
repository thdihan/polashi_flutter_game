import 'dart:math';

import 'package:polashi_engine/polashi_engine.dart';
import 'package:polashi_session/polashi_session.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  test('bots fill the seats and play a game with a person', () async {
    final host = HostSession.create(hostName: 'Anika', botThinkingTime: quick);
    addTearDown(host.end);
    final me = host.joinAsHost();
    for (var i = 0; i < 9; i++) {
      host.addBot();
    }
    expect(host.addBot, throwsStateError);
    await reach(me, (s) => s.lobby?.canStart ?? false);
    final players = me.state.lobby!.players;
    expect(players.where((p) => p.isBot), hasLength(9));
    expect({for (final p in players) p.name}, hasLength(10));

    autoplay(me, Random(1));
    host.start();
    await reach(me, (s) => s.view?.phase == GamePhase.gameOver);
  });

  test('bots come back with a saved game', () async {
    final store = MemoryStore();
    final host = HostSession.create(
        hostName: 'Host', store: store, botThinkingTime: quick);
    final me = host.joinAsHost();
    for (var i = 0; i < 4; i++) {
      host.addBot();
    }
    await reach(me, (s) => s.lobby?.canStart ?? false);
    host.start();
    await reach(me, (s) => s.view?.actedIds.length == 4);
    await host.suspend();
    await me.close();

    final again = (await HostSession.resume(store, botThinkingTime: quick))!;
    addTearDown(again.end);
    final meAgain = again.joinAsHost();
    autoplay(meAgain, Random(2));
    await reach(meAgain, (s) => s.view?.phase == GamePhase.gameOver);
  });

  test('bots always move legally and both sides can win', () {
    final wins = {Team.green: 0, Team.red: 0};
    for (var seed = 0; seed < 1200; seed++) {
      final random = Random(seed);
      final n = 5 + seed % 6;
      var s = startGame(
          [for (var i = 0; i < n; i++) Player(id: 'p$i', name: '$i')],
          random: random);
      while (s.phase != GamePhase.gameOver) {
        final view = s.players
            .map((p) => PlayerView.of(s, p.id))
            .firstWhere((v) => v.mustAct);
        s = applyAction(s, view.playerId, botMove(view, random));
      }
      wins.update(s.endReason!.winner, (n) => n + 1);
    }
    printOnFailure('$wins');
    expect(wins[Team.green], greaterThan(200));
    expect(wins[Team.red], greaterThan(200));
  });
}
