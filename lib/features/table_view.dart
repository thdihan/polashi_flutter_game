import 'dart:math';

import 'package:flutter/material.dart';
import 'package:polashi_engine/polashi_engine.dart';
import 'package:polashi_session/polashi_session.dart';

import '../design/cards.dart';
import '../design/theme.dart';
import '../design/widgets.dart';
import '../l10n/l10n.dart';

/// The five missions and how many teams have been turned down this round.
class MissionTrack extends StatelessWidget {
  const MissionTrack({super.key, required this.view});

  final PlayerView view;

  @override
  Widget build(BuildContext context) => Column(children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var round = 1; round <= 5; round++) ...[
              if (round > 1)
                Container(width: 14, height: 2, color: Palette.line),
              _Mission(
                round: round,
                size: missionSize(view.players.length, round),
                record: view.missions.length >= round
                    ? view.missions[round - 1]
                    : null,
                isCurrent:
                    round == view.missions.length + 1 && view.endReason == null,
              ),
            ],
          ]),
        ),
        const SizedBox(height: 8),
        Semantics(
          label: context.t.rejectedTeams(view.rejections, maxRejections),
          excludeSemantics: true,
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(context.t.rejectedLabel,
                style: Type.body(14, color: Palette.muted)),
            const SizedBox(width: 8),
            for (var i = 0; i < maxRejections; i++)
              _Warning(
                active: view.rejections == maxRejections - 1 &&
                    i == maxRejections - 1,
                child: AnimatedContainer(
                  duration: motion(context, const Duration(milliseconds: 600)),
                  width: 11,
                  height: 11,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color:
                        i < view.rejections ? Palette.redBright : Palette.night,
                    border: Border.all(
                        color: i < view.rejections
                            ? Palette.redBright
                            : Palette.muted,
                        width: 1.5),
                  ),
                ),
              ),
          ]),
        ),
      ]);
}

/// Pulses three times when one more rejection would lose the game.
class _Warning extends StatelessWidget {
  const _Warning({required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
        tween: Tween(end: active ? 1.0 : 0.0),
        duration: active
            ? motion(context, const Duration(milliseconds: 2400))
            : Duration.zero,
        builder: (context, time, child) => Transform.scale(
            scale: 1 + 0.6 * sin(time * 3 * pi).abs(), child: child),
        child: child,
      );
}

class _Mission extends StatelessWidget {
  const _Mission({
    required this.round,
    required this.size,
    required this.record,
    required this.isCurrent,
  });

  final int round;
  final int size;
  final MissionRecord? record;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final winner = record?.winner;
    final label = switch (winner) {
      Team.green => context.t.missionWonLabel(round),
      Team.red => context.t.missionLostLabel(round),
      null => context.t.missionNeedsLabel(round, size),
    };
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Container(
        width: 50,
        height: 50,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: switch (winner) {
            Team.green => Palette.green,
            Team.red => Palette.red,
            null => Palette.panel,
          },
          border: Border.all(
            color: isCurrent || winner != null ? Palette.brass : Palette.line,
            width: isCurrent ? 3 : 1.5,
          ),
        ),
        child: winner == null
            ? Text(numberText(context, size),
                textScaler: TextScaler.noScaling,
                style: Type.display(22,
                    color: isCurrent ? Palette.ivory : Palette.muted))
            // Stamped down like a wax seal.
            : TweenAnimationBuilder(
                tween: Tween(begin: 2.4, end: 1.0),
                duration: motion(context, const Duration(milliseconds: 500)),
                curve: Curves.easeInCubic,
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: TeamCrest(winner, size: 32),
              ),
      ),
    );
  }
}

/// Everyone around the table, with this player at the bottom.
class TableView extends StatelessWidget {
  const TableView({
    super.key,
    required this.view,
    required this.lobby,
    required this.picked,
    required this.onTapSeat,
  });

  final PlayerView view;
  final Lobby lobby;
  final List<String> picked;
  final void Function(String id) onTapSeat;

  static const _width = 366.0;
  static const _seat = Size(84, 88);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          // Drawn at one width and scaled, so ten seats fit on any phone.
          final height =
              (_width * box.maxHeight / box.maxWidth).clamp(350.0, 450.0);
          final n = view.players.length;
          final me = view.players.indexWhere((p) => p.id == view.playerId);
          Offset place(int index) {
            final angle = pi / 2 + 2 * pi * (index - me) / n;
            return Offset(
              _width / 2 + (_width - _seat.width) / 2 * cos(angle),
              height / 2 + (height - _seat.height) / 2 * sin(angle),
            );
          }

