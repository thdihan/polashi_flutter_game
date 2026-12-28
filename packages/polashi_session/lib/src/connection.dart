import 'dart:async';

/// A two-way line of text messages between a phone and the host.
abstract interface class Connection {
  /// Closes when the line drops. Listen once.
  Stream<String> get messages;

  /// Sends [message], or does nothing if the line has dropped.
  void send(String message);

  Future<void> close();
}

/// A line inside one device: the host's own player, and tests.
final class MemoryConnection implements Connection {
  MemoryConnection._(this._incoming, this._outgoing);

  /// Two joined ends: what one sends, the other receives.
  static (Connection, Connection) pair() {
    final a = StreamController<String>();
    final b = StreamController<String>();
    return (MemoryConnection._(a, b), MemoryConnection._(b, a));
  }

  final StreamController<String> _incoming;
  final StreamController<String> _outgoing;

  @override
  Stream<String> get messages => _incoming.stream;

  @override
  void send(String message) {
    if (!_outgoing.isClosed) _outgoing.add(message);
  }

  @override
  Future<void> close() async {
    // A controller nobody listens to never finishes closing, so don't wait.
    unawaited(_outgoing.close());
    unawaited(_incoming.close());
  }
}
