import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:polashi_flutter_game/image_upload.dart';
import 'package:polashi_flutter_game/screens/game_screen.dart';

import 'auth/auth_service.dart';
// import 'database/database_service.dart';
import 'game_logic/player.dart';
import 'providers/game_notifier.dart';
import 'screens/game_code_screen.dart';
import 'widgets/button.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String createGameId() {
    String gameId = Random().nextInt(10012).toString();
    return gameId;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = AuthService();
    // final database = DatabaseService();
    // final gameState = ref.watch(gameNotifierProvider);

    var username = auth.currentUser?.displayName;
    print(auth.currentUser?.displayName ?? "No User");
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/bg.jpg'), // Adjust the path to your image
            fit: BoxFit.cover,
          ),
        ),
        child: Align(
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.black54, // Semi-transparent background
                  borderRadius: BorderRadius.circular(
                      16.0), // Border radius for rounded corners
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    "Polashi",
                    style: TextStyle(
                      fontSize: 86,
                      fontWeight: FontWeight.bold,
                      color: Colors.yellow.shade900,
                      fontFamily:
                          'MedievalSharp', // Use a historical or mythological style font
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
              const SizedBox(height: 20),
              CustomButton(
                label: "Create Game",
                onPressed: () {
                  final gameId = createGameId();
                  final playerList = [
                    Player("1", auth.currentUser?.displayName ?? "",
                        auth.currentUser?.email ?? "", 0, 'admin', null)
                  ];

                  ref.read(gameNotifierProvider.notifier).setGameId(gameId);
                  ref.read(gameNotifierProvider.notifier).setCurrentPhase(0);
                  ref.read(gameNotifierProvider.notifier).setCurrentLevel(0);
                  ref
                      .read(gameNotifierProvider.notifier)
                      .setLocalCurrentPhase(0);

                  ref
                      .read(gameNotifierProvider.notifier)
                      .setPlayerList(playerList);
                  ref
                      .read(gameNotifierProvider.notifier)
                      .setCurrentRoundWinner(gameId, '');

                  goToGameScreen(context, "admin");
                },
              ),
              const SizedBox(height: 20),
              CustomButton(
                label: "Enter Into Game",
                onPressed: () {
                  goToGameCodeScreen(context);
                },
              ),
              const SizedBox(height: 20),
              CustomButton(
                label: "Sign Out",
                onPressed: () async {
                  await auth.signout();
                },
              )
            ],
          ),
        ),
      ),
    );
  }

  goToImageUploader(BuildContext context) => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ImageUpload()),
      );

  goToGameScreen(BuildContext context, String role) => Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => GameScreen(
                  playerRole: role,
                  gameId: "",
                )),
      );
  goToGameCodeScreen(BuildContext context) => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => GameCodeScreen()),
      );
}
