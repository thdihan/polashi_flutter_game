import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'continue_button.dart';

Container showCard(gameState, changeLocalPhase, changeCurrentPhase) {
  return Container(
    height: 200,
    width: 200,
    child: Column(
      children: [
        // Text(
        //   "Card: ${gameState?.currentPlayer?.card?.name ?? 'No Card'}",
        //   style: const TextStyle(
        //     fontSize: 24,
        //     fontWeight: FontWeight.bold,
        //     color: Colors.white,
        //     fontFamily:
        //         'Stylish', // Use a historical or mythological style font
        //     shadows: [
        //       Shadow(
        //         color: Colors.black54,
        //         offset: Offset(2, 2),
        //         blurRadius: 4,
        //       ),
        //     ],
        //   ),
        // ),
        Gap(30),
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
