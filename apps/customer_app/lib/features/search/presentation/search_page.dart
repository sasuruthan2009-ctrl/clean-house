import 'package:clean_house_core/clean_house_core.dart';
import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../shared/data/catalog_data.dart';
import '../../authentication/domain/auth_provider.dart';
import '../../availability/domain/availability_provider.dart';
import '../../cart/domain/cart_provider.dart';
import '../../location/data/location_service.dart';
import '../../location/domain/location_provider.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _controller = TextEditingController();
  String _query = '';

  static const _quickChips = <String>[
    'Sofa Cleaning',
    'Kitchen Cleaning',
    'Pest Control',
    'Deep Cleaning',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onCurrentAreaTapped() async {
    final locState = ref.read(locationDetectionProvider);
    if (locState.isLoading) return;

    final service = ref.read(locationServiceProvider);
    final enabled = await service.isLocationServiceEnabled();
    if (!enabled) {
      await ref.read(locationDetectionProvider.notifier).detectCurrentLocation();
      return;
    }

    final permission = await service.checkPermission();
    if (permission == LocationPermissionResult.denied && mounted) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Location Access'),
          content: const Text(
            'Clean House uses your device location once to detect your service '
            'area. Guest locations are not saved to a profile.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Enter Manually'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Continue'),
            ),
          ],
        ),
      );
      if (proceed == false && mounted) {
        await _openManualLocationSheet();
        return;
      }
      if (proceed != true) return;
    }

    await ref.read(locationDetectionProvider.notifier).detectCurrentLocation();
  }

  Future<void> _openManualLocationSheet() async {
    final visit = ref.read(ephemeralVisitProvider);
    final result = await showModalBottomSheet<({String area, String city})>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ManualAreaSheet(
        initialArea: visit.area,
        initialCity: visit.cityLine,
      ),
    );

    if (result != null && result.area.trim().isNotEmpty) {
      ref.read(locationDetectionProvider.notifier).setManualArea(
            area: result.area,
            cityLine: result.city,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final visit = ref.watch(ephemeralVisitProvider);
    final loc = ref.watch(locationDetectionProvider);
    final auth = ref.watch(authSessionProvider);
    final isGuest = auth.role == AppRole.guest;
    final cartIds =
        ref.watch(cartProvider).map((e) => e.service.id).toSet();

    final areaWorkersAsync = visit.area.trim().isNotEmpty
        ? ref.watch(availableWorkersProvider(visit.area.trim()))
        : null;

    final term = _query.trim().toLowerCase();
    final results = term.isEmpty
        ? kCatalogServices
        : kCatalogServices.where((s) {
            return s.title.toLowerCase().contains(term) ||
                s.categoryLabel.toLowerCase().contains(term) ||
                s.description.toLowerCase().contains(term);
          }).toList();

    final (titleText, subtitleText) = switch (loc.status) {
      LocationDetectionStatus.initial => (
          'Detecting location...',
          'Tap to detect your area · Not saved',
        ),
      LocationDetectionStatus.loading => (
          'Detecting location...',
          'Checking GPS & area · Not saved',
        ),
      LocationDetectionStatus.success => (
          '${visit.area} (Current Area)',
          visit.cityLine.isNotEmpty
              ? '${visit.cityLine} · Not saved'
              : 'Not saved',
        ),
      LocationDetectionStatus.permissionDenied ||
      LocationDetectionStatus.permissionPermanentlyDenied =>
        (
          'Location access needed',
          loc.message ?? LocationDetectionNotifier.permissionDeniedMessage,
        ),
      LocationDetectionStatus.gpsDisabled => (
          'Location services off',
          loc.message ?? LocationDetectionNotifier.gpsDisabledMessage,
        ),
      LocationDetectionStatus.failure => (
          'Location unavailable',
          loc.message ?? LocationDetectionNotifier.failureMessage,
        ),
    };

    final hasErrorState =
        loc.status == LocationDetectionStatus.permissionDenied ||
            loc.status == LocationDetectionStatus.permissionPermanentlyDenied ||
            loc.status == LocationDetectionStatus.gpsDisabled ||
            loc.status == LocationDetectionStatus.failure;

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(title: const Text('Search & Location')),
      body: ListView(
        padding: ChSpacing.pagePadding,
        children: [
          ChCard(
            backgroundColor: scheme.surfaceContainerLow,
            onTap: _onCurrentAreaTapped,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (loc.isLoading)
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: scheme.primary,
                        ),
                      )
                    else
                      Icon(Icons.my_location, size: 20, color: scheme.primary),
                    const SizedBox(width: ChSpacing.gutterMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            titleText,
                            style:
                                ChTypography.titleSmall(color: scheme.onSurface),
                          ),
                          Text(
                            subtitleText,
                            style: ChTypography.bodySmall(
                              color: hasErrorState
                                  ? scheme.error
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isGuest)
                      Text(
                        'Guest',
                        style: ChTypography.labelMedium(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
                if (hasErrorState) ...[
                  const SizedBox(height: ChSpacing.gutterXs),
                  Row(
                    children: [
                      if (loc.status ==
                          LocationDetectionStatus.permissionPermanentlyDenied)
                        TextButton(
                          onPressed: () => ref
                              .read(locationServiceProvider)
                              .openAppSettings(),
                          child: const Text('Open Settings'),
                        )
                      else if (loc.status == LocationDetectionStatus.gpsDisabled)
                        TextButton(
                          onPressed: () => ref
                              .read(locationServiceProvider)
                              .openLocationSettings(),
                          child: const Text('Turn On GPS'),
                        ),
                      TextButton(
                        onPressed: () => ref
                            .read(locationDetectionProvider.notifier)
                            .detectCurrentLocation(),
                        child: const Text('Retry'),
                      ),
                      TextButton(
                        onPressed: _openManualLocationSheet,
                        child: const Text('Enter Manually'),
                      ),
                    ],
                  ),
                ],
                if (areaWorkersAsync != null) ...[
                  const SizedBox(height: ChSpacing.gutterXs),
                  areaWorkersAsync.when(
                    loading: () => Text(
                      'Checking service availability in ${visit.area}...',
                      style: ChTypography.bodySmall(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    error: (_, _) => Text(
                      'Service availability check unavailable right now.',
                      style: ChTypography.bodySmall(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    data: (workers) => Text(
                      workers.isEmpty
                          ? 'No verified teams listed in ${visit.area} yet'
                          : '${workers.length} verified ${workers.length == 1 ? 'team' : 'teams'} available in ${visit.area}',
                      style: ChTypography.bodySmall(
                        color: workers.isEmpty
                            ? scheme.onSurfaceVariant
                            : scheme.primary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: ChSpacing.gutterLg),
          ChTextField(
            controller: _controller,
            hintText: 'Search cleaning services...',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _controller.clear();
                      setState(() => _query = '');
                    },
                  ),
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: ChSpacing.gutterLg),
          Text(
            'Recent Searches',
            style: ChTypography.labelLarge(color: scheme.onSurface),
          ),
          const SizedBox(height: ChSpacing.gutterSm),
          Wrap(
            spacing: ChSpacing.gutterSm,
            runSpacing: ChSpacing.gutterSm,
            children: _quickChips.map((chip) {
              return ActionChip(
                label: Text(chip),
                onPressed: () {
                  _controller.text = chip;
                  setState(() => _query = chip);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: ChSpacing.section),
          Text(
            'Recommended Services (${results.length})',
            style: ChTypography.titleMedium(color: scheme.onSurface),
          ),
          const SizedBox(height: ChSpacing.gutterMd),
          for (final service in results) ...[
            ChCard(
              padding: const EdgeInsets.all(ChSpacing.gutterMd),
              onTap: () =>
                  context.push(AppRoutes.serviceDetailsPath(service.id)),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: ChRadius.mdAll,
                    child: Image.asset(
                      service.imageAsset,
                      width: 64,
                      height: 64,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: ChSpacing.gutterMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          service.title,
                          style: ChTypography.titleSmall(
                            color: scheme.onSurface,
                          ),
                        ),
                        Text(
                          '${service.durationLabel} · ${CurrencyFormatter.formatInrFromPaise(service.priceInPaise)}',
                          style: ChTypography.bodySmall(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => ref
                        .read(cartProvider.notifier)
                        .toggleService(service),
                    child: Text(
                      cartIds.contains(service.id) ? 'Added' : 'Add',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: ChSpacing.gutterSm),
          ],
        ],
      ),
    );
  }
}

class _ManualAreaSheet extends StatefulWidget {
  const _ManualAreaSheet({
    required this.initialArea,
    required this.initialCity,
  });

  final String initialArea;
  final String initialCity;

  @override
  State<_ManualAreaSheet> createState() => _ManualAreaSheetState();
}

class _ManualAreaSheetState extends State<_ManualAreaSheet> {
  late final TextEditingController _areaController;
  late final TextEditingController _cityController;

  @override
  void initState() {
    super.initState();
    _areaController = TextEditingController(text: widget.initialArea);
    _cityController = TextEditingController(text: widget.initialCity);
  }

  @override
  void dispose() {
    _areaController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        ChSpacing.pageMargin,
        ChSpacing.gutterLg,
        ChSpacing.pageMargin,
        MediaQuery.viewInsetsOf(context).bottom + ChSpacing.gutterLg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Enter Service Area',
            style: ChTypography.titleLarge(color: scheme.onSurface),
          ),
          const SizedBox(height: ChSpacing.gutterXs),
          Text(
            'Used only for this session · Not saved to a profile.',
            style: ChTypography.bodySmall(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: ChSpacing.gutterMd),
          ChTextField(
            controller: _areaController,
            label: 'Area / Locality',
            hintText: 'e.g. Jubilee Hills',
          ),
          const SizedBox(height: ChSpacing.gutterSm),
          ChTextField(
            controller: _cityController,
            label: 'City & State (optional)',
            hintText: 'e.g. Hyderabad, Telangana',
          ),
          const SizedBox(height: ChSpacing.gutterLg),
          ChButton(
            label: 'Use This Area',
            expanded: true,
            onPressed: () => Navigator.of(context).pop((
              area: _areaController.text,
              city: _cityController.text,
            )),
          ),
        ],
      ),
    );
  }
}
