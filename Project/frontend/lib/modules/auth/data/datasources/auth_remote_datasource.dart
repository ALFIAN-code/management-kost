import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/dio_client.dart';
import '../models/auth_user_model.dart';

class AuthRemoteDatasource {
  const AuthRemoteDatasource(this._dioClient);

  final DioClient _dioClient;

  Future<AuthUserModel> fetchMe() async {
    final response = await _dioClient.dio.get<Map<String, dynamic>>('/auth/me');
    final body = response.data;
    if (body == null) {
      throw const ServerException(message: 'Respons server kosong');
    }

    final parsed = ApiResponse<AuthUserModel>.fromJson(
      body,
      (raw) => AuthUserModel.fromJson(raw as Map<String, dynamic>),
    );

    if (!parsed.status || parsed.data == null) {
      throw ServerException(
        message: parsed.message,
        statusCode: response.statusCode,
        errors: parsed.errors,
      );
    }

    return parsed.data!;
  }
}
