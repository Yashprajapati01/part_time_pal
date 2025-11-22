# Jobs Module Design Document

## Overview

The Jobs Module implements a comprehensive job posting and discovery system that enables providers to post part-time job opportunities and students to discover, browse, and apply to jobs within a 10 km radius. The system uses GPS-based location filtering with the Haversine formula for proximity calculations.

The feature follows Clean Architecture principles with clear separation between domain, data, and presentation layers. It uses BLoC for state management, get_it + injectable for dependency injection, and Firebase Firestore for data persistence. The module integrates with the existing Location module for geographic positioning.

## Architecture

### Layer Structure

```
lib/features/
├── jobs/
│   ├── domain/
│   │   ├── entities/
│   │   │   └── job_entity.dart
│   │   ├── repositories/
│   │   │   └── job_repository.dart
│   │   └── usecases/
│   │       ├── add_job_usecase.dart
│   │       ├── update_job_usecase.dart
│   │       ├── delete_job_usecase.dart
│   │       ├── apply_to_job_usecase.dart
│   │       ├── get_nearby_jobs_usecase.dart
│   │       └── get_job_by_id_usecase.dart
│   ├── data/
│   │   ├── models/
│   │   │   └── job_model.dart
│   │   ├── datasources/
│   │   │   └── job_remote_data_source.dart
│   │   └── repositories/
│   │       └── job_repository_impl.dart
│   └── presentation/
│       ├── bloc/
│       │   ├── job_bloc.dart
│       │   ├── job_event.dart
│       │   └── job_state.dart
│       ├── pages/
│       │   ├── job_browsing_page.dart
│       │   ├── job_creation_page.dart
│       │   ├── job_details_page.dart
│       │   └── job_edit_page.dart
│       └── widgets/
│           ├── job_card.dart
│           ├── job_category_selector.dart
│           └── budget_input_field.dart
```

### Dependency Flow

```
Presentation → Domain ← Data
     ↓           ↓        ↓
   BLoC     UseCases  Repository
     ↓           ↓        ↓
  Widgets      ↓    DataSource
               ↓         ↓
          Repository  Firestore
```


## Components and Interfaces

### Domain Layer

#### JobEntity
```dart
class JobEntity {
  final String id;
  final String postedBy;
  final String title;
  final String description;
  final double budget;
  final bool negotiable;
  final String schedule;
  final String category;
  final LocationEntity location;
  final List<String> applicants;
  final String status; // "open", "hired", "closed"
  final DateTime createdAt;
  final DateTime updatedAt;
}
```

**Purpose:** Pure domain model representing a job posting. Immutable value object with all job details.

**Validation Rules:**
- title: Non-empty, max 100 characters
- description: Non-empty, max 1000 characters
- budget: >= 0
- status: Must be "open", "hired", or "closed"
- applicants: List of user IDs (no duplicates)

#### JobRepository (Abstract)
```dart
abstract class JobRepository {
  Future<Either<Failure, JobEntity>> addJob(JobEntity job);
  Future<Either<Failure, JobEntity>> updateJob(JobEntity job);
  Future<Either<Failure, void>> deleteJob(String jobId, String userId);
  Future<Either<Failure, void>> applyToJob(String jobId, String userId);
  Future<Either<Failure, List<JobEntity>>> getNearbyJobs(
    LocationEntity userLocation,
    double radiusKm,
  );
  Future<Either<Failure, JobEntity>> getJobById(String jobId);
}
```

**Purpose:** Defines the contract for job operations. Returns Either type for functional error handling.

#### UseCases

**AddJobUseCase:**
- Validates all required fields (title, description, budget, schedule, category, location)
- Validates budget >= 0
- Sets initial status to "open"
- Sets createdAt and updatedAt timestamps
- Calls repository.addJob()
- Returns created JobEntity with generated ID

**UpdateJobUseCase:**
- Validates ownership (postedBy matches current user)
- Validates updated fields
- Preserves postedBy, applicants, createdAt
- Updates updatedAt timestamp
- Calls repository.updateJob()
- Returns updated JobEntity

**DeleteJobUseCase:**
- Validates ownership (postedBy matches current user)
- Calls repository.deleteJob()
- Returns void on success

**ApplyToJobUseCase:**
- Validates user is not the job owner
- Validates user hasn't already applied
- Validates job status is "open"
- Calls repository.applyToJob()
- Returns void on success

