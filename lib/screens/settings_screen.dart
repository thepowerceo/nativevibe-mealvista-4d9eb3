import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:meal_mirror/gen_l10n/app_localizations.dart';
import 'package:meal_mirror/config/nv_config.dart';
import 'package:meal_mirror/providers/auth_controller.dart';

/// A screen for managing application settings, including BYOK configuration.
class SettingsScreen extends StatefulWidget {
  /// Constructs a [SettingsScreen].
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _openAiApiKeyController;
  late TextEditingController _byokAuthBaseUrlController;
  late TextEditingController _byokAuthApiKeyController;
  late TextEditingController _byokDataBaseUrlController;
  late TextEditingController _byokDataApiKeyController;
  late TextEditingController _byokStorageBaseUrlController;
  late TextEditingController _byokStorageApiKeyController;

  @override
  void initState() {
    super.initState();
    _openAiApiKeyController = TextEditingController(text: NVConfig.openAiApiKey);
    _byokAuthBaseUrlController = TextEditingController(text: NVConfig.byokAuthBaseUrl);
    _byokAuthApiKeyController = TextEditingController(text: NVConfig.byokAuthApiKey);
    _byokDataBaseUrlController = TextEditingController(text: NVConfig.byokDataBaseUrl);
    _byokDataApiKeyController = TextEditingController(text: NVConfig.byokDataApiKey);
    _byokStorageBaseUrlController = TextEditingController(text: NVConfig.byokStorageBaseUrl);
    _byokStorageApiKeyController = TextEditingController(text: NVConfig.byokStorageApiKey);
  }

  @override
  void dispose() {
    _openAiApiKeyController.dispose();
    _byokAuthBaseUrlController.dispose();
    _byokAuthApiKeyController.dispose();
    _byokDataBaseUrlController.dispose();
    _byokDataApiKeyController.dispose();
    _byokStorageBaseUrlController.dispose();
    _byokStorageApiKeyController.dispose();
    super.dispose();
  }

