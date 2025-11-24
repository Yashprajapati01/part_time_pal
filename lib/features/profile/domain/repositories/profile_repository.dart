import 'package:dartz/dartz.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/profile/domain/entities/profile_entity.dart';

/// Repository interface for profile operations.
abstract class ProfileRepository {
  /// Gets the profile for a specific user ID.
  Future<Either<Failure, ProfileEntity>> getProfile(String userId);

  /// Updates the profile for a specific user ID.
  Future<Either<Failure, ProfileEntity>> updateProfile(
    String userId,
    ProfileEntity profile,
  );

  /// Uploads a portfolio image and returns the download URL.
  Future<Either<Failure, String>> uploadPortfolioImage(
    String userId,
    String filePath,
  );

  /// Deletes a portfolio image by URL.
  Future<Either<Failure, void>> deletePortfolioImage(
    String userId,
    String imageUrl,
  );

  /// Toggles user roles (provider/talent).
  Future<Either<Failure, ProfileEntity>> toggleRole(
    String userId,
    bool isProvider,
    bool isTalent,
  );
}

