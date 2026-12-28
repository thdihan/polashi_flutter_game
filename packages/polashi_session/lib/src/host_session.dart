import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:polashi_engine/polashi_engine.dart';

import 'bot.dart';
import 'client_session.dart';
import 'connection.dart';
import 'join_code.dart';
import 'messages.dart';
import 'save_store.dart';

final class _Seat {
  _Seat(
      {required this.id,
      required this.name,
      required this.token,
      this.isBot = false});

  final String id;
  final String name;
  final String token;
  final bool isBot;
  Connection? connection;
}

/// Runs a game on the host's phone and decides everything in it.
///
/// Phones, the host's own included, reach it only through [Connection]s. The
/// controls on this class are for the person hosting: no message from another
/// phone can start, end or rearrange a game.
final class HostSession {
  HostSession._(this._store, this._random, this.key, this._seats, this._nextId,
      this._game, this.botThinkingTime) {
    for (final s in _seats) {
      if (s.isBot) _wakeBot(s);
    }
  }

  /// Opens a lobby with the host in the first seat.
  factory HostSession.create({
    required String hostName,
    SaveStore? store,
    Random? random,
    Duration botThinkingTime = _botThinkingTime,
  }) {
    final rng = random ?? Random.secure();
    final host =
        _Seat(id: _hostId, name: _cleanName(hostName), token: newToken());
    return HostSession._(
        store, rng, JoinCode.randomKey(rng), [host], 2, null, botThinkingTime)
      .._save();
  }

  /// Reopens the game in [store], or returns null if there is none to reopen.
  /// Players return to their seats as their phones reconnect.
  static Future<HostSession?> resume(SaveStore store,
      {Random? random, Duration botThinkingTime = _botThinkingTime}) async {
    final json = await store.load();
    if (json == null || json['version'] != _saveVersion) return null;
    try {
      final game = json['game'] as Map?;
      return HostSession._(
        store,
        random ?? Random.secure(),
        json['key'] as int,
        [
          for (final s in (json['seats'] as List).cast<Map>())
            _Seat(
              id: s['id'] as String,
              name: s['name'] as String,
              token: s['token'] as String,
              isBot: s['bot'] as bool,
            ),
        ],
        json['nextId'] as int,
        game == null ? null : GameState.fromJson(game.cast()),
        botThinkingTime,
      );
    } on Object {
      // A damaged save can fail in any of these steps. It is no use either way.
      return null;
    }
  }

  static const _saveVersion = 1;
  static const _hostId = 'p1';
  static const _maxStrangers = 20;
  static const _helloTimeout = Duration(seconds: 10);
  static const _maxNameLength = 20;
  static const _botThinkingTime = Duration(milliseconds: 2500);

  final SaveStore? _store;
  final Random _random;

  /// The longest a bot waits before acting.
  final Duration botThinkingTime;

  /// What a [JoinCode] for this game must carry.
  final int key;
  final List<_Seat> _seats;
  int _nextId;
  GameState? _game;
  bool _closed = false;

  final List<ClientSession> _bots = [];

  /// Phones that are connected but have not said hello.
  final Set<Connection> _strangers = {};

  Map<String, Object?>? _pendingSave;
  Future<void>? _saving;

  Lobby get lobby {
    return Lobby(hostId: _hostId, players: [
      for (final s in _seats)
        LobbyPlayer(
            id: s.id,
            name: s.name,
            online: s.connection != null,
            isBot: s.isBot),
    ]);
  }

  _Seat get _hostSeat => _seats.firstWhere((s) => s.id == _hostId);

  bool get isPlaying => _game != null;

  /// The host's own player, connected without a network.
  ClientSession joinAsHost() => _joinLocally(_hostSeat);

  ClientSession _joinLocally(_Seat seat) => ClientSession(
        connect: () async {
          final (mine, theirs) = MemoryConnection.pair();
          accept(theirs);
          return mine;
        },
        key: key,
        token: seat.token,
        name: seat.name,
      );

