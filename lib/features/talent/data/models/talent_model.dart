import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:part_time_pal_2/features/location/data/models/location_model.dart';
import 'package:part_time_pal_2/features/talent/data/models/availability_model.dart';
import 'package:part_time_pal_2/features/talent/data/models/price_range_model.dart';
import 'package:part_time_pal_2/features/talent/domain/entities/talent_entity.dart';

part 'talent_model.g.dart';

/// Data model for TalentEntity with JSON serialization support.
///
/// This extends the domain entity and adds serialization capabilities
/// for Firestore and JSON operations. Uses snake_case for Firestore fields
/// and explicitToJson for nested objects.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class TalentModel extends TalentEntity {
  @override
  final AvailabilityModel availability;

  @override
  final PriceRangeModel priceRange;

  @override
  final LocationModel location;

  const TalentModel({
    required String id,
    required String userId,
    required String category,
    required String subCategory,
    required String description,
    required this.availability,
    required this.priceRange,
    required this.location,
    required List<String> mediaUrls,
    List<String> hirers = const [],
    required String status,
    required DateTime createdAt,
  }) : super(
         id: id,
         userId: userId,
         category: category,
         subCategory: subCategory,
         description: description,
         availability: availability,
         priceRange: priceRange,
         location: location,
         mediaUrls: mediaUrls,
         hirers: hirers,
         status: status,
         createdAt: createdAt,
       );

  /// Creates a TalentModel from a TalentEntity
  factory TalentModel.fromEntity(TalentEntity entity) {
    return TalentModel(
      id: entity.id,
      userId: entity.userId,
      category: entity.category,
      subCategory: entity.subCategory,
      description: entity.description,
      availability: AvailabilityModel.fromEntity(entity.availability),
      priceRange: PriceRangeModel.fromEntity(entity.priceRange),
      location: LocationModel.fromEntity(entity.location),
      mediaUrls: entity.mediaUrls,
      hirers: entity.hirers,
      status: entity.status,
      createdAt: entity.createdAt,
    );
  }

  /// Creates a TalentModel from JSON
  factory TalentModel.fromJson(Map<String, dynamic> json) =>
      _$TalentModelFromJson(json);

  /// Converts TalentModel to JSON
  Map<String, dynamic> toJson() => _$TalentModelToJson(this);

  /// Creates a TalentModel from Firestore document
  factory TalentModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return TalentModel(
      id: doc.id,
      userId: data['user_id'] as String,
      category: data['category'] as String,
      subCategory: data['sub_category'] as String,
      description: data['description'] as String,
      availability: AvailabilityModel.fromJson(
        data['availability'] as Map<String, dynamic>,
      ),
      priceRange: PriceRangeModel.fromJson(
        data['price_range'] as Map<String, dynamic>,
      ),
      location: LocationModel.fromJson(
        data['location'] as Map<String, dynamic>,
      ),
      mediaUrls: List<String>.from(data['media_urls'] as List),
      hirers: List<String>.from(data['hirers'] as List? ?? []),
      status: data['status'] as String,
      createdAt: (data['created_at'] as Timestamp).toDate(),
    );
  }

  /// Converts TalentModel to Firestore document data
  Map<String, dynamic> toFirestore() {
    return {
      'user_id': userId,
      'category': category,
      'sub_category': subCategory,
      'description': description,
      'availability': availability.toJson(),
      'price_range': priceRange.toJson(),
      'location': location.toJson(),
      'media_urls': mediaUrls,
      'hirers': hirers,
      'status': status,
      'created_at': Timestamp.fromDate(createdAt),
    };
  }
}
