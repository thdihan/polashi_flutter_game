import 'package:flutter/material.dart';
import 'package:polashi_flutter_game/screens/components/deduct_mir_madan.dart';

import '../../game_logic/player.dart';

Container winnerBoard(gameState, togglePlayerDeduction,
    isPlayerSelectedForDeduction, deductedPlayers, checkIfDeductedIsCorrect) {
  int doesMirZafarExist = gameState.playerList.firstWhere(
      (player) => player.card.name == 'Mir Zafar',
      orElse: () => -1);
  return Container(
    alignment: Alignment.center,
    height: 700, // Adjust this height based on your needs
    child: Column(
      children: [
        Flexible(
          child: ListView.builder(
            itemCount: 5,
            itemBuilder: (context, index) {
              return ListTile(
                title: Text(
                  "${gameState.greenWinnerCount.contains("$index") ? "Green" : "Red"}",
                ),
              );
            },
          ),
        ),
        //  Padding(
        //           padding: const EdgeInsets.all(8.0),
        //           child: Text(
        //             "The winner is ${gameState.greenWinnerCount.length > gameState.redWinnerCount.length ? "Green" : "Red"}",
        //             style: TextStyle(color: Colors.black, fontSize: 24),
        //           ),
        //         )
        gameState.greenWinnerCount.length < gameState.redWinnerCount.length
            ? const Padding(
                padding: EdgeInsets.all(8.0),
                child: Text(
                  "The winner is Red}",
                  style: TextStyle(color: Colors.black, fontSize: 24),
                ),
              )
            : gameState.isDeductionCorrect == ''
                ? gameState.currentPlayer.card.name == 'Mir Zafar'
                    ? deductMirMadan(
                        isPlayerSelectedForDeduction,
                        togglePlayerDeduction,
                        gameState,
                        deductedPlayers,
                        checkIfDeductedIsCorrect)
                    : const Text("Waiting for Mir Madan to be deducted...")
                : gameState.isDeductionCorrect == 'true'
                    ? const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text(
                          "The winner is Red}",
                          style: TextStyle(color: Colors.black, fontSize: 24),
                        ),
                      )
                    : const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text(
                          "The winner is Green}",
                          style: TextStyle(color: Colors.black, fontSize: 24),
                        ),
                      )
      ],
    ),
  );
}
