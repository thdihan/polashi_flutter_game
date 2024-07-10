import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:polashi_flutter_game/wrapper.dart';

import 'auth/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // if (kIsWeb) {
  //   await Firebase.initializeApp(
  //       options: const FirebaseOptions(
  //           apiKey: "AIzaSyA22pEicq86EeGSVfrwCs2c0eL5Q64TfMc",
  //           databaseURL:
  //               "https://polashi-bli-default-rtdb.asia-southeast1.firebasedatabase.app",
  //           authDomain: "polashi-bli.firebaseapp.com",
  //           projectId: "polashi-bli",
  //           storageBucket: "polashi-bli.appspot.com",
  //           messagingSenderId: "1093883538672",
  //           appId: "1:1093883538672:web:342e69f8e54b9c7a46a635"));
  // } else {
  //   await Firebase.initializeApp();
  // }

  await Firebase.initializeApp(
      options: const FirebaseOptions(
          apiKey: "AIzaSyA22pEicq86EeGSVfrwCs2c0eL5Q64TfMc",
          databaseURL:
              "https://polashi-bli-default-rtdb.asia-southeast1.firebasedatabase.app",
          authDomain: "polashi-bli.firebaseapp.com",
          projectId: "polashi-bli",
          storageBucket: "polashi-bli.appspot.com",
          messagingSenderId: "1093883538672",
          appId: "1:1093883538672:web:342e69f8e54b9c7a46a635"));

  runApp(const ProviderScope(child: MainApp()));
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
        debugShowCheckedModeBanner: false, home: Wrapper());
  }
}
