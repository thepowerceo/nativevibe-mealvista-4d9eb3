import 'dart:async';

// ARCHITECTURE: Abstract interface for AI services.
abstract class AiService {
  Future<Map<String, dynamic>> chat(List<Map<String, String>> messages,
      {double temperature = 0.7, int maxTokens = 1024});
  Future<String> complete(String prompt,
      {double temperature = 0.7, int maxTokens = 1024});
  Future<List<Map<String, dynamic>>> tagImage(String imageUrl,
      {double confidenceThreshold = 30});
  Future<Map<String, dynamic>> chatVision(String prompt, String imageUrl,
      {double temperature = 0.2, int maxTokens = 1024});
}