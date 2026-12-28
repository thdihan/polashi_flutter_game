import 'dart:async';
import 'dart:io' show InternetAddress, SocketException;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:polashi_session/polashi_session.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'sounds.dart';

/// Why a game couldn't be opened.
enum OpenProblem { saveBroken, cannotHost }

/// Whether this phone makes sounds. With ten phones in one room, only the
/// host's does unless a player asks for more.
enum SoundWhen { hosting, always, off }

/// Starts, joins and leaves games, and remembers enough to get back into one.
///
/// While [session] is set there is a game to show, otherwise the home screen.
class AppController extends ChangeNotifier with WidgetsBindingObserver {
  AppController({
    required SharedPreferences preferences,
    this.store,
    this.botThinkingTime = const Duration(milliseconds: 2500),
    this.findAddresses = localAddresses,
    Future<void> Function(bool on)? keepAwake,
    Future<void> Function(Cue cue)? playSound,
  })  : _preferences = preferences,
        _keepAwake = keepAwake,
        _playSound = playSound {
    WidgetsBinding.instance.addObserver(this);
    unawaited(_checkSave());
  }

  final SharedPreferences _preferences;

  /// Where a hosted game is kept, or null where files aren't available.
  final SaveStore? store;
  final Duration botThinkingTime;

  /// How other phones could reach this one, best guess first.
  final Future<List<InternetAddress>> Function() findAddresses;
  final Future<void> Function(bool on)? _keepAwake;
  final Future<void> Function(Cue cue)? _playSound;

  static const _nameKey = 'name';
  static const _codeKey = 'join.code';
  static const _tokenKey = 'join.token';
  static const _languageKey = 'language';
  static const _soundKey = 'sound';
  static const _vibrationKey = 'vibration';

  ClientSession? _session;
  HostSession? _host;
  LanServer? _server;
  StreamSubscription<ClientState>? _states;
  List<InternetAddress> _addresses = const [];
  int _address = 0;
  bool _hasSavedGame = false;
  bool _busy = false;
  bool _wasPaused = false;

  ClientSession? get session => _session;

  /// Set only on the phone that is hosting.
  HostSession? get host => _host;

  /// Whether other phones can join, as opposed to practice with bots.
  bool get isShared => _server != null;
  bool get hasSavedGame => _hasSavedGame;
  String get name => _preferences.getString(_nameKey) ?? '';

  set name(String value) {
    unawaited(_preferences.setString(_nameKey, value.trim()));
    notifyListeners();
  }

  /// 'en', 'bn', or null to follow the phone.
  String? get language => _preferences.getString(_languageKey);

  set language(String? value) {
    unawaited(value == null
        ? _preferences.remove(_languageKey)
        : _preferences.setString(_languageKey, value));
    notifyListeners();
  }

  SoundWhen get soundWhen =>
      SoundWhen.values.asNameMap()[_preferences.getString(_soundKey)] ??
      SoundWhen.hosting;

  set soundWhen(SoundWhen value) {
    unawaited(_preferences.setString(_soundKey, value.name));
    notifyListeners();
  }

  bool get vibrates => _preferences.getBool(_vibrationKey) ?? true;

  set vibrates(bool value) {
    unawaited(_preferences.setBool(_vibrationKey, value));
    notifyListeners();
  }

  void play(Cue cue) {
    final audible = switch (soundWhen) {
      SoundWhen.hosting => _host != null,
      SoundWhen.always => true,
      SoundWhen.off => false,
    };
    if (audible) _playSound?.call(cue).ignore();
  }

  /// Buzzes. Others at the table can hear it, so it must only ever tell them
  /// something they already know.
  void buzz() {
    if (vibrates) HapticFeedback.vibrate().ignore();
  }

  /// The game this phone was in, if it can still go back.
  JoinCode? get lastGame {
    final code = _preferences.getString(_codeKey);
    return code == null ? null : JoinCode.tryParse(code);
  }

  /// What other players type or scan. Null while no network is found.
  JoinCode? get joinCode => _server == null || _addresses.isEmpty
      ? null
      : _server!.codeFor(_addresses[_address]);

  bool get hasOtherAddress => _addresses.length > 1;

  void useNextAddress() {
    _address = (_address + 1) % _addresses.length;
    notifyListeners();
  }

  /// Opens a lobby. Returns what went wrong, if anything did.
  Future<OpenProblem?> hostGame() => _once(() => _openHost(
      HostSession.create(
          hostName: name, store: store, botThinkingTime: botThinkingTime),
      shared: true));

