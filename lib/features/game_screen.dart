import 'dart:async';

import 'package:flutter/material.dart';
import 'package:polashi_engine/polashi_engine.dart';
import 'package:polashi_session/polashi_session.dart';

import '../app/app_controller.dart';
import '../app/sounds.dart';
import '../design/cards.dart';
import '../design/theme.dart';
import '../design/widgets.dart';
import 'action_panel.dart';
import 'help_screen.dart';
import 'results_screen.dart';
import 'reveals.dart';
import 'session_screen.dart';
import 'table_view.dart';
import '../l10n/l10n.dart';

/// A running game.
///
/// Reveals cover the table and hold nothing up: once they are over or skipped,
/// the table jumps to the latest [view]. Until then it stays as it was, so that
/// its own animations aren't spent where no one can see them.
class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.session,
    required this.view,
    required this.lobby,
  });

  final ClientSession session;
  final PlayerView view;
  final Lobby lobby;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final _reveals = <Widget>[];

  /// What the table shows: the latest view with nothing covering it.
  late PlayerView _shown = widget.view;
  late StreamSubscription<RuleError> _refusals;

  /// The leader's picks or Mir Zafar's suspect. Kept here as well as on the
  /// host so that quick taps don't wait for the network. Belongs to one stage.
  List<String> _picked = const [];

  @override
  void initState() {
    super.initState();
    _picked = widget.view.team;
    _refusals = widget.session.refusals.listen(_explain);
    if (_shown.phase == GamePhase.roleReveal) _play(Cue.deal);
  }

  @override
  void didUpdateWidget(GameScreen old) {
    super.didUpdateWidget(old);
    _follow(old.view);
    if (_reveals.isEmpty) _settle();
  }

  void _follow(PlayerView before) {
    final now = widget.view;
    if (now.stage != before.stage) _picked = const [];
    if (now.stage < before.stage) {
      _reveals.clear(); // A new game, or one the host restored.
      return;
    }
    // Anything longer was missed while offline, and is old news.
    if (now.teamVotes.length == before.teamVotes.length + 1) {
      final vote = now.teamVotes.last;
      _reveals.add(VoteReveal(key: ObjectKey(vote), view: now, vote: vote));
    }
    if (now.missions.length == before.missions.length + 1) {
      final mission = now.missions.last;
      _reveals.add(MissionReveal(key: ObjectKey(mission), mission: mission));
    }
    if (now.guessedId != null && before.guessedId == null) {
      _reveals.add(GuessReveal(key: const ValueKey('guess'), view: now));
    }
  }

  /// Uncovers the table, with the sound or buzz that its new state calls for.
  void _settle() {
    final before = _shown, now = _shown = widget.view;
    if (now.stage == before.stage) return;
    switch (now.phase) {
      case GamePhase.roleReveal:
        _play(Cue.deal);
      case GamePhase.gameOver:
        _play(now.endReason!.winner == Team.green ? Cue.victory : Cue.defeat);
      // Buzzing only Mir Zafar's phone would give him away.
      case GamePhase.finalGuess:
        AppScope.read(context).buzz();
      case GamePhase.teamBuilding || GamePhase.teamVote || GamePhase.mission:
        if (now.mustAct) AppScope.read(context).buzz();
    }
  }

  void _play(Cue cue) => AppScope.read(context).play(cue);

  void _uncover() => setState(() {
        _reveals.removeAt(0);
        if (_reveals.isEmpty) _settle();
      });

  @override
  void dispose() {
    unawaited(_refusals.cancel());
    super.dispose();
  }

  void _explain(RuleError error) {
    final text = switch (error) {
      // Harmless races: the screen has already caught up.
      RuleError.staleAction || RuleError.alreadyActed => null,
      _ => context.t.notAllowed,
    };
    if (text != null) say(context, text);
  }

  void _tapSeat(String id) {
    final view = widget.view;
    switch (view.phase) {
      case GamePhase.teamBuilding when view.mustAct:
        if (_picked.contains(id)) {
          setState(() => _picked = [..._picked]..remove(id));
        } else if (_picked.length < view.teamSize) {
          setState(() => _picked = [..._picked, id]);
        } else {
          say(context, context.t.teamFull);
          return;
        }
        widget.session.act(DraftTeam(view.stage, _picked));
      case GamePhase.finalGuess when view.mustAct && id != view.playerId:
        setState(() => _picked = [id]);
      default:
    }
  }

  @override
  Widget build(BuildContext context) {
    final view = _shown;
    final status = widget.session.state.status;
    final leading = view.phase == GamePhase.teamBuilding && view.mustAct;
    final base = switch (view.phase) {
      GamePhase.roleReveal =>
        _RoleScreen(session: widget.session, view: view, status: status),
      GamePhase.gameOver => ResultsScreen(view: view, status: status),
      _ => PolashiPage(
          padding: 12,
          child: Column(children: [
            _TopBar(view: view),
            OfflineBanner(status),
            MissionTrack(view: view),
            Expanded(
              child: TableView(
                view: view,
                lobby: widget.lobby,
                picked: leading || view.phase == GamePhase.finalGuess
                    ? _picked
                    : view.team,
                onTapSeat: _tapSeat,
              ),
            ),
            ActionPanel(
              // A new stage starts with nothing selected.
              key: ValueKey(view.stage),
              view: view,
              picked: _picked,
              act: status == ClientStatus.online ? widget.session.act : null,
            ),
          ]),
        ),
    };
    return Stack(fit: StackFit.expand, children: [
      ExcludeSemantics(excluding: _reveals.isNotEmpty, child: base),
      if (_reveals.isNotEmpty)
        RevealScope(
          onDone: _uncover,
          child: _reveals.first,
        ),
    ]);
  }
}

