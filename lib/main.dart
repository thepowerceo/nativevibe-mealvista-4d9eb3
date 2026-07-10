import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart' show ValueListenableBuilder, ValueNotifier, Locale;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:macro_muse/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:macro_muse/theme/app_theme.dart';
import 'package:macro_muse/providers/auth_controller.dart';

// Import all service interfaces
import 'package:macro_muse/services/auth_service.dart';
import 'package:macro_muse/services/ai_service.dart';
import 'package:macro_muse/services/data_service.dart';
import 'package:macro_muse/services/storage_service.dart';

// Import NativeVibe managed implementations
import 'package:macro_muse/services/nv_auth_service.dart';
import 'package:macro_muse/services/nv_ai_service.dart';
import 'package:macro_muse/services/nv_data_service.dart';
import 'package:macro_muse/services/nv_storage_service.dart';

// Import BYOK implementations
import 'package:macro_muse/services/byok_auth_service.dart';
import 'package:macro_muse/services/byok_ai_service.dart';
import 'package:macro_muse/services/byok_data_service.dart';
import 'package:macro_muse/services/byok_storage_service.dart';

// Import secure storage
import 'package:macro_muse/services/storage/secure_storage_service.dart';

import 'package:macro_muse/services/api_service.dart';
import 'package:macro_muse/providers/profile_provider.dart';
import 'package:macro_muse/providers/meal_provider.dart';
import 'package:provider/provider.dart' as nv_provider; // Renamed to avoid conflict with `Provider` class
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Not used, but was in original.

import 'package:macro_muse/services/locale_service.dart';
import 'package:macro_muse/src/nv_locale_bridge.dart';

import 'package:macro_muse/screens/home_screen.dart';
import 'package:macro_muse/screens/camera_screen.dart';
import 'package:macro_muse/screens/manual_meal_entry_screen.dart'; // Added manual meal entry screen
// kIsWeb guard: camera has no web support â wrap usage in if (!kIsWeb)
import 'package:camera/camera.dart'; // Add this import

/// The entry point of the CalorieCam application.
// nv:locale-bridge-v4
/// NativeVibe preview-only locale controller. Web builds read `?lang=` at
/// boot and respond to `nv-set-locale` postMessages from the parent
/// iframe via the `NvBridge` facade. Native builds get the stub facade,
/// so there are no `dart:html` / `dart:js_util` imports anywhere in
/// this file â iOS/Android compile cleanly.
class AppLocaleController {
  AppLocaleController._();
  static final AppLocaleController instance = AppLocaleController._();

  /// Current preview locale override. `null` = follow device/system locale
  /// (production behavior). Wire this into MaterialApp(locale: ...).
  final ValueNotifier<Locale?> current = ValueNotifier<Locale?>(_resolveBootLocale());

  bool _restoreAttempted = false;

  /// Cold-boot (SYNCHRONOUS): read `?lang=` via the bridge facade. Stub
  /// returns null on native, so this is a no-op there and `current` boots to
  /// null â device/system locale. The persisted native choice is restored
  /// asynchronously by [restorePersistedLocale] (called from main()), because
  /// SharedPreferences can only be read via a Future.
  static Locale? _resolveBootLocale() {
    final code = NvBridge.readBootLangParam();
    if (code == null || code.isEmpty) return null;
    return _parseLocale(code);
  }

  /// Async boot step: restore the locale the user last chose in-app (persisted
  /// to SharedPreferences via LocaleService) so their selection survives a
  /// restart. Web is a no-op â LocaleService.readSavedLocale() returns null
  /// there and the iframe `?lang=`/postMessage bridge owns selection.
  ///
  /// Defensive by construction:
  ///   - Idempotent (`_restoreAttempted` guard) so a double-call can't seed twice.
  ///   - Captures `current.value` BEFORE the await and only seeds if it is
  ///     STILL null afterwards. That single check guarantees we never clobber
  ///     (a) a non-null web `?lang=` boot value, nor (b) a locale the user (or
  ///     the bridge) changed during the async read â both leave `current.value`
  ///     non-null, so the saved value is silently dropped in favour of the
  ///     newer, more-intentional choice.
  ///   - Fully try/caught: a missing platform channel / empty prefs / null
  ///     saved value all fall through to the existing device-locale behavior.
  Future<void> restorePersistedLocale() async {
    if (_restoreAttempted) return;
    _restoreAttempted = true;
    try {
      // Snapshot before the await so a concurrent change is detectable.
      final before = current.value;
      if (before != null) return; // ?lang= boot already set a locale.
      final Locale? saved = await LocaleService.instance.readSavedLocale();
      if (saved == null) return; // No saved choice â keep device/system locale.
      // Re-check after the await: only seed if nothing changed the value
      // mid-frame (user picker tap or bridge postMessage), so we never
      // overwrite a more recent, explicit selection.
      if (current.value == null) {
        current.value = saved;
      }
    } catch (_) {/* swallow â never block boot on a prefs read */}
  }

