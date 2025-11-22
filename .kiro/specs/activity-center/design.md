# Design Document

## Overview

The Activity Center Module is a feature-first Clean Architecture implementation that centralizes all user activity tracking and chat initiation within the PartTimePal application. The module follows the established patterns in the codebase using BLoC for state management, get_it/injectable for dependency injection, and Firestore for data persistence.

The module provides four distinct activity views through a tab-based interface:
1. **Applied Jobs**: Jobs the user has applied to (student perspective)
2. **Hirers**: Users who want to hire the current user's talent (service provider perspective)
3. **Applicants**: Users who applied to the current user's jobs (job poster perspective)
4. **My Hires**: Talents the current user has hired (client perspective)

Each activity type requires specific Firestore queries and presents data through a consistent UI pattern with integrated chat functionality.

## Architecture

### Layer Structure

```
lib/features/activity/
├── domain/
│   ├── entities/
│   │   ├── activity_entity.dart
│   │   ├── applied_job_activity.dart
│   │   ├── hirer_activity.dart
│   │   ├── applicant_activity.dart
│   │   └── my_hire_activity.dart
│   ├── repositories/
│   │   └── activity_repository.dart
│   └── usecases/
│       ├── get_applied_jobs_usecase.dart
│       ├── get_hirers_usecase.dart
│       ├── get_applicants_usecase.dart
│       └── get_my_hires_usecase.dart
├── data/
│   ├── models/
│   │   ├── applied_job_activity_model.dart
│   │   ├── hirer_activity_model.dart
│   │   ├── applicant_activity_model.dart
│   │   └── my_hire_activity_model.dart
│   ├── datasources/
│   │   └── activity_remote_data_source.dart
│   └── repositories/
│       └── activity_repository_impl.dart
└── presentation/
    ├── bloc/
    │   ├── activity_bloc.dart
    │   ├── activity_event.dart
    │   └── activity_state.dart
    ├── pages/
    │   ├── activity_center_page.dart
    │   ├── applied_jobs_tab.dart
    │   ├── hirers_tab.dart
    │   ├── applicants_tab.dart
    │   └── my_hires_tab.dart
    └── widgets/
        ├── activity_tile.dart
        ├── user_chip.dart
        ├── section_header.dart
        └── empty_activity_state.dart
```

### Clean Architecture Principles

**Domain Layer (Business Logic)**
- Contains pure Dart entities with no Flutter dependencies
- Defines abstract repository interfaces
- Implements use cases that orchestrate business rules
- Uses Equatable for value equality

**Data Layer (Data Management)**
- Implements repository interfaces from domain layer
- Contains data models with json_serializable annotations
- Manages Firestore queries through remote data source
- Handles error mapping from exceptions to failures

**Presentation Layer (UI)**
- Uses BLoC pattern for state management
- Implements reactive UI with StreamBuilder/BlocBuilder
- Handles navigation and user interactions
- Displays loading, error, and success states

## Components and Interfaces

### Domain Entities

#### ActivityEntity (Base Class)
```dart
abstract class ActivityEntity extends Equatable {
  final String id;
  final String userId;
  final DateTime timestamp;
  final ActivityType type;
  
  const ActivityEntity({
    required this.id,
    required this.userId,
    required this.timestamp,
    required this.type,
  });
}

enum ActivityType {
  appliedJob,
  hirer,
  applicant,
  myHire,
}
```

#### AppliedJobActivity
```dart
class AppliedJobActivity extends ActivityEntity {
  final JobEntity job;
  final String posterUserId;
  
  // Inherits: id, userId (applicant), timestamp, type
}
```

#### HirerActivity
```dart
class HirerActivity extends ActivityEntity {
  final TalentEntity talent;
  final String hirerUserId;
  final String hirerName; // Fetched from users collection
  
  // Inherits: id, userId (talent owner), timestamp, type
}
```

#### ApplicantActivity
```dart
class ApplicantActivity extends ActivityEntity {
  final JobEntity job;
  final List<ApplicantInfo> applicants;
  
  // Inherits: id, userId (job poster), timestamp, type
}

class ApplicantInfo {
  final String userId;
  final String name; // Fetched from users collection
  final DateTime appliedAt;
}
```

#### MyHireActivity
```dart
class MyHireActivity extends ActivityEntity {
  final TalentEntity talent;
  final String providerUserId;
  final String providerName; // Fetched from users collection
  
  // Inherits: id, userId (hirer), timestamp, type
}
```

### Repository Interface

