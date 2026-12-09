import 'package:freezed_annotation/freezed_annotation.dart';

part 'cleaning_service.freezed.dart';
part 'cleaning_service.g.dart';

enum ServiceCategory {
  regularHome,
  deepCleaning,
  kitchen,
  bathroom,
  sofaUpholstery,
  carpetRug,
  window,
  pestControl,
}

@freezed
abstract class CleaningService with _$CleaningService {
  const factory CleaningService({
    required String id,
    required String title,
    required String description,
    required ServiceCategory category,
    required int priceInPaise,
    required int durationMinutes,
    required String imageAsset,
    @Default(true) bool isActive,
  }) = _CleaningService;

  factory CleaningService.fromJson(Map<String, dynamic> json) =>
      _$CleaningServiceFromJson(json);
}
