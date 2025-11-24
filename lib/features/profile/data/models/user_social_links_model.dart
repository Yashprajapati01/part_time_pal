import 'package:json_annotation/json_annotation.dart';
import 'package:part_time_pal_2/features/profile/domain/entities/user_social_links_entity.dart';

part 'user_social_links_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class UserSocialLinksModel extends UserSocialLinksEntity {
  const UserSocialLinksModel({
    super.instagram,
    super.youtube,
    super.linkedin,
  });

  factory UserSocialLinksModel.fromJson(Map<String, dynamic> json) =>
      _$UserSocialLinksModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserSocialLinksModelToJson(this);

  factory UserSocialLinksModel.fromFirestore(Map<String, dynamic>? data) {
    if (data == null) {
      return const UserSocialLinksModel();
    }
    return UserSocialLinksModel(
      instagram: data['instagram'] as String?,
      youtube: data['youtube'] as String?,
      linkedin: data['linkedin'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      if (instagram != null) 'instagram': instagram,
      if (youtube != null) 'youtube': youtube,
      if (linkedin != null) 'linkedin': linkedin,
    };
  }
}