```dart
abstract class ActivityRepository {
  /// Fetches jobs where the user is in the applicants array
  Future<Either<Failure, List<AppliedJobActivity>>> getAppliedJobs(String userId);
  
  /// Fetches talents owned by user where user is also in hirers array
  Future<Either<Failure, List<HirerActivity>>> getHirers(String userId);
  
  /// Fetches jobs posted by user with their applicants
  Future<Either<Failure, List<ApplicantActivity>>> getApplicants(String userId);
  
  /// Fetches talents where user is in the hirers array
  Future<Either<Failure, List<MyHireActivity>>> getMyHires(String userId);
}
```

### Use Cases

Each use case follows the single responsibility principle and encapsulates one business operation:

```dart
@lazySingleton
class GetAppliedJobsUseCase {
  final ActivityRepository repository;
  
  GetAppliedJobsUseCase(this.repository);
  
  Future<Either<Failure, List<AppliedJobActivity>>> call(String userId) {
    return repository.getAppliedJobs(userId);
  }
}
```

Similar structure for:
- `GetHirersUseCase`
- `GetApplicantsUseCase`
- `GetMyHiresUseCase`

### Remote Data Source

```dart
@lazySingleton
class ActivityRemoteDataSource {
  final FirebaseFirestore firestore;
  
  ActivityRemoteDataSource(this.firestore);
  
  /// Query: jobs.where("applicants", arrayContains: userId)
  Future<List<AppliedJobActivityModel>> fetchAppliedJobs(String userId);
  
  /// Query: talents.where("user_id", isEqualTo: userId).where("hirers", arrayContains: userId)
  /// Note: This query has a logical issue - it will never return results
  /// because a user cannot be both the owner and hirer of the same talent.
  /// We'll need to clarify this requirement.
  Future<List<HirerActivityModel>> fetchHirers(String userId);
  
  /// Query: jobs.where("posted_by", isEqualTo: userId)
  Future<List<ApplicantActivityModel>> fetchApplicants(String userId);
  
  /// Query: talents.where("hirers", arrayContains: userId)
  Future<List<MyHireActivityModel>> fetchMyHires(String userId);
  
  /// Helper: Fetch user details from users collection
  Future<Map<String, dynamic>> fetchUserDetails(String userId);
}
```

**Important Note on Hirers Query**: The specified query `talents.where("user_id", isEqualTo: userId).where("hirers", arrayContains: userId)` will never return results because it looks for talents where the user is both the owner AND a hirer. This is logically impossible. The correct query should likely be:
- `talents.where("user_id", isEqualTo: userId)` to get the user's talents, then check the `hirers` array for each talent

We'll implement it as specified but document this issue.

## Data Models

### Model Structure

All models use `json_serializable` and extend their corresponding entities:

```dart
@JsonSerializable()
class AppliedJobActivityModel extends AppliedJobActivity {
  const AppliedJobActivityModel({
    required super.id,
    required super.userId,
    required super.timestamp,
    required super.type,
    required super.job,
    required super.posterUserId,
  });
  
  factory AppliedJobActivityModel.fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson();
  
  factory AppliedJobActivityModel.fromFirestore(
    DocumentSnapshot doc,
    JobEntity job,
  );
}
```

Similar structure for other activity models.

## BLoC State Management

### Events

```dart
abstract class ActivityEvent extends Equatable {
  const ActivityEvent();
}

class LoadAppliedJobsRequested extends ActivityEvent {
  final String userId;
  const LoadAppliedJobsRequested(this.userId);
}

class LoadHirersRequested extends ActivityEvent {
  final String userId;
  const LoadHirersRequested(this.userId);
}

class LoadApplicantsRequested extends ActivityEvent {
  final String userId;
  const LoadApplicantsRequested(this.userId);
}

class LoadMyHiresRequested extends ActivityEvent {
  final String userId;
  const LoadMyHiresRequested(this.userId);
}

class RefreshActivityRequested extends ActivityEvent {
  final ActivityType type;
  final String userId;
  const RefreshActivityRequested(this.type, this.userId);
}
```

### States

```dart
abstract class ActivityState extends Equatable {
  const ActivityState();
}

class ActivityInitial extends ActivityState {
  const ActivityInitial();
}

class ActivityLoading extends ActivityState {
  final ActivityType type;
  const ActivityLoading(this.type);
}

class AppliedJobsLoaded extends ActivityState {
  final List<AppliedJobActivity> activities;
  const AppliedJobsLoaded(this.activities);
}

class HirersLoaded extends ActivityState {
  final List<HirerActivity> activities;
  const HirersLoaded(this.activities);
}

class ApplicantsLoaded extends ActivityState {
  final List<ApplicantActivity> activities;
  const ApplicantsLoaded(this.activities);
}

class MyHiresLoaded extends ActivityState {
  final List<MyHireActivity> activities;
  const MyHiresLoaded(this.activities);
}

class ActivityError extends ActivityState {
  final String message;
  final ActivityType type;
  const ActivityError(this.message, this.type);
}
```

