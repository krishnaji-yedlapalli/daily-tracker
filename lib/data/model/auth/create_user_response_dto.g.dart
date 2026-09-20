// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_user_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateUserResponseDTO _$CreateUserResponseDTOFromJson(
        Map<String, dynamic> json) =>
    CreateUserResponseDTO(
      id: json['id'] as String,
      email: json['email'] as String,
      displayName: json['name'] as String,
      password: json['password'] as String,
    );

Map<String, dynamic> _$CreateUserResponseDTOToJson(
        CreateUserResponseDTO instance) =>
    <String, dynamic>{
      'id': instance.id,
      'email': instance.email,
      'displayName': instance.displayName,
      'password': instance.password,
    };
