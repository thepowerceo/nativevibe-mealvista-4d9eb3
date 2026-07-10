import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:meal_mirror/gen_l10n/app_localizations.dart';

// ARCHITECTURE: Basic settings screen.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.settingsTitle), // l10n: "Settings"
      ),
      body: ListView(
        children: [
          ListTile(
            title: Text(AppLocalizations.of(context)!.providerKeysTitle), // l10n: "Provider API Keys"
            subtitle: Text(AppLocalizations.of(context)!.providerKeysSubtitle), // l10n: "Configure your own AI, Auth, and Data provider keys."
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/settings/provider-keys'),
          ),
          const Divider(),
          // FUTURE_WORK: Add other settings options here.
        ],
      ),
    );
  }
}