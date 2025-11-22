# Implementation Plan

- [x] 1. Set up project dependencies and configuration


  - Add required packages to pubspec.yaml: flutter_bloc, equatable, get_it, injectable, dartz, json_annotation, json_serializable, build_runner, go_router
  - Create core folder structure: lib/core/error/, lib/core/utils/, lib/config/di/
  - Run build_runner to generate initial code
  - _Requirements: All requirements depend on proper setup_

- [ ] 2. Create core error handling infrastructure
  - [x] 2.1 Implement Failure classes in lib/core/error/failures.dart


    - Create sealed Failure base class with message property
    - Implement AuthFailure, ServerFailure, NetworkFailure, ValidationFailure
    - Add Equatable for value comparison
    - _Requirements: 1.3, 2.2, 4.4_
  
  - [x] 2.2 Implement Exception classes in lib/core/error/exceptions.dart


    - Create ServerException, NetworkException, CacheException
    - Add message and optional code properties
    - _Requirements: 1.3, 2.2, 4.4_

- [ ] 3. Implement domain layer entities and contracts
  - [x] 3.1 Create UserEntity in lib/features/auth/domain/entities/user_entity.dart


    - Define immutable UserEntity class with id, email, createdAt fields
    - Add Equatable for value comparison
    - Ensure all fields are final
    - _Requirements: 1.2, 5.2, 5.3_
  
  - [x] 3.2 Create AuthRepository interface in lib/features/auth/domain/repositories/auth_repository.dart


    - Define abstract methods: signIn, signUp, signOut, listenAuthState
    - Use Either<Failure, T> return types for error handling
    - Use Stream<Either<Failure, UserEntity?>> for auth state
    - _Requirements: 1.1, 1.5, 2.1, 2.3, 3.1, 3.2, 4.2_

- [ ] 4. Implement domain layer use cases
  - [x] 4.1 Create SignUpUseCase in lib/features/auth/domain/usecases/sign_up_usecase.dart


    - Inject AuthRepository dependency
    - Implement email validation (regex pattern)
    - Implement password validation (minimum 6 characters)
    - Call repository.signUp() and return result
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5_
  
  - [x] 4.2 Create SignInUseCase in lib/features/auth/domain/usecases/sign_in_usecase.dart


    - Inject AuthRepository dependency
    - Implement email format validation
    - Call repository.signIn() and return result
    - _Requirements: 2.1, 2.2, 2.4, 2.5_
  
  - [x] 4.3 Create SignOutUseCase in lib/features/auth/domain/usecases/sign_out_usecase.dart


    - Inject AuthRepository dependency
    - Call repository.signOut() and return result
    - _Requirements: 3.1, 3.2, 3.3, 3.4_
  
  - [x] 4.4 Create ListenAuthStateUseCase in lib/features/auth/domain/usecases/listen_auth_state_usecase.dart


    - Inject AuthRepository dependency
    - Return stream from repository.listenAuthState()
    - _Requirements: 4.1, 4.2, 4.5_

- [ ] 5. Implement data layer models
  - [x] 5.1 Create UserModel in lib/features/auth/data/models/user_model.dart


    - Extend UserEntity with json_serializable annotations
    - Use @JsonSerializable(fieldRename: FieldRename.snake) for snake_case mapping
    - Implement fromJson and toJson factory methods
    - Implement fromFirestore and toFirestore methods
    - Add part directive for generated code
    - _Requirements: 5.1, 5.2, 5.3, 5.4_
  
  - [x] 5.2 Run build_runner to generate UserModel serialization code


    - Execute: flutter pub run build_runner build --delete-conflicting-outputs
    - Verify user_model.g.dart is generated correctly
    - _Requirements: 5.1, 5.2, 5.3_

