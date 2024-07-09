import 'dart:developer';

import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:polashi_flutter_game/image_upload.dart';

import 'auth/auth_service.dart';
import 'auth/login_screen.dart';
import 'database/database_service.dart';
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
              label: "Image",
              onPressed: () {
                goToImageUploader(context);
              },
            ),
            const SizedBox(height: 20),
            CustomButton(
              label: "Create Game",
              onPressed: () async {
                await database.rtCreate("Dihan", "Hello");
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
}
