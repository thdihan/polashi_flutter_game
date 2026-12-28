import 'dart:math';

import 'package:flutter/material.dart';
import 'package:polashi_engine/polashi_engine.dart';

import '../app/app_controller.dart';
import '../app/sounds.dart';
import '../design/cards.dart';
import '../design/theme.dart';
import '../l10n/l10n.dart';

/// Tells a reveal what to do once it is over or skipped.
class RevealScope extends InheritedWidget {
  const RevealScope({super.key, required this.onDone, required super.child});

  final VoidCallback onDone;

  static RevealScope of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<RevealScope>()!;

  @override
  bool updateShouldNotify(RevealScope old) => false;
}

/// Runs one timeline over the whole screen. The first tap jumps to the end
/// result and the second closes it, which also happens by itself.
class _Reveal extends StatefulWidget {
  const _Reveal({
    required this.play,
    required this.cues,
    required this.builder,
    this.rest = const Duration(milliseconds: 2600),
  });

  /// How long the action takes, before a [rest] to take in the result.
  final Duration play;
  final Duration rest;

  /// Sounds, by when they start in milliseconds. Skipping jumps to the last.
  final Map<int, Cue> cues;

  /// Builds the scene [elapsed] into the action.
  final Widget Function(BuildContext context, Duration elapsed) builder;

  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> with SingleTickerProviderStateMixin {
  late final _time = AnimationController(
    vsync: this,
    duration: widget.play + widget.rest,
    // Reduced motion must not make the result flash by.
    animationBehavior: AnimationBehavior.preserve,
  )..addStatusListener((status) {
      if (status == AnimationStatus.completed) _finish();
    });
  bool _finished = false;
  late final _cues = widget.cues.entries.toList()
    ..sort((a, b) => a.key.compareTo(b.key));
  int _nextCue = 0;
  bool _started = false;

  double get _playShare =>
      widget.play.inMicroseconds / _time.duration!.inMicroseconds;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _time.addListener(_playCues);
    _time.forward(
        from: MediaQuery.disableAnimationsOf(context) ? _playShare : 0);
  }

  void _playCues() {
    final elapsed = _time.duration! * _time.value;
    var due = _nextCue;
    while (due < _cues.length && _cues[due].key <= elapsed.inMilliseconds) {
      due++;
    }
    if (due == _nextCue) return;
    _nextCue = due;
    AppScope.read(context).play(_cues[due - 1].value);
  }

  void _finish() {
    if (_finished) return;
    _finished = true;
    RevealScope.of(context).onDone();
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _time.value < _playShare
            ? _time.forward(from: _playShare)
            : _finish(),
        child: AnimatedBuilder(
          animation: _time,
          builder: (context, _) => PolashiPage(
              child: widget.builder(context, _time.duration! * _time.value)),
        ),
      );
}

/// Progress from 0 to 1 of something that starts at [start] milliseconds.
double _at(Duration elapsed, int start, int length) =>
    ((elapsed.inMilliseconds - start) / length).clamp(0.0, 1.0);

double _flip(Duration elapsed, int start) =>
    Curves.easeInOutCubic.transform(_at(elapsed, start, 450));

class _Verdict extends StatelessWidget {
  const _Verdict({
    required this.show,
    required this.title,
    required this.detail,
    required this.color,
  });

  final double show;
  final String title;
  final String detail;
  final Color color;

  @override
  Widget build(BuildContext context) => Opacity(
        opacity: show,
        child: Transform.scale(
          scale: MediaQuery.disableAnimationsOf(context)
              ? 1
              : 1.35 - 0.35 * Curves.easeOutCubic.transform(show),
          child: Semantics(
            liveRegion: show == 1,
            child: Column(children: [
              Text(title,
                  textAlign: TextAlign.center,
                  style: Type.display(42, color: color)),
              const SizedBox(height: 8),
              Text(detail, textAlign: TextAlign.center, style: Type.body(18)),
            ]),
          ),
        ),
      );
}

/// Everyone's ballots, turned over together.
class VoteReveal extends StatelessWidget {
  const VoteReveal({super.key, required this.view, required this.vote});

  final PlayerView view;
  final TeamVoteRecord vote;

