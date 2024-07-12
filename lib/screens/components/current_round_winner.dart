import 'package:flutter/material.dart';
import 'package:polashi_flutter_game/screens/components/continue_button.dart';

Container currentRoundWinner(
    gameState,
    decreaseLocalPhase,
    decreasePhase,
    changeLocalPhase,
    changePhase,
    changeLevel,
    resetTeam,
    updateWinners,
    chooseNextTeamElector) {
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
                } else {
                  changePhase();
                }
                changeLevel();
                updateWinners();
                resetTeam();
                chooseNextTeamElector();
              })
            : continueButton(gameState.currentPhase, () {
                if (gameState.currentLevel < 4) {
                  decreaseLocalPhase();
                } else {
                  changeLocalPhase();
                }
                gameState = gameState.copyWith(
                    currentLevel: gameState.currentLevel + 1);
                gameState = gameState.copyWith(
                    greenWinnerCount: gameState.greenWinnerCount,
                    redWinnerCount: gameState.redWinnerCount);
                resetTeam();
                // gameState =
                //     gameState.copyWith(teamSelector: gameState.teamSelector);
              })
      ],
    ),
  );
}

String checkCurrentRoundWinner(gameState) {
  if (gameState.greenVotes >= gameState.redVotes) {
    return "Green Wins!";
  } else {
    return "Red Wins!";
  }
}