**GetNearbyJobsUseCase:**
- Accepts LocationEntity and radius (default 10km)
- Calls repository.getNearbyJobs()
- Returns sorted list by distance
- Filters only "open" status jobs

**GetJobByIdUseCase:**
- Accepts job ID
- Calls repository.getJobById()
- Returns single JobEntity
- Used for job details page


### Data Layer

#### JobModel
```dart
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class JobModel extends JobEntity {
  JobModel({
    required String id,
    required String postedBy,
    required String title,
    required String description,
    required double budget,
    required bool negotiable,
    required String schedule,
    required String category,
    required LocationModel location,
    required List<String> applicants,
    required String status,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super(...);
  
  factory JobModel.fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson();
  
  factory JobModel.fromFirestore(DocumentSnapshot doc);
  Map<String, dynamic> toFirestore();
}
```

**Purpose:** Serializable model extending domain entity. Handles JSON/Firestore conversion with nested LocationModel.

**Field Mapping:**
- Dart: `postedBy`, `createdAt`, `updatedAt` (camelCase)
- Firestore: `posted_by`, `created_at`, `updated_at` (snake_case)
- Handled by json_serializable with fieldRename: FieldRename.snake

#### JobRemoteDataSource

**Interface:**
```dart
abstract class JobRemoteDataSource {
  Future<JobModel> createJob(JobModel job);
  Future<JobModel> updateJob(JobModel job);
  Future<void> deleteJob(String jobId);
  Future<void> applyToJob(String jobId, String userId);
  Future<List<JobModel>> fetchAllOpenJobs();
  Future<JobModel> fetchJobById(String jobId);
}
```

**Implementation:**
- Uses FirebaseFirestore for CRUD operations
- Collection: `jobs/`
- Document ID: Auto-generated by Firestore
- Throws ServerException on Firestore errors

**Key Operations:**

1. **createJob**
   - Method: `.add()`
   - Creates document with auto-ID
   - Returns model with generated ID
   ```dart
   final docRef = await firestore.collection('jobs').add(job.toFirestore());
   return job.copyWith(id: docRef.id);
   ```

2. **updateJob**
   - Method: `.update()`
   - Updates existing document
   - Validates document exists
   ```dart
   await firestore.collection('jobs').doc(job.id).update(job.toFirestore());
   ```

3. **deleteJob**
   - Method: `.delete()`
   - Removes document from Firestore
   ```dart
   await firestore.collection('jobs').doc(jobId).delete();
   ```

4. **applyToJob**
   - Method: `.update()` with `FieldValue.arrayUnion`
   - Adds userId to applicants array (concurrency-safe)
   - Updates updatedAt timestamp
   ```dart
   await firestore.collection('jobs').doc(jobId).update({
     'applicants': FieldValue.arrayUnion([userId]),
     'updated_at': FieldValue.serverTimestamp(),
   });
   ```

5. **fetchAllOpenJobs**
   - Query: `where('status', isEqualTo: 'open')`
   - Returns all open jobs (filtering by distance happens in repository)
   ```dart
   final snapshot = await firestore
     .collection('jobs')
     .where('status', isEqualTo: 'open')
     .get();
   return snapshot.docs.map((doc) => JobModel.fromFirestore(doc)).toList();
   ```

6. **fetchJobById**
   - Method: `.doc().get()`
   - Returns single job document
   ```dart
   final doc = await firestore.collection('jobs').doc(jobId).get();
   if (!doc.exists) throw ServerException('Job not found');
   return JobModel.fromFirestore(doc);
   ```

**Query Optimization:**
- Index on `status` field for open job queries
- Index on `posted_by` field for user's posted jobs
- Composite index on `status` + `created_at` for sorted queries


#### JobRepositoryImpl

**Purpose:** Implements JobRepository interface, coordinates data source and applies business logic.

**Responsibilities:**
- Calls JobRemoteDataSource for Firestore operations
- Applies Haversine distance calculation for proximity filtering
- Sorts results by distance
- Validates ownership for update/delete operations
- Maps exceptions to Failure types

