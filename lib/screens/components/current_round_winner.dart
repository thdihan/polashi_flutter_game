import 'package:flutter/material.dart';
import 'package:polashi_flutter_game/screens/components/continue_button.dart';

Container currentRoundWinner(gameState, decreaseLocalPhase, decreasePhase,
    changeLocalPhase, changePhase, changeLevel) {
  return Container(
    alignment: Alignment.center,
    height: 200,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Green Votes: ${gameState.greenVotes}',
          style: TextStyle(fontSize: 20),
        ),
        Text(
          'Red Votes: ${gameState.redVotes}',
          style: TextStyle(fontSize: 20),
        ),
        Text(
          checkCurrentRoundWinner(gameState),
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 20),
        gameState.currentPlayer.role == 'admin'
            ? continueButton(gameState.currentPhase, () {
                if (gameState.currentLevel < 4) {
                  decreasePhase();
                  changeLevel();
                } else {
                  changePhase();
                }
              })
            : continueButton(gameState.currentPhase, () {
                if (gameState.currentLevel < 4) {
                  decreaseLocalPhase();
                  changeLevel();
                } else {
                  changeLocalPhase();
                }
              })
      ],
    ),
  );
}

String checkCurrentRoundWinner(gameState) {
  if (gameState.greenVotes >= gameState.redVotes) {
    gameState.setCurrentRoundWinner(gameState.gameId, 'g');
    return "Green Wins!";
  } else if (gameState.redVotes > gameState.greenVotes) {
    gameState.setCurrentRoundWinner(gameState.gameId, 'r');
    return "Red Wins!";
  } else {
    return "It's a Tie!";
  }
}
