// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'booking.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ServiceAddress _$ServiceAddressFromJson(Map<String, dynamic> json) =>
    _ServiceAddress(
      line1: json['line1'] as String,
      line2: json['line2'] as String?,
      locality: json['locality'] as String,
      city: json['city'] as String,
      postalCode: json['postalCode'] as String,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$ServiceAddressToJson(_ServiceAddress instance) =>
    <String, dynamic>{
      'line1': instance.line1,
      'line2': instance.line2,
      'locality': instance.locality,
      'city': instance.city,
      'postalCode': instance.postalCode,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
    };

_Booking _$BookingFromJson(Map<String, dynamic> json) => _Booking(
  id: json['id'] as String,
  bookingCode: json['bookingCode'] as String,
  contactName: json['contactName'] as String,
  contactPhone: json['contactPhone'] as String,
  address: ServiceAddress.fromJson(json['address'] as Map<String, dynamic>),
  scheduledAt: DateTime.parse(json['scheduledAt'] as String),
  serviceIds: (json['serviceIds'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  totalAmountInPaise: (json['totalAmountInPaise'] as num).toInt(),
  status: $enumDecode(_$BookingStatusEnumMap, json['status']),
  assignedTeamId: json['assignedTeamId'] as String?,
  notes: json['notes'] as String?,
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$BookingToJson(_Booking instance) => <String, dynamic>{
  'id': instance.id,
  'bookingCode': instance.bookingCode,
  'contactName': instance.contactName,
  'contactPhone': instance.contactPhone,
  'address': instance.address.toJson(),
  'scheduledAt': instance.scheduledAt.toIso8601String(),
  'serviceIds': instance.serviceIds,
  'totalAmountInPaise': instance.totalAmountInPaise,
  'status': _$BookingStatusEnumMap[instance.status]!,
  'assignedTeamId': instance.assignedTeamId,
  'notes': instance.notes,
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$BookingStatusEnumMap = {
  BookingStatus.pending: 'pending',
  BookingStatus.confirmed: 'confirmed',
  BookingStatus.assigned: 'assigned',
  BookingStatus.enRoute: 'enRoute',
  BookingStatus.inProgress: 'inProgress',
  BookingStatus.completed: 'completed',
  BookingStatus.cancelled: 'cancelled',
};
