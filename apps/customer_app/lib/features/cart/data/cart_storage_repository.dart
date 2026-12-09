import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class CartItemRecord {
  const CartItemRecord({
    required this.serviceId,
    required this.quantity,
    this.variantLabel,
    this.lastKnownUnitPricePaise,
  });

  factory CartItemRecord.fromJson(Map<String, dynamic> json) {
    return CartItemRecord(
      serviceId: json['service_id'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      variantLabel: json['variant_label'] as String?,
      lastKnownUnitPricePaise:
          (json['last_known_unit_price_paise'] as num?)?.toInt(),
    );
  }

  final String serviceId;
  final int quantity;
  final String? variantLabel;
  final int? lastKnownUnitPricePaise;

  Map<String, dynamic> toJson() => {
        'service_id': serviceId,
        'quantity': quantity,
        if (variantLabel != null) 'variant_label': variantLabel,
        if (lastKnownUnitPricePaise != null)
          'last_known_unit_price_paise': lastKnownUnitPricePaise,
      };
}

abstract interface class CartStorageRepository {
  Future<List<CartItemRecord>> loadCart();
  Future<void> saveCart(List<CartItemRecord> items);
  Future<void> clearCart();
}

class InMemoryCartStorageRepository implements CartStorageRepository {
  List<CartItemRecord> _items = const [];

  @override
  Future<List<CartItemRecord>> loadCart() async => _items;

  @override
  Future<void> saveCart(List<CartItemRecord> items) async {
    _items = List<CartItemRecord>.unmodifiable(items);
  }

  @override
  Future<void> clearCart() async {
    _items = const [];
  }
}

class SharedPreferencesCartStorageRepository implements CartStorageRepository {
  SharedPreferencesCartStorageRepository(this._prefs);

  static const _storageKey = 'clean_house_cart_items_v1';
  final SharedPreferences _prefs;

  @override
  Future<List<CartItemRecord>> loadCart() async {
    final raw = _prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(CartItemRecord.fromJson)
          .where((item) => item.serviceId.isNotEmpty && item.quantity > 0)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> saveCart(List<CartItemRecord> items) async {
    if (items.isEmpty) {
      await _prefs.remove(_storageKey);
      return;
    }
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await _prefs.setString(_storageKey, encoded);
  }

  @override
  Future<void> clearCart() async {
    await _prefs.remove(_storageKey);
  }
}
