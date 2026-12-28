const minPlayers = 5;
const maxPlayers = 10;

/// Missions a side needs to win.
const missionsToWin = 3;

/// Rejected teams in a single round that hand red the game.
const maxRejections = 5;

const _redCounts = {5: 2, 6: 2, 7: 3, 8: 3, 9: 3, 10: 4};

/// Team size by player count, one entry per round.
const _missionSizes = {
  5: [2, 3, 2, 3, 3],
  6: [2, 3, 4, 3, 4],
  7: [2, 3, 3, 4, 4],
  8: [3, 4, 4, 5, 5],
  9: [3, 4, 4, 5, 5],
  10: [3, 4, 4, 5, 5],
};

int redCountFor(int playerCount) {
  _checkPlayerCount(playerCount);
  return _redCounts[playerCount]!;
}

/// How many players go on the mission in [round], counted from 1.
int missionSize(int playerCount, int round) {
  _checkPlayerCount(playerCount);
  RangeError.checkValueInInterval(round, 1, 5, 'round');
  return _missionSizes[playerCount]![round - 1];
}

/// Betrayals that make the mission in [round] fail, counted from 1.
int betrayalsNeeded(int playerCount, int round) {
  _checkPlayerCount(playerCount);
  RangeError.checkValueInInterval(round, 1, 5, 'round');
  return playerCount >= 7 && round == 4 ? 2 : 1;
}

/// A team needs a strict majority: a tie is a rejection.
bool isApproved(Iterable<bool> votes) =>
    votes.where((approve) => approve).length * 2 > votes.length;

void _checkPlayerCount(int playerCount) => RangeError.checkValueInInterval(
    playerCount, minPlayers, maxPlayers, 'playerCount');
