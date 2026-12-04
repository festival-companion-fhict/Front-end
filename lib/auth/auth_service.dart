import 'auth_service_stub.dart'
    if (dart.library.io) 'auth_service_msal.dart'
    as implementation;
import 'auth_types.dart';

export 'auth_types.dart';

final AuthService authService = implementation.createAuthService();
