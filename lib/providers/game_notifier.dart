import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_database/firebase_database.dart';

import '../game_logic/player.dart';

class GameState {
  final String gameId;
  final int currentPhase;
  final List<Player> playerList;

  GameState({
    required this.gameId,
    required this.currentPhase,
    required this.playerList,
  });

  GameState copyWith({
    String? gameId,
    int? currentPhase,
    List<Player>? playerList,
  }) {
    return GameState(
      gameId: gameId ?? this.gameId,
      currentPhase: currentPhase ?? this.currentPhase,
      playerList: playerList ?? this.playerList,
    );
  }
}

class GameNotifier extends Notifier<GameState> {
  final DatabaseReference _databaseRef = FirebaseDatabase.instance.ref();

  @override
  GameState build() {
    return GameState(gameId: '', currentPhase: 0, playerList: []);
  }

  void listenToGameChanges(String gameId) {
    _databaseRef.child('games/$gameId').onValue.listen((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>;
      final currentPhase = data['currentPhase'] as int;
      final playerList = (data['players'] as List<dynamic>)
          .map((playerData) =>
              Player.fromJson(playerData as Map<dynamic, dynamic>))
          .toList();

      state = state.copyWith(
        gameId: gameId,
        currentPhase: currentPhase,
        playerList: playerList,
      );
    });
  }

  void setGameId(String gameId) {
    state = state.copyWith(gameId: gameId);
    listenToGameChanges(gameId);
  }

  void setCurrentPhase(int currentPhase) {
    _databaseRef.child('games/${state.gameId}/currentPhase').set(currentPhase);
  }

  void setPlayerList(List<Player> newPlayers) async {
    final snapshot =
        await _databaseRef.child('games/${state.gameId}/players').get();
    List<Player> existingPlayers = [];
    if (snapshot.exists) {
      existingPlayers = (snapshot.value as List<dynamic>)
          .map((playerData) =>
              Player.fromJson(playerData as Map<dynamic, dynamic>))
          .toList();
    }

    final updatedPlayerList = [...existingPlayers, ...newPlayers];
    final playerListJson =
        updatedPlayerList.map((player) => player.toJson()).toList();
    await _databaseRef
        .child('games/${state.gameId}/players')
        .set(playerListJson);

    state = state.copyWith(playerList: updatedPlayerList);
  }
}

final gameNotifierProvider = NotifierProvider<GameNotifier, GameState>(() {
  return GameNotifier();
});
