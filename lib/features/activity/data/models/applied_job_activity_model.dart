import 'package:json_annotation/json_annotation.dart';
import 'package:part_time_pal_2/features/activity/domain/entities/applied_job_activity.dart';
import 'package:part_time_pal_2/features/jobs/data/models/job_model.dart';
import 'package:part_time_pal_2/features/jobs/domain/entities/job_entity.dart';

part 'applied_job_activity_model.g.dart';

/// Data model for AppliedJobActivity with JSON serialization support.
///
/// This model represents a job that the user has applied to, including
/// the job details and the poster's user ID.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class AppliedJobActivityModel extends AppliedJobActivity {
  @override
  final JobModel job;

  const AppliedJobActivityModel({
    required String id,
    required String userId,
    required DateTime timestamp,
    required this.job,
    required String posterUserId,
    required String posterName,
  }) : super(
         id: id,
         userId: userId,
         timestamp: timestamp,
         job: job,
         posterUserId: posterUserId,
         posterName: posterName,
       );

  /// Creates an AppliedJobActivityModel from an AppliedJobActivity entity
  factory AppliedJobActivityModel.fromEntity(AppliedJobActivity entity) {
    return AppliedJobActivityModel(
      id: entity.id,
      userId: entity.userId,
      timestamp: entity.timestamp,
      job: JobModel.fromEntity(entity.job),
      posterUserId: entity.posterUserId,
      posterName: entity.posterName,
    );
  }

  /// Creates an AppliedJobActivityModel from JSON
  factory AppliedJobActivityModel.fromJson(Map<String, dynamic> json) =>
      _$AppliedJobActivityModelFromJson(json);

  /// Converts AppliedJobActivityModel to JSON
  Map<String, dynamic> toJson() => _$AppliedJobActivityModelToJson(this);

  /// Creates an AppliedJobActivityModel from a JobEntity
  ///
  /// This factory is used when fetching jobs from Firestore where the user
  /// is in the applicants array. The activity ID is the job ID, and the
  /// timestamp is the job's creation date.
  factory AppliedJobActivityModel.fromJobEntity(
    JobEntity jobEntity,
    String currentUserId,
    String posterName,
  ) {
    return AppliedJobActivityModel(
      id: jobEntity.id,
      userId: currentUserId,
      timestamp: jobEntity.createdAt,
      job: JobModel.fromEntity(jobEntity),
      posterUserId: jobEntity.postedBy,
      posterName: posterName,
    );
  }
}
