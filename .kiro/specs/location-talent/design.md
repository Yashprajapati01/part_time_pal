# Location and Talent Feature Design Document

## Overview

The Location and Talent feature implements a comprehensive service discovery system that enables users to share their geographic location and create discoverable talent profiles for part-time services. The system uses GPS-based location capture, manual map selection, and proximity-based search with a 10-kilometer radius using the Haversine formula.

The feature follows Clean Architecture principles with clear separation between domain, data, and presentation layers. It uses BLoC for state management, get_it + injectable for dependency injection, and Firebase Firestore for data persistence. The Location module provides the foundation for geographic positioning, while the Talent module builds upon it to enable service discovery.

## Architecture

### Layer Structure

```
lib/features/
├── location/
│   ├── domain/
│   │   ├── entities/
│   │   │   └── location_entity.dart
│   │   ├── repositories/
│   │   │   └── location_repository.dart
│   │   └── usecases/
│   │       ├── get_current_location_usecase.dart
│   │       ├── save_user_location_usecase.dart
│   │       └── get_user_location_usecase.dart
│   ├── data/
│   │   ├── models/
│   │   │   └── location_model.dart
│   │   ├── datasources/
│   │   │   ├── location_remote_data_source.dart
│   │   │   └── location_service.dart
│   │   └── repositories/
│   │       └── location_repository_impl.dart
│   └── presentation/
│       ├── bloc/
│       │   ├── location_bloc.dart
│       │   ├── location_event.dart
│       │   └── location_state.dart
│       ├── pages/
│       │   ├── location_setup_page.dart
│       │   └── manual_location_picker_page.dart
│       └── widgets/
│           ├── location_map_widget.dart
│           └── location_permission_dialog.dart
├── talent/
│   ├── domain/
│   │   ├── entities/
│   │   │   ├── talent_entity.dart
│   │   │   ├── availability_entity.dart
│   │   │   └── price_range_entity.dart
│   │   ├── repositories/
│   │   │   └── talent_repository.dart
│   │   └── usecases/
│   │       ├── add_talent_usecase.dart
│   │       ├── update_talent_usecase.dart
│   │       ├── get_nearby_talents_usecase.dart
│   │       ├── get_user_talents_usecase.dart
│   │       └── toggle_talent_status_usecase.dart
│   ├── data/
│   │   ├── models/
│   │   │   ├── talent_model.dart
│   │   │   ├── availability_model.dart
│   │   │   └── price_range_model.dart
│   │   ├── datasources/
│   │   │   └── talent_remote_data_source.dart
│   │   └── repositories/
│   │       └── talent_repository_impl.dart
│   └── presentation/
│       ├── bloc/
│       │   ├── talent_bloc.dart
│       │   ├── talent_event.dart
│       │   └── talent_state.dart
│       ├── pages/
│       │   ├── add_talent_page.dart
│       │   ├── edit_talent_page.dart
│       │   └── nearby_talents_page.dart
│       └── widgets/
│           ├── talent_card.dart
│           ├── talent_form.dart
│           └── availability_picker.dart
└── core/
    └── utils/
        └── distance_calculator.dart
```

### Dependency Flow

```
Presentation → Domain ← Data
     ↓           ↓        ↓
   BLoC     UseCases  Repository
     ↓           ↓        ↓
  Widgets      ↓    DataSource
               ↓         ↓
          Repository  Firebase/GPS
```

**Key Principles:**
- Presentation depends only on Domain (UseCases)
- Data implements Domain contracts (Repository interfaces)
- Domain has no dependencies on outer layers
- Location module is independent of Talent module
- Talent module depends on Location entities for geographic data
- All dependencies point inward

## Components and Interfaces

### Location Module - Domain Layer

#### LocationEntity
```dart
class LocationEntity {
  final double latitude;
  final double longitude;
  final DateTime? timestamp;
}
```

**Purpose:** Pure domain model representing geographic coordinates. Immutable value object.

#### LocationRepository (Abstract)
```dart
abstract class LocationRepository {
  Future<Either<Failure, LocationEntity>> getCurrentLocation();
  Future<Either<Failure, void>> saveUserLocation(String userId, LocationEntity location);
  Future<Either<Failure, LocationEntity>> getUserLocation(String userId);
}
```

**Purpose:** Defines the contract for location operations. Returns `Either` type for functional error handling.

#### UseCases

**GetCurrentLocationUseCase:**
- Requests device GPS coordinates
- Handles permission checks
- Returns LocationEntity with current position

**SaveUserLocationUseCase:**
- Validates location data
- Calls repository.saveUserLocation()
- Updates Firestore user document

**GetUserLocationUseCase:**
- Retrieves saved location from Firestore
- Returns cached location if available
- Handles missing location scenarios

### Location Module - Data Layer

#### LocationModel
```dart
@JsonSerializable(fieldRename: FieldRename.snake)
class LocationModel extends LocationEntity {
  LocationModel({
    required double latitude,
    required double longitude,
    DateTime? timestamp,
  }) : super(latitude: latitude, longitude: longitude, timestamp: timestamp);
  
  factory LocationModel.fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson();
  
  factory LocationModel.fromFirestore(Map<String, dynamic> data);
  Map<String, dynamic> toFirestore();
}
```

**Purpose:** Serializable model extending domain entity. Handles JSON/Firestore conversion.

#### LocationService

**Interface:**
```dart
abstract class LocationService {
  Future<LocationModel> getCurrentPosition();
  Future<bool> requestPermission();
  Future<bool> checkPermission();
}
```

