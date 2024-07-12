import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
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
    height: 300,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Gap(40),
        Text(
          'Green Votes: ${gameState.greenVotes}',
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
        Gap(10),
        Text(
          'Red Votes: ${gameState.redVotes}',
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
        Gap(10),
        checkCurrentRoundWinner(gameState),
        Gap(20),
        gameState.currentPlayer.role == 'admin'
            ? continueButton(gameState.currentPhase, () {
                changeLevel();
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
                : const Text(
                    'Waiting for admin to continue...',
                    style: TextStyle(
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
                  )
      ],
    ),
  );
}

Text checkCurrentRoundWinner(gameState) {
  if (gameState.greenVotes >= gameState.redVotes) {
    return const Text(
      'Green Wins',
      style: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: Colors.green,
        fontFamily: 'Stylish', // Use a historical or mythological style font
        shadows: [
          Shadow(
            color: Colors.black54,
            offset: Offset(2, 2),
            blurRadius: 4,
          ),
        ],
      ),
    );
  } else {
    return const Text(
      'Red Wins',
      style: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: Colors.red,
        fontFamily: 'Stylish', // Use a historical or mythological style font
        shadows: [
          Shadow(
            color: Colors.black54,
            offset: Offset(2, 2),
            blurRadius: 4,
          ),
        ],
      ),
    );
  }
}
