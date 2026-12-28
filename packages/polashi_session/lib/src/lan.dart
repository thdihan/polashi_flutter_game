import 'dart:async';
import 'dart:io';

import 'client_session.dart';
import 'connection.dart';
import 'host_session.dart';
import 'join_code.dart';

/// How often each side checks that the other is still there. A phone that
/// loses Wi-Fi shows as offline within about twice this.
const _pingInterval = Duration(seconds: 4);

final class _SocketConnection implements Connection {
  _SocketConnection(this._socket) {
    _socket.pingInterval = _pingInterval;
  }

  final WebSocket _socket;

  /// The socket still reports itself open for a while after it is closed.
  bool _closed = false;

  @override
  Stream<String> get messages => _socket.map((data) =>
      data is String ? data : throw const FormatException('Expected text'));

  @override
  void send(String message) {
    if (!_closed && _socket.readyState == WebSocket.open) _socket.add(message);
  }

  @override
  Future<void> close() async {
    _closed = true;
    // Waits for the other side to answer, which may never happen.
    unawaited(_socket.close());
  }
}

/// Lets phones on the same network reach a [HostSession].
final class LanServer {
  LanServer._(this._server, this._session) : port = _server.port;

  /// Opens the first free port a [JoinCode] can name.
  static Future<LanServer> start(HostSession session) async {
    for (var port = JoinCode.firstPort;; port++) {
      try {
        final server = await HttpServer.bind(InternetAddress.anyIPv4, port);
        final lan = LanServer._(server, session);
        server.listen(lan._onRequest, onError: (_) {});
        return lan;
      } on SocketException {
        if (port == JoinCode.lastPort) rethrow;
      }
    }
  }

  final HttpServer _server;
  final HostSession _session;

  final int port;

  JoinCode codeFor(InternetAddress address) =>
      JoinCode(address: address, port: port, key: _session.key);

  Future<void> _onRequest(HttpRequest request) async {
    // Browsers always send an Origin and the app never does. Refusing it stops
    // a web page open on someone's phone from poking at the game.
    if (request.headers.value('origin') != null ||
        !WebSocketTransformer.isUpgradeRequest(request)) {
      request.response.statusCode = HttpStatus.forbidden;
      await request.response.close();
      return;
    }
    try {
      _session.accept(
          _SocketConnection(await WebSocketTransformer.upgrade(request)));
    } on Exception {
      // The phone went away while connecting.
    }
  }

  /// Stops taking connections. End or suspend the session separately.
  Future<void> stop() => _server.close();
}

/// Joins the game at [code]. Pass a kept [token] to return to a seat.
ClientSession joinGame(JoinCode code,
        {required String name, required String token}) =>
    ClientSession(
      connect: () => _connectTo(code),
      key: code.key,
      token: token,
      name: name,
    );

Future<Connection> _connectTo(JoinCode code) async {
  final client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 5)
    // The host is on this network, so never go through a proxy.
    ..findProxy = (_) => 'DIRECT';
  try {
    return _SocketConnection(await WebSocket.connect(
      'ws://${code.address.address}:${code.port}',
      customClient: client,
    ));
  } finally {
    // Only stops new connections. The open socket carries on.
    client.close();
  }
}

/// This device's local addresses, the likeliest one for a game first.
///
/// A phone sharing its hotspot can have several, so the host screen should let
/// the player switch if the first doesn't work.
Future<List<InternetAddress>> localAddresses() async {
  final interfaces =
      await NetworkInterface.list(type: InternetAddressType.IPv4);
  final addresses = [
    for (final i in interfaces)
      for (final a in i.addresses)
        if (_rank(a) != null) a,
  ];
  return addresses..sort((a, b) => _rank(a)!.compareTo(_rank(b)!));
}

/// Home routers and hotspots mostly use 192.168 or 172, while mobile networks
/// often use 10. Null for addresses that aren't private.
int? _rank(InternetAddress address) => switch (address.rawAddress) {
      [192, 168, ...] => 0,
      [172, >= 16 && < 32, ...] => 1,
      [10, ...] => 2,
      _ => null,
    };
