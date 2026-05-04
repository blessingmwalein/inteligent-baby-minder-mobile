import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'core/api/api_client.dart';
import 'core/config/app_config.dart';
import 'core/storage/token_storage.dart';
import 'features/auth/auth_controller.dart';
import 'features/chat/chat_controller.dart';
import 'features/history/history_storage.dart';
import 'features/home/landing_screen.dart';

class BabyMinderApp extends StatelessWidget {
  const BabyMinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFFC35C2F),
        primary: const Color(0xFFC35C2F),
        secondary: const Color(0xFF2E4F4F),
        surface: const Color(0xFFFFFFFF),
        background: const Color(0xFFF8F2EC),
      ),
      textTheme: GoogleFonts.playfairDisplayTextTheme().copyWith(
        bodyLarge: GoogleFonts.sourceSans3(fontSize: 16, height: 1.4),
        bodyMedium: GoogleFonts.sourceSans3(fontSize: 14, height: 1.4),
        titleMedium: GoogleFonts.sourceSans3(fontWeight: FontWeight.w600),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFC35C2F),
          foregroundColor: Colors.white,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppConfig()),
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
      child: MaterialApp(
        title: 'Intelligent Baby Minder',
        theme: theme,
        home: const LandingScreen(),
      ),
    );
  }
}
