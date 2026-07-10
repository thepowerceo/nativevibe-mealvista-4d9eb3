import 'package:flutter/foundation.dart';
import 'package:meal_mirror/services/auth_service.dart'; // Use the interface

// ARCHITECTURE: Reactive wrapper for authentication service.
class AuthController extends ChangeNotifier {
  AuthService _auth; // Changed from final
  AuthController(this._auth);

  bool get isSignedIn => _auth.isSignedIn;
  Map<String, dynamic>? get currentUser => _auth.currentUser;
  String? get uid => _auth.uid;

  Future<void> signUp(String email, String password, {String? displayName}) async {
    await _auth.signUp(email, password, displayName: displayName);
    notifyListeners();
  }
  Future<void> signIn(String email, String password) async {
    await _auth.signIn(email, password);
    notifyListeners();
  }
  Future<void> signInAnonymously() async {
    await _auth.signInAnonymously();
    notifyListeners();
  }
  Future<void> signOut() async {
    await _auth.signOut();
    notifyListeners();
  }
}