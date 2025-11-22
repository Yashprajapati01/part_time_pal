import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/features/auth/domain/usecases/listen_auth_state_usecase.dart';
import 'package:part_time_pal_2/features/auth/domain/usecases/send_password_reset_usecase.dart';
import 'package:part_time_pal_2/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:part_time_pal_2/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:part_time_pal_2/features/auth/domain/usecases/sign_up_usecase.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_event.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_state.dart';

@injectable
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final SignInUseCase signInUseCase;
  final SignUpUseCase signUpUseCase;
  final SignOutUseCase signOutUseCase;
  final ListenAuthStateUseCase listenAuthStateUseCase;
  final SendPasswordResetUseCase sendPasswordResetUseCase;

  StreamSubscription? _authStateSubscription;

  AuthBloc(
    this.signInUseCase,
    this.signUpUseCase,
    this.signOutUseCase,
    this.listenAuthStateUseCase,
    this.sendPasswordResetUseCase,
  ) : super(const AuthInitial()) {
    on<SignInRequested>(_onSignInRequested);
    on<SignUpRequested>(_onSignUpRequested);
    on<SignOutRequested>(_onSignOutRequested);
    on<AuthStatusChanged>(_onAuthStatusChanged);
    on<PasswordResetRequested>(_onPasswordResetRequested);

    _authStateSubscription = listenAuthStateUseCase().listen((either) {
      either.fold(
        (failure) => add(const AuthStatusChanged(null)),
        (user) => add(AuthStatusChanged(user)),
      );
    });
  }

  Future<void> _onSignInRequested(
    SignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await signInUseCase(event.email, event.password);

    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (user) => emit(Authenticated(user)),
    );
  }

  Future<void> _onSignUpRequested(
    SignUpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await signUpUseCase(event.email, event.password);

    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (user) => emit(Authenticated(user)),
    );
  }

  Future<void> _onSignOutRequested(
    SignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await signOutUseCase();

    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (_) => emit(const Unauthenticated()),
    );
  }

  void _onAuthStatusChanged(AuthStatusChanged event, Emitter<AuthState> emit) {
    if (event.user != null) {
      emit(Authenticated(event.user!));
    } else {
      emit(const Unauthenticated());
    }
  }

  Future<void> _onPasswordResetRequested(
    PasswordResetRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await sendPasswordResetUseCase(event.email);

    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (_) => emit(const PasswordResetSuccess(
        'Password reset email sent. Please check your inbox.',
      )),
    );
  }

  @override
  Future<void> close() {
    _authStateSubscription?.cancel();
    return super.close();
  }
}
