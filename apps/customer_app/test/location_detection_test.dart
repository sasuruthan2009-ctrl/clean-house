import 'dart:async';

import 'package:clean_house_core/clean_house_core.dart';
import 'package:customer_app/features/authentication/domain/auth_models.dart';
import 'package:customer_app/features/authentication/domain/auth_provider.dart';
import 'package:customer_app/features/availability/data/availability_repository.dart';
import 'package:customer_app/features/availability/domain/availability_provider.dart';
import 'package:customer_app/features/cart/domain/cart_provider.dart';
import 'package:customer_app/features/location/data/location_service.dart';
import 'package:customer_app/features/location/domain/location_provider.dart';
import 'package:customer_app/features/search/presentation/search_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAuthNotifier extends AuthNotifier {
  _FakeAuthNotifier(this._state);
  final AuthSessionState _state;

  @override
  AuthSessionState build() => _state;
}

class _FakeAvailabilityRepository implements AvailabilityRepository {
  String? lastCheckedArea;

  @override
  Future<List<WorkerSummary>> fetchAvailableWorkers({
    String? area,
    String? category,
  }) async {
    lastCheckedArea = area;
    return const [];
  }
}

class _FakeLocationService implements LocationService {
  bool gpsEnabled = true;
  LocationPermissionResult currentPermission = LocationPermissionResult.denied;
  LocationPermissionResult requestedPermission =
      LocationPermissionResult.granted;
  bool shouldTimeout = false;
  bool shouldFailGeocode = false;
  int requestCalls = 0;

  @override
  Future<bool> isLocationServiceEnabled() async => gpsEnabled;

  @override
  Future<LocationPermissionResult> checkPermission() async => currentPermission;

  @override
  Future<LocationPermissionResult> requestPermission() async {
    requestCalls++;
    currentPermission = requestedPermission;
    return requestedPermission;
  }

  @override
  Future<({double latitude, double longitude})> getCurrentCoordinates({
    Duration timeout = const Duration(seconds: 12),
  }) async {
    if (shouldTimeout) {
      throw TimeoutException('Location timed out');
    }
    return (latitude: 17.4326, longitude: 78.4071);
  }

  @override
  Future<DetectedLocationResult> reverseGeocode({
    required double latitude,
    required double longitude,
  }) async {
    if (shouldFailGeocode) {
      throw const NotFoundFailure('Geocode unavailable');
    }
    return const DetectedLocationResult(
      area: 'Jubilee Hills',
      cityLine: 'Hyderabad, Telangana',
      state: 'Telangana',
    );
  }

  @override
  Future<bool> openAppSettings() async => true;

  @override
  Future<bool> openLocationSettings() async => true;
}

Widget _buildTestApp({
  required _FakeLocationService locationService,
  required _FakeAvailabilityRepository availabilityRepo,
  AuthSessionState auth = const AuthSessionState.guest(),
}) {
  return ProviderScope(
    overrides: [
      locationServiceProvider.overrideWithValue(locationService),
      availabilityRepositoryProvider.overrideWithValue(availabilityRepo),
      authSessionProvider.overrideWith(() => _FakeAuthNotifier(auth)),
    ],
    child: const MaterialApp(home: SearchPage()),
  );
}

