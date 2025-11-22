// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'talent_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TalentModel _$TalentModelFromJson(Map<String, dynamic> json) => TalentModel(
  id: json['id'] as String,
  userId: json['user_id'] as String,
  category: json['category'] as String,
  subCategory: json['sub_category'] as String,
  description: json['description'] as String,
  availability: AvailabilityModel.fromJson(
    json['availability'] as Map<String, dynamic>,
  ),
  priceRange: PriceRangeModel.fromJson(
    json['price_range'] as Map<String, dynamic>,
  ),
  location: LocationModel.fromJson(json['location'] as Map<String, dynamic>),
  mediaUrls: (json['media_urls'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  hirers:
      (json['hirers'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  status: json['status'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$TalentModelToJson(TalentModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'category': instance.category,
      'sub_category': instance.subCategory,
      'description': instance.description,
      'media_urls': instance.mediaUrls,
      'hirers': instance.hirers,
      'status': instance.status,
      'created_at': instance.createdAt.toIso8601String(),
      'availability': instance.availability.toJson(),
      'price_range': instance.priceRange.toJson(),
      'location': instance.location.toJson(),
    };