**Implementation:**
- Uses geolocator package for GPS access
- Handles location permissions (Android/iOS)
- Throws LocationPermissionException if denied
- Throws LocationServiceException if GPS disabled
- Returns high-accuracy coordinates (6+ decimal places)

**Key Operations:**
1. **requestPermission**: Checks current status → Requests if needed → Returns result
2. **getCurrentPosition**: Validates permission → Gets GPS coordinates → Returns LocationModel
3. **checkPermission**: Returns current permission status without requesting

#### LocationRemoteDataSource

**Interface:**
```dart
abstract class LocationRemoteDataSource {
  Future<void> saveLocation(String userId, LocationModel location);
  Future<LocationModel> getLocation(String userId);
}
```

**Implementation:**
- Uses FirebaseFirestore for persistence
- Stores location at `users/{userId}/location` subcollection or field
- Throws ServerException on Firestore errors
- Implements caching for offline access

**Firestore Operations:**
1. **saveLocation**: Updates `users/{userId}` document with location field
2. **getLocation**: Reads location field from user document

#### LocationRepositoryImpl

**Purpose:** Implements LocationRepository interface, coordinates between LocationService and LocationRemoteDataSource.

**Responsibilities:**
- Calls LocationService for GPS operations
- Calls LocationRemoteDataSource for Firestore operations
- Catches exceptions and maps to Failure types
- Returns Either<Failure, T> for all operations

**Error Mapping:**
- LocationPermissionException → PermissionFailure
- LocationServiceException → ServiceFailure
- FirebaseException → ServerFailure
- Network errors → NetworkFailure

### Location Module - Presentation Layer

#### LocationBloc

**Events:**
```dart
sealed class LocationEvent extends Equatable {}

class GetCurrentLocationRequested extends LocationEvent {}

class ManualLocationSelected extends LocationEvent {
  final double latitude;
  final double longitude;
}

class SaveLocationRequested extends LocationEvent {
  final LocationEntity location;
}

class LoadUserLocationRequested extends LocationEvent {
  final String userId;
}
```

**States:**
```dart
sealed class LocationState extends Equatable {}

class LocationInitial extends LocationState {}

class LocationLoading extends LocationState {}

class LocationLoaded extends LocationState {
  final LocationEntity location;
}

class LocationSaved extends LocationState {}

class LocationFailure extends LocationState {
  final String message;
}
```

**BLoC Logic:**
- GetCurrentLocationRequested → Calls GetCurrentLocationUseCase → Emits LocationLoaded
- ManualLocationSelected → Creates LocationEntity → Emits LocationLoaded
- SaveLocationRequested → Calls SaveUserLocationUseCase → Emits LocationSaved
- LoadUserLocationRequested → Calls GetUserLocationUseCase → Emits LocationLoaded
- Handles permission errors with user-friendly messages
- Emits loading states during async operations

#### UI Pages

**LocationSetupPage:**
- Two options: "Use Current Location" and "Pick Manually"
- Shows loading indicator during GPS fetch
- Displays selected location coordinates
- Save button to persist location
- Permission dialog if GPS access denied

**ManualLocationPickerPage:**
- Interactive map widget (Google Maps or similar)
- Tap to select location
- Shows marker at selected position
- Confirm button to return coordinates
- Cancel button to go back

### Talent Module - Domain Layer

#### TalentEntity
```dart
class TalentEntity {
  final String id;
  final String userId;
  final String category;
  final String subCategory;
  final String description;
  final AvailabilityEntity availability;
  final PriceRangeEntity priceRange;
  final LocationEntity location;
  final List<String> mediaUrls;
  final String status; // "active" or "inactive"
  final DateTime createdAt;
}
```

**Purpose:** Core domain model for talent profiles. Aggregates location, availability, and pricing.

#### AvailabilityEntity
```dart
class AvailabilityEntity {
  final String weekdays;
  final String weekends;
}
```

**Purpose:** Value object representing service availability schedule.

#### PriceRangeEntity
```dart
class PriceRangeEntity {
  final double min;
  final double max;
}
```

**Purpose:** Value object representing service pricing boundaries. Validates min <= max.

#### TalentRepository (Abstract)
```dart
abstract class TalentRepository {
  Future<Either<Failure, TalentEntity>> addTalent(TalentEntity talent);
  Future<Either<Failure, TalentEntity>> updateTalent(TalentEntity talent);
  Future<Either<Failure, List<TalentEntity>>> getNearbyTalents(
    LocationEntity userLocation,
    double radiusKm,
  );
  Future<Either<Failure, List<TalentEntity>>> getUserTalents(String userId);
  Future<Either<Failure, void>> toggleTalentStatus(String talentId, String status);
}
```

**Purpose:** Defines contract for talent operations including proximity-based search.

#### UseCases

**AddTalentUseCase:**
- Validates all required fields
- Validates price range (min <= max)
- Calls repository.addTalent()
- Returns created TalentEntity with generated ID

**UpdateTalentUseCase:**
- Validates ownership (userId matches)
- Validates updated fields
- Calls repository.updateTalent()
- Preserves createdAt timestamp

**GetNearbyTalentsUseCase:**
- Accepts LocationEntity and radius (default 10km)
- Calls repository.getNearbyTalents()
- Returns sorted list by distance
- Filters only "active" talents

**GetUserTalentsUseCase:**
- Retrieves all talents for a specific user
- Returns both active and inactive talents
- Used for profile management

