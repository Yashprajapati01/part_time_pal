# Implementation Plan

- [x] 1. Set up project dependencies for location and talent features


  - Add geolocator package for GPS location services
  - Add google_maps_flutter package for manual location picker
  - Update pubspec.yaml with new dependencies
  - Run flutter pub get to install packages
  - _Requirements: 1.1, 1.5, 2.1_

- [x] 2. Create core utilities for distance calculation


  - [x] 2.1 Implement DistanceCalculator in lib/core/utils/distance_calculator.dart


    - Create static haversine method with lat/lon parameters
    - Implement Haversine formula for great-circle distance
    - Use Earth radius constant (6371 km)
    - Return distance in kilometers as double
    - _Requirements: 7.3, 7.4_

- [x] 3. Implement Location module - Domain layer



  - [x] 3.1 Create LocationEntity in lib/features/location/domain/entities/location_entity.dart


    - Define immutable class with latitude, longitude, timestamp fields
    - Add validation for latitude (-90 to 90) and longitude (-180 to 180)
    - Add Equatable for value comparison
    - Ensure all fields are final
    - _Requirements: 1.4, 2.2, 3.3, 4.3_
  
  - [x] 3.2 Create LocationRepository interface in lib/features/location/domain/repositories/location_repository.dart


    - Define abstract methods: getCurrentLocation, saveUserLocation, getUserLocation
    - Use Either<Failure, T> return types for error handling
    - _Requirements: 1.1, 1.5, 2.1, 3.1, 4.1_
  
  - [x] 3.3 Create GetCurrentLocationUseCase in lib/features/location/domain/usecases/get_current_location_usecase.dart


    - Inject LocationRepository dependency
    - Call repository.getCurrentLocation() and return result
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5_
  
  - [x] 3.4 Create SaveUserLocationUseCase in lib/features/location/domain/usecases/save_user_location_usecase.dart


    - Inject LocationRepository dependency
    - Validate location coordinates
    - Call repository.saveUserLocation() and return result
    - _Requirements: 3.1, 3.2, 3.3, 3.4_
  
  - [x] 3.5 Create GetUserLocationUseCase in lib/features/location/domain/usecases/get_user_location_usecase.dart


    - Inject LocationRepository dependency
    - Call repository.getUserLocation() and return result
    - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5_

- [x] 4. Implement Location module - Data layer


  - [x] 4.1 Create LocationModel in lib/features/location/data/models/location_model.dart


    - Extend LocationEntity with json_serializable annotations
    - Use @JsonSerializable(fieldRename: FieldRename.snake)
    - Implement fromJson and toJson factory methods
    - Implement fromFirestore and toFirestore methods
    - Add part directive for generated code
    - _Requirements: 3.3, 4.3_
  
  - [x] 4.2 Create LocationService in lib/features/location/data/datasources/location_service.dart


    - Define interface with getCurrentPosition, requestPermission, checkPermission methods
    - Implement using Geolocator package
    - Handle location permissions for Android and iOS
    - Throw LocationPermissionException if denied
    - Throw LocationServiceException if GPS disabled
    - Return high-accuracy coordinates
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5_
  
  - [x] 4.3 Create LocationRemoteDataSource in lib/features/location/data/datasources/location_remote_data_source.dart


    - Define interface with saveLocation and getLocation methods
    - Implement using FirebaseFirestore
    - Save location to users/{userId} document location field
    - Throw ServerException on Firestore errors
    - _Requirements: 3.1, 3.2, 3.3, 4.1, 4.2_
  
  - [x] 4.4 Implement LocationRepositoryImpl in lib/features/location/data/repositories/location_repository_impl.dart


    - Implement LocationRepository interface
    - Inject LocationService and LocationRemoteDataSource dependencies
    - Implement getCurrentLocation: call LocationService, map to Either
    - Implement saveUserLocation: call LocationRemoteDataSource, map to Either
    - Implement getUserLocation: call LocationRemoteDataSource, map to Either
    - Map LocationPermissionException to PermissionFailure
    - Map LocationServiceException to ServiceFailure
    - Map FirebaseException to ServerFailure
    - _Requirements: 1.1, 1.5, 3.1, 3.3, 3.4, 4.1, 4.3_
  
  - [x] 4.5 Run build_runner to generate LocationModel serialization code


    - Execute: flutter pub run build_runner build --delete-conflicting-outputs
    - Verify location_model.g.dart is generated correctly
    - _Requirements: 3.3, 4.3_






