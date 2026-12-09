import 'package:flutter/material.dart';

import '../tokens/ch_radius.dart';
import '../tokens/ch_shadows.dart';
import '../tokens/ch_spacing.dart';

/// Surface card container matching Clean House Stitch card styling.
class ChCard extends StatelessWidget {
  const ChCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(ChSpacing.gutterLg),
    this.onTap,
    this.elevated = false,
    this.backgroundColor,
    this.borderRadius = ChRadius.mdAll,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool elevated;
  final Color? backgroundColor;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final decoration = BoxDecoration(
      color: backgroundColor ?? scheme.surfaceContainerLowest,
      borderRadius: borderRadius,
      border: Border.all(color: scheme.outlineVariant),
      boxShadow: elevated ? ChShadows.card : null,
    );

    if (onTap == null) {
      return Container(
        decoration: decoration,
        padding: padding,
        child: child,
      );
    }

    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: decoration,
        child: InkWell(
          borderRadius: borderRadius,
          onTap: onTap,
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}
