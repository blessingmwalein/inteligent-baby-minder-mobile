import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/primary_button.dart';
import '../auth/login_screen.dart';
import '../auth/signup_screen.dart';
import '../chat/chat_screen.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final config = context.watch<AppConfig>();

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 18),
                Text(
                  'Intelligent Baby Minder',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: 12),
                Text(
                  'A calm, guided way to understand your baby\'s cues, even without data.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const Spacer(),
                _EnvironmentToggle(config: config),
                const SizedBox(height: 16),
                PrimaryButton(
                  label: 'Continue as Guest',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ChatScreen()),
                    );
                  },
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const SizedBox(
                    width: double.infinity,
                    child: Text('Login', textAlign: TextAlign.center),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SignupScreen()),
                    );
                  },
                  child: const Text('Create Account'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EnvironmentToggle extends StatelessWidget {
  const _EnvironmentToggle({required this.config});

  final AppConfig config;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.public, size: 18),
          const SizedBox(width: 8),
          const Text('Environment'),
          const Spacer(),
          DropdownButton<AppEnvironment>(
            value: config.environment,
            underline: const SizedBox.shrink(),
            items: const [
              DropdownMenuItem(
                value: AppEnvironment.dev,
                child: Text('Dev'),
              ),
              DropdownMenuItem(
                value: AppEnvironment.prod,
                child: Text('Prod'),
              ),
            ],
            onChanged: (value) {
              if (value == null) return;
              config.setEnvironment(value);
            },
          ),
        ],
      ),
    );
  }
}
