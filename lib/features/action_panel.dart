import 'package:flutter/material.dart';
import 'package:polashi_engine/polashi_engine.dart';

import '../design/cards.dart';
import '../design/theme.dart';
import 'game_screen.dart';

/// Shown small and dark on the button. A banner would tell the whole table
/// which side this player is on.
const loyalOnlyMessage = 'You can only play Loyal';

/// The one thing this player can do now, or what they're waiting for.
class ActionPanel extends StatelessWidget {
  const ActionPanel({
    super.key,
    required this.view,
    required this.picked,
    required this.act,
  });

  final PlayerView view;
  final List<String> picked;

  /// Null while offline.
  final void Function(GameAction action)? act;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 196,
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 14),
          child: view.mustAct ? _action() : _waiting(),
        ),
      );

  Widget _action() {
    final act = this.act;
    switch (view.phase) {
      case GamePhase.teamBuilding:
        final left = view.teamSize - picked.length;
        return _Confirm(
          hint: view.rejections == maxRejections - 1
              ? 'Last chance: if this team is rejected, the traitors win.'
              : betrayalsNeeded(view.players.length, view.round) == 2
                  ? 'This mission fails only if two players betray it.'
                  : 'Everyone will vote on your team.',
          label: left > 0 ? 'Pick $left more' : 'Call the vote',
          onPressed: left > 0 || act == null
              ? null
              : () => act(ProposeTeam(view.stage, picked)),
        );
      case GamePhase.teamVote:
        return _CardChoice(
          options: const [CardFace.approve, CardFace.reject],
          onPlay: act == null
              ? null
              : (face) => act(
                  VoteOnTeam(view.stage, approve: face == CardFace.approve)),
        );
      case GamePhase.mission:
        return _CardChoice(
          options: const [CardFace.loyal, CardFace.betray],
          // Greens see the same two cards, so a glance at a screen that
          // only offers Loyal can't give anyone away.
          refuse: (face) =>
              face == CardFace.betray && view.role.team == Team.green
                  ? loyalOnlyMessage
                  : null,
          onPlay: act == null
              ? null
              : (face) => act(
                  PlayMissionCard(view.stage, betray: face == CardFace.betray)),
        );
      case GamePhase.finalGuess:
        final name = [
          for (final p in view.players)
            if (picked.contains(p.id)) p.name,
        ].firstOrNull;
        return _Confirm(
          hint: 'You get one guess. Find Mir Madan and the traitors win.',
          label: name == null ? 'Pick a player' : 'It’s $name',
          onPressed: name == null || act == null
              ? null
              : () => act(GuessMirMadan(view.stage, picked.single)),
        );
      case GamePhase.roleReveal || GamePhase.gameOver:
        return const SizedBox();
    }
  }

  Widget _waiting() {
    final team = [
      for (final p in view.players)
        if (view.team.contains(p.id)) p.id == view.playerId ? 'you' : p.name,
    ].join(', ');
    final text = switch (view.phase) {
      GamePhase.teamBuilding =>
        'Talk it over. Who can be trusted with this mission?',
      GamePhase.teamVote => 'Your vote is in. Waiting for '
          '${countOf(view.players.length - view.actedIds.length, 'player')}.',
      GamePhase.mission when view.team.contains(view.playerId) =>
        'Your card is in. Waiting for '
            '${countOf(view.team.length - view.actedIds.length, 'player')}.',
      GamePhase.mission => 'On the mission: $team.',
      _ => 'Bengal won three missions, but one guess can undo it all.',
    };
    return Center(
      child: Text(text,
          textAlign: TextAlign.center,
          style: Type.body(18, color: Palette.muted)),
    );
  }
}

class _Confirm extends StatelessWidget {
  const _Confirm(
      {required this.hint, required this.label, required this.onPressed});

  final String hint;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(hint,
              textAlign: TextAlign.center,
              style: Type.body(16, color: Palette.muted)),
          const SizedBox(height: 14),
          FilledButton(onPressed: onPressed, child: Text(label)),
        ],
      );
}

/// Two cards to choose between, then a button to play the choice. Two steps,
/// because a card can't be taken back.
class _CardChoice extends StatefulWidget {
  const _CardChoice({required this.options, required this.onPlay, this.refuse});

  final List<CardFace> options;
  final void Function(CardFace face)? onPlay;

  /// Why a card can't be chosen, or null if it can.
  final String? Function(CardFace face)? refuse;

  @override
  State<_CardChoice> createState() => _CardChoiceState();
}

class _CardChoiceState extends State<_CardChoice> {
  CardFace? _chosen;
  bool _played = false;
  String? _problem;

  void _choose(CardFace face) {
    final problem = widget.refuse?.call(face);
    setState(() {
      _problem = problem;
      _chosen = problem == null ? face : null;
      _played = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final chosen = _chosen, onPlay = widget.onPlay;
    return Column(children: [
      Expanded(
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (final face in widget.options)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Semantics(
                button: true,
                selected: chosen == face,
                label: face.label,
                excludeSemantics: true,
                onTap: () => _choose(face),
                child: GestureDetector(
                  onTap: () => _choose(face),
                  child: AnimatedScale(
                    scale: chosen == face ? 1 : 0.86,
                    duration:
                        motion(context, const Duration(milliseconds: 160)),
                    child: AnimatedOpacity(
                      opacity: chosen == null || chosen == face ? 1 : 0.5,
                      duration:
                          motion(context, const Duration(milliseconds: 160)),
                      child: ActionCard(face),
                    ),
                  ),
                ),
              ),
            ),
        ]),
      ),
      const SizedBox(height: 8),
      SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: chosen == null || onPlay == null || _played
              ? null
              : () {
                  setState(() => _played = true);
                  onPlay(chosen);
                },
          child: Text(chosen == null
              ? _problem ?? 'Choose a card'
              : 'Play ${chosen.label}'),
        ),
      ),
    ]);
  }
}