**ToggleTalentStatusUseCase:**
- Validates ownership
- Toggles between "active" and "inactive"
- Calls repository.toggleTalentStatus()

### Talent Module - Data Layer

#### TalentModel
```dart
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class TalentModel extends TalentEntity {
  TalentModel({
    required String id,
    required String userId,
    required String category,
    required String subCategory,
    required String description,
    required AvailabilityModel availability,
    required PriceRangeModel priceRange,
    required LocationModel location,
    required List<String> mediaUrls,
    required String status,
    required DateTime createdAt,
  }) : super(...);
  
  factory TalentModel.fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson();
  
  factory TalentModel.fromFirestore(DocumentSnapshot doc);
  Map<String, dynamic> toFirestore();
}
```

**Purpose:** Serializable model with nested objects (availability, priceRange, location). Uses explicitToJson for nested serialization.

#### AvailabilityModel & PriceRangeModel
```dart
@JsonSerializable(fieldRename: FieldRename.snake)
class AvailabilityModel extends AvailabilityEntity {
  factory AvailabilityModel.fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson();
}

@JsonSerializable(fieldRename: FieldRename.snake)
class PriceRangeModel extends PriceRangeEntity {
  factory PriceRangeModel.fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson();
}
```

**Purpose:** Serializable value objects for nested data structures.

#### TalentRemoteDataSource

**Interface:**
```dart
abstract class TalentRemoteDataSource {
  Future<TalentModel> addTalent(TalentModel talent);
  Future<TalentModel> updateTalent(TalentModel talent);
  Future<List<TalentModel>> getAllActiveTalents();
  Future<List<TalentModel>> getUserTalents(String userId);
  Future<void> updateTalentStatus(String talentId, String status);
}
```

**Implementation:**
- Uses FirebaseFirestore for CRUD operations
- Collection: `talents/`
- Document ID: Auto-generated by Firestore
- Throws ServerException on Firestore errors

**Key Operations:**
1. **addTalent**: Creates document with auto-ID → Returns model with ID
2. **updateTalent**: Updates existing document → Validates ownership in repository
3. **getAllActiveTalents**: Queries where status == "active" → Returns all (filtering by distance happens in repository)
4. **getUserTalents**: Queries where userId == {userId} → Returns all statuses

**Query Optimization:**
- Index on `status` field for active talent queries
- Index on `userId` field for user talent queries
- Composite index on `status` + `userId` for combined queries

#### TalentRepositoryImpl

**Purpose:** Implements TalentRepository, coordinates data source and applies business logic.

**Responsibilities:**
- Calls TalentRemoteDataSource for Firestore operations
- Applies Haversine distance calculation for proximity filtering
- Sorts results by distance
- Validates ownership for update/delete operations
- Maps exceptions to Failure types

**getNearbyTalents Implementation:**
```dart
Future<Either<Failure, List<TalentEntity>>> getNearbyTalents(
  LocationEntity userLocation,
  double radiusKm,
) async {
  try {
    // 1. Get all active talents from Firestore
    final talents = await dataSource.getAllActiveTalents();
    
    // 2. Filter by distance using Haversine formula
    final nearbyTalents = talents.where((talent) {
      final distance = DistanceCalculator.haversine(
        userLocation.latitude,
        userLocation.longitude,
        talent.location.latitude,
        talent.location.longitude,
      );
      return distance <= radiusKm;
    }).toList();
    
    // 3. Sort by distance (nearest first)
    nearbyTalents.sort((a, b) {
      final distanceA = DistanceCalculator.haversine(...);
      final distanceB = DistanceCalculator.haversine(...);
      return distanceA.compareTo(distanceB);
    });
    
    return Right(nearbyTalents);
  } catch (e) {
    return Left(ServerFailure(e.toString()));
  }
}
```

**Note:** This approach fetches all active talents and filters client-side. For scalability with large datasets, consider:
- Geohashing for server-side proximity queries
- Pagination with limit/offset
- Caching frequently accessed results

### Core Utilities

#### DistanceCalculator

**Purpose:** Provides Haversine formula implementation for calculating distances between geographic coordinates.

```dart
class DistanceCalculator {
  static const double earthRadiusKm = 6371.0;
  
  static double haversine(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) * cos(_toRadians(lat2)) *
        sin(dLon / 2) * sin(dLon / 2);
    
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    
    return earthRadiusKm * c;
  }
  
  static double _toRadians(double degrees) {
    return degrees * pi / 180;
  }
}
```

**Returns:** Distance in kilometers between two points.

### Talent Module - Presentation Layer

#### TalentBloc

**Events:**
```dart
sealed class TalentEvent extends Equatable {}

class AddTalentRequested extends TalentEvent {
  final TalentEntity talent;
}

class UpdateTalentRequested extends TalentEvent {
  final TalentEntity talent;
}

class LoadNearbyTalentsRequested extends TalentEvent {
  final LocationEntity userLocation;
  final double radiusKm;
}

class LoadUserTalentsRequested extends TalentEvent {
  final String userId;
}

class ToggleTalentStatusRequested extends TalentEvent {
  final String talentId;
  final String newStatus;
}
```

**States:**
```dart
sealed class TalentState extends Equatable {}

class TalentInitial extends TalentState {}

class TalentLoading extends TalentState {}

class TalentAdded extends TalentState {
  final TalentEntity talent;
}

class TalentUpdated extends TalentState {
  final TalentEntity talent;
}

class TalentsLoaded extends TalentState {
  final List<TalentEntity> talents;
}

class TalentFailure extends TalentState {
  final String message;
}
```

