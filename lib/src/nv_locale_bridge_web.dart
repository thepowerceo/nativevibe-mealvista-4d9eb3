// nv:locale-bridge-web-v4.1
// Web-only bridge impl. ONLY file in the generated app that imports
// dart:html / dart:js_util. Selected by lib/src/nv_locale_bridge.dart's
// conditional export when targeting web (dart.library.html).
import 'dart:html' as html show window;
import 'dart:js_util' as js_util;

typedef NvBridgeMessageHandler = void Function(String? type, String? requestId, String? localeCode);

abstract class NvBridge {
  static String? readBootLangParam() {
    try {
      final href = html.window.location.href;
      final uri = Uri.parse(href);
      final code = uri.queryParameters['lang'];
      if (code == null || code.isEmpty) return null;
      return code;
    } catch (_) {
      return null;
    }
  }

  static void installMessageListener(NvBridgeMessageHandler handler) {
    try {
      html.window.addEventListener('message', (event) {
        try {
          final raw = js_util.getProperty(event, 'data');
          if (raw == null) return;
          final rawObject = raw as Object;
          String? _str(String key) {
            try {
              final v = js_util.getProperty(rawObject, key);
              return v is String ? v : (v == null ? null : v.toString());
            } catch (_) { return null; }
          }
          handler(_str('type'), _str('requestId'), _str('locale'));
        } catch (_) {/* swallow */}
      });
    } catch (_) {/* DOM unavailable â non-iframe web tests */}
  }

  static void postToParent(Map<String, dynamic> payload) {
    try {
      html.window.parent?.postMessage(payload, '*');
    } catch (_) {/* swallow */}
  }

  static void publishProbe({String? current, List<String> supported = const <String>[], bool ready = true}) {
    try {
      js_util.setProperty(html.window, '__nv_locale_current__', current);
      js_util.setProperty(html.window, '__nv_locale_supported__', supported);
      js_util.setProperty(html.window, '__nv_locale_controller_ready__', ready);
    } catch (_) {/* swallow */}
  }
}
