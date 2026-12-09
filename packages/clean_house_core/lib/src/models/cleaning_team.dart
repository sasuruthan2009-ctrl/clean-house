import 'package:freezed_annotation/freezed_annotation.dart';

part 'cleaning_team.freezed.dart';
part 'cleaning_team.g.dart';

@freezed
abstract class TeamMember with _$TeamMember {
  const factory TeamMember({
    required String id,
    required String fullName,
    required String role,
    String? avatarAsset,
    @Default(true) bool isVerified,
  }) = _TeamMember;

  factory TeamMember.fromJson(Map<String, dynamic> json) =>
      _$TeamMemberFromJson(json);
}

@freezed
abstract class CleaningTeam with _$CleaningTeam {
  const factory CleaningTeam({
    required String id,
    required String name,
    required List<TeamMember> members,
    @Default(true) bool isAvailable,
  }) = _CleaningTeam;

  factory CleaningTeam.fromJson(Map<String, dynamic> json) =>
      _$CleaningTeamFromJson(json);
}
