import 'package:equatable/equatable.dart';

/// Enum representing the different types of activities in the Activity Center
enum ActivityType { appliedJob, hirer, applicant, myHire }

/// Base abstract class for all activity entities in the Activity Center.
///
/// This entity represents a generic activity that can be one of four types:
/// applied jobs, hirers, applicants, or my hires.
abstract class ActivityEntity extends Equatable {
  /// Unique identifier for the activity
  final String id;

  /// User ID associated with this activity
  final String userId;

  /// Timestamp when the activity occurred or was created
  final DateTime timestamp;

  /// Type of activity (appliedJob, hirer, applicant, myHire)
  final ActivityType type;

  const ActivityEntity({
    required this.id,
    required this.userId,
    required this.timestamp,
    required this.type,
  });

  @override
  List<Object?> get props => [id, userId, timestamp, type];
}
