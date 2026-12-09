import 'dart:async';

import 'package:clean_house_core/clean_house_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/data/catalog_data.dart';
import '../data/cart_repository.dart';
import '../data/cart_storage_repository.dart';

class SessionCartItem {
  const SessionCartItem({
    required this.service,
    required this.quantity,
    this.variantLabel,
  });

  final CatalogService service;
  final int quantity;
  final String? variantLabel;

  int get unitPriceInPaise => service.priceInPaise;
  int get lineTotalInPaise => unitPriceInPaise * quantity;

  SessionCartItem copyWith({
    CatalogService? service,
    int? quantity,
    String? variantLabel,
  }) {
    return SessionCartItem(
      service: service ?? this.service,
      quantity: quantity ?? this.quantity,
      variantLabel: variantLabel ?? this.variantLabel,
    );
  }

  CartItemRecord toRecord() => CartItemRecord(
        serviceId: service.id,
        quantity: quantity,
        variantLabel: variantLabel,
        lastKnownUnitPricePaise: unitPriceInPaise,
      );
}

class CartSyncState {
  const CartSyncState({
    this.isLoading = false,
    this.errorMessage,
    this.validationNotice,
  });

  final bool isLoading;
  final String? errorMessage;
  final String? validationNotice;

  CartSyncState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    String? validationNotice,
    bool clearNotice = false,
  }) {
    return CartSyncState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      validationNotice:
          clearNotice ? null : (validationNotice ?? this.validationNotice),
    );
  }
}

final cartStorageRepositoryProvider = Provider<CartStorageRepository>(
  (ref) => InMemoryCartStorageRepository(),
);

final cartRepositoryProvider = Provider<CartRepository>(
  (ref) => SupabaseCartRepository(SupabaseConfig.fromEnvironment()),
);

final cartSyncProvider = StateProvider<CartSyncState>(
  (ref) => const CartSyncState(),
);

class CartNotifier extends Notifier<List<SessionCartItem>> {
  bool _hydrated = false;

  @override
  List<SessionCartItem> build() {
    if (!_hydrated) {
      _hydrated = true;
      unawaited(Future<void>.microtask(hydrateAndValidate));
    }
    return const [];
  }

  Future<void> hydrateAndValidate() async {
    final storage = ref.read(cartStorageRepositoryProvider);
    final repo = ref.read(cartRepositoryProvider);

    ref.read(cartSyncProvider.notifier).state = const CartSyncState(
      isLoading: true,
    );

    final stored = await storage.loadCart();
    if (stored.isEmpty && state.isEmpty) {
      ref.read(cartSyncProvider.notifier).state = const CartSyncState();
      return;
    }

    final records = state.isNotEmpty
        ? state.map((e) => e.toRecord()).toList()
        : stored;

    try {
      final authoritative = await repo.fetchAuthoritativeServices();
      final validated = <SessionCartItem>[];
      var priceChanged = false;
      var removedUnavailable = false;

      for (final record in records) {
        if (record.quantity <= 0) continue;
        final service = authoritative[record.serviceId];
        if (service == null) {
          removedUnavailable = true;
          continue;
        }
        if (record.lastKnownUnitPricePaise != null &&
            record.lastKnownUnitPricePaise != service.priceInPaise) {
          priceChanged = true;
        }
        validated.add(
          SessionCartItem(
            service: service,
            quantity: record.quantity,
            variantLabel: record.variantLabel,
          ),
        );
      }

      state = validated;
      await _persist(validated);

      String? notice;
      if (removedUnavailable && priceChanged) {
        notice =
            'Unavailable services were removed and pricing was updated to current rates.';
      } else if (removedUnavailable) {
        notice = 'Unavailable services were removed from your cart.';
      } else if (priceChanged) {
        notice = 'Service prices were updated to match current rates.';
      }

      ref.read(cartSyncProvider.notifier).state = CartSyncState(
        validationNotice: notice,
      );
    } on AppFailure catch (e) {
      ref.read(cartSyncProvider.notifier).state = CartSyncState(
        errorMessage: e.message,
      );
    }
  }

  bool contains(String serviceId) =>
      state.any((item) => item.service.id == serviceId);

