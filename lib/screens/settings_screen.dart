import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:macro_muse/gen_l10n/app_localizations.dart';
import 'package:macro_muse/providers/auth_controller.dart';
import 'package:macro_muse/widgets/language_picker_tile.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final authController = context.watch<AuthController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.settingsScreenTitle), // l10n: Settings
      ),
      body: ListView(
        children: [
          // USER_DECISION: Language picker tile for localization
          const LanguagePickerTile(),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.person),
            title: Text(localizations.profileScreenTitle), // l10n: Profile
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/profile'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(localizations.aboutApp), // l10n: About App
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'MealMirror',
                applicationVersion: '1.0.0',
                applicationLegalese: localizations.appLegalese, // l10n: '© 2024 MealMirror. All rights reserved.'
              );
            },
          ),
          const Divider(),
          if (authController.isSignedIn)
            ListTile(
              leading: const Icon(Icons.logout),
              title: Text(localizations.signOut), // l10n: Sign Out
              onTap: () async {
                await authController.signOut();
                if (context.mounted) {
                  context.go('/auth'); // Navigate to auth screen after sign out
                }
              },
            ),
          if (!authController.isSignedIn)
            ListTile(
              leading: const Icon(Icons.login),
              title: Text(localizations.signIn), // l10n: Sign In
              onTap: () => context.go('/auth'),
            ),
        ],
      ),
    );
  }
}