- [x] 5. Implement Location module - Presentation layer
  - [x] 5.1 Create LocationEvent classes in lib/features/location/presentation/bloc/location_event.dart
    - Create sealed LocationEvent base class extending Equatable
    - Implement GetCurrentLocationRequested event
    - Implement ManualLocationSelected with latitude and longitude fields
    - Implement SaveLocationRequested with LocationEntity field
    - Implement LoadUserLocationRequested with userId field
    - Add Equatable props for all events
    - _Requirements: 1.1, 2.1, 3.1, 4.1_
  
  - [x] 5.2 Create LocationState classes in lib/features/location/presentation/bloc/location_state.dart
    - Create sealed LocationState base class extending Equatable
    - Implement LocationInitial state
    - Implement LocationLoading state
    - Implement LocationLoaded state with LocationEntity field
    - Implement LocationSaved state
    - Implement LocationFailure state with message field
    - Add Equatable props for all states
    - _Requirements: 1.5, 3.3, 4.3_
  
  - [x] 5.3 Implement LocationBloc in lib/features/location/presentation/bloc/location_bloc.dart
    - Inject all three location use cases as dependencies
    - Initialize with LocationInitial state
    - Implement _onGetCurrentLocationRequested: call GetCurrentLocationUseCase, emit states
    - Implement _onManualLocationSelected: create LocationEntity, emit LocationLoaded
    - Implement _onSaveLocationRequested: call SaveUserLocationUseCase, emit states
    - Implement _onLoadUserLocationRequested: call GetUserLocationUseCase, emit states
    - Map failures to user-friendly error messages
    - _Requirements: 1.1, 1.5, 2.1, 3.1, 3.3, 4.1, 4.3_

  - [x] 5.4 Create LocationSetupPage in lib/features/location/presentation/pages/location_setup_page.dart
    - Create StatefulWidget with BlocProvider for LocationBloc
    - Add "Use Current Location" button that dispatches GetCurrentLocationRequested
    - Add "Pick Manually" button that navigates to ManualLocationPickerPage
    - Display selected location coordinates when LocationLoaded
    - Add "Save Location" button that dispatches SaveLocationRequested
    - Add BlocListener to show SnackBar on LocationFailure
    - Add BlocBuilder to show loading state during LocationLoading
    - Show permission dialog if PermissionFailure occurs
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5, 2.1, 3.1, 3.3_
  
  - [x] 5.5 Create ManualLocationPickerPage in lib/features/location/presentation/pages/manual_location_picker_page.dart
    - Create StatefulWidget with GoogleMap widget
    - Initialize map with default center position
    - Add tap gesture to capture latitude and longitude
    - Show marker at selected position
    - Add "Confirm" button that returns coordinates to previous page
    - Add "Cancel" button to go back
    - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5_

- [x] 6. Implement Talent module - Domain layer entities
  - [x] 6.1 Create AvailabilityEntity in lib/features/talent/domain/entities/availability_entity.dart
    - Define immutable class with weekdays and weekends fields
    - Add Equatable for value comparison
    - Ensure all fields are final
    - _Requirements: 8.1, 8.2, 8.5_
  
  - [x] 6.2 Create PriceRangeEntity in lib/features/talent/domain/entities/price_range_entity.dart
    - Define immutable class with min and max fields
    - Add validation: min >= 0, max >= min
    - Add Equatable for value comparison
    - Ensure all fields are final
    - _Requirements: 9.1, 9.2, 9.3, 9.4_
  
  - [x] 6.3 Create TalentEntity in lib/features/talent/domain/entities/talent_entity.dart
    - Define immutable class with id, userId, category, subCategory, description fields
    - Add availability (AvailabilityEntity), priceRange (PriceRangeEntity), location (LocationEntity) fields
    - Add mediaUrls (List<String>), status, createdAt fields
    - Add Equatable for value comparison
    - Ensure all fields are final
    - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5, 8.4, 9.5, 10.3, 12.5_

