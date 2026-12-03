import 'package:defqon_app/data/festival_locations.dart';
import 'package:defqon_app/data/map_coordinates.dart';
import 'package:defqon_app/widgets/festival_kaart.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses API location records and maps their coordinates to pins', () {
    final locations = parseFestivalLocations([
      {
        'id': 3,
        'naam': 'WC Zuid',
        'type': 'WC',
        'lat': 52.435282,
        'lon': 5.758939,
        'omschrijving': 'Toiletten in het zuiden van het terrein.',
      },
    ]);

    expect(locations, hasLength(1));
    final pin = KaartPunt.vanafLocatie(locations.single);
    expect(pin, isNotNull);
    expect(pin!.soort, 'WC');
    expect(pin.titel, 'WC Zuid');
    expect(pin.plek.dx, inInclusiveRange(0, festivalMapWidth));
    expect(pin.plek.dy, inInclusiveRange(0, festivalMapHeight));
  });

  test('rejects invalid location records and coordinates', () {
    expect(() => parseFestivalLocations({}), throwsFormatException);
    expect(
      () => parseFestivalLocations([
        {
          'id': 1,
          'naam': 'Outside',
          'type': 'WC',
          'lat': 120,
          'lon': 5,
          'omschrijving': '',
        },
      ]),
      throwsFormatException,
    );
  });
}
