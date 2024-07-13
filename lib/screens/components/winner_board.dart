import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

Container winnerBoard(gameState) {
  return Container(
    alignment: Alignment.center,
    height: 700, // Adjust this height based on your needs
    child: SingleChildScrollView(
      child: Column(
        children: [
          const Text(
            'Game Results: ',
            style: TextStyle(
              fontSize: 32,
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
          const Gap(30),
          Expanded(
            child: SizedBox(
              height: 400, // Set a fixed height for the ListView
              child: ListView.builder(
                itemCount: 5,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Center(
                      child: Text(
                        "Level ${index + 1} winner: ${gameState.greenWinnerCount.contains("$index") ? "Green" : "Red"}",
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
          ),
          const Gap(40),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              "The winner of the game is ${gameState.greenWinnerCount.length > gameState.redWinnerCount.length ? "Green" : "Red"}",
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
        ],
      ),
    ),
  );
}
