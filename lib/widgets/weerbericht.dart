import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/taal.dart';
import '../data/weer.dart';
import '../theme/dq_theme.dart';
import 'common.dart';

/// Weerbericht dat omhoog schuift als je op het weer tikt:
/// het weer van nu en per uur voor de komende 24 uur.
void toonWeerbericht(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: DQ.dark,
    shape: const RoundedRectangleBorder(),
    builder: (sheet) => SafeArea(
      child: ValueListenableBuilder<Weer?>(
        valueListenable: Weer.huidig,
        builder: (_, weer, _) => Padding(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                t('WEERBERICHT · BIDDINGHUIZEN'),
                style: inter(8, spacing: 1.5, color: DQ.yellow),
              ),
              const SizedBox(height: 10),
              if (weer == null)
                Text(t('Weer laden...'), style: inter(11, color: DQ.muted))
              else ...[
                // Nu
                Row(
                  children: [
                    _Icoon(code: weer.code, size: 40),
                    const SizedBox(width: 14),
                    Text(weer.temperatuur, style: bc(46)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            Weer.omschrijving(weer.code).toUpperCase(),
                            style: inter(10, color: Colors.white),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            weer.verwachting,
                            style: inter(
                              10,
                              weight: FontWeight.w500,
                              color: DQ.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Container(height: 1, color: DQ.line),
                const SizedBox(height: 14),
                Text(
                  t('PER UUR'),
                  style: inter(8, spacing: 1.5, color: DQ.muted),
                ),
                const SizedBox(height: 10),
                // Per uur: tijd, icoon, temperatuur, kans op regen
                SizedBox(
                  height: 112,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: weer.uren.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 6),
                    itemBuilder: (_, i) {
                      final u = weer.uren[i];
                      return Container(
                        width: 58,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: i == 0 ? DQ.paper : const Color(0xFF151515),
                          border: Border.all(
                            color: i == 0 ? DQ.paper : DQ.line2,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              i == 0 ? t('NU') : u.uur,
                              style: inter(
                                8,
                                color: i == 0 ? DQ.dark : DQ.muted,
                              ),
                            ),
                            _Icoon(
                              code: u.code,
                              size: 20,
                              kleur: i == 0 ? DQ.dark : Colors.white,
                            ),
                            Text(
                              '${u.graden.round()}°',
                              style: bc(
                                18,
                                color: i == 0 ? DQ.dark : Colors.white,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  LucideIcons.droplet,
                                  size: 10,
                                  color: i == 0 ? DQ.dark : DQ.cyan,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  '${u.regenKans}%',
                                  style: inter(
                                    7,
                                    weight: FontWeight.w500,
                                    color: i == 0 ? DQ.dark : DQ.muted,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Tap(
                onTap: () => Navigator.of(sheet).pop(),
                child: Container(
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border.all(color: DQ.line2),
                  ),
                  child: Text(
                    t('SLUITEN'),
                    style: inter(10, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Weer-pictogram voor een weercode (met reserve-icoon).
class _Icoon extends StatelessWidget {
  const _Icoon({required this.code, this.size = 18, this.kleur = Colors.white});

  final int code;
  final double size;
  final Color kleur;

  @override
  Widget build(BuildContext context) {
    final naam = Weer.pictogramVoor(code);
    return Image.asset(
      'assets/pictograms/$naam.png',
      width: size * 1.2,
      height: size * 1.2,
      color: kleur,
      errorBuilder: (_, _, _) =>
          Icon(Weer.reserveIcoonVoor(naam), size: size * 1.2, color: kleur),
    );
  }
}
