import 'package:json_annotation/json_annotation.dart';
import 'package:part_time_pal_2/features/activity/domain/entities/my_hire_activity.dart';
import 'package:part_time_pal_2/features/talent/data/models/talent_model.dart';
import 'package:part_time_pal_2/features/talent/domain/entities/talent_entity.dart';

part 'my_hire_activity_model.g.dart';

/// Data model for MyHireActivity with JSON serialization support.
///
/// This model represents a talent that the current user has hired,
/// including the talent details, provider's user ID, and provider's name.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class MyHireActivityModel extends MyHireActivity {
  @override
  final TalentModel talent;

  const MyHireActivityModel({
    required String id,
    required String userId,
    required DateTime timestamp,
    required this.talent,
    required String providerUserId,
    required String providerName,
  }) : super(
         id: id,
         userId: userId,
         timestamp: timestamp,
         talent: talent,
         providerUserId: providerUserId,
         providerName: providerName,
       );

  /// Creates a MyHireActivityModel from a MyHireActivity entity
  factory MyHireActivityModel.fromEntity(MyHireActivity entity) {
    return MyHireActivityModel(
      id: entity.id,
      userId: entity.userId,
      timestamp: entity.timestamp,
      talent: TalentModel.fromEntity(entity.talent),
      providerUserId: entity.providerUserId,
      providerName: entity.providerName,
    );
  }

  /// Creates a MyHireActivityModel from JSON
  factory MyHireActivityModel.fromJson(Map<String, dynamic> json) =>
      _$MyHireActivityModelFromJson(json);

  /// Converts MyHireActivityModel to JSON
  Map<String, dynamic> toJson() => _$MyHireActivityModelToJson(this);

  /// Creates a MyHireActivityModel from a TalentEntity and provider information
  ///
  /// This factory is used when fetching talents from Firestore where the user
  /// is in the hirers array.
  factory MyHireActivityModel.fromTalentEntity(
    TalentEntity talentEntity,
    String currentUserId,
    String providerName,
  ) {
    return MyHireActivityModel(
      id: talentEntity.id,
      userId: currentUserId,
      timestamp: talentEntity.createdAt,
      talent: TalentModel.fromEntity(talentEntity),
      providerUserId: talentEntity.userId,
      providerName: providerName,
    );
  }
}
