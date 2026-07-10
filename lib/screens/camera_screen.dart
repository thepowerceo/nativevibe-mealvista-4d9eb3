import 'dart:io';
// kIsWeb guard: camera has no web support — wrap usage in if (!kIsWeb)
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:macro_muse/gen_l10n/app_localizations.dart';
// kIsWeb guard: permission_handler has no web support — wrap usage in if (!kIsWeb)
import 'package:permission_handler/permission_handler.dart';

enum CameraState {
  loading,
  ready,
  noPermission,
  error,
}

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  CameraState _cameraState = CameraState.loading;
  bool _isRearCameraSelected = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final CameraController? cameraController = _controller;

    // App state changed before we got the chance to initialize.
    if (cameraController == null || !cameraController.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      cameraController.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCameraController(cameraController.description);
    }
  }

  Future<void> _initializeCamera() async {
    if (kIsWeb) {
      setState(() => _cameraState = CameraState.error);
      return; // Camera plugin not fully supported on web for direct access
    }

    final status = await Permission.camera.request();
    if (status.isDenied || status.isPermanentlyDenied) {
      setState(() => _cameraState = CameraState.noPermission);
      return;
    }

    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        setState(() => _cameraState = CameraState.error);
        return;
      }

      // Prefer rear camera if available
      CameraDescription selectedCamera = _cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => _cameras.first);
      _isRearCameraSelected = selectedCamera.lensDirection == CameraLensDirection.back;

      await _initializeCameraController(selectedCamera);
    } on CameraException catch (e) {
      debugPrint('Error initializing camera: $e');
      setState(() => _cameraState = CameraState.error);
    } catch (e) {
      debugPrint('Unexpected error initializing camera: $e');
      setState(() => _cameraState = CameraState.error);
    }
  }

  Future<void> _initializeCameraController(CameraDescription cameraDescription) async {
    _controller = CameraController(
      cameraDescription,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg);

    try {
      await _controller!.initialize();
      if (!mounted) return;
      setState(() => _cameraState = CameraState.ready);
    } on CameraException catch (e) {
      debugPrint('Error initializing camera controller: $e');
      setState(() => _cameraState = CameraState.error);
    }
  }

  Future<void> _takePicture() async {
    if (_controller == null || !_controller!.value.isInitialized) {
      return;
    }
    try {
      final XFile file = await _controller!.takePicture();
      if (mounted) {
        context.push('/capture', extra: file.path);
      }
    } on CameraException catch (e) {
      debugPrint('Error taking picture: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.cameraCaptureError)), // l10n: Failed to capture image.
        );
      }
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null && mounted) {
      context.push('/capture', extra: image.path);
    }
  }

  void _toggleCamera() async {
    if (_cameras.isEmpty) return;

    _isRearCameraSelected = !_isRearCameraSelected;
    CameraDescription newCamera = _cameras.firstWhere(
      (camera) => camera.lensDirection == (_isRearCameraSelected ? CameraLensDirection.back : CameraLensDirection.front),
      orElse: () => _cameras.first);

    if (_controller != null) {
      await _controller!.dispose();
    }
    await _initializeCameraController(newCamera);
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    Widget bodyContent;
    switch (_cameraState) {
      case CameraState.loading:
        bodyContent = const Center(child: CircularProgressIndicator());
        break;
      case CameraState.ready:
        if (_controller == null || !_controller!.value.isInitialized) {
          bodyContent = Center(child: Text(localizations.cameraInitializing)); // l10n: Initializing camera...
        } else {
          bodyContent = Stack(
            children: [
              Positioned.fill(child: CameraPreview(_controller!)),
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 32.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        onPressed: _pickImage,
                        icon: const Icon(Icons.photo_library, size: 36),
                        color: Colors.white,
                        tooltip: localizations.cameraPickImage, // l10n: Pick image from gallery
                      ),
                      FloatingActionButton(
                        onPressed: _takePicture,
                        backgroundColor: colorScheme.primary,
                        child: const Icon(Icons.camera_alt, size: 36, color: Colors.white)),
                      IconButton(
                        onPressed: _toggleCamera,
                        icon: const Icon(Icons.flip_camera_ios, size: 36),
                        color: Colors.white,
                        tooltip: localizations.cameraFlipCamera, // l10n: Flip camera
                      ),
                    ]))),
            ]);
        }
        break;
      case CameraState.noPermission:
        bodyContent = Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.no_photography_outlined, size: 64, color: colorScheme.error),
                const SizedBox(height: 16),
                Text(
                  localizations.cameraPermissionDeniedTitle, // l10n: Camera Permission Denied
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text(
                  localizations.cameraPermissionDeniedBody, // l10n: Please grant camera permission in settings to use this feature.
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => openAppSettings(),
                  child: Text(localizations.cameraOpenSettings), // l10n: Open Settings
                ),
              ])));
        break;
      case CameraState.error:
        bodyContent = Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: colorScheme.error),
                const SizedBox(height: 16),
                Text(
                  localizations.cameraErrorTitle, // l10n: Camera Error
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text(
                  kIsWeb ? localizations.cameraWebNotSupported : localizations.cameraGenericError, // l10n: Camera is not fully supported on web. / An unexpected error occurred with the camera.
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center),
                if (!kIsWeb) ...[
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () => _initializeCamera(),
                    child: Text(localizations.cameraRetry), // l10n: Retry
                  ),
                ],
              ])));
        break;
    }

    return Scaffold(
      appBar: AppBar(title: Text(localizations.cameraScreenTitle)), // l10n: Take a Photo
      body: bodyContent);
  }
}