import 'package:clean_house_core/clean_house_core.dart';
import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../domain/auth_provider.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorText;
  String _passwordValue = '';

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  int _passwordScore(String val) {
    if (val.isEmpty) return 0;
    var score = 0;
    if (val.length >= 6) score++;
    if (val.length >= 8 &&
        RegExp(r'[A-Z]').hasMatch(val) &&
        RegExp(r'[0-9]').hasMatch(val)) {
      score++;
    }
    if (val.length >= 10 && RegExp(r'[^A-Za-z0-9]').hasMatch(val)) {
      score++;
    }
    return score;
  }

  Future<void> _submit() async {
    if (_passwordController.text != _confirmController.text) {
      setState(() => _errorText = 'Passwords do not match.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorText = null;
    });

    try {
      final res = await ref.read(authSessionProvider.notifier).signUpClient(
            email: _emailController.text,
            password: _passwordController.text,
            fullName: _nameController.text,
          );
      if (!mounted) return;
      if (res.errorMessage != null) {
        setState(() => _errorText = res.errorMessage);
      }
    } on AppFailure catch (e) {
      setState(() => _errorText = e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final score = _passwordScore(_passwordValue);
    final strengthLabel = switch (score) {
      0 => 'Use 8+ chars',
      1 => 'Weak',
      2 => 'Medium',
      _ => 'Strong',
    };

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _RegisterHeroHeader(
              onBack: () => context.canPop()
                  ? context.pop()
                  : context.go(AppRoutes.login),
            ),
            Transform.translate(
              offset: const Offset(0, -24),
              child: Container(
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(ChRadius.xl),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(
                  ChSpacing.pageMargin,
                  ChSpacing.gutterXl,
                  ChSpacing.pageMargin,
                  ChSpacing.section,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'A fresh start begins here.',
                      style: ChTypography.headlineLarge(
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: ChSpacing.gutterXs),
                    Text(
                      'Create an account and make home cleaning effortless.',
                      style: ChTypography.bodyMedium(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: ChSpacing.section),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Display Name',
                          style: ChTypography.labelMedium(
                            color: scheme.onSurface,
                          ),
                        ),
                        Text(
                          'Optional',
                          style: ChTypography.labelSmall(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: ChSpacing.gutterSm),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        hintText: 'Your name',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),
                    const SizedBox(height: ChSpacing.gutterLg),
                    ChTextField(
                      controller: _emailController,
                      label: 'Email',
                      hintText: 'Enter your email',
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: const Icon(Icons.mail_outline),
                    ),
                    const SizedBox(height: ChSpacing.gutterLg),
                    Text(
                      'Password',
                      style: ChTypography.labelMedium(color: scheme.onSurface),
                    ),
                    const SizedBox(height: ChSpacing.gutterSm),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      onChanged: (v) => setState(() => _passwordValue = v),
                      decoration: InputDecoration(
                        hintText: 'Create a password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: ChSpacing.gutterSm),
                    Row(
                      children: [
                        for (var i = 1; i <= 3; i++)
                          Expanded(
                            child: Container(
                              height: 4,
                              margin: EdgeInsets.only(right: i < 3 ? 4 : 12),
                              decoration: BoxDecoration(
                                borderRadius: ChRadius.fullAll,
                                color: score >= i
                                    ? (score == 1
                                        ? scheme.error
                                        : (score == 2
                                            ? scheme.secondary
                                            : scheme.primary))
                                    : scheme.surfaceContainerHigh,
                              ),
                            ),
                          ),
                        Text(
                          strengthLabel,
                          style: ChTypography.labelSmall(
                            color: score == 1
                                ? scheme.error
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: ChSpacing.gutterLg),
                    Text(
                      'Confirm Password',
                      style: ChTypography.labelMedium(color: scheme.onSurface),
                    ),
                    const SizedBox(height: ChSpacing.gutterSm),
                    TextFormField(
                      controller: _confirmController,
                      obscureText: _obscurePassword,
                      decoration: const InputDecoration(
                        hintText: 'Re-enter password',
                        prefixIcon: Icon(Icons.lock_outline),
                      ),
                    ),
                    if (_errorText != null) ...[
                      const SizedBox(height: ChSpacing.gutterMd),
                      Text(
                        _errorText!,
                        style: ChTypography.bodySmall(color: scheme.error),
                      ),
                    ],
                    const SizedBox(height: ChSpacing.gutterXl),
                    SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          shape: const StadiumBorder(),
                        ),
                        child: _isLoading
                            ? SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: scheme.onPrimary,
                                ),
                              )
                            : const Text('Create Account'),
                      ),
                    ),
                    const SizedBox(height: ChSpacing.gutterMd),
                    SizedBox(
                      height: 50,
                      child: OutlinedButton(
                        onPressed: () async {
                          await ref
                              .read(authSessionProvider.notifier)
                              .continueAsGuest();
                          if (context.mounted) context.go(AppRoutes.home);
                        },
                        style: OutlinedButton.styleFrom(
                          shape: const StadiumBorder(),
                        ),
                        child: const Text('Continue as Guest'),
                      ),
                    ),
                    const SizedBox(height: ChSpacing.gutterLg),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Already have an account?',
                          style: ChTypography.bodyMedium(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.canPop()
                              ? context.pop()
                              : context.go(AppRoutes.login),
                          child: Text(
                            'Sign In',
                            style: ChTypography.labelLarge(
                              color: scheme.onSurface,
                            ).copyWith(decoration: TextDecoration.underline),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RegisterHeroHeader extends StatelessWidget {
  const _RegisterHeroHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final topInset = MediaQuery.paddingOf(context).top;

    return SizedBox(
      height: 240 + topInset * 0.4,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/auth-register-hero.jpg',
            fit: BoxFit.cover,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  ChColors.lightScrim.withValues(alpha: 0.45),
                  Colors.transparent,
                  scheme.surface.withValues(alpha: 0.85),
                ],
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(ChSpacing.pageMargin),
                child: Material(
                  color: scheme.surfaceContainer,
                  shape: CircleBorder(
                    side: BorderSide(color: scheme.outlineVariant),
                  ),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onBack,
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: Icon(
                        Icons.chevron_left,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