- [-] 6. Implement data layer remote data source

  - [x] 6.1 Create AuthRemoteDataSource interface in lib/features/auth/data/datasources/auth_remote_data_source.dart

    - Define abstract methods: signIn, signUp, signOut, listenAuthState, createUserDocument
    - Use UserModel as return type
    - _Requirements: 1.1, 1.2, 2.1, 3.1, 4.2, 5.1_
  
  - [x] 6.2 Implement AuthRemoteDataSourceImpl


    - Inject FirebaseAuth and FirebaseFirestore dependencies
    - Implement signUp: create auth account, create Firestore document, return UserModel
    - Implement signIn: authenticate user, return UserModel from Firebase user
    - Implement signOut: call FirebaseAuth.signOut()
    - Implement listenAuthState: map authStateChanges() to UserModel stream
    - Implement createUserDocument: write user data to Firestore users/ collection
    - Add proper exception handling and throw ServerException on errors
    - _Requirements: 1.1, 1.2, 1.5, 2.1, 2.3, 3.1, 3.2, 4.2, 4.5, 5.1, 5.2, 5.3, 5.4, 5.5_

- [ ] 7. Implement data layer repository
  - [x] 7.1 Create AuthRepositoryImpl in lib/features/auth/data/repositories/auth_repository_impl.dart


    - Implement AuthRepository interface
    - Inject AuthRemoteDataSource dependency
    - Implement signIn: call data source, catch exceptions, map to Either<Failure, UserEntity>
    - Implement signUp: call data source, catch exceptions, map to Either<Failure, UserEntity>
    - Implement signOut: call data source, catch exceptions, map to Either<Failure, void>
    - Implement listenAuthState: map data source stream to Either stream
    - Map FirebaseAuthException to AuthFailure with user-friendly messages
    - Map FirebaseException to ServerFailure
    - Map network errors to NetworkFailure
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5, 2.1, 2.2, 3.1, 3.2, 3.4, 4.2, 4.5, 5.4_

- [ ] 8. Implement presentation layer BLoC
  - [x] 8.1 Create AuthEvent classes in lib/features/auth/presentation/bloc/auth_event.dart


    - Create sealed AuthEvent base class extending Equatable
    - Implement SignInRequested with email and password fields
    - Implement SignUpRequested with email and password fields
    - Implement SignOutRequested event
    - Implement AuthStatusChanged with nullable UserEntity field
    - Add Equatable props for all events
    - _Requirements: 1.1, 2.1, 3.1, 4.2_
  
  - [x] 8.2 Create AuthState classes in lib/features/auth/presentation/bloc/auth_state.dart


    - Create sealed AuthState base class extending Equatable
    - Implement AuthInitial state
    - Implement AuthLoading state
    - Implement Authenticated state with UserEntity field
    - Implement Unauthenticated state
    - Implement AuthFailure state with message field
    - Add Equatable props for all states
    - _Requirements: 1.5, 2.3, 3.2, 4.3, 4.4_
  
  - [x] 8.3 Implement AuthBloc in lib/features/auth/presentation/bloc/auth_bloc.dart


    - Inject all four use cases as dependencies
    - Initialize with AuthInitial state
    - Set up stream subscription to ListenAuthStateUseCase in constructor
    - Implement _onSignInRequested: call SignInUseCase, emit loading/authenticated/failure states
    - Implement _onSignUpRequested: call SignUpUseCase, emit loading/authenticated/failure states
    - Implement _onSignOutRequested: call SignOutUseCase, emit loading/unauthenticated/failure states
    - Implement _onAuthStatusChanged: emit Authenticated or Unauthenticated based on user
    - Add proper stream subscription disposal in close() method
    - Map failures to user-friendly error messages
    - _Requirements: 1.1, 1.5, 2.1, 2.2, 2.3, 3.1, 3.2, 4.2, 4.3, 4.4, 4.5_

