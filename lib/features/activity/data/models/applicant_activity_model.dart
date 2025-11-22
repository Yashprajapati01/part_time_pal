import 'package:json_annotation/json_annotation.dart';
import 'package:part_time_pal_2/features/activity/domain/entities/applicant_activity.dart';
import 'package:part_time_pal_2/features/jobs/data/models/job_model.dart';
import 'package:part_time_pal_2/features/jobs/domain/entities/job_entity.dart';

part 'applicant_activity_model.g.dart';

/// Data model for ApplicantInfo with JSON serialization support.
@JsonSerializable(fieldRename: FieldRename.snake)
class ApplicantInfoModel extends ApplicantInfo {
  const ApplicantInfoModel({
    required String userId,
    required String name,
    required DateTime appliedAt,
  }) : super(userId: userId, name: name, appliedAt: appliedAt);

  /// Creates an ApplicantInfoModel from JSON
  factory ApplicantInfoModel.fromJson(Map<String, dynamic> json) =>
      _$ApplicantInfoModelFromJson(json);

  /// Converts ApplicantInfoModel to JSON
  Map<String, dynamic> toJson() => _$ApplicantInfoModelToJson(this);
}

/// Data model for ApplicantActivity with JSON serialization support.
///
/// This model represents a job posted by the user along with the list
/// of applicants who have applied to it.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ApplicantActivityModel extends ApplicantActivity {
  @override
  final JobModel job;

  @override
  final List<ApplicantInfoModel> applicants;

  const ApplicantActivityModel({
    required String id,
    required String userId,
    required DateTime timestamp,
    required this.job,
    required this.applicants,
  }) : super(
         id: id,
         userId: userId,
         timestamp: timestamp,
         job: job,
         applicants: applicants,
       );

  /// Creates an ApplicantActivityModel from an ApplicantActivity entity
  factory ApplicantActivityModel.fromEntity(ApplicantActivity entity) {
    return ApplicantActivityModel(
      id: entity.id,
      userId: entity.userId,
      timestamp: entity.timestamp,
      job: JobModel.fromEntity(entity.job),
      applicants: entity.applicants
          .map(
            (info) => ApplicantInfoModel(
              userId: info.userId,
              name: info.name,
              appliedAt: info.appliedAt,
            ),
          )
          .toList(),
    );
  }

  /// Creates an ApplicantActivityModel from JSON
  factory ApplicantActivityModel.fromJson(Map<String, dynamic> json) =>
      _$ApplicantActivityModelFromJson(json);

  /// Converts ApplicantActivityModel to JSON
  Map<String, dynamic> toJson() => _$ApplicantActivityModelToJson(this);

  /// Creates an ApplicantActivityModel from a JobEntity and applicant information
  ///
  /// This factory is used when fetching jobs from Firestore that the user posted.
  factory ApplicantActivityModel.fromJobEntity(
    JobEntity jobEntity,
    List<ApplicantInfoModel> applicantInfoList,
  ) {
    return ApplicantActivityModel(
      id: jobEntity.id,
      userId: jobEntity.postedBy,
      timestamp: jobEntity.createdAt,
      job: JobModel.fromEntity(jobEntity),
      applicants: applicantInfoList,
    );
  }
}
