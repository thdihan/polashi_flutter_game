import 'package:flutter/material.dart';
import 'package:polashi_session/polashi_session.dart';

import '../app/app_controller.dart';
import '../design/theme.dart';
import 'game_screen.dart';
import 'lobby_screen.dart';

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
      title: Text(canPause ? 'Stop hosting?' : 'Leave the game?'),
      content: Text(canPause
          ? 'Pause to pick it up later from this phone, or end it for everyone.'
          : hosting || !playing
              ? 'You’ll go back to the home screen.'
              : 'Your seat stays yours, so you can come back.'),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context), child: const Text('Stay')),
        if (canPause)
          TextButton(
              onPressed: () => Navigator.pop(context, 'end'),
              child: const Text('End for all')),
        FilledButton(
            onPressed: () => Navigator.pop(context, 'leave'),
            child: Text(canPause ? 'Pause' : 'Leave')),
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
            Text('Looking for the game',
                textAlign: TextAlign.center, style: Type.display(30)),
            const SizedBox(height: 8),
            Text(
                'If this takes long, check that you’re on the same Wi-Fi as '
                'the host and that their game is open.',
                textAlign: TextAlign.center,
                style: Type.body(16, color: Palette.muted)),
            const SizedBox(height: 28),
            OutlinedButton(onPressed: onCancel, child: const Text('Cancel')),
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
          'That code didn’t work',
          'Check the code on the host’s screen and try again.'
        ),
      EndedReason.differentVersion => (
          'Different app versions',
          'Everyone needs the same version of Polashi. Update and try again.'
        ),
      EndedReason.gameFull => (
          'The table is full',
          'A game holds ten players.'
        ),
      EndedReason.gameInProgress => (
          'The game has started',
          'Ask the host to let you in before the next one.'
        ),
      EndedReason.removed => (
          'You left the table',
          'The host removed you from the lobby.'
        ),
      EndedReason.replaced => (
          'Playing on another device',
          'Your seat is open somewhere else.'
        ),
      EndedReason.hostEnded => (
          'The host ended the game',
          'Thanks for playing.'
        ),
      EndedReason.badMessage || null => (
          'The game closed',
          'Something went wrong. Try joining again.'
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
          FilledButton(onPressed: onLeave, child: const Text('Back to home')),
        ],
      ),
    );
  }
}
