import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:meal_mirror/gen_l10n/app_localizations.dart';
import 'package:meal_mirror/models/identified_food_item.dart';
import 'package:meal_mirror/models/meal_log.dart';
import 'package:meal_mirror/providers/auth_controller.dart';
import 'package:meal_mirror/services/nv_ai_service.dart';
import 'package:meal_mirror/services/nv_storage_service.dart';
import 'package:meal_mirror/widgets/shared/shimmer_effect.dart';
import 'package:meal_mirror/main.dart'; // For uuid global variable

// ARCHITECTURE: Screen to display captured image and show AI analysis progress.
class MealAnalysisScreen extends StatefulWidget {
  final String imagePath;

  const MealAnalysisScreen({super.key, required this.imagePath});

  @override
  State<MealAnalysisScreen> createState() => _MealAnalysisScreenState();
}

class _MealAnalysisScreenState extends State<MealAnalysisScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  String? _uploadedImageUrl;
  String? _uploadedStoragePath;
  MealLog? _analyzedMealLog;

  @override
  void initState() {
    super.initState();
    _performAnalysis();
  }

  Future<void> _performAnalysis() async {
    final auth = context.read<AuthController>();
    final storageService = context.read<NVStorageService>();
    final aiService = context.read<NVAiService>();
    final appLocalizations = AppLocalizations.of(context)!;

    if (!auth.isSignedIn || auth.currentUser == null) {
      setState(() {
        _errorMessage = appLocalizations.profileNotLoggedInMessage; // l10n: