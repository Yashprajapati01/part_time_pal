import 'package:equatable/equatable.dart';

/// Domain entity representing user verification status.
class UserVerifiedEntity extends Equatable {
  final bool idVerified;
  final List<String> docs;
  final DateTime? verifiedAt;

  const UserVerifiedEntity({
    this.idVerified = false,
    this.docs = const [],
    this.verifiedAt,
  });

  @override
  List<Object?> get props => [idVerified, docs, verifiedAt];

  UserVerifiedEntity copyWith({
    bool? idVerified,
    List<String>? docs,
    DateTime? verifiedAt,
  }) {
    return UserVerifiedEntity(
      idVerified: idVerified ?? this.idVerified,
      docs: docs ?? this.docs,
      verifiedAt: verifiedAt ?? this.verifiedAt,
    );
  }
}

