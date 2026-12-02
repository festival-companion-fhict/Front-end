import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';

/// ─────────────────────────────────────────────────────────────
///  LOOPROUTE over de paden van de festivalkaart.
///
///  De paden staan in assets/images/kaart_paden.png:
///  wit = pad, zwart = geen pad. Even groot als de kaart (1337 × 1176).
///  Klopt een pad niet? Pas dat plaatje aan in Photoshop/Figma.
/// ─────────────────────────────────────────────────────────────

/// Een berekende route: de punten (in pixels van de kaart) en de afstand.
class LoopRoute {
  const LoopRoute(this.punten, this.meters);

  final List<Offset> punten;
  final double meters;

  /// Looptijd op een festival: ongeveer 4 km per uur (= 67 m per minuut).
  int get minuten => math.max(1, (meters / 67).round());

  /// Bijv. '420 M' of '1,2 KM'.
  String get afstandTekst => meters < 1000
      ? '${(meters / 10).round() * 10} M'
      : '${(meters / 1000).toStringAsFixed(1).replaceAll('.', ',')} KM';
}

class Looproute {
  /// Hoeveel meter één pixel van de kaart is (zelfde als in map_coordinates).
  static const meterPerPixel = 1.4325752072451463;

  static const _stap = 3; // 1 vakje van het rooster = 3 × 3 pixels
  static const _kaartW = 1337;
  static const _kaartH = 1176;
  static const _w = _kaartW ~/ _stap;
  static const _h = _kaartH ~/ _stap;

  /// 1 = pad, 0 = geen pad (per vakje van 3 × 3 pixels).
  static Uint8List? _pad;

  static bool get klaar => _pad != null;

  /// Het padenplaatje inlezen (één keer, bij het openen van de kaart).
  static Future<void> laad() async {
    if (_pad != null) return;
    final data = await rootBundle.load('assets/images/kaart_paden.png');
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final beeld = (await codec.getNextFrame()).image;
    final pixels = (await beeld.toByteData())!; // RGBA
    final pad = Uint8List(_w * _h);
    for (var y = 0; y < _h; y++) {
      for (var x = 0; x < _w; x++) {
        // Midden van het vakje: is dat wit?
        final px = x * _stap + 1;
        final py = y * _stap + 1;
        final rood = pixels.getUint8((py * beeld.width + px) * 4);
        if (rood > 128) pad[y * _w + x] = 1;
      }
    }
    _pad = pad;
  }

  /// Route van [van] naar [naar] (allebei in pixels van de kaart).
  /// [naar] mag het midden van een stage zijn: de route eindigt dan
  /// op het pad dat daar het dichtstbij ligt.
  /// Geeft null als de paden nog niet geladen zijn.
  static LoopRoute? bereken(Offset van, Offset naar) {
    final pad = _pad;
    if (pad == null) return null;

    final start = _dichtstbijzijndPad(_vak(van));
    final doel = _dichtstbijzijndPad(_vak(naar));
    if (start == null || doel == null) return null;

    final vakjes = _zoek(start, doel);
    if (vakjes == null) return null;

    // Van vakjes naar punten op de kaart, en rechte stukken samenvoegen.
    // De route stopt bij het pad naast de stage (de ingang).
    final punten = <Offset>[van, ..._strak(vakjes).map(_midden)];
    var lengte = 0.0;
    for (var i = 1; i < punten.length; i++) {
      lengte += (punten[i] - punten[i - 1]).distance;
    }
    return LoopRoute(punten, lengte * meterPerPixel);
  }

  // ── Hulpfuncties ──

  static int _vak(Offset p) {
    final x = (p.dx / _stap).floor().clamp(0, _w - 1);
    final y = (p.dy / _stap).floor().clamp(0, _h - 1);
    return y * _w + x;
  }

  static Offset _midden(int vak) =>
      Offset((vak % _w) * _stap + _stap / 2, (vak ~/ _w) * _stap + _stap / 2);

  /// Het dichtstbijzijnde pad-vakje (zoekt steeds een ring verder).
  static int? _dichtstbijzijndPad(int vak) {
    final pad = _pad!;
    if (pad[vak] == 1) return vak;
    final cx = vak % _w;
    final cy = vak ~/ _w;
    for (var r = 1; r < 60; r++) {
      int? beste;
      var besteAfstand = double.infinity;
      for (var dy = -r; dy <= r; dy++) {
        for (var dx = -r; dx <= r; dx++) {
          if (dx.abs() != r && dy.abs() != r) continue; // alleen de ring
          final x = cx + dx;
          final y = cy + dy;
          if (x < 0 || y < 0 || x >= _w || y >= _h) continue;
          final i = y * _w + x;
          if (pad[i] != 1) continue;
          final d = (dx * dx + dy * dy).toDouble();
          if (d < besteAfstand) {
            besteAfstand = d;
            beste = i;
          }
        }
      }
      if (beste != null) return beste;
    }
    return null;
  }

