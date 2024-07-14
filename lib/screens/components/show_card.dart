import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'continue_button.dart';

Container showCard(gameState, changeLocalPhase, changeCurrentPhase) {
  return Container(
    height: 570,
    width: 200,
    child: Column(
      children: [
        Gap(40),
        Container(
          height: 230,
          width: 150,
          decoration: BoxDecoration(
            color: gameState.currentPlayer?.card?.team == 'green'
                ? Colors.green.withOpacity(0.8)
                : Colors.red.withOpacity(0.8),
            borderRadius:
                BorderRadius.circular(10), // Set the desired border radius here
          ),
          child: Center(
            child: Text(
              "${gameState.currentPlayer?.card?.name}",
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w500,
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
        ),
        Gap(150),
        gameState.currentPlayer.role == 'admin'
            ? continueButton(gameState.currentPhase, changeCurrentPhase)
            : gameState.currentPlayer.role == 'player' &&
                    gameState.currentPhase > gameState.localCurrentPhase
                ? continueButton(gameState.currentPhase, changeLocalPhase)
                : const Text(
                    "Waiting for admin...",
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
                  ),
      ],
    ),
  );
}
