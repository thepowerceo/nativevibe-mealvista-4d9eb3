// nv:locale-service
// Persists the user's chosen locale across launches on native platforms.
// On web, persistence is handled by the URL/iframe bridge (?lang=) so we
// short-circuit there to keep the dependency graph minimal.
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleService {
  LocaleService._();
  static final LocaleService instance = LocaleService._();

  static const _kKey = 'nv_user_locale';

  /// Read the user-chosen locale set in a previous session (native only).
  /// Web returns null â the iframe bridge owns boot-time selection.
  Future<Locale?> readSavedLocale() async {
    if (kIsWeb) return null;
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(_kKey);
      if (code == null || code.isEmpty) return null;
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

  Future<void> setLocale(Locale locale) async {
    if (kIsWeb) return; // bridge handles it
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = (() {
        final _ps = <String>[locale.languageCode];
        if (locale.scriptCode != null && locale.scriptCode!.isNotEmpty) _ps.add(locale.scriptCode!);
        if (locale.countryCode != null && locale.countryCode!.isNotEmpty) _ps.add(locale.countryCode!);
        return _ps.join('-');
      })();
      await prefs.setString(_kKey, code);
    } catch (_) {/* swallow â non-fatal */}
  }

  /// Clear any previously-saved user locale so the next launch falls back to
  /// the device/system locale. No-op on web (bridge owns selection).
  Future<void> clearLocale() async {
    if (kIsWeb) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_kKey);
    } catch (_) {/* swallow â non-fatal */}
  }
}

