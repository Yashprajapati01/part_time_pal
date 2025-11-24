import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

/// Service for secure local storage operations
@lazySingleton
class SecureStorageService {
  final FlutterSecureStorage _storage;

  SecureStorageService(this._storage);

  /// Saves PIN attempts count for a user
  Future<void> savePinAttempts(String userId, int attempts) async {
    await _storage.write(
      key: 'pin_attempts_$userId',
      value: attempts.toString(),
    );
  }

  /// Gets PIN attempts count for a user
  Future<int> getPinAttempts(String userId) async {
    final attemptsStr = await _storage.read(key: 'pin_attempts_$userId');
    return int.tryParse(attemptsStr ?? '0') ?? 0;
  }

  /// Locks PIN until a specific time
  Future<void> lockPinUntil(String userId, DateTime lockUntil) async {
    await _storage.write(
      key: 'pin_lock_until_$userId',
      value: lockUntil.toIso8601String(),
    );
  }

  /// Checks if PIN is currently locked
  Future<bool> isPinLocked(String userId) async {
    final lockUntilStr = await _storage.read(key: 'pin_lock_until_$userId');
    if (lockUntilStr == null) return false;

    final lockUntil = DateTime.tryParse(lockUntilStr);
    if (lockUntil == null) return false;

    return DateTime.now().isBefore(lockUntil);
  }

  /// Gets the time until PIN is unlocked
  Future<DateTime?> getPinLockUntil(String userId) async {
    final lockUntilStr = await _storage.read(key: 'pin_lock_until_$userId');
    if (lockUntilStr == null) return null;

    return DateTime.tryParse(lockUntilStr);
  }

  /// Clears PIN lock for a user
  Future<void> clearPinLock(String userId) async {
    await _storage.delete(key: 'pin_lock_until_$userId');
    await _storage.delete(key: 'pin_attempts_$userId');
  }
}
