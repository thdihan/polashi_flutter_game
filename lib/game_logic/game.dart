import 'dart:math';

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

  List<String> showPlayers(PlayerCard card) {
    switch (card.name) {
      case 'Mohonlal':
        return ['Ghosheti Begum', 'Mir Madan'];
      case 'Mir Zafar':
        return ['Mir Madan'];
      case 'Ghosheti Begum':
        return ['Mohonlal'];
      case 'Ray Durlov':
        return ['Mir Madan'];
      case 'Umichad':
        return ['Mir Madan'];
      case 'Mir Madan':
        return ['Ray Durlov', 'Umichad'];
      case 'Saint Frey':
        return [];
      case 'Shirazuddoula':
        return [];
      case 'Lutfunnesa':
        return [];
      case 'Debusi':
        return [];
      default:
        return [];
    }
  }

  PlayerCard getRandomCard() {
    return cards[Random().nextInt(cards.length)];
  }

  String chooseTeamElector() {
    // return cards[Random().nextInt(cards.length)].team;
    return 'green';
  }

  List<String> getPlayerNames() {
    return cards.map((e) => e.name).toList();
  }
}