  /// Takes a new connection. Its first message must be a valid hello.
  void accept(Connection connection) {
    if (_closed || _strangers.length >= _maxStrangers) {
      unawaited(connection.close());
      return;
    }
    _strangers.add(connection);
    _Seat? seat;
    final timeout = Timer(_helloTimeout, () {
      if (seat == null) unawaited(connection.close());
    });

    void dropped() {
      timeout.cancel();
      _strangers.remove(connection);
      final mine = seat;
      if (mine != null && identical(mine.connection, connection)) {
        mine.connection = null;
        _broadcast();
      }
    }

    connection.messages.listen((text) {
      if (_closed) return;
      final ClientMessage message;
      try {
        if (text.length > maxClientMessage) {
          throw const FormatException('Too long');
        }
        message = ClientMessage.decode(text);
      } on FormatException {
        _hangUp(connection, EndedReason.badMessage);
        return;
      }
      final mine = seat;
      if (mine == null) {
        if (!_strangers.contains(connection)) return; // Already turned away.
        seat = _seatFor(connection, message);
        if (seat != null) timeout.cancel();
      } else if (identical(mine.connection, connection)) {
        _handle(mine, message);
      }
    }, onError: (_) {}, onDone: dropped);
  }

  /// Seats a phone that says hello, or turns it away and returns null.
  _Seat? _seatFor(Connection connection, ClientMessage message) {
    _Seat? refuse(EndedReason reason) {
      _hangUp(connection, reason);
      return null;
    }

    if (message is! Hello || message.token.length < 16) {
      return refuse(EndedReason.badMessage);
    }
    if (message.version != protocolVersion) {
      return refuse(EndedReason.differentVersion);
    }
    if (message.key != key) return refuse(EndedReason.wrongCode);

    var seat = _seats.where((s) => s.token == message.token).firstOrNull;
    if (seat == null) {
      if (isPlaying) return refuse(EndedReason.gameInProgress);
      if (_seats.length >= maxPlayers) return refuse(EndedReason.gameFull);
      seat = _Seat(
        id: 'p${_nextId++}',
        name: _freeName(message.name),
        token: message.token,
      );
      _seats.add(seat);
      _save();
    }
    final old = seat.connection;
    _strangers.remove(connection);
    seat.connection = connection;
    if (old != null) _hangUp(old, EndedReason.replaced);
    _broadcast();
    return seat;
  }

  void _handle(_Seat seat, ClientMessage message) {
    switch (message) {
      case Act(:final action):
        final game = _game;
        if (game == null) return; // The host has just gone back to the lobby.
        try {
          _setGame(applyAction(game, seat.id, action));
        } on RuleViolation catch (violation) {
          seat.connection?.send(Refused(violation.error).encode());
        }
      case Leave():
        // Mid-game the seat stays, so the player can come back.
        if (isPlaying || seat == _hostSeat) return;
        _remove(seat, null);
      case Hello():
        break;
    }
  }

  /// Seats a computer player.
  void addBot() {
    if (isPlaying || _seats.length >= maxPlayers) {
      throw StateError('There is no seat for a bot');
    }
    final seat = _Seat(
      id: 'p${_nextId++}',
      name: _freeName(botName(_seats.map((s) => s.name))),
      token: newToken(),
      isBot: true,
    );
    _seats.add(seat);
    _save();
    _wakeBot(seat);
  }

  void _wakeBot(_Seat seat) {
    final session = _joinLocally(seat);
    _bots.add(session);
    Bot(session, random: _random, thinkingTime: botThinkingTime);
  }

  /// Deals a new game. Check [Lobby.canStart] first.
  void start() {
    if (_closed || isPlaying || !lobby.canStart) {
      throw StateError('The game cannot start yet');
    }
    _setGame(startGame(
      [for (final s in _seats) Player(id: s.id, name: s.name)],
      random: _random,
    ));
  }

  /// Ends the current game, finished or not, and keeps everyone for another.
  void returnToLobby() => _setGame(null);

  /// Takes a player out of the lobby.
  void removePlayer(String id) {
    if (isPlaying) throw StateError('Players can only be removed in the lobby');
    final seat = _seats.firstWhere((s) => s.id == id);
    if (seat == _hostSeat) throw ArgumentError.value(id, 'id', 'Is the host');
    _remove(seat, EndedReason.removed);
  }

