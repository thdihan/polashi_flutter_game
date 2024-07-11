import 'package:flutter/material.dart';

Container teamVoting(
    gameState, changePhase, changeLocalPhase, changeVotes, hasVoted) {
  return Container(
    alignment: Alignment.center,
    height: 700, // Adjust this height based on your needs
    child: Column(
      children: [
        Flexible(
          child: ListView(
            children: gameState.team.map((player) {
              return ListTile(
                title: Text(player.name),
              );
            }).toList(),
          ),
        ),
        hasVoted
            ? Text("You have voted")
            : Row(
                children: [
                  ElevatedButton(
                    onPressed: () {
                      changeVotes(gameState.votes + 1);
                    },
                    child: Text("Yes"),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      changeVotes(gameState.votes - 1);
                    },
                    child: Text("No"),
                  ),
                ],
              ),
      ],
    ),
  );
}
