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
  var tempCurrentLevel = gameState.currentLevel + 1;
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
                changeLevel();
                print("/////////////////////$gameState.currentLevel");
                if (tempCurrentLevel < 5) {
                  decreasePhase();
                } else {
                  changePhase();
                }
                updateWinners();
                resetTeam();
                chooseNextTeamElector();
              })
            : gameState.currentPhase == 3 || gameState.currentPhase == 7
                ? continueButton(gameState.currentPhase, () {
                    if (gameState.currentLevel < 5) {
                      decreaseLocalPhase();
                    } else {
                      changeLocalPhase();
                    }
                    // gameState = gameState.copyWith(
                    //     currentLevel: gameState.currentLevel + 1);
                    resetTeam();
                    chooseNextTeamElector();
                  })
                : Text('Waiting for admin to continue...')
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
