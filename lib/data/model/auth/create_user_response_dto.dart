import 'package:json_annotation/json_annotation.dart';

import '../../../domain/entities/user_entity.dart';

part 'create_user_response_dto.g.dart';

@JsonSerializable()
class CreateUserResponseDTO {
  final String id;
  final String email;
  final String displayName;
  final String password;

  CreateUserResponseDTO({
    required this.id,
    required this.email,
    required this.displayName,
    required this.password,
  });

  UserAuthEntity toEntity() {
    return UserAuthEntity(id, email, password);
  }

  factory CreateUserResponseDTO.fromJson(Map<String, dynamic> json) =>
      _$CreateUserResponseDTOFromJson(json);

  Map<String, dynamic> toJson() => _$CreateUserResponseDTOToJson(this);
}
