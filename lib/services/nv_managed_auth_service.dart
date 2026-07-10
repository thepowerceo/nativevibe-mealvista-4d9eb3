import 'package:meal_mirror/services/auth_service.dart';
import 'package:meal_mirror/services/nv_auth_service.dart'; // Original NVAuthService

// ARCHITECTURE: Wrapper for NativeVibe's managed authentication service
// to conform to the abstract AuthService interface.
class NVManagedAuthService implements AuthService {
  final NVAuthService _nvAuthService;

  NVManagedAuthService(this._nvAuthService);

  @override
  bool get isSignedIn => _nvAuthService.isSignedIn;

  @override
  Map<String, dynamic>? get currentUser => _nvAuthService.currentUser;

  @override
  String? get uid => _nvAuthService.currentUser?['uid'] as String?;

  @override
  Future<Map<String, dynamic>> signUp(String email, String password, {String? displayName}) {
    return _nvAuthService.signUp(email, password, displayName: displayName);
  }

  @override
  Future<Map<String, dynamic>> signIn(String email, String password) {
    return _nvAuthService.signIn(email, password);
  }

  @override
  Future<Map<String, dynamic>> signInAnonymously() {
    return _nvAuthService.signInAnonymously();
  }

  @override
  Future<void> signOut() {
    return _nvAuthService.signOut();
  }
}