import 'package:flutter/material.dart';
import 'package:polashi_engine/polashi_engine.dart';
import 'package:polashi_session/polashi_session.dart';

import '../app/app_controller.dart';
import '../design/cards.dart';
import '../design/theme.dart';
import '../design/widgets.dart';
import 'session_screen.dart';
import 'table_view.dart';

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key, required this.view, required this.status});

  final PlayerView view;
  final ClientStatus status;

  @override
  Widget build(BuildContext context) {
    final host = AppScope.of(context).host;
    final reason = view.endReason!;
    final greenWon = reason.winner == Team.green;
    final roles = view.revealedRoles!;
    // Winners first, then in seating order.
    final players = [
      for (final won in [true, false])
        for (final p in view.players)
          if ((roles[p.id]!.team == reason.winner) == won) p,
    ];
    return PolashiPage(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Align(
          alignment: Alignment.centerLeft,
          child: IconButton(
              tooltip: 'Leave',
              onPressed: () => askToLeave(context),
              icon: const Icon(Icons.close)),
        ),
        OfflineBanner(status),
        Expanded(
          child: ListView(children: [
            _Banner(
              color: greenWon ? Palette.green : Palette.red,
              child: Column(children: [
                TeamCrest(reason.winner, size: 48),
                const SizedBox(height: 8),
                Text(greenWon ? 'Bengal is saved' : 'The traitors win',
                    textAlign: TextAlign.center, style: Type.display(36)),
                const SizedBox(height: 6),
                Text(
                    switch (reason) {
                      EndReason.missionsFailed => 'Three missions were lost.',
                      EndReason.teamsRejected =>
                        'Five teams in a row were rejected.',
                      EndReason.mirMadanFound => 'Mir Zafar found Mir Madan.',
                      EndReason.mirMadanSafe =>
                        'Mir Zafar guessed wrong about Mir Madan.',
                    },
                    textAlign: TextAlign.center,
                    style: Type.body(17)),
                const SizedBox(height: 4),
                Text(
                    roles[view.playerId]!.team == reason.winner
                        ? 'You won.'
                        : 'You lost this one.',
                    style: Type.body(17, strong: true)),
              ]),
            ),
            const SizedBox(height: 20),
            MissionTrack(view: view),
            const SizedBox(height: 24),
            _Roles(
              count: players.length,
              builder: (i, turn) {
                final p = players[i];
                return Column(children: [
                  Expanded(
                    child: FlipCard(turn: turn, front: RoleCard(roles[p.id]!)),
                  ),
                  const SizedBox(height: 4),
                  Text(p.id == view.playerId ? 'You' : p.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Type.body(16, strong: p.id == view.playerId)),
                ]);
              },
            ),
            const SizedBox(height: 16),
          ]),
        ),
        if (host != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: FilledButton(
                onPressed: host.returnToLobby, child: const Text('Play again')),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Text('The host can start another game.',
                textAlign: TextAlign.center,
                style: Type.body(16, color: Palette.muted)),
          ),
      ]),
    );
  }
}

/// Unrolls from its top edge.
class _Banner extends StatelessWidget {
  const _Banner({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: motion(context, const Duration(milliseconds: 700)),
        curve: Curves.easeOutCubic,
        builder: (context, open, child) => ClipRect(
          child: Align(
              alignment: Alignment.topCenter, heightFactor: open, child: child),
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Palette.brass, width: 2),
          ),
          child: child,
        ),
      );
}

/// Everyone's card, turning over one after another.
class _Roles extends StatefulWidget {
  const _Roles({required this.count, required this.builder});

  final int count;
  final Widget Function(int index, double turn) builder;

  @override
  State<_Roles> createState() => _RolesState();
}

class _RolesState extends State<_Roles> with SingleTickerProviderStateMixin {
  static const _delay = 700, _gap = 220, _length = 450;

  late final _time = AnimationController(
    vsync: this,
    duration:
        Duration(milliseconds: _delay + _gap * (widget.count - 1) + _length),
  )..forward();

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _time,
        builder: (context, _) {
          final now = _time.value * _time.duration!.inMilliseconds;
          return GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            mainAxisSpacing: 14,
            crossAxisSpacing: 10,
            childAspectRatio: 0.62,
            children: [
              for (var i = 0; i < widget.count; i++)
                widget.builder(
                    i, ((now - _delay - _gap * i) / _length).clamp(0.0, 1.0)),
            ],
          );
        },
      );
}
