import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:polashi_engine/polashi_engine.dart';
import 'package:polashi_flutter_game/app/app.dart';
import 'package:polashi_flutter_game/app/app_controller.dart';
import 'package:polashi_flutter_game/app/sounds.dart';
import 'package:polashi_flutter_game/design/cards.dart';
import 'package:polashi_flutter_game/features/game_screen.dart';
import 'package:polashi_flutter_game/features/help_screen.dart';
import 'package:polashi_flutter_game/features/reveals.dart';
import 'package:polashi_flutter_game/features/settings_screen.dart';
import 'package:polashi_flutter_game/l10n/l10n.dart';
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
    double textScale = 1,
    String language = 'en',
    List<Cue>? heard}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  SharedPreferences.setMockInitialValues(
      {'name': 'Tanvir', 'language': language});
  final t = lookupAppLocalizations(Locale(language));
  final app = AppController(
    preferences: await SharedPreferences.getInstance(),
    botThinkingTime: const Duration(milliseconds: 300),
    playSound: (cue) async => heard?.add(cue),
  );
  await tester.pumpWidget(PolashiApp(controller: app));
  await tester.ensureVisible(find.text(t.practice));
  await tester.tap(find.text(t.practice));
  await tester.pumpAndSettle();
  for (var i = 5; i < players; i++) {
    await tester.tap(find.text(t.addBot));
    await tester.pumpAndSettle();
  }
  return app;
}

AppLocalizations wordsOf(AppController app) =>
    lookupAppLocalizations(Locale(app.language ?? 'en'));

PlayerView viewOf(AppController app) => app.session!.state.view!;

Future<void> deal(WidgetTester tester) async {
  await tester.tap(find.byType(FilledButton));
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(seconds: 1));
}

Future<void> learnRole(WidgetTester tester, AppController app) async {
  final hold = await tester
      .startGesture(tester.getCenter(find.text(wordsOf(app).holdToLook)));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();
  await hold.up();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(find.text(wordsOf(app).knowMyRole));
  await tester.pump();
}

/// Taps through the rest of the game as a person would.
Future<Set<Type>> playOut(WidgetTester tester, AppController app) async {
  final t = wordsOf(app);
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
        ? t.you
        : view.players.firstWhere((p) => p.id == id).name);

    switch (view.phase) {
      case GamePhase.teamBuilding:
        // Two taps in a row, faster than the host could answer.
        for (final p in view.players.take(view.teamSize)) {
          await tester.tap(seat(p.id));
        }
        await tester.pump();
        await press(t.callVote);
      case GamePhase.teamVote:
        await tester.tap(find.byWidgetPredicate(
            (w) => w is ActionCard && w.face == CardFace.approve));
        await tester.pump();
        await press(t.playCard(t.approve));
      case GamePhase.mission:
        await tester.tap(find.byWidgetPredicate(
            (w) => w is ActionCard && w.face == CardFace.betray));
        await tester.pump();
        if (view.role.team == Team.green) {
          expect(find.text(t.loyalOnly), findsOneWidget);
          await tester.tap(find.byWidgetPredicate(
              (w) => w is ActionCard && w.face == CardFace.loyal));
          await tester.pump();
          await press(t.playCard(t.loyal));
        } else {
          await press(t.playCard(t.betray));
        }
      case GamePhase.finalGuess:
        final suspect = view.players.firstWhere((p) => p.id != view.playerId);
        await tester.tap(seat(suspect.id));
        await tester.pump();
        await press(t.itsName(suspect.name));
      case GamePhase.roleReveal || GamePhase.gameOver:
    }
  }
  fail('The game never finished');
}

Future<void> close(WidgetTester tester, AppController app) async {
  await tester.runAsync(app.leave);
  await tester.pumpAndSettle();
  expect(find.text(wordsOf(app).practice), findsOneWidget);
}

PlayerView _earlier(PlayerView view) => PlayerView.fromJson({
      ...view.toJson(),
      'stage': view.stage - 1,
      'phase': GamePhase.mission.name,
    });

/// One player's game screen, fed by hand.
class _Game extends StatelessWidget {
  const _Game({required this.app, required this.view});

  final AppController app;
  final PlayerView view;

  static final _session = ClientSession(
      connect: () => Completer<Connection>().future,
      key: 0,
      token: 'token',
      name: 'P');

  @override
  Widget build(BuildContext context) => AppScope(
        controller: app,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: GameScreen(
            session: _session,
            view: view,
            lobby: Lobby(hostId: 'p0', players: [
              for (final p in view.players)
                LobbyPlayer(id: p.id, name: p.name, online: true),
            ]),
          ),
        ),
      );
}

