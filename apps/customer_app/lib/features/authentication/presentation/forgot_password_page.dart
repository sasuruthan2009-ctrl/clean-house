import 'package:clean_house_core/clean_house_core.dart';
import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/auth_error_mapper.dart';
import '../domain/auth_provider.dart';
import 'widgets/auth_error_banner.dart';

class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final _emailController = TextEditingController();
  bool _loading = false;
  String? _message;
  bool _isError = false;
  bool _isNetworkError = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _message = null;
      _isNetworkError = false;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .requestPasswordReset(_emailController.text);
      if (!mounted) return;
      setState(() {
        _isError = false;
        _isNetworkError = false;
        _message =
            'If an account exists for that email, a reset link has been sent.';
      });
    } on AppFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _isError = true;
        _isNetworkError = e is NetworkFailure;
        _message = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isError = true;
        _isNetworkError = false;
        _message = AuthErrorMapper.unexpectedServerMessage;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(title: const Text('Reset Password')),
      body: SafeArea(
        child: ListView(
          padding: ChSpacing.pagePadding,
          children: [
            Text(
              'Forgot password?',
              style: ChTypography.headlineLarge(color: scheme.onSurface),
            ),
            const SizedBox(height: ChSpacing.gutterXs),
            Text(
              'Enter your email address to receive a password reset link.',
              style: ChTypography.bodyMedium(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: ChSpacing.gutterXl),
            ChCard(
              elevated: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ChTextField(
                    controller: _emailController,
                    label: 'Email',
                    hintText: 'Enter your email',
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: const Icon(Icons.mail_outline),
                  ),
                  if (_message != null) ...[
                    const SizedBox(height: ChSpacing.gutterMd),
                    if (_isError)
                      AuthErrorBanner(
                        message: _message!,
                        isNetworkError: _isNetworkError,
                        onRetry: _isNetworkError ? _submit : null,
                        isRetrying: _loading,
                      )
                    else
                      Text(
                        _message!,
                        style: ChTypography.bodySmall(color: scheme.primary),
                      ),
                  ],
                  const SizedBox(height: ChSpacing.gutterXl),
                  ChButton(
                    label: 'Send Reset Link',
                    isLoading: _loading,
                    expanded: true,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
            const SizedBox(height: ChSpacing.gutterMd),
            TextButton(
              onPressed: () => context.pop(),
              child: const Text('Back to Sign In'),
            ),
          ],
        ),
      ),
    );
  }
}
