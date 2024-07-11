import 'package:flutter/material.dart';

Container teamVoting(gameState, changePhase, changeLocalPhase, addToVotes,
    subtractFromVotes, hasVoted) {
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
      ],
    ),
  );
}
