import 'dart:io';
import 'dart:typed_data';

// kIsWeb guard: camera has no web support — wrap usage in if (!kIsWeb)
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:meal_vista/gen_l10n/app_localizations.dart';
import 'package:meal_vista/models/meal_log.dart';
import 'package:meal_vista/providers/meal_provider.dart';
import 'package:meal_vista/services/api_service.dart';
import 'package:meal_vista/widgets/shared/shimmer_effect.dart';
// kIsWeb guard: permission_handler has no web support — wrap usage in if (!kIsWeb)
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

// ARCHITECTURE: Global variable to store available cameras.
// This is initialized once in main or a dedicated camera service.
List<CameraDescription> cameras = [];

enum CameraState {
  initializing,
  ready,
  permissionDenied,
  takingPicture,
  pictureTaken,
  analyzing,
  analysisComplete,
  error,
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
  String? _foodName;
  double? _calories;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _checkCameraPermissionAndInitialize();
  }

  Future<void> _checkCameraPermissionAndInitialize() async {
    if (kIsWeb) {
      // Web doesn't use the 'camera' package directly for custom UI.
      // For web, we'll use image_picker to select/take photo.
      // This screen is primarily for native custom camera.
      // For now, we'll just show a message or redirect.
      setState(() {
        _cameraState = CameraState.error;
        _errorMessage = AppLocalizations.of(context)!.cameraWebNotSupported; // l10n: