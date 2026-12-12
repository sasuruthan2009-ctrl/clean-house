import 'package:clean_house_core/clean_house_core.dart';
import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../data/auth_error_mapper.dart';
import '../domain/auth_provider.dart';
import 'widgets/auth_error_banner.dart';
import 'widgets/password_strength_indicator.dart';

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
  bool _isNetworkError = false;
  PasswordStrength _passwordStrength = PasswordStrength.empty;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isLoading) return;
    if (_passwordController.text != _confirmController.text) {
      setState(() {
        _errorText = AuthErrorMapper.passwordMismatchMessage;
        _isNetworkError = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorText = null;
      _isNetworkError = false;
    });

    try {
      final res = await ref.read(authSessionProvider.notifier).signUpClient(
            email: _emailController.text,
            password: _passwordController.text,
            fullName: _nameController.text,
          );
      if (!mounted) return;
      TextInput.finishAutofillContext(shouldSave: true);
      if (res.errorMessage != null) {
        setState(() {
          _errorText = res.errorMessage;
          _isNetworkError = false;
        });
      }
    } on AppFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _errorText = e.message;
        _isNetworkError = e is NetworkFailure;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorText = AuthErrorMapper.unexpectedServerMessage;
        _isNetworkError = false;
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _RegisterHeroHeader(),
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
                    AutofillGroup(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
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
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.name],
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
                            textInputAction: TextInputAction.next,
                            autofillHints: const [
                              AutofillHints.email,
                              AutofillHints.newUsername,
                            ],
                            prefixIcon: const Icon(Icons.mail_outline),
                          ),
                          const SizedBox(height: ChSpacing.gutterLg),
                          Text(
                            'Password',
                            style: ChTypography.labelMedium(
                              color: scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: ChSpacing.gutterSm),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.newPassword],
                            onChanged: (v) => setState(
                              () => _passwordStrength =
                                  PasswordStrengthEvaluator.evaluate(v),
                            ),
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
                          PasswordStrengthIndicator(
                            strength: _passwordStrength,
                          ),
                          const SizedBox(height: ChSpacing.gutterLg),
                          Text(
                            'Confirm Password',
                            style: ChTypography.labelMedium(
                              color: scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: ChSpacing.gutterSm),
                          TextFormField(
                            controller: _confirmController,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.newPassword],
                            onFieldSubmitted: (_) =>
                                _isLoading ? null : _submit(),
                            decoration: const InputDecoration(
                              hintText: 'Re-enter password',
                              prefixIcon: Icon(Icons.lock_outline),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_errorText != null) ...[
                      const SizedBox(height: ChSpacing.gutterMd),
                      AuthErrorBanner(
                        message: _errorText!,
                        isNetworkError: _isNetworkError,
                        onRetry: _isNetworkError ? _submit : null,
                        isRetrying: _isLoading,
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
                    const SizedBox(height: ChSpacing.gutterSm),
                    SizedBox(
                      height: 50,
                      child: OutlinedButton.icon(
                        onPressed: _isLoading
                            ? null
                            : () async {
                                setState(() {
                                  _isLoading = true;
                                  _errorText = null;
                                });
                                try {
                                  await ref
                                      .read(authSessionProvider.notifier)
                                      .signInWithGoogle();
                                } on AppFailure catch (e) {
                                  if (mounted) {
                                    setState(() => _errorText = e.message);
                                  }
                                } finally {
                                  if (mounted) {
                                    setState(() => _isLoading = false);
                                  }
                                }
                              },
                        style: OutlinedButton.styleFrom(
                          shape: const StadiumBorder(),
                        ),
                        icon: const Icon(Icons.g_mobiledata_rounded, size: 26),
                        label: const Text('Continue with Google'),
                      ),
                    ),
                    const SizedBox(height: ChSpacing.gutterSm),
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
  const _RegisterHeroHeader();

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
        ],
      ),
    );
  }
}
