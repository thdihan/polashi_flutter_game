import 'dart:io' show File;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:polashi_session/polashi_session.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'app/app.dart';
import 'app/app_controller.dart';
import 'app/sounds.dart';
import 'design/cards.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(_fontLicenses);
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final (preferences, store, _) = await (
    SharedPreferences.getInstance(),
    _saveStore(),
    loadCardArt(),
  ).wait;
  final sounds = Sounds();
  // Silent until loaded, and for good if the phone refuses.
  sounds.load().ignore();
  runApp(PolashiApp(
    controller: AppController(
      preferences: preferences,
      store: store,
      keepAwake: (on) => WakelockPlus.toggle(enable: on),
      playSound: sounds.play,
    ),
  ));
}

/// Browsers have no files, so a game there can't be resumed.
Future<SaveStore?> _saveStore() async {
  if (kIsWeb) return null;
  final folder = await getApplicationSupportDirectory();
  return FileSaveStore(File('${folder.path}/hosted_game.json'));
}

Stream<LicenseEntry> _fontLicenses() async* {
  for (final (font, file) in [
    ('Rozha One', 'rozha-one'),
    ('Tiro Bangla', 'tiro-bangla'),
    ('Hind Siliguri', 'hind-siliguri'),
  ]) {
    yield LicenseEntryWithLineBreaks(
        [font], await rootBundle.loadString('assets/fonts/$file-OFL.txt'));
  }
}
