import 'package:macro_muse/src/nv_locale_bridge_web.dart';
// nv:locale-bridge-stub-v4.1
// Stub bridge used on iOS, Android, macOS, Windows, Linux, and Dart VM
// tests. Every entry point is a no-op so the controller in main.dart can
// call NvBridge.* unconditionally without any platform check.
typedef NvBridgeMessageHandler = void Function(String? type, String? requestId, String? localeCode);

abstract class NvBridge {
  /// Read `?lang=` from the iframe URL. Always null on native.
  static String? readBootLangParam() => null;

  /// Register a postMessage listener. No-op on native.
  static void installMessageListener(NvBridgeMessageHandler handler) {}

  /// postMessage back to window.parent. No-op on native.
  static void postToParent(Map<String, dynamic> payload) {}

  /// Publish the locale probe on window.__nv_locale_*__. No-op on native.
  static void publishProbe({String? current, List<String> supported = const <String>[], bool ready = true}) {}
}
