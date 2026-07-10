import 'package:flutter/material.dart';
import 'package:macro_muse/models/user_profile.dart';
import 'package:macro_muse/services/nv_data_service.dart';
import 'package:macro_muse/providers/auth_controller.dart';

class ProfileProvider extends ChangeNotifier {
  final NVDataService _dataService;
  final AuthController _authController;

  UserProfile? _userProfile;
  bool _isLoading = false;
  String? _error;

  UserProfile? get userProfile => _userProfile;
  bool get isLoading => _isLoading;
  String? get error => _error;

  ProfileProvider(this._dataService, this._authController) {
    _authController.addListener(_onAuthChange);
    _initializeProfile();
  }

  @override
  void dispose() {
    _authController.removeListener(_onAuthChange);
    super.dispose();
  }

  void _onAuthChange() {
    _userProfile = null;
    _error = null;
    notifyListeners();
    _initializeProfile();
  }

  Future<void> _initializeProfile() async {
    if (!_authController.isSignedIn || _authController.currentUser == null) {
      _userProfile = null;
      _error = null;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final String userId = _authController.currentUser!['id'] as String;
      final Map<String, dynamic>? profileData = await _dataService.read('user_profiles', userId);

      if (profileData == null) {
        // Create a default profile if none exists
        _userProfile = _createDefaultProfile(userId, _authController.currentUser!['email'] as String?);
        await _dataService.create('user_profiles', _userProfile!.toJson(), docId: userId);
      } else {
        _userProfile = UserProfile.fromJson(profileData);
      }
    } catch (e) {
      _error = e.toString();
      debugPrint('Error initializing profile: $_error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  UserProfile _createDefaultProfile(String userId, String? email) {
    final now = DateTime.now();
    return UserProfile(
      id: userId,
      ownerUid: userId,
      email: email,
      displayName: _authController.currentUser!['displayName'] as String? ?? 'MealMirror User',
      dailyCalorieGoal: 2000,
      proteinGoalG: 120,
      carbGoalG: 220,
      fatGoalG: 65,
      preferredUnits: 'metric',
      activityLevel: 'moderate',
      onboardingCompleted: false,
      createdAt: now,
      updatedAt: now,
    );
  }

  Future<void> updateProfile(UserProfile updatedProfile) async {
    if (!_authController.isSignedIn || _authController.currentUser == null) {
      _error = 'User not signed in.';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _dataService.update('user_profiles', updatedProfile.id, updatedProfile.toJson());
      _userProfile = updatedProfile;
    } catch (e) {
      _error = e.toString();
      debugPrint('Error updating profile: $_error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}