import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/auth/domain/entities/user_entity.dart';
import 'package:part_time_pal_2/features/auth/domain/repositories/auth_repository.dart';
import 'package:part_time_pal_2/features/auth/domain/usecases/sign_up_usecase.dart';

import 'sign_up_usecase_test.mocks.dart';

@GenerateMocks([AuthRepository])
void main() {
  late SignUpUseCase useCase;
  late MockAuthRepository mockRepository;

  setUp(() {
    mockRepository = MockAuthRepository();
    useCase = SignUpUseCase(mockRepository);
  });

  const testEmail = 'test@example.com';
  const testPassword = 'password123';
  final testUser = UserEntity(
    id: '123',
    email: testEmail,
    createdAt: DateTime(2024, 1, 1),
  );

  group('SignUpUseCase', () {
    test(
      'should return ValidationFailure when email format is invalid',
      () async {
        // Arrange
        const invalidEmail = 'invalid-email';

        // Act
        final result = await useCase(invalidEmail, testPassword);

        // Assert
        expect(result, const Left(ValidationFailure('Invalid email format')));
        verifyNever(mockRepository.signUp(any, any));
      },
    );

    test(
      'should return ValidationFailure when password is too short',
      () async {
        // Arrange
        const shortPassword = '12345';

        // Act
        final result = await useCase(testEmail, shortPassword);

        // Assert
        expect(
          result,
          const Left(
            ValidationFailure('Password must be at least 6 characters'),
          ),
        );
        verifyNever(mockRepository.signUp(any, any));
      },
    );

    test('should call repository.signUp when credentials are valid', () async {
      // Arrange
      when(
        mockRepository.signUp(any, any),
      ).thenAnswer((_) async => Right(testUser));

      // Act
      final result = await useCase(testEmail, testPassword);

      // Assert
      expect(result, Right(testUser));
      verify(mockRepository.signUp(testEmail, testPassword)).called(1);
    });

    test('should return failure when repository fails', () async {
      // Arrange
      const failure = AuthFailure('Sign up failed');
      when(
        mockRepository.signUp(any, any),
      ).thenAnswer((_) async => const Left(failure));

      // Act
      final result = await useCase(testEmail, testPassword);

      // Assert
      expect(result, const Left(failure));
      verify(mockRepository.signUp(testEmail, testPassword)).called(1);
    });
  });
}
