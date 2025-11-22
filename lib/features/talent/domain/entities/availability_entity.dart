import 'package:equatable/equatable.dart';

/// Domain entity representing service availability schedule.
///
/// This is a value object that encapsulates when a talent provider
/// is available to offer their services.
class AvailabilityEntity extends Equatable {
  /// Availability during weekdays (Monday-Friday)
  final String weekdays;

  /// Availability during weekends (Saturday-Sunday)
  final String weekends;

  const AvailabilityEntity({required this.weekdays, required this.weekends});

  @override
  List<Object?> get props => [weekdays, weekends];
}