  static Locale? _parseLocale(String code) {
    try {
      final parts = code.split('-');
      String? _script;
      String? _region;
      for (var i = 1; i < parts.length; i++) {
        final p = parts[i];
        if (p.length == 4) {
          _script = p[0].toUpperCase() + p.substring(1).toLowerCase();
        } else if (p.length == 2) {
          _region = p.toUpperCase();
        }
      }
      if (_script != null) {
        return Locale.fromSubtags(languageCode: parts[0].toLowerCase(), scriptCode: _script, countryCode: _region);
      }
      return _region != null ? Locale(parts[0].toLowerCase(), _region) : Locale(parts[0].toLowerCase());
    } catch (_) {
      return null;
    }
  }

  static String? _localeToCode(Locale? loc) {
    if (loc == null) return null;
    final ps = <String>[loc.languageCode];
    if (loc.scriptCode != null && loc.scriptCode!.isNotEmpty) ps.add(loc.scriptCode!);
    if (loc.countryCode != null && loc.countryCode!.isNotEmpty) ps.add(loc.countryCode!);
    return ps.join('-');
  }

  bool _bridgeInstalled = false;

  /// Register the postMessage listener used by the NativeVibe preview iframe.
  /// No-op on native (stub facade); idempotent on web.
  void installPreviewBridge() {
    if (_bridgeInstalled) return;
    _bridgeInstalled = true;
    // Publish initial probe + auto-refresh on every change.
    _publishLocaleProbe();
    try { current.addListener(_publishLocaleProbe); } catch (_) {}
    NvBridge.installMessageListener((String? type, String? requestId, String? code) {
      if (type == 'nv-set-locale') {
        bool resolved = true;
        if (code == null || code.isEmpty) {
          current.value = null;
        } else {
          // Ack PROOF (preserved from v3): when supported-locale list is
          // already published, refuse codes whose languageCode isn't in it.
          final lc = code.split('-')[0].toLowerCase();
          if (_knownLocales.isNotEmpty) {
            final supported = _knownLocales.any((k) => k.split('-')[0].toLowerCase() == lc);
            if (!supported) { resolved = false; }
          }
          if (resolved) {
            current.value = _parseLocale(code);
          }
        }
        final appliedCode = _localeToCode(current.value);
        // Sync probe ahead of ack so any post-ack readback sees new value.
        _publishLocaleProbe();
        NvBridge.postToParent(<String, dynamic>{
          'type': 'nv-set-locale-ack',
          'requestId': requestId,
          'success': resolved,
          'requestedLocale': code,
          'resolvedLocale': appliedCode,
          'supportedLocales': _knownLocales,
          'bridgeVersion': 'v4',
        });
      } else if (type == 'nv-list-locales') {
        NvBridge.postToParent(<String, dynamic>{
          'type': 'nv-locales-result',
          'requestId': requestId,
          'locales': _knownLocales,
          'bridgeVersion': 'v4',
        });
      } else if (type == 'nv-get-locale') {
        NvBridge.postToParent(<String, dynamic>{
          'type': 'nv-locale-probe-result',
          'requestId': requestId,
          'currentLocale': _localeToCode(current.value),
          'supportedLocales': _knownLocales,
          'ready': true,
          'bridgeVersion': 'v4',
        });
      }
    });
  }

  /// Dart-side probe. Publishes the current locale + supported list as
  /// plain strings on `window.__nv_locale_current__` and
  /// `window.__nv_locale_supported__` so the auto-capture worker can read
  /// the controller's real state. No-op on native via the stub facade.
  void _publishLocaleProbe() {
    NvBridge.publishProbe(
      current: _localeToCode(current.value),
      supported: _knownLocales,
      ready: true);
  }

