import 'dart:async';

// ARCHITECTURE: Abstract interface for authentication services.
// This allows for interchangeable implementations (e.g., NativeVibe managed, Firebase, custom).
abstract class AuthService {
  /// Returns true if a user is currently signed in.
  bool get isSignedIn;

  /// Returns the current user's information as a map, or null if not signed in.
  Map<String, dynamic>? get currentUser;

  /// Returns the current user's unique identifier, or null if not signed in.
  String? get uid;

  /// Signs up a new user with email and password.
  /// Returns a map containing user and token information.
  Future<Map<String, dynamic>> signUp(String email, String password, {String? displayName});

  /// Signs in an existing user with email and password.
  /// Returns a map containing user and token information.
  Future<Map<String, dynamic>> signIn(String email, String password);

  /// Signs in a user anonymously.
  /// Returns a map containing user and token information.
  Future<Map<String, dynamic>> signInAnonymously();

  /// Signs out the current user.
  Future<void> signOut();
}