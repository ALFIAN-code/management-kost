import 'token_storage_stub.dart'
    if (dart.library.js_interop) 'token_storage_web.dart';

abstract class TokenStorage {
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
    String? idToken,
  });
  Future<String?> getAccessToken();
  Future<String?> getIdToken();
  Future<void> saveActiveBuildingId(String? buildingId);
  Future<String?> getActiveBuildingId();
  Future<void> savePkceVerifier(String verifier);
  Future<String?> takePkceVerifier();
  Future<void> clear();
}

class InMemoryTokenStorage implements TokenStorage {
  String? _accessToken;
  String? _idToken;
  String? _buildingId;
  String? _pkceVerifier;

  @override
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
    String? idToken,
  }) async {
    _accessToken = accessToken;
    _idToken = idToken;
  }

  @override
  Future<String?> getAccessToken() async => _accessToken;

  @override
  Future<String?> getIdToken() async => _idToken;

  @override
  Future<void> saveActiveBuildingId(String? buildingId) async {
    _buildingId = buildingId;
  }

  @override
  Future<String?> getActiveBuildingId() async => _buildingId;

  @override
  Future<void> savePkceVerifier(String verifier) async {
    _pkceVerifier = verifier;
  }

  @override
  Future<String?> takePkceVerifier() async {
    final val = _pkceVerifier;
    _pkceVerifier = null;
    return val;
  }

  @override
  Future<void> clear() async {
    _accessToken = null;
    _idToken = null;
    _buildingId = null;
    _pkceVerifier = null;
  }
}

TokenStorage createPlatformTokenStorage() => createTokenStorageImpl();
