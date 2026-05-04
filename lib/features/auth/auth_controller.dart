import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/api/models.dart';
import '../../core/storage/token_storage.dart';

class AuthController extends ChangeNotifier {
  AuthController({required this.apiClient, required this.tokenStorage});

  ApiClient apiClient;
  final TokenStorage tokenStorage;

  AuthUser? _user;
  String? _token;
  bool _isLoading = false;
  String? _error;

  AuthUser? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  Future<void> loadSession() async {
    final token = await tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      apiClient.setToken(null);
      return;
    }

    _token = token;
    apiClient.setToken(token);
    try {
      _user = await apiClient.getProfile();
    } catch (_) {
      await tokenStorage.clearToken();
      _token = null;
      apiClient.setToken(null);
    }
    notifyListeners();
  }

  void updateApiClient(ApiClient client) {
    apiClient = client;
    if (_token != null && _token!.isNotEmpty) {
      apiClient.setToken(_token);
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    return _authenticate(() => apiClient.login(email: email, password: password));
  }

  Future<bool> signup(String email, String password, String? name) async {
    return _authenticate(
      () => apiClient.signup(email: email, password: password, name: name),
    );
  }

  Future<void> logout() async {
    _user = null;
    _token = null;
    await tokenStorage.clearToken();
    apiClient.setToken(null);
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<bool> _authenticate(Future<AuthResponse> Function() action) async {
    _setLoading(true);
    try {
      final response = await action();
      _user = response.user;
      _token = response.accessToken;
      await tokenStorage.saveToken(response.accessToken);
      apiClient.setToken(response.accessToken);
      _error = null;
      return true;
    } catch (error) {
      _error = error.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
