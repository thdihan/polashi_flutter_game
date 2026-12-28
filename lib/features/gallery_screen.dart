import 'package:flutter/material.dart';
import 'package:polashi_engine/polashi_engine.dart';

import '../design/cards.dart';
import '../design/theme.dart';

/// Every card in one place, for checking the art. Debug builds only: long
/// press the cards on the home screen.
class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar:
            AppBar(backgroundColor: Palette.night, title: const Text('Cards')),
        body: GridView.extent(
          padding: const EdgeInsets.all(16),
          maxCrossAxisExtent: 240,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: cardSize.aspectRatio,
          children: [
            for (final role in Role.values) _Turnable(RoleCard(role)),
            for (final face in CardFace.values) _Turnable(ActionCard(face)),
          ],
        ),
      );
}

class _Turnable extends StatefulWidget {
  const _Turnable(this.front);

  final Widget front;

  @override
  State<_Turnable> createState() => _TurnableState();
}

class _TurnableState extends State<_Turnable> {
  bool _up = true;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () => setState(() => _up = !_up),
        child: TweenAnimationBuilder(
          tween: Tween(end: _up ? 1.0 : 0.0),
          duration: const Duration(milliseconds: 450),
          builder: (context, turn, _) =>
              FlipCard(turn: turn, front: widget.front),
        ),
      );
}
