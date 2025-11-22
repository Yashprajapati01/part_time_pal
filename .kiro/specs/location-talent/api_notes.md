# API Notes - Location and Talent Modules

## Overview

This document provides detailed API documentation for all operations in the Location and Talent modules, including call chains, data flows, and integration points.

## Table of Contents

1. [Location Module APIs](#location-module-apis)
2. [Talent Module APIs](#talent-module-apis)
3. [Call Chain Diagrams](#call-chain-diagrams)
4. [Error Handling](#error-handling)
5. [Performance Considerations](#performance-considerations)

---

## Location Module APIs

### 1. Get Current GPS Location

**Purpose:** Retrieve the device's current geographic coordinates using GPS.

**Trigger:** User taps "Use Current Location" button on LocationSetupPage

**Call Chain:**
```
UI (LocationSetupPage)
  ↓ User Action
LocationBloc.add(GetCurrentLocationRequested())
  ↓ Event Handler
GetCurrentLocationUseCase.call()
  ↓ Business Logic
LocationRepository.getCurrentLocation()
  ↓ Implementation
LocationRepositoryImpl.getCurrentLocation()
  ↓ Platform Service
LocationService.getCurrentPosition()
  ↓ Native API
Geolocator.getCurrentPosition()
  ↓ Device GPS
Returns: Position(latitude, longitude, accuracy, timestamp)
  ↑ Convert to Model
LocationModel(latitude, longitude, timestamp)
  ↑ Wrap in Either
Right(LocationEntity)
  ↑ Emit State
LocationBloc.emit(LocationLoaded(location))
  ↑ Update UI
LocationSetupPage displays coordinates
```

**Request Parameters:** None

**Response:**
```dart
LocationEntity {
  latitude: double,    // -90 to 90
  longitude: double,   // -180 to 180
  timestamp: DateTime  // When location was captured
}
```

**Permissions Required:**
- Android: `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`
- iOS: `NSLocationWhenInUseUsageDescription` in Info.plist

**Error Scenarios:**
| Error | Cause | Failure Type | User Message |
|-------|-------|--------------|--------------|
| Permission Denied | User denied location access | PermissionFailure | "Location permission is required. Please enable it in settings." |
| GPS Disabled | Location services turned off | ServiceFailure | "Please enable location services to use this feature." |
| Timeout | GPS signal not acquired in 10s | ServiceFailure | "Unable to get location. Try manual selection." |
| Network Error | No internet for assisted GPS | NetworkFailure | "Check your internet connection and try again." |

**Performance:**
- Target response time: < 5 seconds
- Accuracy: High (uses GPS, typically 5-10 meters)
- Battery impact: Moderate (single location fetch)

---

### 2. Save User Location to Firestore

**Purpose:** Persist user's location to their Firestore profile for future use in talent discovery.

**Trigger:** User taps "Save Location" button after selecting location

**Call Chain:**
```
UI (LocationSetupPage)
  ↓ User Action
LocationBloc.add(SaveLocationRequested(location))
  ↓ Event Handler
SaveUserLocationUseCase.call(userId, location)
  ↓ Validation
Validate latitude/longitude ranges
  ↓ Repository Call
LocationRepository.saveUserLocation(userId, location)
  ↓ Implementation
LocationRepositoryImpl.saveUserLocation()
  ↓ Convert to Model
LocationModel.fromEntity(location)
  ↓ Data Source Call
LocationRemoteDataSource.saveLocation(userId, locationModel)
  ↓ Firestore Operation
firestore.collection('users').doc(userId).update({
  'location': {
    'latitude': lat,
    'longitude': lng,
    'timestamp': FieldValue.serverTimestamp()
  }
})
  ↑ Success Response
void (no return value)
  ↑ Wrap in Either
Right(void)
  ↑ Emit State
LocationBloc.emit(LocationSaved())
  ↑ Update UI
Show success message, navigate back
```

**Request Parameters:**
```dart
userId: String        // Firebase Auth UID
location: LocationEntity {
  latitude: double,
  longitude: double,
  timestamp: DateTime
}
```

**Firestore Document Update:**
```json
{
  "location": {
    "latitude": 37.7749,
    "longitude": -122.4194,
    "timestamp": "2024-01-15T14:20:00Z"
  }
}
```

**Response:** Success (void) or Failure

**Error Scenarios:**
| Error | Cause | Failure Type | User Message |
|-------|-------|--------------|--------------|
| Invalid Coordinates | Lat/lon out of range | ValidationFailure | "Invalid location coordinates." |
| Network Error | No internet connection | NetworkFailure | "Unable to save. Check your connection." |
| Firestore Error | Permission denied or quota exceeded | ServerFailure | "Failed to save location. Try again later." |
| User Not Found | User document doesn't exist | ServerFailure | "User profile not found." |

**Performance:**
- Target response time: < 2 seconds
- Firestore write cost: 1 write operation
- Offline support: Queued until online (Firestore offline persistence)

---

### 3. Get User's Saved Location

**Purpose:** Retrieve user's previously saved location from Firestore for talent discovery.

**Trigger:** User opens NearbyTalentsPage or any page requiring location

**Call Chain:**
```
UI (NearbyTalentsPage)
  ↓ Page Init
LocationBloc.add(LoadUserLocationRequested(userId))
  ↓ Event Handler
GetUserLocationUseCase.call(userId)
  ↓ Repository Call
LocationRepository.getUserLocation(userId)
  ↓ Implementation
LocationRepositoryImpl.getUserLocation()
  ↓ Data Source Call
LocationRemoteDataSource.getLocation(userId)
  ↓ Firestore Operation
firestore.collection('users').doc(userId).get()
  ↓ Extract Field
doc.data()['location']
  ↑ Convert to Model
LocationModel.fromJson(locationData)
  ↑ Wrap in Either
Right(LocationEntity)
  ↑ Emit State
LocationBloc.emit(LocationLoaded(location))
  ↑ Update UI
Use location for nearby talent search
```

**Request Parameters:**
```dart
userId: String  // Firebase Auth UID
```

**Firestore Query:**
```dart
GET /users/{userId}
Extract: location field
```

**Response:**
```dart
LocationEntity {
  latitude: double,
  longitude: double,
  timestamp: DateTime
}
```

**Error Scenarios:**
| Error | Cause | Failure Type | User Message | Action |
|-------|-------|--------------|--------------|--------|
| Location Not Set | User hasn't saved location | NotFoundFailure | "Please set your location first." | Redirect to LocationSetupPage |
| Network Error | No internet connection | NetworkFailure | "Unable to load location." | Use cached location if available |
| Firestore Error | Permission denied | ServerFailure | "Failed to load location." | Show retry button |

**Caching Strategy:**
- Cache location in memory after first successful fetch
- Cache TTL: Until logout or manual refresh
- Offline: Use cached location if available
- Refresh: Pull-to-refresh gesture

**Performance:**
- Target response time: < 1 second (cached), < 2 seconds (network)
- Firestore read cost: 1 read operation (first time), 0 (cached)
- Offline support: Yes (Firestore offline persistence + memory cache)

---

## Talent Module APIs

### 4. Create Talent Profile

**Purpose:** Create a new talent profile document in Firestore.

**Trigger:** User submits AddTalentPage form

**Call Chain:**
```
UI (AddTalentPage)
  ↓ User Action (Submit Form)
TalentBloc.add(AddTalentRequested(talent))
  ↓ Event Handler
AddTalentUseCase.call(talent)
  ↓ Validation
- Validate category, subCategory (non-empty)
- Validate description (10-500 chars)
- Validate price range (min >= 0, max >= min)
- Validate availability (non-empty)
- Validate location (exists)
  ↓ Repository Call
TalentRepository.addTalent(talent)
  ↓ Implementation
TalentRepositoryImpl.addTalent()
  ↓ Convert to Model
TalentModel.fromEntity(talent)
  ↓ Data Source Call
TalentRemoteDataSource.addTalent(talentModel)
  ↓ Firestore Operation
firestore.collection('talents').add({
  user_id, category, sub_category, description,
  availability, price_range, location, media_urls,
  status: 'active', created_at: serverTimestamp
})
  ↑ Document Reference
DocumentReference with auto-generated ID
  ↑ Return Model with ID
TalentModel with id field populated
  ↑ Wrap in Either
Right(TalentEntity)
  ↑ Emit State
TalentBloc.emit(TalentAdded(talent))
  ↑ Update UI
Show success message, navigate to talent list
```

**Request Parameters:**
```dart
TalentEntity {
  id: '',  // Empty, will be generated
  userId: String,
  category: String,
  subCategory: String,
  description: String,
  availability: AvailabilityEntity {
    weekdays: String,
    weekends: String
  },
  priceRange: PriceRangeEntity {
    min: double,
    max: double
  },
  location: LocationEntity {
    latitude: double,
    longitude: double
  },
  mediaUrls: List<String>,
  status: 'active',  // Always 'active' on creation
  createdAt: DateTime.now()
}
```

**Firestore Document Created:**
```json
{
  "id": "auto_generated_id",
  "user_id": "firebase_auth_uid",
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
  "media_urls": [],
  "status": "active",
  "created_at": "2024-01-15T10:30:00Z"
}
```

**Validation Rules:**
| Field | Rule | Error Message |
|-------|------|---------------|
| category | Non-empty, max 50 chars | "Category is required" |
| subCategory | Non-empty, max 50 chars | "Sub-category is required" |
| description | 10-500 chars | "Description must be 10-500 characters" |
| priceRange.min | >= 0 | "Minimum price must be positive" |
| priceRange.max | >= min | "Maximum price must be >= minimum" |
| availability.weekdays | Non-empty | "Weekday availability is required" |
| availability.weekends | Non-empty | "Weekend availability is required" |
| location | Must exist | "Please set your location first" |

**Error Scenarios:**
| Error | Cause | Failure Type | User Message |
|-------|-------|--------------|--------------|
| Validation Failed | Invalid field values | ValidationFailure | Field-specific error messages |
| Location Not Set | User hasn't saved location | ValidationFailure | "Please set your location first" |
| Network Error | No internet connection | NetworkFailure | "Unable to create talent. Check connection." |
| Firestore Error | Permission denied or quota | ServerFailure | "Failed to create talent. Try again." |

**Performance:**
- Target response time: < 3 seconds
- Firestore write cost: 1 write operation
- Offline support: Queued until online

---

### 5. Update Talent Profile

**Purpose:** Modify an existing talent profile.

**Trigger:** User submits EditTalentPage form

**Call Chain:**
```
UI (EditTalentPage)
  ↓ User Action (Update Form)
TalentBloc.add(UpdateTalentRequested(talent))
  ↓ Event Handler
UpdateTalentUseCase.call(talent, currentUserId)
  ↓ Ownership Validation
if (talent.userId != currentUserId) return AuthorizationFailure
  ↓ Field Validation
Same validation as AddTalent
  ↓ Repository Call
TalentRepository.updateTalent(talent)
  ↓ Implementation
TalentRepositoryImpl.updateTalent()
  ↓ Convert to Model
TalentModel.fromEntity(talent)
  ↓ Data Source Call
TalentRemoteDataSource.updateTalent(talentModel)
  ↓ Firestore Operation
firestore.collection('talents').doc(talentId).update({
  category, sub_category, description,
  availability, price_range, location, media_urls
  // Note: user_id and created_at NOT updated
})
  ↑ Success
void
  ↑ Wrap in Either
Right(TalentEntity)
  ↑ Emit State
TalentBloc.emit(TalentUpdated(talent))
  ↑ Update UI
Show success message
```

**Request Parameters:**
```dart
TalentEntity {
  id: String,  // Existing talent ID
  userId: String,  // Must match current user
  // ... other fields (updated values)
}
currentUserId: String  // For ownership validation
```

**Firestore Update:**
```json
{
  "category": "Updated Category",
  "sub_category": "Updated Sub-category",
  "description": "Updated description",
  "availability": { ... },
  "price_range": { ... },
  "location": { ... },
  "media_urls": [ ... ]
}
```

**Fields NOT Updated:**
- `id` (immutable)
- `user_id` (immutable, ownership)
- `created_at` (immutable, historical)

**Error Scenarios:**
| Error | Cause | Failure Type | User Message |
|-------|-------|--------------|--------------|
| Unauthorized | talent.userId != currentUserId | AuthorizationFailure | "You can only edit your own talents" |
| Validation Failed | Invalid field values | ValidationFailure | Field-specific errors |
| Talent Not Found | Invalid talent ID | ServerFailure | "Talent not found" |
| Network Error | No internet | NetworkFailure | "Unable to update. Check connection." |

**Performance:**
- Target response time: < 2 seconds
- Firestore write cost: 1 write operation

---

### 6. Get Nearby Talents (Proximity Search)

**Purpose:** Discover active talents within 10km radius of user's location.

**Trigger:** User opens NearbyTalentsPage

**Call Chain:**
```
UI (NearbyTalentsPage)
  ↓ Page Init
TalentBloc.add(LoadNearbyTalentsRequested(userLocation, 10.0))
  ↓ Event Handler
GetNearbyTalentsUseCase.call(userLocation, radiusKm)
  ↓ Validate Location
Ensure userLocation is not null
  ↓ Repository Call
TalentRepository.getNearbyTalents(userLocation, 10.0)
  ↓ Implementation
TalentRepositoryImpl.getNearbyTalents()
  ↓ Data Source Call
TalentRemoteDataSource.getAllActiveTalents()
  ↓ Firestore Query
firestore.collection('talents')
  .where('status', isEqualTo: 'active')
  .get()
  ↑ Query Results
List<DocumentSnapshot>
  ↑ Convert to Models
List<TalentModel>
  ↑ Distance Filtering (Repository)
For each talent:
  distance = Haversine(userLat, userLon, talentLat, talentLon)
  if distance <= 10km: include in results
  ↑ Sort by Distance
nearbyTalents.sort((a, b) => distanceA.compareTo(distanceB))
  ↑ Wrap in Either
Right(List<TalentEntity>)
  ↑ Emit State
TalentBloc.emit(TalentsLoaded(talents))
  ↑ Update UI
Display TalentCard list with distances
```

**Request Parameters:**
```dart
userLocation: LocationEntity {
  latitude: double,
  longitude: double
}
radiusKm: double  // Default: 10.0
```

**Firestore Query:**
```dart
Query: talents/
WHERE status == 'active'
Returns: All active talents (no distance filter in query)
```

**Distance Calculation (Haversine Formula):**
```dart
// Performed in repository after fetching all active talents
double haversine(lat1, lon1, lat2, lon2) {
  const R = 6371; // Earth radius in km
  
  dLat = toRadians(lat2 - lat1);
  dLon = toRadians(lon2 - lon1);
  
  a = sin(dLat/2)² + cos(lat1) * cos(lat2) * sin(dLon/2)²;
  c = 2 * atan2(√a, √(1-a));
  
  return R * c;
}
```

**Response:**
```dart
List<TalentEntity> [
  TalentEntity {
    id, userId, category, subCategory, description,
    availability, priceRange, location, mediaUrls,
    status: 'active', createdAt
  },
  // Sorted by distance (nearest first)
]
```

**Error Scenarios:**
| Error | Cause | Failure Type | User Message | Action |
|-------|-------|--------------|--------------|--------|
| Location Not Set | userLocation is null | ValidationFailure | "Please set your location first" | Redirect to LocationSetupPage |
| No Talents Found | No active talents within radius | N/A (empty list) | "No talents found nearby" | Show empty state |
| Network Error | No internet | NetworkFailure | "Unable to load talents" | Show retry button |
| Firestore Error | Query failed | ServerFailure | "Failed to load talents" | Show retry button |

**Performance Considerations:**

**Current Implementation:**
- Fetches ALL active talents from Firestore
- Filters by distance client-side
- Suitable for: < 1000 active talents
- Firestore read cost: N reads (N = number of active talents)
- Response time: 2-5 seconds (depends on N)

**Scalability Concerns:**
- Large datasets (> 1000 talents) will cause:
  - High data transfer costs
  - Slow client-side filtering
  - Poor user experience

**Future Optimization (Geohashing):**
```dart
// Add geohash field to talent documents
"geohash": "9q8yy"  // Precision 5 (~5km)

// Query by geohash prefix
firestore.collection('talents')
  .where('status', isEqualTo: 'active')
  .where('geohash', '>=', 'geohashPrefix')
  .where('geohash', '<=', 'geohashPrefix\uf8ff')
  .get()

// Reduces data transfer by ~90%
// Server-side filtering by approximate location
```

**Caching Strategy:**
- Cache results for 5 minutes
- Invalidate on pull-to-refresh
- Store in memory (not persistent)

---

### 7. Get User's Talents

**Purpose:** Retrieve all talents created by a specific user (for profile management).

**Trigger:** User opens their profile/talents page

**Call Chain:**
```
UI (UserProfilePage)
  ↓ Page Init
TalentBloc.add(LoadUserTalentsRequested(userId))
  ↓ Event Handler
GetUserTalentsUseCase.call(userId)
  ↓ Repository Call
TalentRepository.getUserTalents(userId)
  ↓ Implementation
TalentRepositoryImpl.getUserTalents()
  ↓ Data Source Call
TalentRemoteDataSource.getUserTalents(userId)
  ↓ Firestore Query
firestore.collection('talents')
  .where('user_id', isEqualTo: userId)
  .orderBy('created_at', descending: true)
  .get()
  ↑ Query Results
List<DocumentSnapshot>
  ↑ Convert to Models
List<TalentModel>
  ↑ Wrap in Either
Right(List<TalentEntity>)
  ↑ Emit State
TalentBloc.emit(TalentsLoaded(talents))
  ↑ Update UI
Display user's talents with edit/delete options
```

**Request Parameters:**
```dart
userId: String  // Firebase Auth UID
```

**Firestore Query:**
```dart
Query: talents/
WHERE user_id == {userId}
ORDER BY created_at DESC
Returns: All talents (active + inactive) for user
```

**Response:**
```dart
List<TalentEntity> [
  // Sorted by creation date (newest first)
  TalentEntity { status: 'active', ... },
  TalentEntity { status: 'inactive', ... },
]
```

**Error Scenarios:**
| Error | Cause | Failure Type | User Message |
|-------|-------|--------------|--------------|
| No Talents | User hasn't created any | N/A (empty list) | "You haven't created any talents yet" |
| Network Error | No internet | NetworkFailure | "Unable to load your talents" |
| Firestore Error | Query failed | ServerFailure | "Failed to load talents" |

**Performance:**
- Target response time: < 2 seconds
- Firestore read cost: N reads (N = user's talent count)
- Typical N: 1-10 talents per user
- Index required: `user_id` + `created_at`

---

### 8. Toggle Talent Status

**Purpose:** Activate or deactivate a talent profile.

**Trigger:** User taps "Activate" or "Deactivate" button

**Call Chain:**
```
UI (EditTalentPage / TalentCard)
  ↓ User Action
TalentBloc.add(ToggleTalentStatusRequested(talentId, newStatus))
  ↓ Event Handler
ToggleTalentStatusUseCase.call(talentId, newStatus, currentUserId)
  ↓ Ownership Validation
Fetch talent, verify talent.userId == currentUserId
  ↓ Status Validation
Ensure newStatus is 'active' or 'inactive'
  ↓ Repository Call
TalentRepository.toggleTalentStatus(talentId, newStatus)
  ↓ Implementation
TalentRepositoryImpl.toggleTalentStatus()
  ↓ Data Source Call
TalentRemoteDataSource.updateTalentStatus(talentId, newStatus)
  ↓ Firestore Operation
firestore.collection('talents').doc(talentId).update({
  'status': newStatus
})
  ↑ Success
void
  ↑ Wrap in Either
Right(void)
  ↑ Reload Talents
TalentBloc.add(LoadUserTalentsRequested(userId))
  ↑ Update UI
Refresh talent list, update button text
```

**Request Parameters:**
```dart
talentId: String
newStatus: String  // 'active' or 'inactive'
currentUserId: String  // For ownership validation
```

**Firestore Update:**
```json
{
  "status": "inactive"  // or "active"
}
```

**Status Transitions:**
- `active` → `inactive`: Talent hidden from nearby searches
- `inactive` → `active`: Talent visible in nearby searches

**Error Scenarios:**
| Error | Cause | Failure Type | User Message |
|-------|-------|--------------|--------------|
| Unauthorized | talent.userId != currentUserId | AuthorizationFailure | "You can only modify your own talents" |
| Invalid Status | Status not 'active' or 'inactive' | ValidationFailure | "Invalid status value" |
| Talent Not Found | Invalid talent ID | ServerFailure | "Talent not found" |
| Network Error | No internet | NetworkFailure | "Unable to update status" |

**Performance:**
- Target response time: < 2 seconds
- Firestore write cost: 1 write operation
- UI update: Immediate (optimistic update possible)

---

## Call Chain Diagrams

### Complete Flow: Create Talent Profile

```
┌─────────────────┐
│   User Action   │
│  Submit Form    │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  Presentation   │
│   TalentBloc    │
│ AddTalentEvent  │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│     Domain      │
│ AddTalentUseCase│
│   Validation    │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│     Domain      │
│TalentRepository │
│   (Interface)   │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│      Data       │
│TalentRepoImpl   │
│ Entity→Model    │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│      Data       │
│TalentDataSource │
│  Firestore API  │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│    Firebase     │
│   Firestore     │
│  talents/ ADD   │
└────────┬────────┘
         │
         ▼ (Response)
┌─────────────────┐
│  DocumentRef    │
│  with ID        │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  TalentModel    │
│  with ID        │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ Either<Failure, │
│  TalentEntity>  │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  TalentBloc     │
│ TalentAdded     │
│     State       │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│       UI        │
│ Success Message │
│    Navigate     │
└─────────────────┘
```

### Complete Flow: Get Nearby Talents

```
┌─────────────────┐
│   User Action   │
│  Open Page      │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  Presentation   │
│   TalentBloc    │
│LoadNearbyEvent  │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│     Domain      │
│GetNearbyUseCase │
│Get User Location│
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│     Domain      │
│TalentRepository │
│   (Interface)   │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│      Data       │
│TalentRepoImpl   │
│Fetch All Active │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│      Data       │
│TalentDataSource │
│  Firestore API  │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│    Firebase     │
│   Firestore     │
│talents/ QUERY   │
│status='active'  │
└────────┬────────┘
         │
         ▼ (All Active Talents)
┌─────────────────┐
│List<TalentModel>│
│   (Unfiltered)  │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  Repository     │
│Distance Filter  │
│  (Haversine)    │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  Filter Loop    │
│ For each talent:│
│ if dist <= 10km │
│   include       │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  Sort by Dist   │
│ Nearest First   │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ Either<Failure, │
│List<Talent>>    │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  TalentBloc     │
│ TalentsLoaded   │
│     State       │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│       UI        │
│ Display Cards   │
│ with Distance   │
└─────────────────┘
```

---

## Error Handling

### Error Type Hierarchy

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

class PermissionFailure extends Failure {
  const PermissionFailure(String message) : super(message);
}

class ServiceFailure extends Failure {
  const ServiceFailure(String message) : super(message);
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

### Error Mapping Table

| Source Exception | Failure Type | User Message | Retry Strategy |
|------------------|--------------|--------------|----------------|
| FirebaseException | ServerFailure | "Something went wrong. Try again." | Manual retry |
| SocketException | NetworkFailure | "Check your internet connection." | Auto-retry after 3s |
| LocationPermissionException | PermissionFailure | "Location permission required." | Open settings |
| LocationServiceException | ServiceFailure | "Enable location services." | Open settings |
| FormatException | ValidationFailure | "Invalid data format." | Fix input |
| UnauthorizedException | AuthorizationFailure | "You don't have permission." | No retry |
| NotFoundException | NotFoundFailure | "Resource not found." | Navigate back |

### Error Handling Flow

```
Exception Thrown
  ↓
Data Layer Catches
  ↓
Convert to Custom Exception
  ↓
Repository Catches
  ↓
Map to Failure Type
  ↓
Return Left(Failure)
  ↓
UseCase Passes Through
  ↓
BLoC Receives Either
  ↓
Extract Failure Message
  ↓
Emit Failure State
  ↓
UI Displays Error
  ↓
User Action (Retry/Cancel)
```

---

## Performance Considerations

### Response Time Targets

| Operation | Target | Acceptable | Notes |
|-----------|--------|------------|-------|
| Get GPS Location | < 5s | < 10s | Depends on GPS signal |
| Save Location | < 2s | < 3s | Single Firestore write |
| Load Location | < 1s | < 2s | Single Firestore read |
| Add Talent | < 3s | < 5s | Single Firestore write |
| Update Talent | < 2s | < 3s | Single Firestore write |
| Get Nearby Talents | < 3s | < 5s | Depends on talent count |
| Get User Talents | < 2s | < 3s | Typically < 10 talents |
| Toggle Status | < 2s | < 3s | Single field update |

### Firestore Cost Analysis

**Reads:**
- Load Location: 1 read
- Get Nearby Talents: N reads (N = active talent count)
- Get User Talents: M reads (M = user's talent count)

**Writes:**
- Save Location: 1 write
- Add Talent: 1 write
- Update Talent: 1 write
- Toggle Status: 1 write

**Monthly Cost Estimate (per user):**
- Assumptions: 10 location loads, 20 nearby searches, 2 talent creates, 5 talent updates
- Reads: 10 + (20 × 100) + 0 = 2,010 reads
- Writes: 10 + 2 + 5 = 17 writes
- Cost: ~$0.01 per user per month (Firestore pricing)

### Optimization Strategies

**Caching:**
- Cache user location in memory (TTL: session)
- Cache nearby talents (TTL: 5 minutes)
- Use Firestore offline persistence

**Pagination:**
- Implement for nearby talents (20 per page)
- Implement for user talents (10 per page)
- Reduces initial load time

**Indexing:**
- Create composite indexes for common queries
- Index: `status` + `created_at`
- Index: `user_id` + `created_at`

**Geohashing (Future):**
- Add geohash field to talents
- Query by geohash prefix
- Reduces data transfer by 90%

**Lazy Loading:**
- Load talent details on demand
- Initial list shows summary only
- Full details on tap

---

## Summary

This API documentation provides complete coverage of all operations in the Location and Talent modules, including:

- 8 core API operations with detailed call chains
- Request/response formats
- Error scenarios and handling
- Performance metrics and optimization strategies
- Firestore schema and query patterns
- Security considerations

All operations follow Clean Architecture principles with clear separation between layers and functional error handling using the Either pattern.
