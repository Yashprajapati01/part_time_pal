import 'package:json_annotation/json_annotation.dart';
import 'package:part_time_pal_2/features/activity/domain/entities/hirer_activity.dart';
import 'package:part_time_pal_2/features/talent/data/models/talent_model.dart';
import 'package:part_time_pal_2/features/talent/domain/entities/talent_entity.dart';

part 'hirer_activity_model.g.dart';

/// Data model for HirerActivity with JSON serialization support.
///
/// This model represents a user who wants to hire the current user's talent,
/// including the talent details, hirer's user ID, and hirer's name.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class HirerActivityModel extends HirerActivity {
  @override
  final TalentModel talent;

  const HirerActivityModel({
    required String id,
    required String userId,
    required DateTime timestamp,
    required this.talent,
    required String hirerUserId,
    required String hirerName,
  }) : super(
         id: id,
         userId: userId,
         timestamp: timestamp,
         talent: talent,
         hirerUserId: hirerUserId,
         hirerName: hirerName,
       );

  /// Creates a HirerActivityModel from a HirerActivity entity
  factory HirerActivityModel.fromEntity(HirerActivity entity) {
    return HirerActivityModel(
      id: entity.id,
      userId: entity.userId,
      timestamp: entity.timestamp,
      talent: TalentModel.fromEntity(entity.talent),
      hirerUserId: entity.hirerUserId,
      hirerName: entity.hirerName,
    );
  }

  /// Creates a HirerActivityModel from JSON
  factory HirerActivityModel.fromJson(Map<String, dynamic> json) =>
      _$HirerActivityModelFromJson(json);

  /// Converts HirerActivityModel to JSON
  Map<String, dynamic> toJson() => _$HirerActivityModelToJson(this);

  /// Creates a HirerActivityModel from a TalentEntity and hirer information
  ///
  /// This factory is used when fetching talents from Firestore where the user
  /// owns the talent and other users are in the hirers array.
  factory HirerActivityModel.fromTalentEntity(
    TalentEntity talentEntity,
    String hirerUserId,
    String hirerName,
  ) {
    return HirerActivityModel(
      id: '${talentEntity.id}_$hirerUserId',
      userId: talentEntity.userId,
      timestamp: talentEntity.createdAt,
      talent: TalentModel.fromEntity(talentEntity),
      hirerUserId: hirerUserId,
      hirerName: hirerName,
    );
  }
}
