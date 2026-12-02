import 'package:shared_preferences/shared_preferences.dart';

/// Wie er is ingelogd.
///
/// DEMO: er wordt nog niets gecontroleerd. Elk e-mailadres met een wachtwoord
/// werkt, en we onthouden alleen het e-mailadres op de telefoon.
/// Later koppelt de backend dit aan de database (echte accounts).
class Account {
  Account._();

  static bool ingelogd = false;
  static String email = '';
  static String voornaam = '';
  static String tussenvoegsel = ''; // bijv. 'van der' (mag leeg)
  static String achternaam = '';

  /// Bijv. 'EMI' (groot in het profielmenu).
  static String get eersteRegel =>
      voornaam.isEmpty ? 'LOREM' : voornaam.toUpperCase();

  /// Bijv. 'VAN DER BERG' (onder je voornaam).
  static String get tweedeRegel => achternaam.isEmpty
      ? 'IPSUM'
      : [
          tussenvoegsel,
          achternaam,
        ].where((d) => d.isNotEmpty).join(' ').toUpperCase();

  /// Bijv. 'EMI VAN DER BERG' (op je ticket).
  static String get volledigeNaam => '$eersteRegel $tweedeRegel';

  /// Voorletters zonder tussenvoegsel, bijv. 'EB'.
  static String get voorletters {
    final v = eersteRegel.isEmpty ? '' : eersteRegel[0];
    final a = achternaam.isEmpty ? 'I' : achternaam.toUpperCase()[0];
    return '$v$a';
  }

  /// Bij het starten van de app: weten we nog wie er was ingelogd?
  static Future<void> laad() async {
    final prefs = await SharedPreferences.getInstance();
    ingelogd = prefs.getBool('fb-ingelogd') ?? false;
    email = prefs.getString('fb-email') ?? '';
    voornaam = prefs.getString('fb-voornaam') ?? '';
    tussenvoegsel = prefs.getString('fb-tussenvoegsel') ?? '';
    achternaam = prefs.getString('fb-achternaam') ?? '';
  }

  /// LATER (database): stuur dit naar de backend in plaats van alleen
  /// op de telefoon te bewaren.
  static Future<void> inloggen(
    String nieuwEmail, {
    required String voor,
    String tussen = '',
    required String achter,
  }) async {
    ingelogd = true;
    email = nieuwEmail.trim();
    voornaam = voor.trim();
    tussenvoegsel = tussen.trim();
    achternaam = achter.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('fb-ingelogd', true);
    await prefs.setString('fb-email', email);
    await prefs.setString('fb-voornaam', voornaam);
    await prefs.setString('fb-tussenvoegsel', tussenvoegsel);
    await prefs.setString('fb-achternaam', achternaam);
  }

  static Future<void> uitloggen() async {
    ingelogd = false;
    email = '';
    voornaam = '';
    tussenvoegsel = '';
    achternaam = '';
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('fb-ingelogd');
    await prefs.remove('fb-email');
    await prefs.remove('fb-voornaam');
    await prefs.remove('fb-tussenvoegsel');
    await prefs.remove('fb-achternaam');
  }
}
