import 'dart:io';

import 'package:flutter/material.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:polashi_engine/polashi_engine.dart';
import 'package:polashi_flutter_game/app/app.dart';
import 'package:polashi_flutter_game/app/app_controller.dart';
import 'package:polashi_flutter_game/design/cards.dart';
import 'package:polashi_flutter_game/features/action_panel.dart';
import 'package:polashi_flutter_game/features/reveals.dart';
import 'package:polashi_session/polashi_session.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A phone whose host can't be reached.
class _NoNetwork extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      throw const SocketException('No network');
}

/// Opens a practice table on a screen of [size] with [players] at it.
Future<AppController> openTable(WidgetTester tester,
    {Size size = const Size(390, 844),
    int players = 5,
    double textScale = 1}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  SharedPreferences.setMockInitialValues({'name': 'Tanvir'});
  final app = AppController(
    preferences: await SharedPreferences.getInstance(),
    botThinkingTime: const Duration(milliseconds: 300),
  );
  await tester.pumpWidget(PolashiApp(controller: app));
  await tester.ensureVisible(find.text('Practice with bots'));
  await tester.tap(find.text('Practice with bots'));
  await tester.pumpAndSettle();
  for (var i = 5; i < players; i++) {
    await tester.tap(find.text('Add a bot'));
    await tester.pumpAndSettle();
  }
  return app;
}

PlayerView viewOf(AppController app) => app.session!.state.view!;

Future<void> deal(WidgetTester tester) async {
  await tester.tap(find.text('Deal the cards'));
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(seconds: 1));
}

