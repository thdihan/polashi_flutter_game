import 'dart:math';

import 'package:polashi_engine/polashi_engine.dart';
import 'package:test/test.dart';

List<Player> seats(int n) =>
    [for (var i = 0; i < n; i++) Player(id: 'p$i', name: 'Player $i')];

/// A game with roles seated in [Role] order and p0 leading, so tests can name
/// who does what.
GameState fixedGame(int n) {
  final roles = rolesInPlay(n, Random(1))
    ..sort((a, b) => a.index.compareTo(b.index));
  return GameState(
    players: seats(n),
    roles: {for (var i = 0; i < n; i++) 'p$i': roles[i]},
    phase: GamePhase.roleReveal,
    stage: 0,
    leaderIndex: 0,
  );
}

String holder(GameState s, Role role) =>
    s.roles.entries.firstWhere((e) => e.value == role).key;

GameState everyoneReady(GameState s) {
  for (final p in s.players) {
    s = applyAction(s, p.id, MarkReady(s.stage));
  }
  return s;
}

/// Proposes [team], or the first players in seating order.
GameState propose(GameState s, [List<String>? team]) => applyAction(
    s,
    s.leaderId,
    ProposeTeam(
        s.stage,
        team ??
            [
              for (final p
                  in s.players.take(missionSize(s.players.length, s.round)))
                p.id,
            ]));

/// Votes with the first [approvals] seats in favour.
GameState voteAll(GameState s, {int? approvals}) {
  final stage = s.stage;
  for (final (i, p) in s.players.indexed) {
    s = applyAction(s, p.id,
        VoteOnTeam(stage, approve: i < (approvals ?? s.players.length)));
  }
  return s;
}

/// Plays a full round whose team holds enough reds to betray [betrayals] times.
GameState playRound(GameState s, {int betrayals = 0}) {
  final size = missionSize(s.players.length, s.round);
  final reds = [
    for (final p in s.players)
      if (s.roles[p.id]!.team == Team.red) p.id,
  ];
  final greens = [
    for (final p in s.players)
      if (s.roles[p.id]!.team == Team.green) p.id,
  ];
  final traitors = reds.take(betrayals).toList();
  final team = [...traitors, ...greens.take(size - betrayals)];
  s = voteAll(propose(s, team));
  final stage = s.stage;
  for (final id in team) {
    s = applyAction(
        s, id, PlayMissionCard(stage, betray: traitors.contains(id)));
  }
  return s;
}

Matcher violates(RuleError error) =>
    throwsA(isA<RuleViolation>().having((v) => v.error, 'error', error));
