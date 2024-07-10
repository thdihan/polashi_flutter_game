import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';

class DatabaseService {
  final _fire = FirebaseFirestore.instance;
  final _real = FirebaseDatabase.instance;

  rtCreate(String name, String email) {
    try {
      print("Creating Realtime Database");
      _real.ref('users').child(Random().nextInt(12).toString()).set({
        "name": name,
        "email": email,
      });
      print("Created Realtime Database");
    } catch (e) {
      print("Error Occured in creating Realtime Database");
    }
  }

  DatabaseReference? rtGetUsers() {
    DatabaseReference? data = null;
    try {
      print("Getting Realtime Database");
      data = _real.ref('users');
      // data.onValue.listen((event) {
      //   print(event.snapshot.value);
      //   (event.snapshot.value as List).toList().map((e) {
      //     changeStateValue(e.name);
      //     print(e['name']);
      //     return e['name'];
      //   }).toList();
      // });
      print("Got Realtime Database");
    } catch (e) {
      print("Error Occured in getting Realtime Database");
    }

    return data;
  }

  create(String name, String email) {
    try {
      print("Creating Database");
      _fire.collection('users').add({
        "name": name,
        "email": email,
      });
      print("Created Database");
    } catch (e) {
      print("Error Occured in creating Database");
    }
  }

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
