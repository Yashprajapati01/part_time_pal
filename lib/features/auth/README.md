# Authentication Feature

## Overview

The Authentication feature provides secure user identity management for the PartTimePal application using Firebase Authentication and Cloud Firestore. It follows Clean Architecture principles with clear separation between domain, data, and presentation layers.

## Architecture

### Layers

- **Domain Layer**: Contains business logic, entities, and repository interfaces
  - `entities/`: Pure Dart objects (UserEntity)
  - `repositories/`: Abstract repository interfaces
  - `usecases/`: Business logic operations

- **Data Layer**: Handles external data sources and implements repository interfaces
  - `models/`: Data models with JSON serialization
  - `datasources/`: Firebase integration
  - `repositories/`: Repository implementations

- **Presentation Layer**: UI and state management
  - `bloc/`: BLoC for state management
  - `pages/`: Screen widgets
  - `widgets/`: Reusable UI components

## Features

1. **Email/Password Sign Up**
   - Client-side validation (email format, password length)
   - Automatic Firestore user document creation
   - Error handling with user-friendly messages

2. **Email/Password Sign In**
   - Email format validation
   - Firebase authentication
   - Session management

3. **Sign Out**
   - Secure session termination
   - Automatic navigation to login

4. **Auth State Management**
   - Real-time authentication state monitoring
   - Automatic routing based on auth status
   - AuthGate for protected routes

## Data Flow

```
UI (Pages) → BLoC → UseCases → Repository → DataSource → Firebase
```

## Key Components

### Domain

- **UserEntity**: Immutable user model
- **AuthRepository**: Abstract repository interface
- **UseCases**: SignInUseCase, SignUpUseCase, SignOutUseCase, ListenAuthStateUseCase

### Data

- **UserModel**: Serializable model extending UserEntity
- **AuthRemoteDataSource**: Firebase integration
- **AuthRepositoryImpl**: Repository implementation with error handling

### Presentation

- **AuthBloc**: State management with events and states
- **LoginPage**: Sign in UI
- **SignUpPage**: Registration UI
- **AuthGate**: Authentication-based routing
- **HomePage**: Authenticated user home screen

## Error Handling

The feature implements comprehensive error handling:

- **ValidationFailure**: Client-side validation errors
- **AuthFailure**: Authentication-specific errors (invalid credentials, email in use, etc.)
- **ServerFailure**: Server-side errors
- **NetworkFailure**: Network connectivity issues

All errors are mapped to user-friendly messages in the UI.

## Firestore Schema

### Collection: `users/`

```json
{
  "id": "firebase_auth_uid",
  "email": "user@example.com",
  "created_at": "2024-01-15T10:30:00Z"
}
```

## Dependencies

- `firebase_auth`: Firebase Authentication
- `cloud_firestore`: Cloud Firestore database
- `flutter_bloc`: State management
- `get_it` + `injectable`: Dependency injection
- `dartz`: Functional programming (Either type)
- `go_router`: Navigation
- `equatable`: Value equality

## Testing

Unit tests are provided for:
- UseCases (validation and repository calls)
- BLoC (event handling and state emissions)

Run tests with:
```bash
flutter test test/features/auth/
```

## Usage

### Sign Up

```dart
context.read<AuthBloc>().add(
  SignUpRequested(
    email: 'user@example.com',
    password: 'password123',
  ),
);
```

### Sign In

```dart
context.read<AuthBloc>().add(
  SignInRequested(
    email: 'user@example.com',
    password: 'password123',
  ),
);
```

### Sign Out

```dart
context.read<AuthBloc>().add(const SignOutRequested());
```

### Listen to Auth State

The AuthBloc automatically listens to authentication state changes and emits appropriate states (Authenticated/Unauthenticated).

## Future Enhancements

- Email verification
- Password reset
- Social authentication (Google, Apple)
- Biometric authentication
- Multi-factor authentication
- Profile updates
- Account deletion
