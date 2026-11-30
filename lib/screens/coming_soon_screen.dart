import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/festivals.dart';
import '../data/taal.dart';
import '../theme/fb_theme.dart';
import '../widgets/common.dart';

/// De landingspagina van een festival dat nog op slot zit:
/// je ziet de pagina wel, maar grijs en wazig, met een slotje erop.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({
    super.key,
    required this.festival,
    required this.onTerug,
  });

  final Festival festival;
  final VoidCallback onTerug;

  @override
  Widget build(BuildContext context) {
    final terugNaar = festivals.firstWhere((f) => f.open).naam;
    return Stack(
      fit: StackFit.expand,
      children: [
        // 1. De landingspagina zelf, grijs gemaakt en wazig
        IgnorePointer(
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
            child: ColorFiltered(
              colorFilter: fbGrijs,
              child: _Landing(festival: festival),
            ),
          ),
        ),
        // 2. Donker waas zodat het slotje goed opvalt
        const ColoredBox(color: Color(0x66000000)),
        // 3. Slotje + uitleg + terugknop (niet wazig)
        SafeArea(
          left: false,
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0x33FFFFFF),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(
                      LucideIcons.lock,
                      size: 36,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'COMING SOON',
                    style: fbTekst(13, dik: true, spacing: 3),
                  ),
                  const SizedBox(height: 6),
                  // Logo van het festival (grijs) en daaronder de naam
                  if (festival.logo != null) ...[
                    ColorFiltered(
                      colorFilter: fbGrijs,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset(festival.logo!, height: 72),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(festival.naam, style: fbKop(30)),
                  ),
                  const SizedBox(height: 10),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 300),
                    child: Text(
                      t('Dit festival komt binnenkort naar FestiBestie.'),
                      textAlign: TextAlign.center,
                      style: fbTekst(14, color: const Color(0xFFD9D4EA)),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Tap(
                    onTap: onTerug,
                    child: Container(
                      height: 50,
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${t('TERUG NAAR')} $terugNaar',
                          style: fbTekst(14, dik: true, spacing: 2),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Zo ziet de landingspagina van het festival er straks uit
/// (zelfde opbouw als het DEFQON.1-startscherm).
class _Landing extends StatelessWidget {
  const _Landing({required this.festival});

  final Festival festival;

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    Widget blok(double hoogte, {Color kleur = const Color(0x22FFFFFF)}) =>
        Container(height: hoogte, color: kleur);
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('assets/festibestie/coming_soon.jpg', fit: BoxFit.cover),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x33000000), Color(0xFF0A0A0A)],
              stops: [0.1, 0.8],
            ),
          ),
        ),
        Positioned(
          left: 18,
          top: 22 + pad.top,
          child: Row(
            children: [
              if (festival.logo != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(festival.logo!, height: 40),
                ),
                const SizedBox(width: 10),
              ],
              Text(festival.naam, style: fbKop(20)),
            ],
          ),
        ),
        Positioned(
          left: 18,
          right: 18,
          bottom: 34 + pad.bottom,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${festival.naam} · ${festival.plaats.toUpperCase()}',
                style: fbTekst(11, dik: true, spacing: 2),
              ),
              const SizedBox(height: 10),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  'YOUR LIVE\nFESTIVAL\nCOMPANION',
                  style: fbKop(44, spacing: -1.5),
                ),
              ),
              const SizedBox(height: 16),
              blok(10),
              const SizedBox(height: 6),
              FractionallySizedBox(widthFactor: 0.7, child: blok(10)),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(child: blok(64)),
                  const SizedBox(width: 6),
                  Expanded(child: blok(64)),
                ],
              ),
              const SizedBox(height: 12),
              blok(54, kleur: const Color(0x33FFFFFF)),
              const SizedBox(height: 12),
              blok(54, kleur: Colors.white),
            ],
          ),
        ),
      ],
    );
  }
}
