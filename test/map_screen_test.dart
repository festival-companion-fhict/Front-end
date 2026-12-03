import 'dart:convert';

import 'package:defqon_app/data/account.dart';
import 'package:defqon_app/data/festival_locations.dart';
import 'package:defqon_app/data/squad_data.dart';
import 'package:defqon_app/screens/crew_screen.dart';
import 'package:defqon_app/screens/map_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('shows an explicit location control without a fixed marker', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MapScreen(go: (_) {}, loadLocations: () async => const []),
        ),
      ),
    );

    expect(find.byTooltip('VOLG MIJN LOCATIE'), findsOneWidget);
    expect(find.byKey(const ValueKey('user-location-marker')), findsNothing);
  });

  testWidgets('searching for an API location opens its map details', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MapScreen(
            go: (_) {},
            loadLocations: () async => const [
              FestivalLocation(
                id: 10,
                name: 'Foodtruck Friet',
                type: 'FOOD',
                latitude: 52.43553,
                longitude: 5.753725,
                description: 'Friet bij de zuidelijke ingang.',
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('ZOEKEN'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Friet');
    await tester.pumpAndSettle();
    expect(find.text('Foodtruck Friet'), findsOneWidget);

    await tester.tap(find.text('Foodtruck Friet'));
    await tester.pumpAndSettle();
    expect(find.text('Friet bij de zuidelijke ingang.'), findsOneWidget);
  });

  testWidgets('demo squad marker moves to a different API location every 15s', (
    tester,
  ) async {
    Account.email = 'jij';
    SharedPreferences.setMockInitialValues({
      'squads': jsonEncode({
        Squad.demoCode: [
          {'email': 'jij', 'naam': 'ME'},
          {'email': 'test-demo', 'naam': 'DEMO'},
        ],
      }),
    });
    await Squad.laad();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MapScreen(
            go: (_) {},
            loadLocations: () async => const [
              FestivalLocation(
                id: 1,
                name: 'Waterpunt Noord',
                type: 'WATER',
                latitude: 52.43553,
                longitude: 5.753725,
                description: '',
              ),
              FestivalLocation(
                id: 2,
                name: 'WC Zuid',
                type: 'WC',
                latitude: 52.435282,
                longitude: 5.758939,
                description: '',
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final markerKey = ValueKey('demo-location-test-demo');
    final firstLocation = tester
        .widget<Tooltip>(find.byKey(markerKey))
        .message!;
    await tester.pump(const Duration(seconds: 15));
    final nextLocation = tester.widget<Tooltip>(find.byKey(markerKey)).message!;
    final latestLocation = nextLocation.split(' · ').last;

    expect(firstLocation, isNot(nextLocation));

    await tester.pumpWidget(MaterialApp(home: CrewScreen(go: (_) {})));
    await tester.pumpAndSettle();
    expect(find.text(latestLocation), findsWidgets);

    final demoMember = Squad.leden.firstWhere(
      (member) => member.demoId == 'test-demo',
    );
    await tester.pump(const Duration(seconds: 15));
    await tester.pumpAndSettle();
    final updatedLocation = Squad.locatieVan(demoMember);
    expect(updatedLocation, isNot(latestLocation));
    expect(find.text(updatedLocation), findsWidgets);

    await tester.ensureVisible(find.text('DEMO'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('DEMO'));
    await tester.pumpAndSettle();
    expect(find.text(updatedLocation), findsWidgets);
    await tester.tap(find.text('TOON OP KAART'));
    await tester.pumpAndSettle();
    expect(kaartStartSelectie, updatedLocation);

    Squad.stopDemoLocatiesVolgen();
    Account.email = '';
  });
}