**getNearbyJobs Implementation:**
```dart
Future<Either<Failure, List<JobEntity>>> getNearbyJobs(
  LocationEntity userLocation,
  double radiusKm,
) async {
  try {
    // 1. Get all open jobs from Firestore
    final jobs = await dataSource.fetchAllOpenJobs();
    
    // 2. Filter by distance using Haversine formula
    final nearbyJobs = jobs.where((job) {
      final distance = DistanceCalculator.haversine(
        userLocation.latitude,
        userLocation.longitude,
        job.location.latitude,
        job.location.longitude,
      );
      return distance <= radiusKm;
    }).toList();
    
    // 3. Sort by distance (nearest first)
    nearbyJobs.sort((a, b) {
      final distanceA = DistanceCalculator.haversine(
        userLocation.latitude,
        userLocation.longitude,
        a.location.latitude,
        a.location.longitude,
      );
      final distanceB = DistanceCalculator.haversine(
        userLocation.latitude,
        userLocation.longitude,
        b.location.latitude,
        b.location.longitude,
      );
      return distanceA.compareTo(distanceB);
    });
    
    return Right(nearbyJobs);
  } on ServerException catch (e) {
    return Left(ServerFailure(e.message));
  } catch (e) {
    return Left(ServerFailure(e.toString()));
  }
}
```

**applyToJob Implementation:**
```dart
Future<Either<Failure, void>> applyToJob(String jobId, String userId) async {
  try {
    // 1. Fetch job to validate
    final job = await dataSource.fetchJobById(jobId);
    
    // 2. Validate user is not the owner
    if (job.postedBy == userId) {
      return Left(ValidationFailure('Cannot apply to your own job'));
    }
    
    // 3. Validate user hasn't already applied
    if (job.applicants.contains(userId)) {
      return Left(ValidationFailure('Already applied to this job'));
    }
    
    // 4. Validate job is open
    if (job.status != 'open') {
      return Left(ValidationFailure('Job is no longer accepting applications'));
    }
    
    // 5. Apply to job (uses arrayUnion for concurrency safety)
    await dataSource.applyToJob(jobId, userId);
    
    return const Right(null);
  } on ServerException catch (e) {
    return Left(ServerFailure(e.message));
  } catch (e) {
    return Left(ServerFailure(e.toString()));
  }
}
```

**Error Mapping:**
- ServerException → ServerFailure
- FirebaseException → ServerFailure
- Network errors → NetworkFailure
- Validation errors → ValidationFailure


### Presentation Layer

#### JobBloc

**Events:**
```dart
sealed class JobEvent extends Equatable {}

class AddJobRequested extends JobEvent {
  final JobEntity job;
}

class UpdateJobRequested extends JobEvent {
  final JobEntity job;
}

class DeleteJobRequested extends JobEvent {
  final String jobId;
  final String userId;
}

class ApplyToJobRequested extends JobEvent {
  final String jobId;
  final String userId;
}

class LoadNearbyJobsRequested extends JobEvent {
  final LocationEntity userLocation;
  final double radiusKm;
}

class LoadJobDetailsRequested extends JobEvent {
  final String jobId;
}
```

**States:**
```dart
sealed class JobState extends Equatable {}

class JobInitial extends JobState {}

class JobLoading extends JobState {}

class JobCreated extends JobState {
  final JobEntity job;
}

class JobUpdated extends JobState {
  final JobEntity job;
}

class JobDeleted extends JobState {}

class JobApplied extends JobState {}

class JobsLoaded extends JobState {
  final List<JobEntity> jobs;
}

class JobDetailsLoaded extends JobState {
  final JobEntity job;
}

class JobError extends JobState {
  final String message;
}
```

**BLoC Logic:**
- AddJobRequested → Validates form → Calls AddJobUseCase → Emits JobCreated
- UpdateJobRequested → Validates ownership → Calls UpdateJobUseCase → Emits JobUpdated
- DeleteJobRequested → Validates ownership → Calls DeleteJobUseCase → Emits JobDeleted
- ApplyToJobRequested → Calls ApplyToJobUseCase → Emits JobApplied
- LoadNearbyJobsRequested → Calls GetNearbyJobsUseCase → Emits JobsLoaded
- LoadJobDetailsRequested → Calls GetJobByIdUseCase → Emits JobDetailsLoaded
- Emits JobLoading during async operations
- Emits JobError with user-friendly messages on failures


#### UI Pages

**JobCreationPage:**
- Form with fields:
  - Title (TextFormField, max 100 chars)
  - Description (TextFormField, multiline, max 1000 chars)
  - Budget (BudgetInputField, numeric)
  - Negotiable (Switch/Checkbox)
  - Schedule (TextFormField or TimePicker)
  - Category (JobCategorySelector dropdown)
