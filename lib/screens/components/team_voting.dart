import 'package:flutter/material.dart';

Container teamVoting(
    gameState, changePhase, changeLocalPhase, changeVotes, hasVoted) {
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
                      print("Votes: ${gameState.votes}");
                      await changeVotes(gameState.votes + 1);
                      print("Votes: ${gameState.votes}");
                    },
                    child: Text("Yes"),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      print("Votes: ${gameState.votes}");
                      await (gameState.votes - 1);
                      print("Votes: ${gameState.votes}");
                    },
                    child: Text("No"),
                  ),
                ],
              ),
      ],
    ),
  );
}
