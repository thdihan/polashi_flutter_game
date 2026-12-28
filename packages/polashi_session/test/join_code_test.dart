import 'dart:io';
import 'dart:math';

import 'package:polashi_session/polashi_session.dart';
import 'package:test/test.dart';

void main() {
  test('codes survive being typed and scanned', () {
    final random = Random(3);
    for (var i = 0; i < 2000; i++) {
      final ip = [for (var j = 0; j < 4; j++) random.nextInt(256)].join('.');
      final code = JoinCode(
        address: InternetAddress(ip),
        port: JoinCode.firstPort + random.nextInt(16),
        key: JoinCode.randomKey(random),
      );
      expect('$code',
          matches(RegExp(r'^[0-9A-HJKMNP-TV-Z]{5}-[0-9A-HJKMNP-TV-Z]{5}$')));
      for (final typed in [
        '$code',
        code.uri,
        ' ${'$code'.toLowerCase().replaceAll('-', ' ')} ',
        '$code'.replaceAll('0', 'o').replaceAll('1', 'l'),
      ]) {
        final back = JoinCode.tryParse(typed)!;
        expect(back.address.address, ip);
        expect(back.port, code.port);
        expect(back.key, code.key);
      }
    }
  });

  test('most typing mistakes are caught', () {
    final good =
        '${JoinCode(address: InternetAddress('192.168.0.12'), port: JoinCode.firstPort, key: 77)}';
    var caught = 0, total = 0;
    for (var i = 0; i < good.length; i++) {
      if (good[i] == '-') continue;
      for (final c in '23456789ABCDEFGHJKMNPQRSTVWXYZ'.split('')) {
        if (c == good[i]) continue;
        total++;
        if (JoinCode.tryParse(good.replaceRange(i, i + 1, c)) == null) caught++;
      }
    }
    expect(caught / total, greaterThan(0.85));
  });

  test('nonsense is not a code', () {
    for (final text in ['', 'hello', 'UUUUU-UUUUU', '12345', 'https://a.b']) {
      expect(JoinCode.tryParse(text), isNull);
    }
  });
}
