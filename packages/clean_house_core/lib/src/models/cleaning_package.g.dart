// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cleaning_package.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CleaningPackage _$CleaningPackageFromJson(Map<String, dynamic> json) =>
    _CleaningPackage(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      serviceIds: (json['serviceIds'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      priceInPaise: (json['priceInPaise'] as num).toInt(),
      visitCount: (json['visitCount'] as num).toInt(),
      imageAsset: json['imageAsset'] as String,
      isActive: json['isActive'] as bool? ?? true,
    );

Map<String, dynamic> _$CleaningPackageToJson(_CleaningPackage instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'subtitle': instance.subtitle,
      'serviceIds': instance.serviceIds,
      'priceInPaise': instance.priceInPaise,
      'visitCount': instance.visitCount,
      'imageAsset': instance.imageAsset,
      'isActive': instance.isActive,
    };