- [x] 7. Implement Talent module - Domain layer repository and use cases
  - [x] 7.1 Create TalentRepository interface in lib/features/talent/domain/repositories/talent_repository.dart
    - Define abstract methods: addTalent, updateTalent, getNearbyTalents, getUserTalents, toggleTalentStatus
    - Use Either<Failure, T> return types for error handling
    - getNearbyTalents accepts LocationEntity and radiusKm parameters
    - _Requirements: 5.1, 6.1, 7.1, 11.1_
  
  - [x] 7.2 Create AddTalentUseCase in lib/features/talent/domain/usecases/add_talent_usecase.dart
    - Inject TalentRepository dependency
    - Validate category, subCategory (non-empty, max 50 chars)
    - Validate description (10-500 chars)
    - Validate price range (min >= 0, max >= min)
    - Validate availability (non-empty)
    - Call repository.addTalent() and return result
    - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5_
  
  - [x] 7.3 Create UpdateTalentUseCase in lib/features/talent/domain/usecases/update_talent_usecase.dart
    - Inject TalentRepository dependency
    - Validate ownership (talent.userId == currentUserId)
    - Validate updated fields (same as AddTalentUseCase)
    - Call repository.updateTalent() and return result
    - _Requirements: 6.1, 6.2, 6.3, 6.4, 6.5_
  
  - [x] 7.4 Create GetNearbyTalentsUseCase in lib/features/talent/domain/usecases/get_nearby_talents_usecase.dart
    - Inject TalentRepository dependency
    - Accept LocationEntity and radiusKm (default 10.0) parameters
    - Call repository.getNearbyTalents() and return result
    - _Requirements: 7.1, 7.2, 7.3, 7.4, 7.5_
  
  - [x] 7.5 Create GetUserTalentsUseCase in lib/features/talent/domain/usecases/get_user_talents_usecase.dart
    - Inject TalentRepository dependency
    - Call repository.getUserTalents() and return result
    - _Requirements: 6.1_
  
  - [x] 7.6 Create ToggleTalentStatusUseCase in lib/features/talent/domain/usecases/toggle_talent_status_usecase.dart



    - Inject TalentRepository dependency
    - Validate ownership
    - Call repository.toggleTalentStatus() and return result
    - _Requirements: 11.1, 11.2, 11.3, 11.4, 11.5_

- [x] 8. Implement Talent module - Data layer models


  - [x] 8.1 Create AvailabilityModel in lib/features/talent/data/models/availability_model.dart


    - Extend AvailabilityEntity with json_serializable annotations
    - Use @JsonSerializable(fieldRename: FieldRename.snake)
    - Implement fromJson and toJson factory methods
    - Add part directive for generated code
    - _Requirements: 8.1, 8.4_
  
  - [x] 8.2 Create PriceRangeModel in lib/features/talent/data/models/price_range_model.dart


    - Extend PriceRangeEntity with json_serializable annotations
    - Use @JsonSerializable(fieldRename: FieldRename.snake)
    - Implement fromJson and toJson factory methods
    - Add part directive for generated code
    - _Requirements: 9.1, 9.5_
  
  - [x] 8.3 Create TalentModel in lib/features/talent/data/models/talent_model.dart


    - Extend TalentEntity with json_serializable annotations
    - Use @JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
    - Include nested AvailabilityModel, PriceRangeModel, LocationModel
    - Implement fromJson and toJson factory methods
    - Implement fromFirestore and toFirestore methods
    - Add part directive for generated code
    - _Requirements: 5.2, 5.3, 5.4, 5.5_
  
  - [x] 8.4 Run build_runner to generate Talent model serialization code


    - Execute: flutter pub run build_runner build --delete-conflicting-outputs
    - Verify availability_model.g.dart, price_range_model.g.dart, talent_model.g.dart are generated
    - _Requirements: 5.2, 8.4, 9.5_

