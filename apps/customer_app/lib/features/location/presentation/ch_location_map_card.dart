import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Clean map preview & external navigation launcher without embedded API keys.
class ChLocationMapCard extends StatelessWidget {
  const ChLocationMapCard({
    super.key,
    required this.locationLabel,
    required this.statusLabel,
    this.latitude,
    this.longitude,
    this.showNavigationButton = false,
  });

  final String locationLabel;
  final String statusLabel;
  final double? latitude;
  final double? longitude;
  final bool showNavigationButton;

  Future<void> _openExternalMaps() async {
    final query = (latitude != null && longitude != null)
        ? '$latitude,$longitude'
        : Uri.encodeComponent(locationLabel);
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$query',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ChCard(
      elevated: true,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(ChRadius.md),
            ),
            child: Stack(
              children: [
                Image.asset(
                  'assets/images/booking-tracking-1.jpg',
                  height: 156,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
                Positioned(
                  right: ChSpacing.gutterMd,
                  top: ChSpacing.gutterMd,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ChSpacing.gutterMd,
                      vertical: ChSpacing.gutterXs,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surface,
                      borderRadius: ChRadius.fullAll,
                      boxShadow: ChShadows.subtle,
                    ),
                    child: Text(
                      statusLabel,
                      style: ChTypography.labelSmall(color: scheme.onSurface),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(ChSpacing.gutterLg),
            child: Row(
              children: [
                Icon(Icons.location_on_outlined, color: scheme.primary),
                const SizedBox(width: ChSpacing.gutterSm),
                Expanded(
                  child: Text(
                    locationLabel,
                    style: ChTypography.titleSmall(color: scheme.onSurface),
                  ),
                ),
                if (showNavigationButton)
                  TextButton.icon(
                    onPressed: _openExternalMaps,
                    icon: const Icon(Icons.directions_outlined, size: 18),
                    label: const Text('Navigate'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
