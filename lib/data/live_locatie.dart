import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'map_coordinates.dart';
import 'stage_status.dart';

/// Welke instellingen moet je openen om locatie aan te zetten?
enum LocatieInstelling { apparaat, app }

/// ─────────────────────────────────────────────────────────────
///  LIVE LOCATIE
///  Je locatie blijft aan als je van de kaart naar een andere pagina gaat.
///  Ook na het herstarten van de app gaat hij weer aan, als je hem de
///  vorige keer aan had staan. Alleen met de locatieknop zet je hem uit.
/// ─────────────────────────────────────────────────────────────
class LiveLocatie {
  LiveLocatie._();

  /// Telt op bij elke verandering. Schermen luisteren hiernaar.
  static final versie = ValueNotifier<int>(0);

  static StreamSubscription<Position>? _volgen;
  static bool get aan => _volgen != null;

  static Offset? punt; // waar je bent, in pixels van de kaart (null = onbekend)
  static double? lat;
  static double? lon;
  static double? nauwkeurigheid; // in meters
  static String? melding; // bijv. 'Wachten op GPS-signaal…'
  static LocatieInstelling? instelling; // welke instellingen openen
  static bool bezig = false; // locatie wordt opgehaald

  static const _bewaarSleutel = 'locatie-aan';

  static void _klaar() => versie.value++;

  /// Bij het starten van de app: stond locatie de vorige keer aan?
  /// Dan meteen weer aanzetten (je hebt al toestemming gegeven).
  static Future<void> herstel() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_bewaarSleutel) ?? false) unawaited(start());
  }

  static Future<void> _bewaar(bool waarde) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_bewaarSleutel, waarde);
  }

  /// Locatieknop: aan als hij uit staat, uit als hij aan staat.
  static Future<void> wissel() async {
    if (bezig) return;
    if (aan) {
      await stop();
    } else {
      await start();
    }
  }

  /// Locatie uitzetten (alleen met de locatieknop).
  static Future<void> stop() async {
    final volgen = _volgen;
    _volgen = null;
    await volgen?.cancel();
    punt = null;
    lat = null;
    lon = null;
    nauwkeurigheid = null;
    melding = 'Locatie volgen gestopt.';
    instelling = null;
    unawaited(_bewaar(false));
    _klaar();
  }

  /// Locatie aanzetten: toestemming vragen en daarna live volgen.
  static Future<void> start() async {
    if (aan || bezig) return;
    bezig = true;
    melding = 'Je locatie wordt opgehaald…';
    instelling = null;
    punt = null;
    nauwkeurigheid = null;
    _klaar();

    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        melding =
            'Locatieservices staan uit. Schakel locatie in op je apparaat.';
        instelling = LocatieInstelling.apparaat;
        return;
      }

      var toestemming = await Geolocator.checkPermission();
      if (toestemming == LocationPermission.denied) {
        toestemming = await Geolocator.requestPermission();
      }
      switch (toestemming) {
        case LocationPermission.denied:
          melding =
              'Locatietoestemming geweigerd. Sta locatie toe om je positie op de kaart te zien.';
          return;
        case LocationPermission.deniedForever:
          melding =
              'Locatietoestemming permanent geweigerd. Schakel toegang in via Instellingen.';
          instelling = LocatieInstelling.app;
          return;
        case LocationPermission.unableToDetermine:
          melding =
              'Locatietoestemming kan niet worden vastgesteld. Controleer de app-instellingen.';
          instelling = LocatieInstelling.app;
          return;
        case LocationPermission.whileInUse || LocationPermission.always:
          break;
      }

      _volgen =
          Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              distanceFilter: 5,
            ),
          ).listen(
            (positie) {
              lat = positie.latitude;
              lon = positie.longitude;
              final plek = latLonNaarKaart(
                positie.latitude,
                positie.longitude,
              );
              if (plek != null) laatsteKaartPlek = plek;
              punt = plek;
              nauwkeurigheid = positie.accuracy;
              melding = plek == null
                  ? 'Je bent buiten het in kaart gebrachte terrein.'
                  : null;
              instelling = null;
              _klaar();
            },
            onError: (Object fout, StackTrace stack) {
              debugPrint('Location stream failed: $fout\n$stack');
              final volgen = _volgen;
              _volgen = null;
              unawaited(volgen?.cancel());
              punt = null;
              lat = null;
              lon = null;
              nauwkeurigheid = null;
              melding = 'Locatie kon niet worden opgehaald.';
              instelling = null;
              _klaar();
            },
          );
      unawaited(_bewaar(true));
      if (punt == null) melding = 'Wachten op GPS-signaal…';
    } on PlatformException catch (fout, stack) {
      debugPrint('Location setup failed: $fout\n$stack');
      melding = 'Locatie kon niet worden opgehaald.';
      instelling = null;
    } on MissingPluginException catch (fout) {
      // Bijv. in tests of op het web zonder locatie
      debugPrint('Location not available: $fout');
      melding = 'Locatie kon niet worden opgehaald.';
    } finally {
      bezig = false;
      _klaar();
    }
  }

  /// De juiste instellingen openen (locatie van het apparaat of de app).
  static Future<void> openInstellingen() async {
    final welke = instelling;
    if (welke == null) return;
    try {
      final geopend = welke == LocatieInstelling.apparaat
          ? await Geolocator.openLocationSettings()
          : await Geolocator.openAppSettings();
      if (!geopend) {
        melding = 'Instellingen konden niet worden geopend.';
        instelling = null;
        _klaar();
      }
    } on PlatformException catch (fout, stack) {
      debugPrint('Could not open location settings: $fout\n$stack');
      melding = 'Instellingen konden niet worden geopend.';
      instelling = null;
      _klaar();
    }
  }
}