  /// Moves a player to [index], so seats match where people are sitting.
  void moveSeat(String id, int index) {
    if (isPlaying) throw StateError('Seats can only be moved in the lobby');
    RangeError.checkValidIndex(index, _seats, 'index');
    final seat = _seats.firstWhere((s) => s.id == id);
    _seats
      ..remove(seat)
      ..insert(index, seat);
    _save();
    _broadcast();
  }

  /// Ends the session for everyone and forgets the saved game.
  Future<void> end() async {
    if (_closed) return;
    _closed = true;
    for (final c in _allConnections()) {
      _hangUp(c, EndedReason.hostEnded);
    }
    _pendingSave = null;
    await _saving;
    await _store?.clear();
  }

  /// Stops without ending the game. Phones keep trying to reconnect until the
  /// host calls [resume].
  Future<void> suspend() async {
    if (_closed) return;
    _closed = true;
    for (final bot in _bots) {
      unawaited(bot.close());
    }
    for (final c in _allConnections()) {
      unawaited(c.close());
    }
    await _saving;
  }

  List<Connection> _allConnections() => [
        ..._strangers,
        for (final s in _seats)
          if (s.connection case final connection?) connection,
      ];

  void _setGame(GameState? game) {
    _game = game;
    _save();
    _broadcast();
  }

  void _remove(_Seat seat, EndedReason? reason) {
    _seats.remove(seat);
    final connection = seat.connection;
    seat.connection = null;
    if (connection != null) {
      reason == null
          ? unawaited(connection.close())
          : _hangUp(connection, reason);
    }
    _save();
    _broadcast();
  }

  void _hangUp(Connection connection, EndedReason reason) {
    _strangers.remove(connection);
    connection.send(Ended(reason).encode());
    unawaited(connection.close());
  }

  void _broadcast() {
    if (_closed) return;
    final now = lobby;
    final game = _game;
    for (final s in _seats) {
      s.connection?.send(Update(
        playerId: s.id,
        lobby: now,
        view: game == null ? null : PlayerView.of(game, s.id),
      ).encode());
    }
  }

  /// Saves in the background, one write at a time, skipping to the newest.
  void _save() {
    final store = _store;
    if (store == null || _closed) return;
    // Encoded and decoded so later changes can't reach into it.
    _pendingSave = jsonDecode(jsonEncode({
      'version': _saveVersion,
      'key': key,
      'nextId': _nextId,
      'seats': [
        for (final s in _seats)
          {
            'id': s.id,
            'name': s.name,
            'token': s.token,
            'bot': s.isBot,
          },
      ],
      'game': _game?.toJson(),
    })) as Map<String, Object?>;
    _saving ??= _writeSaves(store).whenComplete(() => _saving = null);
  }

  Future<void> _writeSaves(SaveStore store) async {
    while (_pendingSave != null) {
      final next = _pendingSave!;
      _pendingSave = null;
      try {
        await store.save(next);
      } on Exception {
        // A full disk shouldn't stop the game. The next move tries again.
      }
    }
  }

  String _freeName(String wanted) {
    final name = _cleanName(wanted);
    final taken = {for (final s in _seats) s.name.toLowerCase()};
    if (!taken.contains(name.toLowerCase())) return name;
    for (var i = 2;; i++) {
      final candidate = '$name $i';
      if (!taken.contains(candidate.toLowerCase())) return candidate;
    }
  }

  /// Line breaks, control characters and marks that flip text direction.
  /// Not joiners, which Bangla and emoji need.
  static final _unprintable =
      RegExp(r'[\p{Cc}\s\u202A-\u202E\u2066-\u2069]+', unicode: true);

  static String _cleanName(String name) {
    final text = name.replaceAll(_unprintable, ' ').trim();
    // By code point, since cutting a surrogate pair would leave invalid text.
    final short = String.fromCharCodes(text.runes.take(_maxNameLength)).trim();
    return short.isEmpty ? 'Player' : short;
  }
}
