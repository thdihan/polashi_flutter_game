import 'dart:math';

import 'player.dart';
import 'player_card.dart';

class Game {
  List<PlayerCard> cards = [];

  void initializeCards() {
    cards = [
      PlayerCard(
          'Mohonlal',
          'Knows that either one of Ghosheti or Mir Madan is actually Mir Madan',
          'assets/images/mohonlal.png',
          'green'),
      PlayerCard(
          'Mir Zafar',
          'You will get to deduct who Mir Madan is at the end of 5th round',
          'assets/images/mir_zafar.png',
          'red'),
      PlayerCard(
          'Ghosheti Begum',
          'Confuses Mohonlal from recognizing Mir Madan',
          'assets/images/ghosheti_begum.png',
          'red'),
      PlayerCard('Ray Durlov', 'Mir Madan does not know he is red',
          'assets/images/ray_durlov.png', 'red'),
      PlayerCard('Umichad', 'Does not know who the other reds are',
          'assets/images/umichad.png', 'red'),
      PlayerCard('Mir Madan', 'Knows who the other reds are except Umichad',
          'assets/images/mir_madan.png', 'green'),
      PlayerCard('Saint Frey', '', 'assets/images/saint_frey.png', 'green'),
      PlayerCard(
          'Shirazuddoula', '', 'assets/images/shirazuddoula.png', 'green'),
      PlayerCard('Lutfunnesa', '', 'assets/images/lutfunnesa.png', 'green'),
      PlayerCard('Debusi', '', 'assets/images/player_10.png', 'green'),
    ];
  }

  void assignUniqueCardsToPlayers(List<Player> players) {
    int playerCount = players.length;
    List<PlayerCard> greenCards =
        cards.where((card) => card.team == 'green').toList();
    List<PlayerCard> redCards =
        cards.where((card) => card.team == 'red').toList();
    List<PlayerCard> assignedCards = [];

    redCards.shuffle(Random());
    greenCards.shuffle(Random());

    if (playerCount >= 5) {
      // Distribution according to the given table
      if (playerCount == 5) {
        assignedCards = [...greenCards.take(3), ...redCards.take(2)];
      } else if (playerCount == 6) {
        assignedCards = [...greenCards.take(4), ...redCards.take(2)];
      } else if (playerCount == 7) {
        assignedCards = [...greenCards.take(4), ...redCards.take(3)];
      } else if (playerCount == 8) {
        assignedCards = [...greenCards.take(5), ...redCards.take(3)];
      } else if (playerCount == 9) {
        assignedCards = [...greenCards.take(6), ...redCards.take(3)];
      } else if (playerCount == 10) {
        assignedCards = [...greenCards.take(6), ...redCards.take(4)];
      }
    } else {
      // Ensure no of green cards >= no of red cards
      assignedCards = [
        ...redCards.take(playerCount ~/ 2),
        ...greenCards.take(playerCount - (playerCount ~/ 2))
      ];
    }

    // Shuffle the cards for randomness
    assignedCards.shuffle(Random());

    for (int i = 0; i < players.length; i++) {
      if (i < assignedCards.length) {
        players[i].assignCard(assignedCards[i]);
      }
    }
  }

  List<Player> showSpecificPlayer(List<Player> players, Player? currentPlayer) {
    List<Player> specificPlayers = [];

    switch (currentPlayer?.card?.name) {
      // case 'Mohonlal':
      //   specificPlayers = players
      //       .where((player) =>
      //           player.card?.name == 'Mir Madan' ||
      //           player.card?.name == 'Ghosheti Begum')
      //       .toList();
      //   break;
      // case 'Mir Zafar':
      //   specificPlayers = players
      //       .where((player) =>
      //           player.card?.name == 'Ghosheti Begum' ||
      //           player.card?.name == 'Ray Durlov')
      //       .toList();
      //   break;
      // case 'Ghosheti Begum':
      //   specificPlayers = players
      //       .where((player) =>
      //           player.card?.name == 'Mir Zafar' ||
      //           player.card?.name == 'Ray Durlov')
      //       .toList();
      //   break;
      // case 'Ray Durlov':
      //   specificPlayers = players
      //       .where((player) =>
      //           player.card?.name == 'Mir Zafar' ||
      //           player.card?.name == 'Ghosheti Begum')
      //       .toList();
      //   break;
      // case 'Mir Madan':
      //   specificPlayers = players
      //       .where((player) =>
      //           player.card?.name == 'Mir Zafar' ||
      //           player.card?.name == 'Ghosheti Begum')
      //       .toList();
      //   break;
      default:
        specificPlayers = players;
    }

    return specificPlayers;
  }

