// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_auth_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserAuthDTO _$UserAuthDTOFromJson(Map<String, dynamic> json) => UserAuthDTO(
      id: json['id'] as String,
      email: json['email'] as String,
      password: json['password'] as String,
    );

Map<String, dynamic> _$UserAuthDTOToJson(UserAuthDTO instance) =>
    <String, dynamic>{
      'id': instance.id,
      'email': instance.email,
      'password': instance.password,
    };
