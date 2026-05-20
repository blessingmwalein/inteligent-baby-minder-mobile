import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../history/history_entry.dart';
import '../history/history_storage.dart';
import 'chat_message.dart';

export 'chat_message.dart';

class ChatController extends ChangeNotifier {
  ChatController({required this.apiClient, required this.historyStorage});

  ApiClient apiClient;
  HistoryStorage historyStorage;

  final List<ChatMessage> _messages = [];
  String? _sessionId;
  String? _firstUserMessage;
  bool _isBusy = false;
  String? _error;
  String _lastTriage = 'NORMAL';

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isBusy => _isBusy;
  String? get error => _error;
  bool get hasSession => _sessionId != null;
  String? get sessionId => _sessionId;

  void updateApiClient(ApiClient client) {
    apiClient = client;
    notifyListeners();
  }

  void updateHistoryStorage(HistoryStorage storage) {
    historyStorage = storage;
    notifyListeners();
  }

  Future<void> reset() async {
    if (_sessionId != null && _firstUserMessage != null) {
      await _saveHistory();
    }
    _messages.clear();
    _sessionId = null;
    _firstUserMessage = null;
    _error = null;
    _lastTriage = 'NORMAL';
    notifyListeners();
  }

  Future<void> submitMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _isBusy) return;
    _firstUserMessage ??= trimmed;
    final userMsg = ChatMessage(
      id: _generateId(),
      role: MessageRole.user,
      text: trimmed,
      createdAt: DateTime.now(),
      status: MessageStatus.sending,
    );
    _messages.add(userMsg);
    _error = null;
    notifyListeners();

    await _ensureSession();
    if (_sessionId == null) {
      userMsg.status = MessageStatus.error;
      userMsg.errorMessage = _error;
      notifyListeners();
      return;
    }

    userMsg.status = MessageStatus.sent;
    await _send(userMsg);
  }

  Future<void> submitMessageWithImage(String text, XFile imageFile) async {
    if (_isBusy) return;
    final label = text.trim().isNotEmpty ? text.trim() : 'Image';
    _firstUserMessage ??= label;

    final imageBytes = await imageFile.readAsBytes();
    final userMsg = ChatMessage(
      id: _generateId(),
      role: MessageRole.user,
      text: text.trim(),
      imageBytes: imageBytes,
      createdAt: DateTime.now(),
      status: MessageStatus.sending,
    );
    _messages.add(userMsg);
    _error = null;
    notifyListeners();

    await _ensureSession();
    if (_sessionId == null) {
      userMsg.status = MessageStatus.error;
      userMsg.errorMessage = _error;
      notifyListeners();
      return;
    }

    userMsg.status = MessageStatus.sent;
    await _sendWithImage(userMsg, imageFile);
  }

  Future<void> retryMessage(String userMessageId) async {
    final index = _messages.indexWhere((m) => m.id == userMessageId);
    if (index == -1 || _isBusy) return;
    final msg = _messages[index];
    if (msg.role != MessageRole.user) return;
    // Drop any failed assistant placeholder after this user message
    if (index + 1 < _messages.length && _messages[index + 1].role == MessageRole.assistant) {
      _messages.removeAt(index + 1);
    }
    msg.status = MessageStatus.sending;
    msg.errorMessage = null;
    _error = null;
    notifyListeners();
    await _ensureSession();
    if (_sessionId == null) {
      msg.status = MessageStatus.error;
      msg.errorMessage = _error;
      notifyListeners();
      return;
    }
    msg.status = MessageStatus.sent;
    await _send(msg);
  }

  Future<void> _ensureSession() async {
    if (_sessionId != null) return;
    _setBusy(true);
    try {
      final created = await apiClient.createChatSession();
      _sessionId = created.sessionId;
      _error = null;
    } on ApiException catch (e) {
      _error = e.userMessage;
    } catch (e) {
      _error = 'Could not start a chat session. $e';
    } finally {
      _setBusy(false);
    }
  }

  Future<void> _send(ChatMessage userMessage) async {
    final placeholder = ChatMessage(
      id: _generateId(),
      role: MessageRole.assistant,
      text: '',
      createdAt: DateTime.now(),
      status: MessageStatus.sending,
    );
    _messages.add(placeholder);
    _setBusy(true);
    try {
      final reply = await apiClient.sendChatMessage(
        sessionId: _sessionId!,
        content: userMessage.text,
      );
      placeholder
        ..text = reply.reply
        ..status = MessageStatus.sent
        ..triageLevel = reply.triageLevel
        ..followUpQuestions = reply.followUpQuestions
        ..safetyOverride = reply.safetyOverride
        ..degraded = reply.degraded;
      _lastTriage = reply.triageLevel;
      _error = null;
    } on ApiException catch (e) {
      placeholder
        ..status = MessageStatus.error
        ..errorMessage = e.userMessage;
      userMessage.status = MessageStatus.error;
      userMessage.errorMessage = e.userMessage;
      _error = e.userMessage;
    } catch (e) {
      placeholder
        ..status = MessageStatus.error
        ..errorMessage = e.toString();
      userMessage.status = MessageStatus.error;
      userMessage.errorMessage = e.toString();
      _error = e.toString();
    } finally {
      _setBusy(false);
    }
  }

  Future<void> _sendWithImage(ChatMessage userMessage, XFile imageFile) async {
    final placeholder = ChatMessage(
      id: _generateId(),
      role: MessageRole.assistant,
      text: '',
      createdAt: DateTime.now(),
      status: MessageStatus.sending,
    );
    _messages.add(placeholder);
    _setBusy(true);
    try {
      final reply = await apiClient.sendChatMessageWithImage(
        sessionId: _sessionId!,
        content: userMessage.text,
        imageFile: imageFile,
      );
      placeholder
        ..text = reply.reply
        ..status = MessageStatus.sent
        ..triageLevel = reply.triageLevel
        ..followUpQuestions = reply.followUpQuestions
        ..safetyOverride = reply.safetyOverride
        ..degraded = reply.degraded;
      _lastTriage = reply.triageLevel;
      _error = null;
    } on ApiException catch (e) {
      placeholder
        ..status = MessageStatus.error
        ..errorMessage = e.userMessage;
      userMessage.status = MessageStatus.error;
      userMessage.errorMessage = e.userMessage;
      _error = e.userMessage;
    } catch (e) {
      placeholder
        ..status = MessageStatus.error
        ..errorMessage = e.toString();
      userMessage.status = MessageStatus.error;
      userMessage.errorMessage = e.toString();
      _error = e.toString();
    } finally {
      _setBusy(false);
    }
  }

  void _setBusy(bool value) {
    _isBusy = value;
    notifyListeners();
  }

  Future<void> _saveHistory() async {
    final summary = _firstUserMessage;
    if (summary == null || _sessionId == null) return;
    final lastAssistant = _messages.lastWhere(
      (m) => m.role == MessageRole.assistant && m.status == MessageStatus.sent,
      orElse: () => ChatMessage(
        id: '',
        role: MessageRole.assistant,
        text: '',
        createdAt: DateTime.now(),
      ),
    );
    final entry = HistoryEntry(
      id: _sessionId!,
      createdAt: DateTime.now(),
      intent: 'CHAT',
      summary: summary,
      advice: lastAssistant.text.isEmpty ? '' : lastAssistant.text,
      triageLevel: _lastTriage,
    );
    try {
      await historyStorage.addEntry(entry);
    } catch (_) {
      // Non-fatal — history is local cache only.
    }
  }

  String _generateId() => DateTime.now().microsecondsSinceEpoch.toString();
}
