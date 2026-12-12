import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../services/app_config.dart';
import '../utils/api/api_keys.dart';
import '../utils/strings/app_strings.dart';

class ChatMessage {
  const ChatMessage(this.role, this.content);
  final String role; // 'user' | 'assistant'
  final String content;
}

/// Groq chat completions (OpenAI-compatible API).
class ChatRepo {
  /// Preferred models, best first. Only ones Groq currently lists are used.
  static const _preferred = [
    'llama-3.3-70b-versatile',
    'openai/gpt-oss-120b',
    'openai/gpt-oss-20b',
    'llama-3.1-8b-instant',
    'qwen/qwen3-32b',
  ];
  static String? _cachedModel;

  /// Asks Groq which models exist right now and picks one, so a retired
  /// model never breaks the chat.
  Future<String> _pickModel(String key) async {
    if (AppConfig.groqModelOverride.isNotEmpty) {
      return AppConfig.groqModelOverride;
    }
    if (_cachedModel != null) return _cachedModel!;
    try {
      final res = await http
          .get(
            Uri.parse('https://api.groq.com/openai/v1/models'),
            headers: {'Authorization': 'Bearer $key'},
          )
          .timeout(const Duration(seconds: 15));
      if (res.statusCode == 200) {
        final ids = ((jsonDecode(res.body) as Map)['data'] as List)
            .map((m) => (m as Map)['id'].toString())
            .toList();
        final pick =
            _preferred.firstWhereOrNull(ids.contains) ??
            ids.firstWhereOrNull(
              (id) =>
                  !id.contains('whisper') &&
                  !id.contains('guard') &&
                  !id.contains('tts') &&
                  !id.contains('playai') &&
                  !id.contains('compound'),
            );
        if (pick != null) return _cachedModel = pick;
      }
    } catch (_) {}
    return _preferred.first;
  }

  /// Never throws: on any problem returns a friendly sentence instead of a
  /// raw API error.
  Future<String> ask(String systemPrompt, List<ChatMessage> history) async {
    final key = AppConfig.groqKey;
    if (key.isEmpty) return AppStrings.chatUnavailable;
    final msgs = [
      {'role': 'system', 'content': systemPrompt},
      for (final m
          in history.length > 12
              ? history.sublist(history.length - 12)
              : history)
        {'role': m.role, 'content': m.content},
    ];
    for (var attempt = 0; attempt < 2; attempt++) {
      final model = await _pickModel(key);
      try {
        final res = await http
            .post(
              Uri.parse(ApiKeys.groqUrl),
              headers: {
                'Authorization': 'Bearer $key',
                'Content-Type': 'application/json',
              },
              body: jsonEncode({
                'model': model,
                'temperature': 0.2,
                'max_tokens': 500,
                'messages': msgs,
              }),
            )
            .timeout(const Duration(seconds: 30));
        if (res.statusCode == 200) {
          final j = jsonDecode(utf8.decode(res.bodyBytes)) as Map;
          var text =
              ((j['choices'] as List).first['message']['content'] as String)
                  .trim();
          // Some models add <think>...</think>; hide it.
          text = text.replaceAll(RegExp(r'<think>[\s\S]*?</think>'), '').trim();
          return text.isEmpty ? AppStrings.chatUnavailable : text;
        }
        if (res.statusCode == 404 || res.statusCode == 400) {
          _cachedModel = null; // model gone: pick again
          if (AppConfig.groqModelOverride.isNotEmpty) break;
          continue;
        }
        break;
      } on SocketException {
        return AppStrings.chatOffline;
      } on TimeoutException {
        return AppStrings.chatOffline;
      } on http.ClientException {
        return AppStrings.chatOffline;
      } catch (_) {
        break;
      }
    }
    return AppStrings.chatUnavailable;
  }
}
