import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/spacing.dart';
import '../../core/theme/theme_controller.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../auth/auth_controller.dart';
import '../auth/login_screen.dart';
import '../auth/signup_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _version = '';

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      if (!mounted) return;
      setState(() => _version = '${info.version} (${info.buildNumber})');
    }).catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final config = context.watch<AppConfig>();
    final themeController = context.watch<ThemeController>();
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        children: [
          AppCard(
            child: Row(
              children: [
                AppAvatar(
                  kind: AppAvatarKind.user,
                  size: AppAvatarSize.lg,
                  initials: initialsFor(auth.user?.name, auth.user?.email),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        auth.isAuthenticated ? (auth.user?.name ?? 'Signed in') : 'Guest',
                        style: t.titleLarge,
                      ),
                      if (auth.user?.email != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          auth.user!.email,
                          style: t.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (auth.isAuthenticated)
            AppButton(
              label: 'Log out',
              variant: AppButtonVariant.ghost,
              icon: Icons.logout_rounded,
              fullWidth: true,
              onPressed: () async {
                final navigator = Navigator.of(context);
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Log out?'),
                    content: const Text('Your saved sessions will stay on this device.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                      TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Log out')),
                    ],
                  ),
                );
                if (ok == true) {
                  await auth.logout();
                  if (!mounted) return;
                  navigator.pop();
                }
              },
            )
          else
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Log in',
                    variant: AppButtonVariant.ghost,
                    fullWidth: true,
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AppButton(
                    label: 'Sign up',
                    fullWidth: true,
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const SignupScreen()),
                      );
                    },
                  ),
                ),
              ],
            ),
          const SizedBox(height: AppSpacing.xl),
          Text('Appearance', style: t.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: EdgeInsets.zero,
            child: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(value: ThemeMode.system, label: Text('System'), icon: Icon(Icons.brightness_auto_rounded)),
                ButtonSegment(value: ThemeMode.light, label: Text('Light'), icon: Icon(Icons.light_mode_rounded)),
                ButtonSegment(value: ThemeMode.dark, label: Text('Dark'), icon: Icon(Icons.dark_mode_rounded)),
              ],
              selected: {themeController.mode},
              onSelectionChanged: (s) => themeController.setMode(s.first),
            ),
          ),
          if (kDebugMode) ...[
            const SizedBox(height: AppSpacing.xl),
            Text('Environment (debug)', style: t.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Base URL: ${config.baseUrl}', style: t.bodySmall),
                  const SizedBox(height: AppSpacing.sm),
                  SegmentedButton<AppEnvironment>(
                    segments: const [
                      ButtonSegment(value: AppEnvironment.dev, label: Text('Dev')),
                      ButtonSegment(value: AppEnvironment.prod, label: Text('Prod')),
                    ],
                    selected: {config.environment},
                    onSelectionChanged: (s) => config.setEnvironment(s.first),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          Center(
            child: Text(
              _version.isEmpty ? '' : 'Version $_version',
              style: t.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
