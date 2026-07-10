import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:meal_mirror/config/nv_config.dart';
import 'package:meal_mirror/services/auth_service.dart';

/// NativeVibe managed authentication service implementation.
///
/// This service handles user sign-up, sign-in, anonymous sign-in, and sign-out
/// by interacting with the NativeVibe Edge Functions.
class NVAuthService implements AuthService {
  String? _token;
  Map<String, dynamic>? _currentUser;

  @override
  bool get isSignedIn => _token != null;
  @override
  Map<String, dynamic>? get currentUser => _currentUser;
  @override
  String? get token => _token;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'X-NV-Project': NVConfig.projectId,
        if (_token != null) 'X-NV-Token': _token!,
      };

  @override
  Future<Map<String, dynamic>> signUp(String email, String password, {String? displayName}) async {
    final res = await http.post(
      Uri.parse('${NVConfig.baseUrl}/nv-auth/sign-up'),
      headers: _headers,
      body: jsonEncode({'email': email, 'password': password, 'displayName': displayName}),
    );
    final body = jsonDecode(res.body);
    if (res.statusCode != 200) throw Exception(body['error'] ?? 'Sign-up failed');
    _token = body['token'];
    _currentUser = body['user'];
    return body;
  }

  @override
  Future<Map<String, dynamic>> signIn(String email, String password) async {
    final res = await http.post(
      Uri.parse('${NVConfig.baseUrl}/nv-auth/sign-in'),
      headers: _headers,
      body: jsonEncode({'email': email, 'password': password}),
    );
    final body = jsonDecode(res.body);
    if (res.statusCode != 200) throw Exception(body['error'] ?? 'Sign-in failed');
    _token = body['token'];
    _currentUser = body['user'];
    return body;
  }

  @override
  Future<Map<String, dynamic>> signInAnonymously() async {
    final res = await http.post(
      Uri.parse('${NVConfig.baseUrl}/nv-auth/anonymous'),
      headers: _headers,
    );
    final body = jsonDecode(res.body);
    if (res.statusCode != 200) throw Exception(body['error'] ?? 'Anonymous auth failed');
    _token = body['token'];
    _currentUser = body['user'];
    return body;
  }

  @override
  Future<void> signOut() async {
    await http.post(Uri.parse('${NVConfig.baseUrl}/nv-auth/sign-out'), headers: _headers);
    _token = null;
    _currentUser = null;
  }
}