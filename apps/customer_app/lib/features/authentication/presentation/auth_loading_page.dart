import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';

class AuthLoadingPage extends StatelessWidget {
  const AuthLoadingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: scheme.surface,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: scheme.primary),
            const SizedBox(height: ChSpacing.gutterLg),
            Text(
              'Verifying session...',
              style: ChTypography.bodyMedium(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
