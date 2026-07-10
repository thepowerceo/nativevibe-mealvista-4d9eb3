import 'package:flutter/foundation.dart';
import 'package:meal_mirror/models/user_profile.dart';
import 'package:meal_mirror/providers/auth_controller.dart';
import 'package:meal_mirror/services/api_service.dart';

/// Manages the user's profile data and daily calorie goal.
class ProfileProvider extends ChangeNotifier {
  AuthController _auth;
  final ApiService _apiService;

  UserProfile? _userProfile;
  bool _isLoading = false;
  String? _errorMessage;

  /// Constructs a [ProfileProvider].
  ProfileProvider(this._auth, this._apiService) {
    _auth.addListener(_onAuthChange);
    _onAuthChange(); // Initial load based on current auth state
  }

  /// Updates the [AuthController] instance. Used by [ChangeNotifierProxyProvider].
  void updateAuth(AuthController newAuth) {
    if (_auth != newAuth) {
      _auth.removeListener(_onAuthChange);
      _auth = newAuth;
      _auth.addListener(_onAuthChange);
      _onAuthChange();
    }
  }

  /// Handles changes in authentication state to fetch or clear user profile.
  Future<void> _onAuthChange() async {
    if (_auth.isSignedIn && _auth.currentUser != null) {
      await fetchUserProfile();
    } else {
      _userProfile = null;
      notifyListeners();
    }
  }

  UserProfile? get userProfile => _userProfile;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Fetches the user's profile from the backend.
  /// If no profile exists, a default one is created.
  Future<void> fetchUserProfile() async {
    if (_isLoading || !_auth.isSignedIn || _auth.currentUser == null) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final String userId = _auth.currentUser!['id'] as String;
      UserProfile? fetchedProfile = await _apiService.fetchUserProfile(userId);

      if (fetchedProfile == null) {
        // USER_DECISION: Create a default profile if none exists.
        // l10n: "New User"
        final defaultProfile = UserProfile(
          id: userId,
          email: _auth.currentUser!['email'] as String? ?? 'unknown@example.com',
          displayName: _auth.currentUser!['displayName'] as String? ?? 'New User',
          dailyCalorieGoal: 2000,
        );
        _userProfile = await _apiService.createUserProfile(userId, defaultProfile.toJson());
      } else {
        _userProfile = fetchedProfile;
      }
    } catch (e) {
      _errorMessage = 'Failed to load profile: $e'; // l10n: "Failed to load profile: "
      debugPrint('Error fetching user profile: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Updates the user's profile with the given data.
  Future<void> updateUserProfile(Map<String, dynamic> data) async {
    if (_isLoading || !_auth.isSignedIn || _auth.currentUser == null || _userProfile == null) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final String userId = _auth.currentUser!['id'] as String;
      final updatedProfile = await _apiService.updateUserProfile(userId, data);
      _userProfile = updatedProfile;
    } catch (e) {
      _errorMessage = 'Failed to update profile: $e'; // l10n: "Failed to update profile: "
      debugPrint('Error updating user profile: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChange);
    super.dispose();
  }
}