import 'dart:async';
import 'dart:typed_data';

// ARCHITECTURE: Abstract interface for storage services.
abstract class StorageService {
  Future<String> upload(String path, Uint8List bytes, {String contentType = 'application/octet-stream'});
  Future<String> getUrl(String path);
  Future<List<Map<String, dynamic>>> listFiles({String prefix = '', int limit = 100});
  Future<void> delete(String path);
}