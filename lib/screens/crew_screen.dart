import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app_shell.dart';
import '../data/festival_data.dart';
import '../data/profielfoto.dart';
import '../data/squad_data.dart';
import '../data/taal.dart';
import '../theme/dq_theme.dart';
import '../widgets/common.dart';
import 'map_screen.dart';

/// Scherm 9: MY SQUAD – je vrienden op het terrein.
class CrewScreen extends StatelessWidget {
  const CrewScreen({super.key, required this.go});

  final Go go;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([Squad.versie, Squad.liveLocaties]),
    builder: (context, _) =>
        Squad.heeftSquad ? _metSquad(context) : _geenSquad(context),
  );

  /// Je zit nog niet in een squad.
  Widget _geenSquad(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 80),
      child: Stack(
        children: [
          const Positioned(
            right: -90,
            top: 60,
            child: Ring(size: 240, width: 34, color: Color(0x1FBDFC16)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const PageHeading(kicker: 'STICK TOGETHER', title: 'MY SQUAD'),
              const SizedBox(height: 70),
              Text(
                t('NOG SOLO?'),
                style: bc(64, italic: true, height: 0.85, spacing: -2),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 280),
                child: Text(
                  t('Vind je crew op het terrein, spreek af en ping elkaar.'),
                  style: inter(
                    11,
                    weight: FontWeight.w500,
                    height: 1.5,
                    color: const Color(0xFFAAAAAA),
                  ),
                ),
              ),
              const SizedBox(height: 26),
              Tap(
                onTap: () async {
                  await Squad.maak();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: DQ.dark,
                      content: Text(
                        t('Je squad is gemaakt. Deel je code met je vrienden!'),
                        style: inter(11, color: Colors.white),
                      ),
                    ),
                  );
                },
                child: Container(
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: const BoxDecoration(
                    color: DQ.lime,
                    boxShadow: [
                      BoxShadow(color: Color(0xFF4F6B06), offset: Offset(8, 8)),
                    ],
                  ),
                  child: Row(
                    children: [
                      Text(
                        t('MAAK EEN SQUAD'),
                        style: inter(10, color: DQ.dark),
                      ),
                      const Spacer(),
                      const DqIcon('Pijl_rechts', color: DQ.dark),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Tap(
                onTap: () => _vriendToevoegen(context),
                child: Container(
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    border: Border.all(color: DQ.paper),
                  ),
                  child: Row(
                    children: [
                      Text(
                        t('DOE MEE MET CODE'),
                        style: inter(10, color: Colors.white),
                      ),
                      const Spacer(),
                      const DqIcon(
                        LucideIcons.plus,
                        size: 18,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Je zit in een squad.
  Widget _metSquad(BuildContext context) {
    final code = Squad.code ?? '';
    final leden = Squad.leden;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeading(
            kicker: 'STICK TOGETHER',
            title: 'MY SQUAD',
            action: OutlineSquare(
              icon: LucideIcons.plus,
              onTap: () => _vriendToevoegen(context),
            ),
          ),
          // Squad-code
          Container(
            height: 80,
            color: DQ.lime,
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                const Positioned(
                  right: 65,
                  top: -40,
                  child: Ring(size: 90, width: 18, color: Color(0x1F111111)),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(13),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t('SQUAD CODE'),
                              style: inter(
                                7,
                                weight: FontWeight.w800,
                                spacing: 1.3,
                                color: DQ.dark,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              code,
                              style: bc(
                                28,
                                spacing: 2,
                                color: DQ.dark,
                                height: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(13),
                      child: Tap(
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: code));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: DQ.dark,
                              content: Text(
                                t('Squad-code gekopieerd!'),
                                style: inter(11, color: Colors.white),
                              ),
                            ),
                          );
                        },
                        child: Container(
                          color: DQ.dark,
                          padding: const EdgeInsets.symmetric(horizontal: 17),
                          alignment: Alignment.center,
                          child: Text(
                            t('DELEN'),
                            style: inter(9, color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // Nog niemand in je squad: uitleg
          if (leden.isEmpty)
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(border: Border.all(color: DQ.line)),
              child: Text(
                t(
                  'Nog niemand in je squad. Deel je code: je vrienden vullen hem in bij DOE MEE MET CODE.',
                ),
                style: inter(
                  11,
                  weight: FontWeight.w500,
                  height: 1.5,
                  color: const Color(0xFFAAAAAA),
                ),
              ),
            ),
          // Volgende meet-up (nu alleen in de demo-squad, later uit de database)
          if (code == Squad.demoCode)
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(border: Border.all(color: DQ.line)),
              child: Row(
                children: [
                  Container(
                    width: 43,
                    height: 43,
                    color: DQ.red,
                    child: const DqIcon(
                      'Duo_kaart',
                      size: 20,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t('VOLGENDE AFSPRAAK'),
                          style: inter(7, spacing: 1.2, color: DQ.red),
                        ),
                        const SizedBox(height: 2),
                        Text('18:45 · RED STAGE', style: bc(20)),
                        const SizedBox(height: 2),
                        Text(
                          t('POWER HOUR · 4 WARRIORS GAAN'),
                          style: inter(
                            8,
                            weight: FontWeight.w800,
                            color: DQ.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          if (leden.isNotEmpty) ...[
            const SectionTitle(kicker: 'LIVE LOCATIES', title: 'WARRIORS'),
            Container(height: 1, color: DQ.line),
          ],
          for (final m in leden)
            Tap(
              onTap: () => _toonProfiel(context, m),
              child: Container(
                constraints: const BoxConstraints(minHeight: 68),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: DQ.line)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      color: m.color,
                      alignment: Alignment.center,
                      // Een kat als profielfoto (geen internet = letters)
                      child: Image.network(
                        Profielfoto.katVoor(m.name),
                        width: 42,
                        height: 42,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Text(
                          m.initials,
                          style: inter(
                            10,
                            color: m.darkText ? DQ.dark : Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(m.name, style: bc(18)),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const DqIcon(
                                'Duo_kaart',
                                size: 11,
                                color: DQ.muted,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                Squad.locatieVan(m),
                                style: inter(
                                  8,
                                  weight: FontWeight.w800,
                                  color: DQ.muted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Text(
                      t('NU'),
                      style: inter(7, weight: FontWeight.w800, color: DQ.lime),
                    ),
                    const SizedBox(width: 11),
                    const DqIcon(
                      LucideIcons.chevronRight,
                      size: 16,
                      color: Color(0xFF777777),
                    ),
                  ],
                ),
              ),
            ),
          // DEMO: testen zonder dat iemand anders hoeft in te loggen
          if (code != Squad.demoCode && !Squad.vol) ...[
            const SizedBox(height: 16),
            Tap(
              onTap: () => Squad.voegTestvriendToe(),
              child: Container(
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(border: Border.all(color: DQ.lime)),
                child: Text(
                  t('DEMO: TESTVRIEND TOEVOEGEN'),
                  style: inter(9, color: DQ.lime),
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          Tap(
            onTap: () => _bevestigVerlaten(context),
            child: Container(
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(border: Border.all(color: DQ.line2)),
              child: Text(
                t('SQUAD VERLATEN'),
                style: inter(9, color: DQ.muted),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// + knop: meedoen met de squad-code van een vriend.
  void _vriendToevoegen(BuildContext context) {
    final code = TextEditingController();
    String? fout; // foutmelding onder het invulveld
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: DQ.dark,
      shape: const RoundedRectangleBorder(),
      isScrollControlled: true, // zodat het toetsenbord er niet overheen valt
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, setSheet) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(sheet).bottom,
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(height: 6, color: DQ.lime),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        t('NIEUWE WARRIOR'),
                        style: inter(9, color: DQ.lime, spacing: 2),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        t('DOE MEE MET CODE'),
                        style: bc(40, height: 0.9, color: Colors.white),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        t(
                          'Vraag je vriend om zijn of haar squad-code (staat in MY SQUAD) en typ hem hieronder.',
                        ),
                        style: inter(
                          11,
                          weight: FontWeight.w500,
                          height: 1.5,
                          color: const Color(0xFFAAAAAA),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: code,
                        autofocus: true,
                        onChanged: (_) {
                          if (fout != null) setSheet(() => fout = null);
                        },
                        textCapitalization: TextCapitalization.characters,
                        style: bc(26, color: Colors.white, spacing: 2),
                        cursorColor: DQ.lime,
                        decoration: InputDecoration(
                          hintText: t('BIJV. B7U-114'),
                          hintStyle: bc(
                            26,
                            color: const Color(0xFF444444),
                            spacing: 2,
                          ),
                          filled: true,
                          fillColor: const Color(0xFF151515),
                          enabledBorder: const OutlineInputBorder(
                            borderRadius: BorderRadius.zero,
                            borderSide: BorderSide(color: DQ.line2),
                          ),
                          focusedBorder: const OutlineInputBorder(
                            borderRadius: BorderRadius.zero,
                            borderSide: BorderSide(color: DQ.lime),
                          ),
                        ),
                      ),
                      if (fout != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          fout!,
                          style: inter(
                            11,
                            weight: FontWeight.w500,
                            color: DQ.red,
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      Tap(
                        onTap: () async {
                          final tekst = code.text.trim().toUpperCase();
                          // Eerst controleren of de code klopt
                          if (!Squad.geldigeCode(tekst)) {
                            setSheet(
                              () => fout = t(
                                'Deze code klopt niet. Een code ziet eruit als B7U-114.',
                              ),
                            );
                            return;
                          }
                          if (tekst == Squad.code) {
                            setSheet(
                              () => fout = t('Je zit al in deze squad.'),
                            );
                            return;
                          }
                          // Bestaat deze squad en is er nog plek?
                          // Zo niet: foutmelding, venster blijft open
                          final melding = await Squad.doeMee(tekst);
                          if (melding != null) {
                            setSheet(() => fout = t(melding));
                            return;
                          }
                          if (!sheet.mounted) return;
                          Navigator.of(sheet).pop();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: DQ.dark,
                              content: Text(
                                '${t('Je zit nu in squad')} $tekst',
                                style: inter(11, color: Colors.white),
                              ),
                            ),
                          );
                        },
                        child: Container(
                          height: 52,
                          color: DQ.lime,
                          alignment: Alignment.center,
                          child: Text(
                            t('MEEDOEN'),
                            style: inter(10, color: DQ.dark),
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
    );
  }

  /// Tik op een vriend: mini-profiel met PING en TOON OP KAART.
  void _toonProfiel(BuildContext context, CrewMember m) {
    final locatie = Squad.locatieVan(m);
    final verborgen = locatie == 'HIDDEN' || locatie.isEmpty;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: DQ.dark,
      shape: const RoundedRectangleBorder(),
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(height: 6, color: m.color),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        color: m.color,
                        alignment: Alignment.center,
                        child: Image.network(
                          Profielfoto.katVoor(m.name),
                          width: 64,
                          height: 64,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Text(
                            m.initials,
                            style: bc(
                              26,
                              color: m.darkText ? DQ.dark : Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'WARRIOR',
                              style: inter(
                                8,
                                color: m.color == Colors.white
                                    ? DQ.muted
                                    : m.color,
                                spacing: 1.5,
                              ),
                            ),
                            Text(
                              m.name,
                              style: bc(36, height: 1, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    height: 48,
                    decoration: const BoxDecoration(
                      border: Border(bottom: BorderSide(color: DQ.line)),
                    ),
                    child: Row(
                      children: [
                        const DqIcon('Duo_kaart', size: 16, color: DQ.muted),
                        const SizedBox(width: 10),
                        Text(
                          t('LOCATIE'),
                          style: inter(8, spacing: 1, color: DQ.muted),
                        ),
                        const Spacer(),
                        Text(
                          verborgen ? t('VERBORGEN') : locatie,
                          style: bc(16, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 48,
                    decoration: const BoxDecoration(
                      border: Border(bottom: BorderSide(color: DQ.line)),
                    ),
                    child: Row(
                      children: [
                        const DqIcon('Info', size: 16, color: DQ.muted),
                        const SizedBox(width: 10),
                        Text(
                          t('LAATST GEZIEN'),
                          style: inter(8, spacing: 1, color: DQ.muted),
                        ),
                        const Spacer(),
                        Text(
                          verborgen ? '—' : t('NU'),
                          style: bc(16, color: DQ.lime),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Tap(
                          onTap: () {
                            Navigator.of(sheet).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: DQ.dark,
                                content: Text(
                                  '${t('Ping verstuurd naar')} ${m.name}!',
                                  style: inter(11, color: Colors.white),
                                ),
                              ),
                            );
                          },
                          child: Container(
                            height: 52,
                            color: DQ.paper,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const DqIcon(
                                  LucideIcons.bellRing,
                                  size: 16,
                                  color: DQ.dark,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  t('STUUR PING'),
                                  style: inter(9, color: DQ.dark),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Tap(
                          onTap: verborgen
                              ? null
                              : () {
                                  Navigator.of(sheet).pop();
                                  kaartStartSelectie = locatie;
                                  go(DqPage.map);
                                },
                          child: Container(
                            height: 52,
                            color: verborgen ? const Color(0xFF222222) : DQ.red,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                DqIcon(
                                  'Kaart',
                                  size: 16,
                                  color: verborgen ? DQ.muted : Colors.white,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  t('TOON OP KAART'),
                                  style: inter(
                                    9,
                                    color: verborgen ? DQ.muted : Colors.white,
                                  ),
                                ),
                              ],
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
}

/// Eerst vragen: weet je het zeker? Pas bij "Ja, verlaten" ga je eruit.
Future<void> _bevestigVerlaten(BuildContext context) async {
  final zeker = await showDialog<bool>(
    context: context,
    barrierColor: const Color(0xCC000000),
    builder: (dialoog) => Dialog(
      backgroundColor: DQ.dark,
      shape: const RoundedRectangleBorder(),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(t('SQUAD VERLATEN?'), style: bc(28)),
            const SizedBox(height: 8),
            Text(
              t('Je ziet je vrienden dan niet meer. Je kunt later opnieuw meedoen met de code.'),
              style: inter(11, weight: FontWeight.w500, color: DQ.muted),
            ),
            const SizedBox(height: 20),
            Tap(
              onTap: () => Navigator.of(dialoog).pop(true),
              child: Container(
                height: 48,
                alignment: Alignment.center,
                color: DQ.red,
                child: Text(
                  t('JA, VERLATEN'),
                  style: inter(10, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Tap(
              onTap: () => Navigator.of(dialoog).pop(false),
              child: Container(
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(border: Border.all(color: DQ.line2)),
                child: Text(t('ANNULEREN'), style: inter(10, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  if (zeker == true) await Squad.verlaat();
}
