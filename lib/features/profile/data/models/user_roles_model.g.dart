// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_roles_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserRolesModel _$UserRolesModelFromJson(Map<String, dynamic> json) =>
    UserRolesModel(
      isProvider: json['is_provider'] as bool? ?? false,
      isTalent: json['is_talent'] as bool? ?? false,
    );

Map<String, dynamic> _$UserRolesModelToJson(UserRolesModel instance) =>
    <String, dynamic>{
      'is_provider': instance.isProvider,
      'is_talent': instance.isTalent,
    };
