import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:polashi_engine/polashi_engine.dart';

import 'theme.dart';
import '../l10n/l10n.dart';

const cardSize = Size(280, 392);

/// Tall enough to add the names a role is shown.
const secretCardSize = Size(280, 462);

extension RoleText on Role {
  String get english => switch (this) {
        Role.mirMadan => 'Mir Madan',
        Role.mohonlal => 'Mohonlal',
        Role.shirazuddoula => 'Shirazuddoula',
        Role.lutfunnesa => 'Lutfunnesa',
        Role.saintFrey => 'Saint Frey',
        Role.debusi => 'Debusi',
        Role.mirZafar => 'Mir Zafar',
        Role.ghoshetiBegum => 'Ghosheti Begum',
        Role.rayDurlov => 'Ray Durlov',
        Role.umichad => 'Umichad',
      };

  String get bangla => switch (this) {
        Role.mirMadan => 'মীর মদন',
        Role.mohonlal => 'মোহনলাল',
        Role.shirazuddoula => 'সিরাজউদ্দৌলা',
        Role.lutfunnesa => 'লুৎফুন্নেসা',
        Role.saintFrey => 'সাঁ ফ্রে',
        Role.debusi => 'দেবুসি',
        Role.mirZafar => 'মীর জাফর',
        Role.ghoshetiBegum => 'ঘসেটি বেগম',
        Role.rayDurlov => 'রায় দুর্লভ',
        Role.umichad => 'উমিচাঁদ',
      };

  /// The name in the player's language.
  String title(BuildContext context) =>
      context.t.localeName == 'bn' ? bangla : english;

  String ability(AppLocalizations t) => switch (this) {
        Role.mirMadan => t.abilityMirMadan,
        Role.mohonlal => t.abilityMohonlal,
        Role.mirZafar => t.abilityMirZafar,
        Role.ghoshetiBegum => t.abilityGhosheti,
        Role.rayDurlov => t.abilityRayDurlov,
        Role.umichad => t.abilityUmichad,
        _ => t.abilityLoyal,
      };

  String get _art => switch (this) {
        Role.mirMadan => 'mir_madan',
        Role.mohonlal => 'mohonlal',
        Role.shirazuddoula => 'shirazuddoula',
        Role.lutfunnesa => 'lutfunnesa',
        Role.saintFrey => 'saint_frey',
        Role.debusi => 'debusi',
        Role.mirZafar => 'mir_zafar',
        Role.ghoshetiBegum => 'ghosheti_begum',
        Role.rayDurlov => 'ray_durlov',
        Role.umichad => 'umichad',
      };
}

String _path(String name) => 'assets/cards/$name.svg';

/// Loads all the card art up front, so no card ever appears blank.
Future<void> loadCardArt() => Future.wait([
      for (final name in [
        for (final role in Role.values) role._art,
        for (final face in CardFace.values) face.name,
        'back', 'shield', 'dagger', //
      ])
        () {
          final loader = SvgAssetLoader(_path(name));
          return svg.cache
              .putIfAbsent(loader.cacheKey(null), () => loader.loadBytes(null));
        }(),
    ]);

/// The shield of the green team or the dagger of the red.
class TeamCrest extends StatelessWidget {
  const TeamCrest(this.team, {super.key, this.size = 34});

  final Team team;
  final double size;

  @override
  Widget build(BuildContext context) =>
      SvgPicture.asset(_path(team == Team.green ? 'shield' : 'dagger'),
          width: size, height: size, excludeFromSemantics: true);
}

/// Scales a card drawn at its full size to whatever room it gets.
class _Scaled extends StatelessWidget {
  const _Scaled({required this.size, required this.child});

  final Size size;
  final Widget child;

  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: size.aspectRatio,
        child: FittedBox(
          child: SizedBox.fromSize(
            size: size,
            // Card text scales with the card, not with the system setting.
            child: MediaQuery.withNoTextScaling(child: child),
          ),
        ),
      );
}

class _Frame extends StatelessWidget {
  const _Frame({
    required this.color,
    this.line = Palette.brass,
    required this.child,
  });

  final Color color;
  final Color line;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Palette.brass, width: 2),
        ),
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: line),
            ),
            child: Padding(padding: const EdgeInsets.all(7), child: child),
          ),
        ),
      );
}

/// What a role tells its player, in words.
typedef Secret = ({String label, String names});

/// Every role gets something here, so the shape of a card seen from across the
/// table doesn't tell plain roles from the ones with secrets.
Secret secretOf(PlayerView view, AppLocalizations t) {
  final knowledge = view.knowledge;
  if (knowledge == null) {
    return (label: t.knowsNothing, names: t.watchAndListen);
  }
  final names = [
    for (final p in view.players)
      if (knowledge.playerIds.contains(p.id)) p.name,
  ];
  return switch (knowledge.kind) {
    KnowledgeKind.mirMadanCandidates => (
        label: t.oneIsMadan,
        names: t.nameOr(names.first, names.last),
      ),
    KnowledgeKind.traitors => (
        label:
            view.role.team == Team.red ? t.fellowTraitors : t.theseAreTraitors,
        names: names.join(', '),
      ),
  };
}

class RoleCard extends StatelessWidget {
  const RoleCard(this.role, {super.key, this.secret});

  final Role role;

  /// Makes the card a [secretCardSize] one.
  final Secret? secret;

