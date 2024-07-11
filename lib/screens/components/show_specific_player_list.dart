import 'package:flutter/material.dart';
import 'package:polashi_flutter_game/screens/components/continue_button.dart';

import '../../game_logic/game.dart';
import '../../game_logic/player.dart';

Container showSpecificPlayerList(
    gameState, changeCurrentPhase, changeLocalPhase) {
  final game = Game();
  List<Player> currentPlayers = gameState.playerList;
  game.initializeCards();
  List<String> cardsToShow = game.showCards(gameState.currentPlayer.card);
  List<Player> playersToShow = currentPlayers.where((player) {
    return player.card != null && cardsToShow.contains(player.card?.name);
  }).toList();

  return Container(
    height: 400,
    child: Column(
      children: [
        Flexible(
          child: ListView.builder(
            itemCount: playersToShow.length,
            itemBuilder: (context, index) {
              return ListTile(
                title: Text(
                  "${playersToShow[index].name}",
                ),
              );
            },
          ),
        ),
        gameState.currentPlayer.role == 'admin'
            ? continueButton(gameState.currentPhase, changeCurrentPhase)
            : gameState.currentPlayer.role == 'player' &&
                    gameState.currentPhase > gameState.localCurrentPhase
                ? continueButton(gameState.currentPhase, changeLocalPhase)
                : Text("Waiting for admin..."),
      ],
    ),
  );
}
