import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/festivals.dart';
import '../data/taal.dart';

/// Hoe de startpagina van één festival eruitziet.
/// Elk festival vult dit zelf in: kleuren, lettertype, teksten en beeld.
class FestivalStijl {
  const FestivalStijl({
    required this.hero,
    required this.achter,
    required this.kaart,
    required this.inkt,
    required this.accent,
    required this.knopInkt,
    required this.schaduw,
    required this.kopFont,
    required this.rond,
    required this.datum,
    required this.maand,
    required this.kicker,
    required this.titel,
    required this.locatieLabel,
    required this.locatie,
    required this.dagen,
    required this.enterKlein,
    required this.enter,
    this.kopSchaal = 1,
    this.knopRond,
    this.kaartSchaduw,
    this.datumAchter = Colors.black,
    this.datumInkt = Colors.white,
    this.balk = Colors.black,
  });

  final Color? kaartSchaduw; // harde schaduw onder de kaart (anders accent)
  final Color datumAchter;
  final Color datumInkt;
  final Color balk; // kleur van de balk bovenin

  final String hero; // beeld bovenin
  final Color achter; // achtergrond van de pagina
  final Color kaart; // achtergrond van de kaart
  final Color inkt; // tekstkleur op de kaart
  final Color accent; // knop en details
  final Color knopInkt; // tekst op de knop
  final Color schaduw; // harde schaduw onder de knop
  final String kopFont; // lettertype van de grote koppen
  final double rond; // ronde hoeken (0 = hoekig)
  final double? knopRond;
  final double kopSchaal;
  final String datum; // bijv. '18 · 19 · 20'
  final String maand; // bijv. 'JUNI 2027'
  final String kicker;
  final String titel;
  final String locatieLabel;
  final String locatie;
  final List<(String, String)> dagen; // (dag, headliner)
  final String enterKlein;
  final String enter;

  TextStyle kop(double size, Color kleur) => TextStyle(
    fontFamily: kopFont,
    fontSize: size * kopSchaal,
    fontWeight: FontWeight.w900,
    height: 0.92,
    color: kleur,
  );

