import 'package:flutter/material.dart';
// kIsWeb guard: camera has no web support â wrap usage in if (!kIsWeb)
import 'package:camera/camera.dart';
import 'package:go_router/go_router.dart';
// kIsWeb guard: permission_handler has no web support â wrap usage in if (!kIsWeb)
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart'; // For kIsWeb
import 'package:image_picker/image_picker.dart';

// USER_DECISION: Using a StatefulWidget for camera management and lifecycle.
class PhotoCaptureScreen extends StatefulWidget {
  const PhotoCaptureScreen({super.key});

  @override
  State<PhotoCaptureScreen> createState() => _PhotoCaptureScreenState();
}

class _PhotoCaptureScreenState extends State<PhotoCaptureScreen> {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  bool _isCameraInitialized = false;
  bool _isPermissionGranted = false;
  bool _isTakingPicture = false;

  @override
  void initState() {
    super.initState();
    _checkPermissionsAndInitializeCamera();
  }

  // ARCHITECTURE: Handles camera permissions and initialization.
  Future<void> _checkPermissionsAndInitializeCamera() async {
    if (kIsWeb) {
      // TRADEOFF: Camera is not directly supported on web in this manner.
      setState(() {
        _isPermissionGranted = false;
        _isCameraInitialized = true; // Mark as initialized to show message
      });
      return;
    }

    final status = await Permission.camera.request();
    if (status.isGranted) {
      setState(() {
        _isPermissionGranted = true;
      });
      await _initializeCamera();
    } else if (status.isDenied) {
      _showPermissionDeniedDialog();
    } else if (status.isPermanentlyDenied) {
      _showPermissionPermanentlyDeniedDialog();
    }
  }

  Future<void> _initializeCamera() async {
    if (!kIsWeb) {
      _cameras = await availableCameras();
      if (_cameras!.isEmpty) {
        // FUTURE_WORK: Handle no camera available more gracefully.
        _showErrorSnackBar('No cameras found.');
        return;
      }
      _controller = CameraController(
        _cameras![0], // Use the first available camera
        ResolutionPreset.high,
        enableAudio: false);

      try {
        await _controller!.initialize();
        if (!mounted) return;
        setState(() {
          _isCameraInitialized = true;
        });
      } on CameraException catch (e) {
        _showErrorSnackBar('Error initializing camera: ${e.description}');
      }
    }
  }

  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)));
    }
  }

  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Camera Permission Denied'),
        content: const Text('Please grant camera access to take photos.'),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('OK')),
        ]));
  }

  void _showPermissionPermanentlyDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Camera Permission Permanently Denied'),
        content: const Text('Camera access is permanently denied. Please enable it from app settings.'),
        actions: [
          TextButton(
            onPressed: () {
              context.pop();
              openAppSettings(); // Opens app settings for the user
            },
            child: const Text('Open Settings')),
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('Cancel')),
        ]));
  }

  // USER_DECISION: Captures a photo and navigates to analysis screen.
  Future<void> _takePicture() async {
    if (!_isCameraInitialized || _controller == null || _isTakingPicture) {
      return;
    }
    setState(() {
      _isTakingPicture = true;
    });
    try {
      final XFile image = await _controller!.takePicture();
      if (!mounted) return;
      context.push('/meal-analysis', extra: image.path);
    } on CameraException catch (e) {
      _showErrorSnackBar('Error taking picture: ${e.description}');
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
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Capture Meal'),
        backgroundColor: colorScheme.surfaceContainerHighest),
      body: kIsWeb
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.camera_alt_outlined, size: 96, color: colorScheme.onSurface.withOpacity(0.5)),
                    const SizedBox(height: 24),
                    Text(
                      'Camera is not supported on web for direct capture.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 16),
                    Text(
                      'Please use a mobile device or upload an image from your gallery.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: 24),
                    // FUTURE_WORK: Add an image upload button for web.
                    FilledButton.icon(
                      onPressed: () {
                        _showErrorSnackBar('Image upload not yet implemented.');
                      },
                      icon: const Icon(Icons.upload_file),
                      label: const Text('Upload Image')),
                  ])))
          : _isPermissionGranted
              ? (_isCameraInitialized && _controller != null && _controller!.value.isInitialized)
                  ? Stack(
                      children: [
                        Positioned.fill(child: CameraPreview(_controller!)),
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 32.0),
                            child: FloatingActionButton(
                              onPressed: _isTakingPicture ? null : _takePicture,
                              backgroundColor: colorScheme.primary,
                              foregroundColor: colorScheme.onPrimary,
                              child: _isTakingPicture
                                  ? const CircularProgressIndicator(color: Colors.white)
                                  : const Icon(Icons.camera_alt)))),
                      ])
                  : const Center(child: CircularProgressIndicator())
              : Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.no_photography_outlined, size: 96, color: colorScheme.onSurface.withOpacity(0.5)),
                        const SizedBox(height: 24),
                        Text(
                          'Camera access is required to capture meal photos.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: _checkPermissionsAndInitializeCamera,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry Permission')),
                      ]))));
  }
}