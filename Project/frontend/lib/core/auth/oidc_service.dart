import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';

import '../config/app_env.dart';
import '../error/exceptions.dart';
import '../network/token_storage.dart';
import 'browser_navigation.dart';

class OidcService {
  OidcService({required TokenStorage tokenStorage, Dio? httpClient})
    : _tokenStorage = tokenStorage,
      _http = httpClient ?? Dio();

  final TokenStorage _tokenStorage;
  final Dio _http;

  String get _authEndpoint =>
      '${AppEnv.keycloakIssuerUrl}/protocol/openid-connect/auth';
  String get _tokenEndpoint =>
      '${AppEnv.keycloakIssuerUrl}/protocol/openid-connect/token';
  String get _logoutEndpoint =>
      '${AppEnv.keycloakIssuerUrl}/protocol/openid-connect/logout';

  Future<void> startLogin() async {
    final verifier = _generateCodeVerifier();
    await _tokenStorage.savePkceVerifier(verifier);

    final challenge = _generateCodeChallenge(verifier);
    final uri = Uri.parse(_authEndpoint).replace(
      queryParameters: {
        'client_id': AppEnv.keycloakClientId,
        'redirect_uri': AppEnv.appRedirectUri,
        'response_type': 'code',
        'scope': 'openid profile email',
        'code_challenge': challenge,
        'code_challenge_method': 'S256',
      },
    );

    redirectToExternalUrl(uri.toString());
  }

  Future<void> exchangeCodeForTokens(String code) async {
    final verifier = await _tokenStorage.takePkceVerifier();
    if (verifier == null || verifier.isEmpty) {
      throw const AuthException(
        'PKCE verifier tidak ditemukan. Silakan ulangi proses login.',
      );
    }

    final response = await _http.post<Map<String, dynamic>>(
      _tokenEndpoint,
      data: {
        'grant_type': 'authorization_code',
        'client_id': AppEnv.keycloakClientId,
        'code': code,
        'redirect_uri': AppEnv.appRedirectUri,
        'code_verifier': verifier,
      },
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );

    final payload = response.data ?? {};
    final accessToken = payload['access_token']?.toString();
    if (accessToken == null || accessToken.isEmpty) {
      throw const AuthException('Access token tidak diterima dari Keycloak');
    }

    await _tokenStorage.saveTokens(
      accessToken: accessToken,
      refreshToken: payload['refresh_token']?.toString(),
      idToken: payload['id_token']?.toString(),
    );
  }

  Future<void> logout() async {
    final idToken = await _tokenStorage.getIdToken();
    await _tokenStorage.clear();

    final uri = Uri.parse(_logoutEndpoint).replace(
      queryParameters: {
        'client_id': AppEnv.keycloakClientId,
        'post_logout_redirect_uri': AppEnv.postLogoutRedirectUri,
        if (idToken != null && idToken.isNotEmpty) 'id_token_hint': idToken,
      },
    );

    redirectToExternalUrl(uri.toString());
  }

  String _generateCodeVerifier() {
    const charset =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';
    final random = Random.secure();
    return List.generate(
      64,
      (_) => charset[random.nextInt(charset.length)],
    ).join();
  }

  String _generateCodeChallenge(String verifier) {
    final bytes = utf8.encode(verifier);
    final digest = sha256.convert(bytes);
    return base64UrlEncode(digest.bytes).replaceAll('=', '');
  }
}
