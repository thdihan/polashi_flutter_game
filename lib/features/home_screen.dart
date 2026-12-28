import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:polashi_engine/polashi_engine.dart';

import '../app/app_controller.dart';
import '../design/cards.dart';
import '../design/theme.dart';
import 'gallery_screen.dart';
import 'help_screen.dart';
import 'join_screen.dart';
import 'settings_screen.dart';
import '../l10n/l10n.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _name = TextEditingController();
  final _nameFocus = FocusNode();
  bool _nameMissing = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) _name.text = AppScope.of(context).name;
    _started = true;
  }

  @override
  void dispose() {
    _name.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  /// Saves the name, or asks for one and returns false.
  bool _hasName(AppController app) {
    final missing = _name.text.trim().isEmpty;
    setState(() => _nameMissing = missing);
    if (missing) {
      _nameFocus.requestFocus();
    } else {
      app.name = _name.text;
    }
    return !missing;
  }

  Future<void> _open(
      AppController app, Future<OpenProblem?> Function() start) async {
    if (!_hasName(app)) return;
    final messenger = ScaffoldMessenger.of(context);
    final t = context.t;
    final problem = await start();
    if (problem != null) {
      messenger.showSnackBar(SnackBar(
          content: Text(switch (problem) {
        OpenProblem.saveBroken => t.saveBroken,
        OpenProblem.cannotHost => t.cannotHost,
      })));
    }
  }

  Future<void> _host(AppController app) async {
    if (app.hasSavedGame) {
      final replace = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(context.t.replaceTitle),
          content: Text(context.t.replaceBody),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(context.t.keepIt)),
            FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(context.t.replace)),
          ],
        ),
      );
      if (replace != true || !mounted) return;
    }
    await _open(app, app.hostGame);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final lastGame = app.lastGame;
    // Browsers can't open a game to other phones.
    const canShare = !kIsWeb;
    return PolashiPage(
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                GestureDetector(
                  onLongPress: kDebugMode
                      ? () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                              builder: (_) => const GalleryScreen()))
                      : null,
                  child: const _CardFan(),
                ),
                const SizedBox(height: 12),
                Text(context.t.appName,
                    textAlign: TextAlign.center, style: Type.display(56)),
                Text(context.t.subtitle,
                    textAlign: TextAlign.center,
                    style: Type.body(17, color: Palette.muted)),
                const SizedBox(height: 28),
                TextField(
                  controller: _name,
                  focusNode: _nameFocus,
                  maxLength: 20,
                  textCapitalization: TextCapitalization.words,
                  style: Type.body(18),
                  onChanged: (_) {
                    if (_nameMissing) setState(() => _nameMissing = false);
                  },
                  decoration: InputDecoration(
                    labelText: context.t.yourName,
                    counterText: '',
                    errorText: _nameMissing ? context.t.nameNeeded : null,
                  ),
                ),
                const SizedBox(height: 16),
                if (canShare && app.hasSavedGame) ...[
                  FilledButton(
                      onPressed: () => _open(app, app.resumeHosting),
                      child: Text(context.t.resumeGame)),
                  const SizedBox(height: 12),
                ],
                if (canShare && lastGame != null) ...[
                  FilledButton(
                      onPressed: () {
                        if (_hasName(app)) app.join(lastGame);
                      },
                      child: Text(context.t.returnToSeat)),
                  const SizedBox(height: 12),
                ],
                if (canShare) ...[
                  Row(children: [
                    Expanded(
                      child: app.hasSavedGame || lastGame != null
                          ? OutlinedButton(
                              onPressed: () => _host(app),
                              child: Text(context.t.host))
                          : FilledButton(
                              onPressed: () => _host(app),
                              child: Text(context.t.host)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                          onPressed: () {
                            if (!_hasName(app)) return;
                            Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                    builder: (_) => const JoinScreen()));
                          },
                          child: Text(context.t.join)),
                    ),
                  ]),
                  const SizedBox(height: 8),
                ],
                TextButton(
                    onPressed: () => _open(app, app.practice),
                    child: Text(context.t.practice)),
                Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    TextButton.icon(
                        onPressed: () => HelpScreen.open(context),
                        icon: const Icon(Icons.help_outline, size: 20),
                        label: Text(context.t.howToPlay)),
                    TextButton.icon(
                        onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                                builder: (_) => const SettingsScreen())),
                        icon: const Icon(Icons.settings, size: 20),
                        label: Text(context.t.settings)),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CardFan extends StatelessWidget {
  const _CardFan();

  @override
  Widget build(BuildContext context) {
    Widget card(Widget child, double x, double angle) => Align(
          alignment: Alignment(x, 0.6),
          child: Transform.rotate(
              angle: angle, child: SizedBox(width: 130, child: child)),
        );
    return ExcludeSemantics(
      child: Center(
        child: SizedBox(
          width: 300,
          height: 210,
          child: Stack(children: [
            card(const RoleCard(Role.mirMadan), -0.95, -0.2),
            card(const RoleCard(Role.mirZafar), 0.95, 0.2),
            card(const CardBack(), 0, 0),
          ]),
        ),
      ),
    );
  }
}
