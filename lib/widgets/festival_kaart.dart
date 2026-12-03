import 'package:flutter/material.dart';

import '../data/festival_data.dart';
import '../data/festivaltijd.dart';
import '../data/looproute.dart';
import '../data/squad_data.dart';
import '../data/taal.dart';
import '../theme/dq_theme.dart';
import 'common.dart';

/// ─────────────────────────────────────────────────────────────
///  FESTIVALKAART
///  Jouw kaart-afbeelding met aanklikbare stages en icoontjes.
///  Alle plekken staan in pixels van de afbeelding (1337 × 1176).
/// ─────────────────────────────────────────────────────────────

/// Een stage op de kaart.
class KaartStage {
  const KaartStage(
    this.naam,
    this.kleur,
    this.vak, {
    required this.nu,
    required this.straks,
    required this.drukte,
    required this.lopen,
  });

  final String naam; // bijv. 'RED STAGE'
  final Color kleur; // kleur van de stage
  final Rect vak; // waar de stage op de afbeelding ligt (x, y, breedte, hoogte)
  final String nu; // wie er nu speelt
  final String straks; // wie er daarna speelt
  final String drukte; // bijv. 'ZEER DRUK'
  final String lopen; // bijv. '2 MIN'
}

/// Een punt op de kaart: eten, water, wc of EHBO.
class KaartPunt {
  const KaartPunt(this.soort, this.plek, this.titel, this.info, this.lopen);

  final String soort; // 'ETEN', 'WATER', 'WC' of 'EHBO'
  final Offset plek; // midden van het icoontje (x, y)
  final String titel;
  final String info;
  final String lopen;
}

// ── STAGES ── (pas hier de namen, artiesten en plekken aan)
const kaartStages = <KaartStage>[
  KaartStage(
    'BLUE STAGE',
    DQ.blue,
    Rect.fromLTWH(667, 360, 113, 46),
    nu: 'REBELION',
    straks: 'D-STURB · 19:00',
    drukte: 'DRUK',
    lopen: '6 MIN',
  ),
  KaartStage(
    'UV STAGE',
    Color(0xFFB57BFF),
    Rect.fromLTWH(788, 360, 78, 46),
    nu: 'KELTEK',
    straks: 'NEOPHYTE · 19:30',
    drukte: 'RUSTIG',
    lopen: '5 MIN',
  ),
  KaartStage(
    'PURPLE STAGE',
    Color(0xFF9B5CFF),
    Rect.fromLTWH(936, 413, 81, 44),
    nu: 'DJ THERA',
    straks: 'MUZZA · 20:00',
    drukte: 'RUSTIG',
    lopen: '3 MIN',
  ),
  KaartStage(
    'MAGENTA STAGE',
    Color(0xFFFF1FA8),
    Rect.fromLTWH(686, 452, 124, 46),
    nu: 'SOUND RUSH',
    straks: 'ATMOZFEARS · 19:30',
    drukte: 'DRUK',
    lopen: '5 MIN',
  ),
  KaartStage(
    'YELLOW STAGE',
    DQ.yellow,
    Rect.fromLTWH(845, 518, 63, 66),
    nu: 'ADARO',
    straks: 'B-FRONT · 19:00',
    drukte: 'GEMIDDELD',
    lopen: '2 MIN',
  ),
  KaartStage(
    'RED STAGE',
    DQ.red,
    Rect.fromLTWH(938, 466, 174, 148),
    nu: 'POWER HOUR',
    straks: 'SUB ZERO PROJECT · 19:10',
    drukte: 'ZEER DRUK',
    lopen: '1 MIN',
  ),
  KaartStage(
    'GOLD STAGE',
    Color(0xFFF7C97A),
    Rect.fromLTWH(728, 555, 63, 46),
    nu: 'THE DARKRAVER',
    straks: 'ANGERFIST · 20:00',
    drukte: 'DRUK',
    lopen: '4 MIN',
  ),
  KaartStage(
    'GREEN STAGE',
    Color(0xFF22E02B),
    Rect.fromLTWH(825, 605, 58, 71),
    nu: 'RAN-D',
    straks: 'ACTIVATOR · 19:30',
    drukte: 'GEMIDDELD',
    lopen: '2 MIN',
  ),
  KaartStage(
    'SILVER STAGE',
    Color(0xFFD6D6D6),
    Rect.fromLTWH(702, 650, 66, 40),
    nu: 'DEEP DIVE',
    straks: 'MYSTERY ACT · 21:00',
    drukte: 'RUSTIG',
    lopen: '4 MIN',
  ),
  KaartStage(
    'THEATRE',
    Colors.white,
    Rect.fromLTWH(710, 698, 57, 36),
    nu: 'COMEDY SHOW',
    straks: 'LIVE BAND · 20:00',
    drukte: 'RUSTIG',
    lopen: '5 MIN',
  ),
  KaartStage(
    'BLACK STAGE',
    Color(0xFF888888),
    Rect.fromLTWH(778, 707, 104, 70),
    nu: 'DR. PEACOCK',
    straks: 'SEFA · 20:00',
    drukte: 'DRUK',
    lopen: '3 MIN',
  ),
];

