import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  Future<User?> createUserWithEmailAndPassword(
      String name, String email, String password) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);

      cred.user?.updateProfile(displayName: name);
      return cred.user;
    } on FirebaseAuthException catch (e) {
      exceptionHandler(e.code);
    } catch (e) {
      log("Signup failed...");
    }
  }

  Future<User?> loginUserWithEmailAndPassword(
      String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
          email: email, password: password);
      return cred.user;
    } on FirebaseAuthException catch (e) {
      exceptionHandler(e.code);
    } catch (e) {
      log("Login failed...");
    }
  }

  Future<void> signout() async {
    try {
      _auth.signOut();
    } catch (e) {
      log("Signout failed...");
    }
  }
}

exceptionHandler(String code) {
  switch (code) {
    case "email-already-in-use":
      log("Email already in use");
    case "invalid-email":
      log("Invalid email");
    case "weak-password":
      log("Weak password");
    case "user-not-found":
      log("User not found");
    case "wrong-password":
      log("Wrong password");
    default:
      log("An error occurred");
  }
}
