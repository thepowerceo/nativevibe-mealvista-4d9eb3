import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:meal_mirror/services/storage/secure_storage_service.dart';
import 'package:meal_mirror/gen_l10n/app_localizations.dart';

// USER_DECISION: Settings screen for users to enter their own API keys.
class ProviderKeysScreen extends StatefulWidget {
  const ProviderKeysScreen({super.key});

  @override
  State<ProviderKeysScreen> createState() => _ProviderKeysScreenState();
}

class _ProviderKeysScreenState extends State<ProviderKeysScreen> {
  final TextEditingController _openAiKeyController = TextEditingController();
  final TextEditingController _byokAuthKeyController = TextEditingController();
  final TextEditingController _byokDataKeyController = TextEditingController();
  final TextEditingController _byokStorageKeyController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _loadKeys();
  }

  Future<void> _loadKeys() async {
    final secureStorage = context.read<SecureStorageService>();
    _openAiKeyController.text = secureStorage.openAiKey ?? '';
    _byokAuthKeyController.text = secureStorage.byokAuthKey ?? '';
    _byokDataKeyController.text = secureStorage.byokDataKey ?? '';
    _byokStorageKeyController.text = secureStorage.byokStorageKey ?? '';
  }

  Future<void> _saveKeys() async {
    if (_formKey.currentState?.validate() ?? false) {
      final secureStorage = context.read<SecureStorageService>();
      await secureStorage.saveApiKey(SecureStorageService.openAiApiKey, _openAiKeyController.text.trim());
      await secureStorage.saveApiKey(SecureStorageService.byokAuthApiKey, _byokAuthKeyController.text.trim());
      await secureStorage.saveApiKey(SecureStorageService.byokDataApiKey, _byokDataKeyController.text.trim());
      await secureStorage.saveApiKey(SecureStorageService.byokStorageApiKey, _byokStorageKeyController.text.trim());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.keysSavedSuccessfully)), // l10n: "API keys saved successfully!"
        );
      }
    }
  }

  Future<void> _clearKeys() async {
    final secureStorage = context.read<SecureStorageService>();
    await secureStorage.deleteApiKey(SecureStorageService.openAiApiKey);
    await secureStorage.deleteApiKey(SecureStorageService.byokAuthApiKey);
    await secureStorage.deleteApiKey(SecureStorageService.byokDataApiKey);
    await secureStorage.deleteApiKey(SecureStorageService.byokStorageApiKey);

    _openAiKeyController.clear();
    _byokAuthKeyController.clear();
    _byokDataKeyController.clear();
    _byokStorageKeyController.clear();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.keysClearedSuccessfully)), // l10n: "API keys cleared successfully!"
      );
    }
  }

  @override
  void dispose() {
    _openAiKeyController.dispose();
    _byokAuthKeyController.dispose();
    _byokDataKeyController.dispose();
    _byokStorageKeyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.providerKeysTitle), // l10n: "Provider API Keys"
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)!.providerKeysDescription, // l10n: "Enter your personal API keys below to use your own provider services instead of the managed NativeVibe services. Leave blank to use NativeVibe managed services."
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              _buildKeyField(
                context,
                _openAiKeyController,
                AppLocalizations.of(context)!.openAiApiKeyLabel, // l10n: "OpenAI API Key"
                AppLocalizations.of(context)!.openAiApiKeyHint, // l10n: "sk-xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
                (value) {
                  if (value != null && value.isNotEmpty && !value.startsWith('sk-')) {
                    return AppLocalizations.of(context)!.openAiKeyInvalidFormat; // l10n: "OpenAI key should start with 'sk-'"
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _buildKeyField(
                context,
                _byokAuthKeyController,
                AppLocalizations.of(context)!.byokAuthApiKeyLabel, // l10n: "BYOK Auth API Key"
                AppLocalizations.of(context)!.byokAuthApiKeyHint, // l10n: "Enter your BYOK Auth API Key"
              ),
              const SizedBox(height: 16),
              _buildKeyField(
                context,
                _byokDataKeyController,
                AppLocalizations.of(context)!.byokDataApiKeyLabel, // l10n: "BYOK Data API Key"
                AppLocalizations.of(context)!.byokDataApiKeyHint, // l10n: "Enter your BYOK Data API Key"
              ),
              const SizedBox(height: 16),
              _buildKeyField(
                context,
                _byokStorageKeyController,
                AppLocalizations.of(context)!.byokStorageApiKeyLabel, // l10n: "BYOK Storage API Key"
                AppLocalizations.of(context)!.byokStorageApiKeyHint, // l10n: "Enter your BYOK Storage API Key"
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _clearKeys,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colorScheme.error,
                        side: BorderSide(color: colorScheme.error),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text(AppLocalizations.of(context)!.clearKeysButton), // l10n: "Clear Keys"
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: FilledButton(
                      onPressed: _saveKeys,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text(AppLocalizations.of(context)!.saveKeysButton), // l10n: "Save Keys"
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKeyField(
    BuildContext context,
    TextEditingController controller,
    String label,
    String hint,
    [String? Function(String?)? validator]
  ) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              icon: const Icon(Icons.clear),
              onPressed: controller.clear,
            ),
          ),
          obscureText: true,
          validator: validator,
        ),
      ],
    );
  }
}