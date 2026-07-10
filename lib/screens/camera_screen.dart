import 'dart:io';
// kIsWeb guard: camera has no web support — wrap usage in if (!kIsWeb)
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
// kIsWeb guard: permission_handler has no web support — wrap usage in if (!kIsWeb)
import 'package:permission_handler/permission_handler.dart';
import 'package:meal_mirror/gen_l10n/app_localizations.dart';

// ARCHITECTURE: Camera screen for capturing meal photos.
class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  bool _isCameraInitialized = false;
  bool _isRearCameraSelected = true;
  bool _isPermissionGranted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkCameraPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_controller == null || !_controller!.value.isInitialized) {
      return;
    }
    if (state == AppLifecycleState.inactive) {
      _controller?.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  Future<void> _checkCameraPermission() async {
    if (kIsWeb) {
      // USER_DECISION: Camera is not fully supported on web for direct capture.
      // Fallback to image picker for web.
      setState(() {
        _isPermissionGranted = true; // Assume granted for web picker
        _isCameraInitialized = true;
      });
      return;
    }

    final status = await Permission.camera.status;
    if (status.isGranted) {
      setState(() {
        _isPermissionGranted = true;
      });
      await _initializeCamera();
    } else if (status.isDenied) {
      final result = await Permission.camera.request();
      if (result.isGranted) {
        setState(() {
          _isPermissionGranted = true;
        });
        await _initializeCamera();
      } else {
        setState(() {
          _isPermissionGranted = false;
        });
      }
    } else if (status.isPermanentlyDenied) {
      setState(() {
        _isPermissionGranted = false;
      });
    }
  }

  Future<void> _initializeCamera() async {
    if (kIsWeb) return; // Already handled for web

    // ARCHITECTURE: Use global cameras list initialized in main.dart
    _cameras = cameras;
    if (_cameras!.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.newMealEntryNoCameraAvailableMessage)), // l10n: