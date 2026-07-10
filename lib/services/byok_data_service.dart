import 'dart:async';
import 'package:meal_mirror/services/data_service.dart';

// ARCHITECTURE: Placeholder BYOK data service.
// TRADEOFF: This is a dummy implementation as no specific BYOK data provider was specified.
class BYOKDataService implements DataService {
  final String? _apiKey; // Placeholder for a potential API key
  BYOKDataService(this._apiKey);

  @override
  Future<Map<String, dynamic>> create(String collection, Map<String, dynamic> data, {String? docId}) {
    throw UnimplementedError('BYOKDataService.create not implemented. Specify a BYOK data provider.');
  }

  @override
  Future<Map<String, dynamic>?> read(String collection, String docId) {
    throw UnimplementedError('BYOKDataService.read not implemented. Specify a BYOK data provider.');
  }

  @override
  Future<List<Map<String, dynamic>>> list(String collection, {int limit = 50, int offset = 0}) {
    throw UnimplementedError('BYOKDataService.list not implemented. Specify a BYOK data provider.');
  }

  @override
  Future<Map<String, dynamic>> update(String collection, String docId, Map<String, dynamic> data) {
    throw UnimplementedError('BYOKDataService.update not implemented. Specify a BYOK data provider.');
  }

  @override
  Future<void> delete(String collection, String docId) {
    throw UnimplementedError('BYOKDataService.delete not implemented. Specify a BYOK data provider.');
  }
}