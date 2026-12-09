import 'package:clean_house_core/clean_house_core.dart';
import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../domain/auth_provider.dart';

enum _LoginPortal { client, worker, admin }

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();

  _LoginPortal _portal = _LoginPortal.client;
  bool _isRegistering = false;
  bool _isLoading = false;
  String? _errorText;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _isLoading = true;
      _errorText = null;
    });
    try {
      final notifier = ref.read(authSessionProvider.notifier);
      final session = _isRegistering && _portal == _LoginPortal.client
          ? await notifier.signUpClient(
              email: _emailController.text,
              password: _passwordController.text,
              fullName: _nameController.text,
            )
          : await notifier.signIn(
              email: _emailController.text,
              password: _passwordController.text,
            );

      if (!mounted) return;
      if (session.role == AppRole.worker) {
        context.go(AppRoutes.workerHome);
      } else if (session.role == AppRole.admin) {
        setState(() {
          _errorText =
              'Admin accounts must sign in through the Clean House Admin Web console.';
        });
      } else {
        context.go(AppRoutes.home);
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

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(title: const Text('Sign In')),
      body: SafeArea(
        child: ListView(
          padding: ChSpacing.pagePadding,
          children: [
            Text(
              'Clean House Access',
              style: ChTypography.headlineMedium(color: scheme.onSurface),
            ),
            const SizedBox(height: ChSpacing.gutterXs),
            Text(
              'Role permissions are verified by Supabase Auth and backend '
              'policies—never by client-side selection.',
              style: ChTypography.bodySmall(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: ChSpacing.gutterLg),
            SegmentedButton<_LoginPortal>(
              segments: const [
                ButtonSegment(value: _LoginPortal.client, label: Text('Client')),
                ButtonSegment(value: _LoginPortal.worker, label: Text('Worker')),
                ButtonSegment(value: _LoginPortal.admin, label: Text('Admin')),
              ],
              selected: {_portal},
              onSelectionChanged: (sel) {
                setState(() {
                  _portal = sel.first;
                  if (_portal != _LoginPortal.client) {
                    _isRegistering = false;
                  }
                  _errorText = null;
                });
              },
            ),
            const SizedBox(height: ChSpacing.gutterLg),
            if (_portal == _LoginPortal.admin)
              ChCard(
                backgroundColor: scheme.surfaceContainerLow,
                child: Text(
                  'Administrator operations are hosted on the separate Clean House '
                  'Admin Web dashboard with server-verified role access.',
                  style: ChTypography.bodyMedium(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              ChCard(
                elevated: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_portal == _LoginPortal.worker) ...[
                      Text(
                        'Worker accounts are provisioned and approved by an administrator.',
                        style: ChTypography.bodySmall(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: ChSpacing.gutterMd),
                    ],
                    if (_isRegistering) ...[
                      ChTextField(
                        controller: _nameController,
                        label: 'Display Name (optional)',
                        hintText: 'Your name',
                      ),
                      const SizedBox(height: ChSpacing.gutterMd),
                    ],
                    ChTextField(
                      controller: _emailController,
                      label: 'Email',
                      hintText: 'you@example.com',
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: ChSpacing.gutterMd),
                    ChTextField(
                      controller: _passwordController,
                      label: 'Password',
                      hintText: '••••••••',
                    ),
                    if (_errorText != null) ...[
                      const SizedBox(height: ChSpacing.gutterMd),
                      Text(
                        _errorText!,
                        style: ChTypography.bodySmall(color: scheme.error),
                      ),
                    ],
                    const SizedBox(height: ChSpacing.gutterLg),
                    ChButton(
                      label: _isRegistering ? 'Create Client Account' : 'Sign In',
                      isLoading: _isLoading,
                      expanded: true,
                      onPressed: _submit,
                    ),
                    if (_portal == _LoginPortal.client) ...[
                      const SizedBox(height: ChSpacing.gutterSm),
                      TextButton(
                        onPressed: () =>
                            setState(() => _isRegistering = !_isRegistering),
                        child: Text(
                          _isRegistering
                              ? 'Already have an account? Sign In'
                              : 'New client? Register account',
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: ChSpacing.gutterLg),
            ChButton(
              label: 'Continue as Guest',
              variant: ChButtonVariant.outlined,
              expanded: true,
              onPressed: () => context.go(AppRoutes.home),
            ),
          ],
        ),
      ),
    );
  }
}
