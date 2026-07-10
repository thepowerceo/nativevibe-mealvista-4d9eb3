import 'package:flutter/material.dart';
// kIsWeb guard: camera has no web support â wrap usage in if (!kIsWeb)
import 'package:camera/camera.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/foundation.dart'; // For kIsWeb
// kIsWeb guard: permission_handler has no web support â wrap usage in if (!kIsWeb)
import 'package:permission_handler/permission_handler.dart';
import 'package:macro_muse/gen_l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';

class PhotoCaptureScreen extends StatefulWidget {
  const PhotoCaptureScreen({super.key});

  @override
  State<PhotoCaptureScreen> createState() => _PhotoCaptureScreenState();
}

class _PhotoCaptureScreenState extends State<PhotoCaptureScreen> {
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _isCameraInitialized = false;
  bool _isTakingPicture = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    if (kIsWeb) {
      setState(() {
        _errorMessage = AppLocalizations.of(context)!.cameraWebNotSupported; // l10n: "Camera is not supported on web for this feature."
      });
      return;
    }

    // Request camera permission
    final status = await Permission.camera.request();
    if (status.isDenied) {
      setState(() {
        _errorMessage = AppLocalizations.of(context)!.cameraPermissionDenied; // l10n: "Camera permission denied."
      });
      return;
    }
    if (status.isPermanentlyDenied) {
      setState(() {
        _errorMessage = AppLocalizations.of(context)!.cameraPermissionPermanentlyDenied; // l10n: "Camera permission permanently denied. Please enable from settings."
      });
      return;
    }

    try {
      _cameras = await availableCameras();
      if (_cameras!.isEmpty) {
        setState(() {
          _errorMessage = AppLocalizations.of(context)!.cameraNoCamerasFound; // l10n: "No cameras found."
        });
        return;
      }

      _cameraController = CameraController(
        _cameras![0], // Use the first available camera
        ResolutionPreset.medium,
        enableAudio: false);

      await _cameraController!.initialize();
      if (!mounted) return;
      setState(() {
        _isCameraInitialized = true;
      });
    } catch (e) {
      debugPrint('Error initializing camera: $e');
      setState(() {
        _errorMessage = AppLocalizations.of(context)!.cameraInitFailed(e.toString()); // l10n: "Failed to initialize camera: {error}"
      });
    }
  }

  Future<void> _takePicture() async {
    if (!_isCameraInitialized || _cameraController == null || _isTakingPicture) {
      return;
    }

    setState(() {
      _isTakingPicture = true;
    });

    try {
      final XFile file = await _cameraController!.takePicture();
      if (!mounted) return;
      context.go('/analysis', extra: file.path);
    } catch (e) {
      debugPrint('Error taking picture: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.cameraCaptureFailed(e.toString()))), // l10n: "Failed to take picture: {error}"
      );
    } finally {
      if (mounted) {
        setState(() {
          _isTakingPicture = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (_errorMessage != null) {
      return Scaffold(
        appBar: AppBar(title: Text(localizations.captureMealTitle)), // l10n: "Capture Meal"
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.camera_alt_outlined, size: 80, color: colorScheme.error),
                const SizedBox(height: 16),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: textTheme.titleMedium?.copyWith(color: colorScheme.error)),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () {
                    // Try re-initializing or open app settings
                    if (_errorMessage!.contains(localizations.cameraPermissionDenied) || _errorMessage!.contains(localizations.cameraPermissionPermanentlyDenied)) {
                      openAppSettings();
                    } else {
                      _initializeCamera();
                    }
                  },
                  icon: const Icon(Icons.refresh),
                  label: Text(
                    _errorMessage!.contains(localizations.cameraPermissionDenied) || _errorMessage!.contains(localizations.cameraPermissionPermanentlyDenied)
                        ? localizations.openSettingsButton
                        : localizations.retryButton, // l10n: "Open Settings" / "Retry"
                  )),
              ]))));
    }

    if (!_isCameraInitialized) {
      return Scaffold(
        appBar: AppBar(title: Text(localizations.captureMealTitle)), // l10n: "Capture Meal"
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: colorScheme.primary),
              const SizedBox(height: 16),
              Text(localizations.cameraInitializing, style: textTheme.bodyLarge), // l10n: "Initializing camera..."
            ])));
    }

    return Scaffold(
      appBar: AppBar(title: Text(localizations.captureMealTitle)), // l10n: "Capture Meal"
      body: Stack(
        children: [
          Positioned.fill(
            child: CameraPreview(_cameraController!)),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 32.0),
              child: FloatingActionButton(
                onPressed: _isTakingPicture ? null : _takePicture,
                backgroundColor: _isTakingPicture ? colorScheme.surfaceContainerHighest : colorScheme.primary,
                child: _isTakingPicture
                    ? CircularProgressIndicator(color: colorScheme.onPrimary, semanticLabel: localizations.cameraTakingPicture) // l10n: "Taking picture..."
                    : Icon(Icons.camera_alt, color: colorScheme.onPrimary, semanticLabel: localizations.cameraCaptureButton), // l10n: "Capture photo"
              ))),
        ]));
  }
}