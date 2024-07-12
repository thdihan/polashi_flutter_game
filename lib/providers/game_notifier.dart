import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../game_logic/game.dart';
import '../game_logic/player.dart';

class GameState {
  final String gameId;
  final int currentPhase;
  final int currentLevel;
  final int localCurrentPhase;
  final List<Player> playerList;
  final List<Player> team;
  final String? teamSelector;
  final Player? currentPlayer;
  final int positiveVotes;
  final int negativeVotes;
  final int greenVotes;
  final int redVotes;
  final String redWinnerCount;
  final String greenWinnerCount;
  final List<Player> selectedTeam;

  GameState(
      {required this.gameId,
      required this.currentPhase,
      required this.currentLevel,
      required this.localCurrentPhase,
      required this.playerList,
      required this.team,
      required this.teamSelector,
      required this.currentPlayer,
      required this.positiveVotes,
      required this.negativeVotes,
      required this.greenVotes,
      required this.redVotes,
      required this.greenWinnerCount,
      required this.redWinnerCount,
      required this.selectedTeam});

  GameState copyWith(
      {String? gameId,
      int? currentPhase,
      int? currentLevel,
      int? localCurrentPhase,
      List<Player>? playerList,
      List<Player>? team,
      String? teamSelector,
      Player? currentPlayer,
      int? positiveVotes,
      int? negativeVotes,
      int? greenVotes,
      int? redVotes,
      String? greenWinnerCount,
      String? redWinnerCount,
      List<Player>? selectedTeam}) {
    return GameState(
        gameId: gameId ?? this.gameId,
        currentPhase: currentPhase ?? this.currentPhase,
        currentLevel: currentLevel ?? this.currentLevel,
        localCurrentPhase: localCurrentPhase ?? this.localCurrentPhase,
        playerList: playerList ?? this.playerList,
        team: team ?? this.team,
        teamSelector: teamSelector ?? this.teamSelector,
        currentPlayer: currentPlayer ?? this.currentPlayer,
        positiveVotes: positiveVotes ?? this.positiveVotes,
        negativeVotes: negativeVotes ?? this.negativeVotes,
        greenVotes: greenVotes ?? this.greenVotes,
        redVotes: redVotes ?? this.redVotes,
        greenWinnerCount: greenWinnerCount ?? this.greenWinnerCount,
        redWinnerCount: redWinnerCount ?? this.redWinnerCount,
        selectedTeam: selectedTeam ?? this.selectedTeam);
  }
}

class GameNotifier extends Notifier<GameState> {
  final DatabaseReference _databaseRef = FirebaseDatabase.instance.ref();
  final fireBase = FirebaseDatabase.instance;

  @override
  GameState build() {
    return GameState(
        gameId: '',
        currentPhase: 0,
        currentLevel: 0,
        localCurrentPhase: 0,
        playerList: [],
        team: [],
        teamSelector: '',
        currentPlayer: null,
        positiveVotes: 0,
        negativeVotes: 0,
        greenVotes: 0,
        redVotes: 0,
        greenWinnerCount: '',
        redWinnerCount: '',
        selectedTeam: []);
  }

  void setSelectedTeam(List<Player> players) {
    state = state.copyWith(selectedTeam: players);
  }

  int listenToVotesChanges(String gameId, int currentLevel) {
    _databaseRef
        .child('games/$gameId/levels/$currentLevel')
        .onValue
        .listen((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>;
      final positiveVotes = data['positiveVotes'] as int;
      final negativeVotes = data['negativeVotes'] as int;

      state = state.copyWith(
        positiveVotes: positiveVotes,
        negativeVotes: negativeVotes,
      );
    });
    return 1;
  }

  int listenToRedGreenVoteChanges(String gameId, int currentLevel) {
    _databaseRef
        .child('games/$gameId/levels/$currentLevel')
        .onValue
        .listen((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>;
      final greenVotes = data['greenVotes'] as int;
      final redVotes = data['redVotes'] as int;

      state = state.copyWith(
        greenVotes: greenVotes,
        redVotes: redVotes,
      );
    });
    return 1;
  }

