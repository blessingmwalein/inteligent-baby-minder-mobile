import 'dart:typed_data';

enum MessageRole { user, assistant, system }
enum MessageStatus { sending, sent, error }

class ChatMessage {
  ChatMessage({
    required this.id,
    required this.role,
    required this.text,
    required this.createdAt,
    this.status = MessageStatus.sent,
    this.triageLevel,
    this.followUpQuestions,
    this.safetyOverride = false,
    this.degraded = false,
    this.errorMessage,
    this.imageBytes,
  });

  final String id;
  final MessageRole role;
  String text;
  final DateTime createdAt;
  MessageStatus status;
  String? triageLevel;
  List<String>? followUpQuestions;
  bool safetyOverride;
  bool degraded;
  String? errorMessage;
  Uint8List? imageBytes;
}
