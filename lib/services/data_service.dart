import 'dart:async';

// ARCHITECTURE: Abstract interface for data services.
abstract class DataService {
  Future<Map<String, dynamic>> create(String collection, Map<String, dynamic> data, {String? docId});
  Future<Map<String, dynamic>?> read(String collection, String docId);
  Future<List<Map<String, dynamic>>> list(String collection, {int limit = 50, int offset = 0});
  Future<Map<String, dynamic>> update(String collection, String docId, Map<String, dynamic> data);
  Future<void> delete(String collection, String docId);
}