import 'package:json_annotation/json_annotation.dart';
import 'package:part_time_pal_2/features/profile/domain/entities/user_roles_entity.dart';

part 'user_roles_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class UserRolesModel extends UserRolesEntity {
  const UserRolesModel({
    super.isProvider = false,
    super.isTalent = false,
  });

  factory UserRolesModel.fromJson(Map<String, dynamic> json) =>
      _$UserRolesModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserRolesModelToJson(this);

  factory UserRolesModel.fromFirestore(Map<String, dynamic>? data) {
    if (data == null) {
      return const UserRolesModel();
    }
    return UserRolesModel(
      isProvider: data['isProvider'] as bool? ?? false,
      isTalent: data['isTalent'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'isProvider': isProvider,
      'isTalent': isTalent,
    };
  }
}

