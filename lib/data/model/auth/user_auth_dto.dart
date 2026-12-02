import 'package:json_annotation/json_annotation.dart';

import '../../../domain/entities/user_entity.dart';

part 'user_auth_dto.g.dart';

@JsonSerializable()
class UserAuthDTO {
  final String id;
  final String email;
  final String password;
 
  UserAuthDTO({
    required this.id,
    required this.email,
    required this.password,
  });

  UserAuthEntity toEntity() {
    return UserAuthEntity(
      id,
      email,
      password,
    );
  }

  factory UserAuthDTO.fromJson(Map<String, dynamic> json) =>
      _$UserAuthDTOFromJson(json);
  Map<String, dynamic> toJson() => _$UserAuthDTOToJson(this);
}
