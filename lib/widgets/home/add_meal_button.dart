import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:macro_muse/gen_l10n/app_localizations.dart';
// kIsWeb guard: permission_handler has no web support Ã¢ÂÂ wrap usage in if (!kIsWeb)
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart'; // For kIsWeb

/// A floating action button to add a new meal, either by camera or manual entry.
class AddMealButton extends StatelessWidget {
  const AddMealButton({super.key});

  // USER_DECISION: Handle camera permission and navigate accordingly.
  Future<void> _onPressed(BuildContext context) async {
    if (kIsWeb) {
      // On web, camera package for custom UI is not fully supported.
      // Redirect to manual entry directly.
      context.go('/manual_meal_entry');
      return;
    }

    final status = await Permission.camera.status;
    if (status.isGranted) {
      context.go('/camera');
    } else if (status.isDenied || status.isPermanentlyDenied) {
      // If permission is denied, go to manual entry.
      context.go('/manual_meal_entry');
    } else {
      // If permission is not determined, request it.
      final result = await Permission.camera.request();
      if (result.isGranted) {
        context.go('/camera');
      } else {
        // If denied after request, go to manual entry.
        context.go('/manual_meal_entry');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return FloatingActionButton.extended(
      onPressed: () => _onPressed(context),
      label: Text(l10n.addMeal), // l10n: "Add Meal"
      icon: const Icon(Icons.add_a_photo),
      heroTag: 'addMealButton', // Unique tag for multiple FABs if needed
    );
  }
}