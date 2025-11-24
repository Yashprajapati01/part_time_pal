import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:part_time_pal_2/features/profile/domain/entities/user_verified_entity.dart';

part 'user_verified_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class UserVerifiedModel extends UserVerifiedEntity {
  const UserVerifiedModel({
    super.idVerified = false,
    super.docs = const [],
    super.verifiedAt,
  });

  factory UserVerifiedModel.fromJson(Map<String, dynamic> json) =>
      _$UserVerifiedModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserVerifiedModelToJson(this);

  factory UserVerifiedModel.fromFirestore(Map<String, dynamic>? data) {
    if (data == null) {
      return const UserVerifiedModel();
    }
    return UserVerifiedModel(
      idVerified: data['idVerified'] as bool? ?? false,
      docs: (data['docs'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      verifiedAt: data['verifiedAt'] != null
          ? (data['verifiedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'idVerified': idVerified,
      'docs': docs,
      if (verifiedAt != null) 'verifiedAt': Timestamp.fromDate(verifiedAt!),
    };
  }
}

