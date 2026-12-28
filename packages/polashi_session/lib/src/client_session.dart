import 'dart:async';
import 'dart:math';

import 'package:polashi_engine/polashi_engine.dart';

import 'connection.dart';
import 'messages.dart';

/// A new secret for holding a seat. Keep it to rejoin after an app restart.
String newToken() {
  final random = Random.secure();
  return [
    for (var i = 0; i < 16; i++)
      random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ].join();
}

enum ClientStatus {
  /// Not in yet.
  connecting,
  online,

  /// Lost the host and trying again. The last known game still shows.
  reconnecting,

  /// Over for good: see [ClientState.endedReason], null if the player left.
  ended,
}

final class ClientState {
  const ClientState({
    required this.status,
    this.playerId,
    this.lobby,
    this.view,
    this.endedReason,
  });

  final ClientStatus status;
  final String? playerId;
  final Lobby? lobby;

  /// Null while in the lobby.
  final PlayerView? view;
  final EndedReason? endedReason;
}

/// One player's side of a game. It stays connected by itself, and the screen
/// only has to draw [state].
final class ClientSession {
  ClientSession({
    required Future<Connection> Function() connect,
    required this.key,
    required this.token,
    required this.name,
    this.firstRetry = const Duration(milliseconds: 500),
    this.lastRetry = const Duration(seconds: 5),
    this.replyTimeout = const Duration(seconds: 5),
  }) : _connect = connect {
    unawaited(_run());
  }

  final Future<Connection> Function() _connect;
  final int key;
  final String token;
  final String name;

  /// The wait before retrying doubles from [firstRetry] up to [lastRetry].
  final Duration firstRetry;
  final Duration lastRetry;

  /// How long the host has to answer a hello.
  final Duration replyTimeout;

  final _states = StreamController<ClientState>.broadcast();
  final _refusals = StreamController<RuleError>.broadcast();
  final _stopped = Completer<void>();
  ClientState _state = const ClientState(status: ClientStatus.connecting);
  Connection? _connection;

  ClientState get state => _state;
  Stream<ClientState> get states => _states.stream;

  /// Actions the rules didn't allow, to explain to this player alone.
  Stream<RuleError> get refusals => _refusals.stream;

  /// Sends [action]. Returns false while offline: nothing is queued, since the
  /// game may have moved on by the time the phone is back.
  bool act(GameAction action) {
    if (_state.status != ClientStatus.online) return false;
    _connection?.send(Act(action).encode());
    return true;
  }

  /// Gives up the seat if still in the lobby, and disconnects.
  Future<void> leave() async {
    _connection?.send(const Leave().encode());
    await close();
  }

  /// Disconnects but keeps the seat for the same [token].
  Future<void> close() => _finish(null);

  Future<void> _finish(EndedReason? reason) async {
    if (_stopped.isCompleted) return;
    _stopped.complete();
    _set(ClientStatus.ended, endedReason: reason);
    await _connection?.close();
    unawaited(_states.close());
    unawaited(_refusals.close());
  }

  Future<void> _run() async {
    var wait = firstRetry;
    while (!_stopped.isCompleted) {
      if (await _connectOnce()) wait = firstRetry;
      if (_stopped.isCompleted) return;
      if (_state.status == ClientStatus.online) _set(ClientStatus.reconnecting);
      await Future.any([Future<void>.delayed(wait), _stopped.future]);
      wait = wait * 2 > lastRetry ? lastRetry : wait * 2;
    }
  }

  /// Stays until the line drops. Returns whether the host let us in.
  Future<bool> _connectOnce() async {
    final Connection connection;
    try {
      connection = await _connect();
    } on Exception {
      return false;
    }
    if (_stopped.isCompleted) {
      await connection.close();
      return false;
    }
    _connection = connection;
    var welcomed = false;
    final timeout = Timer(replyTimeout, () => unawaited(connection.close()));
    connection.send(Hello(key: key, token: token, name: name).encode());
    try {
      await for (final text in connection.messages) {
        if (_stopped.isCompleted) break;
        switch (HostMessage.decode(text)) {
          case Update(:final playerId, :final lobby, :final view):
            welcomed = true;
            timeout.cancel();
            _emit(ClientState(
              status: ClientStatus.online,
              playerId: playerId,
              lobby: lobby,
              view: view,
            ));
          case Refused(:final error):
            _refusals.add(error);
          case Ended(:final reason):
            await _finish(reason);
        }
      }
    } on Object {
      // A broken line or a garbled message: start again with a fresh one.
    } finally {
      timeout.cancel();
      _connection = null;
      await connection.close();
    }
    return welcomed;
  }

  void _set(ClientStatus status, {EndedReason? endedReason}) =>
      _emit(ClientState(
        status: status,
        playerId: _state.playerId,
        lobby: _state.lobby,
        view: _state.view,
        endedReason: endedReason,
      ));

  void _emit(ClientState state) {
    _state = state;
    if (!_states.isClosed) _states.add(state);
  }
}
