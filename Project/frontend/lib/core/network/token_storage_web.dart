import 'package:web/web.dart' as web;
import 'token_storage.dart';

class WebSessionTokenStorage implements TokenStorage {
  static const _kAccess = 'kost_access_token';
  static const _kRefresh = 'kost_refresh_token';
  static const _kId = 'kost_id_token';
  static const _kBuilding = 'kost_active_building_id';
  static const _kPkce = 'kost_pkce_verifier';

  @override
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
    String? idToken,
  }) async {
    web.window.sessionStorage.setItem(_kAccess, accessToken);
    if (refreshToken != null) {
      web.window.sessionStorage.setItem(_kRefresh, refreshToken);
    }
    if (idToken != null) {
      web.window.sessionStorage.setItem(_kId, idToken);
    }
  }

  @override
  Future<String?> getAccessToken() async =>
      web.window.sessionStorage.getItem(_kAccess);

  @override
  Future<String?> getIdToken() async => web.window.sessionStorage.getItem(_kId);

  @override
  Future<void> saveActiveBuildingId(String? buildingId) async {
    if (buildingId == null) {
      web.window.sessionStorage.removeItem(_kBuilding);
    } else {
      web.window.sessionStorage.setItem(_kBuilding, buildingId);
    }
  }

  @override
  Future<String?> getActiveBuildingId() async =>
      web.window.sessionStorage.getItem(_kBuilding);

  @override
  Future<void> savePkceVerifier(String verifier) async {
    web.window.sessionStorage.setItem(_kPkce, verifier);
  }

  @override
  Future<String?> takePkceVerifier() async {
    final val = web.window.sessionStorage.getItem(_kPkce);
    web.window.sessionStorage.removeItem(_kPkce);
    return val;
  }

  @override
  Future<void> clear() async {
    web.window.sessionStorage.removeItem(_kAccess);
    web.window.sessionStorage.removeItem(_kRefresh);
    web.window.sessionStorage.removeItem(_kId);
    web.window.sessionStorage.removeItem(_kBuilding);
    web.window.sessionStorage.removeItem(_kPkce);
  }
}

TokenStorage createTokenStorageImpl() => WebSessionTokenStorage();
