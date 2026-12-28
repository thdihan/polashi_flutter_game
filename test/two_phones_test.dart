import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:polashi_flutter_game/app/app_controller.dart';
import 'package:polashi_session/polashi_session.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Real sockets, so this waits in real time.
Future<void> until(bool Function() done) async {
  for (var i = 0; i < 500; i++) {
    if (done()) return;
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
  fail('Timed out');
}

void main() {
  test('one app hosts, another joins, and a paused game resumes', () async {
    HttpOverrides.global = null; // Flutter's test default blocks sockets.
    final folder = await Directory.systemTemp.createTemp('polashi');
    addTearDown(() => folder.delete(recursive: true));
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final host = AppController(
        preferences: preferences,
        store: FileSaveStore(File('${folder.path}/game.json')),
        // A test machine may have no Wi-Fi.
        findAddresses: () async => [InternetAddress.loopbackIPv4],
        botThinkingTime: const Duration(milliseconds: 50));
    final guest = AppController(preferences: preferences);
    addTearDown(host.leave);
    addTearDown(guest.leave);

    host.name = 'Asha';
    expect(await host.hostGame(), isNull);
    expect(host.isShared, isTrue);
    guest.name = 'Bilal';
    guest.join(host.joinCode!);
    await until(() => host.session!.state.lobby?.players.length == 2);
    for (var i = 0; i < 3; i++) {
      host.host!.addBot();
    }
    await until(() => host.session!.state.lobby!.canStart);
    host.host!.start();
    await until(() => guest.session?.state.view != null);
    final role = guest.session!.state.view!.role;
    expect(guest.lastGame, isNotNull);

    // The guest drops out and takes the same seat again.
    await guest.leave();
    expect(guest.session, isNull);
    guest.join(guest.lastGame!);
    await until(() => guest.session?.state.view != null);
    expect(guest.session!.state.view!.role, role);

    // The host pauses and picks the game up again, on another port.
    await guest.leave();
    await host.leave();
    expect(host.hasSavedGame, isTrue);
    expect(await host.resumeHosting(), isNull);
    guest.join(host.joinCode!);
    await until(() => guest.session?.state.view != null);
    expect(guest.session!.state.view!.role, role);

    await host.leave(endForAll: true);
    expect(host.hasSavedGame, isFalse);
    await until(() => guest.session!.state.status == ClientStatus.ended);
    expect(guest.lastGame, isNull);
  });
}
