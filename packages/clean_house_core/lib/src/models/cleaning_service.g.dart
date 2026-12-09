// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cleaning_service.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CleaningService _$CleaningServiceFromJson(Map<String, dynamic> json) =>
    _CleaningService(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      category: $enumDecode(_$ServiceCategoryEnumMap, json['category']),
      priceInPaise: (json['priceInPaise'] as num).toInt(),
      durationMinutes: (json['durationMinutes'] as num).toInt(),
      imageAsset: json['imageAsset'] as String,
      isActive: json['isActive'] as bool? ?? true,
    );

Map<String, dynamic> _$CleaningServiceToJson(_CleaningService instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'category': _$ServiceCategoryEnumMap[instance.category]!,
      'priceInPaise': instance.priceInPaise,
      'durationMinutes': instance.durationMinutes,
      'imageAsset': instance.imageAsset,
      'isActive': instance.isActive,
    };

const _$ServiceCategoryEnumMap = {
  ServiceCategory.regularHome: 'regularHome',
  ServiceCategory.deepCleaning: 'deepCleaning',
  ServiceCategory.kitchen: 'kitchen',
  ServiceCategory.bathroom: 'bathroom',
  ServiceCategory.sofaUpholstery: 'sofaUpholstery',
  ServiceCategory.carpetRug: 'carpetRug',
  ServiceCategory.window: 'window',
  ServiceCategory.pestControl: 'pestControl',
};
