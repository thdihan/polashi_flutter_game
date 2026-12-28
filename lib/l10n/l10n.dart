import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

extension Texts on BuildContext {
  /// The app's words in the player's language.
  AppLocalizations get t => AppLocalizations.of(this);
}
