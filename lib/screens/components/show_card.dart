import 'package:flutter/material.dart';

import 'continue_button.dart';

Container showCard(gameState, changeLocalPhase, changeCurrentPhase) {
  return Container(
    height: 200,
    width: 200,
    child: Column(
      children: [
        Text("Card: ${gameState?.currentPlayer?.card?.name ?? 'No Card'}"),
        gameState.currentPlayer.role == 'admin'
            ? continueButton(gameState.currentPhase, changeCurrentPhase)
            : gameState.currentPlayer.role == 'player' &&
                    gameState.currentPhase > gameState.localCurrentPhase
                ? continueButton(gameState.currentPhase, changeLocalPhase)
                : Text("Waiting for admin..."),
      ],
    ),
  );
}
