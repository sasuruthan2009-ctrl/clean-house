// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cleaning_package.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CleaningPackage {

 String get id; String get title; String get subtitle; List<String> get serviceIds; int get priceInPaise; int get visitCount; String get imageAsset; bool get isActive;
/// Create a copy of CleaningPackage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CleaningPackageCopyWith<CleaningPackage> get copyWith => _$CleaningPackageCopyWithImpl<CleaningPackage>(this as CleaningPackage, _$identity);

  /// Serializes this CleaningPackage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CleaningPackage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CleaningPackage&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.subtitle, _this.subtitle) || other.subtitle == _this.subtitle)&&const DeepCollectionEquality().equals(other.serviceIds, _this.serviceIds)&&(identical(other.priceInPaise, _this.priceInPaise) || other.priceInPaise == _this.priceInPaise)&&(identical(other.visitCount, _this.visitCount) || other.visitCount == _this.visitCount)&&(identical(other.imageAsset, _this.imageAsset) || other.imageAsset == _this.imageAsset)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CleaningPackage;
  return Object.hash(runtimeType,_this.id,_this.title,_this.subtitle,const DeepCollectionEquality().hash(_this.serviceIds),_this.priceInPaise,_this.visitCount,_this.imageAsset,_this.isActive);
}

@override
String toString() {
  final _this = this as CleaningPackage;
  return 'CleaningPackage(id: ${_this.id}, title: ${_this.title}, subtitle: ${_this.subtitle}, serviceIds: ${_this.serviceIds}, priceInPaise: ${_this.priceInPaise}, visitCount: ${_this.visitCount}, imageAsset: ${_this.imageAsset}, isActive: ${_this.isActive})';
}


}

/// @nodoc
abstract mixin class $CleaningPackageCopyWith<$Res>  {
  factory $CleaningPackageCopyWith(CleaningPackage value, $Res Function(CleaningPackage) _then) = _$CleaningPackageCopyWithImpl;
@useResult
$Res call({
 String id, String title, String subtitle, List<String> serviceIds, int priceInPaise, int visitCount, String imageAsset, bool isActive
});




}
/// @nodoc
class _$CleaningPackageCopyWithImpl<$Res>
    implements $CleaningPackageCopyWith<$Res> {
  _$CleaningPackageCopyWithImpl(this._self, this._then);

  final CleaningPackage _self;
  final $Res Function(CleaningPackage) _then;

/// Create a copy of CleaningPackage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? subtitle = null,Object? serviceIds = null,Object? priceInPaise = null,Object? visitCount = null,Object? imageAsset = null,Object? isActive = null,}) {
  return _then(CleaningPackage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,serviceIds: null == serviceIds ? _self.serviceIds : serviceIds // ignore: cast_nullable_to_non_nullable
as List<String>,priceInPaise: null == priceInPaise ? _self.priceInPaise : priceInPaise // ignore: cast_nullable_to_non_nullable
as int,visitCount: null == visitCount ? _self.visitCount : visitCount // ignore: cast_nullable_to_non_nullable
as int,imageAsset: null == imageAsset ? _self.imageAsset : imageAsset // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CleaningPackage].
extension CleaningPackagePatterns on CleaningPackage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CleaningPackage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CleaningPackage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CleaningPackage value)  $default,){
final _that = this;
switch (_that) {
case _CleaningPackage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CleaningPackage value)?  $default,){
final _that = this;
switch (_that) {
case _CleaningPackage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String subtitle,  List<String> serviceIds,  int priceInPaise,  int visitCount,  String imageAsset,  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CleaningPackage() when $default != null:
return $default(_that.id,_that.title,_that.subtitle,_that.serviceIds,_that.priceInPaise,_that.visitCount,_that.imageAsset,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String subtitle,  List<String> serviceIds,  int priceInPaise,  int visitCount,  String imageAsset,  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _CleaningPackage():
return $default(_that.id,_that.title,_that.subtitle,_that.serviceIds,_that.priceInPaise,_that.visitCount,_that.imageAsset,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String subtitle,  List<String> serviceIds,  int priceInPaise,  int visitCount,  String imageAsset,  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _CleaningPackage() when $default != null:
return $default(_that.id,_that.title,_that.subtitle,_that.serviceIds,_that.priceInPaise,_that.visitCount,_that.imageAsset,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CleaningPackage implements CleaningPackage {
  const _CleaningPackage({required this.id, required this.title, required this.subtitle, required  List<String> serviceIds, required this.priceInPaise, required this.visitCount, required this.imageAsset, this.isActive = true}): _serviceIds = serviceIds;
  factory _CleaningPackage.fromJson(Map<String, dynamic> json) => _$CleaningPackageFromJson(json);

@override final  String id;
@override final  String title;
@override final  String subtitle;
 final  List<String> _serviceIds;
@override List<String> get serviceIds {
  if (_serviceIds is EqualUnmodifiableListView) return _serviceIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_serviceIds);
}

@override final  int priceInPaise;
@override final  int visitCount;
@override final  String imageAsset;
@override@JsonKey() final  bool isActive;

/// Create a copy of CleaningPackage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CleaningPackageCopyWith<_CleaningPackage> get copyWith => __$CleaningPackageCopyWithImpl<_CleaningPackage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CleaningPackageToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CleaningPackage&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&const DeepCollectionEquality().equals(other.serviceIds, _serviceIds)&&(identical(other.priceInPaise, priceInPaise) || other.priceInPaise == priceInPaise)&&(identical(other.visitCount, visitCount) || other.visitCount == visitCount)&&(identical(other.imageAsset, imageAsset) || other.imageAsset == imageAsset)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,subtitle,const DeepCollectionEquality().hash(_serviceIds),priceInPaise,visitCount,imageAsset,isActive);
}

@override
String toString() {
    return 'CleaningPackage(id: $id, title: $title, subtitle: $subtitle, serviceIds: $serviceIds, priceInPaise: $priceInPaise, visitCount: $visitCount, imageAsset: $imageAsset, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$CleaningPackageCopyWith<$Res> implements $CleaningPackageCopyWith<$Res> {
  factory _$CleaningPackageCopyWith(_CleaningPackage value, $Res Function(_CleaningPackage) _then) = __$CleaningPackageCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String subtitle, List<String> serviceIds, int priceInPaise, int visitCount, String imageAsset, bool isActive
});




}
/// @nodoc
class __$CleaningPackageCopyWithImpl<$Res>
    implements _$CleaningPackageCopyWith<$Res> {
  __$CleaningPackageCopyWithImpl(this._self, this._then);

  final _CleaningPackage _self;
  final $Res Function(_CleaningPackage) _then;

/// Create a copy of CleaningPackage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? subtitle = null,Object? serviceIds = null,Object? priceInPaise = null,Object? visitCount = null,Object? imageAsset = null,Object? isActive = null,}) {
  return _then(_CleaningPackage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,serviceIds: null == serviceIds ? _self._serviceIds : serviceIds // ignore: cast_nullable_to_non_nullable
as List<String>,priceInPaise: null == priceInPaise ? _self.priceInPaise : priceInPaise // ignore: cast_nullable_to_non_nullable
as int,visitCount: null == visitCount ? _self.visitCount : visitCount // ignore: cast_nullable_to_non_nullable
as int,imageAsset: null == imageAsset ? _self.imageAsset : imageAsset // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
