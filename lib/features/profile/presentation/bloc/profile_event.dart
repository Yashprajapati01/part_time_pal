import 'package:equatable/equatable.dart';
import 'package:part_time_pal_2/features/profile/domain/entities/profile_entity.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

class LoadProfileRequested extends ProfileEvent {
  final String userId;

  const LoadProfileRequested(this.userId);

  @override
  List<Object> get props => [userId];
}

class UpdateProfileRequested extends ProfileEvent {
  final String userId;
  final ProfileEntity profile;

  const UpdateProfileRequested(this.userId, this.profile);

  @override
  List<Object> get props => [userId, profile];
}

class UploadPortfolioImageRequested extends ProfileEvent {
  final String userId;
  final String filePath;

  const UploadPortfolioImageRequested(this.userId, this.filePath);

  @override
  List<Object> get props => [userId, filePath];
}

class ToggleRoleRequested extends ProfileEvent {
  final String userId;
  final bool isProvider;
  final bool isTalent;

  const ToggleRoleRequested(this.userId, this.isProvider, this.isTalent);

  @override
  List<Object> get props => [userId, isProvider, isTalent];
}

