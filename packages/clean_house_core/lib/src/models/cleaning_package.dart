import 'package:freezed_annotation/freezed_annotation.dart';

part 'cleaning_package.freezed.dart';
part 'cleaning_package.g.dart';

@freezed
abstract class CleaningPackage with _$CleaningPackage {
  const factory CleaningPackage({
    required String id,
    required String title,
    required String subtitle,
    required List<String> serviceIds,
    required int priceInPaise,
    required int visitCount,
    required String imageAsset,
    @Default(true) bool isActive,
  }) = _CleaningPackage;

  factory CleaningPackage.fromJson(Map<String, dynamic> json) =>
      _$CleaningPackageFromJson(json);
}