**BLoC Logic:**
- AddTalentRequested → Validates form → Calls AddTalentUseCase → Emits TalentAdded
- UpdateTalentRequested → Validates ownership → Calls UpdateTalentUseCase → Emits TalentUpdated
- LoadNearbyTalentsRequested → Calls GetNearbyTalentsUseCase → Emits TalentsLoaded
- LoadUserTalentsRequested → Calls GetUserTalentsUseCase → Emits TalentsLoaded
- ToggleTalentStatusRequested → Calls ToggleTalentStatusUseCase → Reloads talents
- Emits loading states during async operations
- Emits failure states with user-friendly messages

#### UI Pages

**AddTalentPage:**
- Form with fields: category, subCategory, description
- Availability picker (weekdays, weekends)
- Price range inputs (min, max)
- Location display (from LocationBloc)
- Media upload section (optional)
- Submit button
- Form validation before submission

**EditTalentPage:**
- Pre-populated form with existing talent data
- Same fields as AddTalentPage
- Update button instead of submit
- Delete/deactivate option
- Validates ownership before allowing edits

**NearbyTalentsPage:**
- List of TalentCard widgets
- Sorted by distance (nearest first)
- Shows distance for each talent
- Pull-to-refresh functionality
- Empty state when no talents found
- Filter options (category, price range)

**Widgets:**

**TalentCard:**
- Displays talent summary (category, description)
- Shows distance from user
- Displays price range
- Shows availability indicators
- Tap to view full details
- Media thumbnail if available

**TalentForm:**
- Reusable form component for add/edit
- Input validation
- Category dropdown
- Availability time pickers
- Price range number inputs

**AvailabilityPicker:**
- Custom widget for selecting availability
- Separate inputs for weekdays and weekends
- Time range selection
- Visual representation of schedule

## Data Models

### Firestore Schema

#### Location Data (in users collection)

**Collection:** `users/`

**Document Structure:**
```json
{
  "id": "user_uid",
  "email": "user@example.com",
  "created_at": "2024-01-15T10:30:00Z",
  "location": {
    "latitude": 37.7749,
    "longitude": -122.4194,
    "timestamp": "2024-01-15T14:20:00Z"
  }
}
```

**Field Mapping:**
- Dart: `location.latitude` (camelCase)
- Firestore: `location.latitude` (camelCase for nested objects)
- Location is embedded in user document for efficient access

#### Talent Data

**Collection:** `talents/`

**Document Structure:**
```json
{
  "id": "auto_generated_id",
  "user_id": "user_uid",
  "category": "Home Services",
  "sub_category": "Plumbing",
  "description": "Experienced plumber available for repairs",
  "availability": {
    "weekdays": "9 AM - 5 PM",
    "weekends": "10 AM - 2 PM"
  },
  "price_range": {
    "min": 50.0,
    "max": 150.0
  },
  "location": {
    "latitude": 37.7749,
    "longitude": -122.4194
  },
  "media_urls": [
    "https://storage.googleapis.com/...",
    "https://storage.googleapis.com/..."
  ],
  "status": "active",
  "created_at": "2024-01-15T10:30:00Z"
}
```

**Field Mapping:**
- Dart: `userId`, `subCategory`, `priceRange`, `mediaUrls`, `createdAt` (camelCase)
- Firestore: `user_id`, `sub_category`, `price_range`, `media_urls`, `created_at` (snake_case)
- Handled by json_serializable with fieldRename: FieldRename.snake

**Indexes Required:**
- Single field index on `status` (for active talent queries)
- Single field index on `user_id` (for user talent queries)
- Composite index on `status` + `created_at` (for sorted active talents)

## Error Handling

### Error Types

**Domain Failures:**
```dart
sealed class Failure extends Equatable {
  final String message;
}

class ServerFailure extends Failure {}
class NetworkFailure extends Failure {}
class PermissionFailure extends Failure {}
class ServiceFailure extends Failure {}
class ValidationFailure extends Failure {}
class AuthorizationFailure extends Failure {}
```

### Error Flow

1. **Data Layer**: Catches platform exceptions → Throws custom exceptions
2. **Repository**: Catches exceptions → Returns Left(Failure)
3. **UseCase**: Validates input → Passes through Either result
4. **BLoC**: Extracts failure message → Emits Failure state
5. **UI**: Displays user-friendly error message with retry option

### Validation Rules

**Location:**
- Latitude: -90 to 90 degrees
- Longitude: -180 to 180 degrees
- Validated in LocationEntity constructor

**Talent:**
- Category: Non-empty string, max 50 characters
- SubCategory: Non-empty string, max 50 characters
- Description: Non-empty string, max 500 characters
- Price range: min >= 0, max >= min
- Availability: Non-empty strings
- Status: Must be "active" or "inactive"
- Validated in UseCases before repository calls

## Testing Strategy

### Unit Tests

**Domain Layer:**
- Entities: Test equality, immutability, validation
- UseCases: Test validation logic and repository calls with mocks
- DistanceCalculator: Test Haversine formula with known coordinates

**Data Layer:**
- Models: Test JSON serialization/deserialization
- Repositories: Test error mapping and data source coordination
- Mock Firestore and GPS services

**Presentation Layer:**
- BLoCs: Test event handling and state emissions
- Mock UseCases to control test scenarios

### Widget Tests

