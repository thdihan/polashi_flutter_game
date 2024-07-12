import 'package:flutter/material.dart';
import 'package:polashi_flutter_game/providers/game_notifier.dart';

import '../../game_logic/player.dart';
import 'continue_button.dart';

Container deductMirMadan(isPlayerSelectedForDeduction, togglePlayerDeduction,
    gameState, deductedPlayers, checkIfDeductedIsCorrect) {
  List<Player> playerNames = gameState.playerList;
  return Container(
    height: 700, // Adjust this height based on your needs
    child: Column(
      children: [
        Flexible(
            child: ListView(
          children: playerNames.map((player) {
            bool isSelected = isPlayerSelectedForDeduction(player);

            return ListTile(
                title: Text(player.name),
                leading: Checkbox(
                    value: isSelected,
                    onChanged: (selected) => togglePlayerDeduction(player)));
          }).toList(),
        )),
        deductedPlayers.length > 0
            ? continueButton(gameState.currentPhase, checkIfDeductedIsCorrect)
            : Text("Choose Mir Madan")
      ],
    ),
  );
}
