import 'knowledge.dart';
import 'roles.dart';
import 'rules.dart';
import 'state.dart';

/// Everything one player may know, and nothing else.
///
/// This is all a phone ever receives, so a modified app has no secrets to
/// find. A phone that reconnects needs only the latest view to catch up.
final class PlayerView {
  PlayerView({
    required this.playerId,
    required this.role,
    required this.knowledge,
    required List<Player> players,
    required List<Role> rolesInPlay,
    required this.phase,
    required this.stage,
    required this.round,
    required this.rejections,
    required this.leaderId,
    required List<String> team,
    required List<String> actedIds,
    required this.myVote,
    required this.myBetrayal,
    required List<TeamVoteRecord> teamVotes,
    required List<MissionRecord> missions,
    required this.endReason,
    required this.guessedId,
    required Map<String, Role>? revealedRoles,
  })  : players = List.unmodifiable(players),
        rolesInPlay = List.unmodifiable(rolesInPlay),
        team = List.unmodifiable(team),
        actedIds = List.unmodifiable(actedIds),
        teamVotes = List.unmodifiable(teamVotes),
        missions = List.unmodifiable(missions),
        revealedRoles =
            revealedRoles == null ? null : Map.unmodifiable(revealedRoles);

  factory PlayerView.of(GameState state, String playerId) {
    final role = state.roles[playerId];
    if (role == null) {
      throw ArgumentError.value(playerId, 'playerId', 'Not in this game');
    }
    final acted = switch (state.phase) {
      GamePhase.roleReveal => state.ready,
      GamePhase.teamVote => state.votes.keys.toSet(),
      GamePhase.mission => state.missionCards.keys.toSet(),
      _ => const <String>{},
    };
    return PlayerView(
      playerId: playerId,
      role: role,
      knowledge: knowledgeOf(state, playerId),
      players: state.players,
      // In a fixed order, not the order they were dealt.
      rolesInPlay: [
        for (final r in Role.values)
          if (state.roles.containsValue(r)) r,
      ],
      phase: state.phase,
      stage: state.stage,
      round: state.round,
      rejections: state.rejections,
      leaderId: state.leaderId,
      team: state.team,
      actedIds: [
        for (final p in state.players)
          if (acted.contains(p.id)) p.id,
      ],
      myVote: state.votes[playerId],
      myBetrayal: state.missionCards[playerId],
      teamVotes: state.teamVotes,
      missions: state.missions,
      endReason: state.endReason,
      guessedId: state.guessedId,
      revealedRoles: state.phase == GamePhase.gameOver ? state.roles : null,
    );
  }

  final String playerId;
  final Role role;
  final Knowledge? knowledge;
  final List<Player> players;

  /// Which roles were dealt. Who holds them stays secret.
  final List<Role> rolesInPlay;
  final GamePhase phase;
  final int stage;
  final int round;
  final int rejections;
  final String leaderId;
  final List<String> team;

  /// Who has readied, voted or played a card in this phase, but not what.
  final List<String> actedIds;
  final bool? myVote;
  final bool? myBetrayal;
  final List<TeamVoteRecord> teamVotes;
  final List<MissionRecord> missions;
  final EndReason? endReason;
  final String? guessedId;

  /// Everyone's role, only once the game is over.
  final Map<String, Role>? revealedRoles;

  int get teamSize => missionSize(players.length, round);

  /// Whether the game is waiting for this player.
  bool get mustAct => switch (phase) {
        GamePhase.roleReveal ||
        GamePhase.teamVote =>
          !actedIds.contains(playerId),
        GamePhase.teamBuilding => leaderId == playerId,
        GamePhase.mission =>
          team.contains(playerId) && !actedIds.contains(playerId),
        GamePhase.finalGuess => role == Role.mirZafar,
        GamePhase.gameOver => false,
      };

  Map<String, Object?> toJson() => {
        'playerId': playerId,
        'role': role.name,
        'knowledge': knowledge?.toJson(),
        'players': [for (final p in players) p.toJson()],
        'rolesInPlay': [for (final r in rolesInPlay) r.name],
        'phase': phase.name,
        'stage': stage,
        'round': round,
        'rejections': rejections,
        'leaderId': leaderId,
        'team': team,
        'actedIds': actedIds,
        'myVote': myVote,
        'myBetrayal': myBetrayal,
        'teamVotes': [for (final v in teamVotes) v.toJson()],
        'missions': [for (final m in missions) m.toJson()],
        'endReason': endReason?.name,
        'guessedId': guessedId,
        'revealedRoles': revealedRoles == null
            ? null
            : {for (final e in revealedRoles!.entries) e.key: e.value.name},
      };

  factory PlayerView.fromJson(Map<String, Object?> json) {
    final knowledge = json['knowledge'] as Map?;
    final endReason = json['endReason'] as String?;
    final revealed = json['revealedRoles'] as Map?;
    return PlayerView(
      playerId: json['playerId'] as String,
      role: Role.values.byName(json['role'] as String),
      knowledge:
          knowledge == null ? null : Knowledge.fromJson(knowledge.cast()),
      players: [
        for (final p in json['players'] as List)
          Player.fromJson((p as Map).cast()),
      ],
      rolesInPlay: [
        for (final r in json['rolesInPlay'] as List)
          Role.values.byName(r as String),
      ],
      phase: GamePhase.values.byName(json['phase'] as String),
      stage: json['stage'] as int,
      round: json['round'] as int,
      rejections: json['rejections'] as int,
      leaderId: json['leaderId'] as String,
      team: (json['team'] as List).cast<String>(),
      actedIds: (json['actedIds'] as List).cast<String>(),
      myVote: json['myVote'] as bool?,
      myBetrayal: json['myBetrayal'] as bool?,
      teamVotes: [
        for (final v in json['teamVotes'] as List)
          TeamVoteRecord.fromJson((v as Map).cast()),
      ],
      missions: [
        for (final m in json['missions'] as List)
          MissionRecord.fromJson((m as Map).cast()),
      ],
      endReason: endReason == null ? null : EndReason.values.byName(endReason),
      guessedId: json['guessedId'] as String?,
      revealedRoles: revealed == null
          ? null
          : {
              for (final e in revealed.cast<String, String>().entries)
                e.key: Role.values.byName(e.value),
            },
    );
  }
}
