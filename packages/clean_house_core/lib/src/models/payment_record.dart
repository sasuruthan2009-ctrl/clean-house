import 'package:freezed_annotation/freezed_annotation.dart';

part 'payment_record.freezed.dart';
part 'payment_record.g.dart';

enum PaymentStatus {
  pending,
  authorized,
  captured,
  failed,
  refunded,
}

enum PaymentMethodType {
  upi,
  cardOneTime,
  netBanking,
  cashOnDelivery,
}

/// Transaction record only; Clean House does not store payment methods.
@freezed
abstract class PaymentRecord with _$PaymentRecord {
  const factory PaymentRecord({
    required String id,
    required String bookingId,
    required int amountInPaise,
    required PaymentMethodType methodType,
    required PaymentStatus status,
    required DateTime createdAt,
    String? gatewayReference,
  }) = _PaymentRecord;

  factory PaymentRecord.fromJson(Map<String, dynamic> json) =>
      _$PaymentRecordFromJson(json);
}
