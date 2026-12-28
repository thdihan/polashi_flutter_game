import 'dart:convert';

import 'package:polashi_engine/polashi_engine.dart';

/// Raise this when phones on different app versions can't play together.
const protocolVersion = 1;

/// Longest message the host accepts from a phone, in characters.
const maxClientMessage = 4096;

/// Why a phone was turned away or sent off. It should not reconnect by itself.
enum EndedReason {
  wrongCode,
  differentVersion,
  gameFull,
  gameInProgress,
  badMessage,

  /// The host removed this player from the lobby.
  removed,

  /// The same player joined from somewhere else.
  replaced,

  /// The host ended the game for everyone.
  hostEnded,
}

final class LobbyPlayer {
  const LobbyPlayer(
      {required this.id,
      required this.name,
      required this.online,
      this.isBot = false});

  final String id;
  final String name;
  final bool online;
  final bool isBot;
}

/// Everyone at the table, in seating order.
final class Lobby {
  Lobby({required this.hostId, required List<LobbyPlayer> players})
      : players = List.unmodifiable(players);

  final String hostId;
  final List<LobbyPlayer> players;

  /// Whether the host may deal: enough players, and all of them connected.
  bool get canStart =>
      players.length >= minPlayers &&
      players.length <= maxPlayers &&
      players.every((p) => p.online);
}

/// What a phone sends to the host.
sealed class ClientMessage {
  const ClientMessage();

  Map<String, Object?> _toJson();

  String encode() => jsonEncode(_toJson());

  /// Throws a [FormatException] for anything malformed.
  static ClientMessage decode(String text) => switch (jsonDecode(text)) {
        {
          'type': 'hello',
          'version': int version,
          'key': int key,
          'token': String token,
          'name': String name,
        } =>
          Hello(version: version, key: key, token: token, name: name),
        {'type': 'act', 'action': Object? action} =>
          Act(GameAction.fromJson(action)),
        {'type': 'leave'} => const Leave(),
        _ => throw const FormatException('Not a valid message'),
      };
}

/// Always first. The [token] is the phone's proof that a seat is its own, so
/// saying hello again with the same one returns to that seat.
final class Hello extends ClientMessage {
  const Hello({
    this.version = protocolVersion,
    required this.key,
    required this.token,
    required this.name,
  });

  final int version;
  final int key;
  final String token;
  final String name;

  @override
  Map<String, Object?> _toJson() => {
        'type': 'hello',
        'version': version,
        'key': key,
        'token': token,
        'name': name,
      };
}

final class Act extends ClientMessage {
  const Act(this.action);

  final GameAction action;

  @override
  Map<String, Object?> _toJson() => {'type': 'act', 'action': action.toJson()};
}

/// Gives up a seat in the lobby.
final class Leave extends ClientMessage {
  const Leave();

  @override
  Map<String, Object?> _toJson() => {'type': 'leave'};
}

/// What the host sends to a phone.
sealed class HostMessage {
  const HostMessage();

  Map<String, Object?> _toJson();

  String encode() => jsonEncode(_toJson());

  static HostMessage decode(String text) {
    final json = (jsonDecode(text) as Map).cast<String, Object?>();
    switch (json['type']) {
      case 'update':
        final view = json['view'] as Map?;
        return Update(
          playerId: json['you'] as String,
          lobby: Lobby(
            hostId: json['host'] as String,
            players: [
              for (final p in (json['players'] as List).cast<Map>())
                LobbyPlayer(
                  id: p['id'] as String,
                  name: p['name'] as String,
                  online: p['online'] as bool,
                  isBot: p['bot'] as bool,
                ),
            ],
          ),
          view: view == null ? null : PlayerView.fromJson(view.cast()),
        );
      case 'refused':
        return Refused(RuleError.values.byName(json['error'] as String));
      case 'ended':
        return Ended(EndedReason.values.byName(json['reason'] as String));
      default:
        throw FormatException('Unknown message: ${json['type']}');
    }
  }
}

/// Everything a phone needs to draw its screen, sent whole after each change.
/// Missing one does no harm, because the next replaces it.
final class Update extends HostMessage {
  const Update({required this.playerId, required this.lobby, this.view});

  final String playerId;
  final Lobby lobby;

  /// Null while in the lobby.
  final PlayerView? view;

  @override
  Map<String, Object?> _toJson() => {
        'type': 'update',
        'you': playerId,
        'host': lobby.hostId,
        'players': [
          for (final p in lobby.players)
            {'id': p.id, 'name': p.name, 'online': p.online, 'bot': p.isBot},
        ],
        'view': view?.toJson(),
      };
}

/// The rules didn't allow the player's last action. Only they are told.
final class Refused extends HostMessage {
  const Refused(this.error);

  final RuleError error;

  @override
  Map<String, Object?> _toJson() => {'type': 'refused', 'error': error.name};
}

/// The last message before the host hangs up for good.
final class Ended extends HostMessage {
  const Ended(this.reason);

  final EndedReason reason;

  @override
  Map<String, Object?> _toJson() => {'type': 'ended', 'reason': reason.name};
}
