import 'dart:convert';

import 'package:polashi_engine/polashi_engine.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  test('play starts once everyone is ready', () {
    var s = fixedGame(5);
    for (final p in s.players.take(4)) {
      s = applyAction(s, p.id, MarkReady(s.stage));
    }
    expect(s.phase, GamePhase.roleReveal);
    expect(() => applyAction(s, 'p0', MarkReady(s.stage)),
        violates(RuleError.alreadyActed));
    s = applyAction(s, 'p4', MarkReady(s.stage));
    expect(s.phase, GamePhase.teamBuilding);
    expect(s.round, 1);
  });

  group('team building', () {
    final s = everyoneReady(fixedGame(5));

    test('drafts are visible and can be changed', () {
      var d = applyAction(s, 'p0', DraftTeam(s.stage, ['p1']));
      expect(d.team, ['p1']);
      d = applyAction(d, 'p0', DraftTeam(d.stage, []));
      expect(d.team, isEmpty);
      expect(d.phase, GamePhase.teamBuilding);
    });

    test('only the leader picks', () {
      expect(() => applyAction(s, 'p1', ProposeTeam(s.stage, ['p0', 'p1'])),
          violates(RuleError.notLeader));
      expect(() => applyAction(s, 'p1', DraftTeam(s.stage, ['p0'])),
          violates(RuleError.notLeader));
    });

    test('refuses a wrong size, a repeat or a stranger', () {
      for (final team in [
        ['p0'],
        ['p0', 'p1', 'p2'],
        ['p0', 'p0'],
        ['p0', 'nobody'],
      ]) {
        expect(() => propose(s, team), violates(RuleError.invalidTeam));
      }
    });
  });

  group('team vote', () {
    test('approval sends the team', () {
      final s = voteAll(propose(everyoneReady(fixedGame(5))), approvals: 3);
      expect(s.phase, GamePhase.mission);
      expect(s.team, ['p0', 'p1']);
      expect(s.teamVotes.single.approved, isTrue);
    });

    test('a tie rejects and passes leadership on', () {
      final s = voteAll(propose(everyoneReady(fixedGame(6))), approvals: 3);
      expect(s.phase, GamePhase.teamBuilding);
      expect(s.leaderId, 'p1');
      expect(s.rejections, 1);
      expect(s.team, isEmpty);
      expect(s.round, 1);
    });

    test('nobody votes twice', () {
      var s = propose(everyoneReady(fixedGame(5)));
      s = applyAction(s, 'p0', VoteOnTeam(s.stage, approve: true));
      expect(() => applyAction(s, 'p0', VoteOnTeam(s.stage, approve: false)),
          violates(RuleError.alreadyActed));
    });

    test('a late tap does not count in the next vote', () {
      final first = propose(everyoneReady(fixedGame(5)));
      final second = propose(voteAll(first, approvals: 0));
      expect(second.phase, GamePhase.teamVote);
      expect(
          () =>
              applyAction(second, 'p0', VoteOnTeam(first.stage, approve: true)),
          violates(RuleError.staleAction));
    });

    test('five rejections in a round give red the game', () {
      var s = everyoneReady(fixedGame(5));
      for (var i = 0; i < 4; i++) {
        s = voteAll(propose(s), approvals: 0);
        expect(s.phase, GamePhase.teamBuilding);
      }
      s = voteAll(propose(s), approvals: 0);
      expect(s.phase, GamePhase.gameOver);
      expect(s.endReason, EndReason.teamsRejected);
      expect(s.endReason!.winner, Team.red);
      expect(s.rejections, 5);
    });

    test('the rejection count starts again each round', () {
      var s = everyoneReady(fixedGame(5));
      for (var i = 0; i < 4; i++) {
        s = voteAll(propose(s), approvals: 0);
      }
      s = playRound(s);
      expect(s.round, 2);
      expect(s.rejections, 0);
    });
  });

  group('mission', () {
    test('one betrayal fails it', () {
      final s = playRound(everyoneReady(fixedGame(5)), betrayals: 1);
      expect(s.missions.single.winner, Team.red);
      expect(s.missions.single.betrayals, 1);
      expect(s.round, 2);
      expect(s.leaderId, 'p1');
    });

    test('round 4 with 7 players survives one betrayal but not two', () {
      var s = everyoneReady(fixedGame(7));
      s = playRound(s);
      s = playRound(s, betrayals: 1);
      s = playRound(s, betrayals: 1);
      expect(playRound(s, betrayals: 1).missions.last.winner, Team.green);
      expect(playRound(s, betrayals: 2).missions.last.winner, Team.red);
    });

    test('greens cannot betray, and outsiders cannot play', () {
      final s = voteAll(propose(everyoneReady(fixedGame(5))));
      expect(() => applyAction(s, 'p0', PlayMissionCard(s.stage, betray: true)),
          violates(RuleError.greenCannotBetray));
      expect(
          () => applyAction(s, 'p4', PlayMissionCard(s.stage, betray: false)),
          violates(RuleError.notOnTeam));
    });

    test('reds may stay loyal', () {
      final start = everyoneReady(fixedGame(5));
      final zafar = holder(start, Role.mirZafar);
      var s = voteAll(propose(start, [zafar, 'p0']));
      final stage = s.stage;
      s = applyAction(s, zafar, PlayMissionCard(stage, betray: false));
      s = applyAction(s, 'p0', PlayMissionCard(stage, betray: false));
      expect(s.missions.single.winner, Team.green);
    });

    test('three failures end the game without a guess', () {
      var s = everyoneReady(fixedGame(5));
      for (var i = 0; i < 3; i++) {
        s = playRound(s, betrayals: 1);
      }
      expect(s.phase, GamePhase.gameOver);
      expect(s.endReason, EndReason.missionsFailed);
      expect(s.round, 3);
    });
  });

  group('final guess', () {
    var s = everyoneReady(fixedGame(5));
    for (var i = 0; i < 3; i++) {
      s = playRound(s);
    }
    final zafar = holder(s, Role.mirZafar);
    GameState guess(String by, String target) =>
        applyAction(s, by, GuessMirMadan(s.stage, target));

    test('follows three green missions', () {
      expect(s.phase, GamePhase.finalGuess);
      expect(s.endReason, isNull);
    });

    test('finding Mir Madan steals the win', () {
      final end = guess(zafar, holder(s, Role.mirMadan));
      expect(end.endReason, EndReason.mirMadanFound);
      expect(end.endReason!.winner, Team.red);
    });

    test('a wrong guess gives green the win', () {
      final end = guess(zafar, holder(s, Role.mohonlal));
      expect(end.endReason, EndReason.mirMadanSafe);
      expect(end.endReason!.winner, Team.green);
      expect(end.guessedId, holder(s, Role.mohonlal));
    });

    test('only Mir Zafar guesses, and never himself or a stranger', () {
      expect(() => guess(holder(s, Role.ghoshetiBegum), 'p0'),
          violates(RuleError.notMirZafar));
      expect(() => guess(zafar, zafar), violates(RuleError.invalidTarget));
      expect(() => guess(zafar, 'nobody'), violates(RuleError.invalidTarget));
    });
  });

  test('refuses strangers and actions from another phase', () {
    final s = fixedGame(5);
    expect(() => applyAction(s, 'nobody', MarkReady(s.stage)),
        violates(RuleError.unknownPlayer));
    expect(() => applyAction(s, 'p0', VoteOnTeam(s.stage, approve: true)),
        violates(RuleError.wrongPhase));
  });

  test('actions survive JSON, and malformed ones are refused', () {
    for (final action in const <GameAction>[
      MarkReady(1),
      DraftTeam(2, ['a']),
      ProposeTeam(3, ['a', 'b']),
      VoteOnTeam(4, approve: true),
      PlayMissionCard(5, betray: true),
      GuessMirMadan(6, 'a'),
    ]) {
      final json = jsonEncode(action.toJson());
      final back = GameAction.fromJson(jsonDecode(json));
      expect(back.runtimeType, action.runtimeType);
      expect(jsonEncode(back.toJson()), json);
    }
    for (final bad in [
      null,
      'ready',
      <String, Object?>{},
      {'type': 'ready'},
      {'type': 'vote', 'stage': 1, 'approve': 'yes'},
      {
        'type': 'propose',
        'stage': 1,
        'team': [1, 2]
      },
      {'type': 'cheat', 'stage': 1},
    ]) {
      expect(() => GameAction.fromJson(bad), throwsFormatException);
    }
  });

  test('refuses a save from another version', () {
    final json = fixedGame(5).toJson()..['version'] = 99;
    expect(() => GameState.fromJson(json), throwsFormatException);
  });
}
