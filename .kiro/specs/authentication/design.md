# Authentication Feature Design Document

## Overview

The Authentication feature implements a secure, scalable user identity management system using Firebase Authentication and Cloud Firestore. It follows Clean Architecture principles with clear separation between domain, data, and presentation layers. The feature uses BLoC for state management and dependency injection via get_it + injectable.

The authentication flow supports email/password registration and login, automatic session management, and seamless navigation routing based on authentication state. User profiles are automatically created in Firestore upon successful registration.

## Architecture

### Layer Structure

```
lib/features/auth/
├── domain/
│   ├── entities/
│   │   └── user_entity.dart
│   ├── repositories/
│   │   └── auth_repository.dart
│   └── usecases/
│       ├── sign_in_usecase.dart
│       ├── sign_up_usecase.dart
│       ├── sign_out_usecase.dart
│       └── listen_auth_state_usecase.dart
├── data/
│   ├── models/
│   │   └── user_model.dart
│   ├── datasources/
│   │   └── auth_remote_data_source.dart
│   └── repositories/
│       └── auth_repository_impl.dart
└── presentation/
    ├── bloc/
    │   ├── auth_bloc.dart
    │   ├── auth_event.dart
    │   └── auth_state.dart
    ├── pages/
    │   ├── login_page.dart
    │   ├── sign_up_page.dart
    │   └── auth_gate.dart
    └── widgets/
        ├── auth_text_field.dart
        └── auth_button.dart
```

### Dependency Flow

```
Presentation → Domain ← Data
     ↓           ↓        ↓
   BLoC     UseCases  Repository
     ↓           ↓        ↓
  Widgets      ↓    DataSource
               ↓         ↓
          Repository  Firebase
```

**Key Principles:**
- Presentation depends only on Domain (UseCases)
- Data implements Domain contracts (Repository interface)
- Domain has no dependencies on outer layers
- All dependencies point inward

## Components and Interfaces

### Domain Layer

#### UserEntity
```dart
class UserEntity {
  final String id;
  final String email;
  final DateTime createdAt;
}
```

**Purpose:** Pure domain model representing a user. No Firebase or JSON dependencies.

#### AuthRepository (Abstract)
```dart
abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> signIn(String email, String password);
  Future<Either<Failure, UserEntity>> signUp(String email, String password);
  Future<Either<Failure, void>> signOut();
  Stream<Either<Failure, UserEntity?>> listenAuthState();
}
```

**Purpose:** Defines the contract for authentication operations. Returns `Either` type for functional error handling (using dartz or fpdart).

#### UseCases

Each usecase encapsulates a single business operation:

- **SignInUseCase**: Validates credentials and calls repository.signIn()
- **SignUpUseCase**: Validates credentials and calls repository.signUp()
- **SignOutUseCase**: Calls repository.signOut()
- **ListenAuthStateUseCase**: Returns stream from repository.listenAuthState()

**Pattern:**
```dart
class SignInUseCase {
  final AuthRepository repository;
  
  Future<Either<Failure, UserEntity>> call(String email, String password) {
    // Validation logic
    return repository.signIn(email, password);
  }
}
```

### Data Layer

#### UserModel
```dart
@JsonSerializable(fieldRename: FieldRename.snake)
class UserModel extends UserEntity {
  UserModel({
    required String id,
    required String email,
    required DateTime createdAt,
  }) : super(id: id, email: email, createdAt: createdAt);
  
  factory UserModel.fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson();
  
  // Firestore helpers
  factory UserModel.fromFirestore(DocumentSnapshot doc);
  Map<String, dynamic> toFirestore();
}
```

**Purpose:** Serializable model that extends domain entity. Handles JSON/Firestore conversion with snake_case mapping (created_at).

#### AuthRemoteDataSource

**Interface:**
```dart
abstract class AuthRemoteDataSource {
  Future<UserModel> signIn(String email, String password);
  Future<UserModel> signUp(String email, String password);
  Future<void> signOut();
  Stream<UserModel?> listenAuthState();
  Future<void> createUserDocument(UserModel user);
}
```

**Implementation:**
- Uses FirebaseAuth for authentication operations
- Uses FirebaseFirestore for user document creation
- Throws specific exceptions (ServerException, NetworkException)
- Maps Firebase exceptions to domain failures

**Key Operations:**
1. **signUp**: Creates Firebase auth account → Creates Firestore document → Returns UserModel
2. **signIn**: Authenticates with Firebase → Returns UserModel from Firebase user
3. **listenAuthState**: Maps FirebaseAuth.authStateChanges() to UserModel stream

#### AuthRepositoryImpl

**Purpose:** Implements AuthRepository interface, coordinates between data source and domain.

**Responsibilities:**
- Calls AuthRemoteDataSource methods
- Catches exceptions and maps to Failure types (Left)
- Returns successful results as Right(UserEntity)
- Handles error scenarios (network, server, validation)

**Error Mapping:**
- FirebaseAuthException → AuthFailure
- FirebaseException → ServerFailure
- Network errors → NetworkFailure

### Presentation Layer

#### AuthBloc

**Events:**
```dart
sealed class AuthEvent extends Equatable {}

class SignInRequested extends AuthEvent {
  final String email;
  final String password;
}

class SignUpRequested extends AuthEvent {
  final String email;
  final String password;
}

class SignOutRequested extends AuthEvent {}

class AuthStatusChanged extends AuthEvent {
  final UserEntity? user;
}
```

**States:**
```dart
sealed class AuthState extends Equatable {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class Authenticated extends AuthState {
  final UserEntity user;
}

class Unauthenticated extends AuthState {}

class AuthFailure extends AuthState {
  final String message;
}
```

