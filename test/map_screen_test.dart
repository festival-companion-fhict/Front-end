import 'package:defqon_app/screens/map_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows an explicit location control without a fixed marker', (
    tester,
  ) async {
    await tester.pumpWidget(MaterialApp(home: MapScreen(go: (_) {})));

    expect(find.byTooltip('VOLG MIJN LOCATIE'), findsOneWidget);
    expect(find.byKey(const ValueKey('user-location-marker')), findsNothing);
  });
}
