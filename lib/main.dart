import 'services/locale_service.dart';
import 'src/nv_locale_bridge.dart';
import 'package:flutter/widgets.dart' show ValueListenableBuilder, ValueNotifier, Locale;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart';

import 'package:macro_muse/config/routes.dart';
import 'package:macro_muse/theme/app_theme.dart';
import 'package:macro_muse/gen_l10n/app_localizations.dart';
import 'package:macro_muse/services/locale_service.dart';
import 'package:macro_muse/providers/auth_controller.dart';
import 'package:macro_muse/services/nv_auth_service.dart';
import 'package:macro_muse/services/nv_ai_service.dart';
import 'package:macro_muse/services/nv_data_service.dart';
import 'package:macro_muse/services/nv_storage_service.dart';
import 'package:macro_muse/providers/meal_provider.dart';
import 'package:macro_muse/providers/profile_provider.dart';
import 'package:provider/provider.dart' as nv_provider;
import 'package:macro_muse/widgets/language_picker_tile.dart';

// ARCHITECTURE: AppLocaleController manages the app's locale state.
// It's a ValueNotifier so that LanguagePickerTile can update it and
// MaterialApp can reactively rebuild.

// ARCHITECTURE: KeyManager is a placeholder for managing API keys.
// In a real app, this would load keys from a secure source.
class KeyManager {
  static const String openAiApiKey = 'YOUR_OPENAI_API_KEY';
}

// nv:locale-bridge-v4
/// NativeVibe preview-only locale controller. Web builds read `?lang=` at
/// boot and respond to `nv-set-locale` postMessages from the parent
/// iframe via the `NvBridge` facade. Native builds get the stub facade,
/// so there are no `dart:html` / `dart:js_util` imports anywhere in
/// this file — iOS/Android compile cleanly.
class AppLocaleController {
  AppLocaleController._();
  static final AppLocaleController instance = AppLocaleController._();

  /// Current preview locale override. `null` = follow device/system locale
  /// (production behavior). Wire this into MaterialApp(locale: ...).
  final ValueNotifier<Locale?> current = ValueNotifier<Locale?>(_resolveBootLocale());

  /// Cold-boot (SYNCHRONOUS): read `?lang=` via the bridge facade. Stub
  /// returns null on native, so this is a no-op there and `current` boots to
  /// null → device/system locale. The persisted native choice is restored
  /// asynchronously by [restorePersistedLocale] (called from main()), because
  /// SharedPreferences can only be read via a Future.
  static Locale? _resolveBootLocale() {
    final code = NvBridge.readBootLangParam();
    if (code == null || code.isEmpty) return null;
    return _parseLocale(code);
  }

  bool _restoreAttempted = false;

  /// Async boot step: restore the locale the user last chose in-app (persisted
  /// to SharedPreferences via LocaleService) so their selection survives a
  /// restart. Web is a no-op — LocaleService.readSavedLocale() returns null
  /// there and the iframe `?lang=`/postMessage bridge owns selection.
  ///
  /// Defensive by construction:
  ///   - Idempotent (`_restoreAttempted` guard) so a double-call can't seed twice.
  ///   - Captures `current.value` BEFORE the await and only seeds if it is
  ///     STILL null afterwards. That single check guarantees we never clobber
  ///     (a) a non-null web `?lang=` boot value, nor (b) a locale the user (or
  ///     the bridge) changed during the async read — both leave `current.value`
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
      if (saved == null) return; // No saved choice → keep device/system locale.
      // Re-check after the await: only seed if nothing changed the value
      // mid-frame (user picker tap or bridge postMessage), so we never
      // overwrite a more recent, explicit selection.
      if (current.value == null) {
        current.value = saved;
      }
    } catch (_) {/* swallow — never block boot on a prefs read */}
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

void main() async {
  AppLocaleController.instance.installPreviewBridge();
  AppLocaleController.instance.publishSupportedLocales(AppLocalizations.supportedLocales);
  AppLocaleController.instance.restorePersistedLocale();
  WidgetsFlutterBinding.ensureInitialized();

  // USER_DECISION: Initialize locale from persisted storage
  final Locale? savedLocale = await LocaleService.instance.getLocale();
  AppLocaleController.instance.current.value = savedLocale;

  // ARCHITECTURE: Initialize NativeVibe services
  final nvAuth = NVAuthService();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthController>(create: (_) => AuthController(nvAuth)),
        nv_provider.Provider<NVAiService>(create: (_) => NVAiService(nvAuth)),
        nv_provider.Provider<NVDataService>(create: (_) => NVDataService(nvAuth)),
        nv_provider.Provider<NVStorageService>(create: (_) => NVStorageService(nvAuth)),
        ChangeNotifierProvider<MealProvider>(create: (context) => MealProvider(context.read<NVDataService>(), context.read<NVStorageService>(), context.read<NVAiService>(), context.read<AuthController>())),
        ChangeNotifierProvider<ProfileProvider>(create: (context) => ProfileProvider(context.read<NVDataService>(), context.read<AuthController>())),
      ],
      child: const MyApp()));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = appRouter;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale?>(
      valueListenable: AppLocaleController.instance.current,
      builder: (context, locale, child) {
        return MaterialApp.router(
          routerConfig: _router,
          title: 'MealMirror',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          locale: locale, // USER_DECISION: Use locale from AppLocaleController
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales);
      });
  }
}