- [x] 9. Implement Talent module - Data layer data source and repository



  - [x] 9.1 Create TalentRemoteDataSource in lib/features/talent/data/datasources/talent_remote_data_source.dart


    - Define interface with addTalent, updateTalent, getAllActiveTalents, getUserTalents, updateTalentStatus methods
    - Implement using FirebaseFirestore
    - addTalent: create document in talents/ collection with auto-generated ID
    - updateTalent: update existing document, preserve user_id and created_at
    - getAllActiveTalents: query where status == 'active'
    - getUserTalents: query where user_id == userId, order by created_at desc
    - updateTalentStatus: update status field only
    - Throw ServerException on Firestore errors
    - _Requirements: 5.1, 5.2, 6.1, 7.1_
  
  - [x] 9.2 Implement TalentRepositoryImpl in lib/features/talent/data/repositories/talent_repository_impl.dart


    - Implement TalentRepository interface
    - Inject TalentRemoteDataSource dependency
    - Implement addTalent: call data source, map to Either
    - Implement updateTalent: call data source, map to Either
    - Implement getNearbyTalents: fetch all active talents, apply Haversine filter, sort by distance
    - Implement getUserTalents: call data source, map to Either
    - Implement toggleTalentStatus: call data source, map to Either
    - Map FirebaseException to ServerFailure
    - _Requirements: 5.1, 6.1, 7.1, 7.3, 7.4_

- [x] 10. Implement Talent module - Presentation layer BLoC



  - [x] 10.1 Create TalentEvent classes in lib/features/talent/presentation/bloc/talent_event.dart


    - Create sealed TalentEvent base class extending Equatable
    - Implement AddTalentRequested with TalentEntity field
    - Implement UpdateTalentRequested with TalentEntity field
    - Implement LoadNearbyTalentsRequested with LocationEntity and radiusKm fields
    - Implement LoadUserTalentsRequested with userId field
    - Implement ToggleTalentStatusRequested with talentId and newStatus fields
    - Add Equatable props for all events
    - _Requirements: 5.1, 6.1, 7.1, 11.1_
  
  - [x] 10.2 Create TalentState classes in lib/features/talent/presentation/bloc/talent_state.dart


    - Create sealed TalentState base class extending Equatable
    - Implement TalentInitial state
    - Implement TalentLoading state
    - Implement TalentAdded state with TalentEntity field
    - Implement TalentUpdated state with TalentEntity field
    - Implement TalentsLoaded state with List<TalentEntity> field
    - Implement TalentFailure state with message field
    - Add Equatable props for all states
    - _Requirements: 5.5, 6.4, 7.4_

  - [x] 10.3 Implement TalentBloc in lib/features/talent/presentation/bloc/talent_bloc.dart


    - Inject all five talent use cases as dependencies
    - Initialize with TalentInitial state
    - Implement _onAddTalentRequested: call AddTalentUseCase, emit states
    - Implement _onUpdateTalentRequested: call UpdateTalentUseCase, emit states
    - Implement _onLoadNearbyTalentsRequested: call GetNearbyTalentsUseCase, emit states
    - Implement _onLoadUserTalentsRequested: call GetUserTalentsUseCase, emit states
    - Implement _onToggleTalentStatusRequested: call ToggleTalentStatusUseCase, reload talents
    - Map failures to user-friendly error messages
    - _Requirements: 5.1, 5.5, 6.1, 6.4, 7.1, 7.4, 11.1_

