import 'package:clean_house_core/clean_house_core.dart';
import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';

class PasswordStrengthIndicator extends StatelessWidget {
  const PasswordStrengthIndicator({
    super.key,
    required this.strength,
  });

  final PasswordStrength strength;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final inactiveColor = scheme.brightness == Brightness.dark
        ? ChColors.strengthInactiveDark
        : scheme.surfaceContainerHigh;

    final segmentColors = switch (strength) {
      PasswordStrength.empty => [inactiveColor, inactiveColor, inactiveColor],
      PasswordStrength.weak => [
          ChColors.strengthWeak,
          inactiveColor,
          inactiveColor,
        ],
      PasswordStrength.medium => [
          ChColors.strengthWeak,
          ChColors.strengthMedium,
          inactiveColor,
        ],
      PasswordStrength.strong => [
          ChColors.strengthStrong,
          ChColors.strengthStrong,
          ChColors.strengthStrong,
        ],
    };

    final (label, labelColor) = switch (strength) {
      PasswordStrength.empty => (null, Colors.transparent),
      PasswordStrength.weak => ('Weak', ChColors.strengthWeak),
      PasswordStrength.medium => ('Medium', ChColors.strengthMedium),
      PasswordStrength.strong => ('Strong', ChColors.strengthStrong),
    };

    return Row(
      children: [
        for (var i = 0; i < 3; i++)
          Expanded(
            child: Container(
              height: 4,
              margin: EdgeInsets.only(right: i < 2 ? 6 : 0),
              decoration: BoxDecoration(
                borderRadius: ChRadius.fullAll,
                color: segmentColors[i],
              ),
            ),
          ),
        if (label != null) ...[
          const SizedBox(width: ChSpacing.gutterMd),
          Text(
            label,
            style: ChTypography.labelSmall(color: labelColor),
          ),
        ],
      ],
    );
  }
}
