import 'dart:io';

// kIsWeb guard: camera has no web support — wrap usage in if (!kIsWeb)
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:macro_muse/gen_l10n/app_localizations.dart';
import 'package:macro_muse/widgets/capture/image_input_area.dart';
// kIsWeb guard: permission_handler has no web support — wrap usage in if (!kIsWeb)
import 'package:permission_handler/permission_handler.dart';

enum _UIMode { camera, gallery, manual }

enum _CameraState { initial, loading, ready, error, noPermission }

class MealCaptureScreen extends StatefulWidget {
  const MealCaptureScreen({super.key});

  @override
  State<MealCaptureScreen> createState() => _MealCaptureScreenState();
}

class _MealCaptureScreenState extends State<MealCaptureScreen> {
  CameraController? _cameraController;
  Future<void>? _initializeControllerFuture;
  _CameraState _cameraState = _CameraState.initial;
  XFile? _capturedImage;
  _UIMode _uiMode = _UIMode.camera;

  @override
  void initState() {
    super.initState();
    _checkCameraPermissionAndInitialize();
  }

  Future<void> _checkCameraPermissionAndInitialize() async {
    if (kIsWeb) {
      // ARCHITECTURE: Web does not support camera plugin directly, fallback to gallery/manual.
      setState(() {
        _uiMode = _UIMode.gallery;
        _cameraState = _CameraState.noPermission;
      });
      return;
    }

    final status = await Permission.camera.status;
    if (status.isGranted) {
      _initializeCamera();
    } else if (status.isDenied || status.isRestricted || status.isPermanentlyDenied) {
      setState(() {
        _cameraState = _CameraState.noPermission;
        _uiMode = _UIMode.manual; // USER_DECISION: Default to manual entry if camera permission is denied
      });
    } else {
      // Request permission if not determined yet
      final result = await Permission.camera.request();
      if (result.isGranted) {
        _initializeCamera();
      } else {
        setState(() {
          _cameraState = _CameraState.noPermission;
          _uiMode = _UIMode.manual; // USER_DECISION: Default to manual entry if camera permission is denied after request
        });
      }
    }
  }

