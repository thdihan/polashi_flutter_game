import 'dart:convert';
import 'dart:math';

import 'package:polashi_engine/polashi_engine.dart';
import 'package:test/test.dart';

import 'helpers.dart';

GameState withRoles(GameState s, Map<String, Role> roles) =>
    GameState.fromJson({
      ...s.toJson(),
      'roles': {for (final e in roles.entries) e.key: e.value.name},
    });

String viewJson(GameState s, String id) =>
    jsonEncode(PlayerView.of(s, id).toJson());

void main() {
  test('each role knows exactly who it should', () {
    for (var n = 5; n <= 10; n++) {
      final s = fixedGame(n);
      Set<Role>? known(Role role) => knowledgeOf(s, holder(s, role))
          ?.playerIds
          .map((id) => s.roles[id]!)
          .toSet();

      final dealt = s.roles.values.toSet();
      expect(
          known(Role.mirMadan),
          {Role.mirZafar, Role.ghoshetiBegum, Role.umichad}
              .intersection(dealt));
      expect(known(Role.mohonlal), {Role.mirMadan, Role.ghoshetiBegum});
      final ring = {Role.mirZafar, Role.ghoshetiBegum, Role.rayDurlov}
          .intersection(dealt);
      for (final role in ring) {
        expect(known(role), ring.difference({role}), reason: '$role, $n');
      }
      for (final role
          in dealt.difference({Role.mirMadan, Role.mohonlal, ...ring})) {
        expect(known(role), isNull, reason: '$role, $n');
      }
    }
  });

  test('views stay identical when only hidden roles change', () {
    final random = Random(7);
    var compared = 0;
    for (var n = 5; n <= 10; n++) {
      final start = everyoneReady(fixedGame(n));
      // Reach a mid-game state with a vote and a mission in the history.
      final s = propose(playRound(voteAll(propose(start), approvals: 0)));
      final ids = s.roles.keys.toList();
      for (var i = 0; i < 3000; i++) {
        final deck = s.roles.values.toList()..shuffle(random);
        final other =
            withRoles(s, {for (var j = 0; j < n; j++) ids[j]: deck[j]});
        for (final id in ids) {
          final sameRole = s.roles[id] == other.roles[id];
          final sameKnowledge = jsonEncode(knowledgeOf(s, id)?.toJson()) ==
              jsonEncode(knowledgeOf(other, id)?.toJson());
          if (sameRole && sameKnowledge) {
            expect(viewJson(other, id), viewJson(s, id));
            compared++;
          }
        }
      }
    }
    expect(compared, greaterThan(1000));
  });

  test('open ballots and mission cards are hidden from others', () {
    final vote = propose(everyoneReady(fixedGame(5)));
    GameState voted(bool approve) =>
        applyAction(vote, 'p0', VoteOnTeam(vote.stage, approve: approve));
    expect(viewJson(voted(true), 'p1'), viewJson(voted(false), 'p1'));
    expect(PlayerView.of(voted(true), 'p1').actedIds, ['p0']);
    expect(PlayerView.of(voted(true), 'p0').myVote, isTrue);

    final start = everyoneReady(fixedGame(5));
    final zafar = holder(start, Role.mirZafar);
    final mission = voteAll(propose(start, [zafar, 'p0']));
    GameState played(bool betray) => applyAction(
        mission, zafar, PlayMissionCard(mission.stage, betray: betray));
    expect(viewJson(played(true), 'p0'), viewJson(played(false), 'p0'));
    expect(PlayerView.of(played(true), zafar).myBetrayal, isTrue);
  });

  test('a mission result says how many betrayed, not who', () {
    final start = everyoneReady(fixedGame(6));
    final zafar = holder(start, Role.mirZafar);
    final ghosheti = holder(start, Role.ghoshetiBegum);
    GameState betrayedBy(String traitor) {
      var s = voteAll(propose(start, [zafar, ghosheti]));
      final stage = s.stage;
      for (final id in [zafar, ghosheti]) {
        s = applyAction(s, id, PlayMissionCard(stage, betray: id == traitor));
      }
      return s;
    }

    expect(jsonEncode(betrayedBy(zafar).toJson()),
        jsonEncode(betrayedBy(ghosheti).toJson()));
  });

  test('roles are revealed only when the game is over', () {
    var s = everyoneReady(fixedGame(5));
    for (var i = 0; i < 3; i++) {
      expect(PlayerView.of(s, 'p0').revealedRoles, isNull);
      s = playRound(s);
    }
    expect(PlayerView.of(s, 'p0').revealedRoles, isNull);
    s = applyAction(s, holder(s, Role.mirZafar), GuessMirMadan(s.stage, 'p0'));
    expect(PlayerView.of(s, 'p0').revealedRoles, s.roles);
  });
}
