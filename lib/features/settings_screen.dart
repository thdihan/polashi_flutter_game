import 'package:flutter/material.dart';

import '../app/app_controller.dart';
import '../design/theme.dart';
import '../l10n/l10n.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final t = context.t;
    return PolashiPage(
      child: ListView(children: [
        const Align(
            alignment: AlignmentDirectional.centerStart, child: BackButton()),
        const SizedBox(height: 8),
        Text(t.settings, style: Type.display(36)),
        const SizedBox(height: 24),
        _Choices(
          title: t.language,
          value: app.language,
          // Each language in its own words, so anyone can find theirs.
          options: {null: t.languagePhone, 'en': 'English', 'bn': 'বাংলা'},
          onChanged: (value) => app.language = value,
        ),
        _Choices(
          title: t.sound,
          hint: t.soundHint,
          value: app.soundWhen,
          options: {
            SoundWhen.hosting: t.soundHosting,
            SoundWhen.always: t.soundAlways,
            SoundWhen.off: t.soundOff,
          },
          onChanged: (value) => app.soundWhen = value,
        ),
        MergeSemantics(
          child: Row(children: [
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.vibration, style: Type.body(18, strong: true)),
                    Text(t.vibrationHint,
                        style: Type.body(15, color: Palette.muted)),
                  ]),
            ),
            Switch(value: app.vibrates, onChanged: (on) => app.vibrates = on),
          ]),
        ),
        const SizedBox(height: 28),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
              onPressed: () =>
                  showLicensePage(context: context, applicationName: 'Polashi'),
              child: Text(t.licenses)),
        ),
      ]),
    );
  }
}

class _Choices<T> extends StatelessWidget {
  const _Choices({
    required this.title,
    this.hint,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String title;
  final String? hint;
  final T value;
  final Map<T, String> options;
  final void Function(T value) onChanged;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 28),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: Type.body(18, strong: true)),
          if (hint case final hint?)
            Text(hint, style: Type.body(15, color: Palette.muted)),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (final MapEntry(key: option, value: label) in options.entries)
              ChoiceChip(
                label: Text(label,
                    style: Type.body(16,
                        strong: true,
                        color:
                            option == value ? Palette.night : Palette.ivory)),
                selected: option == value,
                onSelected: (_) => onChanged(option),
              ),
          ]),
        ]),
      );
}