- [ ] 9. Implement presentation layer UI widgets
  - [x] 9.1 Create AuthTextField widget in lib/features/auth/presentation/widgets/auth_text_field.dart


    - Create reusable StatelessWidget for email/password input
    - Add controller, hintText, obscureText, and validator parameters
    - Apply Material 3 styling with proper padding and borders
    - Support error text display
    - _Requirements: 1.1, 2.1_
  
  - [x] 9.2 Create AuthButton widget in lib/features/auth/presentation/widgets/auth_button.dart


    - Create reusable StatelessWidget for primary action buttons
    - Add onPressed, text, and isLoading parameters
    - Show CircularProgressIndicator when loading
    - Apply Material 3 styling with proper sizing
    - _Requirements: 1.1, 2.1, 3.1_

- [ ] 10. Implement presentation layer pages
  - [x] 10.1 Create SignUpPage in lib/features/auth/presentation/pages/sign_up_page.dart


    - Create StatefulWidget with email, password, and confirm password controllers
    - Add BlocProvider for AuthBloc
    - Implement form with AuthTextField widgets for email, password, confirm password
    - Add client-side validation: email format, password length >= 6, passwords match
    - Add AuthButton that dispatches SignUpRequested event
    - Add BlocListener to show SnackBar on AuthFailure
    - Add BlocBuilder to show loading state during AuthLoading
    - Add navigation link to LoginPage
    - Dispose controllers properly
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5_
  
  - [x] 10.2 Create LoginPage in lib/features/auth/presentation/pages/login_page.dart


    - Create StatefulWidget with email and password controllers
    - Add BlocProvider for AuthBloc
    - Implement form with AuthTextField widgets for email and password
    - Add AuthButton that dispatches SignInRequested event
    - Add BlocListener to show SnackBar on AuthFailure
    - Add BlocBuilder to show loading state during AuthLoading
    - Add navigation link to SignUpPage
    - Dispose controllers properly
    - _Requirements: 2.1, 2.2, 2.4, 2.5_
  
  - [x] 10.3 Create AuthGate in lib/features/auth/presentation/pages/auth_gate.dart


    - Create StatelessWidget that wraps BlocBuilder on AuthBloc
    - When AuthInitial or AuthLoading: show loading screen with CircularProgressIndicator
    - When Authenticated: navigate to home screen (placeholder for now)
    - When Unauthenticated: navigate to LoginPage
    - When AuthFailure: show LoginPage with error message
    - Use go_router context.go() for navigation
    - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5_

- [ ] 11. Set up dependency injection configuration
  - [x] 11.1 Create Firebase module in lib/config/di/firebase_module.dart


    - Create @module abstract class FirebaseModule
    - Register FirebaseAuth.instance as @lazySingleton
    - Register FirebaseFirestore.instance as @lazySingleton
    - _Requirements: All requirements depend on DI setup_
  
  - [x] 11.2 Configure injectable in lib/config/di/injection.dart


    - Create injection.dart with @InjectableInit annotation
    - Implement configureDependencies() function
    - Add part directive for generated injection.config.dart
    - _Requirements: All requirements depend on DI setup_
  
  - [x] 11.3 Add injectable annotations to all classes


    - Add @LazySingleton(as: AuthRemoteDataSource) to AuthRemoteDataSourceImpl
    - Add @LazySingleton(as: AuthRepository) to AuthRepositoryImpl
    - Add @lazySingleton to all use cases
    - Add @injectable to AuthBloc
    - _Requirements: All requirements depend on DI setup_
  
  - [x] 11.4 Run build_runner to generate DI code


    - Execute: flutter pub run build_runner build --delete-conflicting-outputs
    - Verify injection.config.dart is generated
    - _Requirements: All requirements depend on DI setup_

- [ ] 12. Configure navigation with go_router
  - [x] 12.1 Create router configuration in lib/config/router/app_router.dart


    - Define GoRouter with routes: /, /login, /signup, /home
    - Set AuthGate as root route (/)
    - Configure LoginPage at /login
    - Configure SignUpPage at /signup
    - Create placeholder HomePage at /home
    - _Requirements: 4.1, 4.3, 4.4_
  
  - [x] 12.2 Update main.dart to use go_router


    - Initialize Firebase in main() before runApp
    - Call configureDependencies() after Firebase initialization
    - Replace MaterialApp with MaterialApp.router
    - Pass routerConfig: router from app_router.dart
    - Apply Material 3 theme
    - _Requirements: 4.1, 4.3, 4.4_

