import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart'; // ARCHITECTURE: Using flutter_secure_storage for secure API key storage.

// USER_DECISION: Screen for users to input and manage their BYOK API keys.
class ApiKeysScreen extends StatefulWidget {
  /// Constructs an [ApiKeysScreen].
  const ApiKeysScreen({super.key});

  @override
  State<ApiKeysScreen> createState() => _ApiKeysScreenState();
}

class _ApiKeysScreenState extends State<ApiKeysScreen> {
  final TextEditingController _openAiKeyController = TextEditingController();
  final TextEditingController _firebaseProjectIdController = TextEditingController();
  final TextEditingController _firebaseWebApiKeyController = TextEditingController();

  // ARCHITECTURE: Instantiating FlutterSecureStorage for persistent and secure storage.
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  static const String _openAiKeyPref = 'openAiApiKey';
  static const String _firebaseProjectIdPref = 'firebaseProjectId';
  static const String _firebaseWebApiKeyPref = 'firebaseWebApiKey';

  @override
  void initState() {
    super.initState();
    _loadApiKeys();
  }

  @override
  void dispose() {
    _openAiKeyController.dispose();
    _firebaseProjectIdController.dispose();
    _firebaseWebApiKeyController.dispose();
    super.dispose();
  }

  Future<void> _loadApiKeys() async {
    _openAiKeyController.text = await _secureStorage.read(key: _openAiKeyPref) ?? '';
    _firebaseProjectIdController.text = await _secureStorage.read(key: _firebaseProjectIdPref) ?? '';
    _firebaseWebApiKeyController.text = await _secureStorage.read(key: _firebaseWebApiKeyPref) ?? '';
    setState(() {}); // Update UI after loading keys
  }

  Future<void> _saveApiKeys() async {
    await _secureStorage.write(key: _openAiKeyPref, value: _openAiKeyController.text.trim());
    await _secureStorage.write(key: _firebaseProjectIdPref, value: _firebaseProjectIdController.text.trim());
    await _secureStorage.write(key: _firebaseWebApiKeyPref, value: _firebaseWebApiKeyController.text.trim());
    // FUTURE_WORK: A dedicated APIKeyProvider would be needed to notify services in main.dart about key changes,
    // allowing them to switch between managed and BYOK modes. This change is outside the scope of this file.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('API Keys saved securely!')), // l10n: "API Keys saved securely!"
    );
  }

  Future<void> _clearApiKeys() async {
    await _secureStorage.delete(key: _openAiKeyPref);
    await _secureStorage.delete(key: _firebaseProjectIdPref);
    await _secureStorage.delete(key: _firebaseWebApiKeyPref);
    _openAiKeyController.clear();
    _firebaseProjectIdController.clear();
    _firebaseWebApiKeyController.clear();
    // FUTURE_WORK: A dedicated APIKeyProvider would be needed to notify services in main.dart about key changes,
    // allowing them to switch between managed and BYOK modes. This change is outside the scope of this file.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('API Keys cleared securely!')), // l10n: "API Keys cleared securely!"
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text('Manage API Keys', style: textTheme.titleLarge), // l10n: "Manage API Keys"
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter your own API keys to use external services instead of NativeVibe managed services.',
              style: textTheme.bodyMedium,
            ), // l10n: "Enter your own API keys to use external services instead of NativeVibe managed services."
            const SizedBox(height: 24),
            Text(
              'OpenAI API Key', // l10n: "OpenAI API Key"
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _openAiKeyController,
              decoration: InputDecoration(
                labelText: 'sk-...', // l10n: "sk-..."
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              obscureText: true,
              keyboardType: TextInputType.text,
            ),
            const SizedBox(height: 24),
            Text(
              'Firebase Project ID', // l10n: "Firebase Project ID"
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _firebaseProjectIdController,
              decoration: InputDecoration(
                labelText: 'your-project-id', // l10n: "your-project-id"
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              keyboardType: TextInputType.text,
            ),
            const SizedBox(height: 24),
            Text(
              'Firebase Web API Key', // l10n: "Firebase Web API Key"
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _firebaseWebApiKeyController,
              decoration: InputDecoration(
                labelText: 'AIzaSy...', // l10n: "AIzaSy..."
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              obscureText: true,
              keyboardType: TextInputType.text,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _saveApiKeys,
                child: const Text('Save API Keys'), // l10n: "Save API Keys"
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _clearApiKeys,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                  side: BorderSide(color: Theme.of(context).colorScheme.error),
                ),
                child: const Text('Clear API Keys'), // l10n: "Clear API Keys"
              ),
            ),
          ],
        ),
      ),
    );
  }
}