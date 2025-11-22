import 'package:equatable/equatable.dart';
import 'package:part_time_pal_2/features/talent/domain/entities/talent_entity.dart';

/// Base class for all talent-related states
sealed class TalentState extends Equatable {
  const TalentState();

  @override
  List<Object?> get props => [];
}

/// Initial state before any talent operations
class TalentInitial extends TalentState {
  const TalentInitial();
}

/// State when a talent operation is in progress
class TalentLoading extends TalentState {
  const TalentLoading();
}

/// State when a talent has been successfully added
class TalentAdded extends TalentState {
  final TalentEntity talent;

  const TalentAdded(this.talent);

  @override
  List<Object?> get props => [talent];
}

/// State when a talent has been successfully updated
class TalentUpdated extends TalentState {
  final TalentEntity talent;

  const TalentUpdated(this.talent);

  @override
  List<Object?> get props => [talent];
}

/// State when talents have been successfully loaded
class TalentsLoaded extends TalentState {
  final List<TalentEntity> talents;

  const TalentsLoaded(this.talents);

  @override
  List<Object?> get props => [talents];
}

/// State when a talent operation has failed
class TalentFailure extends TalentState {
  final String message;

  const TalentFailure(this.message);

  @override
  List<Object?> get props => [message];
}

/// State when talent details have been successfully loaded
class TalentDetailsLoaded extends TalentState {
  final TalentEntity talent;

  const TalentDetailsLoaded(this.talent);

  @override
  List<Object?> get props => [talent];
}

/// State when a talent has been successfully deleted
class TalentDeleted extends TalentState {
  const TalentDeleted();
}

/// State when a user has successfully hired/contacted a talent
class TalentHired extends TalentState {
  const TalentHired();
}
