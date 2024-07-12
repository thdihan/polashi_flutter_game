import 'package:flutter/material.dart';
import 'package:polashi_flutter_game/screens/components/continue_button.dart';

Container teamVoting(
    gameState,
    changePhase,
    changeLocalPhase,
    addToVotes,
    subtractFromVotes,
    hasVoted,
    decreaseLocalPhase,
    decreasePhase,
    setHasVotedToFalse,
    resetTeam,
    chooseNextTeamElectorWithDB,
    chooseNextTeamElector) {
  return Container(
    alignment: Alignment.center,
    height: 700, // Adjust this height based on your needs
    child: Column(
      children: [
        Flexible(
          child: ListView.builder(
            itemCount: gameState.team.length,
            itemBuilder: (context, index) {
              return ListTile(
                title: Text(gameState.team[index].name),
              );
            },
          ),
        ),
        hasVoted
            ? Text("You have voted")
            : Row(
                children: [
                  ElevatedButton(
                    onPressed: () async {
                      await addToVotes();
                    },
                    child: Text("Yes"),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      await subtractFromVotes();
                    },
                    child: Text("No"),
                  ),
                ],
              ),
        gameState.playerList.length ==
                (gameState.positiveVotes + gameState.negativeVotes)
            ? continueButton(gameState.currentPhase, () {
                if (gameState.positiveVotes >= gameState.negativeVotes) {
                  gameState.currentPlayer.role == 'admin'
                      ? changePhase()
                      : changeLocalPhase();
                  setHasVotedToFalse();
                } else {
                  gameState.currentPlayer.role == 'admin'
                      ? () {
                          chooseNextTeamElectorWithDB();
                          decreasePhase();
                        }
                      : () {
                          chooseNextTeamElector();
                          decreaseLocalPhase();
                        };
                  setHasVotedToFalse();
                  resetTeam();
                }
              })
            : Text("Waiting for others to vote...")
      ],
    ),
  );
}