  @override
  Widget build(BuildContext context) {
    final yes = vote.votes.values.where((approve) => approve).length;
    final no = vote.votes.length - yes;
    final n = view.players.length;
    final perRow = n <= 6 ? 3 : (n <= 8 ? 4 : 5);
    final width =
        min(92.0, (min(MediaQuery.sizeOf(context).width, 520) - 40) / perRow);
    return _Reveal(
      play: const Duration(milliseconds: 1500),
      cues: {700: Cue.flip, 1150: vote.approved ? Cue.approved : Cue.rejected},
      builder: (context, elapsed) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(context.t.theVote, style: Type.display(30)),
          const SizedBox(height: 24),
          for (var row = 0; row < n; row += perRow)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final p in view.players.skip(row).take(perRow))
                    SizedBox(
                      width: width,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: Column(children: [
                          FlipCard(
                            turn: _flip(elapsed, 700),
                            front: ActionCard(vote.votes[p.id]!
                                ? CardFace.approve
                                : CardFace.reject),
                          ),
                          const SizedBox(height: 4),
                          Text(p.id == view.playerId ? context.t.you : p.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Type.body(15)),
                        ]),
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          _Verdict(
            show: _at(elapsed, 1150, 350),
            title: vote.approved ? context.t.approved : context.t.rejected,
            detail: vote.approved
                ? '${context.t.votesFor(yes, no)} ${context.t.teamSetsOut}'
                : '${context.t.votesFor(yes, no)} ${context.t.crownMoves}',
            color: vote.approved ? Palette.brassLight : Palette.ivory,
          ),
        ],
      ),
    );
  }
}

/// The mission's cards, turned one at a time.
class MissionReveal extends StatelessWidget {
  const MissionReveal({super.key, required this.mission});

  final MissionRecord mission;

  static const _first = 900;
  static const _gap = 750;

  @override
  Widget build(BuildContext context) {
    final cards = mission.team.length;
    final loyal = cards - mission.betrayals;
    final won = mission.winner == Team.green;
    final end = _first + _gap * cards;
    return _Reveal(
      play: Duration(milliseconds: end + 500),
      cues: {
        for (var i = 0; i < cards; i++) _first + _gap * i: Cue.flip,
        end: won ? Cue.won : Cue.lost,
      },
      builder: (context, elapsed) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(context.t.theMission, style: Type.display(30)),
          const SizedBox(height: 28),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < cards; i++)
              Flexible(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 110),
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: FlipCard(
                    // Always loyal cards first, whoever played what: the
                    // host sends only a count, so there is no order to show.
                    turn: _flip(elapsed, _first + _gap * i),
                    front: ActionCard(
                        i < loyal ? CardFace.loyal : CardFace.betray),
                  ),
                ),
              ),
          ]),
          const SizedBox(height: 32),
          _Verdict(
            show: _at(elapsed, end, 400),
            title: won ? context.t.missionWon : context.t.missionLost,
            detail: switch (mission.betrayals) {
              0 => context.t.allLoyal,
              _ when won => context.t.oneBetrayalSurvived,
              final n => context.t.betrayals(n),
            },
            color: won ? Palette.greenBright : Palette.redBright,
          ),
        ],
      ),
    );
  }
}

/// Mir Zafar names someone and their card turns over.
class GuessReveal extends StatelessWidget {
  const GuessReveal({super.key, required this.view});

  final PlayerView view;

  @override
  Widget build(BuildContext context) {
    final id = view.guessedId!;
    final name = id == view.playerId
        ? context.t.youInList
        : view.players.firstWhere((p) => p.id == id).name;
    final found = view.endReason == EndReason.mirMadanFound;
    return _Reveal(
      play: const Duration(milliseconds: 4000),
      cues: const {300: Cue.suspense, 2600: Cue.flip},
      rest: const Duration(milliseconds: 3200),
      builder: (context, elapsed) {
        final light = _at(elapsed, 300, 900);
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(context.t.zafarPoints, style: Type.body(20)),
            const SizedBox(height: 4),
            Opacity(opacity: light, child: Text(name, style: Type.display(40))),
            const SizedBox(height: 20),
            Flexible(
              child: Container(
                constraints:
                    const BoxConstraints(maxWidth: 230, maxHeight: 322),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color:
                          Palette.brassLight.withAlpha((light * 110).round()),
                      blurRadius: 60,
                      spreadRadius: 6,
                    ),
                  ],
                ),
                child: FlipCard(
                  turn: _flip(elapsed, 2600),
                  front: RoleCard(view.revealedRoles![id]!),
                ),
              ),
            ),
            const SizedBox(height: 28),
            _Verdict(
              show: _at(elapsed, 3450, 400),
              title: found ? context.t.madanFound : context.t.wrongGuess,
              detail:
                  found ? context.t.madanFoundBody : context.t.wrongGuessBody,
              color: found ? Palette.redBright : Palette.greenBright,
            ),
          ],
        );
      },
    );
  }
}
