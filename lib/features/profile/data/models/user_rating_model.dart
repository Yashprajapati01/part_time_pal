import 'package:json_annotation/json_annotation.dart';
import 'package:part_time_pal_2/features/profile/domain/entities/user_rating_entity.dart';

part 'user_rating_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class UserRatingModel extends UserRatingEntity {
  const UserRatingModel({
    super.average = 0.0,
    super.total = 0,
  });

  factory UserRatingModel.fromJson(Map<String, dynamic> json) =>
      _$UserRatingModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserRatingModelToJson(this);

  factory UserRatingModel.fromFirestore(Map<String, dynamic>? data) {
    if (data == null) {
      return const UserRatingModel();
    }
    return UserRatingModel(
      average: (data['average'] as num?)?.toDouble() ?? 0.0,
      total: (data['total'] as int?) ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'average': average,
      'total': total,
    };
  }
}

