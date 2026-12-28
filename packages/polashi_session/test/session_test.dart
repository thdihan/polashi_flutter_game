import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:polashi_engine/polashi_engine.dart';
import 'package:polashi_session/polashi_session.dart';
import 'package:polashi_session/src/messages.dart';
import 'package:test/test.dart';

import 'helpers.dart';

Future<EndedReason?> endOf(ClientSession s) async =>
    (await reach(s, hasEnded)).endedReason;

void main() {
  group('lobby', () {
    test('everyone sees who is at the table', () async {
      final (host, me, phones) = await lobbyOf(2);
      final s = await reach(
          phones.first.session, (s) => s.lobby?.players.length == 3);
      expect(
          s.lobby!.players.map((p) => p.name), ['Host', 'Guest 0', 'Guest 1']);
      expect(s.lobby!.hostId, me.state.playerId);
      expect(host.lobby.canStart, isFalse);
      expect(host.start, throwsStateError);
    });

    test('names are tidied and made unique', () async {
      final (host, _, _) = await lobbyOf(0);
      for (final name in ['  Rafi\n', 'rafi', '   ', 'x' * 50, 'ক্‍ষ']) {
        await reach(Phone(host, name).session, isOnline);
      }
      expect(host.lobby.players.map((p) => p.name),
          ['Host', 'Rafi', 'rafi 2', 'Player', 'x' * 20, 'ক্‍ষ']);
    });

    test('the wrong code and an eleventh player are turned away', () async {
      final (host, _, _) = await lobbyOf(9);
      expect(await endOf(Phone(host, 'Late').session), EndedReason.gameFull);
      expect(await endOf(Phone(host, 'Lost', key: host.key ^ 1).session),
          EndedReason.wrongCode);
      expect(host.lobby.players, hasLength(10));
    });

    test('players can leave, be removed and be moved', () async {
      final (host, me, phones) = await lobbyOf(3);
      final last = phones[2].session.state.playerId!;
      host.moveSeat(last, 0);
      expect(host.lobby.players.first.id, last);
      expect(host.lobby.hostId, me.state.playerId);

      await phones[0].session.leave();
      await reach(me, (s) => s.lobby!.players.length == 3);
      host.removePlayer(phones[1].session.state.playerId!);
      expect(await endOf(phones[1].session), EndedReason.removed);
      expect(host.lobby.players.map((p) => p.name), ['Guest 2', 'Host']);
      expect(() => host.removePlayer(host.lobby.hostId), throwsArgumentError);
    });

    test('nobody starts while a player is offline', () async {
      final (host, me, phones) = await lobbyOf(4);
      expect(host.lobby.canStart, isTrue);
      await phones[1].loseWifi();
      await reach(me, (s) => !s.lobby!.canStart);
      expect(host.start, throwsStateError);
      phones[1].wifi = true;
      await reach(me, (s) => s.lobby!.canStart);
      host.start();
      await reach(phones[1].session, isPlaying);
    });
  });

  group('playing', () {
    test('each phone gets its own view and no one joins late', () async {
      final (host, me, phones) = await lobbyOf(4);
      host.start();
      for (final s in [me, for (final p in phones) p.session]) {
        final state = await reach(s, isPlaying);
        expect(state.view!.playerId, state.playerId);
        expect(state.view!.revealedRoles, isNull);
      }
      expect(
          await endOf(Phone(host, 'Late').session), EndedReason.gameInProgress);
    });

    test('a refused action is explained only to its sender', () async {
      final (host, me, phones) = await lobbyOf(4);
      host.start();
      final view = (await reach(me, isPlaying)).view!;
      await reach(phones[0].session, isPlaying);
      var others = 0;
      phones[0].session.refusals.listen((_) => others++);
      final refusal = me.refusals.first;
      me.act(VoteOnTeam(view.stage, approve: true));
      expect(await refusal, RuleError.wrongPhase);
      await Future<void>.delayed(quick);
      expect(others, 0);
    });

    test('a player who drops returns to the same seat and role', () async {
      final (host, me, phones) = await lobbyOf(4);
      host.start();
      final phone = phones[2];
      final before = await reach(phone.session, isPlaying);
      await phone.loseWifi();
      final away = await reach(
          phone.session, (s) => s.status == ClientStatus.reconnecting);
      expect(away.view, isNotNull, reason: 'the table stays on screen');
      expect(phone.session.act(MarkReady(0)), isFalse);
      await reach(
          me,
          (s) => s.lobby!.players
              .any((p) => p.id == before.playerId && !p.online));

      // The game goes on without them.
      me.act(const MarkReady(0));
      await reach(me, (s) => s.view!.actedIds.isNotEmpty);
      phone.wifi = true;
      final after = await reach(phone.session, isPlaying);
      expect(after.playerId, before.playerId);
      expect(after.view!.role, before.view!.role);
      expect(after.view!.actedIds, [me.state.playerId]);
    });

    test('a restarted app takes over its seat from the old line', () async {
      final (host, _, phones) = await lobbyOf(4);
      host.start();
      final old = phones[0];
      final id = (await reach(old.session, isPlaying)).playerId;
      final fresh = Phone(host, 'Other name', token: old.token);
      expect((await reach(fresh.session, isPlaying)).playerId, id);
      expect(await endOf(old.session), EndedReason.replaced);
      await Future<void>.delayed(quick * 3);
      expect(fresh.session.state.status, ClientStatus.online);
    });

    test('the same table can play again', () async {
      final (host, me, phones) = await lobbyOf(4);
      host.start();
      await reach(phones[0].session, isPlaying);
      host.returnToLobby();
      await reach(phones[0].session, isInLobby);
      host.start();
      final view = (await reach(me, isPlaying)).view!;
      expect(view.phase, GamePhase.roleReveal);
      expect(view.players, hasLength(5));
    });

    test('ending the session tells everyone and clears the save', () async {
      final store = MemoryStore();
      final (host, _, phones) = await lobbyOf(4, store: store);
      host.start();
      await reach(phones[0].session, isPlaying);
      expect(store.saved, isNotNull);
      await host.end();
      for (final p in phones) {
        expect(await endOf(p.session), EndedReason.hostEnded);
      }
      expect(store.saved, isNull);
    });
  });

  group('saving', () {
    late Directory folder;
    late FileSaveStore store;
    setUp(() {
      folder = Directory.systemTemp.createTempSync('polashi_test');
      store = FileSaveStore(File('${folder.path}/game.json'));
      addTearDown(() => folder.deleteSync(recursive: true));
    });

    test('a restarted host picks up the same game', () async {
      final (host, me, phones) = await lobbyOf(4, store: store);
      host.start();
      me.act(MarkReady((await reach(me, isPlaying)).view!.stage));
      await reach(phones[0].session, (s) => s.view?.actedIds.length == 1);
      final roles = [for (final p in phones) p.session.state.view!.role];
      await host.suspend();
      for (final p in phones) {
        await reach(p.session, (s) => s.status == ClientStatus.reconnecting);
      }

      final again = (await HostSession.resume(store))!;
      addTearDown(again.suspend);
      expect(again.key, host.key);
      for (final p in phones) {
        p.host = again;
      }
      final meAgain = again.joinAsHost();
      addTearDown(meAgain.close);
      final mine = await reach(meAgain, isPlaying);
      expect(mine.playerId, me.state.playerId);
      expect(mine.view!.role, me.state.view!.role);
      await reach(meAgain, (s) => s.lobby!.players.every((p) => p.online));
      expect([for (final p in phones) p.session.state.view!.role], roles);
      expect(phones[0].session.state.view!.actedIds, [mine.playerId]);
    });

    test('no save, a damaged one or a newer one opens nothing', () async {
      expect(await HostSession.resume(store), isNull);
      for (final text in [
        '{"version":',
        '[]',
        '{"version":1}',
        '{"version":9}'
      ]) {
        store.file.writeAsStringSync(text);
        expect(await HostSession.resume(store), isNull, reason: text);
      }
    });
  });

  group('hostile phones', () {
    Future<List<String>> talk(HostSession host, List<String> lines) async {
      final (mine, theirs) = MemoryConnection.pair();
      host.accept(theirs);
      lines.forEach(mine.send);
      return mine.messages.toList().timeout(const Duration(seconds: 5));
    }

    test('are hung up on without disturbing the game', () async {
      final (host, me, _) = await lobbyOf(4);
      host.start();
      final before = jsonEncode((await reach(me, isPlaying)).view!.toJson());
      final hello = Hello(key: host.key, token: 'short', name: 'x').encode();
      for (final line in [
        'not json',
        '[]',
        '{"type":"act","action":{"type":"ready","stage":0}}',
        '{"type":"hello","key":"1"}',
        hello,
        '"${'x' * 5000}"',
      ]) {
        expect(await talk(host, [line, line]),
            [const Ended(EndedReason.badMessage).encode()],
            reason: line);
      }
      final newer =
          Hello(version: 99, key: host.key, token: newToken(), name: 'x');
      expect(await talk(host, [newer.encode()]),
          [const Ended(EndedReason.differentVersion).encode()]);
      expect(jsonEncode(me.state.view!.toJson()), before);
    });

    test('no message carries another role or a seat token', () async {
      final (host, me, phones) = await lobbyOf(9);
      final secrets = [for (final p in phones) p.token];
      host.start();
      await reach(me, isPlaying);
      // A second line on Guest 0's seat, to read the raw text.
      final (mine, theirs) = MemoryConnection.pair();
      host.accept(theirs);
      mine.send(
          Hello(key: host.key, token: phones[0].token, name: 'x').encode());
      final text = await mine.messages.first;
      for (final token in secrets) {
        expect(text, isNot(contains(token)));
      }
      final view = (jsonDecode(text) as Map)['view'] as Map;
      expect(view['revealedRoles'], isNull);
      expect(view.keys, isNot(contains('roles')));
    });
  });

  test('whole games finish while phones keep dropping', () async {
    var drops = 0;
    await Future.wait([
      for (var seed = 0; seed < 12; seed++)
        () async {
          final random = Random(seed);
          final (host, me, phones) = await lobbyOf(4 + seed % 6);
          final sessions = [me, for (final p in phones) p.session];
          for (final s in sessions) {
            autoplay(s, random);
          }
          // One update in five, someone's line drops, often mid-vote.
          me.states.listen((s) {
            if (random.nextInt(5) > 0) return;
            final line = phones[random.nextInt(phones.length)].line;
            if (line != null) unawaited(line.close());
            drops++;
          });
          host.start();
          final ends = await Future.wait([
            for (final s in sessions)
              reach(s, (s) => s.view?.phase == GamePhase.gameOver),
          ]);
          expect({for (final e in ends) e.view!.endReason}, hasLength(1));
          expect(ends.first.view!.revealedRoles, hasLength(sessions.length));
        }(),
    ]);
    expect(drops, greaterThan(100));
  });
}