  static const stijlen = <String, FestivalStijl>{
    'PINKPOP': FestivalStijl(
      hero: 'assets/festivals/hero_pinkpop.jpg',
      achter: Color(0xFFE6E3DE),
      kaart: Color(0xFFF6F4F1),
      inkt: Color(0xFF1E1F24),
      accent: Color(0xFFEE8FF0),
      knopInkt: Color(0xFF1E1F24),
      schaduw: Color(0xFF1E1F24),
      kopFont: 'Unbounded',
      kopSchaal: 0.82,
      rond: 4,
      knopRond: 30,
      datum: '18 · 19 · 20',
      maand: 'JUNI 2027',
      kicker: 'SEE YOU AT PINKPOP',
      titel: 'YOUR\nWEEKEND\nSTARTS HERE',
      locatieLabel: 'FESTIVALTERREIN',
      locatie: 'MEGALAND · LANDGRAAF',
      dagen: [
        ('FRI 18', 'RAYE'),
        ('SAT 19', 'MUMFORD & SONS'),
        ('SUN 20', 'BLINK-182'),
      ],
      enterKlein: 'ALLES VOOR JOUW WEEKEND',
      enter: 'ENTER PINKPOP',
    ),
    'DYNAMO METALFEST': FestivalStijl(
      hero: 'assets/festivals/hero_dynamo.jpg',
      achter: Color(0xFF0E100C),
      kaart: Color(0xFF181A15),
      inkt: Color(0xFFE8E2D0),
      accent: Color(0xFFA3B83A),
      knopInkt: Color(0xFF0E100C),
      schaduw: Color(0xFF4E5A1A),
      kopFont: 'Bebas',
      kopSchaal: 1.25,
      rond: 0,
      datum: '13 · 14 · 15',
      maand: 'AUGUSTUS 2027',
      kicker: 'WE LIKE IT LOUD',
      titel: 'NO GUTS\nNO GLORY.',
      locatieLabel: 'FESTIVALTERREIN',
      locatie: 'IJSSPORTCENTRUM · EINDHOVEN',
      dagen: [
        ('VR 13', 'MERCYFUL FATE'),
        ('ZA 14', 'SHADOW OF INTENT'),
        ('ZO 15', 'ARCHITECTS'),
      ],
      enterKlein: 'ENTER THE PIT',
      enter: 'ENTER DYNAMO',
    ),

    'DECIBEL': FestivalStijl(
      hero: 'assets/festivals/hero_decibel.jpg',
      achter: Color(0xFF0F0F16),
      kaart: Color(0xFF16161F),
      inkt: Colors.white,
      accent: Color(0xFFE0337F),
      knopInkt: Colors.white,
      schaduw: Color(0xFF4FB6E8),
      kaartSchaduw: Color(0xFF4FB6E8),
      kopFont: 'Bebas',
      kopSchaal: 1.25,
      rond: 0,
      datum: '',
      maand: '',
      kicker: 'CITY ACCESS // DB25',
      titel: 'YOUR DECIBEL\nWEEKEND',
      locatieLabel: 'DESTINATION',
      locatie: 'BEEKSE BERGEN · NL',
      dagen: [],
      enterKlein: 'ACCESS THE LOUDEST CITY',
      enter: 'ENTER DECIBEL',
    ),
    'MYSTERYLAND': FestivalStijl(
      hero: 'assets/festivals/hero_mysteryland.jpg',
      balk: Color(0xFF1A1030),
      achter: Color(0xFF0D1250),
      kaart: Color(0xFFFFFDF4),
      inkt: Color(0xFF0B0F3A),
      accent: Color(0xFFE0457B),
      knopInkt: Colors.white,
      schaduw: Color(0xFFFCE14B),
      kaartSchaduw: Color(0xFF2B4BD8),
      kopFont: 'Bebas',
      kopSchaal: 1.3,
      rond: 22,
      datum: '',
      maand: '',
      kicker: 'UNLOCK A NEW MYSTERY',
      titel: 'YOUR FESTIVAL\nSTARTS HERE',
      locatieLabel: 'GREATER AMSTERDAM',
      locatie: 'HAARLEMMERMEER',
      dagen: [],
      enterKlein: 'STEP INTO OUR WORLD',
      enter: 'ENTER MYSTERYLAND',
    ),
    'QLIMAX': FestivalStijl(
      hero: 'assets/festivals/hero_qlimax.jpg',
      achter: Color(0xFF0B0907),
      kaart: Color(0xFF13110E),
      inkt: Color(0xFFE8D9C0),
      accent: Color(0xFFC9A984),
      knopInkt: Color(0xFF0B0907),
      schaduw: Color(0xFF3A2E22),
      kaartSchaduw: Color(0xFF2A221A),
      kopFont: 'Oswald',
      rond: 0,
      datum: '',
      maand: '',
      kicker: 'ENTER THE FINAL CHAPTER',
      titel: 'YOUR NIGHT\nAT QLIMAX',
      locatieLabel: 'LOCATION',
      locatie: 'GELREDOME · ARNHEM',
      dagen: [],
      enterKlein: 'THE FINAL PROPHECY',
      enter: 'ENTER QLIMAX',
    ),
    'KOZ FESTIVAL': FestivalStijl(
      hero: 'assets/festivals/hero_koz.jpg',
      achter: Color(0xFF0A0816),
      kaart: Color(0xFF1A1528),
      inkt: Colors.white,
      accent: Color(0xFFE8476A),
      knopInkt: Colors.white,
      schaduw: Color(0x00000000),
      kaartSchaduw: Color(0x00000000),
      kopFont: 'Bebas',
      kopSchaal: 1.3,
      rond: 22,
      knopRond: 16,
      datum: '',
      maand: '',
      kicker: 'DRIE DAGEN FEEST',
      titel: 'KOZ WEEKEND',
      locatieLabel: 'FESTIVALTERREIN',
      locatie: 'WALSBERGSEWEG · DEURNE',
      dagen: [('DO 06', 'CANTUS'), ('VR 07', 'TRIBUTE'), ('ZA 08', 'FESTIVAL')],
      enterKlein: 'JOUW FESTIVAL START HIER',
      enter: 'ENTER KOZ',
    ),
    'PAASPOP': FestivalStijl(
      hero: 'assets/festivals/hero_paaspop.jpg',
      achter: Color(0xFF0A0610),
      kaart: Color(0xFFFBF1D8),
      inkt: Color(0xFF22103A),
      accent: Color(0xFF22103A),
      knopInkt: Color(0xFFFBF1D8),
      schaduw: Color(0xFFF2C45A),
      kaartSchaduw: Color(0xFF6A2BD9),
      kopFont: 'Unbounded',
      kopSchaal: 0.82,
      rond: 0,
      datum: '',
      maand: '',
      kicker: 'ADMIT ALL',
      titel: 'YOUR TICKET\nTO THE SHOW.',
      locatieLabel: 'PAASPOP FESTIVALTERREIN',
      locatie: 'SCHIJNDEL · NEDERLAND',
      dagen: [],
      enterKlein: 'THE GREATEST SHOW ON EARTH',
      enter: 'ENTER PAASPOP',
    ),
    'THUNDERDOME': FestivalStijl(
      hero: 'assets/festivals/hero_thunderdome.jpg',
      achter: Color(0xFF050505),
      kaart: Color(0xFF0E0E0E),
      inkt: Colors.white,
      accent: Color(0xFFF2E84B),
      knopInkt: Colors.black,
      schaduw: Colors.white,
      kaartSchaduw: Color(0xFF2A2810),
      datumAchter: Color(0xFFF2E84B),
      datumInkt: Colors.black,
      kopFont: 'Bebas',
      kopSchaal: 1.3,
      rond: 0,
      datum: '11 + 12',
      maand: 'DEC 2026',
      kicker: 'WELCOME, GABBER',
      titel: 'ENTER\nTHE DOME.',
      locatieLabel: 'WHERE',
      locatie: 'AFAS DOME · ANTWERP',
      dagen: [],
      enterKlein: 'HARDCORE WILL NEVER DIE',
      enter: 'START',
    ),
    'WISH OUTDOOR': FestivalStijl(
      hero: 'assets/festivals/hero_wish.jpg',
      balk: Color(0xFF1C2B36),
      achter: Color(0xFFF3EFE7),
      kaart: Color(0xFFFBF8F2),
      inkt: Color(0xFF1C2B36),
      accent: Color(0xFF1C2B36),
      knopInkt: Colors.white,
      schaduw: Color(0xFFDDA9CF),
      kaartSchaduw: Color(0xFFDDA9CF),
      datumAchter: Color(0xFF1C2B36),
      kopFont: 'Unbounded',
      kopSchaal: 0.8,
      rond: 0,
      datum: '4—6',
      maand: 'JULI',
      kicker: 'ALLES BIJ DE HAND',
      titel: 'JOUW FESTIVAL\nBEGINT HIER.',
      locatieLabel: 'FESTIVALTERREIN DE AA',
      locatie: 'BEEK EN DONK',
      dagen: [],
      enterKlein: 'A WORLD BEYOND YOUR WISHES',
      enter: 'START WISH',
    ),
    'CONCERT AT SEA': FestivalStijl(
      hero: 'assets/festivals/hero_concertatsea.jpg',
      balk: Color(0xFFE7742A),
      achter: Color(0xFFE7742A),
      kaart: Color(0xFFFDF1D3),
      inkt: Color(0xFFC4351E),
      accent: Color(0xFFC4351E),
      knopInkt: Colors.white,
      schaduw: Color(0xFFF7D84A),
      kaartSchaduw: Color(0xFFB53A1A),
      kopFont: 'Bebas',
      kopSchaal: 1.3,
      rond: 0,
      datum: '',
      maand: '',
      kicker: 'DRIE DAGEN MUZIEK AAN ZEE',
      titel: 'JOUW FESTIVAL-\nWEEKEND',
      locatieLabel: 'LOCATIE',
      locatie: 'BROUWERSDAM · ZEELAND',
      dagen: [],
      enterKlein: 'ZEELAND · NEDERLAND',
      enter: 'START FESTIVAL',
    ),
  };
}

