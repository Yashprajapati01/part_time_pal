import 'package:injectable/injectable.dart';
import 'package:local_auth/local_auth.dart';

/// Service for handling biometric authentication
@lazySingleton
class BiometricAuthService {
  final LocalAuthentication _localAuth;

  BiometricAuthService(this._localAuth);

  /// Check if device supports biometric authentication
  Future<bool> canCheckBiometrics() async {
    try {
      return await _localAuth.canCheckBiometrics;
    } catch (e) {
      return false;
    }
  }

  /// Check if device is enrolled with biometrics
  Future<bool> isDeviceSupported() async {
    try {
      return await _localAuth.isDeviceSupported();
    } catch (e) {
      return false;
    }
  }

  /// Get available biometric types
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } catch (e) {
      return [];
    }
  }

  /// Authenticate using device biometrics
  Future<bool> authenticate({
    required String reason,
    bool useErrorDialogs = true,
    bool stickyAuth = true,
  }) async {
    try {
      print('DEBUG BiometricService: Calling authenticate...');
      final result = await _localAuth.authenticate(
        localizedReason: reason,
        options: AuthenticationOptions(
          useErrorDialogs: useErrorDialogs,
          stickyAuth: stickyAuth,
          biometricOnly: false, // Allow PIN/Pattern as fallback
        ),
      );
      print('DEBUG BiometricService: Result = $result');
      return result;
    } catch (e) {
      print('DEBUG BiometricService: Exception = $e');
      // User cancelled or authentication failed
      rethrow; // Rethrow to see the actual error
    }
  }

  /// Check if biometric authentication is available
  Future<bool> isBiometricAvailable() async {
    try {
      // Simply check if device is supported - this covers all auth types
      final isSupported = await _localAuth.isDeviceSupported();
      return isSupported;
    } catch (e) {
      // If there's an error, assume device has some form of auth
      return true;
    }
  }

  /// Get a user-friendly description of available authentication methods
  Future<String> getAuthenticationMethodDescription() async {
    final biometrics = await getAvailableBiometrics();

    if (biometrics.isEmpty) {
      return 'No authentication method available';
    }

    final methods = <String>[];
    if (biometrics.contains(BiometricType.face)) {
      methods.add('Face');
    }
    if (biometrics.contains(BiometricType.fingerprint)) {
      methods.add('Fingerprint');
    }
    if (biometrics.contains(BiometricType.iris)) {
      methods.add('Iris');
    }
    if (biometrics.contains(BiometricType.strong) ||
        biometrics.contains(BiometricType.weak)) {
      methods.add('Device Lock');
    }

    return methods.isEmpty ? 'Device Lock' : methods.join(', ');
  }
}
