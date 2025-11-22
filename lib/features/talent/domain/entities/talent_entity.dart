import 'package:equatable/equatable.dart';
import 'package:part_time_pal_2/features/location/domain/entities/location_entity.dart';
import 'package:part_time_pal_2/features/talent/domain/entities/availability_entity.dart';
import 'package:part_time_pal_2/features/talent/domain/entities/price_range_entity.dart';

/// Domain entity representing a talent profile for part-time services.
///
/// This is the core domain model that aggregates all information about
/// a service offering including location, availability, and pricing.
class TalentEntity extends Equatable {
  /// Unique identifier for the talent profile
  final String id;

  /// User ID of the talent provider (Firebase Auth UID)
  final String userId;

  /// Main category of the service (e.g., "Home Services")
  final String category;

  /// Sub-category of the service (e.g., "Plumbing")
  final String subCategory;

  /// Detailed description of the service offering
  final String description;

  /// Availability schedule for the service
  final AvailabilityEntity availability;

  /// Price range for the service
  final PriceRangeEntity priceRange;

  /// Geographic location of the service provider
  final LocationEntity location;

  /// List of media URLs (images, videos) showcasing the service
  final List<String> mediaUrls;

  /// List of user IDs who have contacted/hired this talent
  final List<String> hirers;

  /// Status of the talent profile ("active" or "inactive")
  final String status;

  /// Timestamp when the talent profile was created
  final DateTime createdAt;

  const TalentEntity({
    required this.id,
    required this.userId,
    required this.category,
    required this.subCategory,
    required this.description,
    required this.availability,
    required this.priceRange,
    required this.location,
    required this.mediaUrls,
    this.hirers = const [],
    required this.status,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
    id,
    userId,
    category,
    subCategory,
    description,
    availability,
    priceRange,
    location,
    mediaUrls,
    hirers,
    status,
    createdAt,
  ];
}
