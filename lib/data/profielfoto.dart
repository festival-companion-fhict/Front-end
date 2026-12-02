import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// De profielfoto van de gebruiker.
/// Wordt bewaard op de telefoon zelf (niet in de database).
class Profielfoto {
  /// De foto, of null als er nog geen foto is.
  /// Widgets luisteren hiernaar en passen zich meteen aan.
  static final foto = ValueNotifier<Uint8List?>(null);

  static const _sleutel = 'fb-profielfoto';

  /// Zolang je zelf geen foto kiest: een willekeurige kat van cataas.com.
  /// Elke keer dat de app opstart een andere kat. Het getal achter 'kat='
  /// zorgt dat de telefoon niet steeds dezelfde kat uit z'n geheugen pakt.
  /// (Let op: gebruik niet 'r=', dat betekent bij cataas iets anders.)
  static final _start = Random().nextInt(1 << 30);
  static final katUrl = katVoor('ik');

  /// Een eigen kat voor iemand (bijv. een vriend in je squad).
  /// Dezelfde naam = dezelfde kat, zolang de app open is.
  static String katVoor(String naam) =>
      'https://cataas.com/cat?type=square&width=300&kat=${(_start + naam.hashCode).abs()}';

  /// Bij het opstarten: bewaarde foto ophalen.
  static Future<void> laad() async {
    final prefs = await SharedPreferences.getInstance();
    final tekst = prefs.getString(_sleutel);
    if (tekst != null) foto.value = base64Decode(tekst);
  }

  /// Foto kiezen met de camera of uit de galerij.
  /// Geeft true terug als er een foto gekozen is.
  static Future<bool> kies(ImageSource bron) async {
    final bestand = await ImagePicker().pickImage(
      source: bron,
      maxWidth: 600, // klein houden: het is maar een profielfoto
      imageQuality: 80,
      preferredCameraDevice: CameraDevice.front,
    );
    if (bestand == null) return false; // niets gekozen
    final bytes = await bestand.readAsBytes();
    foto.value = bytes;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sleutel, base64Encode(bytes));
    return true;
  }

  /// Foto weghalen.
  static Future<void> verwijder() async {
    foto.value = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sleutel);
  }
}
