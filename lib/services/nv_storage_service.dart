import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:meal_mirror/http_parser.dart';
import 'package:meal_mirror/config/nv_config.dart';
import 'package:meal_mirror/services/auth_service.dart';
import 'package:meal_mirror/services/storage_service.dart';

/// NativeVibe managed storage service implementation.
///
/// This service handles file uploads, URL retrieval, listing, and deletion
/// by interacting with the NativeVibe Edge Functions.
class NVStorageService implements StorageService {
  final AuthService _auth;
  NVStorageService(this._auth);

  Map<String, String> get _headers => {
        'X-NV-Project': NVConfig.projectId,
        if (_auth.token != null) 'X-NV-Token': _auth.token!,
      };

  @override
  Future<String> upload(String path, Uint8List bytes, {String contentType = 'application/octet-stream'}) async {
    final uri = Uri.parse('${NVConfig.baseUrl}/nv-storage/upload');
    final request = http.MultipartRequest('POST', uri);
    _headers.forEach((k, v) => request.headers[k] = v);
    request.fields['path'] = path;
    request.files.add(http.MultipartFile.fromBytes('file', bytes, filename: path, contentType: MediaType.parse(contentType)));

    final streamedRes = await request.send();
    final resBody = await streamedRes.stream.bytesToString();
    final json = jsonDecode(resBody);
    if (streamedRes.statusCode != 201) throw Exception(json['error'] ?? 'Upload failed');
    return json['publicUrl'];
  }

  @override
  Future<String> getUrl(String path) async {
    final res = await http.get(
      Uri.parse('${NVConfig.baseUrl}/nv-storage/url?path=$path'),
      headers: {..._headers, 'Content-Type': 'application/json'},
    );
    final json = jsonDecode(res.body);
    return json['publicUrl'];
  }

  @override
  Future<List<Map<String, dynamic>>> listFiles({String prefix = '', int limit = 100}) async {
    final res = await http.get(
      Uri.parse('${NVConfig.baseUrl}/nv-storage/list?prefix=$prefix&limit=$limit'),
      headers: {..._headers, 'Content-Type': 'application/json'},
    );
    final json = jsonDecode(res.body);
    return List<Map<String, dynamic>>.from(json['files'] ?? []);
  }

  @override
  Future<void> delete(String path) async {
    await http.delete(
      Uri.parse('${NVConfig.baseUrl}/nv-storage/delete?path=$path'),
      headers: {..._headers, 'Content-Type': 'application/json'},
    );
  }
}