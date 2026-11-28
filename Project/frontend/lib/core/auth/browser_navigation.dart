import 'browser_navigation_stub.dart'
    if (dart.library.js_interop) 'browser_navigation_web.dart';

void redirectToExternalUrl(String url) => redirectToExternalUrlImpl(url);