  @override
  Widget build(BuildContext context) {
    final green = role.team == Team.green;
    final bangla = context.t.localeName == 'bn';
    final secret = this.secret;
    return _Scaled(
      size: secret != null ? secretCardSize : cardSize,
      child: _Frame(
        color: green ? Palette.greenDeep : Palette.redDeep,
        child: Column(children: [
          SizedBox(
            height: 224,
            child: Stack(alignment: Alignment.topCenter, children: [
              SvgPicture.asset(_path(role._art),
                  width: 248, height: 210, excludeFromSemantics: true),
              Positioned(bottom: 0, child: TeamCrest(role.team)),
            ]),
          ),
          const SizedBox(height: 6),
          Text(bangla ? role.bangla : role.english,
              style: bangla
                  ? Type.bangla(29, color: Palette.ivory)
                  : Type.display(role.english.length < 14 ? 31 : 27)),
          ExcludeSemantics(
              child: Text(bangla ? role.english : role.bangla,
                  style: bangla
                      ? Type.display(18, color: Palette.brassLight)
                      : Type.bangla(20))),
          const SizedBox(height: 6),
          SizedBox(
            width: 200,
            child: Text(role.ability(context.t),
                textAlign: TextAlign.center, style: Type.body(16)),
          ),
          if (secret != null) ...[
            const Spacer(),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              decoration: BoxDecoration(
                color: Palette.night,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(children: [
                Text(secret.label,
                    style: Type.body(14, color: Palette.brassLight)),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(secret.names, style: Type.body(19, strong: true)),
                ),
              ]),
            ),
          ],
        ]),
      ),
    );
  }
}

class CardBack extends StatelessWidget {
  const CardBack({super.key, this.tall = false});

  /// Centres the card in the space of a [secretCardSize] one.
  final bool tall;

  @override
  Widget build(BuildContext context) => _Scaled(
        size: tall ? secretCardSize : cardSize,
        child: Center(
          child: SvgPicture.asset(_path('back'),
              width: cardSize.width,
              height: cardSize.height,
              excludeFromSemantics: true),
        ),
      );
}

enum CardFace {
  approve(Palette.ivory, Palette.night),
  reject(Color(0xFF2A2622), Palette.ivory),
  loyal(Palette.green, Palette.ivory),
  betray(Palette.red, Palette.ivory);

  const CardFace(this._ground, this._ink);

  String label(BuildContext context) => switch (this) {
        CardFace.approve => context.t.approve,
        CardFace.reject => context.t.reject,
        CardFace.loyal => context.t.loyal,
        CardFace.betray => context.t.betray,
      };

  final Color _ground;
  final Color _ink;
}

class ActionCard extends StatelessWidget {
  const ActionCard(this.face, {super.key});

  final CardFace face;

  @override
  Widget build(BuildContext context) => _Scaled(
        size: cardSize,
        child: _Frame(
          color: face._ground,
          line: face == CardFace.approve
              ? const Color(0xFF8A6726)
              : Palette.brass,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            SvgPicture.asset(_path(face.name),
                width: 250, height: 246, excludeFromSemantics: true),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(face.label(context),
                  style: Type.display(46, color: face._ink)),
            ),
            const SizedBox(height: 16),
          ]),
        ),
      );
}

/// A card turning over: [turn] goes from 0, face down, to 1, face up.
///
/// The face isn't built at all until it shows, so neither a screen reader nor
/// a glitch can give it away early.
class FlipCard extends StatelessWidget {
  const FlipCard({
    super.key,
    required this.turn,
    required this.front,
    this.back = const CardBack(),
  });

  final double turn;
  final Widget front;
  final Widget back;

  @override
  Widget build(BuildContext context) {
    final faceUp = turn > 0.5;
    if (MediaQuery.disableAnimationsOf(context)) return faceUp ? front : back;
    final angle = faceUp ? (turn - 1) * pi : turn * pi;
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.0012)
        ..rotateY(angle),
      child: faceUp ? front : back,
    );
  }
}

/// The player's secret card and the button that shows it while held.
class HoldToReveal extends StatefulWidget {
  const HoldToReveal({super.key, required this.view, this.onSeen});

  final PlayerView view;

  /// Called once the card has been fully turned.
  final VoidCallback? onSeen;

  @override
  State<HoldToReveal> createState() => _HoldToRevealState();
}

class _HoldToRevealState extends State<HoldToReveal>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
    reverseDuration: const Duration(milliseconds: 160),
  )..addStatusListener((status) {
      if (status == AnimationStatus.completed) widget.onSeen?.call();
      setState(() {});
    });

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _turn.dispose();
    super.dispose();
  }

  /// Hides the card from the app switcher and from anyone picking it up.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _turn.value = 0;
  }

  void _show() => _turn.forward();
  void _hide() => _turn.reverse();

  @override
  Widget build(BuildContext context) {
    final open = _turn.status.isForwardOrCompleted;
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => _show(),
      onPointerUp: (_) => _hide(),
      onPointerCancel: (_) => _hide(),
      child: Column(children: [
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: AnimatedBuilder(
                animation: _turn,
                builder: (context, _) => FlipCard(
                  turn: Curves.easeOutCubic.transform(_turn.value),
                  back: const CardBack(tall: true),
                  front: RoleCard(widget.view.role,
                      secret: secretOf(widget.view, context.t)),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Screen readers can't hold, so for them it switches.
        Semantics(
          button: true,
          label: open ? context.t.hideRole : context.t.showRole,
          onTap: open ? _hide : _show,
          excludeSemantics: true,
          child: Container(
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: open ? Palette.brass : Palette.night,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Palette.brass, width: 1.5),
            ),
            child: Text(open ? context.t.letGo : context.t.holdToLook,
                style: Type.body(18,
                    strong: true, color: open ? Palette.night : Palette.ivory)),
          ),
        ),
      ]),
    );
  }
}