// ── ETEN, WATER, WC, EHBO ── (pas hier de plekken en teksten aan)
const kaartPunten = <KaartPunt>[
  KaartPunt(
    'ETEN',
    Offset(850, 466),
    'FOOD COURT NOORD',
    'Burgers, friet, vega bowls. Open tot 01:00.',
    '3 MIN',
  ),
  KaartPunt(
    'ETEN',
    Offset(760, 630),
    'FOOD COURT GOLD',
    'Pizza, noodles en snacks. Open tot 01:00.',
    '4 MIN',
  ),
  KaartPunt(
    'ETEN',
    Offset(855, 690),
    'FOOD TRUCKS',
    'Tacos, wraps en desserts. Open tot 00:00.',
    '3 MIN',
  ),
  KaartPunt(
    'DRINKEN',
    Offset(735, 425),
    'BAR BLUE',
    'Bier, frisdrank en mixdrankjes. Betalen met munten.',
    '6 MIN',
  ),
  KaartPunt(
    'DRINKEN',
    Offset(1160, 560),
    'BAR RED',
    'Bier, frisdrank en mixdrankjes. Betalen met munten.',
    '1 MIN',
  ),
  KaartPunt(
    'DRINKEN',
    Offset(690, 760),
    'BAR THEATRE',
    'Bier, frisdrank en mixdrankjes. Betalen met munten.',
    '5 MIN',
  ),
  KaartPunt(
    'WATER',
    Offset(892, 485),
    'WATERPUNT RED',
    'Gratis water. Neem je eigen flesje mee.',
    '2 MIN',
  ),
  KaartPunt(
    'WATER',
    Offset(718, 600),
    'WATERPUNT GOLD',
    'Gratis water. Neem je eigen flesje mee.',
    '4 MIN',
  ),
  KaartPunt(
    'WATER',
    Offset(1060, 395),
    'WATERPUNT PURPLE',
    'Gratis water. Neem je eigen flesje mee.',
    '3 MIN',
  ),
  KaartPunt(
    'WC',
    Offset(690, 525),
    'TOILETTEN MAGENTA',
    'Wachttijd ongeveer 5 minuten.',
    '5 MIN',
  ),
  KaartPunt(
    'WC',
    Offset(805, 592),
    'TOILETTEN YELLOW',
    'Wachttijd ongeveer 8 minuten.',
    '2 MIN',
  ),
  KaartPunt(
    'WC',
    Offset(1110, 472),
    'TOILETTEN RED',
    'Wachttijd ongeveer 10 minuten.',
    '1 MIN',
  ),
  KaartPunt(
    'EHBO',
    Offset(655, 470),
    'EHBO-POST WEST',
    'Altijd open. Bij nood: gebruik de SOS-knop.',
    '6 MIN',
  ),
  KaartPunt(
    'EHBO',
    Offset(1125, 620),
    'EHBO-POST RED',
    'Altijd open. Bij nood: gebruik de SOS-knop.',
    '1 MIN',
  ),
];

/// De kleur van een stage, bijv. stageKleur('RED STAGE') → rood.
Color stageKleur(String naam) {
  for (final s in kaartStages) {
    if (s.naam == naam) return s.kleur;
  }
  // Stages die (nog) niet op de kaart staan
  return switch (naam) {
    'STAMPKROEG' => DQ.orange,
    'WHITE STAGE' => Colors.white,
    'INDIGO STAGE' => const Color(0xFF4B3BFF),
    'BROWN STAGE' => const Color(0xFF9A6A3A),
    _ => DQ.muted,
  };
}

/// Staat deze stage op de kaart? (Zo niet, dan kan ROUTE niet.)
bool opKaart(String naam) => kaartStages.any((s) => s.naam == naam);

/// Bij welke stage sta je? De stage die het dichtst bij [plek] ligt.
/// Geen locatie? Dan RED STAGE.
String stageBij(Offset? plek) {
  if (plek == null) return 'RED STAGE';
  return kaartStages
      .reduce(
        (a, b) =>
            (a.vak.center - plek).distance <= (b.vak.center - plek).distance
            ? a
            : b,
      )
      .naam;
}

