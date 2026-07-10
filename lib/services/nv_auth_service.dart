import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:macro_muse/config/nv_config.dart';

class NVAuthService {
  String? _token;
  Map<String, dynamic>? _currentUser;

  bool get isSignedIn => _token != null;
  Map<String, dynamic>? get currentUser => _currentUser;
  String? get token => _token;

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'X-NV-Project': NVConfig.projectId,
    if (_token != null) 'X-NV-Token': _token!,
  };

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

  Future<void> signOut() async {
    await http.post(Uri.parse('${NVConfig.baseUrl}/nv-auth/sign-out'), headers: _headers);
    _token = null;
    _currentUser = null;
  }
}