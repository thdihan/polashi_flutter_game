import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

import 'continue_button.dart';

Container roundEndVote(
    isSelected,
    hasVotedRedGreen,
    gameState,
    changeHasVotedRedGreen,
    changeGreenVotes,
    changeRedVotes,
    changePhase,
    changeLocalPhase) {
  return Container(
      alignment: Alignment.center,
      height: 200, // Adjust the height as per your UI needs
      child: isSelected && hasVotedRedGreen == false
          ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () {
                    changeGreenVotes();
                    changeHasVotedRedGreen();
                  },
                  style:
                      ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  child: Text("Green"),
                ),
                SizedBox(width: 16), // Spacer between buttons
                ElevatedButton(
                  onPressed: () {
                    changeRedVotes();
                    changeHasVotedRedGreen();
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  child: Text("Red"),
                ),
              ],
            )
          : (gameState.greenVotes + gameState.redVotes) == gameState.team.length
              ? gameState?.currentPlayer?.role == 'admin'
                  ? continueButton(gameState.currentPhase, changePhase)
                  : gameState.currentPhase > gameState.localCurrentPhase
                      ? continueButton(gameState.currentPhase, changeLocalPhase)
                      : Container(
                          child: Text(
                            "Waiting for admin to continue",
                            style: TextStyle(
                              color: Colors.red,
                            ),
                          ),
                        )
              : Text(
                  "Waiting for other selected player to vote...${gameState.team.length}...${gameState.greenVotes + gameState.redVotes}"));
}