- LocationSetupPage: Test GPS button and manual selection navigation
- AddTalentPage: Test form validation and submission
- NearbyTalentsPage: Test list rendering and filtering
- TalentCard: Test data display and tap interactions

### Integration Tests

- End-to-end location capture and save flow
- End-to-end talent creation and discovery flow
- Test proximity search with mock data at various distances

### Test Patterns

**Arrange-Act-Assert:**
```dart
test('should return talents within 10km radius', () async {
  // Arrange
  final userLocation = LocationEntity(latitude: 37.7749, longitude: -122.4194);
  final nearbyTalent = TalentModel(...); // 5km away
  final farTalent = TalentModel(...); // 15km away
  when(mockDataSource.getAllActiveTalents())
    .thenAnswer((_) async => [nearbyTalent, farTalent]);
  
  // Act
  final result = await repository.getNearbyTalents(userLocation, 10.0);
  
  // Assert
  expect(result.isRight(), true);
  final talents = result.getOrElse(() => []);
  expect(talents.length, 1);
  expect(talents.first.id, nearbyTalent.id);
});
```

## Dependency Injection Setup

### Injectable Configuration

**Location Module:**
```dart
// Location Service
@lazySingleton
class LocationService {
  final Geolocator geolocator;
}

// Data Source
@LazySingleton(as: LocationRemoteDataSource)
class LocationRemoteDataSourceImpl implements LocationRemoteDataSource {}

// Repository
@LazySingleton(as: LocationRepository)
class LocationRepositoryImpl implements LocationRepository {}

// UseCases
@lazySingleton
class GetCurrentLocationUseCase {}

@lazySingleton
class SaveUserLocationUseCase {}

@lazySingleton
class GetUserLocationUseCase {}

// BLoC
@injectable
class LocationBloc extends Bloc<LocationEvent, LocationState> {}
```

**Talent Module:**
```dart
// Data Source
@LazySingleton(as: TalentRemoteDataSource)
class TalentRemoteDataSourceImpl implements TalentRemoteDataSource {}

// Repository
@LazySingleton(as: TalentRepository)
class TalentRepositoryImpl implements TalentRepository {}

// UseCases
@lazySingleton
class AddTalentUseCase {}

@lazySingleton
class UpdateTalentUseCase {}

@lazySingleton
class GetNearbyTalentsUseCase {}

@lazySingleton
class GetUserTalentsUseCase {}

@lazySingleton
class ToggleTalentStatusUseCase {}

// BLoC
@injectable
class TalentBloc extends Bloc<TalentEvent, TalentState> {}
```

### Package Dependencies

Add to `pubspec.yaml`:
```yaml
dependencies:
  # Location services
  geolocator: ^11.0.0
  google_maps_flutter: ^2.5.0  # For manual location picker
  
  # Existing dependencies
  firebase_core: ^4.2.1
  cloud_firestore: ^6.1.0
  flutter_bloc: ^8.1.6
  equatable: ^2.0.5
  get_it: ^8.0.2
  injectable: ^2.5.0
  dartz: ^0.10.1
  json_annotation: ^4.9.0
  go_router: ^14.6.2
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
    // Existing routes
    GoRoute(
      path: '/',
      builder: (context, state) => const AuthGate(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomePage(),
    ),
    
    // Location routes
    GoRoute(
      path: '/location-setup',
      builder: (context, state) => const LocationSetupPage(),
    ),
    GoRoute(
      path: '/location-picker',
      builder: (context, state) => const ManualLocationPickerPage(),
    ),
    
    // Talent routes
    GoRoute(
      path: '/talents/nearby',
      builder: (context, state) => const NearbyTalentsPage(),
    ),
    GoRoute(
      path: '/talents/add',
      builder: (context, state) => const AddTalentPage(),
    ),
    GoRoute(
      path: '/talents/edit/:id',
      builder: (context, state) {
        final talentId = state.pathParameters['id']!;
        return EditTalentPage(talentId: talentId);
      },
    ),
  ],
);
```

**Navigation Flow:**
1. User signs in → HomePage
2. HomePage → "Set Location" button → LocationSetupPage
3. LocationSetupPage → "Pick Manually" → ManualLocationPickerPage
4. HomePage → "Find Talents" → NearbyTalentsPage
5. HomePage → "Add Talent" → AddTalentPage
6. TalentCard tap → EditTalentPage (if owner)

## API Notes

### Location Module API Operations

#### 1. Get Current GPS Location

**Flow:** UI → LocationBloc → GetCurrentLocationUseCase → LocationRepository → LocationService → Device GPS

**Purpose:** Retrieve device's current geographic coordinates

**Steps:**
1. User taps "Use Current Location" button
2. LocationBloc emits GetCurrentLocationRequested event
3. GetCurrentLocationUseCase calls LocationRepository.getCurrentLocation()
4. LocationRepositoryImpl calls LocationService.getCurrentPosition()
5. LocationService checks/requests location permissions
6. If granted, LocationService uses Geolocator to get coordinates
7. Returns LocationModel with latitude, longitude, timestamp
8. Repository wraps in Either and returns to UseCase
9. UseCase returns to BLoC
10. BLoC emits LocationLoaded state with LocationEntity
11. UI displays coordinates and enables save button

**Permissions:**
- Android: ACCESS_FINE_LOCATION, ACCESS_COARSE_LOCATION
- iOS: NSLocationWhenInUseUsageDescription in Info.plist

**Error Scenarios:**
- Permission denied → PermissionFailure → Show permission dialog
- GPS disabled → ServiceFailure → Prompt user to enable location services
- Timeout → ServiceFailure → Suggest manual selection

