import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    final auth = AuthService();
    return Scaffold(
      appBar: AppBar(
        title: Text('Enter Game ID'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _gameIdController,
              decoration: InputDecoration(
                labelText: 'Game ID',
              ),
            ),
            SizedBox(height: 16.0),
            CustomButton(
                label: "Enter Game",
                onPressed: () {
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
                })
          ],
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