void main() {
  for (final (size, players, scale, language) in [
    (const Size(390, 844), 5, 1.0, 'en'),
    // The smallest phone, the fullest table.
    (const Size(320, 568), 10, 1.3, 'en'),
    (const Size(320, 568), 10, 1.3, 'bn'),
    (const Size(820, 1180), 7, 1.0, 'en'), // A tablet.
    (const Size(390, 844), 8, 1.0, 'bn'),
  ]) {
    testWidgets(
        'a whole game fits and finishes with $players players on '
        '${size.width.round()}x${size.height.round()} in $language',
        (tester) async {
      final app = await openTable(tester,
          size: size, players: players, textScale: scale, language: language);
      final t = wordsOf(app);
      await deal(tester);
      await learnRole(tester, app);
      final reveals = await playOut(tester, app);
      expect(reveals, containsAll([VoteReveal]));
      await tester.pumpAndSettle();
      expect(
          find.text(viewOf(app).endReason!.winner == Team.green
              ? t.bengalSaved
              : t.traitorsWin),
          findsOneWidget);

      await tester.tap(find.text(t.playAgain));
      await tester.pumpAndSettle();
      expect(find.text(t.deal), findsOneWidget);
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
    expect(find.text(viewOf(app).role.english), findsOneWidget);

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
    await learnRole(tester, app);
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
    expect(find.text(wordsOf(app).practice), findsOneWidget);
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

  testWidgets('the host’s phone makes sounds, unless turned off',
      (tester) async {
    final heard = <Cue>[];
    final app = await openTable(tester, heard: heard);
    await deal(tester);
    expect(heard, [Cue.deal]);
    await learnRole(tester, app);
    await playOut(tester, app);
    await tester.pumpAndSettle();
    expect(heard, contains(Cue.flip));
    expect(heard.last, isIn([Cue.victory, Cue.defeat]));

    app.soundWhen = SoundWhen.off;
    heard.clear();
    await tester.tap(find.text('Play again'));
    await tester.pumpAndSettle();
    await deal(tester);
    expect(heard, isEmpty);
    await close(tester, app);
  });

  testWidgets('every phone buzzes for the last guess, not only Mir Zafar’s',
      (tester) async {
    var buzzes = 0;
    tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') buzzes++;
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null));

    var state = startGame([
      for (var i = 0; i < 5; i++) Player(id: 'p$i', name: 'P$i'),
    ]);
    for (final p in state.players) {
      state = applyAction(state, p.id, MarkReady(state.stage));
    }
    SharedPreferences.setMockInitialValues({});
    final app =
        AppController(preferences: await SharedPreferences.getInstance());
    addTearDown(app.dispose);
    // Green wins every mission.
    while (state.phase != GamePhase.finalGuess) {
      switch (state.phase) {
        case GamePhase.teamBuilding:
          state = applyAction(
              state,
              state.leaderId,
              ProposeTeam(state.stage, [
                for (final p in state.players
                    .take(missionSize(state.players.length, state.round)))
                  p.id
              ]));
        case GamePhase.teamVote:
          final stage = state.stage;
          for (final p in state.players) {
            state = applyAction(state, p.id, VoteOnTeam(stage, approve: true));
          }
        default:
          final stage = state.stage;
          for (final id in [...state.team]) {
            state =
                applyAction(state, id, PlayMissionCard(stage, betray: false));
          }
      }
    }
    final before = state;
    for (final p in state.players) {
      buzzes = 0;
      final view = PlayerView.of(before, p.id);
      // The step before: the same game, one stage earlier.
      await tester.pumpWidget(_Game(app: app, view: _earlier(view)));
      await tester.pumpWidget(_Game(app: app, view: view));
      await tester.pump();
      expect(buzzes, 1, reason: '${view.role}');
      await tester.pumpWidget(const SizedBox());
    }
  });

  for (final language in ['en', 'bn']) {
    testWidgets('help and settings fit a small phone in $language',
        (tester) async {
      final app = await openTable(tester,
          size: const Size(320, 568), textScale: 1.3, language: language);
      final t = wordsOf(app);
      await tester.tap(find.byTooltip(t.howToPlay));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text(t.helpMissionN(5)), 300,
          scrollable: find
              .descendant(
                  of: find.byType(HelpScreen),
                  matching: find.byType(Scrollable))
              .first);
      await tester.scrollUntilVisible(find.byTooltip(t.settings), -400,
          scrollable: find
              .descendant(
                  of: find.byType(HelpScreen),
                  matching: find.byType(Scrollable))
              .first);
      await tester.tap(find.byTooltip(t.settings));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);

      await tester.tap(find.text('বাংলা'));
      await tester.pumpAndSettle();
      expect(app.language, 'bn');
      expect(find.text('সেটিংস'), findsOneWidget);
      await tester.ensureVisible(find.byType(Switch));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(app.vibrates, isFalse);
      await tester.runAsync(app.leave);
    });
  }
}
