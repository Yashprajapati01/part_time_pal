import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:local_auth/local_auth.dart';

/// Core dependency injection module
@module
abstract class CoreModule {
  @lazySingleton
  FlutterSecureStorage provideSecureStorage() => const FlutterSecureStorage();

  @lazySingleton
  LocalAuthentication provideLocalAuthentication() => LocalAuthentication();
}
