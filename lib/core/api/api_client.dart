import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';

import '../config/app_config.dart';
import 'api_exception.dart';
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

  // ===== Auth =====
  Future<AuthResponse> signup({
    required String email,
    required String password,
    String? name,
  }) async {
    final response = await _post('/auth/signup', {
      'email': email,
      'password': password,
      if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
    });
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

  // ===== Chat (Gemini-backed v2) =====
  Future<CreateSessionResponse> createChatSession() async {
    final response = await _post('/chat/sessions', {});
    return CreateSessionResponse.fromJson(response);
  }

  Future<ChatReply> sendChatMessage({
    required String sessionId,
    required String content,
  }) async {
    final response = await _post('/chat/sessions/$sessionId/messages', {
      'content': content,
    });
    return ChatReply.fromJson(response);
  }

  Future<ChatReply> sendChatMessageWithImage({
    required String sessionId,
    required String content,
    required XFile imageFile,
  }) async {
    final uri = Uri.parse('${config.baseUrl}/api/chat/sessions/$sessionId/messages/image');
    final request = http.MultipartRequest('POST', uri);

    if (_token != null && _token!.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $_token';
    }

    if (content.trim().isNotEmpty) {
      request.fields['content'] = content.trim();
    }

    final bytes = await imageFile.readAsBytes();
    final mimeType = imageFile.mimeType ?? _mimeFromPath(imageFile.path) ?? 'image/jpeg';
    request.files.add(http.MultipartFile.fromBytes(
      'image',
      bytes,
      filename: imageFile.name,
      contentType: MediaType.parse(mimeType),
    ));

    try {
      final streamed = await request.send().timeout(const Duration(seconds: 45));
      final response = await http.Response.fromStream(streamed);
      return ChatReply.fromJson(_handleResponse(response));
    } on SocketException catch (e) {
      throw ApiException(0, e.message, type: ApiErrorType.network);
    } on TimeoutException {
      throw ApiException(0, 'Request timed out', type: ApiErrorType.timeout);
    } on http.ClientException catch (e) {
      throw ApiException(0, e.message, type: ApiErrorType.network);
    }
  }

  Future<void> deleteChatSession(String sessionId) async {
    await _delete('/chat/sessions/$sessionId');
  }

  // ===== HTTP plumbing =====
  Future<Map<String, dynamic>> _get(String path) async {
    final uri = Uri.parse('${config.baseUrl}/api$path');
    return _send(() => _client.get(uri, headers: _headers()));
  }

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) async {
    final uri = Uri.parse('${config.baseUrl}/api$path');
    return _send(() => _client.post(
          uri,
          headers: _headers(),
          body: jsonEncode(body),
        ));
  }

  Future<Map<String, dynamic>> _delete(String path) async {
    final uri = Uri.parse('${config.baseUrl}/api$path');
    return _send(() => _client.delete(uri, headers: _headers()));
  }

  Future<Map<String, dynamic>> _send(
    Future<http.Response> Function() request,
  ) async {
    try {
      final response = await request().timeout(const Duration(seconds: 25));
      return _handleResponse(response);
    } on SocketException catch (e) {
      throw ApiException(0, e.message, type: ApiErrorType.network);
    } on TimeoutException {
      throw ApiException(0, 'Request timed out', type: ApiErrorType.timeout);
    } on http.ClientException catch (e) {
      throw ApiException(0, e.message, type: ApiErrorType.network);
    }
  }

  Map<String, String> _headers() {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (_token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      String message;
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map && decoded['error'] is String) {
          message = decoded['error'] as String;
        } else {
          message = response.body;
        }
      } catch (_) {
        message = response.body.isEmpty ? 'Request failed' : response.body;
      }
      throw ApiException.fromStatus(response.statusCode, message);
    }
    if (response.body.isEmpty) return {};
    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) return decoded;
    throw ApiException(response.statusCode, 'Invalid response payload');
  }

  String? _mimeFromPath(String path) {
    final ext = path.split('.').last.toLowerCase();
    const map = {
      'jpg': 'image/jpeg',
      'jpeg': 'image/jpeg',
      'png': 'image/png',
      'webp': 'image/webp',
      'heic': 'image/heic',
      'heif': 'image/heif',
    };
    return map[ext];
  }
}
