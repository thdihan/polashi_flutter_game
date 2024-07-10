import 'package:flutter/material.dart';

import 'continue_button.dart';

Container teamSelectionPage(List<String> playerNames, isPlayerSelected,
    togglePlayerSelection, var currentPhase, changeStateValue) {
  return Container(
    height: 700, // Adjust this height based on your needs
    child: Column(
      children: [
        Flexible(
          child: ListView(
            children: playerNames.map((player) {
              bool isSelected = isPlayerSelected(player);

              return ListTile(
                  title: Text(player),
                  leading: Checkbox(
                      value: isSelected,
                      onChanged: (selected) => togglePlayerSelection(player)));
            }).toList(),
          ),
        ),
        continueButton(currentPhase, changeStateValue)
      ],
    ),
  );
}
