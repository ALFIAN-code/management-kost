import 'package:dio/dio.dart';

String extractServerErrorMessage(Object error) {
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map<String, dynamic>) {
      final baseMessage = data['message']?.toString();
      final errors = data['errors'];
      if (errors is Map<String, dynamic> && errors.isNotEmpty) {
        final details = errors.values
            .expand((v) => v is List ? v : [v])
            .map((e) => e.toString())
            .join('; ');
        if (details.isNotEmpty) {
          return baseMessage != null && baseMessage.isNotEmpty
              ? '$baseMessage: $details'
              : details;
        }
      }
      if (baseMessage != null && baseMessage.isNotEmpty) {
        return baseMessage;
      }
    }
    if (error.message != null && error.message!.isNotEmpty) {
      return error.message!;
    }
  }
  return error.toString();
}
