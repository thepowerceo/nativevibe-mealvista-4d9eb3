import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:macro_muse/config/nv_config.dart';
import 'package:macro_muse/services/nv_auth_service.dart';

class NVAiQuotaExceeded implements Exception {
  final int remaining;
  NVAiQuotaExceeded(this.remaining);
  @override
  String toString() => 'NVAiQuotaExceeded(remaining=$remaining)';
}

class NVAiService {
  final NVAuthService _auth;
  NVAiService(this._auth);

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'X-NV-Project': NVConfig.projectId,
    if (_auth.token != null) 'X-NV-Token': _auth.token!,
  };

  /// Chat completion. Returns the raw OpenAI-shaped `choices` payload.
  /// Throws [NVAiQuotaExceeded] when the project owner is out of credits.
  Future<Map<String, dynamic>> chat(List<Map<String, String>> messages,
      {double temperature = 0.7, int maxTokens = 1024}) async {
    final res = await http.post(
      Uri.parse('${NVConfig.baseUrl}/managed-ai-gateway/v1/ai/chat'),
      headers: _headers,
      body: jsonEncode({
        'messages': messages,
        'temperature': temperature,
        'max_tokens': maxTokens,
      }),
    );
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (body['success'] != true) {
      if (body['error'] == 'quota_exceeded') {
        throw NVAiQuotaExceeded(
          (body['credits']?['remaining'] as num?)?.toInt() ?? 0,
        );
      }
      throw Exception(body['error'] ?? 'AI request failed');
    }
    return body['data'] as Map<String, dynamic>;
  }

  /// Single-prompt completion (sugar over [chat]).
  Future<String> complete(String prompt,
      {double temperature = 0.7, int maxTokens = 1024}) async {
    final data = await chat(
      [{'role': 'user', 'content': prompt}],
      temperature: temperature,
      maxTokens: maxTokens,
    );
    return (data['choices']?[0]?['message']?['content'] as String?) ?? '';
  }

  /// Image tagging via the managed gateway.
  Future<List<Map<String, dynamic>>> tagImage(String imageUrl,
      {double confidenceThreshold = 30}) async {
    final res = await http.post(
      Uri.parse('${NVConfig.baseUrl}/managed-ai-gateway/v1/ai/tag-image'),
      headers: _headers,
      body: jsonEncode({
        'image_url': imageUrl,
        'confidence_threshold': confidenceThreshold,
      }),
    );
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (body['success'] != true) {
      if (body['error'] == 'quota_exceeded') {
        throw NVAiQuotaExceeded(
          (body['credits']?['remaining'] as num?)?.toInt() ?? 0,
        );
      }
      throw Exception(body['error'] ?? 'Tag-image failed');
    }
    return List<Map<String, dynamic>>.from(body['data']?['tags'] ?? []);
  }

  /// Multimodal chat: sends an image URL + a text prompt to the managed
  /// gateway using OpenAI-style content parts. Returns the same shape as [chat].
  /// Throws [NVAiQuotaExceeded] when the project owner is out of credits.
  Future<Map<String, dynamic>> chatVision(String prompt, String imageUrl,
      {double temperature = 0.2, int maxTokens = 1024}) async {
    final res = await http.post(
      Uri.parse('${NVConfig.baseUrl}/managed-ai-gateway/v1/ai/chat'),
      headers: _headers,
      body: jsonEncode({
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
    if (body['success'] != true) {
      if (body['error'] == 'quota_exceeded') {
        throw NVAiQuotaExceeded(
          (body['credits']?['remaining'] as num?)?.toInt() ?? 0,
        );
      }
      throw Exception(body['error'] ?? 'Vision request failed');
    }
    return body['data'] as Map<String, dynamic>;
  }
}