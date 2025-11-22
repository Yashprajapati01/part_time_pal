import 'package:part_time_pal_2/features/activity/domain/entities/activity_entity.dart';
import 'package:part_time_pal_2/features/talent/domain/entities/talent_entity.dart';

/// Domain entity representing a user who wants to hire the current user's talent.
///
/// This activity type is used in the "Hirers" tab to show service providers
/// who has expressed interest in hiring them, allowing them to respond to
/// potential clients and manage hiring requests.
class HirerActivity extends ActivityEntity {
  /// The talent entity that the hirer is interested in
  final TalentEntity talent;

  /// User ID of the person who wants to hire this talent
  final String hirerUserId;

  /// Display name of the hirer (fetched from users collection)
  final String hirerName;

  const HirerActivity({
    required super.id,
    required super.userId,
    required super.timestamp,
    required this.talent,
    required this.hirerUserId,
    required this.hirerName,
  }) : super(type: ActivityType.hirer);

  @override
  List<Object?> get props => [...super.props, talent, hirerUserId, hirerName];
}
