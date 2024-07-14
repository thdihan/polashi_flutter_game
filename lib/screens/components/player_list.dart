import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:polashi_flutter_game/database/database_service.dart';

import 'continue_button.dart';

Container showPlayerList(final gameState, changeStateValue, changeLocalPhase) {
  return Container(
      height: 570,
      child: Column(
        children: [
          Flexible(
            child: ListView.builder(
              itemCount: gameState.playerList.length,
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
                          "${gameState.playerList[index].name}",
                          style: gameState.playerList[index].role == 'admin'
                              ? const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Color.fromARGB(255, 0, 179, 6),
                                  fontFamily:
                                      'Stylish', // Use a historical or mythological style font
                                  shadows: [
                                    Shadow(
                                      color: Colors.black,
                                      offset: Offset(2, 2),
                                      blurRadius: 4,
                                    ),
                                  ],
                                )
                              : const TextStyle(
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
          ),
          gameState?.currentPlayer?.role == 'admin'
              ? continueButton(gameState.currentPhase, changeStateValue)
              : gameState.currentPhase > gameState.localCurrentPhase
                  ? continueButton(gameState.currentPhase, changeLocalPhase)
                  : Container(
                      child: const Text(
                        "Waiting for admin to continue",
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
                    )
        ],
      ));
}

// Container showPlayerList(String gameId, DatabaseService database,
//     var currentPhase, Function changeStateValue) {
//   return Container(
//     height: 200,
//     child: Column(
//       children: [
//         Flexible(
//             child: StreamBuilder<DatabaseEvent>(
//                 stream: database.rtGetPlayers(gameId)?.onValue,
//                 builder: (context, snapshot) {
//                   if (snapshot.hasData &&
//                       snapshot.data!.snapshot.value != null) {
//                     final data = snapshot.data!.snapshot.value;

//                     // Check if data is a Map or a List
//                     if (data is Map<dynamic, dynamic>) {
//                       final users = data as Map<dynamic, dynamic>;
//                       final playerNames = users.values
//                           .map((user) => user['name'] as String)
//                           .toList();

//                       return ListView.builder(
//                         itemCount: playerNames.length,
//                         itemBuilder: (context, index) {
//                           return ListTile(
//                             title: Text(playerNames[index]),
//                           );
//                         },
//                       );
//                     } else if (data is List<dynamic>) {
//                       final users = data as List<dynamic>;
//                       final playerNames = users
//                           .where(
//                               (user) => user != null) // Ensure no null values
//                           .map((user) => (user as Map)['name'] as String)
//                           .toList();

//                       return ListView.builder(
//                         itemCount: playerNames.length,
//                         itemBuilder: (context, index) {
//                           return ListTile(
//                             title: Text(playerNames[index]),
//                           );
//                         },
//                       );
//                     } else {
//                       return Center(child: Text("No data available"));
//                     }
//                   } else {
//                     return Center(child: Text("No data available"));
//                   }
//                 })),
//         continueButton(currentPhase, changeStateValue)
//       ],
//     ),
//   );
// }
