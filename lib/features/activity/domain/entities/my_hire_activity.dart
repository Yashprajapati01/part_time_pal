import 'package:part_time_pal_2/features/activity/domain/entities/activity_entity.dart';
import 'package:part_time_pal_2/features/talent/domain/entities/talent_entity.dart';

/// Domain entity representing a talent that the current user has hired.
///
/// This activity type is used in the "My Hires" tab to show users
/// all the talents they have hired, allowing them to manage their hired
/// service providers and maintain communication.
class MyHireActivity extends ActivityEntity {
  /// The talent entity that the user has hired
  final TalentEntity talent;

  /// User ID of the talent provider
  final String providerUserId;

  /// Display name of the talent provider (fetched from users collection)
  final String providerName;

  const MyHireActivity({
    required super.id,
    required super.userId,
    required super.timestamp,
    required this.talent,
    required this.providerUserId,
    required this.providerName,
  }) : super(type: ActivityType.myHire);

  @override
  List<Object?> get props => [
    ...super.props,
    talent,
    providerUserId,
    providerName,
  ];
}
