import 'roles.dart';
import 'state.dart';

enum KnowledgeKind {
  /// These players are red.
  traitors,

  /// One of these players is Mir Madan.
  mirMadanCandidates,
}

/// What a role tells its player about the others at the start.
final class Knowledge {
  Knowledge(this.kind, List<String> playerIds)
      : playerIds = List.unmodifiable(playerIds);

  final KnowledgeKind kind;

  /// In seating order, so the order gives nothing away.
  final List<String> playerIds;

  Map<String, Object?> toJson() => {'kind': kind.name, 'playerIds': playerIds};

  factory Knowledge.fromJson(Map<String, Object?> json) => Knowledge(
        KnowledgeKind.values.byName(json['kind'] as String),
        (json['playerIds'] as List).cast<String>(),
      );
}

/// What [playerId] learns from their role, or null if it tells them nothing.
Knowledge? knowledgeOf(GameState state, String playerId) {
  List<String> others(bool Function(Role role) test) => [
        for (final p in state.players)
          if (p.id != playerId && test(state.roles[p.id]!)) p.id,
      ];

  return switch (state.roles[playerId]!) {
    Role.mirMadan => Knowledge(KnowledgeKind.traitors,
        others((r) => r.team == Team.red && r != Role.rayDurlov)),
    Role.mohonlal => Knowledge(KnowledgeKind.mirMadanCandidates,
        others((r) => r == Role.mirMadan || r == Role.ghoshetiBegum)),
    Role.mirZafar || Role.ghoshetiBegum || Role.rayDurlov => Knowledge(
        KnowledgeKind.traitors,
        others((r) => r.team == Team.red && r != Role.umichad)),
    Role.umichad ||
    Role.shirazuddoula ||
    Role.lutfunnesa ||
    Role.saintFrey ||
    Role.debusi =>
      null,
  };
}
