import 'package:shared_preferences/shared_preferences.dart';

import '../auth/auth_service.dart';

/// De MSAL-identiteit die de festivalapp gebruikt.
class Account {
  Account._();

  static bool ingelogd = false;
  static String id = '';
  static String username = '';
  static String displayName = '';
  static String? authError;

  /// Bestaande schermen gebruiken dit veld als squad- en meldingsidentiteit.
  static String get email => username;
  static set email(String value) => username = value;

  static String get eersteRegel =>
      (displayName.isEmpty ? username : displayName).toUpperCase();

  static String get tweedeRegel =>
      username.isEmpty || username.toLowerCase() == displayName.toLowerCase()
      ? ''
      : username.toUpperCase();

  static String get volledigeNaam =>
      displayName.isEmpty ? username : displayName;

  static String get voorletters {
    final value = (displayName.isEmpty ? username : displayName).trim();
    if (value.isEmpty) return '';
    final parts = value.split(RegExp(r'\s+'));
    if (parts.length > 1) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return value.substring(0, value.length > 1 ? 2 : 1).toUpperCase();
  }

  /// Herstelt alleen de accountidentiteit uit MSAL; voorkeuren blijven lokaal.
  static Future<void> laad() async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in const [
      'fb-ingelogd',
      'fb-email',
      'fb-voornaam',
      'fb-tussenvoegsel',
      'fb-achternaam',
    ]) {
      await prefs.remove(key);
    }

    authError = null;
    try {
      _set(await authService.restore());
    } on AuthFailure catch (error) {
      _set(null);
      authError = error.message;
    }
  }

  static Future<void> inloggen() async {
    authError = null;
    try {
      _set(await authService.signIn());
    } on AuthFailure catch (error) {
      authError = error.message;
      rethrow;
    }
  }

  static Future<void> uitloggen() async {
    await authService.signOut();
    _set(null);
  }

  static void _set(AuthIdentity? identity) {
    ingelogd = identity != null;
    id = identity?.id ?? '';
    username = identity?.username ?? '';
    displayName = identity?.displayName ?? '';
  }
}
