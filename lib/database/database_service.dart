import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';

class DatabaseService {
  final _fire = FirebaseFirestore.instance;
  final _real = FirebaseDatabase.instance;

  createGame(String gameId, String adminName) {
    try {
      print("Creating Database");
      _real.ref('games').set({
        "gameId": gameId,
        "adminName": adminName,
      });
      print("Created Database");
    } catch (e) {
      print("Error Occured in creating game");
    }
  }
}