- [ ] 13. Create placeholder home screen
  - [x] 13.1 Create HomePage in lib/features/home/presentation/pages/home_page.dart


    - Create simple StatelessWidget with Scaffold
    - Add AppBar with title "Home"
    - Add BlocProvider for AuthBloc
    - Add sign out button that dispatches SignOutRequested event
    - Display current user email from Authenticated state
    - _Requirements: 3.1, 3.2_



- [ ] 14. Write unit tests for domain layer
  - [ ] 14.1 Write tests for SignUpUseCase
    - Test email validation with invalid formats
    - Test password validation with short passwords

    - Test successful sign up flow with mocked repository
    - Test repository failure handling
    - _Requirements: 1.1, 1.3, 1.4_
  
  - [x] 14.2 Write tests for SignInUseCase

    - Test email validation
    - Test successful sign in with mocked repository
    - Test authentication failure handling
    - _Requirements: 2.1, 2.2, 2.4_
  
  - [x] 14.3 Write tests for AuthBloc


    - Test initial state is AuthInitial
    - Test SignInRequested emits [AuthLoading, Authenticated] on success
    - Test SignInRequested emits [AuthLoading, AuthFailure] on failure
    - Test SignUpRequested emits [AuthLoading, Authenticated] on success
    - Test SignUpRequested emits [AuthLoading, AuthFailure] on failure
    - Test SignOutRequested emits [AuthLoading, Unauthenticated] on success
    - Test AuthStatusChanged updates state correctly
    - _Requirements: 1.5, 2.3, 3.2, 4.2, 4.5_

- [ ] 15. Write widget tests for presentation layer
  - [x] 15.1 Write tests for LoginPage


    - Test form validation displays errors
    - Test sign in button dispatches SignInRequested event
    - Test navigation to SignUpPage works
    - Test loading indicator shows during AuthLoading
    - Test error SnackBar shows on AuthFailure
    - _Requirements: 2.1, 2.2, 2.4_

  
  - [ ] 15.2 Write tests for SignUpPage
    - Test password confirmation validation
    - Test sign up button dispatches SignUpRequested event
    - Test navigation to LoginPage works
    - Test loading indicator shows during AuthLoading
    - _Requirements: 1.1, 1.3, 1.4_
  
  - [x] 15.3 Write tests for AuthGate

    - Test shows loading screen for AuthInitial
    - Test navigates to home for Authenticated state
    - Test navigates to login for Unauthenticated state
    - _Requirements: 4.1, 4.3, 4.4_

- [ ] 16. Integration and final wiring
  - [x] 16.1 Verify Firebase configuration


    - Ensure firebase_options.dart exists and is properly configured
    - Verify Firebase.initializeApp() is called in main()
    - Test Firebase connection with a simple read/write
    - _Requirements: All requirements depend on Firebase_
  
  - [x] 16.2 Test complete authentication flow

    - Run app and verify AuthGate shows LoginPage initially
    - Test sign up flow: create account, verify Firestore document created
    - Test sign in flow: login with created account
    - Test sign out flow: logout and verify return to LoginPage
    - Verify auth state persistence across app restarts
    - _Requirements: 1.1, 1.2, 1.5, 2.1, 3.1, 4.1, 4.2, 4.3, 4.4, 5.1, 5.2, 5.3, 5.4_
  
  - [x] 16.3 Handle edge cases and error scenarios


    - Test duplicate email registration
    - Test invalid credentials on login
    - Test network error handling
    - Verify user-friendly error messages display correctly
    - _Requirements: 1.3, 1.4, 2.2, 3.4, 5.4_
