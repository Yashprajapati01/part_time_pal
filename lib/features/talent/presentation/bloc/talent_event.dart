import 'package:equatable/equatable.dart';
import 'package:part_time_pal_2/features/location/domain/entities/location_entity.dart';
import 'package:part_time_pal_2/features/talent/domain/entities/talent_entity.dart';

/// Base class for all talent-related events
sealed class TalentEvent extends Equatable {
  const TalentEvent();

  @override
  List<Object?> get props => [];
}

/// Event to request adding a new talent profile
class AddTalentRequested extends TalentEvent {
  final TalentEntity talent;

  const AddTalentRequested(this.talent);

  @override
  List<Object?> get props => [talent];
}

/// Event to request updating an existing talent profile
class UpdateTalentRequested extends TalentEvent {
  final TalentEntity talent;

  const UpdateTalentRequested(this.talent);

  @override
  List<Object?> get props => [talent];
}

/// Event to request loading nearby talents within a radius
class LoadNearbyTalentsRequested extends TalentEvent {
  final LocationEntity userLocation;
  final double radiusKm;

  const LoadNearbyTalentsRequested({
    required this.userLocation,
    this.radiusKm = 10.0,
  });

  @override
  List<Object?> get props => [userLocation, radiusKm];
}

/// Event to request loading all talents for a specific user
class LoadUserTalentsRequested extends TalentEvent {
  final String userId;

  const LoadUserTalentsRequested(this.userId);

  @override
  List<Object?> get props => [userId];
}

/// Event to request toggling a talent's status (active/inactive)
class ToggleTalentStatusRequested extends TalentEvent {
  final String talentId;
  final String newStatus;

  const ToggleTalentStatusRequested({
    required this.talentId,
    required this.newStatus,
  });

  @override
  List<Object?> get props => [talentId, newStatus];
}

/// Event to request loading details of a specific talent
class LoadTalentDetailsRequested extends TalentEvent {
  final String talentId;

  const LoadTalentDetailsRequested(this.talentId);

  @override
  List<Object?> get props => [talentId];
}

/// Event to request deleting a talent profile
class DeleteTalentRequested extends TalentEvent {
  final String talentId;
  final String userId;

  const DeleteTalentRequested({required this.talentId, required this.userId});

  @override
  List<Object?> get props => [talentId, userId];
}

/// Event to request hiring/contacting a talent
class HireTalentRequested extends TalentEvent {
  final String talentId;
  final String userId;

  const HireTalentRequested({required this.talentId, required this.userId});

  @override
  List<Object?> get props => [talentId, userId];
}
