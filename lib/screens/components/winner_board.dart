import 'package:flutter/material.dart';

Container winnerBoard(gameState) {
  return Container(
    alignment: Alignment.center,
    height: 700, // Adjust this height based on your needs
    child: Column(
      children: [
        Flexible(
          child: ListView.builder(
            itemCount: 5,
            itemBuilder: (context, index) {
              return ListTile(
                title: Text(
                  "${gameState.greenWinnerCount.contains("$index") ? "Green" : "Red"}",
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            "The winner is ${gameState.greenWinnerCount.length > gameState.redWinnerCount.length ? "Green" : "Red"}",
            style: TextStyle(color: Colors.black, fontSize: 24),
          ),
        )
      ],
    ),
  );
}
