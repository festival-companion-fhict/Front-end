class EntraAuthConfig {
  const EntraAuthConfig({
    required this.clientId,
    required this.redirectUri,
    required this.scopesText,
  });

  static const fromEnvironment = EntraAuthConfig(
    clientId: String.fromEnvironment('ENTRA_CLIENT_ID'),
    redirectUri: String.fromEnvironment('ENTRA_REDIRECT_URI'),
    scopesText: String.fromEnvironment('ENTRA_SCOPES'),
  );

  final String clientId;
  final String redirectUri;
  final String scopesText;

  List<String> get scopes => scopesText
      .split(RegExp(r'[, \t\r\n]+'))
      .where((scope) => scope.isNotEmpty)
      .toList(growable: false);

  List<String> get configurationIssues {
    final issues = <String>[];
    if (clientId.trim().isEmpty) issues.add('ENTRA_CLIENT_ID');

    final redirect = Uri.tryParse(redirectUri);
    if (redirect == null ||
        redirect.scheme != 'msauth' ||
        redirect.host.isEmpty ||
        redirect.path == '/') {
      issues.add('ENTRA_REDIRECT_URI');
    }

    if (scopes.isEmpty) issues.add('ENTRA_SCOPES');
    return List.unmodifiable(issues);
  }

  bool get isConfigured => configurationIssues.isEmpty;
}

class AuthIdentity {
  const AuthIdentity({
    required this.id,
    required this.username,
    required this.displayName,
  });

  final String id;
  final String username;
  final String displayName;
}

abstract interface class AuthService {
  bool get supportsCurrentPlatform;

  Future<AuthIdentity?> restore();
  Future<AuthIdentity> signIn();
  Future<void> signOut();
  Future<String?> accessToken();
}

class AuthFailure implements Exception {
  const AuthFailure(this.message, {this.cancelled = false});

  final String message;
  final bool cancelled;
}
