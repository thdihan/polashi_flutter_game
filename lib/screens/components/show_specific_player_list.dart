import 'package:flutter/material.dart';
import 'package:polashi_flutter_game/screens/components/continue_button.dart';

Container showSpecificPlayerList(
    List<String> players, var currentPhase, Function changeStateValue) {
  return Container(
      height: 200,
      width: 200,
      child: Column(
        children: [
          Text("Players:"),
          ...players.map((e) => Text(e)),
          continueButton(currentPhase, changeStateValue),
        ],
      ));
}