/// Het dichtstbijzijnde punt van een soort (bijv. 'WATER') vanaf [plek].
KaartPunt? dichtstbijzijnde(String soort, Offset plek) {
  KaartPunt? beste;
  for (final p in kaartPunten.where((p) => p.soort == soort)) {
    if (beste == null ||
        (p.plek - plek).distance < (beste.plek - plek).distance) {
      beste = p;
    }
  }
  return beste;
}

/// Kleur en pictogram per soort punt.
const puntStijl = {
  'ETEN': (DQ.yellow, 'Eten', 'ETEN'),
  'DRINKEN': (DQ.orange, 'Drinken', 'BAR'),
  'WATER': (DQ.cyan, 'Waterpunt', 'WATERPUNT'),
  'WC': (DQ.lime, 'Wc', 'TOILET'),
  'EHBO': (DQ.fuchsia, 'EHBO', 'EHBO'),
};

/// Alle filterknoppen van de kaart (standaard staan ze allemaal aan).
const alleKaartFilters = {
  'STAGES',
  'FOOD',
  'WATER',
  'WC',
  'DRUKTE',
  'VRIENDEN',
};

class FestivalKaart extends StatelessWidget {
  const FestivalKaart({
    super.key,
    this.filters = alleKaartFilters,
    this.selected = '',
    this.onSelect,
    this.userMapPoint,
    this.route,
    this.onRoute,
  });

  final LoopRoute? route; // looproute over de paden (of null)
  /// ROUTE-knop in het info-scherm: naam en plek van het doel.
  final void Function(String naam, Offset plek)? onRoute;

  /// Welke categorieën aan staan (elke knop zet zijn eigen categorie aan/uit).
  final Set<String> filters;
  final String selected; // welke stage geselecteerd is
  final ValueChanged<String>? onSelect;
  final Offset? userMapPoint;

  static const _afbeelding = 'assets/images/Festival kaart naam.png';
  static const _imgW = 1337.0;
  static const _imgH = 1176.0;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: _imgW / _imgH,
      child: LayoutBuilder(
        builder: (context, box) {
          final sx = box.maxWidth / _imgW;
          final sy = box.maxHeight / _imgH;

          return Stack(
            children: [
              Positioned.fill(
                child: Image.asset(_afbeelding, fit: BoxFit.fill),
              ),

              // Looproute over de paden
              if (route case final r?)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(painter: _RoutePainter(r, sx, sy)),
                  ),
                ),

              // Stages: onzichtbare knoppen boven elke stage (STAGES aan)
              for (final s
                  in filters.contains('STAGES')
                      ? kaartStages
                      : const <KaartStage>[])
                Positioned(
                  left: s.vak.left * sx,
                  top: s.vak.top * sy,
                  width: s.vak.width * sx,
                  height: s.vak.height * sy,
                  child: Tap(
                    onTap: () {
                      onSelect?.call(s.naam);
                      toonStageInfo(
                        context,
                        s,
                        lopen: _afstand(s.vak.center),
                        onRoute: onRoute,
                      );
                    },
                    // Onzichtbaar vlak (geen witte rand meer)
                    child: const SizedBox.expand(),
                  ),
                ),

              // DRUKTE aan: per stage een labeltje met hoe druk het is
              // (met tekst, dus ook duidelijk als je kleurenblind bent)
              if (filters.contains('DRUKTE'))
                for (final s in kaartStages)
                  Positioned(
                    left: s.vak.left * sx,
                    top: s.vak.top * sy - 6,
                    child: IgnorePointer(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        color: _drukteKleur(s.drukte),
                        // Klein, want de kaart is klein (zoom in om te lezen)
                        child: Text(
                          t(s.drukte),
                          style: const TextStyle(
                            fontFamily: 'Bebas',
                            fontSize: 6,
                            height: 1.2,
                            color: DQ.dark,
                          ),
                        ),
                      ),
                    ),
                  ),

              // Eten, water, wc, EHBO
              for (final p in kaartPunten.where(_zichtbaar))
                Positioned(
                  left: p.plek.dx * sx - 6,
                  top: p.plek.dy * sy - 6,
                  child: Opacity(
                    opacity: 1,
                    child: Tap(
                      onTap: () => toonPuntInfo(
                        context,
                        p,
                        lopen: _afstand(p.plek),
                        onRoute: onRoute,
                      ),
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: puntStijl[p.soort]!.$1,
                          border: Border.all(color: DQ.dark, width: 0.8),
                        ),
                        child: Picto(
                          puntStijl[p.soort]!.$2,
                          size: 8,
                          color: DQ.dark,
                        ),
                      ),
                    ),
                  ),
                ),

              // Vrienden uit je squad (bij 'alles' en bij VRIENDEN).
              // Ververst vanzelf als je squad verandert.
              if (filters.contains('VRIENDEN'))
                Positioned.fill(
                  child: ValueListenableBuilder<int>(
                    valueListenable: Squad.versie,
                    builder: (_, _, _) => Stack(
                      children: [
                        for (final (i, lid) in Squad.leden.indexed)
                          if (vriendOpKaart(lid) case final plek?)
                            // Een beetje uit elkaar, zodat ze niet overlappen
                            _crew(
                              (plek.dx + (i % 3 - 1) * 14) * sx,
                              (plek.dy + 12) * sy,
                              lid.initials,
                              lid.color,
                            ),
                      ],
                    ),
                  ),
                ),

              if (userMapPoint case final point?)
                Positioned(
                  left: point.dx * sx - 7,
                  top: point.dy * sy - 7,
                  child: Container(
                    key: const ValueKey('user-location-marker'),
                    width: 14,
                    height: 14,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Color(0x55FF2134),
                      shape: BoxShape.circle,
                    ),
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: DQ.red,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  /// Welke punten zie je? EHBO altijd (veiligheid), de rest per knop.
  bool _zichtbaar(KaartPunt p) => switch (p.soort) {
    'ETEN' => filters.contains('FOOD'),
    'WATER' => filters.contains('WATER'),
    'WC' => filters.contains('WC'),
    _ => true,
  };

  Color _drukteKleur(String drukte) => switch (drukte) {
    'ZEER DRUK' => DQ.red,
    'DRUK' => DQ.orange,
    _ => DQ.lime,
  };

  /// Echte afstand over de paden vanaf jouw locatie, bijv. '420 M · 6 MIN'.
  /// Zonder locatie: null (dan zie je de vaste looptijd).
  String? _afstand(Offset naar) {
    final ik = userMapPoint;
    if (ik == null) return null;
    final r = Looproute.bereken(ik, naar);
    if (r == null) return null;
    return '${r.afstandTekst} · ${r.minuten} MIN';
  }

  Widget _crew(double x, double y, String letters, Color kleur) => Positioned(
    left: x - 6,
    top: y - 6,
    child: Container(
      width: 12,
      height: 12,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: kleur,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1),
      ),
      child: Text(letters, style: inter(4, color: DQ.dark)),
    ),
  );
}