/// De startpagina van een festival, gebouwd met [FestivalStijl].
class FestivalStart extends StatelessWidget {
  const FestivalStart({super.key, required this.festival, required this.stijl});

  final Festival festival;
  final FestivalStijl stijl;

  @override
  Widget build(BuildContext context) {
    final s = stijl;
    final pad = MediaQuery.paddingOf(context);
    final klein = TextStyle(
      fontFamily: 'SpaceGrotesk',
      fontSize: 9,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.6,
      color: s.inkt.withValues(alpha: 0.55),
    );
    final gewoon = TextStyle(
      fontFamily: 'SpaceGrotesk',
      fontSize: 13,
      fontWeight: FontWeight.w700,
      color: s.inkt,
    );
    Widget lijn() =>
        Container(height: 1, color: s.inkt.withValues(alpha: 0.14));
    final knopRond = BorderRadius.circular(s.knopRond ?? s.rond);

    return ColoredBox(
      color: s.achter,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ---------- Balk bovenin: logo + line-up ----------
            Container(
              color: s.balk,
              padding: EdgeInsets.fromLTRB(14, pad.top + 12, 14, 12),
              child: Row(
                children: [
                  if (festival.logo != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(
                        s.rond > 10 ? 20 : s.rond + 4,
                      ),
                      child: Image.asset(festival.logo!, height: 38),
                    ),
                  const Spacer(),
                  Container(
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: s.accent,
                      borderRadius: knopRond,
                      boxShadow: [
                        BoxShadow(color: s.schaduw, offset: const Offset(3, 3)),
                      ],
                    ),
                    child: Row(
                      children: [
                        Icon(LucideIcons.music2, size: 15, color: s.knopInkt),
                        const SizedBox(width: 6),
                        Text(
                          'LINE-UP',
                          style: klein.copyWith(color: s.knopInkt),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // ---------- Beeld ----------
            Image.asset(s.hero, fit: BoxFit.fitWidth, width: double.infinity),
            // ---------- Datums ----------
            if (s.datum.isNotEmpty)
              Container(
                color: s.datumAchter,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(s.datum, style: s.kop(30, s.datumInkt)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      s.maand,
                      style: klein.copyWith(
                        color: s.datumAchter == Colors.black
                            ? s.accent
                            : s.datumInkt,
                      ),
                    ),
                  ],
                ),
              ),
            // ---------- Kaart ----------
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 18, 18, 24),
              child: Container(
                decoration: BoxDecoration(
                  color: s.kaart,
                  borderRadius: BorderRadius.circular(s.rond),
                  border: Border(top: BorderSide(color: s.accent, width: 4)),
                  boxShadow: [
                    BoxShadow(
                      color: s.kaartSchaduw ?? s.accent,
                      offset: const Offset(6, 6),
                    ),
                  ],
                ),
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.kicker, style: klein.copyWith(color: s.accent)),
                    const SizedBox(height: 8),
                    Text(s.titel, style: s.kop(30, s.inkt)),
                    const SizedBox(height: 16),
                    lijn(),
                    // Locatie
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: [
                          Icon(LucideIcons.mapPin, size: 18, color: s.accent),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(s.locatieLabel, style: klein),
                                const SizedBox(height: 2),
                                Text(s.locatie, style: gewoon),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    lijn(),
                    // Headliners per dag
                    for (final (dag, artiest) in s.dagen) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 54,
                              child: Text(
                                dag,
                                style: klein.copyWith(color: s.accent),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                artiest,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: s.kop(15, s.inkt),
                              ),
                            ),
                          ],
                        ),
                      ),
                      lijn(),
                    ],
                    // Terrein open + temperatuur
                    IntrinsicHeight(
                      child: Row(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Row(
                                children: [
                                  Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: const Color(0xFF4CB45A),
                                      border: Border.all(
                                        color: s.kaart,
                                        width: 2,
                                      ),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0xFF4CB45A),
                                          spreadRadius: 1.5,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Flexible(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(t('TERREINSTATUS'), style: klein),
                                        Text(
                                          t('TERREIN OPEN'),
                                          style: gewoon,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Container(
                            width: 1,
                            color: s.inkt.withValues(alpha: 0.14),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Row(
                              children: [
                                Icon(
                                  LucideIcons.cloudSun,
                                  size: 18,
                                  color: s.accent,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          t('TEMPERATUUR'),
                                          style: klein,
                                        ),
                                      ),
                                      Text('24°C', style: gewoon),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    lijn(),
                    const SizedBox(height: 18),
                    // Enter-knop
                    Container(
                      height: 58,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: s.accent,
                        borderRadius: knopRond,
                        boxShadow: [
                          BoxShadow(
                            color: s.schaduw,
                            offset: const Offset(5, 5),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(LucideIcons.ticket, color: s.knopInkt, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.enterKlein,
                                  style: klein.copyWith(
                                    color: s.knopInkt,
                                    fontSize: 7,
                                  ),
                                ),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    s.enter,
                                    style: s.kop(20, s.knopInkt),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(LucideIcons.arrowRight, color: s.knopInkt),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
