import 'package:flutter/material.dart';
import 'package:polashi_session/polashi_session.dart';

import '../app/app_controller.dart';
import '../design/theme.dart';
import 'game_screen.dart';
import 'lobby_screen.dart';
import '../l10n/l10n.dart';

/// Shows whichever part of a game the session is in.
class SessionScreen extends StatelessWidget {
  const SessionScreen({super.key, required this.session});

  final ClientSession session;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final state = session.state;
    final lobby = state.lobby;
    final view = state.view;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) askToLeave(context);
      },
      child: switch (state.status) {
        ClientStatus.ended =>
          _Ended(reason: state.endedReason, onLeave: app.leave),
        _ when lobby == null => _Connecting(onCancel: app.leave),
        _ when view == null => LobbyScreen(state: state, lobby: lobby),
        _ => GameScreen(session: session, view: view, lobby: lobby),
      },
    );
  }
}

/// Asks before leaving, with the choices that make sense for this player.
Future<void> askToLeave(BuildContext context) async {
  final app = AppScope.of(context);
  final hosting = app.host != null;
  final playing = app.session?.state.view != null;
  final canPause = hosting && app.isShared;
  final choice = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(canPause ? context.t.stopHosting : context.t.leaveTitle),
      content: Text(canPause
          ? context.t.stopHostingBody
          : hosting || !playing
              ? context.t.leaveBody
              : context.t.leaveSeatBody),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.t.stay)),
        if (canPause)
          TextButton(
              onPressed: () => Navigator.pop(context, 'end'),
              child: Text(context.t.endForAll)),
        FilledButton(
            onPressed: () => Navigator.pop(context, 'leave'),
            child: Text(canPause ? context.t.pause : context.t.leave)),
      ],
    ),
  );
  if (choice != null) await app.leave(endForAll: choice == 'end');
}

class _Connecting extends StatelessWidget {
  const _Connecting({required this.onCancel});

  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) => PolashiPage(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: CircularProgressIndicator()),
            const SizedBox(height: 28),
            Text(context.t.connecting,
                textAlign: TextAlign.center, style: Type.display(30)),
            const SizedBox(height: 8),
            Text(context.t.connectingHint,
                textAlign: TextAlign.center,
                style: Type.body(16, color: Palette.muted)),
            const SizedBox(height: 28),
            OutlinedButton(onPressed: onCancel, child: Text(context.t.cancel)),
          ],
        ),
      );
}

class _Ended extends StatelessWidget {
  const _Ended({required this.reason, required this.onLeave});

  final EndedReason? reason;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final (title, detail) = switch (reason) {
      EndedReason.wrongCode => (
          context.t.endedWrongCode,
          context.t.endedWrongCodeBody
        ),
      EndedReason.differentVersion => (
          context.t.endedVersion,
          context.t.endedVersionBody
        ),
      EndedReason.gameFull => (context.t.endedFull, context.t.endedFullBody),
      EndedReason.gameInProgress => (
          context.t.endedStarted,
          context.t.endedStartedBody
        ),
      EndedReason.removed => (
          context.t.endedRemoved,
          context.t.endedRemovedBody
        ),
      EndedReason.replaced => (
          context.t.endedReplaced,
          context.t.endedReplacedBody
        ),
      EndedReason.hostEnded => (
          context.t.endedByHost,
          context.t.endedByHostBody
        ),
      EndedReason.badMessage || null => (
          context.t.endedError,
          context.t.endedErrorBody
        ),
    };
    return PolashiPage(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, textAlign: TextAlign.center, style: Type.display(34)),
          const SizedBox(height: 10),
          Text(detail,
              textAlign: TextAlign.center,
              style: Type.body(17, color: Palette.muted)),
          const SizedBox(height: 28),
          FilledButton(onPressed: onLeave, child: Text(context.t.backHome)),
        ],
      ),
    );
  }
}
