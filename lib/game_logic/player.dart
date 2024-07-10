import 'package:polashi_flutter_game/game_logic/player_card.dart';

class Player {
  String name;
  PlayerCard card;
  int score;
  String role;

  Player(this.name, this.score, this.card, this.role);

  void incrementScore() {
    score++;
  }
}