void say(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(
      duration: const Duration(milliseconds: 2500), content: Text(text)));

class _TopBar extends StatelessWidget {
  const _TopBar({required this.view});

  final PlayerView view;

  @override
  Widget build(BuildContext context) => Row(children: [
        IconButton(
            tooltip: context.t.leave,
            onPressed: () => askToLeave(context),
            icon: const Icon(Icons.close)),
        Expanded(
          child: Text(context.t.round(view.round),
              textAlign: TextAlign.center, style: Type.display(26)),
        ),
        IconButton(
            tooltip: context.t.howToPlay,
            onPressed: () => HelpScreen.open(context),
            icon: const Icon(Icons.help_outline)),
        TextButton(
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            backgroundColor: Palette.night,
            isScrollControlled: true,
            constraints: const BoxConstraints(maxWidth: 520),
            builder: (_) => SafeArea(
              child: SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.8,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: HoldToReveal(view: view),
                ),
              ),
            ),
          ),
          child: Text(context.t.myRole),
        ),
      ]);
}

class _RoleScreen extends StatefulWidget {
  const _RoleScreen(
      {required this.session, required this.view, required this.status});

  final ClientSession session;
  final PlayerView view;
  final ClientStatus status;

  @override
  State<_RoleScreen> createState() => _RoleScreenState();
}

class _RoleScreenState extends State<_RoleScreen> {
  bool _seen = false;

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    final waiting = view.players.length - view.actedIds.length;
    final ready = !view.mustAct;
    return PolashiPage(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Align(
          alignment: Alignment.centerLeft,
          child: IconButton(
              tooltip: context.t.leave,
              onPressed: () => askToLeave(context),
              icon: const Icon(Icons.close)),
        ),
        OfflineBanner(widget.status),
        Text(context.t.secretRole,
            textAlign: TextAlign.center, style: Type.display(34)),
        const SizedBox(height: 6),
        Text(
            ready
                ? context.t.waitingForPlayers(waiting)
                : context.t.shieldScreen,
            textAlign: TextAlign.center,
            style: Type.body(16, color: Palette.muted)),
        const SizedBox(height: 16),
        Expanded(
          child: Arrive(
            // Dealt from the top of the table, the same way for everyone.
            from: const Offset(0, -1.6),
            duration: const Duration(milliseconds: 900),
            child: HoldToReveal(
                view: view, onSeen: () => setState(() => _seen = true)),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: ready || !_seen || widget.status != ClientStatus.online
              ? null
              : () => widget.session.act(MarkReady(view.stage)),
          child: Text(ready ? context.t.ready : context.t.knowMyRole),
        ),
        const SizedBox(height: 16),
      ]),
    );
  }
}
