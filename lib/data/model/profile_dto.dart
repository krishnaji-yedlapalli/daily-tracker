import 'package:json_annotation/json_annotation.dart';
import 'package:daily_tracker_feature/domain/entities/profile_entity.dart';

part 'profile_dto.g.dart';

@JsonSerializable()
class ProfileDto {
  ProfileDto(this.id, this.userId, this.name);

  @JsonKey(required: true)
  final String id;

    @JsonKey(required: true)
  final String userId;

  @JsonKey(required: true)
  final String name;

  ProfileEntity toProfileEntity() {
    return ProfileEntity(id, userId, name);
  }

  factory ProfileDto.fromJson(Map<String, dynamic> json) =>
      _$ProfileDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ProfileDtoToJson(this);
}