  Future<int> addToVotes() async {
    state = state.copyWith(positiveVotes: state.positiveVotes + 1);
    await _databaseRef
        .child(
            'games/${state.gameId}/levels/${state.currentLevel}/positiveVotes')
        .set(ServerValue.increment(1));
    return 1;
  }

  Future<int> subtractFomVotes() async {
    state = state.copyWith(negativeVotes: state.negativeVotes + 1);
    await _databaseRef
        .child(
            'games/${state.gameId}/levels/${state.currentLevel}/negativeVotes')
        .set(ServerValue.increment(1));
    return 1;
  }

  Future<int> addToGreenVotes() async {
    state = state.copyWith(greenVotes: state.greenVotes + 1);
    await _databaseRef
        .child('games/${state.gameId}/levels/${state.currentLevel}/greenVotes')
        .set(ServerValue.increment(1));
    return 1;
  }

  Future<int> addToRedVotes() async {
    state = state.copyWith(redVotes: state.redVotes + 1);
    await _databaseRef
        .child('games/${state.gameId}/levels/${state.currentLevel}/redVotes')
        .set(ServerValue.increment(1));
    return 1;
  }

  Future<int> setPositiveVotes(int votes) async {
    state = state.copyWith(positiveVotes: votes);
    await _databaseRef
        .child(
            'games/${state.gameId}/levels/${state.currentLevel}/positiveVotes')
        .set(state.positiveVotes);
    return 1;
  }

  Future<int> setNegativeVotes(int votes) async {
    state = state.copyWith(negativeVotes: votes);
    await _databaseRef
        .child(
            'games/${state.gameId}/levels/${state.currentLevel}/negativeVotes')
        .set(state.negativeVotes);
    return 1;
  }

  Future<int> setGreenVotes(int votes) async {
    state = state.copyWith(greenVotes: votes);
    await _databaseRef
        .child('games/${state.gameId}/levels/${state.currentLevel}/greenVotes')
        .set(votes);
    return 1;
  }

  Future<int> setRedVotes(int votes) async {
    state = state.copyWith(redVotes: votes);
    await _databaseRef
        .child('games/${state.gameId}/levels/${state.currentLevel}/redVotes')
        .set(votes);
    return 1;
  }

  Future<int> setCurrentRoundWinner(String gameId, String winner) async {
    print('${gameId}----------${winner}');
    if (winner == '') {
      print("12131414");
      state = state.copyWith(greenWinnerCount: '', redWinnerCount: '');
      await _databaseRef
          .child('games/${state.gameId}/greenWinnerCount')
          .set('');
      await _databaseRef.child('games/${state.gameId}/redWinnerCount').set('');
    } else {
      if (winner == 'g') {
        String newValueGreen =
            '${state.greenWinnerCount}${state.currentLevel - 1}';
        print("/////${newValueGreen}");
        state = state.copyWith(greenWinnerCount: newValueGreen);
        await _databaseRef
            .child('games/${state.gameId}/greenWinnerCount')
            .set(newValueGreen);
      } else {
        String newValueRed = '${state.redWinnerCount}${state.currentLevel - 1}';
        state = state.copyWith(redWinnerCount: newValueRed);
        await _databaseRef
            .child('games/${state.gameId}/redWinnerCount')
            .set(newValueRed);
      }
    }
    return 1;
  }

  void listenToGameChanges(String gameId) {
    _databaseRef.child('games/$gameId').onValue.listen((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>;
      final currentPhase = data['currentPhase'] as int;
      final currentLevel = data['currentLevel'] as int;
      final playerList = (data['players'] as List<dynamic>)
          .map((playerData) =>
              Player.fromJson(playerData as Map<dynamic, dynamic>))
          .toList();
      final greenWinnerCount = data['greenWinnerCount'] as String;
      final redWinnerCount = data['redWinnerCount'] as String;
      state = state.copyWith(
          gameId: gameId,
          currentPhase: currentPhase,
          currentLevel: currentLevel,
          playerList: playerList,
          greenWinnerCount: greenWinnerCount,
          redWinnerCount: redWinnerCount
          // teamSelector: teamSelector,
          );
    });
  }

