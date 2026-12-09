// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cleaning_team.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TeamMember _$TeamMemberFromJson(Map<String, dynamic> json) => _TeamMember(
  id: json['id'] as String,
  fullName: json['fullName'] as String,
  role: json['role'] as String,
  avatarAsset: json['avatarAsset'] as String?,
  isVerified: json['isVerified'] as bool? ?? true,
);

Map<String, dynamic> _$TeamMemberToJson(_TeamMember instance) =>
    <String, dynamic>{
      'id': instance.id,
      'fullName': instance.fullName,
      'role': instance.role,
      'avatarAsset': instance.avatarAsset,
      'isVerified': instance.isVerified,
    };

_CleaningTeam _$CleaningTeamFromJson(Map<String, dynamic> json) =>
    _CleaningTeam(
      id: json['id'] as String,
      name: json['name'] as String,
      members: (json['members'] as List<dynamic>)
          .map((e) => TeamMember.fromJson(e as Map<String, dynamic>))
          .toList(),
      isAvailable: json['isAvailable'] as bool? ?? true,
    );

Map<String, dynamic> _$CleaningTeamToJson(_CleaningTeam instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'members': instance.members.map((e) => e.toJson()).toList(),
      'isAvailable': instance.isAvailable,
    };
