import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:polashi_flutter_game/screens/components/continue_button.dart';

import '../../game_logic/player.dart';

Container showSpecificPlayerList(gameState, players, String specificText,
    changeLocalPhase, changeGamePhase) {
  return Container(
      height: 570,
      child: Column(
        children: [
          Gap(20),
          const Text("Specific Players: ",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontFamily: 'Stylish',
                shadows: [
                  Shadow(
                    color: Colors.black54,
                    offset: Offset(2, 2),
                    blurRadius: 4,
                  ),
                ],
              )),
          Text(
            specificText,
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
          Gap(20),
          ListView.builder(
            shrinkWrap: true,
            itemCount: players.length,
            itemBuilder: (context, index) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.2),
                        width: 2,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 80, vertical: 3),
                      child: Text(
                        players[index].name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontFamily: 'Stylish',
                          shadows: [
                            Shadow(
                              color: Colors.black,
                              offset: Offset(2, 2),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ),
                    ),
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