  Future<OpenProblem?> resumeHosting() => _once(() async {
        final host =
            await HostSession.resume(store!, botThinkingTime: botThinkingTime);
        if (host == null) {
          _hasSavedGame = false;
          notifyListeners();
          return OpenProblem.saveBroken;
        }
        return _openHost(host, shared: true);
      });

  /// A table on this phone alone, filled with bots.
  Future<OpenProblem?> practice() => _once(() {
        final host = HostSession.create(
            hostName: name, botThinkingTime: botThinkingTime);
        for (var i = 0; i < 4; i++) {
          host.addBot();
        }
        return _openHost(host, shared: false);
      });

  Future<OpenProblem?> _openHost(HostSession host,
      {required bool shared}) async {
    if (shared) {
      try {
        _server = await LanServer.start(host);
        await _findAddresses();
      } on SocketException {
        await host.suspend();
        await _checkSave();
        return OpenProblem.cannotHost;
      }
    }
    _host = host;
    _enter(host.joinAsHost());
    return null;
  }

  void join(JoinCode code) {
    if (_session != null) return;
    // The same key means the same game, even if the host's address changed.
    final old = lastGame;
    final token = old?.key == code.key
        ? _preferences.getString(_tokenKey) ?? newToken()
        : newToken();
    unawaited(_preferences.setString(_codeKey, '$code'));
    unawaited(_preferences.setString(_tokenKey, token));
    _enter(joinGame(code, name: name, token: token));
  }

  void _enter(ClientSession session) {
    _session = session;
    _states = session.states.listen((state) {
      // Replaced means another device has the seat, and could hand it back.
      if (state.endedReason case final reason?
          when _host == null && reason != EndedReason.replaced) {
        _forgetGame();
      }
      notifyListeners();
    });
    _setAwake(true);
    notifyListeners();
  }

  /// Goes home. A guest in a running game keeps their seat, and a hosted game
  /// stays saved unless [endForAll].
  Future<void> leave({bool endForAll = false}) async {
    final session = _session, host = _host, server = _server;
    if (session == null) return;
    if (host == null && session.state.view == null) _forgetGame();
    _session = null;
    _host = null;
    _server = null;
    _setAwake(false);
    // The screen changes at once. Nothing new can open until the save file
    // and the port are free again.
    _busy = true;
    notifyListeners();
    try {
      await _states?.cancel();
      host == null ? await session.leave() : await session.close();
      await (endForAll ? host?.end() : host?.suspend());
      await server?.stop();
      await _checkSave();
    } finally {
      _busy = false;
    }
  }

  void _setAwake(bool awake) {
    // Refused by some browsers and battery savers. The game works without it.
    _keepAwake?.call(awake).ignore();
  }

  void _forgetGame() {
    unawaited(_preferences.remove(_codeKey));
    unawaited(_preferences.remove(_tokenKey));
  }

  Future<void> _checkSave() async {
    _hasSavedGame = await store?.load() != null;
    notifyListeners();
  }

  Future<void> _findAddresses() async {
    _addresses = await findAddresses();
    _address = 0;
  }

  /// Ignores a second tap while the first is still working.
  Future<OpenProblem?> _once(Future<OpenProblem?> Function() open) async {
    if (_busy || _session != null) return null;
    _busy = true;
    try {
      return await open();
    } finally {
      _busy = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) _wasPaused = true;
    if (state == AppLifecycleState.resumed && _wasPaused) {
      _wasPaused = false;
      unawaited(_reopenServer());
    }
  }

  /// A phone may close the host's port while the app is in the background, or
  /// come back on another network. Phones already connected are not affected.
  Future<void> _reopenServer() async {
    final host = _host, old = _server;
    if (host == null || old == null) return;
    try {
      await old.stop();
      final server = await LanServer.start(host);
      // The game may have been left in the meantime.
      if (!identical(_host, host)) return await server.stop();
      _server = server;
      await _findAddresses();
    } on SocketException {
      // No network yet. The code stays hidden until there is one.
      _addresses = const [];
    }
    notifyListeners();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}

/// Gives every screen the [AppController] and rebuilds it on changes.
class AppScope extends InheritedNotifier<AppController> {
  const AppScope(
      {super.key, required AppController controller, required super.child})
      : super(notifier: controller);

  static AppController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// For events, which don't need a rebuild when something changes.
  static AppController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
