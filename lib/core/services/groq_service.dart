import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/groq_constants.dart';

class GroqMessage {
  final String role;
  final String content;

  GroqMessage({required this.role, required this.content});

  Map<String, dynamic> toJson() => {'role': role, 'content': content};
}

class GroqService {
  final String apiKey;
  final http.Client _client;

  GroqService({required this.apiKey, http.Client? client})
      : _client = client ?? http.Client();

  Future<String> sendMessage({
    required List<GroqMessage> messages,
    double? temperature,
    int? maxTokens,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse(GroqConstants.baseUrl),
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': GroqConstants.model,
          'messages': messages.map((m) => m.toJson()).toList(),
          'temperature': temperature ?? GroqConstants.temperature,
          'max_tokens': maxTokens ?? GroqConstants.maxTokens,
          'top_p': GroqConstants.topP,
          'stream': false,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'] as String;
      } else if (response.statusCode == 429) {
        // Rate limited - wait and retry once
        await Future.delayed(const Duration(seconds: 2));
        return _retryRequest(messages, temperature, maxTokens);
      } else {
        final errorBody = jsonDecode(response.body);
        throw GroqException(
          'Groq API Error: ${errorBody['error']?['message'] ?? response.statusCode}',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is GroqException) rethrow;
      throw GroqException('Network error: Unable to reach Groq API. Please check your internet connection.');
    }
  }

  Future<String> _retryRequest(
    List<GroqMessage> messages,
    double? temperature,
    int? maxTokens,
  ) async {
    try {
      final response = await _client.post(
        Uri.parse(GroqConstants.baseUrl),
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': GroqConstants.model,
          'messages': messages.map((m) => m.toJson()).toList(),
          'temperature': temperature ?? GroqConstants.temperature,
          'max_tokens': maxTokens ?? GroqConstants.maxTokens,
          'top_p': GroqConstants.topP,
          'stream': false,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'] as String;
      } else {
        throw GroqException('Groq API still unavailable after retry', statusCode: response.statusCode);
      }
    } catch (e) {
      if (e is GroqException) rethrow;
      throw GroqException('Network error on retry');
    }
  }

  /// Validate API key by making a small test request
  Future<bool> validateApiKey() async {
    try {
      final response = await sendMessage(
        messages: [GroqMessage(role: 'user', content: 'Hi')],
        maxTokens: 5,
      );
      return response.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  void dispose() {
    _client.close();
  }
}

class GroqException implements Exception {
  final String message;
  final int? statusCode;

  GroqException(this.message, {this.statusCode});

  @override
  String toString() => message;
}
