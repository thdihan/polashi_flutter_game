import 'dart:math';

import 'actions.dart';
import 'roles.dart';
import 'rules.dart';
import 'state.dart';

enum RuleError {
  unknownPlayer,
  staleAction,
  wrongPhase,
  alreadyActed,
  notLeader,
  invalidTeam,
  notOnTeam,
  greenCannotBetray,
  notMirZafar,
  invalidTarget,
}

/// An action the rules don't allow. The game state is unchanged.
final class RuleViolation implements Exception {
  const RuleViolation(this.error);

  final RuleError error;

  @override
  String toString() => 'RuleViolation: ${error.name}';
}

/// Deals the roles and picks the first leader at random.
///
/// [players] are in seating order. Pass a seeded [random] only in tests: the
/// default can't be predicted.
GameState startGame(List<Player> players, {Random? random}) {
  RangeError.checkValueInInterval(
      players.length, minPlayers, maxPlayers, 'players.length');
  final ids = {for (final p in players) p.id};
  if (ids.length != players.length) {
    throw ArgumentError.value(players, 'players', 'Ids must be unique');
  }
  final rng = random ?? Random.secure();
  final deck = rolesInPlay(players.length, rng)..shuffle(rng);
  return GameState(
    players: players,
    roles: {for (final (i, p) in players.indexed) p.id: deck[i]},
    phase: GamePhase.roleReveal,
    stage: 0,
    leaderIndex: rng.nextInt(players.length),
  );
}

/// Applies [action] from [playerId] and returns the new state.
///
/// Throws a [RuleViolation] if the rules don't allow it. The last ballot or
/// mission card resolves the vote or mission at once, so there is never a
/// state waiting for someone to press Continue.
GameState applyAction(GameState state, String playerId, GameAction action) {
  _require(state.roles.containsKey(playerId), RuleError.unknownPlayer);
  _require(action.stage == state.stage, RuleError.staleAction);
  return switch (action) {
    MarkReady() => _markReady(state, playerId),
    DraftTeam(:final team) => _draftTeam(state, playerId, team),
    ProposeTeam(:final team) => _proposeTeam(state, playerId, team),
    VoteOnTeam(:final approve) => _vote(state, playerId, approve),
    PlayMissionCard(:final betray) => _playCard(state, playerId, betray),
    GuessMirMadan(:final target) => _guess(state, playerId, target),
  };
}

GameState _markReady(GameState s, String playerId) {
  _requirePhase(s, GamePhase.roleReveal);
  _require(!s.ready.contains(playerId), RuleError.alreadyActed);
  final ready = {...s.ready, playerId};
  return ready.length < s.players.length
      ? s.copyWith(ready: ready)
      : _moveTo(s.copyWith(ready: ready), GamePhase.teamBuilding);
}

GameState _draftTeam(GameState s, String playerId, List<String> team) {
  _checkTeam(s, playerId, team);
  return s.copyWith(team: team);
}

GameState _proposeTeam(GameState s, String playerId, List<String> team) {
  _checkTeam(s, playerId, team);
  _require(team.length == missionSize(s.players.length, s.round),
      RuleError.invalidTeam);
  return _moveTo(s.copyWith(team: team), GamePhase.teamVote);
}

void _checkTeam(GameState s, String playerId, List<String> team) {
  _requirePhase(s, GamePhase.teamBuilding);
  _require(playerId == s.leaderId, RuleError.notLeader);
  _require(
      team.length <= missionSize(s.players.length, s.round) &&
          team.toSet().length == team.length &&
          team.every(s.roles.containsKey),
      RuleError.invalidTeam);
}

GameState _vote(GameState s, String playerId, bool approve) {
  _requirePhase(s, GamePhase.teamVote);
  _require(!s.votes.containsKey(playerId), RuleError.alreadyActed);
  final votes = {...s.votes, playerId: approve};
  if (votes.length < s.players.length) return s.copyWith(votes: votes);

  final record = TeamVoteRecord(
    round: s.round,
    leaderId: s.leaderId,
    team: s.team,
    // In seating order, so the record doesn't show who voted first.
    votes: {for (final p in s.players) p.id: votes[p.id]!},
  );
  final next = s.copyWith(votes: const {}, teamVotes: [...s.teamVotes, record]);
  if (record.approved) return _moveTo(next, GamePhase.mission);
  if (next.rejections >= maxRejections) {
    return _end(next, EndReason.teamsRejected);
  }
  return _nextLeader(next);
}

GameState _playCard(GameState s, String playerId, bool betray) {
  _requirePhase(s, GamePhase.mission);
  _require(s.team.contains(playerId), RuleError.notOnTeam);
  _require(!s.missionCards.containsKey(playerId), RuleError.alreadyActed);
  _require(!betray || s.roles[playerId]!.team == Team.red,
      RuleError.greenCannotBetray);
  final cards = {...s.missionCards, playerId: betray};
  if (cards.length < s.team.length) return s.copyWith(missionCards: cards);

  final record = MissionRecord(
    round: s.round,
    team: s.team,
    betrayals: cards.values.where((betrayed) => betrayed).length,
    betrayalsNeeded: betrayalsNeeded(s.players.length, s.round),
  );
  final next =
      s.copyWith(missionCards: const {}, missions: [...s.missions, record]);
  if (next.winsFor(Team.red) >= missionsToWin) {
    return _end(next, EndReason.missionsFailed);
  }
  if (next.winsFor(Team.green) >= missionsToWin) {
    return _moveTo(next.copyWith(team: const []), GamePhase.finalGuess);
  }
  return _nextLeader(next);
}

GameState _guess(GameState s, String playerId, String target) {
  _requirePhase(s, GamePhase.finalGuess);
  _require(s.roles[playerId] == Role.mirZafar, RuleError.notMirZafar);
  _require(target != playerId && s.roles.containsKey(target),
      RuleError.invalidTarget);
  return _end(
      s.copyWith(guessedId: target),
      s.roles[target] == Role.mirMadan
          ? EndReason.mirMadanFound
          : EndReason.mirMadanSafe);
}

GameState _nextLeader(GameState s) => _moveTo(
    s.copyWith(
        team: const [], leaderIndex: (s.leaderIndex + 1) % s.players.length),
    GamePhase.teamBuilding);

GameState _end(GameState s, EndReason reason) =>
    _moveTo(s.copyWith(team: const [], endReason: reason), GamePhase.gameOver);

GameState _moveTo(GameState s, GamePhase phase) =>
    s.copyWith(phase: phase, stage: s.stage + 1);

void _requirePhase(GameState s, GamePhase phase) =>
    _require(s.phase == phase, RuleError.wrongPhase);

void _require(bool allowed, RuleError error) {
  if (!allowed) throw RuleViolation(error);
}
