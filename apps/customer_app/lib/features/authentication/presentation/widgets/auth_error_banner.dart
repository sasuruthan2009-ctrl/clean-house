import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';

/// Compact, user-friendly error banner for authentication screens.
class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner({
    super.key,
    required this.message,
    this.isNetworkError = false,
    this.onRetry,
    this.isRetrying = false,
  });

  final String message;
  final bool isNetworkError;
  final VoidCallback? onRetry;
  final bool isRetrying;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ChCard(
      backgroundColor: scheme.surfaceContainerLow,
      padding: const EdgeInsets.all(ChSpacing.gutterMd),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(
              isNetworkError ? Icons.wifi_off_rounded : Icons.error_outline,
              size: 18,
              color: scheme.error,
            ),
          ),
          const SizedBox(width: ChSpacing.gutterSm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isNetworkError) ...[
                  Text(
                    'Connection problem',
                    style: ChTypography.labelMedium(color: scheme.error),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  message,
                  style: ChTypography.bodySmall(color: scheme.error),
                ),
              ],
            ),
          ),
          if (isNetworkError && onRetry != null) ...[
            const SizedBox(width: ChSpacing.gutterXs),
            TextButton(
              onPressed: isRetrying ? null : onRetry,
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              ),
              child: const Text('Retry'),
            ),
          ],
        ],
      ),
    );
  }
}
