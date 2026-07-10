import 'package:meal_mirror/models/meal_log.dart';
import 'package:meal_mirror/models/user_profile.dart';
import 'package:meal_mirror/services/ai_service.dart';
import 'package:meal_mirror/services/auth_service.dart';
import 'package:meal_mirror/services/data_service.dart';
import 'package:meal_mirror/services/storage_service.dart';

/// A service that provides a unified API for interacting with various backend services.
///
/// This service acts as a facade, abstracting away the details of the underlying
/// authentication, data, storage, and AI services.
class ApiService {
  final AuthService _authService;
  final DataService _dataService;
  final StorageService _storageService;
  final AiService _aiService;

  // ARCHITECTURE: Collection names for data storage.
  static const String COLLECTION_MEAL_LOGS = 'meal_logs';
  static const String COLLECTION_USER_PROFILES = 'user_profiles';

  /// Constructs an [ApiService] with the given backend services.
  ApiService(
    this._authService,
    this._dataService,
    this._storageService,
    this._aiService,
  );

  // --- Authentication Methods ---

  /// Signs up a new user with email and password.
  Future<Map<String, dynamic>> signUp(String email, String password, {String? displayName}) async {
    return _authService.signUp(email, password, displayName: displayName);
  }

  /// Signs in an existing user with email and password.
  Future<Map<String, dynamic>> signIn(String email, String password) async {
    return _authService.signIn(email, password);
  }

  /// Signs in a user anonymously.
  Future<Map<String, dynamic>> signInAnonymously() async {
    return _authService.signInAnonymously();
  }

  /// Signs out the current user.
  Future<dynamic> signOut() async {
    return _authService.signOut();
  }

  // --- AI Methods ---

  /// Analyzes an image to identify food and estimate calories.
  /// Returns a map containing the AI's response, e.g., food items and calorie estimates.
  Future<Map<String, dynamic>> analyzeMealImage(String imageUrl) async {
    // USER_DECISION: Use a specific prompt for meal analysis.
    // l10n: "Identify the food items in this image and estimate their total calorie count. Provide a list of items and their estimated calories." 
    final prompt = 'Identify the food items in this image and estimate their total calorie count. Provide a list of items and their estimated calories.';
    final response = await _aiService.chatVision(prompt, imageUrl);
    return response;
  }

  // --- Data Methods ---

  /// Logs a new meal entry.
  Future<MealLog> createMealLog(MealLog mealLog) async {
    final Map<String, dynamic> data = mealLog.toJson();
    final response = await _dataService.create(COLLECTION_MEAL_LOGS, data);
    return MealLog.fromJson(response);
  }

  /// Retrieves a list of meal logs for the current user.
  Future<List<MealLog>> listMealLogs() async {
    final List<Map<String, dynamic>> documents = await _dataService.list(COLLECTION_MEAL_LOGS);
    return documents.map((json) => MealLog.fromJson(json)).toList();
  }

  /// Deletes a meal log by its ID.
  Future<void> deleteMealLog(String mealId) async {
    return _dataService.delete(COLLECTION_MEAL_LOGS, mealId);
  }

  /// Fetches a user profile by user ID.
  Future<UserProfile?> fetchUserProfile(String userId) async {
    final Map<String, dynamic>? document = await _dataService.read(COLLECTION_USER_PROFILES, userId);
    if (document == null) return null;
    return UserProfile.fromJson(document);
  }

  /// Creates a new user profile.
  Future<UserProfile> createUserProfile(String userId, Map<String, dynamic> data) async {
    final response = await _dataService.create(COLLECTION_USER_PROFILES, data, docId: userId);
    return UserProfile.fromJson(response);
  }

  /// Updates an existing user profile.
  Future<UserProfile> updateUserProfile(String userId, Map<String, dynamic> data) async {
    final response = await _dataService.update(COLLECTION_USER_PROFILES, userId, data);
    return UserProfile.fromJson(response);
  }

  // --- Storage Methods ---

  /// Uploads an image to storage and returns its public URL.
  Future<String> uploadImage(String path, Uint8List bytes, {String contentType = 'application/octet-stream'}) async {
    return _storageService.upload(path, bytes, contentType: contentType);
  }
}