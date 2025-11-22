import 'package:equatable/equatable.dart';

/// Domain entity representing service pricing boundaries.
///
/// This is a value object that encapsulates the minimum and maximum
/// cost for a service offering, with validation to ensure min <= max.
class PriceRangeEntity extends Equatable {
  /// Minimum price for the service
  final double min;

  /// Maximum price for the service
  final double max;

  const PriceRangeEntity({required this.min, required this.max})
    : assert(min >= 0, 'Minimum price must be non-negative'),
      assert(
        max >= min,
        'Maximum price must be greater than or equal to minimum price',
      );

  @override
  List<Object?> get props => [min, max];
}
