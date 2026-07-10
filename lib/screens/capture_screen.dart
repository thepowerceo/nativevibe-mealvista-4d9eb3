import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // For kIsWeb
import 'package:image_picker/image_picker.dart';
// kIsWeb guard: permission_handler has no web support — wrap usage in if (!kIsWeb)
import 'package:permission_handler/permission_handler.dart';
import 'package:meal_mirror/widgets/manual_meal_form.dart';
import 'package:meal_mirror/gen_l10n/app_localizations.dart'; // Assuming l10n is set up

class CaptureScreen extends StatefulWidget {
  const CaptureScreen({super.key});

  @override
  State<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> {
  bool _hasCameraPermission = false;
  bool _showManualForm = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _checkCameraPermission();
  }

  // ARCHITECTURE: Check camera permission and update UI state.
  Future<void> _checkCameraPermission() async {
    if (kIsWeb) {
      // On web, camera access is usually handled by the browser directly
      // or via image_picker's web implementation. No explicit permission_handler needed.
      // We'll default to showing camera options, but allow switching to manual.
      setState(() {
        _hasCameraPermission = true; // Assume web camera is "available"
        _showManualForm = false; // Start with camera options on web
      });
      return;
    }

    final status = await Permission.camera.status;
    if (status.isGranted) {
      setState(() {
        _hasCameraPermission = true;
        _showManualForm = false;
      });
    } else if (status.isDenied || status.isPermanentlyDenied) {
      setState(() {
        _hasCameraPermission = false;
        _showManualForm = true; // Default to manual form if permission denied
      });
    } else {
      // Permission not yet determined, request it
      final requestedStatus = await Permission.camera.request();
      if (requestedStatus.isGranted) {
        setState(() {
          _hasCameraPermission = true;
          _showManualForm = false;
        });
      } else {
        setState(() {
          _hasCameraPermission = false;
          _showManualForm = true; // Default to manual form if permission denied
        });
      }
    }
  }

  // USER_DECISION: Handle capture failure by showing a snackbar and switching to manual form.
  void _handleCaptureFailure(String errorMessage) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(errorMessage)));
    setState(() {
      _showManualForm = true;
    });
  }

  // TRADEOFF: Using image_picker for simplicity, actual camera preview requires camera package.
  Future<void> _takePhoto() async {
    if (kIsWeb) {
      _handleCaptureFailure(AppLocalizations.of(context)!.cameraFunctionalityLimitedWeb); // l10n: "Camera functionality is limited on web. Please use 'Pick from Gallery'."
      return;
    }
    try {
      final XFile? photo = await _picker.pickImage(source: ImageSource.camera);
      if (photo != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${AppLocalizations.of(context)!.photoCaptured}: ${photo.path}')), // l10n: "Photo captured"
        );
        // Future improvement: Implement AI analysis or display captured image
      } else {
        // User cancelled photo capture, do nothing.
      }
    } catch (e) {
      _handleCaptureFailure('${AppLocalizations.of(context)!.failedToCapturePhoto}: $e'); // l10n: "Failed to capture photo"
    }
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${AppLocalizations.of(context)!.imageSelected}: ${image.path}')), // l10n: "Image selected"
        );
        // Future improvement: Implement AI analysis or display selected image
      } else {
        // User cancelled image selection, do nothing.
      }
    } catch (e) {
      _handleCaptureFailure('${AppLocalizations.of(context)!.failedToPickImage}: $e'); // l10n: "Failed to pick image"
    }
  }

  void _toggleManualForm() {
    setState(() {
      _showManualForm = !_showManualForm;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.captureMeal), // l10n: "Capture Meal"
        actions: [
          IconButton(
            icon: Icon(_showManualForm ? Icons.camera_alt : Icons.edit_note),
            tooltip: _showManualForm ? l10n.useCamera : l10n.enterManually, // l10n: "Use Camera", "Enter Manually"
            onPressed: _toggleManualForm),
        ]),
      body: _showManualForm
          ? ManualMealForm(
              onMealAdded: () {
                // Optionally navigate away or show a confirmation
                // For now, just clear the form and show snackbar handled by form itself
              })
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (!_hasCameraPermission && !kIsWeb) ...[
                    // Only show this message if on native and permission is explicitly denied
                    Icon(Icons.no_photography, size: 80, color: Theme.of(context).colorScheme.error),
                    const SizedBox(height: 16),
                    Text(
                      l10n.cameraPermissionDenied, // l10n: "Camera permission denied."
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(
                      l10n.pleaseGrantCameraPermission, // l10n: "Please grant camera permission in settings to use this feature."
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () {
                        openAppSettings(); // Opens app settings for user to grant permission
                      },
                      child: Text(l10n.openSettings), // l10n: "Open Settings"
                    ),
                  ] else ...[
                    // Camera options (or web fallback)
                    Icon(Icons.camera_alt, size: 80, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(height: 16),
                    Text(
                      l10n.captureOrSelectImage, // l10n: "Capture or Select Image"
                      style: Theme.of(context).textTheme.headlineSmall,
                      textAlign: TextAlign.center),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: _takePhoto,
                      icon: const Icon(Icons.camera),
                      label: Text(l10n.takePhoto), // l10n: "Take Photo"
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12))),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _pickImageFromGallery,
                      icon: const Icon(Icons.photo_library),
                      label: Text(l10n.pickFromGallery), // l10n: "Pick from Gallery"
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12))),
                  ],
                ])));
  }
}