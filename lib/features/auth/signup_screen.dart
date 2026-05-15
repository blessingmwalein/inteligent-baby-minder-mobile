import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/color_schemes.dart';
import '../../core/theme/spacing.dart';
import '../../widgets/app_banner.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/gradient_background.dart';
import '../chat/chat_screen.dart';
import 'auth_controller.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _nameError;
  String? _emailError;
  String? _passwordError;
  int _passwordStrength = 0;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  int _calcStrength(String pw) {
    int s = 0;
    if (pw.length >= 8) s++;
    if (pw.length >= 12) s++;
    if (RegExp(r'[A-Z]').hasMatch(pw) && RegExp(r'[a-z]').hasMatch(pw)) s++;
    if (RegExp(r'[0-9]').hasMatch(pw)) s++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(pw)) s++;
    return s.clamp(0, 4);
  }

  bool _validate() {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final name = _nameController.text.trim();
    setState(() {
      _nameError = name.isNotEmpty && name.length < 2 ? 'Too short' : null;
      _emailError = !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
          ? 'Enter a valid email'
          : null;
      _passwordError = password.length < 8 ? 'Min 8 characters' : null;
    });
    return _emailError == null && _passwordError == null && _nameError == null;
  }

  Future<void> _submit(AuthController auth) async {
    if (!_validate()) return;
    final ok = await auth.signup(
      _emailController.text.trim(),
      _passwordController.text,
      _nameController.text.trim().isEmpty ? null : _nameController.text.trim(),
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const ChatScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final semantic = context.semantic;

    return Scaffold(
      appBar: AppBar(),
      extendBodyBehindAppBar: true,
      body: GradientBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            children: [
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Create your profile',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Keep your sessions synced and pick up where you left off.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppTextField(
                label: 'Name (optional)',
                controller: _nameController,
                prefixIcon: Icons.person_outline,
                errorText: _nameError,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Email',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.mail_outline,
                errorText: _emailError,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Password',
                controller: _passwordController,
                obscure: true,
                prefixIcon: Icons.lock_outline,
                errorText: _passwordError,
                onChanged: (v) {
                  setState(() => _passwordStrength = _calcStrength(v));
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              _PasswordStrengthMeter(
                strength: _passwordStrength,
                semantic: semantic,
              ),
              const SizedBox(height: AppSpacing.lg),
              if (auth.error != null) ...[
                AppBanner(message: auth.error!, kind: AppBannerKind.danger),
                const SizedBox(height: AppSpacing.md),
              ],
              AppButton(
                label: 'Create account',
                isLoading: auth.isLoading,
                fullWidth: true,
                size: AppButtonSize.lg,
                onPressed: () => _submit(auth),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PasswordStrengthMeter extends StatelessWidget {
  const _PasswordStrengthMeter({required this.strength, required this.semantic});
  final int strength;
  final AppSemanticColors semantic;

  @override
  Widget build(BuildContext context) {
    final colors = [
      semantic.danger,
      semantic.warning,
      semantic.info,
      semantic.success,
    ];
    final labels = ['Weak', 'Fair', 'Good', 'Strong'];
    return Row(
      children: [
        Expanded(
          child: Row(
            children: List.generate(4, (i) {
              final filled = i < strength;
              return Expanded(
                child: Container(
                  height: 4,
                  margin: EdgeInsets.only(right: i < 3 ? 4 : 0),
                  decoration: BoxDecoration(
                    color: filled
                        ? colors[(strength - 1).clamp(0, 3)]
                        : Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          strength == 0 ? '' : labels[(strength - 1).clamp(0, 3)],
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ],
    );
  }
}
