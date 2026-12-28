import 'roles.dart';
import 'rules.dart';

enum GamePhase {
  /// Everyone looks at their role and marks themselves ready.
  roleReveal,

  /// The leader picks a team.
  teamBuilding,

  /// Everyone votes on the team.
  teamVote,

  /// The team plays Loyal or Betray cards.
  mission,

  /// Green has won three missions. Mir Zafar looks for Mir Madan.
  finalGuess,

  gameOver,
}

enum EndReason {
  missionsFailed(Team.red),
  teamsRejected(Team.red),
  mirMadanFound(Team.red),
  mirMadanSafe(Team.green);

  const EndReason(this.winner);

  final Team winner;
}

final class Player {
  const Player({required this.id, required this.name});

  final String id;
  final String name;

  Map<String, Object?> toJson() => {'id': id, 'name': name};

  factory Player.fromJson(Map<String, Object?> json) =>
      Player(id: json['id'] as String, name: json['name'] as String);
}

/// A finished team vote. Every ballot is public once all are in.
final class TeamVoteRecord {
  TeamVoteRecord({
    required this.round,
    required this.leaderId,
    required List<String> team,
    required Map<String, bool> votes,
  })  : team = List.unmodifiable(team),
        votes = Map.unmodifiable(votes);

  final int round;
  final String leaderId;
  final List<String> team;
  final Map<String, bool> votes;

  bool get approved => isApproved(votes.values);

  Map<String, Object?> toJson() =>
      {'round': round, 'leaderId': leaderId, 'team': team, 'votes': votes};

  factory TeamVoteRecord.fromJson(Map<String, Object?> json) => TeamVoteRecord(
        round: json['round'] as int,
        leaderId: json['leaderId'] as String,
        team: (json['team'] as List).cast<String>(),
        votes: (json['votes'] as Map).cast<String, bool>(),
      );
}

/// A finished mission. It keeps only how many betrayed, never who.
final class MissionRecord {
  MissionRecord({
    required this.round,
    required List<String> team,
    required this.betrayals,
    required this.betrayalsNeeded,
  }) : team = List.unmodifiable(team);

  final int round;
  final List<String> team;
  final int betrayals;
  final int betrayalsNeeded;

  Team get winner => betrayals >= betrayalsNeeded ? Team.red : Team.green;

  Map<String, Object?> toJson() => {
        'round': round,
        'team': team,
        'betrayals': betrayals,
        'betrayalsNeeded': betrayalsNeeded,
      };

  factory MissionRecord.fromJson(Map<String, Object?> json) => MissionRecord(
        round: json['round'] as int,
        team: (json['team'] as List).cast<String>(),
        betrayals: json['betrayals'] as int,
        betrayalsNeeded: json['betrayalsNeeded'] as int,
      );
}

/// The whole truth about a game, secrets included.
///
/// Only the host holds this. Other phones get a `PlayerView`.
final class GameState {
  GameState({
    required List<Player> players,
    required Map<String, Role> roles,
    required this.phase,
    required this.stage,
    required this.leaderIndex,
    Set<String> ready = const {},
    List<String> team = const [],
    Map<String, bool> votes = const {},
    Map<String, bool> missionCards = const {},
    List<TeamVoteRecord> teamVotes = const [],
    List<MissionRecord> missions = const [],
    this.guessedId,
    this.endReason,
  })  : players = List.unmodifiable(players),
        roles = Map.unmodifiable(roles),
        ready = Set.unmodifiable(ready),
        team = List.unmodifiable(team),
        votes = Map.unmodifiable(votes),
        missionCards = Map.unmodifiable(missionCards),
        teamVotes = List.unmodifiable(teamVotes),
        missions = List.unmodifiable(missions);

  static const _saveVersion = 1;

  /// In seating order, which is also the order leadership passes.
  final List<Player> players;
  final Map<String, Role> roles;
  final GamePhase phase;

  /// Goes up by one each time play moves on, so late taps can be spotted.
  final int stage;
  final int leaderIndex;
  final Set<String> ready;

