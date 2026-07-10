import 'dart:typed_data';
import 'package:meal_mirror/services/storage_service.dart';
import 'package:meal_mirror/services/nv_storage_service.dart'; // Original NVStorageService

// ARCHITECTURE: Wrapper for NativeVibe's managed storage service
// to conform to the abstract StorageService interface.
class NVManagedStorageService implements StorageService {
  final NVStorageService _nvStorageService;

  NVManagedStorageService(this._nvStorageService);

  @override
  Future<String> upload(String path, Uint8List bytes, {String contentType = 'application/octet-stream'}) {
    return _nvStorageService.upload(path, bytes, contentType: contentType);
  }

  @override
  Future<String> getUrl(String path) {
    return _nvStorageService.getUrl(path);
  }

  @override
  Future<List<Map<String, dynamic>>> listFiles({String prefix = '', int limit = 100}) {
    return _nvStorageService.listFiles(prefix: prefix, limit: limit);
  }

  @override
  Future<void> delete(String path) {
    return _nvStorageService.delete(path);
  }
}