import 'package:clean_house_core/clean_house_core.dart';
import 'package:customer_app/app/routes.dart';
import 'package:customer_app/features/cart/data/cart_repository.dart';
import 'package:customer_app/features/cart/data/cart_storage_repository.dart';
import 'package:customer_app/features/cart/domain/cart_provider.dart';
import 'package:customer_app/features/cart/presentation/cart_page.dart';
import 'package:customer_app/features/payment/presentation/payment_page.dart';
import 'package:customer_app/shared/data/catalog_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeCartRepository implements CartRepository {
  _FakeCartRepository({
    Map<String, CatalogService>? services,
    this.shouldFailFetch = false,
    this.shouldFailPriceChanged = false,
  }) : services = services ?? _defaultServices();

  static Map<String, CatalogService> _defaultServices() => {
        'regular-home': const CatalogService(
          id: 'regular-home',
          title: 'Regular Home Cleaning',
          shortTitle: 'Home Cleaning',
          categoryLabel: 'Home Cleaning',
          category: ServiceCategory.regularHome,
          durationLabel: '90 mins',
          description: 'Dusting, sweeping & mopping.',
          priceInPaise: 5900,
          imageAsset: 'assets/images/home-1.jpg',
        ),
        'kitchen-cleaning': const CatalogService(
          id: 'kitchen-cleaning',
          title: 'Kitchen Cleaning',
          shortTitle: 'Kitchen Cleaning',
          categoryLabel: 'Kitchen & Bath',
          category: ServiceCategory.kitchen,
          durationLabel: '75 mins',
          description: 'Degreasing & counter polish.',
          priceInPaise: 4900,
          imageAsset: 'assets/images/services-3.jpg',
        ),
      };

  Map<String, CatalogService> services;
  bool shouldFailFetch;
  bool shouldFailPriceChanged;
  int? lastExpectedTotalPaise;
  int bookingCalls = 0;

  @override
  Future<Map<String, CatalogService>> fetchAuthoritativeServices() async {
    if (shouldFailFetch) {
      throw const NetworkFailure('Unable to load latest service pricing.');
    }
    return services;
  }

  @override
  Future<ValidatedBookingResult> createValidatedBooking({
    required List<({String serviceId, int quantity})> items,
    required Map<String, dynamic> ephemeralAddress,
    required DateTime scheduledAt,
    required int expectedTotalPaise,
  }) async {
    bookingCalls++;
    lastExpectedTotalPaise = expectedTotalPaise;

    if (shouldFailPriceChanged) {
      services = {
        ...services,
        'regular-home': const CatalogService(
          id: 'regular-home',
          title: 'Regular Home Cleaning',
          shortTitle: 'Home Cleaning',
          categoryLabel: 'Home Cleaning',
          category: ServiceCategory.regularHome,
          durationLabel: '90 mins',
          description: 'Dusting, sweeping & mopping.',
          priceInPaise: 6500,
          imageAsset: 'assets/images/home-1.jpg',
        ),
      };
      shouldFailPriceChanged = false;
      throw const BookingPriceChangedFailure(
        'Service prices have changed. Review the updated total and try again.',
        updatedTotalPaise: 6500,
      );
    }

    var total = 0;
    for (final item in items) {
      final svc = services[item.serviceId];
      if (svc == null) {
        throw const ValidationFailure('Unavailable service');
      }
      total += svc.priceInPaise * item.quantity;
    }

    return ValidatedBookingResult(
      bookingId: 'booking-uuid-1',
      bookingCode: 'CH-LIVE99',
      totalAmountPaise: total,
      status: 'pending',
    );
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Cart starts empty, persists across restarts, and updates totals',
      () async {
    final prefs = await SharedPreferences.getInstance();
    final repo = _FakeCartRepository();

    final container1 = ProviderContainer(
      overrides: [
        cartStorageRepositoryProvider.overrideWithValue(
          SharedPreferencesCartStorageRepository(prefs),
        ),
        cartRepositoryProvider.overrideWithValue(repo),
      ],
    );
    addTearDown(container1.dispose);

    // Starts empty (no hardcoded default items).
    expect(container1.read(cartProvider), isEmpty);

    // Add a service and increment quantity.
    final regular = repo.services['regular-home']!;
    container1.read(cartProvider.notifier).addOrIncrement(regular);
    expect(container1.read(cartProvider).length, 1);
    expect(container1.read(cartProvider).first.lineTotalInPaise, 5900);

    container1.read(cartProvider.notifier).addOrIncrement(regular);
    expect(container1.read(cartProvider).first.quantity, 2);
    expect(container1.read(cartProvider).first.lineTotalInPaise, 11800);

    // Allow persistence microtask to complete.
    await Future<void>.delayed(Duration.zero);

    // Simulate app restart with a fresh ProviderContainer reading SharedPreferences.
    final container2 = ProviderContainer(
      overrides: [
        cartStorageRepositoryProvider.overrideWithValue(
          SharedPreferencesCartStorageRepository(prefs),
        ),
        cartRepositoryProvider.overrideWithValue(repo),
      ],
    );
    addTearDown(container2.dispose);

    await container2.read(cartProvider.notifier).hydrateAndValidate();
    final restored = container2.read(cartProvider);
    expect(restored.length, 1);
    expect(restored.first.service.id, 'regular-home');
    expect(restored.first.quantity, 2);
    expect(restored.first.lineTotalInPaise, 11800);

    // Decrement and remove.
    container2.read(cartProvider.notifier).decrementOrRemove('regular-home');
    expect(container2.read(cartProvider).first.quantity, 1);
    container2.read(cartProvider.notifier).decrementOrRemove('regular-home');
    expect(container2.read(cartProvider), isEmpty);
  });

  test('Unavailable and price-changed services are reconciled against backend',
      () async {
    final storage = InMemoryCartStorageRepository();
    await storage.saveCart(const [
      CartItemRecord(
        serviceId: 'regular-home',
        quantity: 1,
        lastKnownUnitPricePaise: 5000,
      ),
      CartItemRecord(
        serviceId: 'retired-service',
        quantity: 1,
        lastKnownUnitPricePaise: 3000,
      ),
    ]);

    final repo = _FakeCartRepository();
    final container = ProviderContainer(
      overrides: [
        cartStorageRepositoryProvider.overrideWithValue(storage),
        cartRepositoryProvider.overrideWithValue(repo),
      ],
    );
    addTearDown(container.dispose);

    await container.read(cartProvider.notifier).hydrateAndValidate();

    final items = container.read(cartProvider);
    expect(items.length, 1);
    expect(items.first.service.id, 'regular-home');
    expect(items.first.unitPriceInPaise, 5900);
    expect(
      container.read(cartSyncProvider).validationNotice,
      contains('Unavailable services were removed'),
    );
  });

  testWidgets('CartPage renders empty state, error retry, and populated totals',
      (tester) async {
    final repo = _FakeCartRepository(shouldFailFetch: true);
    final storage = InMemoryCartStorageRepository();
    await storage.saveCart(const [
      CartItemRecord(serviceId: 'regular-home', quantity: 1),
    ]);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cartStorageRepositoryProvider.overrideWithValue(storage),
          cartRepositoryProvider.overrideWithValue(repo),
        ],
        child: const MaterialApp(home: CartPage()),
      ),
    );
    await tester.pumpAndSettle();

    // Error state with Retry.
    expect(find.text('Retry'), findsOneWidget);

    // Restore connectivity and tap Retry.
    repo.shouldFailFetch = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Regular Home Cleaning'), findsOneWidget);
    expect(find.text('₹59'), findsWidgets);
    expect(find.text('Add address'), findsOneWidget);
  });

  testWidgets('CartPage empty state shows Browse Services CTA', (tester) async {
    final repo = _FakeCartRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cartRepositoryProvider.overrideWithValue(repo),
        ],
        child: const MaterialApp(home: CartPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your cart is empty'), findsOneWidget);
    expect(find.text('Browse Services'), findsOneWidget);
  });

  testWidgets(
      'PaymentPage validates pricing on backend and handles price change before checkout',
      (tester) async {
    final repo = _FakeCartRepository(shouldFailPriceChanged: true);
    final storage = InMemoryCartStorageRepository();
    await storage.saveCart(const [
      CartItemRecord(
        serviceId: 'regular-home',
        quantity: 1,
        lastKnownUnitPricePaise: 5900,
      ),
    ]);

    final router = GoRouter(
      initialLocation: '/payment',
      routes: [
        GoRoute(
          path: '/payment',
          builder: (_, _) => const PaymentPage(),
        ),
        GoRoute(
          path: AppRoutes.tracking,
          builder: (_, state) => Scaffold(
            body: Text('Tracking ${state.pathParameters['bookingId']}'),
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cartStorageRepositoryProvider.overrideWithValue(storage),
          cartRepositoryProvider.overrideWithValue(repo),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    // First attempt detects backend price change (5900 -> 6500) and refreshes.
    await tester.tap(find.text('Pay ₹59'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Service prices have changed. Review the updated total and try again.',
      ),
      findsOneWidget,
    );
    expect(find.text('Pay ₹65'), findsOneWidget);

    // Second attempt succeeds with backend-validated total and navigates to tracking.
    await tester.tap(find.text('Pay ₹65'));
    await tester.pumpAndSettle();

    expect(repo.lastExpectedTotalPaise, 6500);
    expect(find.text('Tracking CH-LIVE99'), findsOneWidget);
  });
}
