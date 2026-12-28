import 'dart:io';
import 'dart:math';

/// Where a game is and the key to enter it, in ten characters.
///
/// The code holds the host's address, so players can type `K7QX2-MP9TA` rather
/// than an IP address, a port and a password. The QR code holds [uri].
final class JoinCode {
  JoinCode({required this.address, required this.port, required this.key}) {
    if (address.type != InternetAddressType.IPv4) {
      throw ArgumentError.value(address, 'address', 'Must be IPv4');
    }
    RangeError.checkValueInInterval(port, firstPort, lastPort, 'port');
    RangeError.checkValueInInterval(key, 0, _keys - 1, 'key');
  }

  /// Reads a typed code or a scanned [uri]. Returns null if it isn't one.
  ///
  /// Forgives case, spaces, dashes and look-alike letters.
  static JoinCode? tryParse(String input) {
    var text = input.trim().toUpperCase();
    if (text.startsWith(_scheme)) text = text.substring(_scheme.length);
    text = text
        .replaceAll(RegExp(r'[\s-]'), '')
        .replaceAll('O', '0')
        .replaceAll(RegExp('[IL]'), '1');
    if (text.length != _length) return null;
    var high = 0, low = 0;
    for (var i = 0; i < _length; i++) {
      final digit = _alphabet.indexOf(text[i]);
      if (digit < 0) return null;
      if (i < _length ~/ 2) {
        high = high * 32 + digit;
      } else {
        low = low * 32 + digit;
      }
    }
    // high and low are 25 bits each: address 32, port 4, key 10, check 4.
    final body = high * (1 << 21) + (low >> 4);
    if (_check(body) != (low & 0xF)) return null;
    final ip = body ~/ (1 << 14);
    return JoinCode(
      address: InternetAddress([
        for (final shift in [24, 16, 8, 0]) (ip >> shift) & 0xFF
      ].join('.')),
      port: firstPort + ((body >> 10) & 0xF),
      key: body & (_keys - 1),
    );
  }

  static int randomKey(Random random) => random.nextInt(_keys);

  static const firstPort = 41750;
  static const lastPort = firstPort + 15;
  static const _keys = 1 << 10;
  static const _length = 10;
  static const _scheme = 'POLASHI:';

  /// No I, L, O or U, which are easy to misread.
  static const _alphabet = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';

  final InternetAddress address;
  final int port;

  /// Keeps people who merely share the Wi-Fi out of the lobby.
  final int key;

  String get uri => '${_scheme.toLowerCase()}${toString()}';

  /// Catches most typing mistakes before trying to connect.
  static int _check(int body) => body % 13;

  @override
  String toString() {
    final ip = address.rawAddress.fold(0, (sum, byte) => sum * 256 + byte);
    final body = ip * (1 << 14) + ((port - firstPort) << 10) + key;
    var value = body * 16 + _check(body);
    final chars = List.filled(_length, '');
    for (var i = _length - 1; i >= 0; i--) {
      chars[i] = _alphabet[value % 32];
      value ~/= 32;
    }
    return '${chars.take(5).join()}-${chars.skip(5).join()}';
  }
}