  /// The leader's draft while building, then the team being voted on or sent.
  final List<String> team;

  /// Ballots so far, by player: true approves.
  final Map<String, bool> votes;

  /// Mission cards so far, by player: true betrays.
  final Map<String, bool> missionCards;
  final List<TeamVoteRecord> teamVotes;
  final List<MissionRecord> missions;

  /// Who Mir Zafar named, once he has.
  final String? guessedId;
  final EndReason? endReason;

  String get leaderId => players[leaderIndex].id;

  /// The round being played, from 1. Once the missions are over it stays on
  /// the last one played.
  int get round => switch (phase) {
        GamePhase.finalGuess => missions.length,
        GamePhase.gameOver when endReason != EndReason.teamsRejected =>
          missions.length,
        _ => missions.length + 1,
      };

  /// Teams turned down so far in this round.
  int get rejections =>
      teamVotes.where((v) => v.round == round && !v.approved).length;

  int winsFor(Team team) => missions.where((m) => m.winner == team).length;

  GameState copyWith({
    GamePhase? phase,
    int? stage,
    int? leaderIndex,
    Set<String>? ready,
    List<String>? team,
    Map<String, bool>? votes,
    Map<String, bool>? missionCards,
    List<TeamVoteRecord>? teamVotes,
    List<MissionRecord>? missions,
    String? guessedId,
    EndReason? endReason,
  }) =>
      GameState(
        players: players,
        roles: roles,
        phase: phase ?? this.phase,
        stage: stage ?? this.stage,
        leaderIndex: leaderIndex ?? this.leaderIndex,
        ready: ready ?? this.ready,
        team: team ?? this.team,
        votes: votes ?? this.votes,
        missionCards: missionCards ?? this.missionCards,
        teamVotes: teamVotes ?? this.teamVotes,
        missions: missions ?? this.missions,
        guessedId: guessedId ?? this.guessedId,
        endReason: endReason ?? this.endReason,
      );

  /// For the host's saved game. Holds every secret, so never send it.
  Map<String, Object?> toJson() => {
        'version': _saveVersion,
        'players': [for (final p in players) p.toJson()],
        'roles': {for (final e in roles.entries) e.key: e.value.name},
        'phase': phase.name,
        'stage': stage,
        'leaderIndex': leaderIndex,
        'ready': [...ready],
        'team': team,
        'votes': votes,
        'missionCards': missionCards,
        'teamVotes': [for (final v in teamVotes) v.toJson()],
        'missions': [for (final m in missions) m.toJson()],
        'guessedId': guessedId,
        'endReason': endReason?.name,
      };

  factory GameState.fromJson(Map<String, Object?> json) {
    if (json['version'] != _saveVersion) {
      throw FormatException('Unknown save version: ${json['version']}');
    }
    final endReason = json['endReason'] as String?;
    return GameState(
      players: [
        for (final p in json['players'] as List)
          Player.fromJson((p as Map).cast()),
      ],
      roles: {
        for (final e in (json['roles'] as Map).cast<String, String>().entries)
          e.key: Role.values.byName(e.value),
      },
      phase: GamePhase.values.byName(json['phase'] as String),
      stage: json['stage'] as int,
      leaderIndex: json['leaderIndex'] as int,
      ready: (json['ready'] as List).cast<String>().toSet(),
      team: (json['team'] as List).cast<String>(),
      votes: (json['votes'] as Map).cast<String, bool>(),
      missionCards: (json['missionCards'] as Map).cast<String, bool>(),
      teamVotes: [
        for (final v in json['teamVotes'] as List)
          TeamVoteRecord.fromJson((v as Map).cast()),
      ],
      missions: [
        for (final m in json['missions'] as List)
          MissionRecord.fromJson((m as Map).cast()),
      ],
      guessedId: json['guessedId'] as String?,
      endReason: endReason == null ? null : EndReason.values.byName(endReason),
    );
  }
}