Future<void> learnRole(WidgetTester tester) async {
  final hold =
      await tester.startGesture(tester.getCenter(find.text('Hold to look')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();
  await hold.up();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(find.text('I know my role'));
  await tester.pump();
}

/// Taps through the rest of the game as a person would.
Future<Set<Type>> playOut(WidgetTester tester, AppController app) async {
  final reveals = <Type>{};
  for (var step = 0; step < 4000; step++) {
    await tester.pump(const Duration(milliseconds: 100));
    var revealing = false;
    for (final type in [VoteReveal, MissionReveal, GuessReveal]) {
      if (find.byType(type).evaluate().isNotEmpty) {
        reveals.add(type);
        revealing = true;
      }
    }
    final view = viewOf(app);
    if (revealing) continue;
    if (view.phase == GamePhase.gameOver) return reveals;
    if (!view.mustAct) continue;

    Future<void> press(String label) async {
      await tester.tap(find.widgetWithText(FilledButton, label));
      await tester.pump();
    }

    Finder seat(String id) => find.text(id == view.playerId
        ? 'You'
        : view.players.firstWhere((p) => p.id == id).name);

    switch (view.phase) {
      case GamePhase.teamBuilding:
        // Two taps in a row, faster than the host could answer.
        for (final p in view.players.take(view.teamSize)) {
          await tester.tap(seat(p.id));
        }
        await tester.pump();
        await press('Call the vote');
      case GamePhase.teamVote:
        await tester.tap(find.byWidgetPredicate(
            (w) => w is ActionCard && w.face == CardFace.approve));
        await tester.pump();
        await press('Play Approve');
      case GamePhase.mission:
        await tester.tap(find.byWidgetPredicate(
            (w) => w is ActionCard && w.face == CardFace.betray));
        await tester.pump();
        if (view.role.team == Team.green) {
          expect(find.text(loyalOnlyMessage), findsOneWidget);
          await tester.tap(find.byWidgetPredicate(
              (w) => w is ActionCard && w.face == CardFace.loyal));
          await tester.pump();
          await press('Play Loyal');
        } else {
          await press('Play Betray');
        }
      case GamePhase.finalGuess:
        final suspect = view.players.firstWhere((p) => p.id != view.playerId);
        await tester.tap(seat(suspect.id));
        await tester.pump();
        await press('It’s ${suspect.name}');
      case GamePhase.roleReveal || GamePhase.gameOver:
    }
  }
  fail('The game never finished');
}

Future<void> close(WidgetTester tester, AppController app) async {
  await tester.runAsync(app.leave);
  await tester.pumpAndSettle();
  expect(find.text('Practice with bots'), findsOneWidget);
}

void main() {
  for (final (size, players, scale) in [
    (const Size(390, 844), 5, 1.0),
    (const Size(320, 568), 10, 1.3), // The smallest phone, the fullest table.
    (const Size(820, 1180), 7, 1.0), // A tablet.
  ]) {
    testWidgets(
        'a whole game fits and finishes with $players players on '
        '${size.width.round()}x${size.height.round()}', (tester) async {
      final app = await openTable(tester,
          size: size, players: players, textScale: scale);
      await deal(tester);
      await learnRole(tester);
      final reveals = await playOut(tester, app);
      expect(reveals, containsAll([VoteReveal]));
      await tester.pumpAndSettle();
      expect(
          find.text(viewOf(app).endReason!.winner == Team.green
              ? 'Bengal is saved'
              : 'The traitors win'),
          findsOneWidget);

      await tester.tap(find.text('Play again'));
      await tester.pumpAndSettle();
      expect(find.text('Deal the cards'), findsOneWidget);
      await close(tester, app);
    });
  }

  testWidgets('the secret card exists only while held', (tester) async {
    final app = await openTable(tester);
    await deal(tester);
    expect(find.byType(RoleCard), findsNothing);
    expect(
        tester
            .widget<FilledButton>(
                find.widgetWithText(FilledButton, 'I know my role'))
            .onPressed,
        isNull);

    final hold =
        await tester.startGesture(tester.getCenter(find.text('Hold to look')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text(viewOf(app).role.title), findsOneWidget);

    // Leaving the app hides it even with a finger still down.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(find.byType(RoleCard), findsNothing);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await hold.up();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(RoleCard), findsNothing);
    await close(tester, app);
  });

  testWidgets('a reveal can be skipped with two taps', (tester) async {
    final app = await openTable(tester);
    await deal(tester);
    await learnRole(tester);
    while (find.byType(VoteReveal).evaluate().isEmpty) {
      await tester.pump(const Duration(milliseconds: 50));
      final view = viewOf(app);
      if (view.phase == GamePhase.teamVote && view.mustAct) {
        app.session!.act(VoteOnTeam(view.stage, approve: true));
      } else if (view.phase == GamePhase.teamBuilding && view.mustAct) {
        app.session!.act(ProposeTeam(view.stage,
            [for (final p in view.players.take(view.teamSize)) p.id]));
      }
    }
    final vote = find.byType(VoteReveal);
    final key = tester.widget(vote).key;
    await tester.tap(vote);
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.textContaining('against'), findsOneWidget);
    await tester.tap(vote);
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.byKey(key!), findsNothing);
    await close(tester, app);
  });

  testWidgets('leaving asks first', (tester) async {
    final app = await openTable(tester);
    await tester.tap(find.byTooltip('Leave'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stay'));
    await tester.pumpAndSettle();
    expect(app.session, isNotNull);
    await tester.tap(find.byTooltip('Leave'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();
    expect(app.session, isNull);
    expect(find.text('Practice with bots'), findsOneWidget);
  });

  testWidgets('a name is needed, and a bad code is explained', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final app =
        AppController(preferences: await SharedPreferences.getInstance());
    await tester.pumpWidget(PolashiApp(controller: app));
    await tester.tap(find.text('Join'));
    await tester.pump();
    expect(find.text('Enter a name other players know'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Tanvir');
    await tester.tap(find.text('Join'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'HELLO');
    await tester.tap(find.widgetWithText(FilledButton, 'Join'));
    await tester.pump();
    expect(find.textContaining('Check the code'), findsOneWidget);
    expect(app.session, isNull);
    expect(app.name, 'Tanvir');
  });

  testWidgets('scanning the host’s code joins the game', (tester) async {
    final usual = HttpOverrides.current;
    HttpOverrides.global = _NoNetwork();
    addTearDown(() => HttpOverrides.global = usual);
    SharedPreferences.setMockInitialValues({'name': 'Tanvir'});
    final app =
        AppController(preferences: await SharedPreferences.getInstance());
    await tester.pumpWidget(PolashiApp(controller: app));
    await tester.tap(find.text('Join'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Scan the code'));
    await tester.pumpAndSettle();

    void show(String text) => tester
        .widget<MobileScanner>(find.byType(MobileScanner))
        .onDetect!(BarcodeCapture(barcodes: [Barcode(rawValue: text)]));

    show('https://example.com');
    await tester.pump();
    expect(find.textContaining('isn’t a Polashi code'), findsOneWidget);

    final code = JoinCode(
        address: InternetAddress('192.168.1.5'),
        port: JoinCode.firstPort,
        key: 7);
    show(code.uri);
    show(code.uri); // Cameras report a code many times over.
    // The connecting screen never settles.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Looking for the game'), findsOneWidget);
    expect('${app.lastGame}', '$code');
    await close(tester, app);
    // Lets the last wait between attempts run out.
    await tester.pump(const Duration(seconds: 10));
  });
}
