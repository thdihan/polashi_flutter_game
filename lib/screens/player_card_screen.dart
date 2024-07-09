import 'package:flutter/material.dart';

import '../game_logic/player_card.dart';

class CardScreen extends StatelessWidget {
  const CardScreen({
    super.key,
    required this.card,
  });

  final PlayerCard card;

  @override
  Widget build(BuildContext context) {
    return Text("Card: ${card.name}");
  }
}
