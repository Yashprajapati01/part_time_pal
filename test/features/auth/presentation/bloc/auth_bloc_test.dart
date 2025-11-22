import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:part_time_pal_2/core/error/failures.dart' as failures;
import 'package:part_time_pal_2/features/auth/domain/entities/user_entity.dart';
import 'package:part_time_pal_2/features/auth/domain/usecases/listen_auth_state_usecase.dart';
import 'package:part_time_pal_2/features/auth/domain/usecases/send_password_reset_usecase.dart';
import 'package:part_time_pal_2/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:part_time_pal_2/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:part_time_pal_2/features/auth/domain/usecases/sign_up_usecase.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_event.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_state.dart';

import 'auth_bloc_test.mocks.dart';

@GenerateMocks([
  SignInUseCase,
  SignUpUseCase,
  SignOutUseCase,
  ListenAuthStateUseCase,
  SendPasswordResetUseCase,
])
void main() {
  late AuthBloc bloc;
  late MockSignInUseCase mockSignInUseCase;
  late MockSignUpUseCase mockSignUpUseCase;
  late MockSignOutUseCase mockSignOutUseCase;
  late MockListenAuthStateUseCase mockListenAuthStateUseCase;
  late MockSendPasswordResetUseCase mockSendPasswordResetUseCase;

  setUp(() {
    mockSignInUseCase = MockSignInUseCase();
    mockSignUpUseCase = MockSignUpUseCase();
    mockSignOutUseCase = MockSignOutUseCase();
    mockListenAuthStateUseCase = MockListenAuthStateUseCase();
    mockSendPasswordResetUseCase = MockSendPasswordResetUseCase();

    // Return an empty stream by default to avoid interference
    when(mockListenAuthStateUseCase()).thenAnswer((_) => const Stream.empty());
  });

  tearDown(() {
    bloc.close();
  });

  const testEmail = 'test@example.com';
  const testPassword = 'password123';
  final testUser = UserEntity(
    id: '123',
    email: testEmail,
    createdAt: DateTime(2024, 1, 1),
  );

  group('AuthBloc', () {
    test('initial state should be AuthInitial', () {
      // Arrange & Act
      bloc = AuthBloc(
        mockSignInUseCase,
        mockSignUpUseCase,
        mockSignOutUseCase,
        mockListenAuthStateUseCase,
        mockSendPasswordResetUseCase,
      );

      // Assert
      expect(bloc.state, const AuthInitial());
    });

    blocTest<AuthBloc, AuthState>(
      'should emit [AuthLoading, Authenticated] when SignInRequested succeeds',
      build: () {
        when(
          mockSignInUseCase(any, any),
        ).thenAnswer((_) async => Right(testUser));
        return AuthBloc(
          mockSignInUseCase,
          mockSignUpUseCase,
          mockSignOutUseCase,
          mockListenAuthStateUseCase,
          mockSendPasswordResetUseCase,
        );
      },
      act: (bloc) => bloc.add(
        const SignInRequested(email: testEmail, password: testPassword),
      ),
      expect: () => [const AuthLoading(), Authenticated(testUser)],
      verify: (_) {
        verify(mockSignInUseCase(testEmail, testPassword)).called(1);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'should emit [AuthLoading, AuthFailure] when SignInRequested fails',
      build: () {
        when(mockSignInUseCase(any, any)).thenAnswer(
          (_) async => const Left(failures.AuthFailure('Invalid credentials')),
        );
        return AuthBloc(
          mockSignInUseCase,
          mockSignUpUseCase,
          mockSignOutUseCase,
          mockListenAuthStateUseCase,
          mockSendPasswordResetUseCase,
        );
      },
      act: (bloc) => bloc.add(
        const SignInRequested(email: testEmail, password: testPassword),
      ),
      expect: () => [
        const AuthLoading(),
        const AuthFailure('Invalid credentials'),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'should emit [AuthLoading, Authenticated] when SignUpRequested succeeds',
      build: () {
        when(
          mockSignUpUseCase(any, any),
        ).thenAnswer((_) async => Right(testUser));
        return AuthBloc(
          mockSignInUseCase,
          mockSignUpUseCase,
          mockSignOutUseCase,
          mockListenAuthStateUseCase,
          mockSendPasswordResetUseCase,
        );
      },
      act: (bloc) => bloc.add(
        const SignUpRequested(email: testEmail, password: testPassword),
      ),
      expect: () => [const AuthLoading(), Authenticated(testUser)],
      verify: (_) {
        verify(mockSignUpUseCase(testEmail, testPassword)).called(1);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'should emit [AuthLoading, AuthFailure] when SignUpRequested fails',
      build: () {
        when(mockSignUpUseCase(any, any)).thenAnswer(
          (_) async => const Left(failures.AuthFailure('Email already in use')),
        );
        return AuthBloc(
          mockSignInUseCase,
          mockSignUpUseCase,
          mockSignOutUseCase,
          mockListenAuthStateUseCase,
          mockSendPasswordResetUseCase,
        );
      },
      act: (bloc) => bloc.add(
        const SignUpRequested(email: testEmail, password: testPassword),
      ),
      expect: () => [
        const AuthLoading(),
        const AuthFailure('Email already in use'),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'should emit [AuthLoading, Unauthenticated] when SignOutRequested succeeds',
      build: () {
        when(mockSignOutUseCase()).thenAnswer((_) async => const Right(null));
        return AuthBloc(
          mockSignInUseCase,
          mockSignUpUseCase,
          mockSignOutUseCase,
          mockListenAuthStateUseCase,
          mockSendPasswordResetUseCase,
        );
      },
      act: (bloc) => bloc.add(const SignOutRequested()),
      expect: () => [const AuthLoading(), const Unauthenticated()],
      verify: (_) {
        verify(mockSignOutUseCase()).called(1);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'should emit Authenticated when AuthStatusChanged with user',
      build: () => AuthBloc(
        mockSignInUseCase,
        mockSignUpUseCase,
        mockSignOutUseCase,
        mockListenAuthStateUseCase,
        mockSendPasswordResetUseCase,
      ),
      act: (bloc) => bloc.add(AuthStatusChanged(testUser)),
      expect: () => [Authenticated(testUser)],
    );

    blocTest<AuthBloc, AuthState>(
      'should emit Unauthenticated when AuthStatusChanged with null',
      build: () => AuthBloc(
        mockSignInUseCase,
        mockSignUpUseCase,
        mockSignOutUseCase,
        mockListenAuthStateUseCase,
        mockSendPasswordResetUseCase,
      ),
      act: (bloc) => bloc.add(const AuthStatusChanged(null)),
      expect: () => [const Unauthenticated()],
    );
  });
}