- Location display (from LocationBloc, read-only)
- Submit button
- Form validation before submission
- Shows loading indicator during creation
- Navigates to job details on success

**JobBrowsingPage:**
- List of JobCard widgets
- Sorted by distance (nearest first)
- Shows distance for each job
- Pull-to-refresh functionality
- Empty state when no jobs found
- Filter options (category, budget range)
- Floating action button to create new job (providers only)
- Requires user location (prompts if not set)

**JobDetailsPage:**
- Displays all job information:
  - Title (headline)
  - Category badge
  - Budget (with negotiable indicator)
  - Schedule
  - Description (full text)
  - Distance from user
  - Applicant count
  - Status badge
  - Posted date
- Action buttons based on user role:
  - Owner: Edit, Delete, Change Status
  - Student: Apply button (if not applied and status is open)
  - Applied: "Applied" badge (disabled button)
- Confirmation dialog for delete action
- Status change dropdown for owner

**JobEditPage:**
- Pre-populated form with existing job data
- Same fields as JobCreationPage
- Cannot edit: location, postedBy, applicants, createdAt
- Update button instead of submit
- Shows loading indicator during update
- Navigates back to details on success
- Validates ownership before allowing edits

**Widgets:**

**JobCard:**
- Compact card displaying job summary
- Shows: title, category, budget, distance
- Negotiable indicator icon
- Status badge (if not open)
- Tap to navigate to details page
- Elevation and rounded corners
- Responsive layout

**JobCategorySelector:**
- Dropdown menu with predefined categories
- Categories: "Home Services", "Tutoring", "Delivery", "Event Help", "Tech Support", "Other"
- Custom styling to match app theme
- Validation for required selection

**BudgetInputField:**
- Numeric text field with currency formatting
- Validates >= 0
- Shows currency symbol (e.g., $)
- Decimal support (2 places)
- Clear button
- Error message for invalid input


## Data Models

### Firestore Schema

#### Jobs Collection

**Collection:** `jobs/`

**Document Structure:**
```json
{
  "id": "auto_generated_id",
  "posted_by": "user_uid",
  "title": "Part-time Delivery Driver Needed",
  "description": "Looking for a reliable driver for weekend deliveries...",
  "budget": 150.0,
  "negotiable": true,
  "schedule": "Saturdays 9 AM - 5 PM",
  "category": "Delivery",
  "location": {
    "latitude": 37.7749,
    "longitude": -122.4194
  },
  "applicants": ["user_id_1", "user_id_2"],
  "status": "open",
  "created_at": "2024-01-15T10:30:00Z",
  "updated_at": "2024-01-15T14:20:00Z"
}
```

**Field Descriptions:**
- `id`: Auto-generated document ID
- `posted_by`: Firebase Auth UID of job creator
- `title`: Job title (max 100 chars)
- `description`: Detailed job description (max 1000 chars)
- `budget`: Payment amount in dollars
- `negotiable`: Boolean indicating if budget is negotiable
- `schedule`: Work schedule as free text
- `category`: Job category from predefined list
- `location`: Embedded object with lat/lng coordinates
- `applicants`: Array of user IDs who applied
- `status`: Current job status ("open", "hired", "closed")
- `created_at`: Timestamp when job was created
- `updated_at`: Timestamp of last modification