          final leader = view.players.indexWhere((p) => p.id == view.leaderId);
          final crown = place(leader) - Offset(13, _seat.height / 2 + 7);
          final slide = motion(context, const Duration(milliseconds: 500));
          return FittedBox(
            child: SizedBox(
              width: _width,
              height: height,
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(56, 58, 56, 62),
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        color: Palette.greenDeep,
                        shape: OvalBorder(
                            side: BorderSide(
                                color: Palette.brass.withAlpha(150), width: 2)),
                      ),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 34),
                          child: Text(_status(context.t),
                              textAlign: TextAlign.center,
                              style: Type.body(18, strong: true)),
                        ),
                      ),
                    ),
                  ),
                ),
                for (final (i, p) in view.players.indexed)
                  Positioned(
                    left: place(i).dx - _seat.width / 2,
                    top: place(i).dy - _seat.height / 2,
                    width: _seat.width,
                    height: _seat.height,
                    child: _Seat(
                      player: p,
                      isMe: i == me,
                      isLeader: i == leader,
                      isPicked: picked.contains(p.id),
                      hasActed: view.actedIds.contains(p.id),
                      online: _isOnline(p.id),
                      onTap: _canTap(p.id) ? () => onTapSeat(p.id) : null,
                    ),
                  ),
                if (view.phase != GamePhase.finalGuess)
                  AnimatedPositioned(
                    duration: slide,
                    curve: Curves.easeInOutCubic,
                    left: crown.dx,
                    top: crown.dy,
                    child: const IgnorePointer(child: Crown()),
                  ),
              ]),
            ),
          );
        },
      );

  bool _isOnline(String id) => lobby.players.any((p) => p.id == id && p.online);

  bool _canTap(String id) =>
      view.mustAct &&
      (view.phase == GamePhase.teamBuilding ||
          view.phase == GamePhase.finalGuess && id != view.playerId);

  String _status(AppLocalizations t) {
    // Only name someone the game is truly stuck on.
    final away = [
      for (final p in view.players)
        if (!_isOnline(p.id) && _isAwaited(p.id)) p.name,
    ];
    if (away.isNotEmpty) return t.waitingReturn(away.join(', '));
    final leader = view.players.firstWhere((p) => p.id == view.leaderId).name;
    return switch (view.phase) {
      GamePhase.teamBuilding => view.mustAct
          ? t.youLead(view.teamSize)
          : t.picking(leader, view.teamSize),
      GamePhase.teamVote => t.voteOnTeam,
      GamePhase.mission => t.teamAway,
      GamePhase.finalGuess => view.mustAct ? t.tapMirMadan : t.zafarLooking,
      GamePhase.roleReveal || GamePhase.gameOver => '',
    };
  }

  bool _isAwaited(String id) => switch (view.phase) {
        GamePhase.teamBuilding => id == view.leaderId,
        GamePhase.teamVote => !view.actedIds.contains(id),
        GamePhase.mission =>
          view.team.contains(id) && !view.actedIds.contains(id),
        _ => false,
      };
}

class _Seat extends StatelessWidget {
  const _Seat({
    required this.player,
    required this.isMe,
    required this.isLeader,
    required this.isPicked,
    required this.hasActed,
    required this.online,
    required this.onTap,
  });

  final Player player;
  final bool isMe;
  final bool isLeader;
  final bool isPicked;
  final bool hasActed;
  final bool online;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: onTap != null,
        selected: isPicked,
        label: [
          isMe ? context.t.you : player.name,
          if (isLeader) context.t.seatLeader,
          if (isPicked) context.t.seatPicked,
          if (hasActed) context.t.seatDone,
          if (!online) context.t.seatOffline,
        ].join(', '),
        excludeSemantics: true,
        onTap: onTap,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Stack(clipBehavior: Clip.none, children: [
              AnimatedContainer(
                duration: motion(context, const Duration(milliseconds: 200)),
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Palette.night,
                  border: Border.all(
                      color: isPicked
                          ? Palette.brassLight
                          : onTap != null
                              ? Palette.muted
                              : Palette.line,
                      width: isPicked ? 3 : 1.5),
                ),
                child: Avatar(
                    id: player.id, name: player.name, size: 44, dim: !online),
              ),
              Positioned(
                left: -8,
                bottom: -4,
                child: AnimatedScale(
                  scale: isPicked ? 1 : 0,
                  duration: motion(context, const Duration(milliseconds: 200)),
                  curve: Curves.easeOutBack,
                  child: const _Badge(Icons.flag, Palette.brass),
                ),
              ),
              if (hasActed)
                const Positioned(
                    right: -8,
                    bottom: -4,
                    child: _Badge(Icons.check, Palette.ivory)),
            ]),
            const SizedBox(height: 3),
            DecoratedBox(
              decoration: BoxDecoration(
                color: Palette.night,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: Text(isMe ? context.t.you : player.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textScaler: TextScaler.noScaling,
                    style: Type.body(15,
                        strong: isMe || isPicked,
                        color: online ? Palette.ivory : Palette.muted)),
              ),
            ),
          ]),
        ),
      );
}

class _Badge extends StatelessWidget {
  const _Badge(this.icon, this.color);

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: 23,
        height: 23,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          border: Border.all(color: Palette.night, width: 2),
        ),
        child: Icon(icon, size: 14, color: Palette.night),
      );
}