**BLoC Logic:**
- Listens to ListenAuthStateUseCase stream on initialization
- Emits AuthStatusChanged events when stream updates
- Calls appropriate usecases for sign in/up/out
- Emits loading states during async operations
- Emits failure states with user-friendly messages

#### UI Pages

**LoginPage:**
- Email and password text fields
- Sign in button
- Navigation link to SignUpPage
- Displays error messages from AuthFailure state
- Shows loading indicator during AuthLoading

**SignUpPage:**
- Email and password text fields
- Confirm password field
- Sign up button
- Navigation link to LoginPage
- Client-side validation (email format, password length)

**AuthGate:**
- Listens to AuthBloc state
- Routes to authenticated area when Authenticated
- Routes to LoginPage when Unauthenticated
- Shows loading screen during AuthInitial/AuthLoading

## Data Models

### Firestore Schema

**Collection:** `users/`

**Document Structure:**
```json
{
  "id": "firebase_auth_uid",
  "email": "user@example.com",
  "created_at": "2024-01-15T10:30:00Z"
}
```

**Field Mapping:**
- Dart: `createdAt` (camelCase)
- Firestore: `created_at` (snake_case)
- Handled automatically by json_serializable with fieldRename

**Document ID:** Uses Firebase Auth UID as document ID for direct lookup

## Error Handling

### Error Types

**Domain Failures:**
```dart
sealed class Failure extends Equatable {
  final String message;
}

class AuthFailure extends Failure {}
class ServerFailure extends Failure {}
class NetworkFailure extends Failure {}
class ValidationFailure extends Failure {}
```

### Error Flow

1. **Data Layer**: Catches Firebase exceptions → Throws custom exceptions
2. **Repository**: Catches exceptions → Returns Left(Failure)
3. **UseCase**: Passes through Either result
4. **BLoC**: Extracts failure message → Emits AuthFailure state
5. **UI**: Displays user-friendly error message

### Validation Rules

**Email:**
- Must match regex pattern for valid email format
- Validated in UseCases before calling repository

**Password:**
- Minimum 6 characters (Firebase requirement)
- Validated in UseCases and UI
- Confirm password must match on signup

## Testing Strategy

### Unit Tests

**Domain Layer:**
- UseCases: Test validation logic and repository calls with mocks
- Entities: Test equality and immutability

**Data Layer:**
- UserModel: Test JSON serialization/deserialization
- AuthRepositoryImpl: Test error mapping and data source coordination
- Mock FirebaseAuth and FirebaseFirestore

**Presentation Layer:**
- AuthBloc: Test event handling and state emissions
- Mock UseCases to control test scenarios

### Widget Tests

- LoginPage: Test form validation and button interactions
- SignUpPage: Test password confirmation logic
- AuthGate: Test navigation based on auth state

### Test Patterns

**Arrange-Act-Assert:**
```dart
test('should emit Authenticated when sign in succeeds', () async {
  // Arrange
  when(mockSignInUseCase.call(any, any))
    .thenAnswer((_) async => Right(testUser));
  
  // Act
  bloc.add(SignInRequested(email: 'test@test.com', password: 'password'));
  
  // Assert
  await expectLater(
    bloc.stream,
    emitsInOrder([AuthLoading(), Authenticated(testUser)]),
  );
});
```

## Dependency Injection Setup

### Injectable Configuration

**Core DI Module:**
```dart
@module
abstract class FirebaseModule {
  @lazySingleton
  FirebaseAuth get firebaseAuth => FirebaseAuth.instance;
  
  @lazySingleton
  FirebaseFirestore get firestore => FirebaseFirestore.instance;
}
```

**Auth Feature Registration:**
```dart
// Data Source
@LazySingleton(as: AuthRemoteDataSource)
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {}

// Repository
@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {}

// UseCases
@lazySingleton
class SignInUseCase {}

@lazySingleton
class SignUpUseCase {}

@lazySingleton
class SignOutUseCase {}

@lazySingleton
class ListenAuthStateUseCase {}

// BLoC
@injectable
class AuthBloc extends Bloc<AuthEvent, AuthState> {}
```

### Initialization

```dart
// lib/config/di/injection.dart
@InjectableInit()
void configureDependencies() => getIt.init();

// lib/main.dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  configureDependencies();
  runApp(MyApp());
}
```

## Navigation Integration

### go_router Configuration

```dart
final router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const AuthGate(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/signup',
      builder: (context, state) => const SignUpPage(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomePage(),
    ),
  ],
  redirect: (context, state) {
    // Handled by AuthGate
    return null;
  },
);
```

**AuthGate Logic:**
- BlocListener on AuthBloc
- When Authenticated: context.go('/home')
- When Unauthenticated: context.go('/login')
- Prevents manual navigation to protected routes

## Security Considerations

**Client-Side:**
- Input validation before API calls
- No sensitive data in logs
- Secure password field (obscureText: true)

**Firebase:**
- Firestore security rules enforce user-level access
- Only authenticated users can read/write their own document
- Email verification can be added later

**Firestore Rules Example:**
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

## Scalability Notes

- AuthBloc is factory-scoped (new instance per screen if needed)
- Repository and DataSource are singletons (shared state)
- Stream subscription in BLoC is properly disposed
- Firestore queries are minimal (single document reads)
- No nested collections in user documents
- Ready to extend with additional auth providers (Google, Apple)

## Future Extensions

- Email verification flow
- Password reset functionality
- Social authentication (Google, Apple)
- Biometric authentication
- Multi-factor authentication
- User profile updates
- Account deletion
