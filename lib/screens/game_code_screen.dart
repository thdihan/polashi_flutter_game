import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:polashi_flutter_game/screens/game_screen.dart';
import 'package:polashi_flutter_game/widgets/button.dart';

import '../auth/auth_service.dart';
import '../game_logic/player.dart';
import '../providers/game_notifier.dart';

class GameCodeScreen extends ConsumerWidget {
  final TextEditingController _gameIdController = TextEditingController();

  GameCodeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameNotifierProvider);
    final auth = AuthService();
    return Scaffold(
      body: Container(
        height: MediaQuery.of(context).size.height,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/bg.jpg'), // Adjust the path to your image
            fit: BoxFit.cover,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Enter Game Id',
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
              TextField(
                controller: _gameIdController,
                decoration: const InputDecoration(
                  labelText: 'Game ID',
                  labelStyle: const TextStyle(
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
              Gap(16),
              CustomButton(
                  label: "Enter Game",
                  onPressed: () {
                    if (gameState.currentPhase != 0) {
                      ref
                          .read(gameNotifierProvider.notifier)
                          .setGameId(_gameIdController.text);

                      final playerList = [
                        Player(
                            auth.currentUser?.displayName ?? "",
                            auth.currentUser?.displayName ?? "",
                            auth.currentUser?.email ?? "",
                            0,
                            'player',
                            null)
                      ];

                      ref
                          .read(gameNotifierProvider.notifier)
                          .setPlayerList(playerList);
                      ref
                          .read(gameNotifierProvider.notifier)
                          .setLocalCurrentPhase(0);

                      goToGameScreen(context, "player");
                    } else {
                      const Text(
                        'Enter another Game Id.This one has already started or does not exist.',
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
                      );
                    }
                  })
            ],
          ),
        ),
      ),
    );
  }

  goToGameScreen(BuildContext context, String role) => Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => GameScreen(
                  playerRole: role,
                  gameId: _gameIdController.text,
                )),
      );
}
