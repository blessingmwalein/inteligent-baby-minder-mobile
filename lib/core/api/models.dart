class AuthUser {
  final String id;
  final String email;
  final String? name;

  AuthUser({required this.id, required this.email, required this.name});

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String?,
    );
  }
}

class AuthResponse {
  final String accessToken;
  final AuthUser user;

  AuthResponse({required this.accessToken, required this.user});

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken: json['access_token'] as String,
      user: AuthUser.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}

class CreateSessionResponse {
  CreateSessionResponse({required this.sessionId, required this.greeting});
  final String sessionId;
  final String greeting;

  factory CreateSessionResponse.fromJson(Map<String, dynamic> json) {
    return CreateSessionResponse(
      sessionId: json['sessionId'] as String,
      greeting: (json['greeting'] as String?) ?? '',
    );
  }
}

class ChatReply {
  ChatReply({
    required this.messageId,
    required this.reply,
    required this.triageLevel,
    this.followUpQuestions,
    this.topic,
    this.safetyOverride = false,
    this.degraded = false,
  });

  final String messageId;
  final String reply;
  final String triageLevel;
  final List<String>? followUpQuestions;
  final String? topic;
  final bool safetyOverride;
  final bool degraded;

  factory ChatReply.fromJson(Map<String, dynamic> json) {
    return ChatReply(
      messageId: (json['messageId'] as String?) ?? '',
      reply: (json['reply'] as String?) ?? '',
      triageLevel: (json['triageLevel'] as String?) ?? 'NORMAL',
      followUpQuestions: (json['followUpQuestions'] as List?)
          ?.whereType<String>()
          .toList(),
      topic: json['topic'] as String?,
      safetyOverride: (json['safetyOverride'] as bool?) ?? false,
      degraded: (json['degraded'] as bool?) ?? false,
    );
  }
}
