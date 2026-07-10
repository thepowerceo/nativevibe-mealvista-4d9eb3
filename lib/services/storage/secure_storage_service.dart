import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// ARCHITECTURE: Service for securely storing sensitive data like API keys.
class SecureStorageService extends ChangeNotifier {
  // TRADEOFF: flutter_secure_storage is not available on web.
  // For web, a simple in-memory or non-secure storage would be needed,
  // but for API keys, it's generally not recommended to store them in browser storage.
  // USER_DECISION: On web, API keys will not be persisted securely.
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Keys for different providers
  static const String _openAiApiKey = 'openai_api_key';
  static const String _byokAuthApiKey = 'byok_auth_api_key';
  static const String _byokDataApiKey = 'byok_data_api_key';
  static const String _byokStorageApiKey = 'byok_storage_api_key';

  String? _openAiKey;
  String? _byokAuthKey;
  String? _byokDataKey;
  String? _byokStorageKey;

  String? get openAiKey => _openAiKey;
  String? get byokAuthKey => _byokAuthKey;
  String? get byokDataKey => _byokDataKey;
  String? get byokStorageKey => _byokStorageKey;

  SecureStorageService() {
    _init();
  }

  Future<void> _init() async {
    if (!kIsWeb) {
      _openAiKey = await _storage.read(key: _openAiApiKey);
      _byokAuthKey = await _storage.read(key: _byokAuthApiKey);
      _byokDataKey = await _storage.read(key: _byokDataApiKey);
      _byokStorageKey = await _storage.read(key: _byokStorageApiKey);
      notifyListeners();
    }
  }

  Future<void> saveOpenAiApiKey(String key) async {
    if (!kIsWeb) {
      await _storage.write(key: _openAiApiKey, value: key);
      _openAiKey = key;
      notifyListeners();
    }
  }

  Future<void> deleteOpenAiApiKey() async {
    if (!kIsWeb) {
      await _storage.delete(key: _openAiApiKey);
      _openAiKey = null;
      notifyListeners();
    }
  }

  // Generic method for other keys if needed
  Future<void> saveApiKey(String keyName, String value) async {
    if (!kIsWeb) {
      await _storage.write(key: keyName, value: value);
      // Update internal state based on keyName
      switch (keyName) {
        case _openAiApiKey: _openAiKey = value; break;
        case _byokAuthApiKey: _byokAuthKey = value; break;
        case _byokDataApiKey: _byokDataKey = value; break;
        case _byokStorageApiKey: _byokStorageKey = value; break;
      }
      notifyListeners();
    }
  }

  Future<String?> getApiKey(String keyName) async {
    if (!kIsWeb) {
      return await _storage.read(key: keyName);
    }
    return null;
  }

  Future<void> deleteApiKey(String keyName) async {
    if (!kIsWeb) {
      await _storage.delete(key: keyName);
      // Update internal state based on keyName
      switch (keyName) {
        case _openAiApiKey: _openAiKey = null; break;
        case _byokAuthApiKey: _byokAuthKey = null; break;
        case _byokDataApiKey: _byokDataKey = null; break;
        case _byokStorageApiKey: _byokStorageKey = null; break;
      }
      notifyListeners();
    }
  }
}