  List<String> _knownLocales = const <String>[];
  /// Called from the wrapped MaterialApp once supported locales are known.
  void publishSupportedLocales(List<Locale> supported) {
    _knownLocales = supported.map((l) => _localeToCode(l) ?? l.languageCode).toList(growable: false);
    _publishLocaleProbe();
  }
}

// ARCHITECTURE: KeyManager to reactively provide API key presence.
class KeyManager extends ChangeNotifier {
  final SecureStorageService _secureStorageService;
  KeyManager(this._secureStorageService) {
    _secureStorageService.addListener(notifyListeners);
  }

  String? get openAiKey => _secureStorageService.openAiKey;
  String? get byokAuthKey => _secureStorageService.byokAuthKey;
  String? get byokDataKey => _secureStorageService.byokDataKey;
  String? get byokStorageKey => _secureStorageService.byokStorageKey;

  @override
  void dispose() {
    _secureStorageService.removeListener(notifyListeners);
    super.dispose();
  }
}

// ARCHITECTURE: GoRouter configuration for app navigation.
final GoRouter appRouter = GoRouter(
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      builder: (BuildContext context, GoRouterState state) {
        return const HomeScreen();
      }),
    GoRoute(
      path: '/camera',
      builder: (BuildContext context, GoRouterState state) {
        return const CameraScreen();
      }),
    // ARCHITECTURE: Route for manual meal entry.
    GoRoute(
      path: '/manual_meal_entry',
      builder: (BuildContext context, GoRouterState state) {
        return const ManualMealEntryScreen(); // Assuming this screen exists
      }),
  ]);

// ARCHITECTURE: Global variable to store available cameras.
// This is initialized once in main or a dedicated camera service.
List<CameraDescription> cameras = []; // Declare it here