### BLoC Implementation

```dart
@injectable
class ActivityBloc extends Bloc<ActivityEvent, ActivityState> {
  final GetAppliedJobsUseCase getAppliedJobsUseCase;
  final GetHirersUseCase getHirersUseCase;
  final GetApplicantsUseCase getApplicantsUseCase;
  final GetMyHiresUseCase getMyHiresUseCase;
  
  // Cache to avoid redundant queries
  final Map<ActivityType, dynamic> _cache = {};
  
  ActivityBloc({
    required this.getAppliedJobsUseCase,
    required this.getHirersUseCase,
    required this.getApplicantsUseCase,
    required this.getMyHiresUseCase,
  }) : super(const ActivityInitial()) {
    on<LoadAppliedJobsRequested>(_onLoadAppliedJobsRequested);
    on<LoadHirersRequested>(_onLoadHirersRequested);
    on<LoadApplicantsRequested>(_onLoadApplicantsRequested);
    on<LoadMyHiresRequested>(_onLoadMyHiresRequested);
    on<RefreshActivityRequested>(_onRefreshActivityRequested);
  }
  
  // Event handlers with caching logic
}
```

## UI Components

### ActivityCenterPage

Main page with TabBar containing four tabs:
- Applied Jobs
- Hirers
- Applicants
- My Hires

Uses `DefaultTabController` and lazy-loads tab content on first view.

### Tab Pages

Each tab page:
1. Listens to ActivityBloc state
2. Displays loading indicator during data fetch
3. Shows empty state when no data
4. Renders list of ActivityTile widgets
5. Handles pull-to-refresh
6. Displays error state with retry button

### ActivityTile Widget

Reusable widget that displays:
- **For Jobs**: Title, description preview, budget, location
- **For Talents**: Category, subcategory, description preview, price range
- **User Info**: UserChip with name/identifier
- **Message Button**: Prominent button to initiate chat

```dart
class ActivityTile extends StatelessWidget {
  final ActivityEntity activity;
  final VoidCallback onMessageTap;
  
  // Renders different layouts based on activity type
}
```

### UserChip Widget

Displays user information in a compact chip format:
```dart
class UserChip extends StatelessWidget {
  final String userId;
  final String displayName;
  final String? avatarUrl;
}
```

### Chat Integration

When Message button is tapped:

```dart
void _handleMessageTap(BuildContext context, ActivityEntity activity) async {
  final currentUserId = getCurrentUserId(); // From auth
  
  String? jobId;
  String? talentId;
  String otherUserId;
  
  if (activity is AppliedJobActivity) {
    jobId = activity.job.id;
    otherUserId = activity.posterUserId;
  } else if (activity is HirerActivity) {
    talentId = activity.talent.id;
    otherUserId = activity.hirerUserId;
  } else if (activity is ApplicantActivity) {
    jobId = activity.job.id;
    otherUserId = selectedApplicant.userId; // From tile context
  } else if (activity is MyHireActivity) {
    talentId = activity.talent.id;
    otherUserId = activity.providerUserId;
  }
  
  // Use existing CreateOrGetChatUseCase
  final chatBloc = context.read<ChatBloc>();
  chatBloc.add(CreateOrGetChatRequested(
    userId1: currentUserId,
    userId2: otherUserId,
    jobId: jobId,
    talentId: talentId,
  ));
  
  // Listen for ChatCreated state
  await for (final state in chatBloc.stream) {
    if (state is ChatCreated) {
      context.push('/chat/${state.chat.id}');
      break;
    } else if (state is ChatError) {
      // Show error snackbar
      break;
    }
  }
}
```

## Error Handling

### Exception Hierarchy

```dart
// Data layer throws exceptions
class ServerException implements Exception {
  final String message;
  final String? code;
  ServerException(this.message, {this.code});
}

class NetworkException implements Exception {
  final String message;
  NetworkException(this.message);
}
```

### Failure Mapping

```dart
// Repository maps exceptions to failures
try {
  final result = await dataSource.fetchAppliedJobs(userId);
  return Right(result);
} on ServerException catch (e) {
  return Left(ServerFailure(e.message));
} on NetworkException catch (e) {
  return Left(NetworkFailure(e.message));
} catch (e) {
  return Left(ServerFailure('Unexpected error: ${e.toString()}'));
}
```

### UI Error Display

- Network errors: "Unable to connect. Please check your internet connection."
- Permission errors: "You don't have permission to view this content."
- Generic errors: "Something went wrong. Please try again."
- All errors include a retry button

## Testing Strategy

### Unit Tests

**Domain Layer**
- Use case tests with mocked repositories
- Entity equality tests
- Business logic validation