#### 2. Save User Location to Firestore

**Flow:** UI → LocationBloc → SaveUserLocationUseCase → LocationRepository → LocationRemoteDataSource → Firestore

**Purpose:** Persist user's location to their Firestore profile

**Firestore Operation:**
```dart
// Update user document with location field
await firestore
  .collection('users')
  .doc(userId)
  .update({
    'location': {
      'latitude': location.latitude,
      'longitude': location.longitude,
      'timestamp': FieldValue.serverTimestamp(),
    }
  });
```

**Steps:**
1. User taps "Save Location" button
2. LocationBloc emits SaveLocationRequested event with LocationEntity
3. SaveUserLocationUseCase validates location data
4. Calls LocationRepository.saveUserLocation(userId, location)
5. LocationRepositoryImpl converts LocationEntity to LocationModel
6. Calls LocationRemoteDataSource.saveLocation()
7. DataSource updates Firestore user document
8. Returns success or throws exception
9. Repository maps to Either<Failure, void>
10. BLoC emits LocationSaved state
11. UI shows success message and navigates back

**Error Scenarios:**
- Network error → NetworkFailure → Show retry option
- Firestore error → ServerFailure → Show error message
- Invalid data → ValidationFailure → Show validation errors

#### 3. Get User's Saved Location

**Flow:** UI → LocationBloc → GetUserLocationUseCase → LocationRepository → LocationRemoteDataSource → Firestore

**Purpose:** Retrieve user's previously saved location

**Firestore Operation:**
```dart
// Read user document and extract location field
final doc = await firestore
  .collection('users')
  .doc(userId)
  .get();

final locationData = doc.data()?['location'];
return LocationModel.fromJson(locationData);
```

**Steps:**
1. User opens NearbyTalentsPage
2. LocationBloc emits LoadUserLocationRequested event
3. GetUserLocationUseCase calls LocationRepository.getUserLocation(userId)
4. LocationRepositoryImpl calls LocationRemoteDataSource.getLocation()
5. DataSource reads Firestore user document
6. Extracts location field and converts to LocationModel
7. Returns to Repository
8. Repository wraps in Either and returns
9. BLoC emits LocationLoaded state
10. UI uses location for nearby talent search

**Caching Strategy:**
- Cache location in memory after first fetch
- Refresh on pull-to-refresh
- Clear cache on logout

**Error Scenarios:**
- Location not set → NotFoundFailure → Redirect to LocationSetupPage
- Network error → NetworkFailure → Use cached location if available
- Firestore error → ServerFailure → Show error message

### Talent Module API Operations

#### 4. Create Talent Profile

**Flow:** UI → TalentBloc → AddTalentUseCase → TalentRepository → TalentRemoteDataSource → Firestore

**Purpose:** Create a new talent profile document

**Firestore Operation:**
```dart
// Add new document to talents collection
final docRef = await firestore
  .collection('talents')
  .add({
    'user_id': talent.userId,
    'category': talent.category,
    'sub_category': talent.subCategory,
    'description': talent.description,
    'availability': {
      'weekdays': talent.availability.weekdays,
      'weekends': talent.availability.weekends,
    },
    'price_range': {
      'min': talent.priceRange.min,
      'max': talent.priceRange.max,
    },
    'location': {
      'latitude': talent.location.latitude,
      'longitude': talent.location.longitude,
    },
    'media_urls': talent.mediaUrls,
    'status': 'active',
    'created_at': FieldValue.serverTimestamp(),
  });

return docRef.id;
```

**Steps:**
1. User fills out AddTalentPage form
2. User taps "Submit" button
3. TalentBloc emits AddTalentRequested event with TalentEntity
4. AddTalentUseCase validates all fields (category, description, price range, etc.)
5. Calls TalentRepository.addTalent(talent)
6. TalentRepositoryImpl converts TalentEntity to TalentModel
7. Calls TalentRemoteDataSource.addTalent()
8. DataSource creates Firestore document with auto-generated ID
9. Returns TalentModel with ID populated
10. Repository wraps in Either and returns
11. BLoC emits TalentAdded state
12. UI shows success message and navigates to talent list

**Validation Rules:**
- Category: Required, non-empty
- SubCategory: Required, non-empty
- Description: Required, 10-500 characters
- Price range: min >= 0, max >= min
- Availability: Both weekdays and weekends required
- Location: Must be set (from LocationBloc)

**Error Scenarios:**
- Validation fails → ValidationFailure → Show field-specific errors
- Location not set → ValidationFailure → Redirect to LocationSetupPage
- Network error → NetworkFailure → Show retry option
- Firestore error → ServerFailure → Show error message

#### 5. Update Talent Profile

**Flow:** UI → TalentBloc → UpdateTalentUseCase → TalentRepository → TalentRemoteDataSource → Firestore

**Purpose:** Modify existing talent profile

**Firestore Operation:**
```dart
// Update existing document
await firestore
  .collection('talents')
  .doc(talentId)
  .update({
    'category': talent.category,
    'sub_category': talent.subCategory,
    'description': talent.description,
    'availability': {...},
    'price_range': {...},
    'location': {...},
    'media_urls': talent.mediaUrls,
    // Note: created_at and user_id are NOT updated
  });
```