void main() async { // Make main async
  WidgetsFlutterBinding.ensureInitialized(); // Required for camera initialization

  // Initialize cameras globally
  try {
    cameras = await availableCameras();
  } on CameraException catch (e) {
    debugPrint('Error initializing cameras: ${e.description}');
    // Handle error, e.g., show a dialog or fallback
  }

  AppLocaleController.instance.installPreviewBridge();
  AppLocaleController.instance.publishSupportedLocales(AppLocalizations.supportedLocales);
  AppLocaleController.instance.restorePersistedLocale();

  // ARCHITECTURE: Initialize NativeVibe authentication service once.
  final NVAuthService nvAuth = NVAuthService();
  // ARCHITECTURE: Initialize SecureStorageService once.
  final SecureStorageService secureStorageService = SecureStorageService();

  // ARCHITECTURE: MultiProvider for dependency injection of services and controllers.
  runApp(
    MultiProvider(
      providers: [
        // Provide SecureStorageService
        ChangeNotifierProvider<SecureStorageService>(create: (_) => secureStorageService),
        // Provide KeyManager which listens to SecureStorageService
        ChangeNotifierProvider<KeyManager>(create: (context) => KeyManager(context.read<SecureStorageService>())),

        // Provide concrete NV service instances (these are always available)
        nv_provider.Provider<NVAuthService>(create: (_) => nvAuth),
        nv_provider.Provider<NVAiService>(create: (_) => NVAiService(nvAuth)),
        nv_provider.Provider<NVDataService>(create: (_) => NVDataService(nvAuth)),
        nv_provider.Provider<NVStorageService>(create: (_) => NVStorageService(nvAuth)),

        // Provide concrete BYOK service instances (these are always available, but only used if keys are present)
        // TRADEOFF: BYOKAuthService is a dummy for now as no specific BYOK auth provider is specified.
        nv_provider.Provider<BYOKAuthService>(create: (_) => BYOKAuthService()),
        nv_provider.Provider<BYOKAiService>(create: (context) => BYOKAiService(context.read<KeyManager>().openAiKey ?? '')),
        nv_provider.Provider<BYOKDataService>(create: (context) => BYOKDataService(context.read<KeyManager>().byokDataKey)),
        nv_provider.Provider<BYOKStorageService>(create: (context) => BYOKStorageService(context.read<KeyManager>().byokStorageKey)),

        // ARCHITECTURE: Resolve which AuthService implementation to use based on BYOK keys.
        ProxyProvider2<KeyManager, NVAuthService, AuthService>(
          update: (_, keyManager, nvAuthService, __) {
            // USER_DECISION: If BYOK auth key is present, use BYOKAuthService. Otherwise, use NVAuthService.
            // TRADEOFF: Currently, BYOKAuthService is a dummy.
            if (keyManager.byokAuthKey != null && keyManager.byokAuthKey!.isNotEmpty) {
              return BYOKAuthService(); // Re-instantiate or get from provider if it had state
            }
            return nvAuthService;
          }),

        // ARCHITECTURE: Resolve which AiService implementation to use based on BYOK keys.
        ProxyProvider3<KeyManager, NVAiService, BYOKAiService, AiService>(
          update: (_, keyManager, nvAiService, byokAiService, __) {
            // USER_DECISION: If OpenAI API key is present, use BYOKAiService. Otherwise, use NVAiService.
            if (keyManager.openAiKey != null && keyManager.openAiKey!.isNotEmpty) {
              return BYOKAiService(keyManager.openAiKey!); // Re-instantiate with current key
            }
            return nvAiService;
          }),

        // ARCHITECTURE: Resolve which DataService implementation to use based on BYOK keys.
        ProxyProvider3<KeyManager, NVDataService, BYOKDataService, DataService>(
          update: (_, keyManager, nvDataService, byokDataService, __) {
            // USER_DECISION: If BYOK data key is present, use BYOKDataService. Otherwise, use NVDataService.
            // TRADEOFF: Currently, BYOKDataService is a dummy.
            if (keyManager.byokDataKey != null && keyManager.byokDataKey!.isNotEmpty) {
              return BYOKDataService(keyManager.byokDataKey);
            }
            return nvDataService;
          }),

        // ARCHITECTURE: Resolve which StorageService implementation to use based on BYOK keys.
        ProxyProvider3<KeyManager, NVStorageService, BYOKStorageService, StorageService>(
          update: (_, keyManager, nvStorageService, byokStorageService, __) {
            // USER_DECISION: If BYOK storage key is present, use BYOKStorageService. Otherwise, use NVStorageService.
            // TRADEOFF: Currently, BYOKStorageService is a dummy.
            if (keyManager.byokStorageKey != null && keyManager.byokStorageKey!.isNotEmpty) {
              return BYOKStorageService(keyManager.byokStorageKey);
            }
            return nvStorageService;
          }),

        // ARCHITECTURE: AuthController now depends on the resolved AuthService interface.
        ChangeNotifierProxyProvider<AuthService, AuthController>(
          create: (context) => AuthController(context.read<AuthService>()),
          update: (_, AuthService auth, AuthController? previous) => previous!.._auth = auth, // Update the internal _auth reference
        ),

        // ARCHITECTURE: ApiService encapsulates all backend interactions, using the resolved interfaces.
        ProxyProvider4<AuthService, DataService, StorageService, AiService, ApiService>(
          update: (_, auth, data, storage, ai, __) => ApiService(auth, data, storage, ai)),

        // ARCHITECTURE: ProfileProvider manages user profile state.
        ChangeNotifierProxyProvider<AuthController, ProfileProvider>(
          create: (context) => ProfileProvider(
            context.read<AuthController>(),
            context.read<ApiService>()),
          update: (_, AuthController auth, ProfileProvider? previous) => previous!..updateAuth(auth)),
        // ARCHITECTURE: MealProvider manages meal log state.
        ChangeNotifierProxyProvider<AuthController, MealProvider>(
          create: (context) => MealProvider(
            context.read<AuthController>(),
            context.read<ApiService>()),
          update: (_, AuthController auth, MealProvider? previous) => previous!..updateAuth(auth)),
      ],
      child: const MyApp())));
}

/// The root widget of the CalorieCam application.
class MyApp extends StatelessWidget {
  /// Constructs a [MyApp].
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ARCHITECTURE: MaterialApp.router for GoRouter integration.
    // USER_DECISION: Localization wiring for multi-language support.
    return ValueListenableBuilder<Locale?>(
        valueListenable: AppLocaleController.instance.current,
        builder: (context, _nvBridgeLocale, _) {
          return MaterialApp.router(
          locale: _nvBridgeLocale,
          routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
      title: 'MealVista',
      theme: AppTheme.lightTheme(),
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales);
        });
  }
}