import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:polashi_flutter_game/game_logic/player_card.dart';
import 'package:polashi_flutter_game/screens/components/player_list.dart';
import 'package:polashi_flutter_game/screens/components/round_end_vote.dart';
import 'package:polashi_flutter_game/screens/components/show_card.dart';
import 'package:polashi_flutter_game/screens/components/team_voting.dart';
import 'package:polashi_flutter_game/screens/components/winner_board.dart';

import '../auth/auth_service.dart';
import '../database/database_service.dart';
import '../game_logic/game.dart';
import '../game_logic/player.dart';
import '../providers/game_notifier.dart';
import 'components/current_round_winner.dart';
import 'components/show_specific_player_list.dart';
import 'components/team_selection.dart';

class GameScreen extends ConsumerStatefulWidget {
  var playerRole;
  var gameId;

  GameScreen({super.key, required this.playerRole, required this.gameId});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  final auth = AuthService();
  final database = DatabaseService();

  // List<Player> playerList = [];
  List<Player> selectedPlayers = [];
  final game = Game();
  late PlayerCard card;
  late int teamVote = 0;
  late int greenCount = 0;
  late int redCount = 0;
  late int currentRound = 0;
  late Future<Player> player;
  late bool hasVoted = false;
  late bool hasVotedRedGreen = false;

  @override
  void initState() {
    super.initState();
    game.initializeCards();
    // playerList = database.rtGetUsers();

    if (widget.playerRole == "admin") {
      // gameId = createGameId();
      // player = createPlayer();
    } else {
      // player = createPlayer();
    }
  }

  // String createGameId() {
  //   String gameId = Random().nextInt(10012).toString();
  //   database.rtCreateGame(gameId, auth.currentUser?.email ?? "");
  //   return gameId;
  // }

  // Future<Player> createPlayer() async {
  //   String playerId = Random().nextInt(10012).toString();
  //   Player player = Player(playerId, auth.currentUser?.displayName ?? "",
  //       auth.currentUser?.email ?? "", 0, widget.playerRole);
  //   String Id = await gameId;
  //   await database.rtPushPlayer(Id, player);
  //   return player;
  // }