  Future<void> _initializeCamera() async {
    setState(() {
      _cameraState = _CameraState.loading;
    });
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw Exception('No cameras found');
      }
      _cameraController = CameraController(
        cameras.first,
        ResolutionPreset.medium,
        enableAudio: false);
      _initializeControllerFuture = _cameraController!.initialize();
      await _initializeControllerFuture;
      setState(() {
        _cameraState = _CameraState.ready;
      });
    } catch (e) {
      debugPrint('Error initializing camera: $e');
      setState(() {
        _cameraState = _CameraState.error;
        _uiMode = _UIMode.manual; // USER_DECISION: Fallback to manual entry if camera initialization fails
      });
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _takePicture() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }
    try {
      await _initializeControllerFuture;
      final image = await _cameraController!.takePicture();
      setState(() {
        _capturedImage = image;
      });
      _navigateToAnalysis(image.path);
    } catch (e) {
      debugPrint('Error taking picture: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.cameraCaptureFailed)), // l10n: "Failed to capture image."
      );
    }
  }

  Future<void> _pickImageFromGallery() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _capturedImage = image;
      });
      _navigateToAnalysis(image.path);
    }
  }

  void _navigateToAnalysis(String imagePath) {
    context.push('/analysis', extra: imagePath);
  }

  void _navigateToManualEntry() {
    context.push('/manual-entry');
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.mealCaptureTitle), // l10n: "Capture Meal"
        actions: [
          if (_uiMode != _UIMode.manual)
            IconButton(
              icon: const Icon(Icons.edit_note),
              tooltip: localizations.manualEntryTooltip, // l10n: "Manual Entry"
              onPressed: () {
                setState(() {
                  _uiMode = _UIMode.manual;
                });
              }),
          if (_uiMode != _UIMode.gallery)
            IconButton(
              icon: const Icon(Icons.photo_library),
              tooltip: localizations.galleryTooltip, // l10n: "Pick from Gallery"
              onPressed: () {
                setState(() {
                  _uiMode = _UIMode.gallery;
                });
              }),
          if (_uiMode != _UIMode.camera && !kIsWeb && _cameraState != _CameraState.noPermission)
            IconButton(
              icon: const Icon(Icons.camera_alt),
              tooltip: localizations.cameraTooltip, // l10n: "Use Camera"
              onPressed: () {
                setState(() {
                  _uiMode = _UIMode.camera;
                });
              }),
        ]),
      body: _buildBody(localizations, colorScheme),
      floatingActionButton: _buildFab(localizations),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat);
  }

  Widget _buildBody(AppLocalizations localizations, ColorScheme colorScheme) {
    switch (_uiMode) {
      case _UIMode.camera:
        return _buildCameraView(localizations, colorScheme);
      case _UIMode.gallery:
        return _buildGalleryView(localizations, colorScheme);
      case _UIMode.manual:
        return _buildManualEntryView(localizations);
    }
  }

  Widget _buildCameraView(AppLocalizations localizations, ColorScheme colorScheme) {
    if (_cameraState == _CameraState.noPermission) {
      return _buildPermissionDeniedView(localizations, colorScheme);
    }
    if (_cameraState == _CameraState.error) {
      return _buildErrorView(localizations, colorScheme);
    }
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }
    return CameraPreview(_cameraController!);
  }

  Widget _buildGalleryView(AppLocalizations localizations, ColorScheme colorScheme) {
    return ImageInputArea(
      onTap: _pickImageFromGallery,
      icon: Icons.photo_library,
      label: localizations.pickImageFromGallery, // l10n: "Tap to pick image from gallery"
    );
  }

  Widget _buildManualEntryView(AppLocalizations localizations) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.edit_note,
            size: 96,
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3)),
          const SizedBox(height: 24),
          Text(
            localizations.manualEntryPrompt, // l10n: "Enter your meal details manually."
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: FilledButton(
              onPressed: _navigateToManualEntry,
              child: Text(localizations.startManualEntry), // l10n: "Start Manual Entry"
            )),
        ]));
  }

  Widget _buildPermissionDeniedView(AppLocalizations localizations, ColorScheme colorScheme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.no_photography_outlined,
              size: 96,
              color: colorScheme.error.withOpacity(0.5)),
            const SizedBox(height: 24),
            Text(
              localizations.cameraPermissionDeniedTitle, // l10n: "Camera Permission Denied"
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(
              localizations.cameraPermissionDeniedBody, // l10n: "Please grant camera access in your device settings to use this feature."
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurface.withOpacity(0.7)),
              textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => openAppSettings(),
              child: Text(localizations.openSettings), // l10n: "Open Settings"
            ),
          ])));
  }

  Widget _buildErrorView(AppLocalizations localizations, ColorScheme colorScheme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.camera_alt_off_outlined,
              size: 96,
              color: colorScheme.error.withOpacity(0.5)),
            const SizedBox(height: 24),
            Text(
              localizations.cameraErrorTitle, // l10n: "Camera Error"
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(
              localizations.cameraErrorBody, // l10n: "Could not access the camera. Please try again or use manual entry."
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurface.withOpacity(0.7)),
              textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _initializeCamera,
              child: Text(localizations.retryCamera), // l10n: "Retry Camera"
            ),
          ])));
  }

  Widget? _buildFab(AppLocalizations localizations) {
    if (_uiMode == _UIMode.camera && _cameraState == _CameraState.ready) {
      return FloatingActionButton(
        onPressed: _takePicture,
        child: const Icon(Icons.camera_alt));
    } else if (_uiMode == _UIMode.gallery) {
      return FloatingActionButton.extended(
        onPressed: _pickImageFromGallery,
        label: Text(localizations.pickImage), // l10n: "Pick Image"
        icon: const Icon(Icons.photo_library));
    } else if (_uiMode == _UIMode.manual) {
      return FloatingActionButton.extended(
        onPressed: _navigateToManualEntry,
        label: Text(localizations.startManualEntry), // l10n: "Start Manual Entry"
        icon: const Icon(Icons.edit_note));
    }
    return null;
  }
}