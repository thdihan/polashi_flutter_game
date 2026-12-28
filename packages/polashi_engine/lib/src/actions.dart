/// Something a player asks to do.
///
/// An action never says who sent it: the host knows that from the connection
/// and passes it to `applyAction`, so a phone can't act for someone else.
sealed class GameAction {
  const GameAction(this.stage);

  /// The `GameState.stage` the player was looking at. A tap that arrives after
  /// the game has moved on is refused instead of counting in the next vote.
  final int stage;

  Map<String, Object?> toJson();

  /// Reads an action sent by another phone. Throws a [FormatException] for
  /// anything malformed.
  factory GameAction.fromJson(Object? json) => switch (json) {
        {'type': 'ready', 'stage': int stage} => MarkReady(stage),
        {'type': 'draft', 'stage': int stage, 'team': List<Object?> team} =>
          DraftTeam(stage, _ids(team)),
        {'type': 'propose', 'stage': int stage, 'team': List<Object?> team} =>
          ProposeTeam(stage, _ids(team)),
        {'type': 'vote', 'stage': int stage, 'approve': bool approve} =>
          VoteOnTeam(stage, approve: approve),
        {'type': 'mission', 'stage': int stage, 'betray': bool betray} =>
          PlayMissionCard(stage, betray: betray),
        {'type': 'guess', 'stage': int stage, 'target': String target} =>
          GuessMirMadan(stage, target),
        _ => throw const FormatException('Not a valid game action'),
      };

  static List<String> _ids(List<Object?> json) => [
        for (final id in json)
          id is String
              ? id
              : throw const FormatException('Player ids must be strings'),
      ];
}

/// The player has seen their secret role.
final class MarkReady extends GameAction {
  const MarkReady(super.stage);

  @override
  Map<String, Object?> toJson() => {'type': 'ready', 'stage': stage};
}

/// The leader's picks so far, shown live to everyone.
final class DraftTeam extends GameAction {
  const DraftTeam(super.stage, this.team);

  final List<String> team;

  @override
  Map<String, Object?> toJson() =>
      {'type': 'draft', 'stage': stage, 'team': team};
}

/// The leader puts a full team to the vote.
final class ProposeTeam extends GameAction {
  const ProposeTeam(super.stage, this.team);

  final List<String> team;

  @override
  Map<String, Object?> toJson() =>
      {'type': 'propose', 'stage': stage, 'team': team};
}

final class VoteOnTeam extends GameAction {
  const VoteOnTeam(super.stage, {required this.approve});

  final bool approve;

  @override
  Map<String, Object?> toJson() =>
      {'type': 'vote', 'stage': stage, 'approve': approve};
}

final class PlayMissionCard extends GameAction {
  const PlayMissionCard(super.stage, {required this.betray});

  final bool betray;

  @override
  Map<String, Object?> toJson() =>
      {'type': 'mission', 'stage': stage, 'betray': betray};
}

/// Mir Zafar names who he thinks is Mir Madan.
final class GuessMirMadan extends GameAction {
  const GuessMirMadan(super.stage, this.target);

  final String target;

  @override
  Map<String, Object?> toJson() =>
      {'type': 'guess', 'stage': stage, 'target': target};
}
