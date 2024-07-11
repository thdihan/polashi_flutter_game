import 'package:flutter/material.dart';

Container showCard(gameState, updatePhaseCount, updateCurrentPhase) {
  return Container(
    height: 200,
    width: 200,
    child: Column(
      children: [
        Text("Card: ${gameState?.currentPlayer?.card?.name ?? 'No Card'}"),
        gameState.currentPlayer.role == 'player'
            ? ElevatedButton(
                onPressed: () {
                  // updatePhaseCount();
                },
                child: Text("Next"),
              )
            : gameState.currentPlayer.role == 'admin' &&
                    gameState.phaseCount == gameState.playerList.length - 1
                ? ElevatedButton(
                    onPressed: () {
                      // updateCurrentPhase();
                    },
                    child: Text("Continue"),
                  )
                : Text("Waiting..."),
      ],
    ),
  );
}
