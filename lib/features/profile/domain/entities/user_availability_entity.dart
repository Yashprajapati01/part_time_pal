import 'package:equatable/equatable.dart';

/// Domain entity representing user availability schedule.
class UserAvailabilityEntity extends Equatable {
  final String? weekdays;
  final String? weekends;
  final bool calendarEnabled;

  const UserAvailabilityEntity({
    this.weekdays,
    this.weekends,
    this.calendarEnabled = false,
  });

  @override
  List<Object?> get props => [weekdays, weekends, calendarEnabled];

  UserAvailabilityEntity copyWith({
    String? weekdays,
    String? weekends,
    bool? calendarEnabled,
  }) {
    return UserAvailabilityEntity(
      weekdays: weekdays ?? this.weekdays,
      weekends: weekends ?? this.weekends,
      calendarEnabled: calendarEnabled ?? this.calendarEnabled,
    );
  }
}

