// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_rating_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserRatingModel _$UserRatingModelFromJson(Map<String, dynamic> json) =>
    UserRatingModel(
      average: (json['average'] as num?)?.toDouble() ?? 0.0,
      total: (json['total'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$UserRatingModelToJson(UserRatingModel instance) =>
    <String, dynamic>{'average': instance.average, 'total': instance.total};
