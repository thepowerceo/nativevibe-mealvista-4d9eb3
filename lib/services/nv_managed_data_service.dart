import 'package:meal_mirror/services/api_service.dart'; // For DataService abstract class
import 'package:meal_mirror/services/nv_data_service.dart'; // Original NVDataService

// ARCHITECTURE: Wrapper for NativeVibe's managed data service
// to conform to the abstract DataService interface.
class NVManagedDataService implements DataService {
  final NVDataService _nvDataService;

  NVManagedDataService(this._nvDataService);

  @override
  Future<Map<String, dynamic>> create(String collection, Map<String, dynamic> data, {String? docId}) {
    return _nvDataService.create(collection, data, docId: docId);
  }

  @override
  Future<Map<String, dynamic>?> read(String collection, String docId) {
    return _nvDataService.read(collection, docId);
  }

  @override
  Future<List<Map<String, dynamic>>> list(String collection, {int limit = 50, int offset = 0}) {
    return _nvDataService.list(collection, limit: limit, offset: offset);
  }

  @override
  Future<Map<String, dynamic>> update(String collection, String docId, Map<String, dynamic> data) {
    return _nvDataService.update(collection, docId, data);
  }

  @override
  Future<void> delete(String collection, String docId) {
    return _nvDataService.delete(collection, docId);
  }
}