import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:macro_muse/config/nv_config.dart';
import 'package:macro_muse/services/nv_auth_service.dart';

class NVDataService {
  final NVAuthService _auth;
  NVDataService(this._auth);

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'X-NV-Project': NVConfig.projectId,
    if (_auth.token != null) 'X-NV-Token': _auth.token!,
  };

  Future<Map<String, dynamic>> create(String collection, Map<String, dynamic> data, {String? docId}) async {
    final res = await http.post(
      Uri.parse('${NVConfig.baseUrl}/nv-data/create'),
      headers: _headers,
      body: jsonEncode({'collection': collection, 'data': data, 'docId': docId}),
    );
    return jsonDecode(res.body);
  }

  Future<Map<String, dynamic>?> read(String collection, String docId) async {
    final res = await http.get(
      Uri.parse('${NVConfig.baseUrl}/nv-data/read?collection=$collection&docId=$docId'),
      headers: _headers,
    );
    final body = jsonDecode(res.body);
    return body['document'];
  }

  /// Lists documents visible to the current user under the configured policy.
  /// By default this is owner-only; for collections with a `public_read` or
  /// `shared` policy, this returns all documents.
  Future<List<Map<String, dynamic>>> list(String collection, {int limit = 50, int offset = 0}) async {
    final res = await http.get(
      Uri.parse('${NVConfig.baseUrl}/nv-data/list?collection=$collection&limit=$limit&offset=$offset'),
      headers: _headers,
    );
    final body = jsonDecode(res.body);
    return List<Map<String, dynamic>>.from(body['documents'] ?? []);
  }

  Future<Map<String, dynamic>> update(String collection, String docId, Map<String, dynamic> data) async {
    final res = await http.put(
      Uri.parse('${NVConfig.baseUrl}/nv-data/update'),
      headers: _headers,
      body: jsonEncode({'collection': collection, 'docId': docId, 'data': data}),
    );
    return jsonDecode(res.body);
  }

  /// Always owner-only. The server rejects deletes by non-owners regardless
  /// of the collection policy.
  Future<void> delete(String collection, String docId) async {
    await http.delete(
      Uri.parse('${NVConfig.baseUrl}/nv-data/delete?collection=$collection&docId=$docId'),
      headers: {..._headers, 'Content-Type': 'application/json'},
    );
  }
}