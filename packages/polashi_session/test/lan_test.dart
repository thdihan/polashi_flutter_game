import 'dart:io';
import 'dart:math';

import 'package:polashi_engine/polashi_engine.dart';
import 'package:polashi_session/polashi_session.dart';
import 'package:test/test.dart';

import 'helpers.dart';

final loopback = InternetAddress.loopbackIPv4;

ClientSession join(JoinCode code, String name, [String? token]) {
  final s = joinGame(code, name: name, token: token ?? newToken());
  addTearDown(s.close);
  return s;
}

void main() {
  test('ten phones play a whole game over real sockets', () async {
    final host = HostSession.create(hostName: 'Host');
    final lan = await LanServer.start(host);
    addTearDown(lan.stop);
    final code = JoinCode.tryParse('${lan.codeFor(loopback)}')!;
    final me = host.joinAsHost();
    final all = [me, for (var i = 0; i < 9; i++) join(code, 'Guest $i')];
    await reach(me, (s) => s.lobby?.players.length == 10 && s.lobby!.canStart);
    final random = Random(5);
    for (final s in all) {
      autoplay(s, random);
    }
    host.start();
    for (final s in all) {
      await reach(s, (s) => s.view?.phase == GamePhase.gameOver);
    }
    await host.end();
    for (final s in all) {
      expect((await reach(s, hasEnded)).endedReason, EndedReason.hostEnded);
    }
  });

  test('phones return by themselves after the host restarts', () async {
    final store = MemoryStore();
    final host = HostSession.create(hostName: 'Host', store: store);
    final lan = await LanServer.start(host);
    final me = host.joinAsHost();
    final guests = [
      for (var i = 0; i < 4; i++) join(lan.codeFor(loopback), 'Guest $i'),
    ];
    await reach(me, (s) => s.lobby?.canStart ?? false);
    host.start();
    final role = (await reach(guests[0], isPlaying)).view!.role;
    await host.suspend();
    await lan.stop();
    await reach(guests[0], (s) => s.status == ClientStatus.reconnecting);

    final again = (await HostSession.resume(store))!;
    addTearDown(again.end);
    final lanAgain = await LanServer.start(again);
    addTearDown(lanAgain.stop);
    expect(lanAgain.port, lan.port);
    expect((await reach(guests[0], isPlaying)).view!.role, role);
  });

  test('two games can share a network without mixing', () async {
    final hosts = [
      for (final n in ['A', 'B']) HostSession.create(hostName: n),
    ];
    final servers = [for (final h in hosts) await LanServer.start(h)];
    for (var i = 0; i < 2; i++) {
      addTearDown(servers[i].stop);
      addTearDown(hosts[i].end);
      final s =
          await reach(join(servers[i].codeFor(loopback), 'Guest'), isOnline);
      expect(s.lobby!.players.first.name, ['A', 'B'][i]);
    }
    expect(servers[0].port, isNot(servers[1].port));
  });

  test('web pages and plain requests are refused', () async {
    final host = HostSession.create(hostName: 'Host');
    addTearDown(host.end);
    final lan = await LanServer.start(host);
    addTearDown(lan.stop);
    final url = '127.0.0.1:${lan.port}';
    await expectLater(
        WebSocket.connect('ws://$url',
            headers: {'Origin': 'https://example.com'},
            customClient: HttpClient()..findProxy = (_) => 'DIRECT'),
        throwsA(isA<WebSocketException>()));
    final client = HttpClient()..findProxy = (_) => 'DIRECT';
    addTearDown(client.close);
    final response =
        await (await client.getUrl(Uri.parse('http://$url'))).close();
    expect(response.statusCode, HttpStatus.forbidden);
  });

  test('a host that is not there yet is found once it opens', () async {
    // Learn the port, close it, and join before it opens again.
    final host = HostSession.create(hostName: 'Host');
    addTearDown(host.end);
    final first = await LanServer.start(host);
    final code = first.codeFor(loopback);
    await first.stop();
    final guest = join(code, 'Early');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(guest.state.status, ClientStatus.connecting);
    final lan = await LanServer.start(host);
    addTearDown(lan.stop);
    await reach(guest, isOnline);
  });

  test('only private addresses are offered', () async {
    for (final a in await localAddresses()) {
      expect(a.address, matches(RegExp(r'^(192\.168|172|10)\.')));
    }
  });
}
