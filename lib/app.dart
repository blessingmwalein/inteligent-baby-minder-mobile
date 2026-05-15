import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/api/api_client.dart';
import 'core/config/app_config.dart';
import 'core/storage/token_storage.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'features/auth/auth_controller.dart';
import 'features/chat/chat_controller.dart';
import 'features/history/history_storage.dart';
import 'features/home/landing_screen.dart';

class BabyMinderApp extends StatelessWidget {
  const BabyMinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppConfig()),
        ChangeNotifierProvider(create: (_) => ThemeController()..load()),
        ProxyProvider<AppConfig, ApiClient>(
          update: (_, config, previous) => ApiClient(config: config),
        ),
        Provider(create: (_) => TokenStorage()),
        Provider(create: (_) => HistoryStorage()),
        ChangeNotifierProxyProvider2<ApiClient, TokenStorage, AuthController>(
          create: (context) => AuthController(
            apiClient: context.read<ApiClient>(),
            tokenStorage: context.read<TokenStorage>(),
          )..loadSession(),
          update: (_, apiClient, storage, previous) {
            if (previous == null) {
              return AuthController(apiClient: apiClient, tokenStorage: storage);
            }
            previous.updateApiClient(apiClient);
            return previous;
          },
        ),
        ChangeNotifierProxyProvider2<ApiClient, HistoryStorage, ChatController>(
          create: (context) => ChatController(
            apiClient: context.read<ApiClient>(),
            historyStorage: context.read<HistoryStorage>(),
          ),
          update: (_, apiClient, storage, previous) {
            if (previous == null) {
              return ChatController(apiClient: apiClient, historyStorage: storage);
            }
            previous.updateApiClient(apiClient);
            previous.updateHistoryStorage(storage);
            return previous;
          },
        ),
      ],
      child: Consumer<ThemeController>(
        builder: (context, themeController, _) {
          return MaterialApp(
            title: 'Intelligent Baby Minder',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeController.mode,
            home: const LandingScreen(),
            builder: (context, child) {
              // Clamp text scale to prevent layout overflow at extreme settings.
              final mq = MediaQuery.of(context);
              final clamped = mq.textScaler.clamp(
                minScaleFactor: 0.85,
                maxScaleFactor: 1.4,
              );
              return MediaQuery(
                data: mq.copyWith(textScaler: clamped),
                child: child ?? const SizedBox.shrink(),
              );
            },
          );
        },
      ),
    );
  }
}