  void listenToCurrentPhase() {
    _databaseRef.child('games/${state.gameId}').onValue.listen((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>;
      final currentPhase = data['currentPhase'] as int;
      state = state.copyWith(currentPhase: currentPhase);
    });
  }

  void listenToSelectorChanges(String gameId, int currentLevel) {
    _databaseRef
        .child('games/$gameId/levels/$currentLevel/teams/selector')
        .onValue
        .listen((event) {
      final data = event.snapshot.value as String;
      state = state.copyWith(teamSelector: data);
    });
  }

  void listenToTeamChanges(String gameId, int currentLevel) {
    _databaseRef
        .child('games/$gameId/levels/$currentLevel/teams/players')
        .onValue
        .listen((event) {
      final data = event.snapshot.value as List<dynamic>;
      final team = data
          .map((playerData) =>
              Player.fromJson(playerData as Map<dynamic, dynamic>))
          .toList();
      state = state.copyWith(team: team);
    });
  }

  void setGameId(String gameId) {
    state = state.copyWith(gameId: gameId);
    listenToGameChanges(gameId);
  }

  void setCurrentPhase(int currentPhase) async {
    print("Setting current phase to $currentPhase");
    await _databaseRef
        .child('games/${state.gameId}/currentPhase')
        .set(currentPhase);
    print("Current phase set to $currentPhase");
  }

  void setLocalCurrentPhase(int localCurrentPhase) {
    print("Setting local current phase to $localCurrentPhase");
    state = state.copyWith(localCurrentPhase: localCurrentPhase);
    print("Local current phase set to $localCurrentPhase");
  }

  // Future<int> setCurrentTeam

  Future<int> setCurrentLevel(int currentLevel) async {
    print("Setting phase count to $currentLevel");
    await _databaseRef
        .child('games/${state.gameId}/currentLevel')
        .set(currentLevel);
    await _databaseRef
        .child('games/${state.gameId}/levels/$currentLevel/level')
        .set(currentLevel);
    await _databaseRef
        .child('games/${state.gameId}/levels/$currentLevel/positiveVotes')
        .set(0);
    await _databaseRef
        .child('games/${state.gameId}/levels/$currentLevel/negativeVotes')
        .set(0);
    await setGreenVotes(0);
    await setRedVotes(0);
    state = state.copyWith(currentLevel: state.currentLevel);
    print("Phase count set to $currentLevel");
    return 1;
  }

  void updateCurrentLevel() {
    final newCurrentLevel = state.currentLevel + 1;
    setCurrentLevel(newCurrentLevel);
  }

  void updateCurrentPhase() {
    print("Updating current phase");
    final newCurrentPhase = state.currentPhase + 1;
    setCurrentPhase(newCurrentPhase);
  }

  void decreaseCurrentPhase() {
    final newCurrentPhase = state.currentPhase - 1;
    setCurrentPhase(newCurrentPhase);
  }

  Future<int> setTeamSelector(String teamSelector) async {
    state = state.copyWith(teamSelector: teamSelector);
    await _databaseRef
        .child(
            'games/${state.gameId}/levels/${state.currentLevel}/teams/selector/')
        .set(teamSelector);
    listenToSelectorChanges(state.gameId, state.currentLevel);
    return 1;
  }

  Future<int> setTeam(List<Player> team) async {
    final teamJson = team.map((player) => player.toJson()).toList();
    await _databaseRef
        .child(
            'games/${state.gameId}/levels/${state.currentLevel}/teams/players')
        .set(teamJson);
    state = state.copyWith(team: team);
    listenToTeamChanges(state.gameId, state.currentLevel);
    return 1;
  }

