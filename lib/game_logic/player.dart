import 'package:polashi_flutter_game/game_logic/player_card.dart';

class Player {
  String playerid;
  String name;
  String email;
  PlayerCard? card;
  int score;
  String role;

  Player(
      this.playerid, this.name, this.email, this.score, this.role, this.card);

  void incrementScore() {
    score++;
  }

  void assignCard(PlayerCard card) {
    this.card = card;
  }

  factory Player.fromJson(Map<dynamic, dynamic> json) {
    // PlayerCard card =
    //     PlayerCard.fromJson(json['card'] as Map<dynamic, dynamic>);
    // print("Card name: ${card.name}");
    return Player(
      json['playerid'] as String,
      json['name'] as String,
      json['email'] as String,
      json['score'] as int,
      json['role'] as String,
      json['card'] != null
          ? PlayerCard.fromJson(json['card'] as Map<dynamic, dynamic>)
          : null,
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
