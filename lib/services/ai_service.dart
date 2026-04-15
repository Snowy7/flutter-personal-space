import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class AiMessage {
  AiMessage({required this.role, required this.text});
  final String role; // 'user' | 'assistant'
  final String text;

  Map<String, dynamic> toApi() => {
        'role': role,
        'content': text,
      };

  Map<String, dynamic> toJson() => {'role': role, 'text': text};
  factory AiMessage.fromJson(Map<String, dynamic> j) =>
      AiMessage(role: j['role'] as String, text: j['text'] as String);
}

class AiService {
  AiService._();
  static final AiService instance = AiService._();

  static const _storage = FlutterSecureStorage();
  static const _keyName = 'anthropic_api_key';
  static const _model = 'claude-haiku-4-5-20251001';

  Future<String?> getKey() => _storage.read(key: _keyName);
  Future<void> setKey(String k) => _storage.write(key: _keyName, value: k);
  Future<void> clearKey() => _storage.delete(key: _keyName);

  Future<bool> hasKey() async {
    final k = await getKey();
    return k != null && k.trim().isNotEmpty;
  }

  /// Sends a chat to Claude and returns the assistant's response text.
  Future<String> send(List<AiMessage> history) async {
    final key = await getKey();
    if (key == null || key.isEmpty) {
      throw StateError('No API key set. Add one in Settings.');
    }

    final res = await http.post(
      Uri.parse('https://api.anthropic.com/v1/messages'),
      headers: {
        'x-api-key': key,
        'anthropic-version': '2023-06-01',
        'content-type': 'application/json',
      },
      body: jsonEncode({
        'model': _model,
        'max_tokens': 1024,
        'system':
            'You are a helpful, concise personal assistant inside a notes & tasks app. '
                'Keep replies short unless the user asks for detail.',
        'messages': history.map((m) => m.toApi()).toList(),
      }),
    );

    if (res.statusCode != 200) {
      final body = _tryDecode(res.body);
      final msg = body is Map && body['error'] is Map
          ? (body['error']['message'] ?? res.body)
          : res.body;
      throw StateError('API error ${res.statusCode}: $msg');
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final content = data['content'];
    if (content is List && content.isNotEmpty) {
      final first = content.first;
      if (first is Map && first['type'] == 'text') {
        return (first['text'] as String).trim();
      }
    }
    return '(empty response)';
  }

  dynamic _tryDecode(String s) {
    try {
      return jsonDecode(s);
    } catch (_) {
      return null;
    }
  }
}
