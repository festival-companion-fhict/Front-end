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

  /// Bij het starten van de app: weten we nog wie er was ingelogd?
  static Future<void> laad() async {
    final prefs = await SharedPreferences.getInstance();
    ingelogd = prefs.getBool('fb-ingelogd') ?? false;
    email = prefs.getString('fb-email') ?? '';
  }

  static Future<void> inloggen(String nieuwEmail) async {
    ingelogd = true;
    email = nieuwEmail.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('fb-ingelogd', true);
    await prefs.setString('fb-email', email);
  }

  static Future<void> uitloggen() async {
    ingelogd = false;
    email = '';
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('fb-ingelogd');
    await prefs.remove('fb-email');
  }
}
