import 'dart:io';
import 'dart:ui' as ui;

import 'package:clean_house_core/clean_house_core.dart';
import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:customer_app/features/authentication/domain/auth_models.dart';
import 'package:customer_app/features/authentication/domain/auth_provider.dart';
import 'package:customer_app/features/worker/data/worker_repository.dart';
import 'package:customer_app/features/worker/domain/worker_provider.dart';
import 'package:customer_app/features/worker/presentation/worker_availability_page.dart';
import 'package:customer_app/features/worker/presentation/worker_home_page.dart';
import 'package:customer_app/features/worker/presentation/worker_job_detail_page.dart';
import 'package:customer_app/features/worker/presentation/worker_jobs_page.dart';
import 'package:customer_app/features/worker/presentation/worker_notifications_page.dart';
import 'package:customer_app/features/worker/presentation/worker_schedule_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _WorkerAuthNotifier extends AuthNotifier {
  @override
  AuthSessionState build() => const AuthSessionState(
        status: AuthStatus.authenticated,
        role: AppRole.worker,
        userId: 'worker-uid-1',
      );
}

class _FakeWorkerRepository implements WorkerRepository {
  _FakeWorkerRepository(this.assignments);

  WorkerSummary profile = const WorkerSummary(
    id: 'w-1',
    fullName: 'Arjun Rao',
    isApproved: true,
    isAvailable: true,
    serviceArea: 'Jubilee Hills',
    serviceCategories: ['deep_cleaning'],
  );

  List<WorkerAssignment> assignments;

  @override
  Future<WorkerSummary?> fetchMyWorkerProfile() async => profile;

  @override
  Future<List<WorkerAssignment>> fetchMyAssignments() async => assignments;

  @override
  Future<void> setAvailability(bool isAvailable) async {
    profile = WorkerSummary(
      id: profile.id,
      fullName: profile.fullName,
      isApproved: profile.isApproved,
      isAvailable: isAvailable,
      serviceArea: profile.serviceArea,
      serviceCategories: profile.serviceCategories,
    );
  }

  @override
  Future<WorkerAssignment> advanceJobStatus({
    required WorkerAssignment assignment,
    required WorkerJobStatus nextStatus,
  }) async {
    final updated = assignment.copyWith(status: nextStatus);
    assignments = [
      for (final a in assignments)
        if (a.id == assignment.id) updated else a,
    ];
    return updated;
  }
}

