import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/api/models.dart';
import '../history/history_entry.dart';
import '../history/history_storage.dart';

enum MessageRole { user, assistant, system }

class ChatMessage {
  ChatMessage({required this.role, required this.text});

  final MessageRole role;
  final String text;
}

class ChatController extends ChangeNotifier {
  ChatController({required this.apiClient, required this.historyStorage});

  ApiClient apiClient;
  HistoryStorage historyStorage;

  final List<ChatMessage> _messages = [];
  String? _sessionId;
  String? _intent;
  String? _firstUserMessage;
  bool _isBusy = false;
  String? _error;

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isBusy => _isBusy;
  String? get error => _error;
  bool get hasSession => _sessionId != null;

  void reset() {
    _messages.clear();
    _sessionId = null;
    _intent = null;
    _firstUserMessage = null;
    _error = null;
    notifyListeners();
  }

  void updateApiClient(ApiClient client) {
    apiClient = client;
    notifyListeners();
  }

  void updateHistoryStorage(HistoryStorage storage) {
    historyStorage = storage;
    notifyListeners();
  }

  Future<void> submitMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _isBusy) return;

    _messages.add(ChatMessage(role: MessageRole.user, text: trimmed));
    _firstUserMessage ??= trimmed;
    notifyListeners();

    if (_sessionId == null) {
      await _startFlow(trimmed);
    } else {
      await _continueFlow(trimmed);
    }
  }

  Future<void> _startFlow(String message) async {
    _setBusy(true);
    try {
      final intent = await apiClient.detectIntent(message);
      _intent = intent.intent;
      final start = await apiClient.startChat(intent.intent);
      _sessionId = start.sessionId;

      if (start.isFinal) {
        final advice = start.advice ?? 'Monitor the baby closely.';
        final triage = start.triageLevel ?? 'NORMAL';
        _messages.add(
          ChatMessage(
            role: MessageRole.assistant,
            text: '$advice\n\nTriage: $triage',
          ),
        );
        _messages.add(
          ChatMessage(role: MessageRole.system, text: 'Session ended.'),
        );
        await _saveHistory(advice, triage);
        _sessionId = null;
        _intent = null;
        _firstUserMessage = null;
      } else if (start.question != null) {
        _messages.add(
          ChatMessage(role: MessageRole.assistant, text: start.question!),
        );
      }
      _error = null;
    } catch (error) {
      _error = error.toString();
    } finally {
      _setBusy(false);
    }
  }

  Future<void> _continueFlow(String message) async {
    _setBusy(true);
    try {
      final response = await apiClient.answerChat(
        sessionId: _sessionId!,
        answer: message,
      );

      if (response.isFinal) {
        final triage = response.triageLevel ?? 'NORMAL';
        final advice = response.advice ?? 'Monitor the baby closely.';
        _messages.add(
          ChatMessage(
            role: MessageRole.assistant,
            text: '$advice\n\nTriage: $triage',
          ),
        );
        _messages.add(
          ChatMessage(role: MessageRole.system, text: 'Session ended.'),
        );
        await _saveHistory(advice, triage);
        _sessionId = null;
        _intent = null;
        _firstUserMessage = null;
      } else if (response.question != null) {
        _messages.add(
          ChatMessage(role: MessageRole.assistant, text: response.question!),
        );
      }
      _error = null;
    } catch (error) {
      _error = error.toString();
    } finally {
      _setBusy(false);
    }
  }

  void _setBusy(bool value) {
    _isBusy = value;
    notifyListeners();
  }

  Future<void> _saveHistory(String advice, String triage) async {
    final summary = _firstUserMessage ?? 'Session summary';
    final intent = _intent ?? 'UNKNOWN';
    final entry = HistoryEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      createdAt: DateTime.now(),
      intent: intent,
      summary: summary,
      advice: advice,
      triageLevel: triage,
    );
    await historyStorage.addEntry(entry);
  }
}
