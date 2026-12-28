import 'dart:math';

import 'package:polashi_engine/polashi_engine.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  test('team sizes match the rulebook table', () {
    const table = [
      [2, 2, 2, 3, 3, 3],
      [3, 3, 3, 4, 4, 4],
      [2, 4, 3, 4, 4, 4],
      [3, 3, 4, 5, 5, 5],
      [3, 4, 4, 5, 5, 5],
    ];
    for (var round = 1; round <= 5; round++) {
      for (var n = 5; n <= 10; n++) {
        expect(missionSize(n, round), table[round - 1][n - 5],
            reason: '$n players, round $round');
      }
    }
  });

  test('only round 4 with 7 or more players needs two betrayals', () {
    for (var n = 5; n <= 10; n++) {
      for (var round = 1; round <= 5; round++) {
        expect(betrayalsNeeded(n, round), n >= 7 && round == 4 ? 2 : 1);
      }
    }
  });

  test('a tied vote is a rejection', () {
    expect(isApproved([true, true, false, false]), isFalse);
    expect(isApproved([true, true, true, false, false]), isTrue);
  });

  test('every deal has the right sides and the key roles', () {
    const reds = {5: 2, 6: 2, 7: 3, 8: 3, 9: 3, 10: 4};
    for (var n = 5; n <= 10; n++) {
      for (var seed = 0; seed < 200; seed++) {
        final roles =
            startGame(seats(n), random: Random(seed)).roles.values.toList();
        expect(roles.toSet(), hasLength(n));
        expect(roles.where((r) => r.team == Team.red), hasLength(reds[n]!));
        expect(
            roles,
            containsAll([
              Role.mirMadan,
              Role.mohonlal,
              Role.mirZafar,
              Role.ghoshetiBegum,
            ]));
        expect(roles.contains(Role.rayDurlov), n >= 7);
        expect(roles.contains(Role.umichad), n == 10);
      }
    }
  });

  test('refuses too few, too many or duplicate players', () {
    expect(() => startGame(seats(4)), throwsRangeError);
    expect(() => startGame(seats(11)), throwsRangeError);
    expect(
        () => startGame([...seats(5), seats(1).single]), throwsArgumentError);
  });
}
