import 'dart:async';
import 'dart:typed_data';
import 'package:meal_mirror/services/storage_service.dart';

// ARCHITECTURE: Placeholder BYOK storage service.
// TRADEOFF: This is a dummy implementation as no specific BYOK storage provider was specified.
class BYOKStorageService implements StorageService {
  final String? _apiKey; // Placeholder for a potential API key
  BYOKStorageService(this._apiKey);

  @override
  Future<String> upload(String path, Uint8List bytes, {String contentType = 'application/octet-stream'}) {
    throw UnimplementedError('BYOKStorageService.upload not implemented. Specify a BYOK storage provider.');
  }

  @override
  Future<String> getUrl(String path) {
    throw UnimplementedError('BYOKStorageService.getUrl not implemented. Specify a BYOK storage provider.');
  }

  @override
  Future<List<Map<String, dynamic>>> listFiles({String prefix = '', int limit = 100}) {
    throw UnimplementedError('BYOKStorageService.listFiles not implemented. Specify a BYOK storage provider.');
  }

  @override
  Future<void> delete(String path) {
    throw UnimplementedError('BYOKStorageService.delete not implemented. Specify a BYOK storage provider.');
  }
}