import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:part_time_pal_2/features/jobs/domain/entities/job_entity.dart';
import 'package:part_time_pal_2/features/location/data/models/location_model.dart';

part 'job_model.g.dart';

/// Data model for JobEntity with JSON serialization support.
///
/// This extends the domain entity and adds serialization capabilities
/// for Firestore and JSON operations. Uses snake_case for Firestore fields
/// and explicitToJson for nested LocationModel.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class JobModel extends JobEntity {
  @override
  final LocationModel location;

  const JobModel({
    required String id,
    required String postedBy,
    required String title,
    required String description,
    required double budget,
    required bool negotiable,
    required String schedule,
    required String category,
    required this.location,
    required List<String> applicants,
    required String status,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super(
         id: id,
         postedBy: postedBy,
         title: title,
         description: description,
         budget: budget,
         negotiable: negotiable,
         schedule: schedule,
         category: category,
         location: location,
         applicants: applicants,
         status: status,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Creates a JobModel from a JobEntity
  factory JobModel.fromEntity(JobEntity entity) {
    return JobModel(
      id: entity.id,
      postedBy: entity.postedBy,
      title: entity.title,
      description: entity.description,
      budget: entity.budget,
      negotiable: entity.negotiable,
      schedule: entity.schedule,
      category: entity.category,
      location: LocationModel.fromEntity(entity.location),
      applicants: entity.applicants,
      status: entity.status,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  /// Creates a JobModel from JSON
  factory JobModel.fromJson(Map<String, dynamic> json) =>
      _$JobModelFromJson(json);

  /// Converts JobModel to JSON
  Map<String, dynamic> toJson() => _$JobModelToJson(this);

  /// Creates a JobModel from Firestore document
  factory JobModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return JobModel(
      id: doc.id,
      postedBy: data['posted_by'] as String,
      title: data['title'] as String,
      description: data['description'] as String,
      budget: (data['budget'] as num).toDouble(),
      negotiable: data['negotiable'] as bool,
      schedule: data['schedule'] as String,
      category: data['category'] as String,
      location: LocationModel.fromJson(
        data['location'] as Map<String, dynamic>,
      ),
      applicants: List<String>.from(data['applicants'] as List),
      status: data['status'] as String,
      createdAt: (data['created_at'] as Timestamp).toDate(),
      updatedAt: (data['updated_at'] as Timestamp).toDate(),
    );
  }

  /// Converts JobModel to Firestore document data
  Map<String, dynamic> toFirestore() {
    return {
      'posted_by': postedBy,
      'title': title,
      'description': description,
      'budget': budget,
      'negotiable': negotiable,
      'schedule': schedule,
      'category': category,
      'location': location.toJson(),
      'applicants': applicants,
      'status': status,
      'created_at': Timestamp.fromDate(createdAt),
      'updated_at': Timestamp.fromDate(updatedAt),
    };
  }

  /// Creates a copy of this JobModel with updated fields
  JobModel copyWith({
    String? id,
    String? postedBy,
    String? title,
    String? description,
    double? budget,
    bool? negotiable,
    String? schedule,
    String? category,
    LocationModel? location,
    List<String>? applicants,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return JobModel(
      id: id ?? this.id,
      postedBy: postedBy ?? this.postedBy,
      title: title ?? this.title,
      description: description ?? this.description,
      budget: budget ?? this.budget,
      negotiable: negotiable ?? this.negotiable,
      schedule: schedule ?? this.schedule,
      category: category ?? this.category,
      location: location ?? this.location,
      applicants: applicants ?? this.applicants,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
