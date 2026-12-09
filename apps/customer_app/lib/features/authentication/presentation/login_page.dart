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

  _LoginPortal _portal = _LoginPortal.client;
  bool _obscurePassword = true;
  bool _rememberMe = true;
  bool _isLoading = false;
  String? _errorText;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _isLoading = true;
      _errorText = null;
    });
    try {
      final session = await ref.read(authSessionProvider.notifier).signIn(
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
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _AuthHeroHeader(
              imageAsset: 'assets/images/auth-signin-hero.jpg',
              onBack: () => context.canPop()
                  ? context.pop()
                  : context.go(AppRoutes.home),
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
                      'Welcome back',
                      style: ChTypography.headlineLarge(
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: ChSpacing.gutterXs),
                    Text(
                      'A cleaner home is just a step away.',
                      style: ChTypography.bodyMedium(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: ChSpacing.gutterLg),
                    SegmentedButton<_LoginPortal>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(
                          value: _LoginPortal.client,
                          label: Text('Client'),
                        ),
                        ButtonSegment(
                          value: _LoginPortal.worker,
                          label: Text('Worker'),
                        ),
                        ButtonSegment(
                          value: _LoginPortal.admin,
                          label: Text('Admin'),
                        ),
                      ],
                      selected: {_portal},
                      onSelectionChanged: (sel) {
                        setState(() {
                          _portal = sel.first;
                          _errorText = null;
                        });
                      },
                    ),
                    const SizedBox(height: ChSpacing.gutterLg),
                    if (_portal == _LoginPortal.admin)
                      ChCard(
                        backgroundColor: scheme.surfaceContainerLow,
                        child: Text(
                          'Administrator operations are hosted on the separate Clean '
                          'House Admin Web dashboard with server-verified role access.',
                          style: ChTypography.bodyMedium(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    else ...[
                      if (_portal == _LoginPortal.worker) ...[
                        ChCard(
                          backgroundColor: scheme.surfaceContainerLow,
                          padding: const EdgeInsets.all(ChSpacing.gutterMd),
                          child: Text(
                            'Worker accounts are provisioned and approved by an administrator.',
                            style: ChTypography.bodySmall(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(height: ChSpacing.gutterMd),
                      ],
                      if (_errorText != null) ...[
                        ChCard(
                          backgroundColor: scheme.surfaceContainerLow,
                          padding: const EdgeInsets.all(ChSpacing.gutterMd),
                          child: Row(
                            children: [
                              Icon(
                                Icons.error_outline,
                                size: 18,
                                color: scheme.error,
                              ),
                              const SizedBox(width: ChSpacing.gutterSm),
                              Expanded(
                                child: Text(
                                  _errorText!,
                                  style: ChTypography.bodySmall(
                                    color: scheme.error,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: ChSpacing.gutterMd),
                      ],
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
                        style: ChTypography.labelMedium(
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: ChSpacing.gutterSm),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          hintText: 'Enter your password',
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
                      const SizedBox(height: ChSpacing.gutterMd),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          InkWell(
                            onTap: () =>
                                setState(() => _rememberMe = !_rememberMe),
                            borderRadius: ChRadius.smAll,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Checkbox(
                                  value: _rememberMe,
                                  onChanged: (v) => setState(
                                    () => _rememberMe = v ?? true,
                                  ),
                                  visualDensity: VisualDensity.compact,
                                ),
                                Text(
                                  'Remember me',
                                  style: ChTypography.bodySmall(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.push(AppRoutes.support),
                            child: Text(
                              'Forgot password?',
                              style: ChTypography.labelMedium(
                                color: scheme.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: ChSpacing.gutterLg),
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
                              : const Text('Sign In'),
                        ),
                      ),
                    ],
                    const SizedBox(height: ChSpacing.gutterMd),
                    SizedBox(
                      height: 50,
                      child: OutlinedButton(
                        onPressed: () => context.go(AppRoutes.home),
                        style: OutlinedButton.styleFrom(
                          shape: const StadiumBorder(),
                        ),
                        child: const Text('Continue as Guest'),
                      ),
                    ),
                    if (_portal == _LoginPortal.client) ...[
                      const SizedBox(height: ChSpacing.section),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'New to Clean House?',
                            style: ChTypography.bodyMedium(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.push(AppRoutes.register),
                            child: Text(
                              'Create an account',
                              style: ChTypography.labelLarge(
                                color: scheme.onSurface,
                              ).copyWith(decoration: TextDecoration.underline),
                            ),
                          ),
                        ],
                      ),
                    ],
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

class _AuthHeroHeader extends StatelessWidget {
  const _AuthHeroHeader({
    required this.imageAsset,
    required this.onBack,
  });

  final String imageAsset;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final topInset = MediaQuery.paddingOf(context).top;

    return SizedBox(
      height: 260 + topInset * 0.4,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(imageAsset, fit: BoxFit.cover),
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
