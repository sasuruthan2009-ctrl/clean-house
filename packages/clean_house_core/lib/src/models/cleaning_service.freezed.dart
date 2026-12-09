// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cleaning_service.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CleaningService {

 String get id; String get title; String get description; ServiceCategory get category; int get priceInPaise; int get durationMinutes; String get imageAsset; bool get isActive;
/// Create a copy of CleaningService
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CleaningServiceCopyWith<CleaningService> get copyWith => _$CleaningServiceCopyWithImpl<CleaningService>(this as CleaningService, _$identity);

  /// Serializes this CleaningService to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CleaningService;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CleaningService&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.priceInPaise, _this.priceInPaise) || other.priceInPaise == _this.priceInPaise)&&(identical(other.durationMinutes, _this.durationMinutes) || other.durationMinutes == _this.durationMinutes)&&(identical(other.imageAsset, _this.imageAsset) || other.imageAsset == _this.imageAsset)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CleaningService;
  return Object.hash(runtimeType,_this.id,_this.title,_this.description,_this.category,_this.priceInPaise,_this.durationMinutes,_this.imageAsset,_this.isActive);
}

@override
String toString() {
  final _this = this as CleaningService;
  return 'CleaningService(id: ${_this.id}, title: ${_this.title}, description: ${_this.description}, category: ${_this.category}, priceInPaise: ${_this.priceInPaise}, durationMinutes: ${_this.durationMinutes}, imageAsset: ${_this.imageAsset}, isActive: ${_this.isActive})';
}


}

/// @nodoc
abstract mixin class $CleaningServiceCopyWith<$Res>  {
  factory $CleaningServiceCopyWith(CleaningService value, $Res Function(CleaningService) _then) = _$CleaningServiceCopyWithImpl;
@useResult
$Res call({
 String id, String title, String description, ServiceCategory category, int priceInPaise, int durationMinutes, String imageAsset, bool isActive
});




}
/// @nodoc
class _$CleaningServiceCopyWithImpl<$Res>
    implements $CleaningServiceCopyWith<$Res> {
  _$CleaningServiceCopyWithImpl(this._self, this._then);

  final CleaningService _self;
  final $Res Function(CleaningService) _then;

/// Create a copy of CleaningService
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? description = null,Object? category = null,Object? priceInPaise = null,Object? durationMinutes = null,Object? imageAsset = null,Object? isActive = null,}) {
  return _then(CleaningService(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ServiceCategory,priceInPaise: null == priceInPaise ? _self.priceInPaise : priceInPaise // ignore: cast_nullable_to_non_nullable
as int,durationMinutes: null == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int,imageAsset: null == imageAsset ? _self.imageAsset : imageAsset // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CleaningService].
extension CleaningServicePatterns on CleaningService {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CleaningService value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CleaningService() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CleaningService value)  $default,){
final _that = this;
switch (_that) {
case _CleaningService():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CleaningService value)?  $default,){
final _that = this;
switch (_that) {
case _CleaningService() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String description,  ServiceCategory category,  int priceInPaise,  int durationMinutes,  String imageAsset,  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CleaningService() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.category,_that.priceInPaise,_that.durationMinutes,_that.imageAsset,_that.isActive);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String description,  ServiceCategory category,  int priceInPaise,  int durationMinutes,  String imageAsset,  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _CleaningService():
return $default(_that.id,_that.title,_that.description,_that.category,_that.priceInPaise,_that.durationMinutes,_that.imageAsset,_that.isActive);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String description,  ServiceCategory category,  int priceInPaise,  int durationMinutes,  String imageAsset,  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _CleaningService() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.category,_that.priceInPaise,_that.durationMinutes,_that.imageAsset,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CleaningService implements CleaningService {
  const _CleaningService({required this.id, required this.title, required this.description, required this.category, required this.priceInPaise, required this.durationMinutes, required this.imageAsset, this.isActive = true});
  factory _CleaningService.fromJson(Map<String, dynamic> json) => _$CleaningServiceFromJson(json);

@override final  String id;
@override final  String title;
@override final  String description;
@override final  ServiceCategory category;
@override final  int priceInPaise;
@override final  int durationMinutes;
@override final  String imageAsset;
@override@JsonKey() final  bool isActive;

/// Create a copy of CleaningService
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CleaningServiceCopyWith<_CleaningService> get copyWith => __$CleaningServiceCopyWithImpl<_CleaningService>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CleaningServiceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CleaningService&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.category, category) || other.category == category)&&(identical(other.priceInPaise, priceInPaise) || other.priceInPaise == priceInPaise)&&(identical(other.durationMinutes, durationMinutes) || other.durationMinutes == durationMinutes)&&(identical(other.imageAsset, imageAsset) || other.imageAsset == imageAsset)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,description,category,priceInPaise,durationMinutes,imageAsset,isActive);
}

@override
String toString() {
    return 'CleaningService(id: $id, title: $title, description: $description, category: $category, priceInPaise: $priceInPaise, durationMinutes: $durationMinutes, imageAsset: $imageAsset, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$CleaningServiceCopyWith<$Res> implements $CleaningServiceCopyWith<$Res> {
  factory _$CleaningServiceCopyWith(_CleaningService value, $Res Function(_CleaningService) _then) = __$CleaningServiceCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String description, ServiceCategory category, int priceInPaise, int durationMinutes, String imageAsset, bool isActive
});




}
/// @nodoc
class __$CleaningServiceCopyWithImpl<$Res>
    implements _$CleaningServiceCopyWith<$Res> {
  __$CleaningServiceCopyWithImpl(this._self, this._then);

  final _CleaningService _self;
  final $Res Function(_CleaningService) _then;

/// Create a copy of CleaningService
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? description = null,Object? category = null,Object? priceInPaise = null,Object? durationMinutes = null,Object? imageAsset = null,Object? isActive = null,}) {
  return _then(_CleaningService(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ServiceCategory,priceInPaise: null == priceInPaise ? _self.priceInPaise : priceInPaise // ignore: cast_nullable_to_non_nullable
as int,durationMinutes: null == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int,imageAsset: null == imageAsset ? _self.imageAsset : imageAsset // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
