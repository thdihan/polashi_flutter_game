import 'package:flutter/material.dart';

abstract final class Palette {
  static const night = Color(0xFF12100E);
  static const panel = Color(0xFF211D19);
  static const line = Color(0xFF4A4237);
  static const ivory = Color(0xFFF3E9D2);
  static const muted = Color(0xFFBDB19A);
  static const brass = Color(0xFFC9A24B);
  static const brassLight = Color(0xFFEBD59A);
  static const green = Color(0xFF1F6B4A);
  static const greenDeep = Color(0xFF174F38);
  static const greenBright = Color(0xFF6CC7A0);
  static const red = Color(0xFF8E1F2F);
  static const redDeep = Color(0xFF6B1522);
  static const redBright = Color(0xFFF08A94);
  static const indigo = Color(0xFF1E2350);
}

abstract final class Type {
  static TextStyle display(double size, {Color color = Palette.ivory}) =>
      TextStyle(
        fontFamily: 'Rozha One',
        // Rozha One has no Bangla letters.
        fontFamilyFallback: const ['Tiro Bangla'],
        fontSize: size,
        height: 1.1,
        color: color,
      );

  static TextStyle bangla(double size, {Color color = Palette.brassLight}) =>
      TextStyle(
        fontFamily: 'Tiro Bangla',
        fontSize: size,
        height: 1.4,
        color: color,
      );

  static TextStyle body(double size,
          {Color color = Palette.ivory, bool strong = false}) =>
      TextStyle(
        fontFamily: 'Hind Siliguri',
        fontSize: size,
        height: 1.35,
        fontWeight: strong ? FontWeight.w600 : FontWeight.w400,
        color: color,
      );
}

ThemeData polashiTheme() {
  const scheme = ColorScheme.dark(
    primary: Palette.brass,
    onPrimary: Palette.night,
    secondary: Palette.greenBright,
    surface: Palette.panel,
    onSurface: Palette.ivory,
    error: Palette.redBright,
    outline: Palette.line,
  );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
  const buttonSize = Size(64, 56);
  final buttonText = Type.body(18, strong: true);
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: Palette.night,
    fontFamily: 'Hind Siliguri',
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: buttonSize,
        shape: shape,
        textStyle: buttonText,
        disabledBackgroundColor: Palette.panel,
        disabledForegroundColor: Palette.muted,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: buttonSize,
        shape: shape,
        textStyle: buttonText,
        foregroundColor: Palette.ivory,
        side: const BorderSide(color: Palette.brass, width: 1.5),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        textStyle: Type.body(16, strong: true),
        foregroundColor: Palette.brassLight,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Palette.panel,
      labelStyle: Type.body(16, color: Palette.muted),
      hintStyle: Type.body(18, color: Palette.muted),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Palette.line, width: 1.5),
      ),
      errorStyle: Type.body(15, color: Palette.redBright),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Palette.redBright, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Palette.redBright, width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Palette.brass, width: 2),
      ),
    ),
    chipTheme: const ChipThemeData(
      backgroundColor: Palette.panel,
      selectedColor: Palette.brass,
      showCheckmark: false,
      side: BorderSide(color: Palette.line),
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Palette.panel,
      titleTextStyle: Type.display(26),
      contentTextStyle: Type.body(16),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Palette.ivory,
      contentTextStyle: Type.body(16, color: Palette.night, strong: true),
    ),
  );
}

/// [duration], or none when the player has asked for less motion.
Duration motion(BuildContext context, Duration duration) =>
    MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;

/// Keeps screens readable on tablets by holding them to a phone-like width.
class PolashiPage extends StatelessWidget {
  const PolashiPage({super.key, required this.child, this.padding = 20});

  final Widget child;
  final double padding;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: padding),
                child: child,
              ),
            ),
          ),
        ),
      );
}
