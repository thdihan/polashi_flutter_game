import 'dart:math';

import 'rules.dart';

enum Team { green, red }

enum Role {
  mirMadan(Team.green),
  mohonlal(Team.green),
  shirazuddoula(Team.green),
  lutfunnesa(Team.green),
  saintFrey(Team.green),
  debusi(Team.green),
  mirZafar(Team.red),
  ghoshetiBegum(Team.red),
  rayDurlov(Team.red),
  umichad(Team.red);

  const Role(this.team);

  final Team team;
}

/// Green roles with no special knowledge. They fill the remaining seats.
const _plainGreens = [
  Role.shirazuddoula,
  Role.lutfunnesa,
  Role.saintFrey,
  Role.debusi,
];

/// The roles in a game of [playerCount], unshuffled.
///
/// Mir Madan, Mohonlal, Mir Zafar and Ghosheti Begum are always in play, since
/// the final guess and Mohonlal's knowledge depend on them. Ray Durlov joins at
/// 7 players and Umichad at 10. [random] picks which plain greens appear.
List<Role> rolesInPlay(int playerCount, Random random) {
  final redCount = redCountFor(playerCount);
  final reds = [
    Role.mirZafar,
    Role.ghoshetiBegum,
    Role.rayDurlov,
    Role.umichad,
  ].take(redCount);
  final fillers = [..._plainGreens]..shuffle(random);
  return [
    Role.mirMadan,
    Role.mohonlal,
    ...fillers.take(playerCount - redCount - 2),
    ...reds,
  ];
}
