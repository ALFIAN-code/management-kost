import 'package:dio/dio.dart';
import '../config/app_env.dart';
import 'token_storage.dart';

class DioClient {
  DioClient(this._tokenStorage)
    : dio = Dio(
        BaseOptions(
          baseUrl: AppEnv.apiBaseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokenStorage.getAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          final buildingId = await _tokenStorage.getActiveBuildingId();
          if (buildingId != null && buildingId.isNotEmpty) {
            options.headers['X-Building-ID'] = buildingId;
          }
          handler.next(options);
        },
      ),
    );
  }

  final TokenStorage _tokenStorage;
  final Dio dio;
}
