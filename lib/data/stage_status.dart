import 'dart:math' as math;
import 'dart:ui';

import '../widgets/festival_kaart.dart';
import 'festival_data.dart';
import 'festivaltijd.dart';

/// ─────────────────────────────────────────────────────────────
///  STAGE-STATUS: bij welke stage ben je, hoe druk en hoe hard is het?
///  LATER (database): vervang de inhoud van [stageDrukte] door de echte
///  drukte. Home, de kaart en de bovenste balk gebruiken dit allemaal.
/// ─────────────────────────────────────────────────────────────

/// Je laatst bekende plek op de kaart (wordt gezet door de kaart).
Offset? laatsteKaartPlek;

/// Bij welke stage ben je? (Via je locatie, anders RED STAGE.)
String jouwStage() => stageBij(laatsteKaartPlek);

/// Hoe druk is het bij deze stage? 'RUSTIG', 'GEMIDDELD', 'DRUK' of 'ZEER DRUK'.
String stageDrukte(String stage) =>
    kaartStages.where((s) => s.naam == stage).firstOrNull?.drukte ??
    'GEMIDDELD';

/// Hoe vol is de stage, in procenten. Schommelt een beetje (elke 30 sec).
int stageCapaciteit(String stage) {
  final basis = switch (stageDrukte(stage)) {
    'ZEER DRUK' => 92,
    'DRUK' => 75,
    'GEMIDDELD' => 55,
    _ => 30,
  };
  return (basis + _schommel(stage, 3)).clamp(5, 100);
}

/// Hoe hard is het bij de stage, in decibel. Schommelt elke 30 seconden.
/// Speelt er niemand? Dan is het veel zachter.
int stageDecibel(String stage) {
  final speeltEr = lineup.any(
    (a) =>
        a.kaartNaam == stage &&
        a.dag == FestivalTijd.vandaag &&
        FestivalTijd.isLive(a),
  );
  if (!speeltEr) return 80 + _schommel(stage, 2);
  final basis = switch (stageDrukte(stage)) {
    'ZEER DRUK' => 103,
    'DRUK' => 101,
    'GEMIDDELD' => 99,
    _ => 97,
  };
  return basis + _schommel(stage, 3);
}

/// Een getal tussen -[max] en +[max] dat elke 30 seconden verandert.
int _schommel(String stage, int max) {
  final kans = math.Random(FestivalTijd.tik.value * 31 + stage.length * 7);
  return kans.nextInt(max * 2 + 1) - max;
}
