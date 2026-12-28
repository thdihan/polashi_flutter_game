import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:polashi_session/polashi_session.dart' show ClientStatus;

import 'theme.dart';
import '../l10n/l10n.dart';

/// [number] in the digits of the player's language.
String numberText(BuildContext context, int number) =>
    NumberFormat.decimalPattern(context.t.localeName).format(number);

/// A player's initial on a colour that stays theirs all game.
class Avatar extends StatelessWidget {
  const Avatar({
    super.key,
    required this.id,
    required this.name,
    this.size = 48,
    this.dim = false,
  });

  final String id;
  final String name;
  final double size;
  final bool dim;

  /// No red or green, which mean teams.
  static const _colors = [
    Color(0xFF2C5590),
    Color(0xFF7D4A8C),
    Color(0xFF9A5B1E),
    Color(0xFF2B6C78),
    Color(0xFF6B5B4B),
    Color(0xFF4B4E9C),
    Color(0xFF8A4A6B),
    Color(0xFF6E6420),
    Color(0xFF3F6078),
    Color(0xFF5D4A7A),
  ];

  @override
  Widget build(BuildContext context) {
    final number = int.tryParse(id.replaceAll(RegExp(r'\D'), '')) ?? 0;
    return ExcludeSemantics(
      child: Opacity(
        opacity: dim ? 0.4 : 1,
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _colors[number % _colors.length],
          ),
          child: Text(name.characters.first.toUpperCase(),
              textScaler: TextScaler.noScaling,
              style: Type.body(size * 0.46, strong: true)),
        ),
      ),
    );
  }
}

/// The current leader's crown.
class Crown extends StatelessWidget {
  const Crown({super.key, this.width = 26});

  final double width;

  @override
  Widget build(BuildContext context) => CustomPaint(
      size: Size(width, width * 0.72), painter: const _CrownPainter());
}

class _CrownPainter extends CustomPainter {
  const _CrownPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final crown = Path()
      ..moveTo(0, h * 0.2)
      ..lineTo(w * 0.27, h * 0.55)
      ..lineTo(w * 0.5, 0)
      ..lineTo(w * 0.73, h * 0.55)
      ..lineTo(w, h * 0.2)
      ..lineTo(w * 0.88, h)
      ..lineTo(w * 0.12, h)
      ..close();
    canvas
      ..drawPath(
          crown,
          Paint()
            ..color = Palette.night
            ..style = PaintingStyle.stroke
            ..strokeJoin = StrokeJoin.round
            ..strokeWidth = 4)
      ..drawPath(crown, Paint()..color = Palette.brass)
      ..drawRect(Rect.fromLTRB(w * 0.12, h * 0.82, w * 0.88, h),
          Paint()..color = Palette.brassLight);
  }

  @override
  bool shouldRepaint(_CrownPainter old) => false;
}

/// Appears while the phone is trying to get back to the host.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner(this.status, {super.key});

  final ClientStatus status;

  @override
  Widget build(BuildContext context) => AnimatedSize(
        duration: motion(context, const Duration(milliseconds: 200)),
        child: status != ClientStatus.reconnecting
            ? const SizedBox(width: double.infinity)
            : Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Palette.ivory,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(context.t.reconnecting,
                    textAlign: TextAlign.center,
                    style: Type.body(16, color: Palette.night, strong: true)),
              ),
      );
}

/// Slides [child] in once, from [from] measured in its own size.
class Arrive extends StatelessWidget {
  const Arrive({
    super.key,
    required this.from,
    required this.duration,
    required this.child,
  });

  final Offset from;
  final Duration duration;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
        tween: Tween(begin: from, end: Offset.zero),
        duration: motion(context, duration),
        curve: Curves.easeOutCubic,
        builder: (context, offset, child) =>
            FractionalTranslation(translation: offset, child: child),
        child: child,
      );
}
