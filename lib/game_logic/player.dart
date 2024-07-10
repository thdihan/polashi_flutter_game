import 'package:polashi_flutter_game/game_logic/player_card.dart';

class Player {
  String playerid;
  String name;
  String email;
  PlayerCard? card;
  int score;
  String role;

  Player(this.playerid, this.name, this.email, this.score, this.role);

  void incrementScore() {
    score++;
  }

  void assignCard(PlayerCard card) {
    this.card = card;
  }
}