**Indexes Required:**
- Single field index on `status` (for open job queries)
- Single field index on `posted_by` (for user's posted jobs)
- Composite index on `status` + `created_at` (for sorted queries)

**Security Rules:**
```javascript
match /jobs/{jobId} {
  // Anyone can read open jobs
  allow read: if resource.data.status == 'open';
  
  // Authenticated users can create jobs
  allow create: if request.auth != null 
    && request.resource.data.posted_by == request.auth.uid;
  
  // Only owner can update/delete
  allow update, delete: if request.auth != null 
    && resource.data.posted_by == request.auth.uid;
  
  // Anyone can apply (add to applicants array)
  allow update: if request.auth != null 
    && request.resource.data.applicants.hasAny([request.auth.uid])
    && resource.data.status == 'open';
}
```


## Error Handling

### Error Types

**Domain Failures:**
```dart
sealed class Failure extends Equatable {
  final String message;
  const Failure(this.message);
}

class ServerFailure extends Failure {
  const ServerFailure(String message) : super(message);
}

class NetworkFailure extends Failure {
  const NetworkFailure(String message) : super(message);
}

class ValidationFailure extends Failure {
  const ValidationFailure(String message) : super(message);
}

class AuthorizationFailure extends Failure {
  const AuthorizationFailure(String message) : super(message);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure(String message) : super(message);
}
```

### Error Flow

1. **Data Layer**: Catches platform exceptions → Throws custom exceptions (ServerException)
2. **Repository**: Catches exceptions → Returns Left(Failure)
3. **UseCase**: Validates input → Passes through Either result
4. **BLoC**: Extracts failure message → Emits JobError state
5. **UI**: Displays user-friendly error message with retry option

### Validation Rules

**Job Creation/Update:**
- Title: Non-empty, max 100 characters
- Description: Non-empty, max 1000 characters
- Budget: >= 0, numeric
- Schedule: Non-empty string
- Category: Must be from predefined list
- Location: Valid latitude (-90 to 90) and longitude (-180 to 180)
- Status: Must be "open", "hired", or "closed"

**Job Application:**
- User must not be the job owner
- User must not have already applied
- Job status must be "open"
- User must be authenticated

**Job Update/Delete:**
- User must be the job owner (postedBy matches current user)
- Job must exist in Firestore

### User-Friendly Error Messages

**Validation Errors:**
- "Title is required and must be less than 100 characters"
- "Budget must be a positive number"
- "Cannot apply to your own job"
- "You have already applied to this job"
- "This job is no longer accepting applications"

**Server Errors:**
- "Failed to load jobs. Please check your connection and try again."
- "Failed to create job. Please try again later."
- "Job not found. It may have been deleted."

**Authorization Errors:**
- "You don't have permission to edit this job"
- "You don't have permission to delete this job"


## Testing Strategy

### Unit Tests

**Domain Layer:**
- **Entities**: Test equality, immutability, validation
  - JobEntity equality with same values
  - JobEntity inequality with different values
  - Immutability of all fields
- **UseCases**: Test validation logic and repository calls with mocks
  - AddJobUseCase validates required fields
  - UpdateJobUseCase validates ownership
  - ApplyToJobUseCase prevents self-application
  - GetNearbyJobsUseCase filters by radius
- **DistanceCalculator**: Already tested in core utils

**Data Layer:**
- **Models**: Test JSON serialization/deserialization
  - JobModel.fromJson() correctly parses all fields
  - JobModel.toJson() correctly serializes all fields
  - JobModel.fromFirestore() handles Firestore timestamps
  - Nested LocationModel serialization
- **Repositories**: Test error mapping and data source coordination
  - Repository maps ServerException to ServerFailure
  - Repository applies distance filtering correctly
  - Repository validates ownership before updates
- **Mock Firestore** for all data source tests

**Presentation Layer:**
- **BLoCs**: Test event handling and state emissions
  - AddJobRequested emits JobLoading then JobCreated
  - LoadNearbyJobsRequested emits JobsLoaded with sorted list
  - ApplyToJobRequested emits JobApplied on success
  - Error events emit JobError with message
- **Mock UseCases** to control test scenarios

### Widget Tests

- **JobCreationPage**: Test form validation and submission
  - Required fields show error when empty
  - Submit button disabled when form invalid
  - Success navigation after creation
- **JobBrowsingPage**: Test list rendering and filtering
  - Displays list of jobs
  - Shows empty state when no jobs
  - Pull-to-refresh triggers reload
- **JobDetailsPage**: Test conditional rendering based on user role
  - Owner sees edit/delete buttons
  - Non-owner sees apply button
  - Applied users see "Applied" badge
- **JobCard**: Test data display and tap interactions
  - Displays all job summary fields
  - Tap navigates to details page

### Integration Tests

- End-to-end job creation and browsing flow
- End-to-end job application flow
- Test proximity search with mock data at various distances
- Test job status changes and their effects

### Test Patterns

**Arrange-Act-Assert:**
```dart
test('should return jobs within 10km radius', () async {
  // Arrange
  final userLocation = LocationEntity(latitude: 37.7749, longitude: -122.4194);
  final nearbyJob = JobModel(...); // 5km away
  final farJob = JobModel(...); // 15km away
  when(mockDataSource.fetchAllOpenJobs())
    .thenAnswer((_) async => [nearbyJob, farJob]);
  
  // Act
  final result = await repository.getNearbyJobs(userLocation, 10.0);
  
  // Assert
  expect(result.isRight(), true);
  final jobs = result.getOrElse(() => []);
  expect(jobs.length, 1);
  expect(jobs.first.id, nearbyJob.id);
});
```


## Dependency Injection Setup

### Injectable Configuration

**Jobs Module:**
```dart
// Data Source
@LazySingleton(as: JobRemoteDataSource)
class JobRemoteDataSourceImpl implements JobRemoteDataSource {
  final FirebaseFirestore firestore;
  
  JobRemoteDataSourceImpl(this.firestore);
}

// Repository
@LazySingleton(as: JobRepository)
class JobRepositoryImpl implements JobRepository {
  final JobRemoteDataSource dataSource;
  
  JobRepositoryImpl(this.dataSource);
}

// UseCases
@lazySingleton
class AddJobUseCase {
  final JobRepository repository;
  
  AddJobUseCase(this.repository);
}

@lazySingleton
class UpdateJobUseCase {
  final JobRepository repository;
  
  UpdateJobUseCase(this.repository);
}

@lazySingleton
class DeleteJobUseCase {
  final JobRepository repository;
  
  DeleteJobUseCase(this.repository);
}

@lazySingleton
class ApplyToJobUseCase {
  final JobRepository repository;
  
  ApplyToJobUseCase(this.repository);
}

@lazySingleton
class GetNearbyJobsUseCase {
  final JobRepository repository;
  
  GetNearbyJobsUseCase(this.repository);
}

@lazySingleton
class GetJobByIdUseCase {
  final JobRepository repository;
  
  GetJobByIdUseCase(this.repository);
}

// BLoC
@injectable
class JobBloc extends Bloc<JobEvent, JobState> {
  final AddJobUseCase addJobUseCase;
  final UpdateJobUseCase updateJobUseCase;
  final DeleteJobUseCase deleteJobUseCase;
  final ApplyToJobUseCase applyToJobUseCase;
  final GetNearbyJobsUseCase getNearbyJobsUseCase;
  final GetJobByIdUseCase getJobByIdUseCase;
  
  JobBloc({
    required this.addJobUseCase,
    required this.updateJobUseCase,
    required this.deleteJobUseCase,
    required this.applyToJobUseCase,
    required this.getNearbyJobsUseCase,
    required this.getJobByIdUseCase,
  }) : super(JobInitial());
}
```

### Package Dependencies

No new dependencies required. Uses existing packages:
```yaml
dependencies:
  # Already in project
  firebase_core: ^4.2.1
  cloud_firestore: ^6.1.0
  flutter_bloc: ^8.1.6
  equatable: ^2.0.5
  get_it: ^8.0.2
  injectable: ^2.5.0
  dartz: ^0.10.1
  json_annotation: ^4.9.0
  go_router: ^14.6.2

dev_dependencies:
  json_serializable: ^6.8.0
  build_runner: ^2.4.13
```

### Initialization

Jobs module will be automatically registered when running:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

The injectable annotations will be picked up by the existing injection configuration.


## Navigation Integration

### go_router Configuration

Add to existing router configuration:

```dart
// In lib/config/router/app_router.dart

final router = GoRouter(
  routes: [
    // ... existing routes
    
    // Jobs routes
    GoRoute(
      path: '/jobs',
      builder: (context, state) => const JobBrowsingPage(),
    ),
    GoRoute(
      path: '/jobs/create',
      builder: (context, state) => const JobCreationPage(),
    ),
    GoRoute(
      path: '/jobs/:id',
      builder: (context, state) {
        final jobId = state.pathParameters['id']!;
        return JobDetailsPage(jobId: jobId);
      },
    ),
    GoRoute(
      path: '/jobs/edit/:id',
      builder: (context, state) {
        final jobId = state.pathParameters['id']!;
        return JobEditPage(jobId: jobId);
      },
    ),
  ],
);
```

### Navigation Flow

1. **HomePage** → "Browse Jobs" button → `/jobs` (JobBrowsingPage)
2. **JobBrowsingPage** → FAB "Create Job" → `/jobs/create` (JobCreationPage)
3. **JobBrowsingPage** → Tap JobCard → `/jobs/:id` (JobDetailsPage)
4. **JobDetailsPage** → "Edit" button (owner only) → `/jobs/edit/:id` (JobEditPage)
5. **JobCreationPage** → Submit success → `/jobs/:id` (JobDetailsPage)
6. **JobEditPage** → Update success → `/jobs/:id` (JobDetailsPage)
7. **JobDetailsPage** → Delete success → `/jobs` (JobBrowsingPage)

### Navigation Examples

```dart
// Navigate to job browsing
context.go('/jobs');

// Navigate to job creation
context.push('/jobs/create');

// Navigate to job details
context.push('/jobs/${job.id}');

// Navigate to job edit
context.push('/jobs/edit/${job.id}');

// Navigate back
context.pop();
```


## API Notes

### Firestore Operations Summary

#### 1. Create Job

**Collection:** `jobs/`  
**Method:** `.add()`

**Purpose:** Create a new job posting

**Flow:**
1. User fills out job creation form
2. JobBloc emits AddJobRequested event
3. AddJobUseCase validates job data
4. JobRepositoryImpl calls JobRemoteDataSource.createJob()
5. DataSource calls Firestore `.add()` with job data
6. Firestore generates auto-ID and returns document reference
7. DataSource returns JobModel with generated ID
8. Repository wraps in Right() and returns
9. BLoC emits JobCreated state
10. UI navigates to job details page

**Code:**
```dart
final docRef = await firestore.collection('jobs').add(job.toFirestore());
return job.copyWith(id: docRef.id);
```

#### 2. Update Job

**Collection:** `jobs/{jobId}`  
**Method:** `.update()`

**Purpose:** Update existing job details

**Flow:**
1. Owner edits job and submits changes
2. JobBloc emits UpdateJobRequested event
3. UpdateJobUseCase validates ownership and data
4. JobRepositoryImpl calls JobRemoteDataSource.updateJob()
5. DataSource calls Firestore `.update()` with updated fields
6. Repository wraps in Right() and returns
7. BLoC emits JobUpdated state
8. UI shows success message and navigates back

**Code:**
```dart
await firestore.collection('jobs').doc(job.id).update(job.toFirestore());
```

#### 3. Delete Job

**Collection:** `jobs/{jobId}`  
**Method:** `.delete()`

**Purpose:** Remove job posting

**Flow:**
1. Owner confirms deletion
2. JobBloc emits DeleteJobRequested event
3. DeleteJobUseCase validates ownership
4. JobRepositoryImpl calls JobRemoteDataSource.deleteJob()
5. DataSource calls Firestore `.delete()`
6. Repository wraps in Right() and returns
7. BLoC emits JobDeleted state
8. UI navigates back to job browsing page

**Code:**
```dart
await firestore.collection('jobs').doc(jobId).delete();
```

#### 4. Apply to Job

**Collection:** `jobs/{jobId}`  
**Method:** `.update()` with `FieldValue.arrayUnion`

**Purpose:** Add user to job applicants list (concurrency-safe)

**Flow:**
1. Student taps "Apply" button
2. JobBloc emits ApplyToJobRequested event
3. ApplyToJobUseCase validates (not owner, not already applied, status is open)
4. JobRepositoryImpl fetches job and validates
5. DataSource calls Firestore `.update()` with arrayUnion
6. Firestore atomically adds userId to applicants array
7. Repository wraps in Right() and returns
8. BLoC emits JobApplied state
9. UI shows success message and updates button to "Applied"

**Code:**
```dart
await firestore.collection('jobs').doc(jobId).update({
  'applicants': FieldValue.arrayUnion([userId]),
  'updated_at': FieldValue.serverTimestamp(),
});
```

**Why arrayUnion?**
- Prevents duplicate entries automatically
- Atomic operation (concurrency-safe)
- No need for transactions for simple array additions

#### 5. Fetch Nearby Jobs (Radius Query)

**Collection:** `jobs/`  
**Method:** `.where()` + client-side filtering

**Purpose:** Get jobs within 10 km radius of user location

**Flow:**
1. User opens job browsing page
2. JobBloc emits LoadNearbyJobsRequested with user location
3. GetNearbyJobsUseCase calls JobRepository.getNearbyJobs()
4. JobRepositoryImpl calls JobRemoteDataSource.fetchAllOpenJobs()
5. DataSource queries Firestore for all open jobs
6. Repository applies Haversine distance calculation to filter by radius
7. Repository sorts jobs by distance (nearest first)
8. Repository wraps in Right() and returns
9. BLoC emits JobsLoaded state
10. UI displays list of nearby jobs

**Code:**
```dart
// Step 1: Fetch all open jobs from Firestore
final snapshot = await firestore
  .collection('jobs')
  .where('status', isEqualTo: 'open')
  .get();

final jobs = snapshot.docs.map((doc) => JobModel.fromFirestore(doc)).toList();

// Step 2: Filter by distance (client-side)
final nearbyJobs = jobs.where((job) {
  final distance = DistanceCalculator.haversine(
    userLocation.latitude,
    userLocation.longitude,
    job.location.latitude,
    job.location.longitude,
  );
  return distance <= radiusKm;
}).toList();

// Step 3: Sort by distance
nearbyJobs.sort((a, b) {
  final distanceA = DistanceCalculator.haversine(...);
  final distanceB = DistanceCalculator.haversine(...);
  return distanceA.compareTo(distanceB);
});
```

**Why client-side filtering?**
- Firestore doesn't support native geo-queries without geohashing
- For MVP with limited data, client-side filtering is acceptable
- Can be optimized later with geohashing or GeoFlutterFire package

**Haversine Formula:**
```dart
distance = 6371 * 2 * asin(sqrt(
  sin((lat2 - lat1) / 2)^2 + 
  cos(lat1) * cos(lat2) * sin((lon2 - lon1) / 2)^2
))
```
- Returns distance in kilometers
- Accurate for distances up to ~500 km
- Already implemented in `lib/core/utils/distance_calculator.dart`

#### 6. Fetch Job by ID

**Collection:** `jobs/{jobId}`  
**Method:** `.doc().get()`

**Purpose:** Get single job details

**Flow:**
1. User taps on job card
2. JobBloc emits LoadJobDetailsRequested with jobId
3. GetJobByIdUseCase calls JobRepository.getJobById()
4. JobRepositoryImpl calls JobRemoteDataSource.fetchJobById()
5. DataSource calls Firestore `.doc().get()`
6. DataSource converts document to JobModel
7. Repository wraps in Right() and returns
8. BLoC emits JobDetailsLoaded state
9. UI displays full job details

**Code:**
```dart
final doc = await firestore.collection('jobs').doc(jobId).get();
if (!doc.exists) {
  throw ServerException('Job not found');
}
return JobModel.fromFirestore(doc);
```

### Data Flow Chain

**Complete flow from UI to Firestore and back:**

```
UI (JobBrowsingPage)
  ↓ user action
JobBloc (LoadNearbyJobsRequested event)
  ↓ calls
GetNearbyJobsUseCase
  ↓ calls
JobRepository (interface)
  ↓ implemented by
JobRepositoryImpl
  ↓ calls
JobRemoteDataSource (interface)
  ↓ implemented by
JobRemoteDataSourceImpl
  ↓ calls
Firestore.collection('jobs').where('status', isEqualTo: 'open').get()
  ↓ returns
QuerySnapshot
  ↓ converts to
List<JobModel>
  ↓ returns to
JobRepositoryImpl (applies distance filter & sort)
  ↓ returns
Either<Failure, List<JobEntity>>
  ↓ returns to
GetNearbyJobsUseCase
  ↓ returns to
JobBloc
  ↓ emits
JobsLoaded(jobs)
  ↓ updates
UI (displays list of jobs)
```

### Performance Considerations

**Current Approach:**
- Fetch all open jobs, filter client-side
- Acceptable for MVP with <1000 jobs
- Simple implementation, no additional packages

**Future Optimizations (if needed):**
1. **Geohashing**: Store geohash field in job documents
   - Query by geohash prefix for approximate location
   - Reduces documents fetched from Firestore
   - Requires GeoFlutterFire or similar package

2. **Pagination**: Implement cursor-based pagination
   - Fetch jobs in batches (e.g., 20 at a time)
   - Reduces initial load time
   - Better for large datasets

3. **Caching**: Cache job results locally
   - Reduce Firestore reads
   - Faster subsequent loads
   - Requires cache invalidation strategy

4. **Composite Queries**: Use Firestore composite indexes
   - Query by category + status for better filtering
   - Reduces documents to process client-side

