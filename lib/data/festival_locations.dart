import 'dart:convert';

import 'package:http/http.dart' as http;

const _locationsUrl =
    'https://func-festival-api.azurewebsites.net/api/locaties';

class FestivalLocation {
  const FestivalLocation({
    required this.id,
    required this.name,
    required this.type,
    required this.latitude,
    required this.longitude,
    required this.description,
  });

  factory FestivalLocation.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['naam'];
    final type = json['type'];
    final latitude = json['lat'];
    final longitude = json['lon'];
    final description = json['omschrijving'];
    if (id is! num ||
        name is! String ||
        name.isEmpty ||
        type is! String ||
        type.isEmpty ||
        latitude is! num ||
        longitude is! num ||
        (description != null && description is! String)) {
      throw const FormatException('Invalid festival location record.');
    }

    final lat = latitude.toDouble();
    final lon = longitude.toDouble();
    if (!lat.isFinite ||
        !lon.isFinite ||
        lat < -90 ||
        lat > 90 ||
        lon < -180 ||
        lon > 180) {
      throw const FormatException('Invalid festival location coordinates.');
    }

    return FestivalLocation(
      id: id.toInt(),
      name: name,
      type: type.toUpperCase(),
      latitude: lat,
      longitude: lon,
      description: description as String? ?? '',
    );
  }

  final int id;
  final String name;
  final String type;
  final double latitude;
  final double longitude;
  final String description;
}

List<FestivalLocation> parseFestivalLocations(Object? decoded) {
  if (decoded is! List) {
    throw const FormatException('Locations API returned an unexpected format.');
  }
  return decoded.map((item) {
    if (item is! Map<String, dynamic>) {
      throw const FormatException('Locations API returned an invalid record.');
    }
    return FestivalLocation.fromJson(item);
  }).toList();
}

Future<List<FestivalLocation>> laadFestivalLocaties() async {
  final response = await http
      .get(Uri.parse(_locationsUrl))
      .timeout(const Duration(seconds: 15));
  if (response.statusCode != 200) {
    throw Exception('Locations API returned status ${response.statusCode}.');
  }
  return parseFestivalLocations(jsonDecode(response.body));
}