  /// Saves all BYOK settings and reinitializes services.
  Future<void> _saveSettings() async {
    // ARCHITECTURE: Persist all BYOK related settings.
    await NVConfig.setOpenAiApiKey(_openAiApiKeyController.text.trim());
    await NVConfig.setByokAuthBaseUrl(_byokAuthBaseUrlController.text.trim());
    await NVConfig.setByokAuthApiKey(_byokAuthApiKeyController.text.trim());
    await NVConfig.setByokDataBaseUrl(_byokDataBaseUrlController.text.trim());
    await NVConfig.setByokDataApiKey(_byokDataApiKeyController.text.trim());
    await NVConfig.setByokStorageBaseUrl(_byokStorageBaseUrlController.text.trim());
    await NVConfig.setByokStorageApiKey(_byokStorageApiKeyController.text.trim());

    // Re-initialize providers to reflect new BYOK settings
    // This is a simplified approach; a more robust solution might involve a global state refresh mechanism.
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.settingsSavedSuccess)), // l10n: "Settings saved. Restart app to apply changes."
      );
      // ARCHITECTURE: Trigger a rebuild of the main app to re-initialize services with new BYOK settings.
      // This is typically handled by a top-level provider or a restart mechanism.
      // For this example, we'll just notify the AuthController to potentially trigger a refresh.
      context.read<AuthController>().notifyListeners();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);

    // ARCHITECTURE: Read the current BYOK mode from NVConfig.
    // This value is assumed to be updated by NVConfig.setUseBYOKMode.
    final bool useByokMode = NVConfig.useBYOKMode;

    return Scaffold(
      appBar: AppBar(
        title: Text(appLocalizations.settingsTitle), // l10n: "Settings"
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.save, semanticLabel: 'Save Settings'),
            onPressed: _saveSettings,
            tooltip: appLocalizations.saveSettingsTooltip, // l10n: "Save Settings"
          ),
        ]),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: <Widget>[
          // USER_DECISION: Toggle for BYOK mode
          SwitchListTile(
            title: Text(appLocalizations.useByokMode), // l10n: "Use Bring Your Own Key (BYOK) Mode"
            subtitle: Text(appLocalizations.useByokModeSubtitle), // l10n: "Use your own API keys instead of NativeVibe managed services."
            value: useByokMode,
            onChanged: (bool value) async {
              // ARCHITECTURE: Update NVConfig and trigger a rebuild.
              await NVConfig.setUseBYOKMode(value);
              setState(() {}); // Trigger rebuild to reflect the toggle state and conditional UI
              await _saveSettings(); // Save all settings immediately when toggled
            }),
          const Divider(),

          // USER_DECISION: Conditionally display BYOK settings based on useByokMode
          if (useByokMode) ...[
            // USER_DECISION: OpenAI API Key input
            Text(
              appLocalizations.openAiSettingsTitle, // l10n: "OpenAI API Settings"
              style: theme.textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(
              controller: _openAiApiKeyController,
              decoration: InputDecoration(
                labelText: appLocalizations.openAiApiKeyLabel, // l10n: "OpenAI API Key"
                hintText: appLocalizations.openAiApiKeyHint, // l10n: "sk-xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
                border: const OutlineInputBorder()),
              obscureText: true,
              onChanged: (value) => setState(() {}), // Trigger rebuild to update save button state if needed
            ),
            const SizedBox(height: 24),
            const Divider(),
            // USER_DECISION: Generic BYOK Auth/Data/Storage settings
            Text(
              appLocalizations.byokServiceSettingsTitle, // l10n: "BYOK Service Settings (Optional)"
              style: theme.textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(
              controller: _byokAuthBaseUrlController,
              decoration: InputDecoration(
                labelText: appLocalizations.byokAuthBaseUrlLabel, // l10n: "Auth Base URL"
                hintText: appLocalizations.byokAuthBaseUrlHint, // l10n: "e.g., https://your-auth-service.com"
                border: const OutlineInputBorder()),
              onChanged: (value) => setState(() {})),
            const SizedBox(height: 16),
            TextField(
              controller: _byokAuthApiKeyController,
              decoration: InputDecoration(
                labelText: appLocalizations.byokAuthApiKeyLabel, // l10n: "Auth API Key"
                hintText: appLocalizations.byokAuthApiKeyHint, // l10n: "Your custom auth API key"
                border: const OutlineInputBorder()),
              obscureText: true,
              onChanged: (value) => setState(() {})),
            const SizedBox(height: 16),
            TextField(
              controller: _byokDataBaseUrlController,
              decoration: InputDecoration(
                labelText: appLocalizations.byokDataBaseUrlLabel, // l10n: "Data Base URL"
                hintText: appLocalizations.byokDataBaseUrlHint, // l10n: "e.g., https://your-data-service.com"
                border: const OutlineInputBorder()),
              onChanged: (value) => setState(() {})),
            const SizedBox(height: 16),
            TextField(
              controller: _byokDataApiKeyController,
              decoration: InputDecoration(
                labelText: appLocalizations.byokDataApiKeyLabel, // l10n: "Data API Key"
                hintText: appLocalizations.byokDataApiKeyHint, // l10n: "Your custom data API key"
                border: const OutlineInputBorder()),
              obscureText: true,
              onChanged: (value) => setState(() {})),
            const SizedBox(height: 16),
            TextField(
              controller: _byokStorageBaseUrlController,
              decoration: InputDecoration(
                labelText: appLocalizations.byokStorageBaseUrlLabel, // l10n: "Storage Base URL"
                hintText: appLocalizations.byokStorageBaseUrlHint, // l10n: "e.g., https://your-storage-service.com"
                border: const OutlineInputBorder()),
              onChanged: (value) => setState(() {})),
            const SizedBox(height: 16),
            TextField(
              controller: _byokStorageApiKeyController,
              decoration: InputDecoration(
                labelText: appLocalizations.byokStorageApiKeyLabel, // l10n: "Storage API Key"
                hintText: appLocalizations.byokStorageApiKeyHint, // l10n: "Your custom storage API key"
                border: const OutlineInputBorder()),
              obscureText: true,
              onChanged: (value) => setState(() {})),
            const SizedBox(height: 24),
          ],
          ElevatedButton(
            onPressed: _saveSettings,
            child: Text(appLocalizations.saveSettingsButton), // l10n: "Save Settings"
          ),
        ]));
  }
}