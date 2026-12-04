import 'dart:io';

import 'package:msal_auth/msal_auth.dart';

import 'auth_types.dart';

AuthService createAuthService() => _MsalAuthService();

class _MsalAuthService implements AuthService {
  static const _config = EntraAuthConfig.fromEnvironment;

  SingleAccountPca? _publicClient;

  @override
  bool get supportsCurrentPlatform => Platform.isAndroid;

  Future<SingleAccountPca> _client() async {
    if (!supportsCurrentPlatform) {
      throw const AuthFailure(
        'Microsoft sign-in is currently supported only on Android.',
      );
    }
    if (!_config.isConfigured) {
      throw AuthFailure(
        'Missing MSAL configuration: ${_config.configurationIssues.join(', ')}',
      );
    }
    final existingClient = _publicClient;
    if (existingClient != null) return existingClient;

    try {
      return _publicClient = await SingleAccountPca.create(
        clientId: _config.clientId,
        androidConfig: AndroidConfig(
          configFilePath: 'assets/msal_config.json',
          redirectUri: _config.redirectUri,
        ),
      );
    } on MsalException catch (error) {
      throw AuthFailure('MSAL initialization failed: ${error.message}');
    }
  }

  @override
  Future<AuthIdentity?> restore() async {
    if (!supportsCurrentPlatform || !_config.isConfigured) return null;

    try {
      return _toIdentity(await (await _client()).currentAccount);
    } on MsalNoCurrentAccountException {
      return null;
    } on MsalException catch (error) {
      throw AuthFailure('Could not restore the MSAL account: ${error.message}');
    }
  }

  @override
  Future<AuthIdentity> signIn() async {
    try {
      final result = await (await _client()).acquireToken(
        scopes: _config.scopes,
        prompt: Prompt.selectAccount,
      );
      return _toIdentity(result.account);
    } on MsalUserCancelException {
      throw const AuthFailure(
        'Microsoft sign-in was cancelled.',
        cancelled: true,
      );
    } on MsalException catch (error) {
      throw AuthFailure(error.message);
    }
  }

  @override
  Future<void> signOut() async {
    final client = await _client();
    try {
      final signedOut = await client.signOut();
      if (!signedOut) {
        throw const AuthFailure('MSAL did not sign out the current account.');
      }
      _publicClient = null;
    } on MsalException catch (error) {
      throw AuthFailure(error.message);
    }
  }

  @override
  Future<String?> accessToken() async {
    if (!supportsCurrentPlatform || !_config.isConfigured) return null;
    try {
      final result = await (await _client()).acquireTokenSilent(
        scopes: _config.scopes,
      );
      return result.accessToken;
    } on MsalException {
      return null;
    }
  }

  AuthIdentity _toIdentity(Account account) => AuthIdentity(
    id: account.id,
    username: account.username?.trim() ?? '',
    displayName: account.name?.trim().isNotEmpty == true
        ? account.name!.trim()
        : account.username?.trim() ?? '',
  );
}
