import 'package:flutter/material.dart';

enum AppEnvironment { dev, prod }

class AppConfig extends ChangeNotifier {
  AppEnvironment _environment = AppEnvironment.dev;

  AppEnvironment get environment => _environment;

  String get baseUrl {
    switch (_environment) {
      case AppEnvironment.prod:
        return 'http://31.220.82.129:5002';
      case AppEnvironment.dev:
        return 'http://127.0.0.1:3000';
    }
  }

  void setEnvironment(AppEnvironment env) {
    if (_environment == env) return;
    _environment = env;
    notifyListeners();
  }
}