**Data Layer**
- Repository implementation tests with mocked data sources
- Model serialization/deserialization tests
- Error mapping tests

**Presentation Layer**
- BLoC tests with mocked use cases
- Event-to-state transitions
- Caching behavior tests

### Widget Tests

- ActivityTile rendering for different activity types
- UserChip display
- Empty state widgets
- Error state widgets
- Message button interactions

### Integration Tests

- Full flow: Load activities → Display list → Tap message → Navigate to chat
- Tab switching and lazy loading
- Pull-to-refresh functionality
- Error recovery flows

### Test Coverage Goals

- Domain layer: 100%
- Data layer: 90%+
- Presentation layer: 85%+
- Widget layer: 80%+

## Dependency Injection

### Module Registration

```dart
// All dependencies auto-registered via @injectable annotations

// Data sources
@lazySingleton
class ActivityRemoteDataSource { ... }

// Repositories
@LazySingleton(as: ActivityRepository)
class ActivityRepositoryImpl { ... }

// Use cases
@lazySingleton
class GetAppliedJobsUseCase { ... }
@lazySingleton
class GetHirersUseCase { ... }
@lazySingleton
class GetApplicantsUseCase { ... }
@lazySingleton
class GetMyHiresUseCase { ... }

// BLoC
@injectable
class ActivityBloc { ... }
```

### Usage in UI

```dart
// Provide BLoC at route level
BlocProvider(
  create: (context) => getIt<ActivityBloc>(),
  child: ActivityCenterPage(),
)
```

## Navigation Integration

### Route Definition

```dart
// In router configuration
GoRoute(
  path: '/activity-center',
  builder: (context, state) => BlocProvider(
    create: (context) => getIt<ActivityBloc>(),
    child: const ActivityCenterPage(),
  ),
),
```

### Removing Chat from Detail Pages

**JobDetailPage**
- Remove any "Contact" or "Message" buttons
- Remove chat-related imports
- Remove CreateOrGetChatUseCase calls

**TalentDetailPage**
- Remove any "Contact" or "Message" buttons
- Remove chat-related imports
- Remove CreateOrGetChatUseCase calls

Add navigation hints to Activity Center:
```dart
// In JobDetailPage
TextButton(
  onPressed: () => context.push('/activity-center'),
  child: Text('View in Activity Center to message'),
)
```

## Performance Considerations

### Query Optimization

1. **Indexed Fields**: Ensure Firestore indexes exist for:
   - `jobs.applicants` (array)
   - `jobs.posted_by` (string)
   - `talents.hirers` (array)
   - `talents.user_id` (string)

2. **Pagination**: For large result sets, implement pagination:
   ```dart
   query.limit(20).startAfter(lastDocument)
   ```

3. **Caching**: BLoC maintains in-memory cache to avoid redundant queries when switching tabs

### UI Performance

1. **Lazy Loading**: Tabs load data only when first viewed
2. **List Optimization**: Use `ListView.builder` for efficient rendering
3. **Image Caching**: Use `CachedNetworkImage` for user avatars
4. **Debouncing**: Debounce pull-to-refresh to prevent rapid successive calls

## Security Considerations

### Firestore Security Rules

```javascript
// Ensure users can only query their own activities
match /jobs/{jobId} {
  allow read: if request.auth != null && (
    resource.data.posted_by == request.auth.uid ||
    request.auth.uid in resource.data.applicants
  );
}

match /talents/{talentId} {
  allow read: if request.auth != null && (
    resource.data.user_id == request.auth.uid ||
    request.auth.uid in resource.data.hirers
  );
}
```

### Client-Side Validation

- Verify user authentication before loading any activity data
- Validate chat creation parameters before calling use case
- Ensure user cannot message themselves

## Migration Notes

### Existing Code Changes

1. **JobDetailPage**: Remove chat button and related logic
2. **TalentDetailPage**: Remove chat button and related logic
3. **Router**: Add Activity Center route
4. **Navigation**: Update any deep links that pointed to detail pages for messaging

### Data Migration

No Firestore data migration required. The module uses existing collections and fields.

### Feature Flags

Consider adding a feature flag to gradually roll out:
```dart
if (FeatureFlags.activityCenterEnabled) {
  // Show Activity Center in navigation
  // Hide chat buttons from detail pages
}
```

## Future Enhancements

1. **Real-time Updates**: Use Firestore snapshots for live activity updates
2. **Notifications**: Badge counts for new applicants/hirers
3. **Filtering**: Filter activities by date, status, category
4. **Search**: Search within activities
5. **Sorting**: Sort by date, relevance, distance
6. **Activity History**: Archive old activities
7. **Bulk Actions**: Message multiple applicants at once
