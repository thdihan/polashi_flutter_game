import 'package:flutter/material.dart';
import 'package:polashi_flutter_game/providers/game_notifier.dart';

import '../../game_logic/player.dart';
import 'continue_button.dart';

Container teamSelectionPage(
    List<Player> playerNames,
    isPlayerSelected,
    togglePlayerSelection,
    chosenTeamElector,
    gameState,
    var currentPhase,
    changeStateValue,
    changePhase) {
  return Container(
    height: 700, // Adjust this height based on your needs
    child: Column(
      children: [
        Flexible(
            child: gameState.currentPlayer.name == chosenTeamElector
                ? ListView(
                    children: playerNames.map((player) {
                      bool isSelected = isPlayerSelected(player.name);

                      return ListTile(
                          title: Text(player.name),
                          leading: Checkbox(
                              value: isSelected,
                              onChanged: (selected) =>
                                  togglePlayerSelection(player.name)));
                    }).toList(),
                  )
                : SizedBox()),
        gameState.currentPlayer.name == chosenTeamElector
            ? continueButton(gameState.currentPhase, changePhase)
            : Text("Waiting for elector to choose team..."),
      ],
    ),
  );
}
