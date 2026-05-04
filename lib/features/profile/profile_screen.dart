import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../auth/auth_controller.dart';
import '../auth/login_screen.dart';
import '../auth/signup_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final config = context.watch<AppConfig>();

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  auth.isAuthenticated ? 'Signed in' : 'Guest mode',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(auth.user?.name ?? 'No name'),
                Text(auth.user?.email ?? 'No email'),
                const SizedBox(height: 12),
                if (auth.isAuthenticated)
                  ElevatedButton.icon(
                    onPressed: () async {
                      await auth.logout();
                      if (!context.mounted) return;
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.logout),
                    label: const Text('Logout'),
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const LoginScreen()),
                            );
                          },
                          child: const Text('Login'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const SignupScreen()),
                            );
                          },
                          child: const Text('Sign up'),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Environment', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text('Base URL: ${config.baseUrl}'),
                const SizedBox(height: 8),
                DropdownButton<AppEnvironment>(
                  value: config.environment,
                  underline: const SizedBox.shrink(),
                  items: const [
                    DropdownMenuItem(value: AppEnvironment.dev, child: Text('Dev')),
                    DropdownMenuItem(value: AppEnvironment.prod, child: Text('Prod')),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    config.setEnvironment(value);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
