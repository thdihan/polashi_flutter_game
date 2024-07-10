import 'package:flutter/material.dart';
import 'package:polashi_flutter_game/screens/game_screen.dart';
import 'package:polashi_flutter_game/widgets/button.dart';

class GameCodeScreen extends StatelessWidget {
  final TextEditingController _gameIdController = TextEditingController();

  GameCodeScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
