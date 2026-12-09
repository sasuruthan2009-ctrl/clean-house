// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cart_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CartItem _$CartItemFromJson(Map<String, dynamic> json) => _CartItem(
  serviceId: json['serviceId'] as String,
  title: json['title'] as String,
  unitPriceInPaise: (json['unitPriceInPaise'] as num).toInt(),
  imageAsset: json['imageAsset'] as String,
  quantity: (json['quantity'] as num?)?.toInt() ?? 1,
);

Map<String, dynamic> _$CartItemToJson(_CartItem instance) => <String, dynamic>{
  'serviceId': instance.serviceId,
  'title': instance.title,
  'unitPriceInPaise': instance.unitPriceInPaise,
  'imageAsset': instance.imageAsset,
  'quantity': instance.quantity,
};