  /// A*-zoektocht: de kortste weg over de paden.
  /// Naast een pad lopen mag, maar kost veel meer (zo overbrug je
  /// kleine gaatjes in het plaatje, maar blijf je op de paden).
  static List<int>? _zoek(int start, int doel) {
    final pad = _pad!;
    const buitenPad = 30.0;
    final kosten = Float64List(_w * _h)..fillRange(0, _w * _h, double.infinity);
    final vorige = Int32List(_w * _h)..fillRange(0, _w * _h, -1);
    final klaar = Uint8List(_w * _h);
    final dx0 = doel % _w;
    final dy0 = doel ~/ _w;
    double schatting(int i) {
      final x = (i % _w - dx0).abs();
      final y = (i ~/ _w - dy0).abs();
      return math.max(x, y) + 0.4142 * math.min(x, y);
    }

    final rij = _Rij();
    kosten[start] = 0;
    rij.voegToe(start, schatting(start));
    const buren = [
      (1, 0, 1.0),
      (-1, 0, 1.0),
      (0, 1, 1.0),
      (0, -1, 1.0),
      (1, 1, 1.4142),
      (1, -1, 1.4142),
      (-1, 1, 1.4142),
      (-1, -1, 1.4142),
    ];
    while (rij.isNotEmpty) {
      final i = rij.pak();
      if (klaar[i] == 1) continue;
      if (i == doel) break;
      klaar[i] = 1;
      final x = i % _w;
      final y = i ~/ _w;
      for (final (bx, by, stap) in buren) {
        final nx = x + bx;
        final ny = y + by;
        if (nx < 0 || ny < 0 || nx >= _w || ny >= _h) continue;
        final n = ny * _w + nx;
        if (klaar[n] == 1) continue;
        final nieuw = kosten[i] + stap * (pad[n] == 1 ? 1 : buitenPad);
        if (nieuw < kosten[n]) {
          kosten[n] = nieuw;
          vorige[n] = i;
          rij.voegToe(n, nieuw + schatting(n));
        }
      }
    }
    if (vorige[doel] == -1 && start != doel) return null;
    final route = <int>[doel];
    while (route.last != start) {
      route.add(vorige[route.last]);
    }
    return route.reversed.toList();
  }

  /// Maakt de route strak: sla tussenpunten over zolang je in een
  /// rechte lijn over het pad kunt lopen.
  static List<int> _strak(List<int> vakjes) {
    if (vakjes.length < 3) return vakjes;
    final uit = <int>[vakjes.first];
    var i = 0;
    while (i < vakjes.length - 1) {
      var j = vakjes.length - 1;
      while (j > i + 1 && !_rechtePadLijn(vakjes[i], vakjes[j])) {
        j--;
      }
      uit.add(vakjes[j]);
      i = j;
    }
    return uit;
  }

  static bool _rechtePadLijn(int a, int b) {
    final pad = _pad!;
    final ax = a % _w, ay = a ~/ _w, bx = b % _w, by = b ~/ _w;
    final n = math.max((bx - ax).abs(), (by - ay).abs());
    for (var k = 0; k <= n; k++) {
      final x = (ax + (bx - ax) * k / n).round();
      final y = (ay + (by - ay) * k / n).round();
      if (pad[y * _w + x] != 1) return false;
    }
    return true;
  }
}

/// Simpele wachtrij die steeds het vakje met de laagste kosten geeft.
class _Rij {
  final _items = <(double, int)>[];

  bool get isNotEmpty => _items.isNotEmpty;

  void voegToe(int vak, double prioriteit) {
    _items.add((prioriteit, vak));
    var i = _items.length - 1;
    while (i > 0) {
      final ouder = (i - 1) ~/ 2;
      if (_items[ouder].$1 <= _items[i].$1) break;
      final tmp = _items[ouder];
      _items[ouder] = _items[i];
      _items[i] = tmp;
      i = ouder;
    }
  }

  int pak() {
    final top = _items.first.$2;
    final laatste = _items.removeLast();
    if (_items.isNotEmpty) {
      _items[0] = laatste;
      var i = 0;
      while (true) {
        final l = 2 * i + 1;
        final r = l + 1;
        var kleinste = i;
        if (l < _items.length && _items[l].$1 < _items[kleinste].$1) {
          kleinste = l;
        }
        if (r < _items.length && _items[r].$1 < _items[kleinste].$1) {
          kleinste = r;
        }
        if (kleinste == i) break;
        final tmp = _items[kleinste];
        _items[kleinste] = _items[i];
        _items[i] = tmp;
        i = kleinste;
      }
    }
    return top;
  }
}
