import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../design/theme.dart';
import '../features/home_screen.dart';
import '../features/session_screen.dart';
import '../l10n/l10n.dart';
import 'app_controller.dart';

class PolashiApp extends StatelessWidget {
  const PolashiApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) => AppScope(
        controller: controller,
        child: Builder(
            builder: (context) => MaterialApp(
                  title: 'Polashi',
                  debugShowCheckedModeBanner: false,
                  theme: polashiTheme(),
                  locale: switch (AppScope.of(context).language) {
                    final code? => Locale(code),
                    null => null,
                  },
                  supportedLocales: AppLocalizations.supportedLocales,
                  localizationsDelegates: const [
                    AppLocalizations.delegate,
                    ...GlobalMaterialLocalizations.delegates,
                  ],
                  // Larger text is welcome, up to where the table stops fitting.
                  builder: (context, child) =>
                      MediaQuery.withClampedTextScaling(
                          maxScaleFactor: 1.3, child: child!),
                  home: const _Root(),
                )),
      );
}

class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final session = AppScope.of(context).session;
    return AnimatedSwitcher(
      duration: motion(context, const Duration(milliseconds: 250)),
      child: session == null
          ? const HomeScreen()
          : SessionScreen(key: ObjectKey(session), session: session),
    );
  }
}
