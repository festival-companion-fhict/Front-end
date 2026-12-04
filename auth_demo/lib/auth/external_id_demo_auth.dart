import 'package:msal_auth/msal_auth.dart';

import '../auth_config.dart';

class ExternalIdDemoAuth {
  SingleAccountPca? _publicClient;

  Future<DemoAuthSession> signIn(EntraAuthConfig config) async {
    final publicClient = await SingleAccountPca.create(
      clientId: config.clientId,
      androidConfig: AndroidConfig(
        configFilePath: 'assets/msal_config.json',
        redirectUri: config.redirectUri,
      ),
    );
    _publicClient = publicClient;

    final result = await publicClient.acquireToken(scopes: config.scopes);
    return DemoAuthSession(
      displayName:
          result.account.name ?? result.account.username ?? 'Signed in',
      expiresOn: result.expiresOn,
      grantedScopes: result.scopes,
    );
  }

  Future<void> signOut() async {
    final publicClient = _publicClient;
    if (publicClient == null) {
      return;
    }

    final signedOut = await publicClient.signOut();
    if (!signedOut) {
      throw StateError('MSAL did not sign out the current account.');
    }
    _publicClient = null;
  }
}

class DemoAuthSession {
  const DemoAuthSession({
    required this.displayName,
    required this.expiresOn,
    required this.grantedScopes,
  });

  final String displayName;
  final DateTime expiresOn;
  final List<String> grantedScopes;
}
