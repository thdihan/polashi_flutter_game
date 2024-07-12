import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:polashi_flutter_game/screens/components/continue_button.dart';
import 'package:polashi_flutter_game/widgets/button.dart';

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
    height: 400, // Adjust this height based on your needs
    child: Column(
      children: [
        const Gap(10),
        const Text(
          "Selected team",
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
          child: ListView.builder(
            itemCount: gameState.team.length,
            itemBuilder: (context, index) {
              return ListTile(
                title: Center(
                  child: Text(
                    gameState.team[index].name,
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
                ),
              );
            },
          ),
        ),
        hasVoted
            ? Text(
                "You have voted",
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
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomButton(
                    onPressed: () async {
                      await addToVotes();
                    },
                    label: "Yes",
                  ),
                  Gap(20),
                  CustomButton(
                    onPressed: () async {
                      await subtractFromVotes();
                    },
                    label: "No",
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
                      ? {decreasePhase(), chooseNextTeamElectorWithDB()}
                      : {chooseNextTeamElector(), decreaseLocalPhase()};
                  setHasVotedToFalse();
                  resetTeam();
                }
              })
            : Text(
                "Waiting for others to vote...",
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
              )
      ],
    ),
  );
}
