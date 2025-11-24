import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/profile/domain/repositories/profile_repository.dart';

@injectable
class UploadPortfolioImageUseCase {
  final ProfileRepository repository;

  UploadPortfolioImageUseCase(this.repository);

  Future<Either<Failure, String>> call(String userId, String filePath) {
    return repository.uploadPortfolioImage(userId, filePath);
  }
}

