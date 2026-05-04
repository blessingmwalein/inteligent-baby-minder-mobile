import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import 'models.dart';

class ApiClient {
  ApiClient({required this.config, http.Client? client})
      : _client = client ?? http.Client();

  final AppConfig config;
  final http.Client _client;

  String? _token;

  void setToken(String? token) {
    _token = token;
  }

  Future<AuthResponse> signup({
    required String email,
    required String password,
    String? name,
  }) async {
    final response = await _post(
      '/auth/signup',
      {
        'email': email,
        'password': password,
        if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
      },
    );
    return AuthResponse.fromJson(response);
  }

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await _post(
      '/auth/login',
      {'email': email, 'password': password},
    );
    return AuthResponse.fromJson(response);
  }

  Future<AuthUser> getProfile() async {
    final response = await _get('/users/profile');
    return AuthUser.fromJson(response);
  }

  Future<IntentResponse> detectIntent(String message) async {
    final response = await _post('/nlp/intent', {'message': message});
    return IntentResponse.fromJson(response);
  }

  Future<StartChatResponse> startChat(String flowType) async {
    final response = await _post('/chat/start', {'flowType': flowType});
    return StartChatResponse.fromJson(response);
  }

  Future<ChatAnswerResponse> answerChat({
    required String sessionId,
    required String answer,
  }) async {
    final response = await _post(
      '/chat/answer',
      {'sessionId': sessionId, 'answer': answer},
    );
    return ChatAnswerResponse.fromJson(response);
  }

  Future<Map<String, dynamic>> _get(String path) async {
    final uri = Uri.parse('${config.baseUrl}/api$path');
    final response = await _client.get(uri, headers: _headers());
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) async {
    final uri = Uri.parse('${config.baseUrl}/api$path');
    final response = await _client.post(
      uri,
      headers: _headers(),
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  Map<String, String> _headers() {
    final headers = <String, String>{
      'Content-Type': 'application/json',
    };
    if (_token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        response.statusCode,
        response.body.isEmpty ? 'Request failed' : response.body,
      );
    }

    if (response.body.isEmpty) {
      return {};
    }

    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }

    throw ApiException(response.statusCode, 'Invalid response payload');
  }
}

class ApiException implements Exception {
  ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'ApiException($statusCode): $message';
}
