import 'package:meal_mirror/services/api_service.dart'; // For AiService abstract class
import 'package:meal_mirror/services/nv_ai_service.dart'; // Original NVAiService

// ARCHITECTURE: Wrapper for NativeVibe's managed AI service
// to conform to the abstract AiService interface.
class NVManagedAiService implements AiService {
  final NVAiService _nvAiService;

  NVManagedAiService(this._nvAiService);

  @override
  Future<Map<String, dynamic>> chat(List<Map<String, String>> messages, {double temperature = 0.7, int maxTokens = 1024}) {
    return _nvAiService.chat(messages, temperature: temperature, maxTokens: maxTokens);
  }

  @override
  Future<String> complete(String prompt, {double temperature = 0.7, int maxTokens = 1024}) {
    return _nvAiService.complete(prompt, temperature: temperature, maxTokens: maxTokens);
  }

  @override
  Future<List<Map<String, dynamic>>> tagImage(String imageUrl, {double confidenceThreshold = 30}) {
    return _nvAiService.tagImage(imageUrl, confidenceThreshold: confidenceThreshold);
  }

  @override
  Future<Map<String, dynamic>> chatVision(String prompt, String imageUrl, {double temperature = 0.2, int maxTokens = 1024}) {
    return _nvAiService.chatVision(prompt, imageUrl, temperature: temperature, maxTokens: maxTokens);
  }
}