import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Lays text out in the real fonts, so that tests notice when it doesn't fit.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final (family, files) in [
    ('Rozha One', ['RozhaOne-400']),
    ('Tiro Bangla', ['TiroBangla-400']),
    ('Hind Siliguri', ['HindSiliguri-400', 'HindSiliguri-600']),
  ]) {
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(rootBundle.load('assets/fonts/$file.ttf'));
    }
    await loader.load();
  }
  await testMain();
}
