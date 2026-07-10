import 'dart:io';
import 'dart:typed_data';

// kIsWeb guard: camera has no web support â wrap usage in if (!kIsWeb)
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:macro_muse/gen_l10n/app_localizations.dart';
import 'package:macro_muse/models/meal_log.dart'; // Not directly used here, but might be in future analysis flow
import 'package:macro_muse/providers/meal_provider.dart'; // Not directly used here
import 'package:macro_muse/services/api_service.dart'; // Not directly used here
import 'package:macro_muse/widgets/shared/shimmer_effect.dart'; // Not used for this implementation
// kIsWeb guard: permission_handler has no web support â wrap usage in if (!kIsWeb)
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

// ARCHITECTURE: Global variable to store available cameras.
// This is initialized once in main or a dedicated camera service.
// USER_DECISION: Importing from main.dart to use the globally initialized list.
import 'package:macro_muse/main.dart' show cameras; // Import the global cameras list

enum CameraState {
  initializing,
  ready,
  permissionDenied,
  takingPicture,
  pictureTaken,
  // Removed analyzing, analysisComplete, error from here as analysis is a separate screen
  error, // Generic error state
}

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _controller;
  Future<void>? _initializeControllerFuture;
  CameraState _cameraState = CameraState.initializing;
  XFile? _capturedImage;
  String? _errorMessage;
  int _selectedCameraIdx = 0; // To switch between front/back cameras

  @override
  void initState() {
    super.initState();
    _checkCameraPermissionAndInitialize();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _checkCameraPermissionAndInitialize() async {
    if (kIsWeb) {
      setState(() {
        _cameraState = CameraState.error;
        _errorMessage = AppLocalizations.of(context)!.cameraWebNotSupported; // l10n: "Camera is not supported on web. Please use a mobile device."
      });
      return;
    }

    // ARCHITECTURE: Request camera permission for native platforms.
    final status = await Permission.camera.request();
    if (status.isGranted) {
      if (cameras.isEmpty) {
        setState(() {
          _cameraState = CameraState.error;
          _errorMessage = AppLocalizations.of(context)!.noCamerasFound; // l10n: "No cameras found on this device."
        });
        return;
      }
      _initializeCamera(cameras[_selectedCameraIdx]);
    } else {
      setState(() {
        _cameraState = CameraState.permissionDenied;
        _errorMessage = AppLocalizations.of(context)!.cameraPermissionDenied; // l10n: "Camera permission denied. Please enable it in settings."
      });
    }
  }

  Future<void> _initializeCamera(CameraDescription cameraDescription) async {
    _controller = CameraController(
      cameraDescription,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    _initializeControllerFuture = _controller!.initialize().then((_) {
      if (!mounted) return;
      setState(() {
        _cameraState = CameraState.ready;
      });
    }).catchError((Object e) {
      if (e is CameraException) {
        switch (e.code) {
          case 'CameraAccessDenied':
            setState(() {
              _cameraState = CameraState.permissionDenied;
              _errorMessage = AppLocalizations.of(context)!.cameraPermissionDenied; // l10n: "Camera permission denied. Please enable it in settings."
            });
            break;
          default:
            setState(() {
              _cameraState = CameraState.error;
              _errorMessage = AppLocalizations.of(context)!.cameraError(e.description ?? 'Unknown camera error'); // l10n: "Camera error: {error}"
            });
            break;
        }
      }
    });
  }

  Future<void> _takePicture() async {
    if (_controller == null || !_controller!.value.isInitialized) {
      return;
    }
    try {
      setState(() {
        _cameraState = CameraState.takingPicture;
      });
      await _initializeControllerFuture;
      final XFile image = await _controller!.takePicture();
      if (!mounted) return;
      setState(() {
        _capturedImage = image;
        _cameraState = CameraState.pictureTaken;
      });
      // USER_DECISION: Navigate to analysis screen after picture is taken.
      context.pushReplacement('/analysis_placeholder', extra: image.path);
    } on CameraException catch (e) {
      if (!mounted) return;
      setState(() {
        _cameraState = CameraState.error;
        _errorMessage = AppLocalizations.of(context)!.cameraError(e.description ?? 'Failed to take picture'); // l10n: "Camera error: {error}"
      });
    }
  }

  Future<void> _switchCamera() async {
    if (cameras.length < 2) return; // Only switch if more than one camera is available

    _selectedCameraIdx = (_selectedCameraIdx + 1) % cameras.length;
    setState(() {
      _cameraState = CameraState.initializing;
      _controller?.dispose(); // Dispose current controller
      _controller = null;
    });
    await _initializeCamera(cameras[_selectedCameraIdx]);
  }

  Future<void> _pickImageFromGallery() async {
    if (kIsWeb) {
      // For web, image_picker is the primary way to get images.
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      if (image != null && mounted) {
        context.pushReplacement('/analysis_placeholder', extra: image.path);
      }
      return;
    }

    // For native, use image_picker for gallery.
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null && mounted) {
      context.pushReplacement('/analysis_placeholder', extra: image.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.takePhoto), // l10n: "Take Photo"
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      backgroundColor: Colors.black,
      body: _buildBody(l10n),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    switch (_cameraState) {
      case CameraState.initializing:
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(color: Colors.white),
              const SizedBox(height: 16),
              Text(l10n.initializingCamera, style: const TextStyle(color: Colors.white)), // l10n: "Initializing camera..."
            ],
          ),
        );
      case CameraState.permissionDenied:
      case CameraState.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, color: Colors.red.shade400, size: 64),
                const SizedBox(height: 16),
                Text(
                  _errorMessage ?? l10n.unknownError, // l10n: "An unknown error occurred."
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.red.shade400, fontSize: 16),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    if (_cameraState == CameraState.permissionDenied) {
                      openAppSettings(); // Open app settings to allow user to grant permission
                    } else {
                      _checkCameraPermissionAndInitialize(); // Retry initialization
                    }
                  },
                  child: Text(
                    _cameraState == CameraState.permissionDenied
                        ? l10n.openSettings // l10n: "Open Settings"
                        : l10n.retry, // l10n: "Retry"
                  ),
                ),
              ],
            ),
          ),
        );
      case CameraState.ready:
      case CameraState.takingPicture:
        return FutureBuilder<void>(
          future: _initializeControllerFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              return Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Positioned.fill(
                    child: CameraPreview(_controller!),
                  ),
                  _cameraState == CameraState.takingPicture
                      ? const Center(child: CircularProgressIndicator(color: Colors.white))
                      : const SizedBox.shrink(),
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.photo_library, color: Colors.white, size: 30),
                          onPressed: _pickImageFromGallery,
                          tooltip: l10n.pickFromGallery, // l10n: "Pick from Gallery"
                        ),
                        FloatingActionButton(
                          onPressed: _takePicture,
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          child: const Icon(Icons.camera_alt, color: Colors.white),
                        ),
                        IconButton(
                          icon: const Icon(Icons.switch_camera, color: Colors.white, size: 30),
                          onPressed: _switchCamera,
                          tooltip: l10n.switchCamera, // l10n: "Switch Camera"
                        ),
                      ],
                    ),
                  ),
                ],
              );
            } else {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(color: Colors.white),
                    const SizedBox(height: 16),
                    Text(l10n.loadingCamera, style: const TextStyle(color: Colors.white)), // l10n: "Loading camera preview..."
                  ],
                ),
              );
            }
          },
        );
      case CameraState.pictureTaken:
        // This state should ideally not be reached as we navigate away immediately.
        // But as a fallback, we can show the captured image.
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_capturedImage != null)
                Expanded(
                  child: Image.file(
                    File(_capturedImage!.path),
                    fit: BoxFit.contain,
                  ),
                ),
              const SizedBox(height: 16),
              Text(l10n.pictureCaptured, style: const TextStyle(color: Colors.white)), // l10n: "Picture captured!"
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _capturedImage = null;
                        _cameraState = CameraState.ready; // Go back to camera preview
                      });
                    },
                    child: Text(l10n.retake), // l10n: "Retake"
                  ),
                  ElevatedButton(
                    onPressed: () {
                      if (_capturedImage != null) {
                        context.pushReplacement('/analysis_placeholder', extra: _capturedImage!.path);
                      }
                    },
                    child: Text(l10n.usePhoto), // l10n: "Use Photo"
                  ),
                ],
              ),
            ],
          ),
        );
    }
  }
}