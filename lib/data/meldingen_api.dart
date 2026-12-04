import 'dart:convert';

import 'package:http/http.dart' as http;

import '../auth/auth_service.dart';
import 'live_locatie.dart';

const _apiUrl =
    'https://func-festival-api.azurewebsites.net/api/meldingen';

/// Stuurt een melding naar de API. Geeft true terug als het gelukt is (201).
Future<bool> verstuurMelding({
  required String type,
  String beschrijving = '',
  bool metLocatie = true,
}) async {
  final body = <String, dynamic>{'type': type};
  final omschrijving = beschrijving.trim();
  if (omschrijving.isNotEmpty) body['beschrijving'] = omschrijving;
  if (metLocatie && LiveLocatie.lat != null && LiveLocatie.lon != null) {
    body['lat'] = LiveLocatie.lat;
    body['lon'] = LiveLocatie.lon;
  }

  final token = await authService.accessToken();
  try {
    final antwoord = await http.post(
      Uri.parse(_apiUrl),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );
    return antwoord.statusCode == 201;
  } catch (_) {
    return false;
  }
}
