import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:polashi_flutter_game/providers/game_notifier.dart';

import '../../game_logic/player.dart';
import 'continue_button.dart';

Container teamSelectionPage(
    isPlayerSelected,
    togglePlayerSelection,
    chosenTeamElector,
    gameState,
    changePhase,
    changeLocalPhase,
    getNoOfTeamMembers) {
  List<Player> playerNames = gameState.playerList;
  print(
      "Team Selector is: $chosenTeamElector, Current Player is: ${gameState.currentPlayer.email}");
  return Container(
    height: 400, // Adjust this height based on your needs
    child: Column(
      children: [
        const Gap(10),
        const Text(
          "Select a team",
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.green,
            fontFamily:
                'Stylish', // Use a historical or mythological style font
            shadows: [
              Shadow(
                color: Colors.black54,
                offset: Offset(2, 2),
                blurRadius: 4,
              ),
            ],
          ),
        ),
        Flexible(
            child: gameState.currentPlayer.email == chosenTeamElector
                ? ListView(
                    children: playerNames.map((player) {
                      bool isSelected = isPlayerSelected(player);

                      return ListTile(
                          title: Text(
                            player.name,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              fontFamily:
                                  'Stylish', // Use a historical or mythological style font
                              shadows: [
                                Shadow(
                                  color: Colors.black54,
                                  offset: Offset(2, 2),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                          ),
                          leading: Checkbox(
                              value: isSelected,
                              checkColor: Colors.white,
                              onChanged: (selected) => togglePlayerSelection(
                                  player, getNoOfTeamMembers)));
                    }).toList(),
                  )
                : SizedBox()),
        gameState.selectedTeam.length == getNoOfTeamMembers &&
                gameState.currentPlayer.email == chosenTeamElector
            ? continueButton(gameState.currentPhase, changePhase)
            : gameState.currentPhase > gameState.localCurrentPhase
                ? continueButton(gameState.currentPhase, changeLocalPhase)
                : Container(
                    child: const Text(
                      "Waiting for team to be selected",
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                        fontFamily:
                            'Stylish', // Use a historical or mythological style font
                        shadows: [
                          Shadow(
                            color: Colors.black54,
                            offset: Offset(2, 2),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),
                  ),
      ],
    ),
  );
}
