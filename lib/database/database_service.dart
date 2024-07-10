import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:polashi_flutter_game/game_logic/player.dart';

class DatabaseService {
  final _fire = FirebaseFirestore.instance;
  final _real = FirebaseDatabase.instance;

  rtCreateGame(String gameId, String adminPlayer) {
    try {
      print("Creating Realtime Database");
      _real.ref('games').child(gameId).set({
        "gameId": gameId,
        "adminEmail": adminPlayer,
      });
      print("Created Realtime Database");
    } catch (e) {
      print("Error Occured in creating Realtime Database");
    }
  }

  rtPushPlayer(String gameId, Player player) {
    try {
      print(
          "Creating Player ${player.email} ${player.name} ${player.score} ${player.role}");
      _real
          .ref('games/${gameId}/players')
          .child(player.playerid.toString())
          .set({
        "playerId": player.playerid,
        "name": player.name,
        "email": player.email,
        "score": player.score,
        "role": player.role,
      });
      print("Created Player");
    } catch (e) {
      print("Error Occured in creating Realtime Database");
    }
  }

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

  DatabaseReference? rtGetPlayers(String gameId) {
    DatabaseReference? data = null;
    try {
      print("Getting Realtime Database");
      data = _real.ref('games/${gameId}/players');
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
