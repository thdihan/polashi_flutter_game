import 'package:flutter/material.dart';
import 'package:polashi_flutter_game/image_upload.dart';
import 'package:polashi_flutter_game/screens/game_screen.dart';

import 'auth/auth_service.dart';
import 'database/database_service.dart';
import 'screens/game_code_screen.dart';
import 'widgets/button.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    final database = DatabaseService();

    var username = auth.currentUser?.displayName;
    print(auth.currentUser?.displayName ?? "No User");
    return Scaffold(
      body: Align(
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Welcome $username",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w400),
            ),
            const SizedBox(height: 20),
            CustomButton(
              label: "Create Game",
              onPressed: () {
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