- [x] 11. Implement Talent module - Presentation layer widgets


  - [x] 11.1 Create TalentCard widget in lib/features/talent/presentation/widgets/talent_card.dart


    - Create StatelessWidget accepting TalentEntity and distance parameters
    - Display category, subCategory, description
    - Display price range (min - max)
    - Display distance from user
    - Display availability indicators
    - Show media thumbnail if mediaUrls not empty
    - Add tap gesture for navigation to details
    - _Requirements: 7.4, 10.3_
  
  - [x] 11.2 Create AvailabilityPicker widget in lib/features/talent/presentation/widgets/availability_picker.dart


    - Create StatefulWidget for selecting availability
    - Add text fields for weekdays and weekends
    - Provide visual representation of schedule
    - Return AvailabilityEntity on selection
    - _Requirements: 8.1, 8.2_
  
  - [x] 11.3 Create TalentForm widget in lib/features/talent/presentation/widgets/talent_form.dart


    - Create StatefulWidget with controllers for all talent fields
    - Add category and subCategory dropdowns
    - Add description text field with character counter
    - Add AvailabilityPicker for availability
    - Add price range number inputs with validation
    - Add media URL input (optional)
    - Implement form validation
    - Return TalentEntity on submit
    - _Requirements: 5.1, 5.2, 5.3, 5.4, 8.1, 9.1, 10.1_

- [x] 12. Implement Talent module - Presentation layer pages

  - [x] 12.1 Create AddTalentPage in lib/features/talent/presentation/pages/add_talent_page.dart


    - Create StatefulWidget with BlocProvider for TalentBloc
    - Use TalentForm widget for input
    - Get user location from LocationBloc
    - Add submit button that dispatches AddTalentRequested event
    - Add BlocListener to show SnackBar on TalentFailure
    - Add BlocBuilder to show loading state during TalentLoading
    - Navigate to talent list on TalentAdded
    - Show error if location not set, redirect to LocationSetupPage
    - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5_
  
  - [x] 12.2 Create EditTalentPage in lib/features/talent/presentation/pages/edit_talent_page.dart


    - Create StatefulWidget accepting talentId parameter
    - Pre-populate TalentForm with existing talent data
    - Add update button that dispatches UpdateTalentRequested event
    - Add deactivate/activate button that dispatches ToggleTalentStatusRequested
    - Add BlocListener to show SnackBar on TalentFailure
    - Add BlocBuilder to show loading state during TalentLoading
    - Validate ownership before allowing edits
    - _Requirements: 6.1, 6.2, 6.3, 6.4, 6.5, 11.1, 11.2_
  
  - [x] 12.3 Create NearbyTalentsPage in lib/features/talent/presentation/pages/nearby_talents_page.dart


    - Create StatefulWidget with BlocProvider for TalentBloc
    - Load user location on page init
    - Dispatch LoadNearbyTalentsRequested event with location
    - Display list of TalentCard widgets
    - Show distance for each talent
    - Add pull-to-refresh functionality
    - Show empty state when no talents found
    - Add BlocListener to show SnackBar on TalentFailure
    - Add BlocBuilder to show loading state during TalentLoading
    - _Requirements: 7.1, 7.2, 7.3, 7.4, 7.5_

- [x] 13. Configure dependency injection for location and talent modules

  - [x] 13.1 Add injectable annotations to Location module classes

    - Add @lazySingleton to LocationService
    - Add @LazySingleton(as: LocationRemoteDataSource) to LocationRemoteDataSourceImpl
    - Add @LazySingleton(as: LocationRepository) to LocationRepositoryImpl
    - Add @lazySingleton to all location use cases
    - Add @injectable to LocationBloc
    - _Requirements: All location requirements_
  
  - [x] 13.2 Add injectable annotations to Talent module classes

    - Add @LazySingleton(as: TalentRemoteDataSource) to TalentRemoteDataSourceImpl
    - Add @LazySingleton(as: TalentRepository) to TalentRepositoryImpl
    - Add @lazySingleton to all talent use cases
    - Add @injectable to TalentBloc
    - _Requirements: All talent requirements_
  
  - [x] 13.3 Run build_runner to regenerate DI code


    - Execute: flutter pub run build_runner build --delete-conflicting-outputs
    - Verify injection.config.dart includes new registrations
    - _Requirements: All requirements_

