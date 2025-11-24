import 'package:equatable/equatable.dart';

/// Domain entity representing user roles (provider and/or talent).
class UserRolesEntity extends Equatable {
  final bool isProvider;
  final bool isTalent;

  const UserRolesEntity({
    this.isProvider = false,
    this.isTalent = false,
  });

  @override
  List<Object> get props => [isProvider, isTalent];

  UserRolesEntity copyWith({
    bool? isProvider,
    bool? isTalent,
  }) {
    return UserRolesEntity(
      isProvider: isProvider ?? this.isProvider,
      isTalent: isTalent ?? this.isTalent,
    );
  }
}

