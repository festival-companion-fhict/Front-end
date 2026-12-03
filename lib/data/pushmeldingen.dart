import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Color;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'instellingen.dart';
import 'taal.dart';

/// ─────────────────────────────────────────────────────────────
///  PUSHMELDINGEN: belangrijke updates als melding op je telefoon.
///  Je kiest bij NIEUWS → bel-knop of je ze wilt krijgen ('BELANGRIJK').
///
///  DEMO: de meldingen hieronder komen kort na het openen van de app.
///  LATER (backend): stuur echte updates vanuit de database, bijvoorbeeld
///  met Firebase Cloud Messaging, dan komen ze ook als de app dicht is.
/// ─────────────────────────────────────────────────────────────
class Pushmeldingen {
  Pushmeldingen._();

  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _klaar = false;

  /// Bij het starten van de app: toestemming vragen en de demo starten.
  static Future<void> start() async {
    try {
      await _plugin.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
      // Android 13+: vraag of de app meldingen mag sturen
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
      _klaar = true;
    } on Object catch (fout) {
      // Bijv. in tests of op het web: dan gewoon geen meldingen
      debugPrint('Pushmeldingen niet beschikbaar: $fout');
      return;
    }
    _demo();
  }

  /// DEMO: twee belangrijke updates, na 15 seconden en na 2 minuten.
  static void _demo() {
    Timer(const Duration(seconds: 15), () {
      belangrijk(
        1,
        t('EXTRA WATERPUNTEN OPEN'),
        t(
          'Door de warmte zijn extra tappunten geopend naast RED en BLUE. Drink voldoende.',
        ),
      );
    });
    Timer(const Duration(minutes: 2), () {
      belangrijk(
        2,
        t('UITGANG LINKS TIJDELIJK DRUK'),
        t('Gebruik na de show bij voorkeur de uitgang aan de rechterkant.'),
      );
    });
  }

  /// Een belangrijke update als melding op je telefoon
  /// (alleen als 'BELANGRIJK' aan staat bij de bel-knop van NIEUWS).
  static Future<void> belangrijk(int id, String titel, String tekst) async {
    if (!_klaar || !Instellingen.aan('BELANGRIJK')) return;
    try {
      await _plugin.show(
        id,
        titel,
        tekst,
        NotificationDetails(
          android: AndroidNotificationDetails(
            'belangrijk',
            t('Belangrijke updates'),
            channelDescription: t(
              'Belangrijke updates van het festival, zoals drukte en veiligheid.',
            ),
            importance: Importance.high,
            priority: Priority.high,
            color: const Color(0xFFFF2134), // DEFQON-rood
            styleInformation: BigTextStyleInformation(tekst),
          ),
        ),
      );
    } on Object catch (fout) {
      debugPrint('Melding kon niet worden getoond: $fout');
    }
  }
}