**Steps:**
1. User opens EditTalentPage with existing talent data
2. User modifies fields and taps "Update"
3. TalentBloc emits UpdateTalentRequested event
4. UpdateTalentUseCase validates ownership (talent.userId == currentUserId)
5. Validates updated fields
6. Calls TalentRepository.updateTalent(talent)
7. TalentRepositoryImpl calls TalentRemoteDataSource.updateTalent()
8. DataSource updates Firestore document
9. Returns updated TalentModel
10. BLoC emits TalentUpdated state
11. UI shows success message

**Ownership Validation:**
- Performed in UseCase before repository call
- Compares talent.userId with authenticated user ID
- Returns AuthorizationFailure if mismatch

#### 6. Get Nearby Talents (Proximity Search)

**Flow:** UI → TalentBloc → GetNearbyTalentsUseCase → TalentRepository → TalentRemoteDataSource → Firestore → Repository (Haversine filtering) → BLoC → UI

**Purpose:** Discover active talents within 10km radius of user's location

**Firestore Query:**
```dart
// Fetch all active talents (filtering by distance happens in repository)
final querySnapshot = await firestore
  .collection('talents')
  .where('status', isEqualTo: 'active')
  .get();

final talents = querySnapshot.docs
  .map((doc) => TalentModel.fromFirestore(doc))
  .toList();

return talents;
```

**Distance Filtering (in Repository):**
```dart
// Apply Haversine formula to filter by distance
final nearbyTalents = talents.where((talent) {
  final distance = DistanceCalculator.haversine(
    userLocation.latitude,
    userLocation.longitude,
    talent.location.latitude,
    talent.location.longitude,
  );
  return distance <= radiusKm; // Default 10km
}).toList();

// Sort by distance (nearest first)
nearbyTalents.sort((a, b) {
  final distA = DistanceCalculator.haversine(...);
  final distB = DistanceCalculator.haversine(...);
  return distA.compareTo(distB);
});
```

**Steps:**
1. User opens NearbyTalentsPage
2. TalentBloc emits LoadNearbyTalentsRequested event
3. GetNearbyTalentsUseCase retrieves user's location from LocationRepository
4. Calls TalentRepository.getNearbyTalents(userLocation, 10.0)
5. TalentRepositoryImpl calls TalentRemoteDataSource.getAllActiveTalents()
6. DataSource queries Firestore for all active talents
7. Repository applies Haversine distance calculation to each talent
8. Filters talents within 10km radius
9. Sorts by distance (ascending)
10. Returns List<TalentEntity> wrapped in Either
11. BLoC emits TalentsLoaded state with sorted list
12. UI renders TalentCard widgets with distance displayed

**Haversine Formula:**
- Calculates great-circle distance between two points on Earth
- Input: Two coordinate pairs (lat1, lon1, lat2, lon2)
- Output: Distance in kilometers
- Formula: d = 2r × arcsin(√(sin²((lat2-lat1)/2) + cos(lat1) × cos(lat2) × sin²((lon2-lon1)/2)))
- Where r = Earth's radius (6371 km)

**Performance Considerations:**
- Current approach: Fetch all active talents, filter client-side
- Suitable for small to medium datasets (< 1000 talents)
- For larger datasets, consider:
  - Geohashing for server-side proximity queries
  - Bounding box queries to reduce data transfer
  - Pagination with limit/offset
  - Caching results with TTL

**Error Scenarios:**
- User location not set → ValidationFailure → Redirect to LocationSetupPage
- No talents found → Empty state in UI (not an error)
- Network error → NetworkFailure → Show retry option
- Firestore error → ServerFailure → Show error message

#### 7. Get User's Talents

**Flow:** UI → TalentBloc → GetUserTalentsUseCase → TalentRepository → TalentRemoteDataSource → Firestore

**Purpose:** Retrieve all talents created by a specific user (for profile management)

**Firestore Query:**
```dart
// Query talents by user ID
final querySnapshot = await firestore
  .collection('talents')
  .where('user_id', isEqualTo: userId)
  .orderBy('created_at', descending: true)
  .get();

final talents = querySnapshot.docs
  .map((doc) => TalentModel.fromFirestore(doc))
  .toList();

return talents;
```

**Steps:**
1. User opens their profile/talents page
2. TalentBloc emits LoadUserTalentsRequested event with userId
3. GetUserTalentsUseCase calls TalentRepository.getUserTalents(userId)
4. TalentRepositoryImpl calls TalentRemoteDataSource.getUserTalents()
5. DataSource queries Firestore for talents where user_id matches
6. Returns list sorted by creation date (newest first)
7. Repository wraps in Either and returns
8. BLoC emits TalentsLoaded state
9. UI displays user's talents with edit/delete options

**Note:** Returns both active and inactive talents for profile management.

#### 8. Toggle Talent Status

**Flow:** UI → TalentBloc → ToggleTalentStatusUseCase → TalentRepository → TalentRemoteDataSource → Firestore

**Purpose:** Activate or deactivate a talent profile

**Firestore Operation:**
```dart
// Update status field only
await firestore
  .collection('talents')
  .doc(talentId)
  .update({
    'status': newStatus, // "active" or "inactive"
  });
```

**Steps:**
1. User taps "Deactivate" button on their talent
2. TalentBloc emits ToggleTalentStatusRequested event
3. ToggleTalentStatusUseCase validates ownership
4. Determines new status (toggle between active/inactive)
5. Calls TalentRepository.toggleTalentStatus(talentId, newStatus)
6. TalentRepositoryImpl calls TalentRemoteDataSource.updateTalentStatus()
7. DataSource updates status field in Firestore
8. Returns success
9. BLoC reloads user's talents to reflect change
10. UI updates button text and visual state