/// Waar staat deze vriend op de kaart (in pixels van de kaart)?
/// Nu: bij de plek uit [CrewMember.kaartPlek] (een stage of een punt).
/// LATER (database): als de vriend een echte locatie heeft, gebruik dan
/// latLonNaarKaart(lat, lon) uit map_coordinates.dart.
Offset? vriendOpKaart(CrewMember lid) {
  final naam = lid.kaartPlek;
  if (naam.isEmpty) return null; // verborgen
  for (final s in kaartStages) {
    if (s.naam == naam) return s.vak.center;
  }
  for (final p in kaartPunten) {
    if (p.titel == naam) return p.plek;
  }
  return null;
}

// ─────────────────────────────────────────────────────────────
//  INFO-SCHERMEN die omhoog schuiven
// ─────────────────────────────────────────────────────────────

void toonStageInfo(
  BuildContext context,
  KaartStage s, {
  String? lopen,
  void Function(String naam, Offset plek)? onRoute,
}) {
  // Wie speelt er nu en daarna op deze stage? Uit de echte line-up.
  // (Is de line-up er niet, dan de vaste tekst uit kaartStages.)
  final vandaag = lineup
      .where((a) => a.kaartNaam == s.naam && a.dag == FestivalTijd.vandaag)
      .toList();
  final live = vandaag.where(FestivalTijd.isLive).firstOrNull;
  final straks = vandaag
      .where((a) => FestivalTijd.status(a) == ActStatus.straks)
      .firstOrNull;
  final heeftLineup = lineup.isNotEmpty;
  _toonInfo(
    context,
    kleur: s.kleur,
    kicker: t('STAGE'),
    titel: s.naam,
    blokken: [
      (t('LIVE NU'), heeftLineup ? (live?.artist ?? '–') : s.nu),
      (
        t('DAARNA'),
        heeftLineup
            ? (straks == null ? '–' : '${straks.artist} · ${straks.time}')
            : s.straks,
      ),
    ],
    regels: [
      ('Menigde', t('DRUKTE'), t(s.drukte)),
      // Looptijd alleen met je echte locatie (anders klopt hij nooit)
      ('Navigatie', t('LOPEN'), lopen ?? t('ZET JE LOCATIE AAN')),
    ],
    onRoute: onRoute == null ? null : () => onRoute(s.naam, s.vak.center),
  );
}

