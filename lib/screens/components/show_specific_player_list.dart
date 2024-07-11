import 'package:flutter/material.dart';
import 'package:polashi_flutter_game/screens/components/continue_button.dart';

import '../../game_logic/player.dart';

Container showSpecificPlayerList(
    gameState, List<Player> players, changeLocalPhase, changeGamePhase) {
  return Container(
      height: 200,
      width: 200,
      child: Column(
        children: [
          Text('Specific Players'),
          ListView.builder(
            shrinkWrap: true,
            itemCount: players.length,
            itemBuilder: (context, index) {
              return Text(
                  "${players[index].name} - ${players[index].card?.name}");
            },
          ),
          gameState.currentPlayer.role == 'admin'
              ? continueButton(gameState.currentPhase, changeGamePhase)
              : gameState.currentPlayer.role == 'player' &&
                      gameState.currentPhase > gameState.localCurrentPhase
                  ? continueButton(gameState.currentPhase, changeLocalPhase)
                  : Text("Waiting for admin..."),
        ],
      ));
}
