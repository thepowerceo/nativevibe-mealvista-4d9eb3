import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:meal_mirror/services/ai_service.dart';

// ARCHITECTURE: BYOK AI service implementation using OpenAI.
class BYOKAiService implements AiService {
  final String _apiKey;
  BYOKAiService(this._apiKey);

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $_apiKey',
  };

  @override
  Future<Map<String, dynamic>> chat(List<Map<String, String>> messages,
      {double temperature = 0.7, int maxTokens = 1024}) async {
    final res = await http.post(
      Uri.parse('https://api.openai.com/v1/chat/completions'),
      headers: _headers,
      body: jsonEncode({
        'model': 'gpt-3.5-turbo', // USER_DECISION: Using gpt-3.5-turbo as default for BYOK AI.
        'messages': messages,
        'temperature': temperature,
        'max_tokens': maxTokens,
      }),
    );
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode != 200) {
      throw Exception(body['error']?['message'] ?? 'OpenAI chat failed with status ${res.statusCode}');
    }
    return body;
  }

  @override
  Future<String> complete(String prompt,
      {double temperature = 0.7, int maxTokens = 1024}) async {
    final data = await chat(
      [{'role': 'user', 'content': prompt}],
      temperature: temperature,
      maxTokens: maxTokens,
    );
    return (data['choices']?[0]?['message']?['content'] as String?) ?? '';
  }

  @override
  Future<List<Map<String, dynamic>>> tagImage(String imageUrl,
      {double confidenceThreshold = 30}) {
    // TRADEOFF: OpenAI's vision API is part of chat completions, not a separate tagging endpoint.
    // For simplicity, this is a placeholder. A full implementation would use chatVision with a specific prompt.
    throw UnimplementedError('BYOKAiService.tagImage not directly supported by OpenAI\'s separate tagging endpoint. Use chatVision with a specific prompt.');
  }

  @override
  Future<Map<String, dynamic>> chatVision(String prompt, String imageUrl,
      {double temperature = 0.2, int maxTokens = 1024}) async {
    final res = await http.post(
      Uri.parse('https://api.openai.com/v1/chat/completions'),
      headers: _headers,
      body: jsonEncode({
        'model': 'gpt-4o', // USER_DECISION: Using gpt-4o for vision capabilities.
        'messages': [
          {
            'role': 'user',
            'content': [
              {'type': 'text', 'text': prompt},
              {'type': 'image_url', 'image_url': {'url': imageUrl}},
            ],
          },
        ],
        'temperature': temperature,
        'max_tokens': maxTokens,
      }),
    );
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode != 200) {
      throw Exception(body['error']?['message'] ?? 'OpenAI vision chat failed with status ${res.statusCode}');
    }
    return body;
  }
}