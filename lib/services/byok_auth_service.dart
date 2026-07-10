import 'dart:async';
import 'package:meal_mirror/services/auth_service.dart';

// ARCHITECTURE: Placeholder BYOK authentication service.
// TRADEOFF: This is a dummy implementation as no specific BYOK auth provider was specified.
// It will always return not signed in and throw errors for auth operations.
class BYOKAuthService implements AuthService {
  @override
  bool get isSignedIn => false;

  @override
  Map<String, dynamic>? get currentUser => null;

  @override
  String? get uid => null;

  @override
  Future<Map<String, dynamic>> signUp(String email, String password, {String? displayName}) {
    throw UnimplementedError('BYOKAuthService.signUp not implemented. Specify a BYOK auth provider.');
  }

  @override
  Future<Map<String, dynamic>> signIn(String email, String password) {
    throw UnimplementedError('BYOKAuthService.signIn not implemented. Specify a BYOK auth provider.');
  }

  @override
  Future<Map<String, dynamic>> signInAnonymously() {
    throw UnimplementedError('BYOKAuthService.signInAnonymously not implemented. Specify a BYOK auth provider.');
  }

  @override
  Future<void> signOut() async {
    // No-op for a dummy service.
  }
}