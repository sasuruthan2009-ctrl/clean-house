import 'package:clean_house_core/clean_house_core.dart';
import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../domain/admin_auth_provider.dart';

class AdminLoginPage extends ConsumerStatefulWidget {
  const AdminLoginPage({super.key});

  @override
  ConsumerState<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends ConsumerState<AdminLoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref.read(adminAuthProvider.notifier).signIn(
            email: _emailController.text,
            password: _passwordController.text,
          );
      if (mounted) context.go(AdminRoutes.dashboard);
    } on AppFailure catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: scheme.surface,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: ChSpacing.pagePadding,
            child: ChCard(
              elevated: true,
              padding: const EdgeInsets.all(ChSpacing.section),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Clean House Admin',
                    style: ChTypography.headlineMedium(color: scheme.onSurface),
                  ),
                  const SizedBox(height: ChSpacing.gutterXs),
                  Text(
                    'Sign in with a provisioned administrator account.',
                    style: ChTypography.bodySmall(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: ChSpacing.gutterXl),
                  ChTextField(
                    controller: _emailController,
                    label: 'Admin Email',
                    hintText: 'admin@cleanhouse.example',
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: ChSpacing.gutterMd),
                  ChTextField(
                    controller: _passwordController,
                    label: 'Password',
                    hintText: '••••••••',
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: ChSpacing.gutterMd),
                    Text(
                      _error!,
                      style: ChTypography.bodySmall(color: scheme.error),
                    ),
                  ],
                  const SizedBox(height: ChSpacing.gutterXl),
                  ChButton(
                    label: 'Sign In',
                    isLoading: _loading,
                    expanded: true,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
