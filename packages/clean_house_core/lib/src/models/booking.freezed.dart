// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'booking.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ServiceAddress {

 String get line1; String? get line2; String get locality; String get city; String get postalCode; double? get latitude; double? get longitude;
/// Create a copy of ServiceAddress
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceAddressCopyWith<ServiceAddress> get copyWith => _$ServiceAddressCopyWithImpl<ServiceAddress>(this as ServiceAddress, _$identity);

  /// Serializes this ServiceAddress to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ServiceAddress;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceAddress&&(identical(other.line1, _this.line1) || other.line1 == _this.line1)&&(identical(other.line2, _this.line2) || other.line2 == _this.line2)&&(identical(other.locality, _this.locality) || other.locality == _this.locality)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.postalCode, _this.postalCode) || other.postalCode == _this.postalCode)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ServiceAddress;
  return Object.hash(runtimeType,_this.line1,_this.line2,_this.locality,_this.city,_this.postalCode,_this.latitude,_this.longitude);
}

@override
String toString() {
  final _this = this as ServiceAddress;
  return 'ServiceAddress(line1: ${_this.line1}, line2: ${_this.line2}, locality: ${_this.locality}, city: ${_this.city}, postalCode: ${_this.postalCode}, latitude: ${_this.latitude}, longitude: ${_this.longitude})';
}


}

