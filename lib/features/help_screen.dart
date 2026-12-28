import 'package:flutter/material.dart';
import 'package:polashi_engine/polashi_engine.dart';

import '../design/cards.dart';
import '../design/theme.dart';
import '../design/widgets.dart';
import '../l10n/l10n.dart';
import 'settings_screen.dart';

/// How to play, open from the home screen, the lobby and during a game.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static void open(BuildContext context) => Navigator.push(
      context, MaterialPageRoute<void>(builder: (_) => const HelpScreen()));

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return PolashiPage(
      child: ListView(children: [
        Row(children: [
          const BackButton(),
          const Spacer(),
          IconButton(
              tooltip: t.settings,
              onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                      builder: (_) => const SettingsScreen())),
              icon: const Icon(Icons.settings)),
        ]),
        const SizedBox(height: 8),
        Text(t.howToPlay, style: Type.display(36)),
        const SizedBox(height: 20),
        _Heading(t.helpGoal),
        _Words(t.helpGoalBody),
        _Heading(t.helpRound),
        for (final (i, step) in [
          t.helpPick,
          t.helpVote,
          t.helpMission,
          t.helpResult,
        ].indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(
                width: 34,
                child: Text(numberText(context, i + 1),
                    style: Type.display(24, color: Palette.brass)),
              ),
              Expanded(child: Text(step, style: Type.body(17))),
            ]),
          ),
        const SizedBox(height: 4),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (final face in CardFace.values)
            Flexible(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: ActionCard(face),
              ),
            ),
        ]),
        const SizedBox(height: 28),
        _Heading(t.helpEnd),
        _Words(t.helpEndBody),
        _Heading(t.helpRoles),
        _Words(t.helpRolesBody),
        for (var i = 0; i < Role.values.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(children: [
              Expanded(child: RoleCard(Role.values[i])),
              const SizedBox(width: 12),
              Expanded(
                child: i + 1 < Role.values.length
                    ? RoleCard(Role.values[i + 1])
                    : const SizedBox(),
              ),
            ]),
          ),
        const SizedBox(height: 16),
        _Heading(t.helpSizes),
        const _Sizes(),
        const SizedBox(height: 32),
      ]),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
        header: true,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(text, style: Type.display(25, color: Palette.brassLight)),
        ),
      );
}

class _Words extends StatelessWidget {
  const _Words(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Text(text, style: Type.body(17)),
      );
}

/// Read from the rules themselves, so it can't disagree with the game.
class _Sizes extends StatelessWidget {
  const _Sizes();

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final counts = [for (var n = minPlayers; n <= maxPlayers; n++) n];
    TableRow row(String label, int Function(int players) value,
            {bool strong = false}) =>
        TableRow(children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Text(label, style: Type.body(15, strong: strong)),
          ),
          for (final n in counts)
            Text(numberText(context, value(n)),
                textAlign: TextAlign.center,
                style: Type.body(16, strong: strong)),
        ]);
    return Table(
      columnWidths: const {0: FlexColumnWidth(3.4)},
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      border:
          const TableBorder(horizontalInside: BorderSide(color: Palette.line)),
      children: [
        row(t.helpPlayers, (n) => n, strong: true),
        row(t.helpLoyal, (n) => n - redCountFor(n)),
        row(t.helpTraitors, redCountFor),
        for (var round = 1; round <= 5; round++)
          row(t.helpMissionN(round), (n) => missionSize(n, round)),
      ],
    );
  }
}
