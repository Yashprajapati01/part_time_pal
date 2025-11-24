import 'package:equatable/equatable.dart';

/// Domain entity representing user rating information.
class UserRatingEntity extends Equatable {
  final double average;
  final int total;

  const UserRatingEntity({
    this.average = 0.0,
    this.total = 0,
  });

  @override
  List<Object> get props => [average, total];

  UserRatingEntity copyWith({
    double? average,
    int? total,
  }) {
    return UserRatingEntity(
      average: average ?? this.average,
      total: total ?? this.total,
    );
  }
}

