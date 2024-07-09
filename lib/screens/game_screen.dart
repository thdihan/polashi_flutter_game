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
  late int teamVote = 0;
  late int greenCount = 0;
  late int redCount = 0;
  late List<String> currentRoundWinner = [];
  late int currentRound = 0;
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
      case 3:
        return Container(
          alignment: Alignment.center,
          height: 700, // Adjust this height based on your needs
          child: Column(
            children: [
              Flexible(
                child: ListView(
                  children: selectedPlayers.map((player) {
                    return ListTile(
                      title: Text(player),
                    );
                  }).toList(),
                ),
              ),
              Row(
                children: [
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        teamVote++;
                        currentPhase = 4;
                      });
                    },
                    child: Text("Yes"),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        teamVote--;
                        currentPhase = 4;
                      });
                    },
                    child: Text("No"),
                  ),
                ],
              ),
            ],
          ),
        );
      case 4:
        bool isSelected = selectedPlayers.contains(card.name);
        return Container(
          alignment: Alignment.center,
          height: 200, // Adjust the height as per your UI needs
          child: isSelected
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          // Handle action for 'Yes'
                          greenCount++;
                          currentPhase = 5;
                        });
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green),
                      child: Text("Yes"),
                    ),
                    SizedBox(width: 16), // Spacer between buttons
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          // Handle action for 'No'
                          redCount++;
                          currentPhase = 5;
                        });
                      },
                      style:
                          ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      child: Text("No"),
                    ),
                  ],
                )
              : ElevatedButton(
                  onPressed: () {
                    setState(() {
                      currentPhase =
                          5; // Update to next phase or handle as needed
                    });
                  },
                  child: Text("Continue"),
                ),
        );
      case 5:
        if (greenCount > redCount) {
          currentRoundWinner.add('green');
        } else {
          currentRoundWinner.add('red');
        }
        List<Widget> boxes = currentRoundWinner.map((winner) {
          Color color = winner == 'green' ? Colors.green : Colors.red;
          return Container(
            width: 50,
            height: 50,
            margin: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color,
              border: Border.all(color: Colors.black),
            ),
          );
        }).toList();

        return Container(
            alignment: Alignment.center,
            height: 200, // Adjust the height as per your UI needs
            child: Column(children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: boxes,
              ),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    currentPhase = 0;
                    greenCount = 0;
                    redCount = 0;
                    if (currentRound == 4) {
                      currentPhase = 6;
                    } else {
                      currentRound += 1;
                    }
                  });
                },
                child: Text("Continue"),
              ),
            ]));
      case 6:
        int greenCount =
            currentRoundWinner.where((winner) => winner == 'green').length;
        int redCount =
            currentRoundWinner.where((winner) => winner == 'red').length;
        Color color = greenCount > redCount ? Colors.green : Colors.red;

        return Container(
          alignment: Alignment.center,
          height: 200, // Adjust the height as per your UI needs
          color: color,
          child: Text(
            greenCount > redCount ? 'Green Wins!' : 'Red Wins!',
            style: TextStyle(color: Colors.white, fontSize: 24),
          ),
        );
      default:
        return Container();
    }
  }
}