  void addOrIncrement(
    CatalogService service, {
    String? variantLabel,
    int? overridePriceInPaise,
  }) {
    final idx = state.indexWhere((i) => i.service.id == service.id);
    final List<SessionCartItem> next;
    if (idx == -1) {
      next = [
        ...state,
        SessionCartItem(
          service: service,
          quantity: 1,
          variantLabel: variantLabel,
        ),
      ];
    } else {
      final updated = [...state];
      updated[idx] = updated[idx].copyWith(
        quantity: updated[idx].quantity + 1,
        variantLabel: variantLabel ?? updated[idx].variantLabel,
      );
      next = updated;
    }
    state = next;
    unawaited(_persist(next));
  }

  void decrementOrRemove(String serviceId) {
    final idx = state.indexWhere((i) => i.service.id == serviceId);
    if (idx == -1) return;
    final current = state[idx];
    final List<SessionCartItem> next;
    if (current.quantity <= 1) {
      next = state.where((i) => i.service.id != serviceId).toList();
    } else {
      final updated = [...state];
      updated[idx] = current.copyWith(quantity: current.quantity - 1);
      next = updated;
    }
    state = next;
    unawaited(_persist(next));
  }

  void toggleService(CatalogService service) {
    if (contains(service.id)) {
      final next = state.where((i) => i.service.id != service.id).toList();
      state = next;
      unawaited(_persist(next));
    } else {
      addOrIncrement(service);
    }
  }

  Future<void> clearCart() async {
    state = const [];
    await ref.read(cartStorageRepositoryProvider).clearCart();
  }

  Future<void> _persist(List<SessionCartItem> items) async {
    await ref
        .read(cartStorageRepositoryProvider)
        .saveCart(items.map((e) => e.toRecord()).toList());
  }
}

final cartProvider = NotifierProvider<CartNotifier, List<SessionCartItem>>(
  CartNotifier.new,
);

/// Ephemeral session-only booking schedule and area state (never persisted).
class EphemeralVisitState {
  const EphemeralVisitState({
    this.area = '',
    this.cityLine = '',
    this.addressNote = '',
    this.selectedDate = '',
    this.selectedTime = '',
    this.paymentMethod = 'upi',
  });

  final String area;
  final String cityLine;
  final String addressNote;
  final String selectedDate;
  final String selectedTime;
  final String paymentMethod;

  bool get hasAddress =>
      area.trim().isNotEmpty && addressNote.trim().isNotEmpty;

  bool get hasSchedule =>
      selectedDate.trim().isNotEmpty && selectedTime.trim().isNotEmpty;

  String get formattedAddress {
    final parts = [
      if (area.trim().isNotEmpty) area.trim(),
      if (addressNote.trim().isNotEmpty) addressNote.trim(),
    ];
    final base = parts.join(' · ');
    if (cityLine.trim().isEmpty) return base;
    return base.isEmpty ? cityLine.trim() : '$base, ${cityLine.trim()}';
  }

  Map<String, dynamic> toAddressJson() => {
        'area': area.trim(),
        'address_note': addressNote.trim(),
        'city_line': cityLine.trim(),
      };

  EphemeralVisitState copyWith({
    String? area,
    String? cityLine,
    String? addressNote,
    String? selectedDate,
    String? selectedTime,
    String? paymentMethod,
  }) {
    return EphemeralVisitState(
      area: area ?? this.area,
      cityLine: cityLine ?? this.cityLine,
      addressNote: addressNote ?? this.addressNote,
      selectedDate: selectedDate ?? this.selectedDate,
      selectedTime: selectedTime ?? this.selectedTime,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }
}

class EphemeralVisitNotifier extends Notifier<EphemeralVisitState> {
  @override
  EphemeralVisitState build() => const EphemeralVisitState();

  void updateSchedule({String? date, String? time}) {
    state = state.copyWith(selectedDate: date, selectedTime: time);
  }

  void updatePaymentMethod(String method) {
    state = state.copyWith(paymentMethod: method);
  }

  void updateAddress({
    required String area,
    required String addressNote,
    required String cityLine,
  }) {
    state = state.copyWith(
      area: area,
      addressNote: addressNote,
      cityLine: cityLine,
    );
  }
}

final ephemeralVisitProvider =
    NotifierProvider<EphemeralVisitNotifier, EphemeralVisitState>(
  EphemeralVisitNotifier.new,
);