- [x] 14. Update navigation configuration for location and talent routes

  - [x] 14.1 Add location routes to app_router.dart


    - Add /location-setup route for LocationSetupPage
    - Add /location-picker route for ManualLocationPickerPage
    - _Requirements: 1.1, 2.1_
  
  - [x] 14.2 Add talent routes to app_router.dart

    - Add /talents/nearby route for NearbyTalentsPage
    - Add /talents/add route for AddTalentPage
    - Add /talents/edit/:id route for EditTalentPage with path parameter
    - _Requirements: 5.1, 6.1, 7.1_
  
  - [x] 14.3 Update HomePage with navigation to location and talent features


    - Add "Set Location" button that navigates to LocationSetupPage
    - Add "Find Talents" button that navigates to NearbyTalentsPage
    - Add "Add Talent" button that navigates to AddTalentPage
    - Display current location status if set
    - _Requirements: 1.1, 5.1, 7.1_

- [x] 15. Configure platform-specific permissions


  - [x] 15.1 Configure Android permissions in AndroidManifest.xml


    - Add ACCESS_FINE_LOCATION permission
    - Add ACCESS_COARSE_LOCATION permission
    - Add location usage description
    - _Requirements: 1.1, 1.2, 1.3_
  
  - [x] 15.2 Configure iOS permissions in Info.plist


    - Add NSLocationWhenInUseUsageDescription with user-friendly message
    - Add NSLocationAlwaysUsageDescription if needed
    - _Requirements: 1.1, 1.2, 1.3_

- [x] 16. Create Firestore database schema and indexes
  - [x] 16.1 Update Firestore security rules
    - Add rules for users/{userId}/location field (read/write by owner only)
    - Add rules for talents/ collection (read active by all, write by owner)
    - Prevent user_id field modification in talent updates
    - **MANUAL STEP**: Copy firestore.rules to Firebase Console
    - _Requirements: All requirements_
  
  - [x] 16.2 Create Firestore indexes
    - Create single field index on talents.status
    - Create single field index on talents.user_id
    - Create composite index on talents.status + talents.created_at
    - **MANUAL STEP**: Indexes will be auto-created when first query runs (click the link in error)
    - _Requirements: 7.1, 7.2_

- [ ] 17. Write unit tests for Location module (OPTIONAL - for production)
  - [ ] 17.1 Write tests for LocationEntity
    - Test coordinate validation (latitude, longitude ranges)
    - Test equality comparison
    - _Requirements: 1.4, 2.2_
  
  - [ ] 17.2 Write tests for GetCurrentLocationUseCase
    - Test successful location retrieval with mocked repository
    - Test permission failure handling
    - Test service failure handling
    - _Requirements: 1.1, 1.2, 1.3, 1.5_
  
  - [ ] 17.3 Write tests for LocationBloc
    - Test GetCurrentLocationRequested emits [LocationLoading, LocationLoaded] on success
    - Test GetCurrentLocationRequested emits [LocationLoading, LocationFailure] on permission denied
    - Test SaveLocationRequested emits [LocationLoading, LocationSaved] on success
    - Test LoadUserLocationRequested emits [LocationLoading, LocationLoaded] on success
    - _Requirements: 1.5, 3.3, 4.3_

- [ ] 18. Write unit tests for Talent module (OPTIONAL - for production)
  - [ ] 18.1 Write tests for DistanceCalculator
    - Test Haversine formula with known coordinate pairs
    - Verify distance calculations are accurate within 1km
    - Test edge cases (same location, antipodal points)
    - _Requirements: 7.3_
  
  - [ ] 18.2 Write tests for TalentEntity validation
    - Test price range validation (min >= 0, max >= min)
    - Test equality comparison
    - _Requirements: 9.2, 9.3, 9.4_
  
  - [ ] 18.3 Write tests for AddTalentUseCase
    - Test field validation (category, description, price range)
    - Test successful talent creation with mocked repository
    - Test validation failure handling
    - _Requirements: 5.1, 5.2, 5.3, 5.4_
  
  - [ ] 18.4 Write tests for GetNearbyTalentsUseCase
    - Test nearby talents filtering with mock data at various distances
    - Test sorting by distance
    - Test empty results when no talents within radius
    - _Requirements: 7.1, 7.3, 7.4_
  
  - [ ] 18.5 Write tests for TalentBloc
    - Test AddTalentRequested emits [TalentLoading, TalentAdded] on success
    - Test UpdateTalentRequested emits [TalentLoading, TalentUpdated] on success
    - Test LoadNearbyTalentsRequested emits [TalentLoading, TalentsLoaded] on success
    - Test authorization failure for unauthorized updates
    - _Requirements: 5.5, 6.4, 7.4_

