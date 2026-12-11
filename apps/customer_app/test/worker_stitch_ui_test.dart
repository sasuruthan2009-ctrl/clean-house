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
    expect(find.text('1 visit scheduled'), findsOneWidget);

    await tester.pumpWidget(wrap(const WorkerAvailabilityPage()));
    await tester.pumpAndSettle();
    expect(find.text('Availability'), findsOneWidget);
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
}
