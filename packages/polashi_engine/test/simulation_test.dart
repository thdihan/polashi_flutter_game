import 'dart:convert';
import 'dart:math';

import 'package:polashi_engine/polashi_engine.dart';
import 'package:test/test.dart';

import 'helpers.dart';

/// Picks a random legal move from the view alone, as a phone would.
GameAction randomMove(PlayerView v, Random random, double approveRate) {
  switch (v.phase) {
    case GamePhase.roleReveal:
      return MarkReady(v.stage);
    case GamePhase.teamBuilding:
      final ids = [for (final p in v.players) p.id]..shuffle(random);
      return ProposeTeam(v.stage, ids.take(v.teamSize).toList());
    case GamePhase.teamVote:
      return VoteOnTeam(v.stage, approve: random.nextDouble() < approveRate);
    case GamePhase.mission:
      return PlayMissionCard(v.stage,
          betray: v.role.team == Team.red && random.nextBool());
    case GamePhase.finalGuess:
      final others = [
        for (final p in v.players)
          if (p.id != v.playerId) p.id,
      ];
      return GuessMirMadan(v.stage, others[random.nextInt(others.length)]);
    case GamePhase.gameOver:
      throw StateError('The game is over');
  }
}

void checkInvariants(GameState s) {
  final green = s.winsFor(Team.green), red = s.winsFor(Team.red);
  expect(green, lessThanOrEqualTo(3));
  expect(red, lessThanOrEqualTo(3));
  expect(s.missions.length, lessThanOrEqualTo(5));
  expect(s.round, inInclusiveRange(1, 5));
  expect(s.rejections, lessThanOrEqualTo(5));
  expect(s.endReason != null, s.phase == GamePhase.gameOver);
  if (s.phase == GamePhase.finalGuess) expect(green, 3);
  if (s.endReason == EndReason.missionsFailed) expect(red, 3);
}

void main() {
  for (var n = 5; n <= 10; n++) {
    test('1000 random games with $n players all finish legally', () {
      final endings = <EndReason>{};
      for (var seed = 0; seed < 1000; seed++) {
        final random = Random(seed * 100 + n);
        final approveRate = 0.3 + random.nextDouble() * 0.6;
        var s = startGame(seats(n), random: random);
        var moves = 0;
        while (s.phase != GamePhase.gameOver) {
          final waiting = [
            for (final p in s.players)
              if (PlayerView.of(s, p.id).mustAct) p.id,
          ];
          expect(waiting, isNotEmpty, reason: 'stuck in ${s.phase}');
          final id = waiting[random.nextInt(waiting.length)];
          final before = s.stage;
          s = applyAction(
              s, id, randomMove(PlayerView.of(s, id), random, approveRate));
          expect(s.stage - before, inInclusiveRange(0, 1));
          checkInvariants(s);
          expect(++moves, lessThan(1000));

          if (seed < 20) {
            // The host can save and resume, and views survive the network.
            final saved = jsonEncode(s.toJson());
            s = GameState.fromJson(jsonDecode(saved) as Map<String, Object?>);
            expect(jsonEncode(s.toJson()), saved);
            final view = jsonEncode(PlayerView.of(s, id).toJson());
            final back =
                PlayerView.fromJson(jsonDecode(view) as Map<String, Object?>);
            expect(jsonEncode(back.toJson()), view);
          }
        }
        endings.add(s.endReason!);
      }
      expect(endings, EndReason.values.toSet());
    });
  }
}
