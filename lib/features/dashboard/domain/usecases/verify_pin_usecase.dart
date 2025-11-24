import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/core/services/secure_storage_service.dart';
import 'package:part_time_pal_2/features/dashboard/domain/repositories/dashboard_repository.dart';

/// Use case for verifying user PIN with attempt tracking and lockout
@injectable
class VerifyPinUseCase {
  final DashboardRepository _repository;
  final SecureStorageService _secureStorage;

  VerifyPinUseCase(this._repository, this._secureStorage);

  Future<Either<Failure, bool>> call(String userId, String pin) async {
    // Check if PIN is locked
    final isLocked = await _secureStorage.isPinLocked(userId);
    if (isLocked) {
      final lockUntil = await _secureStorage.getPinLockUntil(userId);
      return Left(
        PinLockedFailure(
          'PIN is locked until ${lockUntil?.toLocal().toString() ?? "unknown time"}',
        ),
      );
    }

    final result = await _repository.verifyPin(userId, pin);

    return result.fold((failure) => Left(failure), (isValid) async {
      if (isValid) {
        // Clear attempts on successful verification
        await _secureStorage.savePinAttempts(userId, 0);
        await _secureStorage.clearPinLock(userId);
        return const Right(true);
      } else {
        // Increment failed attempts
        final attempts = await _secureStorage.getPinAttempts(userId);
        await _secureStorage.savePinAttempts(userId, attempts + 1);

        // Lock after 3 failed attempts
        if (attempts + 1 >= 3) {
          final lockUntil = DateTime.now().add(const Duration(minutes: 5));
          await _secureStorage.lockPinUntil(userId, lockUntil);
          return Left(
            PinLockedFailure(
              'Too many failed attempts. PIN locked for 5 minutes.',
            ),
          );
        }

        return const Right(false);
      }
    });
  }
}

/// Failure for PIN lockout
class PinLockedFailure extends ServerFailure {
  const PinLockedFailure(super.message);
}
