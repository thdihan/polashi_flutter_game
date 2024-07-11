import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_database/firebase_database.dart';

import '../game_logic/game.dart';
import '../game_logic/player.dart';

class GameState {
  final String gameId;
  final int currentPhase;
  final int phaseCount;
  final int localCurrentPhase;
  final List<Player> playerList;
  final Player? currentPlayer;

  GameState({
    required this.gameId,
    required this.currentPhase,
    required this.phaseCount,
    required this.localCurrentPhase,
    required this.playerList,
    required this.currentPlayer,
  });

  GameState copyWith({
    String? gameId,
    int? currentPhase,
    int? phaseCount,
    int? localCurrentPhase,
    List<Player>? playerList,
    Player? currentPlayer,
  }) {
    return GameState(
      gameId: gameId ?? this.gameId,
      currentPhase: currentPhase ?? this.currentPhase,
      phaseCount: phaseCount ?? this.phaseCount,
      localCurrentPhase: localCurrentPhase ?? this.localCurrentPhase,
      playerList: playerList ?? this.playerList,
      currentPlayer: currentPlayer ?? this.currentPlayer,
    );
  }
}

class GameNotifier extends Notifier<GameState> {
  final DatabaseReference _databaseRef = FirebaseDatabase.instance.ref();

  @override
  GameState build() {
    return GameState(
        gameId: '',
        currentPhase: 0,
        phaseCount: 0,
        localCurrentPhase: 0,
        playerList: [],
        currentPlayer: null);
  }

  void listenToGameChanges(String gameId) {
    _databaseRef.child('games/$gameId').onValue.listen((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>;
      final currentPhase = data['currentPhase'] as int;
      final phaseCount = data['phaseCount'] as int;
      final playerList = (data['players'] as List<dynamic>)
          .map((playerData) =>
              Player.fromJson(playerData as Map<dynamic, dynamic>))
          .toList();

      state = state.copyWith(
        gameId: gameId,
        currentPhase: currentPhase,
        phaseCount: phaseCount,
        playerList: playerList,
      );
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

  void setPhaseCount(int phaseCount) async {
    print("Setting phase count to $phaseCount");
    await _databaseRef
        .child('games/${state.gameId}/phaseCount')
        .set(phaseCount);
    print("Phase count set to $phaseCount");
  }

  void updatePhaseCount() {
    final newPhaseCount = state.phaseCount + 1;
    setPhaseCount(newPhaseCount);
  }

  void updateCurrentPhase() {
    print("Updating current phase");
    final newCurrentPhase = state.currentPhase + 1;
    setCurrentPhase(newCurrentPhase);
    setPhaseCount(0);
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
