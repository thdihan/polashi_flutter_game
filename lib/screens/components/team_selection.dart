import 'package:flutter/material.dart';
import 'package:polashi_flutter_game/providers/game_notifier.dart';

import '../../game_logic/player.dart';
import 'continue_button.dart';

Container teamSelectionPage(isPlayerSelected, togglePlayerSelection,
    chosenTeamElector, gameState, changePhase, changeLocalPhase) {
  List<Player> playerNames = gameState.playerList;
  print(
      "Team Selector is: $chosenTeamElector, Current Player is: ${gameState.currentPlayer.email}");
  return Container(
    height: 700, // Adjust this height based on your needs
    child: Column(
      children: [
        Flexible(
            child: gameState.currentPlayer.email == chosenTeamElector
                ? ListView(
                    children: playerNames.map((player) {
                      bool isSelected = isPlayerSelected(player);

                      return ListTile(
                          title: Text(player.name),
                          leading: Checkbox(
                              value: isSelected,
                              onChanged: (selected) =>
                                  togglePlayerSelection(player)));
                    }).toList(),
                  )
                : SizedBox()),
        gameState.currentPlayer.email == chosenTeamElector
            ? continueButton(gameState.currentPhase, changePhase)
            : gameState.currentPhase > gameState.localCurrentPhase
                ? continueButton(gameState.currentPhase, changeLocalPhase)
                : Container(
                    child: Text(
                      "Waiting for team to be selected...",
                      style: TextStyle(
                        color: Colors.red,
                      ),
                    ),
                  ),
      ],
    ),
  );
}