- [ ] 19. Write widget tests for Location and Talent modules (OPTIONAL - for production)
  - [ ] 19.1 Write tests for LocationSetupPage
    - Test "Use Current Location" button dispatches GetCurrentLocationRequested
    - Test "Pick Manually" button navigates to ManualLocationPickerPage
    - Test location display when LocationLoaded
    - Test error display on LocationFailure
    - _Requirements: 1.1, 2.1, 3.1_
  
  - [ ] 19.2 Write tests for AddTalentPage
    - Test form validation displays errors
    - Test submit button dispatches AddTalentRequested event
    - Test loading indicator shows during TalentLoading
    - Test navigation on TalentAdded
    - _Requirements: 5.1, 5.2, 5.3_
  
  - [ ] 19.3 Write tests for NearbyTalentsPage
    - Test talent list rendering with mock data
    - Test distance display for each talent
    - Test empty state when no talents found
    - Test pull-to-refresh functionality
    - _Requirements: 7.1, 7.4_
  
  - [ ] 19.4 Write tests for TalentCard widget
    - Test data display (category, price, distance)
    - Test tap interaction
    - Test media thumbnail display
    - _Requirements: 7.4, 10.3_

- [x] 20. Integration testing and final wiring (READY FOR MANUAL TESTING)
  - [ ] 20.1 Test complete location flow
    - Run app and navigate to LocationSetupPage
    - Test GPS location capture with permission grant
    - Test manual location selection on map
    - Test location save to Firestore
    - Verify location persists and can be retrieved
    - _Requirements: 1.1, 1.5, 2.1, 3.1, 3.3, 4.1, 4.3_
  
  - [ ] 20.2 Test complete talent creation flow
    - Navigate to AddTalentPage
    - Fill out talent form with all required fields
    - Submit and verify Firestore document created
    - Verify talent appears in user's talent list
    - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5_
  
  - [ ] 20.3 Test nearby talent discovery flow
    - Create multiple test talents at different locations
    - Navigate to NearbyTalentsPage
    - Verify only talents within 10km appear
    - Verify talents are sorted by distance
    - Verify distance calculations are accurate
    - _Requirements: 7.1, 7.2, 7.3, 7.4, 7.5_
  
  - [ ] 20.4 Test talent update and status toggle flow
    - Navigate to EditTalentPage for owned talent
    - Update talent fields and save
    - Verify updates persist in Firestore
    - Toggle talent status to inactive
    - Verify talent no longer appears in nearby search
    - Toggle back to active and verify reappearance
    - _Requirements: 6.1, 6.2, 6.3, 6.4, 6.5, 11.1, 11.2, 11.3, 11.4, 11.5_
  
  - [ ] 20.5 Test error scenarios and edge cases
    - Test location permission denial handling
    - Test GPS disabled scenario
    - Test network error during Firestore operations
    - Test talent creation without location set
    - Test unauthorized talent update attempt
    - Test invalid price range validation
    - Verify user-friendly error messages display correctly
    - _Requirements: 1.3, 3.4, 5.4, 6.3, 9.3, 9.4_
  
  - [ ] 20.6 Test performance with large dataset
    - Create 100+ test talents at various locations
    - Test nearby search response time
    - Verify UI remains responsive during filtering
    - Test memory usage during talent list scrolling
    - _Requirements: 7.1, 7.4_
