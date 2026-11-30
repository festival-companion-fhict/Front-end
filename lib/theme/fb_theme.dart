import 'package:flutter/material.dart';

/// Kleuren van FestiBestie (de app zelf, vóórdat je een festival kiest).
/// Binnen een festival gebruikt de app de kleuren van dat festival (DQ = DEFQON.1).
class FB {
  FB._();

  static const nacht = Color(0xFF07060B); // achtergrond
  static const balk = Color(0xFF0E0C14); // festivalbalk links
  static const vak = Color(0xFF16131F); // invulvelden en kaartjes
  static const rand = Color(0xFF2E2840);
  static const pas = Color(0xFFF3F0FF); // de lichte kleur van de pas
  static const grijs = Color(0xFF8A84A3);

  // Neon-palet
  static const magenta = Color(0xFFFF00FF);
  static const blauw = Color(0xFF0024FF);
  static const cyaan = Color(0xFF00FFFF);
  static const lime = Color(0xFFC8FF33);
  static const roze = Color(0xFFFF0080);

  /// Het regenboog-streepje van de pas.
  static const holo = LinearGradient(colors: [magenta, cyaan, lime, roze]);
}

/// Maakt alles zwart-wit (voor festivals die nog op slot zitten).
const fbGrijs = ColorFilter.matrix(<double>[
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0, //
  0, 0, 0, 1, 0,
]);

/// Grote koppen in FestiBestie-stijl (Unbounded, extra dik).
TextStyle fbKop(
  double size, {
  Color color = Colors.white,
  double spacing = -0.5,
}) => TextStyle(
  fontFamily: 'Unbounded',
  fontSize: size,
  height: 1.1,
  letterSpacing: spacing,
  color: color,
);

/// Gewone tekst en knoppen in FestiBestie-stijl (Space Grotesk).
TextStyle fbTekst(
  double size, {
  Color color = Colors.white,
  bool dik = false,
  double spacing = 0,
  double height = 1.4,
}) => TextStyle(
  fontFamily: 'SpaceGrotesk',
  fontSize: size,
  fontWeight: dik ? FontWeight.w700 : FontWeight.w500,
  letterSpacing: spacing,
  height: height,
  color: color,
);

/// Donkere achtergrond met zachte neon-gloed (magenta linksonder, blauw rechtsboven).
class FbGloed extends StatelessWidget {
  const FbGloed({super.key, this.kleur1 = FB.magenta, this.kleur2 = FB.blauw});

  final Color kleur1;
  final Color kleur2;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      const ColoredBox(color: FB.nacht),
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(-0.9, 0.8),
            radius: 0.9,
            colors: [kleur1.withValues(alpha: 0.35), Colors.transparent],
          ),
        ),
      ),
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(1, -0.8),
            radius: 0.9,
            colors: [kleur2.withValues(alpha: 0.4), Colors.transparent],
          ),
        ),
      ),
    ],
  );
}
