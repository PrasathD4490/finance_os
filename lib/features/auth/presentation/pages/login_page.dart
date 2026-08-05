import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/time_greeting.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../services/auth_service.dart';
import '../../../../services/mpin_service.dart';
import 'forgot_password_page.dart';
import 'mpin_page.dart';
import 'signup_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final AuthService auth = AuthService();
  late final AnimationController _intro;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..forward();
    _fade = CurvedAnimation(parent: _intro, curve: Curves.easeOutCubic);
  }

  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your email.')),
      );
      return;
    }

    final emailRegex = RegExp(r'^[\w\.-]+@[\w\.-]+\.\w+$');
    if (!emailRegex.hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid email address.')),
      );
      return;
    }

    if (password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your password.')),
      );
      return;
    }

    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password must be at least 6 characters.')),
      );
      return;
    }

    try {
      await auth.login(email: email, password: password);
      if (!mounted) return;
      MpinService.instance.unlockSession();
      await _offerMpinSetup();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> _offerMpinSetup() async {
    final mpin = MpinService.instance;
    if (mpin.hasMpin || !mounted) return;

    final setup = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set up MPIN?'),
        content: const Text(
          'Create a 4-digit MPIN to unlock FinanceOS quickly on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Later'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Set MPIN'),
          ),
        ],
      ),
    );

    if (setup == true && mounted) {
      await Navigator.push(
        context,
        fosRoute(const MpinPage(mode: MpinMode.setup)),
      );
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final greeting = TimeGreeting.fromNow();
    final dateLine = TimeGreeting.subtitle();

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? const [AppColors.darkCanvas, AppColors.inkSoft]
                : const [AppColors.mist, AppColors.cream, Color(0xFFE8F0EA)],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fade,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 36, 24, 24),
              children: [
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.brass.withValues(alpha: 0.2),
                        border: Border.all(color: AppColors.brass),
                      ),
                      child: Icon(
                        Icons.account_balance_rounded,
                        color: isDark ? AppColors.brass : AppColors.ink,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'FinanceOS',
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: isDark ? Colors.white : AppColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  greeting,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: isDark ? Colors.white : AppColors.inkSoft,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  dateLine,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark ? AppColors.darkMuted : AppColors.muted,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Private banking clarity for everyday money.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: isDark ? AppColors.darkMuted : AppColors.muted,
                  ),
                ),
                const SizedBox(height: 36),
                FosSurface(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Welcome back', style: theme.textTheme.headlineSmall),
                      const SizedBox(height: 6),
                      Text(
                        'Sign in with email. Use Profile → edit name so greetings show your name — not your email.',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.mail_outline_rounded),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextField(
                        controller: passwordController,
                        obscureText: true,
                        autofillHints: const [AutofillHints.password],
                        decoration: const InputDecoration(
                          labelText: 'Password',
                          prefixIcon: Icon(Icons.lock_outline_rounded),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      FosPrimaryButton(label: 'Sign in', onPressed: login),
                      const SizedBox(height: AppSpacing.sm),
                      FosSecondaryButton(
                        label: 'Create account',
                        onPressed: () {
                          Navigator.push(
                            context,
                            fosRoute(const SignupPage()),
                          );
                        },
                      ),
                      Align(
                        alignment: Alignment.center,
                        child: TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              fosRoute(const ForgotPasswordPage()),
                            );
                          },
                          child: const Text('Forgot password?'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
