import 'package:flutter/foundation.dart';
import 'package:macro_muse/services/nv_auth_service.dart';

class AuthController extends ChangeNotifier {
  final NVAuthService _auth;
  AuthController(this._auth);
  bool get isSignedIn => _auth.isSignedIn;
  Map<String, dynamic>? get currentUser => _auth.currentUser;
  Future<void> signUp(String email, String password) async { await _auth.signUp(email, password); notifyListeners(); }
  Future<void> signIn(String email, String password) async { await _auth.signIn(email, password); notifyListeners(); }
  Future<void> signInAnonymously() async { await _auth.signInAnonymously(); notifyListeners(); }
  Future<void> signOut() async { await _auth.signOut(); notifyListeners(); }
}