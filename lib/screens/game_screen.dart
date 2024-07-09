import 'package:flutter/material.dart';
import 'package:polashi_flutter_game/game_logic/player_card.dart';

import '../game_logic/game.dart';
import 'player_card_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  List<String> selectedPlayers = [];
  var currentPhase = 0;
  final game = Game();
  late PlayerCard card;
  @override
  void initState() {
    super.initState();
    game.initializeCards();
    card = game.getRandomCard();
  }

  bool _isPlayerSelected(String player) {
    return selectedPlayers.contains(player);
  }

  //   bool _isSelectionEnabled(Player player) {
  //   return widget.currentElector ==
  //           widget.players
  //               .firstWhere((p) => p.username == widget.currentUser) &&
  //       !isSelectionConfirmed &&
  //       player !=
  //           widget
  //               .currentElector; // Only elector can select before confirmation
  // }

  void _togglePlayerSelection(String player) {
    setState(() {
      if (selectedPlayers.contains(player)) {
        selectedPlayers.remove(player);
      } else {
        if (selectedPlayers.length < 3) {
          // Adjust logic based on player count
          selectedPlayers.add(player);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CardScreen(card: card),
          nextPhase(context),
        ],
      ),
    ));
  }

  Container nextPhase(BuildContext context) {
    switch (currentPhase) {
      case 0:
        return Container(
          height: 200,
          width: 200,
          child: ElevatedButton(
            onPressed: () {
              setState(() {
                currentPhase = 1;
              });
              ;
            },
            child: Text("Continue"),
          ),
        );
      case 1:
        List<String> players = game.showPlayers(card);
        return Container(
            height: 200,
            width: 200,
            child: Column(
              children: [
                Text("Players:"),
                ...players.map((e) => Text(e)),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      currentPhase = 2;
                    });
                  },
                  child: Text("Continue"),
                ),
              ],
            ));
      case 2:
        List<String> playerNames = game.getPlayerNames();
        return Container(
          height: 700, // Adjust this height based on your needs
          child: Column(
            children: [
              Flexible(
                child: ListView(
                  children: playerNames.map((player) {
                    bool isSelected = _isPlayerSelected(player);
                    // bool isEnabled = _isSelectionEnabled(player);

                    // if (player == widget.currentElector) {
                    //   return Container(); // Exclude elector from selection list
                    // }

                    return ListTile(
                        title: Text(player),
                        leading: Checkbox(
                            value: isSelected,
                            onChanged: (selected) =>
                                _togglePlayerSelection(player)));
                  }).toList(),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    currentPhase = 3;
                  });
                },
                child: Text("Continue"),
              ),
            ],
          ),
        );

      default:
        return Container();
    }
  }
}