void main() {
  testWidgets(
      'Guest user sees rationale, grants GPS permission, and detects readable area without saving',
      (tester) async {
    final loc = _FakeLocationService();
    final avail = _FakeAvailabilityRepository();

    await tester.pumpWidget(
      _buildTestApp(locationService: loc, availabilityRepo: avail),
    );
    await tester.pumpAndSettle();

    expect(find.text('Detecting location...'), findsOneWidget);
    expect(find.text('Guest'), findsOneWidget);

    await tester.tap(find.text('Detecting location...'));
    await tester.pumpAndSettle();

    // Rationale dialog appears before requesting permission.
    expect(find.text('Location Access'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(loc.requestCalls, 1);
    expect(find.text('Jubilee Hills (Current Area)'), findsOneWidget);
    expect(find.text('Hyderabad, Telangana · Not saved'), findsOneWidget);
    expect(find.text('Guest'), findsOneWidget);
    expect(avail.lastCheckedArea, 'Jubilee Hills');
    expect(
      find.text('No verified teams listed in Jubilee Hills yet'),
      findsOneWidget,
    );
  });

  testWidgets('Permission denied shows required message and Retry',
      (tester) async {
    final loc = _FakeLocationService()
      ..requestedPermission = LocationPermissionResult.denied;
    final avail = _FakeAvailabilityRepository();

    await tester.pumpWidget(
      _buildTestApp(locationService: loc, availabilityRepo: avail),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Detecting location...'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(
      find.text(LocationDetectionNotifier.permissionDeniedMessage),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Enter Manually'), findsOneWidget);
  });

  testWidgets(
      'Permanently denied permission does not repeatedly request permission',
      (tester) async {
    final loc = _FakeLocationService()
      ..currentPermission = LocationPermissionResult.permanentlyDenied;
    final avail = _FakeAvailabilityRepository();

    await tester.pumpWidget(
      _buildTestApp(locationService: loc, availabilityRepo: avail),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Detecting location...'));
    await tester.pumpAndSettle();

    expect(loc.requestCalls, 0);
    expect(
      find.text(LocationDetectionNotifier.permissionDeniedMessage),
      findsOneWidget,
    );
    expect(find.text('Open Settings'), findsOneWidget);
  });

  testWidgets('GPS disabled prompts user to turn on location services',
      (tester) async {
    final loc = _FakeLocationService()..gpsEnabled = false;
    final avail = _FakeAvailabilityRepository();

    await tester.pumpWidget(
      _buildTestApp(locationService: loc, availabilityRepo: avail),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Detecting location...'));
    await tester.pumpAndSettle();

    expect(
      find.text(LocationDetectionNotifier.gpsDisabledMessage),
      findsOneWidget,
    );
    expect(find.text('Turn On GPS'), findsOneWidget);
  });

  testWidgets('Location timeout and reverse-geocoding failure show safe retry',
      (tester) async {
    final loc = _FakeLocationService()
      ..currentPermission = LocationPermissionResult.granted
      ..shouldTimeout = true;
    final avail = _FakeAvailabilityRepository();

    await tester.pumpWidget(
      _buildTestApp(locationService: loc, availabilityRepo: avail),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Detecting location...'));
    await tester.pumpAndSettle();

    expect(
      find.text(LocationDetectionNotifier.failureMessage),
      findsOneWidget,
    );

    loc
      ..shouldTimeout = false
      ..shouldFailGeocode = true;

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(
      find.text(LocationDetectionNotifier.failureMessage),
      findsOneWidget,
    );
    expect(find.textContaining('17.4326'), findsNothing);
  });

  testWidgets('Manual location entry works without GPS permission',
      (tester) async {
    final loc = _FakeLocationService();
    final avail = _FakeAvailabilityRepository();

    final container = ProviderContainer(
      overrides: [
        locationServiceProvider.overrideWithValue(loc),
        availabilityRepositoryProvider.overrideWithValue(avail),
        authSessionProvider.overrideWith(
          () => _FakeAuthNotifier(const AuthSessionState.guest()),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SearchPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Detecting location...'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enter Manually'));
    await tester.pumpAndSettle();

    final sheetFields = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(sheetFields.at(0), 'Banjara Hills');
    await tester.enterText(sheetFields.at(1), 'Hyderabad');
    await tester.tap(find.text('Use This Area'));
    await tester.pumpAndSettle();

    expect(find.text('Banjara Hills (Current Area)'), findsOneWidget);
    expect(find.text('Hyderabad · Not saved'), findsOneWidget);
    expect(container.read(ephemeralVisitProvider).area, 'Banjara Hills');
  });
}
