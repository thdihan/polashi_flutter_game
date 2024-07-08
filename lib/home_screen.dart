import 'dart:developer';

import 'package:flutter/material.dart';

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
    // var username = auth.currentUser.displayname;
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
              onPressed: () async {
                await database.createGame("1234", "dihan");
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
}
