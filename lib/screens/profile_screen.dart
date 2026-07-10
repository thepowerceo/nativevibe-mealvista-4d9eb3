import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:meal_mirror/providers/auth_controller.dart';
import 'package:meal_mirror/providers/profile_provider.dart';
import 'package:meal_mirror/gen_l10n/app_localizations.dart';
import 'package:meal_mirror/widgets/shared/shimmer_effect.dart';
import 'package:meal_mirror/models/user_profile.dart';

/// A screen to display and edit the user's profile and daily calorie goal.
class ProfileScreen extends StatefulWidget {
  /// Constructs a [ProfileScreen].
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _displayNameController = TextEditingController();
  final TextEditingController _calorieGoalController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // ARCHITECTURE: Listen to profile changes to update text controllers.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profileProvider = context.read<ProfileProvider>();
      _updateControllers(profileProvider.userProfile);
      profileProvider.addListener(_onProfileChange);
    });
  }

  void _onProfileChange() {
    final profileProvider = context.read<ProfileProvider>();
    _updateControllers(profileProvider.userProfile);
  }

  void _updateControllers(UserProfile? profile) {
    if (profile != null) {
      _displayNameController.text = profile.displayName ?? '';
      _calorieGoalController.text = profile.dailyCalorieGoal.toString();
    }
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _calorieGoalController.dispose();
    context.read<ProfileProvider>().removeListener(_onProfileChange);
    super.dispose();
  }

  /// Handles saving the updated profile information.
  Future<void> _saveProfile() async {
    if (_formKey.currentState?.validate() ?? false) {
      final profileProvider = context.read<ProfileProvider>();
      final String? currentUserId = context.read<AuthController>().currentUser?['id'] as String?;

      if (currentUserId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.profileSaveErrorNoUser)), // l10n: "Cannot save profile: User not logged in."
        );
        return;
      }

      final Map<String, dynamic> data = {
        'displayName': _displayNameController.text.trim(),
        'dailyCalorieGoal': int.tryParse(_calorieGoalController.text.trim()) ?? 2000,
      };

      await profileProvider.updateUserProfile(data);

      if (profileProvider.errorMessage == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.profileSavedSuccessfully)), // l10n: "Profile saved successfully!"
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.profileSaveError(profileProvider.errorMessage!))), // l10n: "Failed to save profile: "
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profileScreenTitle), // l10n: "Profile"
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveProfile,
            tooltip: l10n.saveProfileButtonTooltip, // l10n: "Save Profile"
          ),
        ]),
      body: Consumer2<AuthController, ProfileProvider>(
        builder: (context, authController, profileProvider, child) {
          if (!authController.isSignedIn) {
            return Center(
              child: Text(l10n.profileNotLoggedInMessage), // l10n: "Please sign in to view your profile."
            );
          }

          if (profileProvider.isLoading && profileProvider.userProfile == null) {
            return _buildLoadingSkeleton(l10n, textTheme, colorScheme);
          }

          if (profileProvider.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  l10n.profileErrorMessage(profileProvider.errorMessage!),
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge?.copyWith(color: colorScheme.error)), // l10n: "Error loading profile: "
              ));
          }

          final userProfile = profileProvider.userProfile;
          final currentUser = authController.currentUser;

          if (userProfile == null || currentUser == null) {
            return Center(
              child: Text(l10n.profileNoDataMessage), // l10n: "No profile data available."
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: colorScheme.primaryContainer,
                      child: Text(
                        userProfile.displayName?.isNotEmpty == true
                            ? userProfile.displayName![0].toUpperCase()
                            : (currentUser['email'] as String?)?.isNotEmpty == true
                                ? (currentUser['email'] as String)![0].toUpperCase()
                                : '?',
                        style: textTheme.headlineLarge?.copyWith(color: colorScheme.onPrimaryContainer)))),
                  const SizedBox(height: 24),
                  Text(
                    l10n.profileEmailLabel,
                    style: textTheme.titleSmall?.copyWith(color: colorScheme.onSurface.withOpacity(0.7))), // l10n: "Email"
                  Text(
                    userProfile.email,
                    style: textTheme.bodyLarge),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _displayNameController,
                    decoration: InputDecoration(
                      labelText: l10n.profileDisplayNameLabel, // l10n: "Display Name"
                      border: const OutlineInputBorder()),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return l10n.profileDisplayNameRequired; // l10n: "Display Name cannot be empty."
                      }
                      return null;
                    },
                    onChanged: (value) => setState(() {}), // Trigger rebuild for save button state if needed
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _calorieGoalController,
                    decoration: InputDecoration(
                      labelText: l10n.profileDailyCalorieGoalLabel, // l10n: "Daily Calorie Goal"
                      border: const OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return l10n.profileCalorieGoalRequired; // l10n: "Daily Calorie Goal cannot be empty."
                      }
                      if (int.tryParse(value.trim()) == null || int.parse(value.trim()) <= 0) {
                        return l10n.profileCalorieGoalInvalid; // l10n: "Please enter a valid positive number."
                      }
                      return null;
                    },
                    onChanged: (value) => setState(() {})),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: authController.signOut,
                      icon: const Icon(Icons.logout),
                      label: Text(l10n.profileSignOutButton), // l10n: "Sign Out"
                      style: FilledButton.styleFrom(
                        backgroundColor: colorScheme.error,
                        foregroundColor: colorScheme.onError,
                        padding: const EdgeInsets.symmetric(vertical: 12)))),
                ])));
        }));
  }

  Widget _buildLoadingSkeleton(AppLocalizations l10n, TextTheme textTheme, ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: CircleAvatar(
                radius: 60,
                backgroundColor: colorScheme.surfaceContainerHighest)),
          const SizedBox(height: 24),
          Container(
              width: 100,
              height: 16,
              color: colorScheme.surfaceContainerHighest),
          const SizedBox(height: 8),
          Container(
              width: 200,
              height: 20,
              color: colorScheme.surfaceContainerHighest),
          const SizedBox(height: 16),
          Container(
              height: 56,
              color: colorScheme.surfaceContainerHighest),
          const SizedBox(height: 16),
          Container(
              height: 56,
              color: colorScheme.surfaceContainerHighest),
          const SizedBox(height: 32),
          Container(
              height: 48,
              width: double.infinity,
              color: colorScheme.surfaceContainerHighest),
        ]));
  }
}