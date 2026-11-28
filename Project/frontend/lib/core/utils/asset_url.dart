import '../config/app_env.dart';

String resolveBackendAssetUrl(String url) {
  final trimmed = url.trim();
  if (trimmed.isEmpty) return '';
  if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
    return trimmed;
  }
  final apiUri = Uri.parse(AppEnv.apiBaseUrl);
  final path = trimmed.startsWith('/') ? trimmed : '/$trimmed';
  return '${apiUri.origin}$path';
}