void main() {
  testWidgets(
      'Worker Stitch Home, Jobs, Schedule, Availability, and Notifications render in Light & Dark themes',
      (tester) async {
    final repo = _FakeWorkerRepository([
      WorkerAssignment(
        id: 'assign-1',
        bookingId: 'b-1',
        bookingCode: 'CH-1001',
        serviceTitle: 'Full Home Deep Cleaning',
        addressLabel: 'Flat 402, Jubilee Hills',
        scheduledAt: DateTime.now(),
        status: WorkerJobStatus.assigned,
      ),
    ]);

    Widget wrap(Widget child, {ThemeData? theme}) => ProviderScope(
          overrides: [
            authSessionProvider.overrideWith(_WorkerAuthNotifier.new),
            workerRepositoryProvider.overrideWithValue(repo),
          ],
          child: MaterialApp(
            theme: theme ?? ChTheme.light(),
            home: child,
          ),
        );

    await tester.pumpWidget(wrap(const WorkerHomePage()));
    await tester.pumpAndSettle();
    expect(find.text('On Duty'), findsOneWidget);
    expect(find.text('Current Visit · CH-1001'), findsOneWidget);
    expect(find.text('Address protected until accepted'), findsOneWidget);

    await tester.pumpWidget(wrap(const WorkerJobsPage(), theme: ChTheme.dark()));
    await tester.pumpAndSettle();
    expect(find.text('My Jobs'), findsOneWidget);
    expect(find.text('All (1)'), findsOneWidget);

    await tester.pumpWidget(wrap(const WorkerSchedulePage()));
    await tester.pumpAndSettle();
    expect(find.text('My Schedule'), findsOneWidget);
    expect(find.text('1 visit'), findsOneWidget);
    expect(find.text('Weekly'), findsNothing);
    expect(find.text('Full Home Deep Cleaning'), findsOneWidget);
    expect(find.text('Address protected until accepted'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.chevron_left));
    await tester.pumpAndSettle();
    expect(find.text('0 visits'), findsOneWidget);
    expect(find.text('No visits scheduled for this date'), findsOneWidget);

    await tester.pumpWidget(wrap(const WorkerAvailabilityPage()));
    await tester.pumpAndSettle();
    expect(find.text('Availability'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('1 confirmed visit(s) on this date'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    expect(find.text('1 confirmed visit(s) on this date'), findsOneWidget);

    await tester.pumpWidget(wrap(const WorkerNotificationsPage()));
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('CH-1001 · Full Home Deep Cleaning'), findsOneWidget);
  });

  testWidgets(
      'WorkerJobDetailPage hides customer address until accepted, then reveals it',
      (tester) async {
    final repo = _FakeWorkerRepository([
      WorkerAssignment(
        id: 'assign-1',
        bookingId: 'b-1',
        bookingCode: 'CH-1001',
        serviceTitle: 'Full Home Deep Cleaning',
        addressLabel: 'Flat 402, Jubilee Hills',
        scheduledAt: DateTime.now(),
        status: WorkerJobStatus.assigned,
      ),
    ]);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authSessionProvider.overrideWith(_WorkerAuthNotifier.new),
          workerRepositoryProvider.overrideWithValue(repo),
        ],
        child: const MaterialApp(
          home: WorkerJobDetailPage(assignmentId: 'assign-1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Address protected until accepted'), findsOneWidget);
    expect(find.text('Flat 402, Jubilee Hills'), findsNothing);

    await tester.ensureVisible(find.text('Accept Assignment'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Accept Assignment'));
    await tester.pumpAndSettle();

    expect(find.text('Flat 402, Jubilee Hills'), findsOneWidget);
  });

  testWidgets(
      'WorkerSchedulePage renders Daily-only timeline in Light and Dark themes',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final now = DateTime.now();
    final todayMorning = DateTime(now.year, now.month, now.day, 9, 0);
    final todayAfternoon = DateTime(now.year, now.month, now.day, 14, 30);

    final repo = _FakeWorkerRepository([
      WorkerAssignment(
        id: 'assign-1',
        bookingId: 'b-1',
        bookingCode: 'CH-1001',
        serviceTitle: 'Window & Balcony Cleaning',
        addressLabel: 'Flat 201, Jubilee Hills',
        scheduledAt: todayMorning,
        status: WorkerJobStatus.accepted,
      ),
      WorkerAssignment(
        id: 'assign-2',
        bookingId: 'b-2',
        bookingCode: 'CH-1002',
        serviceTitle: 'Full Home Deep Cleaning',
        addressLabel: 'Villa 14, Banjara Hills',
        scheduledAt: todayAfternoon,
        status: WorkerJobStatus.assigned,
      ),
    ]);

    const artifactDir =
        r'C:\Users\revanth kumar\.gemini\antigravity\brain\b987b6d9-1913-4e05-af64-714ce3cad9e9';

    Future<void> capture(ThemeData theme, String filename) async {
      final key = GlobalKey();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authSessionProvider.overrideWith(_WorkerAuthNotifier.new),
            workerRepositoryProvider.overrideWithValue(repo),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: theme,
            home: RepaintBoundary(
              key: key,
              child: const WorkerSchedulePage(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('My Schedule'), findsOneWidget);
      expect(find.text('Weekly'), findsNothing);
      expect(find.text('2 visits'), findsOneWidget);
      expect(find.text('Window & Balcony Cleaning'), findsOneWidget);
      expect(find.text('Flat 201, Jubilee Hills'), findsOneWidget);
      expect(find.text('Address protected until accepted'), findsOneWidget);

      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2.0);
        final byteData =
            await image.toByteData(format: ui.ImageByteFormat.png);
        if (byteData != null) {
          final file = File('$artifactDir\\$filename');
          await file.writeAsBytes(byteData.buffer.asUint8List());
        }
      });
    }

    await capture(ChTheme.light(), 'schedule_light.png');
    await capture(ChTheme.dark(), 'schedule_dark.png');
  });
}
