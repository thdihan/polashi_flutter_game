import 'package:flutter/material.dart';
import 'package:polashi_session/polashi_session.dart';

import '../app/app_controller.dart';
import '../design/theme.dart';
import 'scan_screen.dart';
import '../l10n/l10n.dart';

class JoinScreen extends StatefulWidget {
  const JoinScreen({super.key});

  @override
  State<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends State<JoinScreen> {
  final _code = TextEditingController();
  String? _problem;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _join() {
    final code = JoinCode.tryParse(_code.text);
    if (code == null) {
      setState(() => _problem = context.t.checkCode);
      return;
    }
    _enter(code);
  }

  Future<void> _scan() async {
    FocusScope.of(context).unfocus();
    final code = await Navigator.push(context,
        MaterialPageRoute<JoinCode>(builder: (_) => const ScanScreen()));
    if (code != null && mounted) _enter(code);
  }

  void _enter(JoinCode code) {
    final app = AppScope.of(context);
    Navigator.pop(context);
    app.join(code);
  }

  @override
  Widget build(BuildContext context) => PolashiPage(
        child: ListView(children: [
          const Align(alignment: Alignment.centerLeft, child: BackButton()),
          const SizedBox(height: 24),
          Text(context.t.joinTitle, style: Type.display(40)),
          const SizedBox(height: 8),
          Text(context.t.joinHint, style: Type.body(17, color: Palette.muted)),
          const SizedBox(height: 28),
          TextField(
            controller: _code,
            autocorrect: false,
            enableSuggestions: false,
            textCapitalization: TextCapitalization.characters,
            textAlign: TextAlign.center,
            style: Type.body(28, strong: true).copyWith(letterSpacing: 3),
            onChanged: (_) {
              if (_problem != null) setState(() => _problem = null);
            },
            onSubmitted: (_) => _join(),
            decoration: InputDecoration(
                hintText: 'K7QX2-MP9TA',
                hintStyle: Type.body(28, color: Palette.line)
                    .copyWith(letterSpacing: 3),
                errorText: _problem),
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: _join, child: Text(context.t.join)),
          const SizedBox(height: 12),
          OutlinedButton.icon(
              onPressed: _scan,
              icon: const Icon(Icons.qr_code_scanner),
              label: Text(context.t.scanCode)),
        ]),
      );
}