**Status Values:**
- "active": Talent appears in nearby searches
- "inactive": Talent hidden from searches but preserved in database

### API Call Summary Table

| Operation | Trigger | BLoC Event | UseCase | Repository Method | Data Source Method | Firestore Operation |
|-----------|---------|------------|---------|-------------------|-------------------|---------------------|
| Get GPS Location | User taps "Use Current Location" | GetCurrentLocationRequested | GetCurrentLocationUseCase | getCurrentLocation() | N/A (LocationService) | None (device GPS) |
| Save Location | User taps "Save Location" | SaveLocationRequested | SaveUserLocationUseCase | saveUserLocation() | saveLocation() | UPDATE users/{uid} |
| Load Location | Page opens | LoadUserLocationRequested | GetUserLocationUseCase | getUserLocation() | getLocation() | GET users/{uid} |
| Add Talent | User submits form | AddTalentRequested | AddTalentUseCase | addTalent() | addTalent() | ADD talents/ |
| Update Talent | User updates form | UpdateTalentRequested | UpdateTalentUseCase | updateTalent() | updateTalent() | UPDATE talents/{id} |
| Get Nearby Talents | User opens search | LoadNearbyTalentsRequested | GetNearbyTalentsUseCase | getNearbyTalents() | getAllActiveTalents() | QUERY talents/ WHERE status='active' |
| Get User Talents | User opens profile | LoadUserTalentsRequested | GetUserTalentsUseCase | getUserTalents() | getUserTalents() | QUERY talents/ WHERE user_id={uid} |
| Toggle Status | User taps activate/deactivate | ToggleTalentStatusRequested | ToggleTalentStatusUseCase | toggleTalentStatus() | updateTalentStatus() | UPDATE talents/{id} status |

## Security Considerations

### Firestore Security Rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Users collection
    match /users/{userId} {
      // Users can read and write their own document
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Talents collection
    match /talents/{talentId} {
      // Anyone authenticated can read active talents
      allow read: if request.auth != null && resource.data.status == 'active';
      
      // Users can read their own talents (any status)
      allow read: if request.auth != null && resource.data.user_id == request.auth.uid;
      
      // Users can create talents with their own user_id
      allow create: if request.auth != null 
        && request.resource.data.user_id == request.auth.uid
        && request.resource.data.status == 'active';
      
      // Users can update only their own talents
      allow update: if request.auth != null 
        && resource.data.user_id == request.auth.uid
        && request.resource.data.user_id == resource.data.user_id; // Prevent user_id change
      
      // Users can delete only their own talents
      allow delete: if request.auth != null && resource.data.user_id == request.auth.uid;
    }
  }
}
```

**Key Security Rules:**
- Location data is private (only owner can read/write)
- Active talents are publicly readable (for discovery)
- Users can only modify their own talents
- user_id field cannot be changed after creation
- Status must be "active" on creation

### Client-Side Security

**Input Validation:**
- Sanitize all user inputs before Firestore writes
- Validate coordinate ranges (lat: -90 to 90, lon: -180 to 180)
- Validate price ranges (min >= 0, max >= min)
- Limit string lengths (description: 500 chars, category: 50 chars)

**Permission Handling:**
- Request location permissions with clear explanations
- Handle permission denials gracefully
- Provide manual location option as fallback

**Data Privacy:**
- Don't log sensitive location data
- Clear cached location on logout
- Use HTTPS for all Firebase communication

## Scalability Notes

### Current Architecture Scalability

**Strengths:**
- Clean separation of concerns enables easy feature additions
- Repository pattern allows swapping data sources
- BLoC pattern supports complex state management
- Firestore indexes optimize common queries

**Limitations:**
- Client-side distance filtering doesn't scale beyond ~1000 talents
- No pagination on nearby talents query
- No caching strategy for frequently accessed data

### Future Scalability Improvements

**Geohashing for Server-Side Proximity:**
- Add geohash field to talent documents
- Query by geohash prefix for approximate proximity
- Reduces data transfer and client-side processing

**Pagination:**
- Implement cursor-based pagination for talent lists
- Load talents in batches of 20-50
- Infinite scroll in UI

**Caching:**
- Cache nearby talents with TTL (5-10 minutes)
- Cache user's location in memory
- Use Firestore offline persistence

**Cloud Functions:**
- Move distance calculations to Cloud Functions
- Implement server-side sorting and filtering
- Add rate limiting for API calls

**Indexing:**
- Composite indexes for complex queries
- Index on location geohash for proximity queries
- Index on category + status for filtered searches

## Future Extensions

### Location Module
- Location history tracking
- Multiple saved locations (home, work)
- Location sharing with other users
- Geofencing notifications
- Offline location caching

### Talent Module
- Talent ratings and reviews
- Favorite/bookmark talents
- Advanced filtering (price, category, availability)
- Talent recommendations based on user preferences
- In-app messaging between users and talent providers
- Booking/scheduling system
- Payment integration
- Talent verification badges
- Media upload to Firebase Storage
- Search by keyword in descriptions
- Category management system
- Talent analytics for providers

### Performance Optimizations
- Image optimization and lazy loading
- Firestore query result caching
- Background location updates
- Push notifications for nearby new talents
- Offline mode with sync on reconnect

## Conclusion

This design provides a solid foundation for the Location and Talent features with clean architecture, proper separation of concerns, and scalability considerations. The modular structure allows for easy testing, maintenance, and future enhancements while following Flutter and Dart best practices.
