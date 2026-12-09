// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_record.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PaymentRecord _$PaymentRecordFromJson(Map<String, dynamic> json) =>
    _PaymentRecord(
      id: json['id'] as String,
      bookingId: json['bookingId'] as String,
      amountInPaise: (json['amountInPaise'] as num).toInt(),
      methodType: $enumDecode(_$PaymentMethodTypeEnumMap, json['methodType']),
      status: $enumDecode(_$PaymentStatusEnumMap, json['status']),
      createdAt: DateTime.parse(json['createdAt'] as String),
      gatewayReference: json['gatewayReference'] as String?,
    );

Map<String, dynamic> _$PaymentRecordToJson(_PaymentRecord instance) =>
    <String, dynamic>{
      'id': instance.id,
      'bookingId': instance.bookingId,
      'amountInPaise': instance.amountInPaise,
      'methodType': _$PaymentMethodTypeEnumMap[instance.methodType]!,
      'status': _$PaymentStatusEnumMap[instance.status]!,
      'createdAt': instance.createdAt.toIso8601String(),
      'gatewayReference': instance.gatewayReference,
    };

const _$PaymentMethodTypeEnumMap = {
  PaymentMethodType.upi: 'upi',
  PaymentMethodType.cardOneTime: 'cardOneTime',
  PaymentMethodType.netBanking: 'netBanking',
  PaymentMethodType.cashOnDelivery: 'cashOnDelivery',
};

const _$PaymentStatusEnumMap = {
  PaymentStatus.pending: 'pending',
  PaymentStatus.authorized: 'authorized',
  PaymentStatus.captured: 'captured',
  PaymentStatus.failed: 'failed',
  PaymentStatus.refunded: 'refunded',
};
