import 'dart:async';
import 'dart:io';

import 'package:polashi_session/polashi_session.dart';
import 'package:test/test.dart';

import 'helpers.dart';

/// Passes traffic to [target] until [freeze], then swallows it without closing
/// anything, like walking out of Wi-Fi range.
class Router {
  Router._(this._server, int target) {
    _server.listen((phone) async {
      final host = await Socket.connect(InternetAddress.loopbackIPv4, target);
      _sockets.addAll([phone, host]);
      if (_frozen) return;
      _pipes.addAll([
        phone.listen(host.add, onError: (_) {}, onDone: host.destroy),
        host.listen(phone.add, onError: (_) {}, onDone: phone.destroy),
      ]);
    });
  }

  static Future<Router> start(int target) async => Router._(
      await ServerSocket.bind(InternetAddress.loopbackIPv4, JoinCode.lastPort),
      target);

  final ServerSocket _server;
  final _sockets = <Socket>[];
  final _pipes = <StreamSubscription<List<int>>>[];
  bool _frozen = false;

  void freeze() {
    _frozen = true;
    for (final p in _pipes) {
      p.pause();
    }
  }

  Future<void> stop() async {
    await _server.close();
    for (final s in _sockets) {
      s.destroy();
    }
  }
}

void main() {
  test('both sides notice a line that goes silent', () async {
    final host = HostSession.create(hostName: 'Host');
    addTearDown(host.end);
    final lan = await LanServer.start(host);
    addTearDown(lan.stop);
    final router = await Router.start(lan.port);
    addTearDown(router.stop);
    final me = host.joinAsHost();
    addTearDown(me.close);
    final guest = joinGame(
      JoinCode(
        address: InternetAddress.loopbackIPv4,
        port: JoinCode.lastPort,
        key: host.key,
      ),
      name: 'Guest',
      token: newToken(),
    );
    addTearDown(guest.close);
    await reach(guest, isOnline);
    await reach(me, (s) => s.lobby!.players.length == 2);

    router.freeze();
    await Future.wait([
      reach(guest, (s) => s.status == ClientStatus.reconnecting),
      reach(me, (s) => !s.lobby!.players.last.online),
    ]);
  }, timeout: const Timeout(Duration(seconds: 15)));
}
