import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/auth/domain/entities/user_entity.dart';
import 'package:part_time_pal_2/features/auth/domain/repositories/auth_repository.dart';
import 'package:part_time_pal_2/features/auth/domain/usecases/sign_in_usecase.dart';

import 'sign_in_usecase_test.mocks.dart';

@GenerateMocks([AuthRepository])
void main() {
  late SignInUseCase useCase;
  late MockAuthRepository mockRepository;

  setUp(() {
    mockRepository = MockAuthRepository();
    useCase = SignInUseCase(mockRepository);
  });

  const testEmail = 'test@example.com';
  const testPassword = 'password123';
  final testUser = UserEntity(
    id: '123',
    email: testEmail,
    createdAt: DateTime(2024, 1, 1),
  );

  group('SignInUseCase', () {
    test(
      'should return ValidationFailure when email format is invalid',
      () async {
        // Arrange
        const invalidEmail = 'invalid-email';

        // Act
        final result = await useCase(invalidEmail, testPassword);

        // Assert
        expect(result, const Left(ValidationFailure('Invalid email format')));
        verifyNever(mockRepository.signIn(any, any));
      },
    );

    test('should call repository.signIn when email is valid', () async {
      // Arrange
      when(
        mockRepository.signIn(any, any),
      ).thenAnswer((_) async => Right(testUser));

      // Act
      final result = await useCase(testEmail, testPassword);

      // Assert
      expect(result, Right(testUser));
      verify(mockRepository.signIn(testEmail, testPassword)).called(1);
    });

    test('should return failure when repository fails', () async {
      // Arrange
      const failure = AuthFailure('Invalid credentials');
      when(
        mockRepository.signIn(any, any),
      ).thenAnswer((_) async => const Left(failure));

      // Act
      final result = await useCase(testEmail, testPassword);

      // Assert
      expect(result, const Left(failure));
      verify(mockRepository.signIn(testEmail, testPassword)).called(1);
    });
  });
}
