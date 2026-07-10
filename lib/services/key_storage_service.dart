import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart'; // For kIsWeb

// ARCHITECTURE: Service for securely storing and retrieving API keys.
// TRADEOFF: flutter_secure_storage is not available on web. A fallback is provided.
class KeyStorageService {
  final FlutterSecureStorage _secureStorage;

  static const String _authApiKey = 'byok_auth_api_key';
  static const String _dataApiKey = 'byok_data_api_key';
  static const String _storageApiKey = 'byok_storage_api_key';
  static const String _aiApiKey = 'byok_ai_api_key';

  // USER_DECISION: Using a simple in-memory map for web fallback due to flutter_secure_storage limitations.
  // FUTURE_WORK: For production web, consider server-side key management or alternative client-side storage.
  static final Map<String, String> _webFallbackStorage = {};

  KeyStorageService() : _secureStorage = const FlutterSecureStorage();

  Future<void> saveApiKey(String keyName, String apiKey) async {
    if (kIsWeb) {
      _webFallbackStorage[keyName] = apiKey;
    } else {
      await _secureStorage.write(key: keyName, value: apiKey);
    }
  }

  Future<String?> getApiKey(String keyName) async {
    if (kIsWeb) {
      return _webFallbackStorage[keyName];
    } else {
      return await _secureStorage.read(key: keyName);
    }
  }

  Future<void> clearApiKey(String keyName) async {
    if (kIsWeb) {
      _webFallbackStorage.remove(keyName);
    } else {
      await _secureStorage.delete(key: keyName);
    }
  }

  Future<void> clearAllApiKeys() async {
    if (kIsWeb) {
      _webFallbackStorage.clear();
    } else {
      await _secureStorage.deleteAll();
    }
  }

  Future<bool> hasApiKeys() async {
    final authKey = await getApiKey(_authApiKey);
    final dataKey = await getApiKey(_dataApiKey);
    final storageKey = await getApiKey(_storageApiKey);
    final aiKey = await getApiKey(_aiApiKey);
    return authKey != null || dataKey != null || storageKey != null || aiKey != null;
  }

  String get authApiKeyName => _authApiKey;
  String get dataApiKeyName => _dataApiKey;
  String get storageApiKeyName => _storageApiKey;
  String get aiApiKeyName => _aiApiKey;
}