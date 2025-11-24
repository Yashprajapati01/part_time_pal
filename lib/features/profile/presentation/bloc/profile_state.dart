import 'package:equatable/equatable.dart';
import 'package:part_time_pal_2/features/profile/domain/entities/profile_entity.dart';

abstract class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => [];
}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final ProfileEntity profile;

  const ProfileLoaded(this.profile);

  @override
  List<Object> get props => [profile];
}

class ProfileSaving extends ProfileState {
  final ProfileEntity profile;

  const ProfileSaving(this.profile);

  @override
  List<Object> get props => [profile];
}

class ProfileSaved extends ProfileState {
  final ProfileEntity profile;

  const ProfileSaved(this.profile);

  @override
  List<Object> get props => [profile];
}

class ProfileFailure extends ProfileState {
  final String message;

  const ProfileFailure(this.message);

  @override
  List<Object> get props => [message];
}

