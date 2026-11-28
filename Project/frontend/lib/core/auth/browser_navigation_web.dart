import 'package:web/web.dart' as web;

void redirectToExternalUrlImpl(String url) {
  web.window.location.href = url;
}
