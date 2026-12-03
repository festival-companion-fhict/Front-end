import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/festivals.dart';
import '../data/taal.dart';
import '../theme/dq_theme.dart';
import '../theme/fb_theme.dart';
import '../widgets/festival_balk.dart';
import 'festival_start.dart';
import '../widgets/common.dart';

/// De landingspagina van een festival dat nog op slot zit:
/// je ziet de pagina wel, maar grijs en wazig, met een slotje erop.
class ComingSoonScreen extends StatefulWidget {
  const ComingSoonScreen({
    super.key,
    required this.festival,
    required this.onTerug,
  });

  final Festival festival;
  final VoidCallback onTerug;

  @override
  State<ComingSoonScreen> createState() => _ComingSoonScreenState();
}

class _ComingSoonScreenState extends State<ComingSoonScreen> {
  // Staat de melding onderin open? (Met het kruisje of omlaag vegen: weg)
  bool _meldingOpen = true;

  @override
  Widget build(BuildContext context) {
    final festival = widget.festival;
    final terugNaar = festivals.firstWhere((f) => f.open).naam;
    final pad = MediaQuery.paddingOf(context);
    return ColoredBox(
      color: FB.nacht,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Sneak peek: de startpagina van het festival, licht wazig
          IgnorePointer(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
              child: FestivalStijl.stijlen[festival.naam] != null
                  ? FestivalStart(
                      festival: festival,
                      stijl: FestivalStijl.stijlen[festival.naam]!,
                    )
                  : _Landing(festival: festival),
            ),
          ),
          // 2. Licht waas: je ziet de pagina goed, maar hij is nog niet 'aan'
          const ColoredBox(color: Color(0x3307060B)),
          // 4. De melding als FestiBestie-paneel onderin (niet wazig).
          // Weg? Dan een klein knopje om hem terug te halen.
          if (!_meldingOpen)
            Positioned(
              left: 0,
              right: 0,
              bottom: pad.bottom + 16,
              child: Center(
                child: Tap(
                  onTap: () => setState(() => _meldingOpen = true),
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xF707060B),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0x33FFFFFF)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(LucideIcons.clock, size: 13, color: FB.lime),
                        const SizedBox(width: 6),
                        Text(
                          'COMING SOON',
                          style: fbTekst(
                            10,
                            dik: true,
                            spacing: 2,
                            color: FB.lime,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          LucideIcons.chevronUp,
                          size: 14,
                          color: FB.grijs,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (_meldingOpen)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: GestureDetector(
                // Omlaag vegen = melding weg
                onVerticalDragEnd: (d) {
                  if ((d.primaryVelocity ?? 0) > 150) {
                    setState(() => _meldingOpen = false);
                  }
                },
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color(0xF707060B),
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                    boxShadow: [
                      BoxShadow(color: Color(0x99000000), blurRadius: 30),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Regenboogstreep van de pas
                      Container(
                        height: 4,
                        decoration: const BoxDecoration(gradient: FB.holo),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          20,
                          18,
                          20,
                          pad.bottom + 8,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                if (festival.logo != null) ...[
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.asset(
                                      festival.logo!,
                                      height: 46,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                ],
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(
                                            LucideIcons.clock,
                                            size: 12,
                                            color: FB.lime,
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            'COMING SOON',
                                            style: fbTekst(
                                              10,
                                              dik: true,
                                              spacing: 2,
                                              color: FB.lime,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          festival.naam,
                                          style: fbKop(20),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // Kruisje: melding weg
                                Tap(
                                  onTap: () =>
                                      setState(() => _meldingOpen = false),
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0x33FFFFFF),
                                      ),
                                    ),
                                    child: const Icon(
                                      LucideIcons.x,
                                      size: 16,
                                      color: FB.grijs,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              t(
                                'Dit festival komt binnenkort naar FestiBestie.',
                              ),
                              style: fbTekst(
                                13,
                                color: const Color(0xFFB9B3CC),
                              ),
                            ),
                            const SizedBox(height: 16),
                            const SizedBox(height: 6),
                            // Tweede knop: terug
                            Tap(
                              onTap: widget.onTerug,
                              child: SizedBox(
                                height: 44,
                                child: Center(
                                  child: Text(
                                    '${t('TERUG NAAR')} $terugNaar',
                                    style: fbTekst(
                                      12,
                                      dik: true,
                                      spacing: 2,
                                      color: FB.grijs,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// De huisstijl van elk festival: achtergrond, twee accentkleuren
/// en hoe rond de hoeken zijn (0 = hard en hoekig, 28 = zacht en rond).
class _Stijl {
  const _Stijl(this.achter, this.accent, this.tweede, this.rond);

  final Color achter;
  final Color accent;
  final Color tweede;
  final double rond;

  /// Hoekige festivals (hardstyle, metal) krijgen strepen, de rest bollen.
  bool get hard => rond < 10;

  static _Stijl van(Festival f) => switch (f.naam) {
    'QLIMAX' => const _Stijl(
      Color(0xFF0A0612),
      Color(0xFF8A2BE2),
      Color(0xFF1E90FF),
      4,
    ),
    'THUNDERDOME' => const _Stijl(
      Color(0xFF000000),
      Color(0xFFFFD400),
      Color(0xFFFF2A00),
      0,
    ),
    'MYSTERYLAND' => const _Stijl(
      Color(0xFF0E1A14),
      Color(0xFF3DDC84),
      Color(0xFFFF6FB5),
      24,
    ),
    'DECIBEL' => const _Stijl(
      Color(0xFF0B0B10),
      Color(0xFFE5002B),
      Color(0xFFFFFFFF),
      6,
    ),
    'PINKPOP' => const _Stijl(
      Color(0xFF1A0A14),
      Color(0xFFFF3D9A),
      Color(0xFFFFE600),
      20,
    ),
    'PAASPOP' => const _Stijl(
      Color(0xFF140A24),
      Color(0xFF7A2CFF),
      Color(0xFFFFB800),
      20,
    ),
    'DYNAMO METALFEST' => const _Stijl(
      Color(0xFF0A0A0A),
      Color(0xFFC8102E),
      Color(0xFF9A9A9A),
      0,
    ),
    'WISH OUTDOOR' => const _Stijl(
      Color(0xFF0D1A12),
      Color(0xFF2FA36B),
      Color(0xFFF2E6C9),
      28,
    ),
    'CONCERT AT SEA' => const _Stijl(
      Color(0xFF06223A),
      Color(0xFFFFB400),
      Color(0xFF2EC4F1),
      24,
    ),
    'KOZ FESTIVAL' => const _Stijl(
      Color(0xFF1A0E08),
      Color(0xFFE2462C),
      Color(0xFFFFD166),
      16,
    ),
    _ => _Stijl(const Color(0xFF100E16), f.kleur, Colors.white, 16),
  };
}

/// Zo ziet de startpagina van dit festival er straks uit: precies
/// dezelfde opbouw als het DEFQON.1-startscherm, alleen met de naam,
/// het logo en de kleuren van dit festival.
/// Wordt wazig getoond zolang het festival op slot zit.
class _Landing extends StatelessWidget {
  const _Landing({required this.festival});

  final Festival festival;

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final st = _Stijl.van(festival);
    final width = MediaQuery.sizeOf(context).width - FestivalBalk.breedte;
    final titleSize = (width * 0.18).clamp(58.0, 90.0);
    final title = bc(
      titleSize,
      italic: true,
      height: 0.82,
      spacing: -3,
      shadows: const [Shadow(offset: Offset(4, 4))],
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        // Beeld: festivalkleuren met het logo groot op de plek van de foto
        ColoredBox(color: st.achter),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -0.6),
              radius: 0.9,
              colors: [st.accent, st.achter],
            ),
          ),
        ),
        if (festival.logo != null)
          Align(
            alignment: const Alignment(0, -0.62),
            child: Opacity(
              opacity: 0.85,
              child: Image.asset(festival.logo!, height: 170),
            ),
          ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [const Color(0x33000000), st.achter],
              stops: const [0.05, 0.78],
            ),
          ),
        ),
        // Linksboven: naam van het festival
        Positioned(
          left: 17,
          top: 22 + pad.top,
          right: 17,
          child: Text(
            festival.naam,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: bc(27, spacing: -1.4, height: 0.9),
          ),
        ),
        Align(
          alignment: Alignment.bottomLeft,
          child: Padding(
            padding: EdgeInsets.fromLTRB(17, 24, 17, 34 + pad.bottom),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${festival.naam} · ${festival.plaats.toUpperCase()}',
                  style: inter(8, color: st.accent, spacing: 1.8),
                ),
                const SizedBox(height: 9),
                // De tekst die het festival zelf wil (nu nog een voorbeeld)
                Text('WELCOME', style: title),
                Text('TO', style: title),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: OutlineText(
                    festival.kort,
                    style: title.copyWith(shadows: []),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  t(
                    'Alles wat je vandaag nodig hebt. Live schema, drukte, routes, waarschuwingen en je crew.',
                  ),
                  style: inter(
                    11,
                    weight: FontWeight.w500,
                    color: const Color(0xFFAAAAAA),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 18),
                // Terrein open + temperatuur
                Container(
                  height: 65,
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFF555555)),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 10),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: st.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(child: Text(t('TERREIN OPEN'), style: bc(15))),
                      Container(width: 1, color: const Color(0xFF555555)),
                      const SizedBox(width: 10),
                      Icon(LucideIcons.cloudSun, size: 18, color: st.tweede),
                      const SizedBox(width: 7),
                      Expanded(child: Text('–°C', style: bc(15))),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // Extra knop
                Container(
                  height: 54,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: st.achter,
                    border: Border.all(color: st.accent),
                  ),
                  child: Row(
                    children: [
                      Text(
                        t('BEKIJK STAGES'),
                        style: inter(10, color: Colors.white),
                      ),
                      const Spacer(),
                      Icon(LucideIcons.arrowRight, color: st.accent),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // Naar het festival
                Container(
                  height: 54,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: st.accent,
                    boxShadow: [
                      BoxShadow(
                        color: Color.lerp(st.accent, Colors.black, 0.6)!,
                        offset: const Offset(8, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Text(
                        t('NAAR HET FESTIVAL'),
                        style: inter(10, color: Colors.white),
                      ),
                      const Spacer(),
                      const Icon(LucideIcons.arrowRight, color: Colors.white),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
