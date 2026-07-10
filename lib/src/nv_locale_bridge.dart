// nv:locale-bridge-facade-v4
// NativeVibe locale bridge facade. main.dart imports this file ONLY; the
// real implementation is chosen at compile time via the conditional
// export below. Web â nv_locale_bridge_web.dart. Native â nv_locale_bridge_stub.dart.
export 'nv_locale_bridge_stub.dart'
    if (dart.library.html) 'nv_locale_bridge_web.dart';
