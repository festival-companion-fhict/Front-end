import 'package:entra_auth_demo/auth_config.dart';
import 'package:entra_auth_demo/screens/auth_demo_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('requires the client ID, MSAL redirect URI, and API scopes', () {
    const config = EntraAuthConfig(
      clientId: '',
      redirectUri: 'https://not-an-msal-redirect',
      scopesText: '',
    );

    expect(config.isConfigured, isFalse);
    expect(
      config.configurationIssues,
      containsAll([
        'ENTRA_CLIENT_ID',
        'ENTRA_REDIRECT_URI (must be the Android MSAL redirect URI)',
        'ENTRA_SCOPES (at least one scope)',
      ]),
    );
  });

  test('accepts an Android MSAL redirect and configured scopes', () {
    const config = EntraAuthConfig(
      clientId: 'demo-client-id',
      redirectUri: 'msauth://nl.fhict.entra_auth_demo/AbCdEf123%3D',
      scopesText: 'openid profile api://demo-api/access_as_user',
    );

    expect(config.isConfigured, isTrue);
    expect(config.configurationIssues, isEmpty);
    expect(config.scopes, [
      'openid',
      'profile',
      'api://demo-api/access_as_user',
    ]);
  });

  testWidgets('keeps sign-in disabled until configuration is provided', (
    tester,
  ) async {
    const config = EntraAuthConfig(
      clientId: '',
      redirectUri: '',
      scopesText: '',
    );

    await tester.pumpWidget(
      const MaterialApp(home: AuthDemoScreen(config: config)),
    );

    expect(find.text('Configuration required'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byKey(const Key('sign-in'))).onPressed,
      isNull,
    );
  });
}