void toonPuntInfo(
  BuildContext context,
  KaartPunt p, {
  String? lopen,
  void Function(String naam, Offset plek)? onRoute,
}) {
  final stijl = puntStijl[p.soort]!;
  _toonInfo(
    context,
    kleur: stijl.$1,
    kicker: stijl.$3,
    titel: p.titel,
    tekst: p.info,
    regels: [
      // Looptijd alleen met je echte locatie (anders klopt hij nooit)
      ('Navigatie', t('LOPEN'), lopen ?? t('ZET JE LOCATIE AAN')),
    ],
    onRoute: onRoute == null ? null : () => onRoute(p.titel, p.plek),
  );
}

void _toonInfo(
  BuildContext context, {
  required Color kleur,
  required String kicker,
  required String titel,
  String? tekst,
  List<(String, String)> blokken = const [],
  List<(String, String, String)> regels = const [],
  VoidCallback? onRoute, // null = geen ROUTE-knop
}) {
  // Tekst op de gekleurde knop: donker op lichte kleuren, wit op donkere
  final knopTekst = kleur.computeLuminance() > 0.4 ? DQ.dark : Colors.white;
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: DQ.dark,
    shape: const RoundedRectangleBorder(),
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 6, color: kleur),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(kicker, style: inter(9, color: kleur, spacing: 2)),
                const SizedBox(height: 6),
                Text(
                  titel,
                  style: bc(
                    40,
                    height: 0.9,
                    spacing: -1.2,
                    color: Colors.white,
                  ),
                ),
                if (tekst != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    tekst,
                    style: inter(
                      11,
                      weight: FontWeight.w500,
                      height: 1.5,
                      color: const Color(0xFFAAAAAA),
                    ),
                  ),
                ],
                if (blokken.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      for (final (i, (label, waarde)) in blokken.indexed) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              border: Border.all(color: DQ.line),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  label,
                                  style: inter(
                                    7,
                                    spacing: 1.2,
                                    color: i == 0 ? kleur : DQ.muted,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  waarde,
                                  style: bc(18, color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                for (final (picto, label, waarde) in regels)
                  Container(
                    height: 44,
                    decoration: const BoxDecoration(
                      border: Border(bottom: BorderSide(color: DQ.line)),
                    ),
                    child: Row(
                      children: [
                        Picto(picto, size: 16),
                        const SizedBox(width: 10),
                        Text(
                          label,
                          style: inter(8, spacing: 1, color: DQ.muted),
                        ),
                        const Spacer(),
                        Text(waarde, style: bc(16, color: Colors.white)),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    // ROUTE: info dicht en de route op de kaart
                    if (onRoute != null) ...[
                      Expanded(
                        child: Tap(
                          onTap: () {
                            Navigator.of(context).pop();
                            onRoute();
                          },
                          child: Container(
                            height: 50,
                            color: kleur,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Picto('Navigatie', size: 16, color: knopTekst),
                                const SizedBox(width: 8),
                                Text(
                                  t('ROUTE'),
                                  style: inter(10, color: knopTekst),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: Tap(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          height: 50,
                          alignment: Alignment.center,
                          // Met ROUTE ernaast is SLUITEN de rustige knop
                          decoration: BoxDecoration(
                            color: onRoute == null ? kleur : DQ.dark,
                            border: Border.all(
                              color: onRoute == null ? kleur : DQ.line2,
                            ),
                          ),
                          child: Text(
                            t('SLUITEN'),
                            style: inter(
                              10,
                              color: onRoute == null ? knopTekst : Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Tekent de looproute: een witte lijn met rode rand en een stip bij het doel.
class _RoutePainter extends CustomPainter {
  const _RoutePainter(this.route, this.sx, this.sy);

  final LoopRoute route;
  final double sx;
  final double sy;

  @override
  void paint(Canvas canvas, Size size) {
    final punten = [for (final p in route.punten) Offset(p.dx * sx, p.dy * sy)];
    if (punten.length < 2) return;
    final lijn = Path()..moveTo(punten.first.dx, punten.first.dy);
    for (final p in punten.skip(1)) {
      lijn.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      lijn,
      Paint()
        ..color = DQ.red
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      lijn,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    // Doel
    canvas.drawCircle(punten.last, 5, Paint()..color = Colors.white);
    canvas.drawCircle(punten.last, 3, Paint()..color = DQ.red);
  }

  @override
  bool shouldRepaint(_RoutePainter old) =>
      old.route != route || old.sx != sx || old.sy != sy;
}
