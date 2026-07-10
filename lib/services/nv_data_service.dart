import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:meal_mirror/config/nv_config.dart';
import 'package:meal_mirror/services/auth_service.dart';
import 'package:meal_mirror/services/data_service.dart';

/// NativeVibe managed data service implementation.
///
/// This service provides CRUD operations for cloud data by interacting with
/// the NativeVibe Edge Functions. Access control is managed server-side.
class NVDataService implements DataService {
  final AuthService _auth;
  NVDataService(this._auth);

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'X-NV-Project': NVConfig.projectId,
        if (_auth.token != null) 'X-NV-Token': _auth.token!,
      };

  @override
  Future<Map<String, dynamic>> create(String collection, Map<String, dynamic> data, {String? docId}) async {
    final res = await http.post(
      Uri.parse('${NVConfig.baseUrl}/nv-data/create'),
      headers: _headers,
      body: jsonEncode({'collection': collection, 'data': data, 'docId': docId}),
    );
    return jsonDecode(res.body);
  }

  @override
  Future<Map<String, dynamic>?> read(String collection, String docId) async {
    final res = await http.get(
      Uri.parse('${NVConfig.baseUrl}/nv-data/read?collection=$collection&docId=$docId'),
      headers: _headers,
    );
    final body = jsonDecode(res.body);
    return body['document'];
  }

  @override
  Future<List<Map<String, dynamic>>> list(String collection, {int limit = 50, int offset = 0}) async {
    final res = await http.get(
      Uri.parse('${NVConfig.baseUrl}/nv-data/list?collection=$collection&limit=$limit&offset=$offset'),
      headers: _headers,
    );
    final body = jsonDecode(res.body);
    return List<Map<String, dynamic>>.from(body['documents'] ?? []);
  }

  @override
  Future<Map<String, dynamic>> update(String collection, String docId, Map<String, dynamic> data) async {
    final res = await http.put(
      Uri.parse('${NVConfig.baseUrl}/nv-data/update'),
      headers: _headers,
      body: jsonEncode({'collection': collection, 'docId': docId, 'data': data}),
    );
    return jsonDecode(res.body);
  }

  @override
  Future<void> delete(String collection, String docId) async {
    await http.delete(
      Uri.parse('${NVConfig.baseUrl}/nv-data/delete?collection=$collection&docId=$docId'),
      headers: _headers,
    );
  }
}