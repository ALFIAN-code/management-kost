class AppEnv {
  AppEnv._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000/api/v1',
  );

  static const String keycloakIssuerUrl = String.fromEnvironment(
    'KEYCLOAK_ISSUER_URL',
    defaultValue: 'http://localhost:8080/realms/kost-management',
  );

  static const String keycloakClientId = String.fromEnvironment(
    'KEYCLOAK_CLIENT_ID',
    defaultValue: 'kost-web',
  );

  static const String appRedirectUri = String.fromEnvironment(
    'APP_REDIRECT_URI',
    defaultValue: 'http://localhost:8081/auth/callback',
  );

  static const String postLogoutRedirectUri = String.fromEnvironment(
    'APP_LOGOUT_REDIRECT_URI',
    defaultValue: 'http://localhost:8081/login',
  );
}