/// @nodoc
abstract mixin class $ServiceAddressCopyWith<$Res>  {
  factory $ServiceAddressCopyWith(ServiceAddress value, $Res Function(ServiceAddress) _then) = _$ServiceAddressCopyWithImpl;
@useResult
$Res call({
 String line1, String? line2, String locality, String city, String postalCode, double? latitude, double? longitude
});




}
/// @nodoc
class _$ServiceAddressCopyWithImpl<$Res>
    implements $ServiceAddressCopyWith<$Res> {
  _$ServiceAddressCopyWithImpl(this._self, this._then);

  final ServiceAddress _self;
  final $Res Function(ServiceAddress) _then;

/// Create a copy of ServiceAddress
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? line1 = null,Object? line2 = freezed,Object? locality = null,Object? city = null,Object? postalCode = null,Object? latitude = freezed,Object? longitude = freezed,}) {
  return _then(ServiceAddress(
line1: null == line1 ? _self.line1 : line1 // ignore: cast_nullable_to_non_nullable
as String,line2: freezed == line2 ? _self.line2 : line2 // ignore: cast_nullable_to_non_nullable
as String?,locality: null == locality ? _self.locality : locality // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,postalCode: null == postalCode ? _self.postalCode : postalCode // ignore: cast_nullable_to_non_nullable
as String,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [ServiceAddress].
extension ServiceAddressPatterns on ServiceAddress {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServiceAddress value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServiceAddress() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServiceAddress value)  $default,){
final _that = this;
switch (_that) {
case _ServiceAddress():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServiceAddress value)?  $default,){
final _that = this;
switch (_that) {
case _ServiceAddress() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String line1,  String? line2,  String locality,  String city,  String postalCode,  double? latitude,  double? longitude)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServiceAddress() when $default != null:
return $default(_that.line1,_that.line2,_that.locality,_that.city,_that.postalCode,_that.latitude,_that.longitude);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String line1,  String? line2,  String locality,  String city,  String postalCode,  double? latitude,  double? longitude)  $default,) {final _that = this;
switch (_that) {
case _ServiceAddress():
return $default(_that.line1,_that.line2,_that.locality,_that.city,_that.postalCode,_that.latitude,_that.longitude);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String line1,  String? line2,  String locality,  String city,  String postalCode,  double? latitude,  double? longitude)?  $default,) {final _that = this;
switch (_that) {
case _ServiceAddress() when $default != null:
return $default(_that.line1,_that.line2,_that.locality,_that.city,_that.postalCode,_that.latitude,_that.longitude);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ServiceAddress implements ServiceAddress {
  const _ServiceAddress({required this.line1, this.line2, required this.locality, required this.city, required this.postalCode, this.latitude, this.longitude});
  factory _ServiceAddress.fromJson(Map<String, dynamic> json) => _$ServiceAddressFromJson(json);

@override final  String line1;
@override final  String? line2;
@override final  String locality;
@override final  String city;
@override final  String postalCode;
@override final  double? latitude;
@override final  double? longitude;

/// Create a copy of ServiceAddress
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServiceAddressCopyWith<_ServiceAddress> get copyWith => __$ServiceAddressCopyWithImpl<_ServiceAddress>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ServiceAddressToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServiceAddress&&(identical(other.line1, line1) || other.line1 == line1)&&(identical(other.line2, line2) || other.line2 == line2)&&(identical(other.locality, locality) || other.locality == locality)&&(identical(other.city, city) || other.city == city)&&(identical(other.postalCode, postalCode) || other.postalCode == postalCode)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,line1,line2,locality,city,postalCode,latitude,longitude);
}

@override
String toString() {
    return 'ServiceAddress(line1: $line1, line2: $line2, locality: $locality, city: $city, postalCode: $postalCode, latitude: $latitude, longitude: $longitude)';
}


}

/// @nodoc
abstract mixin class _$ServiceAddressCopyWith<$Res> implements $ServiceAddressCopyWith<$Res> {
  factory _$ServiceAddressCopyWith(_ServiceAddress value, $Res Function(_ServiceAddress) _then) = __$ServiceAddressCopyWithImpl;
@override @useResult
$Res call({
 String line1, String? line2, String locality, String city, String postalCode, double? latitude, double? longitude
});




}
/// @nodoc
class __$ServiceAddressCopyWithImpl<$Res>
    implements _$ServiceAddressCopyWith<$Res> {
  __$ServiceAddressCopyWithImpl(this._self, this._then);

  final _ServiceAddress _self;
  final $Res Function(_ServiceAddress) _then;

/// Create a copy of ServiceAddress
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? line1 = null,Object? line2 = freezed,Object? locality = null,Object? city = null,Object? postalCode = null,Object? latitude = freezed,Object? longitude = freezed,}) {
  return _then(_ServiceAddress(
line1: null == line1 ? _self.line1 : line1 // ignore: cast_nullable_to_non_nullable
as String,line2: freezed == line2 ? _self.line2 : line2 // ignore: cast_nullable_to_non_nullable
as String?,locality: null == locality ? _self.locality : locality // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,postalCode: null == postalCode ? _self.postalCode : postalCode // ignore: cast_nullable_to_non_nullable
as String,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}


/// @nodoc
mixin _$Booking {

 String get id; String get bookingCode; String get contactName; String get contactPhone; ServiceAddress get address; DateTime get scheduledAt; List<String> get serviceIds; int get totalAmountInPaise; BookingStatus get status; String? get assignedTeamId; String? get notes; DateTime get createdAt;
/// Create a copy of Booking
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookingCopyWith<Booking> get copyWith => _$BookingCopyWithImpl<Booking>(this as Booking, _$identity);

  /// Serializes this Booking to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Booking;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Booking&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.bookingCode, _this.bookingCode) || other.bookingCode == _this.bookingCode)&&(identical(other.contactName, _this.contactName) || other.contactName == _this.contactName)&&(identical(other.contactPhone, _this.contactPhone) || other.contactPhone == _this.contactPhone)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.scheduledAt, _this.scheduledAt) || other.scheduledAt == _this.scheduledAt)&&const DeepCollectionEquality().equals(other.serviceIds, _this.serviceIds)&&(identical(other.totalAmountInPaise, _this.totalAmountInPaise) || other.totalAmountInPaise == _this.totalAmountInPaise)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.assignedTeamId, _this.assignedTeamId) || other.assignedTeamId == _this.assignedTeamId)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Booking;
  return Object.hash(runtimeType,_this.id,_this.bookingCode,_this.contactName,_this.contactPhone,_this.address,_this.scheduledAt,const DeepCollectionEquality().hash(_this.serviceIds),_this.totalAmountInPaise,_this.status,_this.assignedTeamId,_this.notes,_this.createdAt);
}

@override
String toString() {
  final _this = this as Booking;
  return 'Booking(id: ${_this.id}, bookingCode: ${_this.bookingCode}, contactName: ${_this.contactName}, contactPhone: ${_this.contactPhone}, address: ${_this.address}, scheduledAt: ${_this.scheduledAt}, serviceIds: ${_this.serviceIds}, totalAmountInPaise: ${_this.totalAmountInPaise}, status: ${_this.status}, assignedTeamId: ${_this.assignedTeamId}, notes: ${_this.notes}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $BookingCopyWith<$Res>  {
  factory $BookingCopyWith(Booking value, $Res Function(Booking) _then) = _$BookingCopyWithImpl;
@useResult
$Res call({
 String id, String bookingCode, String contactName, String contactPhone, ServiceAddress address, DateTime scheduledAt, List<String> serviceIds, int totalAmountInPaise, BookingStatus status, String? assignedTeamId, String? notes, DateTime createdAt
});


$ServiceAddressCopyWith<$Res> get address;

}
/// @nodoc
class _$BookingCopyWithImpl<$Res>
    implements $BookingCopyWith<$Res> {
  _$BookingCopyWithImpl(this._self, this._then);

  final Booking _self;
  final $Res Function(Booking) _then;

/// Create a copy of Booking
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? bookingCode = null,Object? contactName = null,Object? contactPhone = null,Object? address = null,Object? scheduledAt = null,Object? serviceIds = null,Object? totalAmountInPaise = null,Object? status = null,Object? assignedTeamId = freezed,Object? notes = freezed,Object? createdAt = null,}) {
  return _then(Booking(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,bookingCode: null == bookingCode ? _self.bookingCode : bookingCode // ignore: cast_nullable_to_non_nullable
as String,contactName: null == contactName ? _self.contactName : contactName // ignore: cast_nullable_to_non_nullable
as String,contactPhone: null == contactPhone ? _self.contactPhone : contactPhone // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as ServiceAddress,scheduledAt: null == scheduledAt ? _self.scheduledAt : scheduledAt // ignore: cast_nullable_to_non_nullable
as DateTime,serviceIds: null == serviceIds ? _self.serviceIds : serviceIds // ignore: cast_nullable_to_non_nullable
as List<String>,totalAmountInPaise: null == totalAmountInPaise ? _self.totalAmountInPaise : totalAmountInPaise // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as BookingStatus,assignedTeamId: freezed == assignedTeamId ? _self.assignedTeamId : assignedTeamId // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}
/// Create a copy of Booking
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ServiceAddressCopyWith<$Res> get address {
  
  return $ServiceAddressCopyWith<$Res>(_self.address, (value) {
    return _then(_self.copyWith(address: value));
  });
}
}


/// Adds pattern-matching-related methods to [Booking].
extension BookingPatterns on Booking {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Booking value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Booking() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Booking value)  $default,){
final _that = this;
switch (_that) {
case _Booking():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Booking value)?  $default,){
final _that = this;
switch (_that) {
case _Booking() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String bookingCode,  String contactName,  String contactPhone,  ServiceAddress address,  DateTime scheduledAt,  List<String> serviceIds,  int totalAmountInPaise,  BookingStatus status,  String? assignedTeamId,  String? notes,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Booking() when $default != null:
return $default(_that.id,_that.bookingCode,_that.contactName,_that.contactPhone,_that.address,_that.scheduledAt,_that.serviceIds,_that.totalAmountInPaise,_that.status,_that.assignedTeamId,_that.notes,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String bookingCode,  String contactName,  String contactPhone,  ServiceAddress address,  DateTime scheduledAt,  List<String> serviceIds,  int totalAmountInPaise,  BookingStatus status,  String? assignedTeamId,  String? notes,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _Booking():
return $default(_that.id,_that.bookingCode,_that.contactName,_that.contactPhone,_that.address,_that.scheduledAt,_that.serviceIds,_that.totalAmountInPaise,_that.status,_that.assignedTeamId,_that.notes,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String bookingCode,  String contactName,  String contactPhone,  ServiceAddress address,  DateTime scheduledAt,  List<String> serviceIds,  int totalAmountInPaise,  BookingStatus status,  String? assignedTeamId,  String? notes,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _Booking() when $default != null:
return $default(_that.id,_that.bookingCode,_that.contactName,_that.contactPhone,_that.address,_that.scheduledAt,_that.serviceIds,_that.totalAmountInPaise,_that.status,_that.assignedTeamId,_that.notes,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Booking implements Booking {
  const _Booking({required this.id, required this.bookingCode, required this.contactName, required this.contactPhone, required this.address, required this.scheduledAt, required  List<String> serviceIds, required this.totalAmountInPaise, required this.status, this.assignedTeamId, this.notes, required this.createdAt}): _serviceIds = serviceIds;
  factory _Booking.fromJson(Map<String, dynamic> json) => _$BookingFromJson(json);

@override final  String id;
@override final  String bookingCode;
@override final  String contactName;
@override final  String contactPhone;
@override final  ServiceAddress address;
@override final  DateTime scheduledAt;
 final  List<String> _serviceIds;
@override List<String> get serviceIds {
  if (_serviceIds is EqualUnmodifiableListView) return _serviceIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_serviceIds);
}

@override final  int totalAmountInPaise;
@override final  BookingStatus status;
@override final  String? assignedTeamId;
@override final  String? notes;
@override final  DateTime createdAt;

/// Create a copy of Booking
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookingCopyWith<_Booking> get copyWith => __$BookingCopyWithImpl<_Booking>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BookingToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Booking&&(identical(other.id, id) || other.id == id)&&(identical(other.bookingCode, bookingCode) || other.bookingCode == bookingCode)&&(identical(other.contactName, contactName) || other.contactName == contactName)&&(identical(other.contactPhone, contactPhone) || other.contactPhone == contactPhone)&&(identical(other.address, address) || other.address == address)&&(identical(other.scheduledAt, scheduledAt) || other.scheduledAt == scheduledAt)&&const DeepCollectionEquality().equals(other.serviceIds, _serviceIds)&&(identical(other.totalAmountInPaise, totalAmountInPaise) || other.totalAmountInPaise == totalAmountInPaise)&&(identical(other.status, status) || other.status == status)&&(identical(other.assignedTeamId, assignedTeamId) || other.assignedTeamId == assignedTeamId)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,bookingCode,contactName,contactPhone,address,scheduledAt,const DeepCollectionEquality().hash(_serviceIds),totalAmountInPaise,status,assignedTeamId,notes,createdAt);
}

@override
String toString() {
    return 'Booking(id: $id, bookingCode: $bookingCode, contactName: $contactName, contactPhone: $contactPhone, address: $address, scheduledAt: $scheduledAt, serviceIds: $serviceIds, totalAmountInPaise: $totalAmountInPaise, status: $status, assignedTeamId: $assignedTeamId, notes: $notes, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$BookingCopyWith<$Res> implements $BookingCopyWith<$Res> {
  factory _$BookingCopyWith(_Booking value, $Res Function(_Booking) _then) = __$BookingCopyWithImpl;
@override @useResult
$Res call({
 String id, String bookingCode, String contactName, String contactPhone, ServiceAddress address, DateTime scheduledAt, List<String> serviceIds, int totalAmountInPaise, BookingStatus status, String? assignedTeamId, String? notes, DateTime createdAt
});


@override $ServiceAddressCopyWith<$Res> get address;

}
/// @nodoc
class __$BookingCopyWithImpl<$Res>
    implements _$BookingCopyWith<$Res> {
  __$BookingCopyWithImpl(this._self, this._then);

  final _Booking _self;
  final $Res Function(_Booking) _then;

/// Create a copy of Booking
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? bookingCode = null,Object? contactName = null,Object? contactPhone = null,Object? address = null,Object? scheduledAt = null,Object? serviceIds = null,Object? totalAmountInPaise = null,Object? status = null,Object? assignedTeamId = freezed,Object? notes = freezed,Object? createdAt = null,}) {
  return _then(_Booking(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,bookingCode: null == bookingCode ? _self.bookingCode : bookingCode // ignore: cast_nullable_to_non_nullable
as String,contactName: null == contactName ? _self.contactName : contactName // ignore: cast_nullable_to_non_nullable
as String,contactPhone: null == contactPhone ? _self.contactPhone : contactPhone // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as ServiceAddress,scheduledAt: null == scheduledAt ? _self.scheduledAt : scheduledAt // ignore: cast_nullable_to_non_nullable
as DateTime,serviceIds: null == serviceIds ? _self._serviceIds : serviceIds // ignore: cast_nullable_to_non_nullable
as List<String>,totalAmountInPaise: null == totalAmountInPaise ? _self.totalAmountInPaise : totalAmountInPaise // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as BookingStatus,assignedTeamId: freezed == assignedTeamId ? _self.assignedTeamId : assignedTeamId // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of Booking
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ServiceAddressCopyWith<$Res> get address {
  
  return $ServiceAddressCopyWith<$Res>(_self.address, (value) {
    return _then(_self.copyWith(address: value));
  });
}
}

// dart format on
