import 'package:flutter/material.dart';
// kIsWeb guard: camera has no web support Ã¢ÂÂ wrap usage in if (!kIsWeb)
import 'package:camera/camera.dart';
// kIsWeb guard: permission_handler has no web support Ã¢ÂÂ wrap usage in if (!kIsWeb)
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:macro_muse/widgets/manual_meal_form.dart';
import 'package:macro_muse/providers/meal_provider.dart'; // Assuming this exists
import 'package:macro_muse/gen_l10n/app_localizations.dart'; // Assuming this exists

// ARCHITECTURE: Enum for camera state management
enum _CameraState {
  loading,
  available,
  unavailable,
  permissionDenied,
}

// ARCHITECTURE: Enum for UI mode selection
enum _UIMode {
  camera,
  manual,
}

class MealCaptureScreen extends StatefulWidget {
  const MealCaptureScreen({super.key});

  @override
  State<MealCaptureScreen> createState() => _MealCaptureScreenState();
}

class _MealCaptureScreenState extends State<MealCaptureScreen> with WidgetsBindingObserver {
  CameraController? _cameraController;
  _CameraState _cameraState = _CameraState.loading;
  _UIMode _uiMode = _UIMode.camera; // USER_DECISION: Default to camera if available

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCameraAndPermissions();
  }

  // TRADEOFF: Using kIsWeb to handle camera unavailability on web.
  // FUTURE_WORK: Implement a more robust platform-specific camera initialization.
  Future<void> _initializeCameraAndPermissions() async {
    if (kIsWeb) {
      setState(() {
        _cameraState = _CameraState.unavailable;
        _uiMode = _UIMode.manual; // Default to manual on web
      });
      return;
    }

    final status = await Permission.camera.request();
    if (status.isGranted) {
      try {
        final cameras = await availableCameras();
        if (cameras.isEmpty) {
          setState(() {
            _cameraState = _CameraState.unavailable;
            _uiMode = _UIMode.manual;
          });
          return;
        }
        _cameraController = CameraController(
          cameras[0],
          ResolutionPreset.medium,
          enableAudio: false);
        await _cameraController!.initialize();
        setState(() {
          _cameraState = _CameraState.available;
          _uiMode = _UIMode.camera;
        });
      } on CameraException catch (e) {
        debugPrint('Camera error: $e');
        setState(() {
          _cameraState = _CameraState.unavailable;
          _uiMode = _UIMode.manual;
        });
      }
    } else {
      setState(() {
        _cameraState = _CameraState.permissionDenied;
        _uiMode = _UIMode.manual; // Default to manual if permission denied
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }
    if (state == AppLifecycleState.inactive) {
      _cameraController?.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCameraAndPermissions(); // Re-initialize camera on resume
    }
  }

  Future<void> _takePicture() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }
    try {
      final image = await _cameraController!.takePicture();
      // USER_DECISION: Simulate AI processing and then switch to manual form for confirmation/editing.
      // FUTURE_WORK: Integrate actual AI image processing here.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.imageCapturedProcessing)), // l10n: "Image captured, processing..."
      );
      // For now, after capture, we'll just switch to manual form to simulate AI output
      // and allow user to confirm/edit.
      setState(() {
        _uiMode = _UIMode.manual;
      });
    } on CameraException catch (e) {
      debugPrint('Error taking picture: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.failedToCaptureImage)), // l10n: "Failed to capture image."
      );
      setState(() {
        _uiMode = _UIMode.manual; // Fallback to manual on capture failure
      });
    }
  }

  void _onSaveMeal(Map<String, dynamic> mealData) async {
    final mealProvider = context.read<MealProvider>();
    try {
      await mealProvider.addMeal(mealData);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.mealSavedSuccessfully)), // l10n: "Meal saved successfully!"
        );
        Navigator.of(context).pop(); // Go back after saving
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${AppLocalizations.of(context)!.failedToSaveMeal}: $e')), // l10n: "Failed to save meal"
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(appLocalizations.captureMeal), // l10n: "Capture Meal"
        actions: [
          if (_cameraState == _CameraState.available && !kIsWeb)
            IconButton(
              icon: Icon(_uiMode == _UIMode.camera ? Icons.edit : Icons.camera_alt),
              semanticLabel: _uiMode == _UIMode.camera ? appLocalizations.manualEntry : appLocalizations.cameraCapture, // l10n: "Manual Entry", "Camera Capture"
              onPressed: () {
                setState(() {
                  _uiMode = _uiMode == _UIMode.camera ? _UIMode.manual : _UIMode.camera;
                });
              }),
        ]),
      body: _buildBody(appLocalizations),
      floatingActionButton: _uiMode == _UIMode.camera && _cameraState == _CameraState.available && !kIsWeb
          ? FloatingActionButton(
              onPressed: _takePicture,
              child: const Icon(Icons.camera),
              semanticLabel: appLocalizations.takePicture, // l10n: "Take Picture"
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat);
  }

  Widget _buildBody(AppLocalizations appLocalizations) {
    if (_uiMode == _UIMode.manual) {
      String? message;
      if (_cameraState == _CameraState.permissionDenied) {
        message = appLocalizations.cameraPermissionDeniedMessage; // l10n: "Camera permission denied. Please enable it in settings to use camera capture."
      } else if (_cameraState == _CameraState.unavailable || kIsWeb) {
        message = appLocalizations.cameraUnavailableMessage; // l10n: "Camera is not available on this device or platform. Please use manual entry."
      } else if (_cameraState == _CameraState.loading) {
        // TRADEOFF: If camera is stuck in loading and we default to manual, provide a message.
        message = appLocalizations.cameraLoadingFallbackMessage; // l10n: "Camera is still loading or encountered an issue. Please use manual entry."
      }

      return Column(
        children: [
          if (message != null)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          Expanded(
            child: ManualMealForm(onSave: _onSaveMeal),
          ),
        ],
      );
    } else if (_cameraState == _CameraState.loading) {
      return Center(child: CircularProgressIndicator(semanticLabel: appLocalizations.loadingCamera)); // l10n: "Loading camera..."
    } else if (_cameraState == _CameraState.available && _cameraController != null && _cameraController!.value.isInitialized) {
      return Center(
        child: CameraPreview(_cameraController!));
    }
    // Fallback for any other unexpected camera state
    return Center(child: Text(appLocalizations.cameraError)); // l10n: "Camera error or not available."
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    super.dispose();
  }
}