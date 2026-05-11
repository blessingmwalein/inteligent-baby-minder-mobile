class AuthUser {
  final String id;
  final String email;
  final String? name;

  AuthUser({
    required this.id,
    required this.email,
    required this.name,
  });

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

  AuthResponse({
    required this.accessToken,
    required this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken: json['access_token'] as String,
      user: AuthUser.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}

class IntentResponse {
  final String intent;

  IntentResponse({required this.intent});

  factory IntentResponse.fromJson(Map<String, dynamic> json) {
    return IntentResponse(intent: json['intent'] as String);
  }
}

class StartChatResponse {
  final String? sessionId;
  final String? question;
  final bool isFinal;
  final String? nodeId;
  final String? advice;
  final String? triageLevel;

  StartChatResponse({
    required this.sessionId,
    required this.question,
    required this.isFinal,
    required this.nodeId,
    required this.advice,
    required this.triageLevel,
  });

  factory StartChatResponse.fromJson(Map<String, dynamic> json) {
    return StartChatResponse(
      sessionId: json['sessionId'] as String?,
      question: json['question'] as String?,
      isFinal: json['isFinal'] as bool? ?? false,
      nodeId: json['nodeId'] as String?,
      advice: json['advice'] as String?,
      triageLevel: json['triageLevel'] as String?,
    );
  }
}

class ChatAnswerResponse {
  final bool isFinal;
  final String? question;
  final String? nodeId;
  final String? advice;
  final String? triageLevel;

  ChatAnswerResponse({
    required this.isFinal,
    this.question,
    this.nodeId,
    this.advice,
    this.triageLevel,
  });

  factory ChatAnswerResponse.fromJson(Map<String, dynamic> json) {
    return ChatAnswerResponse(
      isFinal: json['isFinal'] as bool? ?? false,
      question: json['question'] as String?,
      nodeId: json['nodeId'] as String?,
      advice: json['advice'] as String?,
      triageLevel: json['triageLevel'] as String?,
    );
  }
}
