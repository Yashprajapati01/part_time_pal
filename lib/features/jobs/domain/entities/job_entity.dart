import 'package:equatable/equatable.dart';
import 'package:part_time_pal_2/features/location/domain/entities/location_entity.dart';

/// Domain entity representing a job posting for part-time opportunities.
///
/// This is the core domain model that aggregates all information about
/// a job posting including location, budget, schedule, and applicant tracking.
class JobEntity extends Equatable {
  /// Unique identifier for the job posting
  final String id;

  /// User ID of the job poster (Firebase Auth UID)
  final String postedBy;

  /// Job title (max 100 characters)
  final String title;

  /// Detailed job description (max 1000 characters)
  final String description;

  /// Payment amount in dollars
  final double budget;

  /// Whether the budget is negotiable
  final bool negotiable;

  /// Work schedule as free text
  final String schedule;

  /// Job category from predefined list
  final String category;

  /// Geographic location of the job
  final LocationEntity location;

  /// List of user IDs who have applied to this job
  final List<String> applicants;

  /// Current job status: "open", "hired", or "closed"
  final String status;

  /// Timestamp when the job was created
  final DateTime createdAt;

  /// Timestamp of last modification
  final DateTime updatedAt;

  const JobEntity({
    required this.id,
    required this.postedBy,
    required this.title,
    required this.description,
    required this.budget,
    required this.negotiable,
    required this.schedule,
    required this.category,
    required this.location,
    required this.applicants,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    postedBy,
    title,
    description,
    budget,
    negotiable,
    schedule,
    category,
    location,
    applicants,
    status,
    createdAt,
    updatedAt,
  ];
}