  String showSpecificText(List<Player> players, Player? currentPlayer) {
    String specificText = '';

    switch (currentPlayer?.card?.name) {
      case 'Mohonlal':
        // specificPlayers = players
        //     .where((player) =>
        //         player.card?.name == 'Mir Madan' ||
        //         player.card?.name == 'Ghosheti Begum')
        //     .toList();
        specificText = 'Mir Madan and Ghosheti Begum';
        break;
      case 'Mir Zafar':
        // specificPlayers = players
        //     .where((player) =>
        //         player.card?.name == 'Ghosheti Begum' ||
        //         player.card?.name == 'Ray Durlov')
        //     .toList();
        specificText = 'Ghosheti Begum and Ray Durlov';
        break;
      case 'Ghosheti Begum':
        // specificPlayers = players
        //     .where((player) =>
        //         player.card?.name == 'Mir Zafar' ||
        //         player.card?.name == 'Ray Durlov')
        //     .toList();

        specificText = 'Mir Zafar and Ray Durlov';
        break;
      case 'Ray Durlov':
        // specificPlayers = players
        //     .where((player) =>
        //         player.card?.name == 'Mir Zafar' ||
        //         player.card?.name == 'Ghosheti Begum')
        //     .toList();
        specificText = 'Mir Zafar and Ghosheti Begum';
        break;
      case 'Mir Madan':
        // specificPlayers = players
        //     .where((player) =>
        //         player.card?.name == 'Mir Zafar' ||
        //         player.card?.name == 'Ghosheti Begum')
        //     .toList();
        specificText = 'Mir Zafar and Ghosheti Begum';
        break;
      default:
        specificText = "You can't see any specific player";
    }

    return specificText;
  }

  PlayerCard getRandomCard() {
    return cards[Random().nextInt(cards.length)];
  }

  String chooseTeamElector(
      List<Player> players, String? teamElector, gameState) {
    if (players.isEmpty) {
      throw ArgumentError('Player list cannot be empty');
    }
    if (teamElector == '') {
      return players[Random().nextInt(players.length)].email;
    } else {
      int index = gameState.playerList
          .indexWhere((player) => player.email == teamElector);
      int length = gameState.playerList.length;
      gameState =
          gameState.copyWith(teamSelector: players[(index + 1) % length].email);
      return players[(index + 1) % length].email;
    }
  }

  List<String> getPlayerNames() {
    return cards.map((e) => e.name).toList();
  }

  int getNoOfTeamMembers(int numberOfPlayers, int currentLevel) {
    final List<List<int>> teamMembersTable = [
      [2, 2, 2, 3, 3, 3], // 1st Quest
      [3, 3, 3, 4, 4, 4], // 2nd Quest
      [2, 4, 3, 4, 4, 4], // 3rd Quest
      [3, 3, 4, 5, 5, 5], // 4th Quest
      [3, 4, 4, 5, 5, 5], // 5th Quest
    ];
    // Validate input
    if (numberOfPlayers < 5) {
      if (numberOfPlayers <= 3)
        return numberOfPlayers - 1;
      else {
        return numberOfPlayers - 2;
      }
    }

    int playerIndex =
        numberOfPlayers - 5; // Convert number of players to index (0-5)
    int levelIndex = currentLevel - 1; // Convert current level to index (0-4)

    return teamMembersTable[levelIndex][playerIndex];
  }
}
