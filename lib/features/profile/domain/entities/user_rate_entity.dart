import 'package:equatable/equatable.dart';

/// Domain entity representing user rate/pricing information.
class UserRateEntity extends Equatable {
  final double? min;
  final double? max;
  final String currency;

  const UserRateEntity({
    this.min,
    this.max,
    this.currency = 'INR',
  });

  @override
  List<Object?> get props => [min, max, currency];

  UserRateEntity copyWith({
    double? min,
    double? max,
    String? currency,
  }) {
    return UserRateEntity(
      min: min ?? this.min,
      max: max ?? this.max,
      currency: currency ?? this.currency,
    );
  }
}

