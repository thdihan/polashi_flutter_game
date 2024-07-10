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

  factory Player.fromJson(Map<dynamic, dynamic> json) {
    return Player(
      json['playerid'] as String,
      json['name'] as String,
      json['email'] as String,
      json['score'] as int,
      json['role'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'playerid': playerid,
      'name': name,
      'email': email,
      'score': score,
      'role': role,
      'card': card
          ?.toJson(), // Uncomment and implement if PlayerCard has a toJson method
    };
  }
}
