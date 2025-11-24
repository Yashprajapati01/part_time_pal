// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_verified_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserVerifiedModel _$UserVerifiedModelFromJson(Map<String, dynamic> json) =>
    UserVerifiedModel(
      idVerified: json['id_verified'] as bool? ?? false,
      docs:
          (json['docs'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          const [],
      verifiedAt: json['verified_at'] == null
          ? null
          : DateTime.parse(json['verified_at'] as String),
    );

Map<String, dynamic> _$UserVerifiedModelToJson(UserVerifiedModel instance) =>
    <String, dynamic>{
      'id_verified': instance.idVerified,
      'docs': instance.docs,
      'verified_at': instance.verifiedAt?.toIso8601String(),
    };
