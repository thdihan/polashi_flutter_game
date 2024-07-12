import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:polashi_flutter_game/screens/components/continue_button.dart';

import '../../game_logic/player.dart';

Container showSpecificPlayerList(
    gameState, List<Player> players, changeLocalPhase, changeGamePhase) {
  return Container(
      height: 200,
      width: 200,
      child: Column(
        children: [
          const Text(
            'Others:',
            style: TextStyle(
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
          ListView.builder(
            shrinkWrap: true,
            itemCount: players.length,
            itemBuilder: (context, index) {
              return Center(
                child: Text(
                  "${players[index].card?.name}",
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
              );
            },
          ),
          Gap(30),
          gameState.currentPlayer.role == 'admin'
              ? continueButton(gameState.currentPhase, changeGamePhase)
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
      ));
}
