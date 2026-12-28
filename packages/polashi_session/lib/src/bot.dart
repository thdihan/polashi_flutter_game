import 'dart:async';
import 'dart:math';

import 'package:polashi_engine/polashi_engine.dart';

import 'client_session.dart';

const _botNames = [
  'Anika', 'Tuhin', 'Mitu', 'Sohel', 'Rupa', 'Kabir', 'Shila', 'Babu', 'Jui', //
];

/// A name no one in [taken] has.
String botName(Iterable<String> taken) {
  final used = {for (final name in taken) name.toLowerCase()};
  return _botNames.firstWhere((name) => !used.contains(name.toLowerCase()),
      orElse: () => 'Bot');
}

/// Plays one seat by itself.
///
/// It gets the same [PlayerView] as a person's phone, so it can't cheat.
final class Bot {
  Bot(this.session, {required Random random, required this.thinkingTime})
      : _random = random {
    session.states.listen(_consider, onDone: () => _timer?.cancel());
    _consider(session.state);
  }

  final ClientSession session;
  final Random _random;

  /// The longest it waits before acting, so the table can follow along.
  final Duration thinkingTime;
  Timer? _timer;

  void _consider(ClientState state) {
    final mustAct =
        state.status == ClientStatus.online && (state.view?.mustAct ?? false);
    if (!mustAct) {
      _timer?.cancel();
      _timer = null;
      return;
    }
    // Other players' moves arrive meanwhile and shouldn't restart the wait.
    _timer ??= Timer(thinkingTime * (0.35 + 0.65 * _random.nextDouble()), () {
      _timer = null;
      final view = session.state.view;
      if (view != null && view.mustAct) session.act(botMove(view, _random));
    });
  }
}

/// A sensible move for the player [v] belongs to, which must have one to make.
GameAction botMove(PlayerView v, Random random) => switch (v.phase) {
      GamePhase.roleReveal => MarkReady(v.stage),
      GamePhase.teamBuilding => ProposeTeam(v.stage, _pickTeam(v, random)),
      GamePhase.teamVote => VoteOnTeam(v.stage, approve: _likes(v, random)),
      GamePhase.mission =>
        PlayMissionCard(v.stage, betray: _betrays(v, random)),
      GamePhase.finalGuess => GuessMirMadan(v.stage, _guess(v, random)),
      GamePhase.gameOver => throw StateError('The game is over'),
    };

Set<String> _knownTraitors(PlayerView v) =>
    v.knowledge?.kind == KnowledgeKind.traitors
        ? v.knowledge!.playerIds.toSet()
        : const {};

/// Every set of reds a green thinks possible, with how likely each is.
///
/// At most 210 sets, so checking them all is quick.
List<(Set<String>, double)> _theories(PlayerView v) {
  final known = _knownTraitors(v);
  final candidates = v.knowledge?.kind == KnowledgeKind.mirMadanCandidates
      ? v.knowledge!.playerIds
      : const <String>[];
  final unknown = [
    for (final p in v.players)
      if (p.id != v.playerId && !known.contains(p.id)) p.id,
  ];

  double likelihood(Set<String> reds) {
    // One of Mohonlal's two is Mir Madan and the other is red.
    if (candidates.isNotEmpty && candidates.where(reds.contains).length != 1) {
      return 0;
    }
    var chance = 1.0;
    for (final m in v.missions) {
      final onTeam = m.team.where(reds.contains).length;
      if (m.betrayals > onTeam) return 0;
      chance *= pow(0.75, m.betrayals) * pow(0.25, onTeam - m.betrayals);
    }
    return chance;
  }

  final result = <(Set<String>, double)>[];
  void choose(int from, Set<String> reds) {
    if (reds.length == redCountFor(v.players.length)) {
      final chance = likelihood(reds);
      if (chance > 0) result.add((reds, chance));
      return;
    }
    for (var i = from; i < unknown.length; i++) {
      choose(i + 1, {...reds, unknown[i]});
    }
  }

  choose(0, known);
  return result;
}

/// The chance that [team] has no reds on it.
double _cleanChance(List<(Set<String>, double)> theories, List<String> team) {
  var clean = 0.0, total = 0.0;
  for (final (reds, chance) in theories) {
    total += chance;
    if (!team.any(reds.contains)) clean += chance;
  }
  return total == 0 ? 0 : clean / total;
}

List<String> _pickTeam(PlayerView v, Random random) {
  final others = [
    for (final p in v.players)
      if (p.id != v.playerId) p.id,
  ]..shuffle(random);
  // Reds bring greens along, so that one betrayal hides among them.
  final traitors = _knownTraitors(v);
  final theories = v.role.team == Team.green
      ? _theories(v)
      : const <(Set<String>, double)>[];
  final trust = {
    for (final id in others)
      id: v.role.team == Team.red
          ? (traitors.contains(id) ? 0.0 : 1.0)
          : _cleanChance(theories, [id]),
  };
  others.sort((a, b) => trust[b]!.compareTo(trust[a]!));
  return [v.playerId, ...others.take(v.teamSize - 1)];
}

bool _likes(PlayerView v, Random random) {
  final lastChance = v.rejections == maxRejections - 1;
  if (v.role.team == Team.red) {
    final friends = {v.playerId, ..._knownTraitors(v)};
    if (v.team.any(friends.contains)) return random.nextDouble() < 0.85;
    return random.nextDouble() < (lastChance ? 0.1 : 0.35);
  }
  // Another rejection would hand red the game.
  if (lastChance || v.leaderId == v.playerId) return true;
  final theories = _theories(v);
  final mine = _cleanChance(theories, _pickTeam(v, random));
  final theirs = _cleanChance(theories, v.team);
  // Happy with a team nearly as safe as the one they would pick themselves.
  return random.nextDouble() <
      (theirs >= mine * 0.7 && theirs > 0 ? 0.92 : 0.12);
}

bool _betrays(PlayerView v, Random random) {
  if (v.role.team == Team.green) return false;
  final wins = v.missions.where((m) => m.winner == Team.green).length;
  final losses = v.missions.length - wins;
  if (wins == missionsToWin - 1 || losses == missionsToWin - 1) return true;
  // Early on, sometimes lie low to earn trust.
  return random.nextDouble() < (v.round == 1 ? 0.4 : 0.75);
}

String _guess(PlayerView v, Random random) {
  final friends = {v.playerId, ..._knownTraitors(v)};
  final suspects = [
    for (final p in v.players)
      if (!friends.contains(p.id)) p.id,
  ]..shuffle(random);
  // Mir Madan tends to turn down teams that have traitors on them, but so may
  // anyone, so this only tips the odds.
  int insight(String id) => v.teamVotes
      .where((t) => t.votes[id] == !t.team.any(friends.contains))
      .length;
  final best = suspects.reduce((a, b) => insight(b) > insight(a) ? b : a);
  return random.nextBool() ? best : suspects.first;
}
