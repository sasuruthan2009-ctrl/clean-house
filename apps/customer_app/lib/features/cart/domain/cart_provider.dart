import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/data/catalog_data.dart';

class SessionCartItem {
  const SessionCartItem({
    required this.service,
    required this.quantity,
    this.variantLabel,
    this.overridePriceInPaise,
  });

  final CatalogService service;
  final int quantity;
  final String? variantLabel;
  final int? overridePriceInPaise;

  int get unitPriceInPaise => overridePriceInPaise ?? service.priceInPaise;
  int get lineTotalInPaise => unitPriceInPaise * quantity;

  SessionCartItem copyWith({
    int? quantity,
    String? variantLabel,
    int? overridePriceInPaise,
  }) {
    return SessionCartItem(
      service: service,
      quantity: quantity ?? this.quantity,
      variantLabel: variantLabel ?? this.variantLabel,
      overridePriceInPaise: overridePriceInPaise ?? this.overridePriceInPaise,
    );
  }
}

class CartNotifier extends Notifier<List<SessionCartItem>> {
  @override
  List<SessionCartItem> build() {
    return [
      SessionCartItem(
        service: findCatalogService('deep-cleaning'),
        quantity: 1,
        variantLabel: '3 BHK',
      ),
      SessionCartItem(
        service: findCatalogService('pest-control-pack'),
        quantity: 1,
      ),
    ];
  }

  bool contains(String serviceId) =>
      state.any((item) => item.service.id == serviceId);

  void addOrIncrement(
    CatalogService service, {
    String? variantLabel,
    int? overridePriceInPaise,
  }) {
    final idx = state.indexWhere((i) => i.service.id == service.id);
    if (idx == -1) {
      state = [
        ...state,
        SessionCartItem(
          service: service,
          quantity: 1,
          variantLabel: variantLabel,
          overridePriceInPaise: overridePriceInPaise,
        ),
      ];
    } else {
      final updated = [...state];
      updated[idx] = updated[idx].copyWith(
        quantity: updated[idx].quantity + 1,
        variantLabel: variantLabel ?? updated[idx].variantLabel,
        overridePriceInPaise:
            overridePriceInPaise ?? updated[idx].overridePriceInPaise,
      );
      state = updated;
    }
  }

  void decrementOrRemove(String serviceId) {
    final idx = state.indexWhere((i) => i.service.id == serviceId);
    if (idx == -1) return;
    final current = state[idx];
    if (current.quantity <= 1) {
      state = state.where((i) => i.service.id != serviceId).toList();
    } else {
      final updated = [...state];
      updated[idx] = current.copyWith(quantity: current.quantity - 1);
      state = updated;
    }
  }

  void toggleService(CatalogService service) {
    if (contains(service.id)) {
      state = state.where((i) => i.service.id != service.id).toList();
    } else {
      addOrIncrement(service);
    }
  }
}

final cartProvider = NotifierProvider<CartNotifier, List<SessionCartItem>>(
  CartNotifier.new,
);

/// Ephemeral session-only booking schedule and area state (never persisted).
class EphemeralVisitState {
  const EphemeralVisitState({
    this.area = 'RN COLONY',
    this.cityLine = 'Hyderabad-200052',
    this.addressNote = 'Oakwood Residency',
    this.selectedDate = 'Today, Dec 9',
    this.selectedTime = '11:30 AM',
    this.paymentMethod = 'upi',
  });

  final String area;
  final String cityLine;
  final String addressNote;
  final String selectedDate;
  final String selectedTime;
  final String paymentMethod;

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

  void updateAddressNote(String note) {
    state = state.copyWith(addressNote: note);
  }
}

final ephemeralVisitProvider =
    NotifierProvider<EphemeralVisitNotifier, EphemeralVisitState>(
  EphemeralVisitNotifier.new,
);