  bool isPlayerSelected(Player player) {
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

  void togglePlayerSelection(Player player, int limit) {
    setState(() {
      if (selectedPlayers.contains(player)) {
        selectedPlayers.remove(player);
      } else {
        if (selectedPlayers.length < limit) {
          // Adjust logic based on player count
          selectedPlayers.add(player);
        }
      }
    });
    ref.read(gameNotifierProvider.notifier).setSelectedTeam(selectedPlayers);
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameNotifierProvider);
    String gameId = gameState.gameId;
    return Scaffold(
        body: SingleChildScrollView(
      child: Container(
        height: MediaQuery.of(context).size.height,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/bg.jpg'), // Adjust the path to your image
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // CardScreen(card: card),
              gameState.currentLevel == 5
                  ? const Text(
                      'Game Finished',
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontFamily:
                            'Stylish', // Use a historical or mythological style font
                        shadows: [
                          Shadow(
                            color: Colors.black54,
                            offset: Offset(2, 2),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    )
                  : Text(
                      'Current Level: ${gameState.currentLevel + 1}',
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontFamily:
                            'Stylish', // Use a historical or mythological style font
                        shadows: [
                          Shadow(
                            color: Colors.black54,
                            offset: Offset(2, 2),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),
              Text(
                'Game ID: $gameId',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily:
                      'Stylish', // Use a historical or mythological style font
                  shadows: [
                    Shadow(
                      color: Colors.black54,
                      offset: Offset(2, 2),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
              gameState.currentPhase > 0 && gameState.localCurrentPhase > 0
                  ? Text(
                      'Your Card: ${gameState.currentPlayer?.card?.name}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontFamily:
                            'Stylish', // Use a historical or mythological style font
                        shadows: [
                          Shadow(
                            color: Colors.black54,
                            offset: Offset(2, 2),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    )
                  : Gap(10),

              nextPhase(context, gameState),
            ],
          ),
        ),
      ),
    ));
  }

  Container nextPhase(BuildContext context, GameState gameState) {
    int currentPhase = gameState.localCurrentPhase;
    switch (currentPhase) {
      case 0:
        return showPlayerList(gameState, () async {
          await ref.read(gameNotifierProvider.notifier).assignCardsToPlayers();
          ref.read(gameNotifierProvider.notifier).updateCurrentPhase();
          ref
              .read(gameNotifierProvider.notifier)
              .setLocalCurrentPhase(gameState.localCurrentPhase + 1);
          await ref.read(gameNotifierProvider.notifier).updateCurrentPlayer();
        }, () async {
          ref
              .read(gameNotifierProvider.notifier)
              .setLocalCurrentPhase(gameState.localCurrentPhase + 1);
          await ref.read(gameNotifierProvider.notifier).updateCurrentPlayer();
        });
      case 1:
        // List<String> players = game.showPlayers(card);
        return showCard(gameState, () {
          ref
              .read(gameNotifierProvider.notifier)
              .setLocalCurrentPhase(gameState.localCurrentPhase + 1);
        }, () {
          ref.read(gameNotifierProvider.notifier).updateCurrentPhase();
          ref
              .read(gameNotifierProvider.notifier)
              .setLocalCurrentPhase(gameState.localCurrentPhase + 1);
        });
      case 2:
        // chosenTeamElector = game.chooseTeamElector(gameState.playerList);
        List<Player> specificPlayers = game.showSpecificPlayer(
            gameState.playerList, gameState.currentPlayer);
        String specificText = game.showSpecificText(
            gameState.playerList, gameState.currentPlayer);
        return showSpecificPlayerList(gameState, specificPlayers, specificText,
            () {
          ref
              .read(gameNotifierProvider.notifier)
              .setLocalCurrentPhase(gameState.localCurrentPhase + 1);
          ref.read(gameNotifierProvider.notifier).listenToSelectorChanges(
              gameState.gameId, gameState.currentLevel);
        }, () {
          ref.read(gameNotifierProvider.notifier).updateCurrentPhase();
          ref
              .read(gameNotifierProvider.notifier)
              .setLocalCurrentPhase(gameState.localCurrentPhase + 1);
          ref.read(gameNotifierProvider.notifier).setTeamSelector(
              game.chooseTeamElector(gameState.playerList, '', gameState));
        });
      case 3:
        return teamSelectionPage(isPlayerSelected, togglePlayerSelection,
            gameState.teamSelector, gameState, () async {
          ref.read(gameNotifierProvider.notifier).updateCurrentPhase();
          ref
              .read(gameNotifierProvider.notifier)
              .setLocalCurrentPhase(gameState.localCurrentPhase + 1);
          await ref
              .read(gameNotifierProvider.notifier)
              .setTeam(selectedPlayers);
          await ref.read(gameNotifierProvider.notifier).setPositiveVotes(0);
          await ref.read(gameNotifierProvider.notifier).setNegativeVotes(0);
        }, () {
          ref
              .read(gameNotifierProvider.notifier)
              .setLocalCurrentPhase(gameState.localCurrentPhase + 1);
          ref
              .read(gameNotifierProvider.notifier)
              .listenToTeamChanges(gameState.gameId, gameState.currentLevel);
        },
            game.getNoOfTeamMembers(
                gameState.playerList.length, gameState.currentLevel));
      case 4:
        ref
            .read(gameNotifierProvider.notifier)
            .listenToVotesChanges(gameState.gameId, gameState.currentLevel);
        return teamVoting(
            gameState,
            () async {
              ref.read(gameNotifierProvider.notifier).updateCurrentPhase();
              ref
                  .read(gameNotifierProvider.notifier)
                  .setLocalCurrentPhase(gameState.localCurrentPhase + 1);
            },
            () async {
              ref
                  .read(gameNotifierProvider.notifier)
                  .setLocalCurrentPhase(gameState.localCurrentPhase + 1);
            },
            () async {
              ref.read(gameNotifierProvider.notifier).addToVotes();
              setState(() {
                hasVoted = true;
              });
            },
            () async {
              ref.read(gameNotifierProvider.notifier).subtractFomVotes();
              setState(() {
                hasVoted = true;
              });
            },
            hasVoted,
            () async {
              ref
                  .read(gameNotifierProvider.notifier)
                  .setLocalCurrentPhase(gameState.localCurrentPhase - 1);
            },
            () async {
              ref.read(gameNotifierProvider.notifier).decreaseCurrentPhase();
              ref
                  .read(gameNotifierProvider.notifier)
                  .setLocalCurrentPhase(gameState.localCurrentPhase - 1);
            },
            () {
              setState(() {
                hasVoted = false;
              });
              gameState = gameState.copyWith(positiveVotes: 0);
              gameState = gameState.copyWith(negativeVotes: 0);
            },
            () {
              ref.read(gameNotifierProvider.notifier).resetTeam();
              selectedPlayers.clear();
            },
            () {
              ref.read(gameNotifierProvider.notifier).setTeamSelector(
                  game.chooseTeamElector(
                      gameState.playerList, gameState.teamSelector, gameState));
            },
            () {
              game.chooseTeamElector(
                  gameState.playerList, gameState.teamSelector, gameState);
            });
      case 5:
        ref.read(gameNotifierProvider.notifier).listenToRedGreenVoteChanges(
            gameState.gameId, gameState.currentLevel);
        bool isSelected = false;
        List<Player> currentSelectedPlayers = gameState.team
            .where((player) => player.email == gameState.currentPlayer?.email)
            .toList();
        currentSelectedPlayers.length == 1
            ? isSelected = true
            : isSelected = false;
        return roundEndVote(isSelected, hasVotedRedGreen, gameState, () {
          setState(() {
            hasVotedRedGreen = true;
          });
        }, () {
          ref.read(gameNotifierProvider.notifier).addToGreenVotes();
        }, () {
          ref.read(gameNotifierProvider.notifier).addToRedVotes();
        }, () {
          ref.read(gameNotifierProvider.notifier).updateCurrentPhase();
          ref
              .read(gameNotifierProvider.notifier)
              .setLocalCurrentPhase(gameState.localCurrentPhase + 1);
          setState(() {
            hasVotedRedGreen = false;
          });
        }, () {
          ref
              .read(gameNotifierProvider.notifier)
              .setLocalCurrentPhase(gameState.localCurrentPhase + 1);
          setState(() {
            hasVotedRedGreen = false;
          });
        });
      case 6:
        return currentRoundWinner(gameState, () {
          ref.read(gameNotifierProvider.notifier).setLocalCurrentPhase(3);
        }, () {
          ref.read(gameNotifierProvider.notifier).setLocalCurrentPhase(3);
          ref.read(gameNotifierProvider.notifier).setCurrentPhase(3);
        }, () {
          ref
              .read(gameNotifierProvider.notifier)
              .setLocalCurrentPhase(gameState.localCurrentPhase + 1);
        }, () {
          ref
              .read(gameNotifierProvider.notifier)
              .setCurrentPhase(gameState.currentPhase + 1);
          ref
              .read(gameNotifierProvider.notifier)
              .setLocalCurrentPhase(gameState.localCurrentPhase + 1);
        }, () async {
          await ref
              .read(gameNotifierProvider.notifier)
              .setCurrentLevel(gameState.currentLevel + 1);
        }, () {
          ref.read(gameNotifierProvider.notifier).resetTeam();
          selectedPlayers.clear();
        }, () {
          if (gameState.greenVotes >= gameState.redVotes) {
            ref
                .read(gameNotifierProvider.notifier)
                .setCurrentRoundWinner(gameState.gameId, 'g');
          } else {
            ref
                .read(gameNotifierProvider.notifier)
                .setCurrentRoundWinner(gameState.gameId, 'r');
          }
        }, () {
          ref.read(gameNotifierProvider.notifier).setTeamSelector(
              game.chooseTeamElector(
                  gameState.playerList, gameState.teamSelector, gameState));
        });
      // if (greenCount > redCount) {
      // } else {
      //   currentRoundWinner.add('red');
      // }
      // List<Widget> boxes = currentRoundWinner.map((winner) {
      //   Color color = winner == 'green' ? Colors.green : Colors.red;
      //   return Container(
      //     width: 50,
      //     height: 50,
      //     margin: EdgeInsets.all(8),
      //     decoration: BoxDecoration(
      //       color: color,
      //       border: Border.all(color: Colors.black),
      //     ),
      //   );
      // }).toList();

      // return Container(
      //     alignment: Alignment.center,
      //     height: 200, // Adjust the height as per your UI needs
      //     child: Column(children: [
      //       Row(
      //         mainAxisAlignment: MainAxisAlignment.center,
      //         children: boxes,
      //       ),
      //       ElevatedButton(
      //         onPressed: () {
      //           setState(() {
      //             currentPhase = 0;
      //             greenCount = 0;
      //             redCount = 0;
      //             if (currentRound == 4) {
      //               currentPhase = 6;
      //             } else {
      //               currentRound += 1;
      //             }
      //           });
      //         },
      //         child: Text("Continue"),
      //       ),
      //     ]));
      case 7:
        return winnerBoard(gameState);
      // int greenCount =
      //     currentRoundWinner.where((winner) => winner == 'green').length;
      // int redCount =
      //     currentRoundWinner.where((winner) => winner == 'red').length;
      // Color color = greenCount > redCount ? Colors.green : Colors.red;

      // return Container(
      //   alignment: Alignment.center,
      //   height: 200, // Adjust the height as per your UI needs
      //   color: color,
      //   child: Text(
      //     greenCount > redCount ? 'Green Wins!' : 'Red Wins!',
      //     style: TextStyle(color: Colors.white, fontSize: 24),
      //   ),
      // );
      default:
        return Container();
    }
  }
}
