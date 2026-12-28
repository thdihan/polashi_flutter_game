import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:polashi_engine/polashi_engine.dart';
import 'package:polashi_session/polashi_session.dart';
import 'package:test/test.dart';

const quick = Duration(milliseconds: 20);

/// A phone on an in-memory network, with a switch for its Wi-Fi.
class Phone {
  Phone(this.host, String name, {String? token, int? key})
      : token = token ?? newToken() {
    session = ClientSession(
      connect: () async {
        if (!wifi) throw const SocketException('No Wi-Fi');
        final (mine, theirs) = MemoryConnection.pair();
        line = mine;
        host.accept(theirs);
        return mine;
      },
      key: key ?? host.key,
      token: this.token,
      name: name,
      firstRetry: quick,
      lastRetry: quick,
    );
    addTearDown(session.close);
  }

  HostSession host;
  final String token;
  late final ClientSession session;
  Connection? line;
  bool wifi = true;

  Future<void> loseWifi() async {
    wifi = false;
    await line?.close();
  }
}

/// Waits for [session] to reach a state where [test] holds.
Future<ClientState> reach(
        ClientSession session, bool Function(ClientState s) test) async =>
    test(session.state)
        ? session.state
        : await session.states
            .firstWhere(test)
            .timeout(const Duration(seconds: 10));

bool isOnline(ClientState s) => s.status == ClientStatus.online;
bool hasEnded(ClientState s) => s.status == ClientStatus.ended;
bool isPlaying(ClientState s) => isOnline(s) && s.view != null;
bool isInLobby(ClientState s) => isOnline(s) && s.view == null;

/// A host with its own player and [guests] more, all online in the lobby.
Future<(HostSession, ClientSession, List<Phone>)> lobbyOf(int guests,
    {SaveStore? store}) async {
  final host = HostSession.create(hostName: 'Host', store: store);
  addTearDown(host.suspend);
  final me = host.joinAsHost();
  addTearDown(me.close);
  await reach(me, isOnline);
  final phones = <Phone>[];
  for (var i = 0; i < guests; i++) {
    final phone = Phone(host, 'Guest $i');
    await reach(phone.session, isOnline);
    phones.add(phone);
  }
  return (host, me, phones);
}

/// A random legal move, chosen from the view alone.
GameAction randomMove(PlayerView v, Random random) {
  final ids = [for (final p in v.players) p.id]..shuffle(random);
  return switch (v.phase) {
    GamePhase.roleReveal => MarkReady(v.stage),
    GamePhase.teamBuilding =>
      ProposeTeam(v.stage, ids.take(v.teamSize).toList()),
    GamePhase.teamVote =>
      VoteOnTeam(v.stage, approve: random.nextDouble() < 0.7),
    GamePhase.mission => PlayMissionCard(v.stage,
        betray: v.role.team == Team.red && random.nextBool()),
    GamePhase.finalGuess =>
      GuessMirMadan(v.stage, ids.firstWhere((id) => id != v.playerId)),
    GamePhase.gameOver => throw StateError('The game is over'),
  };
}

/// Plays for [session] whenever the game waits for it.
void autoplay(ClientSession session, Random random) {
  void play(ClientState s) {
    final view = s.view;
    if (isOnline(s) && view != null && view.mustAct) {
      session.act(randomMove(view, random));
    }
  }

  session.states.listen(play);
  play(session.state);
}

class MemoryStore implements SaveStore {
  Map<String, Object?>? saved;

  @override
  Future<Map<String, Object?>?> load() async => saved;

  @override
  Future<void> save(Map<String, Object?> game) async => saved = game;

  @override
  Future<void> clear() async => saved = null;
}