  Future<int> resetTeam() async {
    await _databaseRef
        .child(
            'games/${state.gameId}/levels/${state.currentLevel}/teams/players')
        .set(null);
    state = state.copyWith(team: null);
    listenToTeamChanges(state.gameId, state.currentLevel);
    return 1;
  }

  Future<int> updateCurrentPlayer() async {
    // final snapshot =
    //     await _databaseRef.child('games/${state.gameId}/players').get();
    // List<Player> players = [];

    // if (snapshot.exists) {
    //   players = (snapshot.value as List<dynamic>).map((playerData) {
    //     print("Player data: $playerData");
    //     return Player.fromJson(playerData as Map<dynamic, dynamic>);
    //   }).toList();
    // }
    print("Player list: ${state.playerList}");
    final currentPlayerIndex = state.playerList.indexWhere(
      (player) => player.email == state.currentPlayer?.email,
    );
    print(
        "Player info ${state.playerList[currentPlayerIndex].toJson()} , current player index $currentPlayerIndex");
    final newCurrentPlayer = state.playerList[currentPlayerIndex];
    state = state.copyWith(currentPlayer: newCurrentPlayer);

    print("Current player updated to ${newCurrentPlayer.name}");
    return 1;
  }

  Future<int> setPlayerList(List<Player> newPlayers) async {
    final newPlayer = newPlayers.first;
    final snapshot =
        await _databaseRef.child('games/${state.gameId}/players').get();
    List<Player> existingPlayers = [];

    if (snapshot.exists) {
      existingPlayers = (snapshot.value as List<dynamic>)
          .map((playerData) =>
              Player.fromJson(playerData as Map<dynamic, dynamic>))
          .toList();
    }

    final existingPlayer = existingPlayers.firstWhere(
      (player) =>
          player.email == newPlayer.email && player.name == newPlayer.name,
      orElse: () => Player('', '', '', 0, '', null),
    );

    print("Existing player: ${existingPlayer.name}");

    if (existingPlayer.playerid.isNotEmpty) {
      state = state.copyWith(currentPlayer: existingPlayer);
    } else {
      final updatedPlayerList = [...existingPlayers, newPlayer];
      final playerListJson =
          updatedPlayerList.map((player) => player.toJson()).toList();
      await _databaseRef
          .child('games/${state.gameId}/players')
          .set(playerListJson);
      state = state.copyWith(
          playerList: updatedPlayerList, currentPlayer: newPlayer);
    }

    return 1;
  }

  Future<int> assignCardsToPlayers() async {
    print('Assigning cards to players');
    final snapshot =
        await _databaseRef.child('games/${state.gameId}/players').get();
    List<Player> players = [];

    if (snapshot.exists) {
      players = (snapshot.value as List<dynamic>)
          .map((playerData) =>
              Player.fromJson(playerData as Map<dynamic, dynamic>))
          .toList();
    }

    final game = Game();
    game.initializeCards();

    // Assign unique cards to players
    game.assignUniqueCardsToPlayers(players);

    players.forEach((player) {
      print(
          '${player.name}, ${player.card?.name}, ${player.card?.team}, ${player.card?.name}');
    });
    // Update the database with the new player list
    final playerListJson = players.map((player) => player.toJson()).toList();
    // print(playerListJson);

    try {
      print("Gameid: ${state.gameId}");
      await _databaseRef
          .child('games/${state.gameId}/players')
          .set(playerListJson);
      print("Gameid 2: ${state.gameId}");
    } catch (e) {
      print(e);
    }
    // await _databaseRef
    //     .child('games/${state.gameId}/players')
    //     .set(playerListJson);

    // Update the state
    // Player updatedCurrentPlayer = players.firstWhere(
    //   (player) => player.email == state.currentPlayer?.email,
    //   orElse: () => Player('', '', '', 0, ''),
    // );
    state = state.copyWith(playerList: players);

    print('Cards assigned to players');
    return 1;
  }
}

final gameNotifierProvider = NotifierProvider<GameNotifier, GameState>(() {
  return GameNotifier();
});
