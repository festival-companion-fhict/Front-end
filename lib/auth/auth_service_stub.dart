import 'auth_types.dart';

AuthService createAuthService() => const _UnsupportedAuthService();

class _UnsupportedAuthService implements AuthService {
  const _UnsupportedAuthService();

  @override
  bool get supportsCurrentPlatform => false;

  @override
  Future<AuthIdentity?> restore() async => null;

  @override
  Future<AuthIdentity> signIn() => Future.error(
    const AuthFailure(
      'Microsoft sign-in is currently supported only on Android.',
    ),
  );

  @override
  Future<void> signOut() => Future.error(
    const AuthFailure(
      'Microsoft sign-out is currently supported only on Android.',
    ),
  );

  @override
  Future<String?> accessToken() async => null;
}
