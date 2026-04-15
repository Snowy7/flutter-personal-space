import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/ai_service.dart';

class ChatProvider extends ChangeNotifier {
  ChatProvider() {
    _load();
  }

  static const _key = 'chat_history_v1';
  final List<AiMessage> _messages = [];
  bool _loading = false;
  String? _error;

  List<AiMessage> get messages => List.unmodifiable(_messages);
  bool get loading => _loading;
  String? get error => _error;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      _messages.addAll(list.map(AiMessage.fromJson));
      notifyListeners();
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, jsonEncode(_messages.map((m) => m.toJson()).toList()));
  }

  Future<void> clear() async {
    _messages.clear();
    _error = null;
    notifyListeners();
    await _save();
  }

  Future<void> send(String text) async {
    final user = AiMessage(role: 'user', text: text.trim());
    if (user.text.isEmpty) return;
    _messages.add(user);
    _loading = true;
    _error = null;
    notifyListeners();
    await _save();

    try {
      final reply = await AiService.instance.send(_messages);
      _messages.add(AiMessage(role: 'assistant', text: reply));
    } catch (e) {
      _error = e.toString().replaceFirst('Bad state: ', '');
    } finally {
      _loading = false;
      notifyListeners();
      await _save();
    }
  }
}
