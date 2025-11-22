# Implementation Plan

- [x] 1. Set up domain layer entities and base structure


  - Create ActivityEntity base class with ActivityType enum
  - Create AppliedJobActivity entity extending ActivityEntity
  - Create HirerActivity entity extending ActivityEntity
  - Create ApplicantActivity entity with ApplicantInfo class
  - Create MyHireActivity entity extending ActivityEntity
  - _Requirements: 1.1, 2.1, 3.1, 4.1, 6.1_

- [x] 2. Implement domain layer repositories and use cases

  - [x] 2.1 Create ActivityRepository abstract interface


    - Define getAppliedJobs method signature
    - Define getHirers method signature
    - Define getApplicants method signature
    - Define getMyHires method signature
    - _Requirements: 6.1_
  - [x] 2.2 Implement GetAppliedJobsUseCase


    - Add @lazySingleton annotation
    - Inject ActivityRepository dependency
    - Implement call method returning Either<Failure, List<AppliedJobActivity>>
    - _Requirements: 1.1, 6.1_
  - [x] 2.3 Implement GetHirersUseCase


    - Add @lazySingleton annotation
    - Inject ActivityRepository dependency
    - Implement call method returning Either<Failure, List<HirerActivity>>
    - _Requirements: 2.1, 6.1_
  - [x] 2.4 Implement GetApplicantsUseCase


    - Add @lazySingleton annotation
    - Inject ActivityRepository dependency
    - Implement call method returning Either<Failure, List<ApplicantActivity>>
    - _Requirements: 3.1, 6.1_
  - [x] 2.5 Implement GetMyHiresUseCase


    - Add @lazySingleton annotation
    - Inject ActivityRepository dependency
    - Implement call method returning Either<Failure, List<MyHireActivity>>
    - _Requirements: 4.1, 6.1_

- [x] 3. Create data layer models with json_serializable

  - [x] 3.1 Implement AppliedJobActivityModel


    - Extend AppliedJobActivity entity
    - Add @JsonSerializable annotation
    - Implement fromJson factory constructor
    - Implement toJson method
    - Create fromFirestore factory for Firestore DocumentSnapshot conversion
    - _Requirements: 1.1, 6.2_
  - [x] 3.2 Implement HirerActivityModel


    - Extend HirerActivity entity
    - Add @JsonSerializable annotation
    - Implement fromJson factory constructor
    - Implement toJson method
    - Create fromFirestore factory for Firestore DocumentSnapshot conversion
    - _Requirements: 2.1, 6.2_
  - [x] 3.3 Implement ApplicantActivityModel


    - Extend ApplicantActivity entity
    - Add @JsonSerializable annotation
    - Implement fromJson factory constructor
    - Implement toJson method
    - Create fromFirestore factory for Firestore DocumentSnapshot conversion
    - _Requirements: 3.1, 6.2_
  - [x] 3.4 Implement MyHireActivityModel


    - Extend MyHireActivity entity
    - Add @JsonSerializable annotation
    - Implement fromJson factory constructor
    - Implement toJson method
    - Create fromFirestore factory for Firestore DocumentSnapshot conversion
    - _Requirements: 4.1, 6.2_

- [x] 4. Implement ActivityRemoteDataSource for Firestore queries

  - [x] 4.1 Create ActivityRemoteDataSource class


    - Add @lazySingleton annotation
    - Inject FirebaseFirestore dependency
    - Create fetchUserDetails helper method for users collection queries
    - _Requirements: 6.2_
  - [x] 4.2 Implement fetchAppliedJobs method


    - Query: `jobs.where("applicants", arrayContains: userId)`
    - Map QuerySnapshot to List<AppliedJobActivityModel>
    - Fetch job poster user details for each job
    - Handle Firestore exceptions and throw ServerException
    - _Requirements: 1.2, 1.3_
  - [x] 4.3 Implement fetchHirers method


    - Query: `talents.where("user_id", isEqualTo: userId)` (modified from spec due to logical issue)
    - Filter results where userId is in hirers array
    - Map QuerySnapshot to List<HirerActivityModel>
    - Fetch hirer user details for each talent
    - Handle Firestore exceptions and throw ServerException
    - _Requirements: 2.2, 2.3_
  - [x] 4.4 Implement fetchApplicants method


    - Query: `jobs.where("posted_by", isEqualTo: userId)`
    - Map QuerySnapshot to List<ApplicantActivityModel>
    - Fetch applicant user details for each job's applicants array
    - Handle Firestore exceptions and throw ServerException
    - _Requirements: 3.2, 3.3_
  - [x] 4.5 Implement fetchMyHires method


    - Query: `talents.where("hirers", arrayContains: userId)`
    - Map QuerySnapshot to List<MyHireActivityModel>
    - Fetch talent provider user details for each talent
    - Handle Firestore exceptions and throw ServerException
    - _Requirements: 4.2, 4.3_

- [x] 5. Implement ActivityRepositoryImpl

  - [x] 5.1 Create ActivityRepositoryImpl class


    - Add @LazySingleton(as: ActivityRepository) annotation
    - Inject ActivityRemoteDataSource dependency
    - _Requirements: 6.2_
  - [x] 5.2 Implement getAppliedJobs method


    - Call dataSource.fetchAppliedJobs
    - Map ServerException to ServerFailure
    - Map NetworkException to NetworkFailure
    - Return Either<Failure, List<AppliedJobActivity>>
    - _Requirements: 1.2, 9.1, 9.2_
  - [x] 5.3 Implement getHirers method

    - Call dataSource.fetchHirers
    - Map ServerException to ServerFailure
    - Map NetworkException to NetworkFailure
    - Return Either<Failure, List<HirerActivity>>
    - _Requirements: 2.2, 9.1, 9.2_
  - [x] 5.4 Implement getApplicants method

    - Call dataSource.fetchApplicants
    - Map ServerException to ServerFailure
    - Map NetworkException to NetworkFailure
    - Return Either<Failure, List<ApplicantActivity>>
    - _Requirements: 3.2, 9.1, 9.2_
  - [x] 5.5 Implement getMyHires method

    - Call dataSource.fetchMyHires
    - Map ServerException to ServerFailure
    - Map NetworkException to NetworkFailure
    - Return Either<Failure, List<MyHireActivity>>
    - _Requirements: 4.2, 9.1, 9.2_

- [x] 6. Create ActivityBloc with events and states

  - [x] 6.1 Define ActivityEvent classes


    - Create abstract ActivityEvent base class extending Equatable
    - Create LoadAppliedJobsRequested event with userId parameter
    - Create LoadHirersRequested event with userId parameter
    - Create LoadApplicantsRequested event with userId parameter
    - Create LoadMyHiresRequested event with userId parameter
    - Create RefreshActivityRequested event with ActivityType and userId parameters
    - _Requirements: 6.3_
  - [x] 6.2 Define ActivityState classes


    - Create abstract ActivityState base class extending Equatable
    - Create ActivityInitial state
    - Create ActivityLoading state with ActivityType parameter
    - Create AppliedJobsLoaded state with List<AppliedJobActivity> parameter
    - Create HirersLoaded state with List<HirerActivity> parameter
    - Create ApplicantsLoaded state with List<ApplicantActivity> parameter
    - Create MyHiresLoaded state with List<MyHireActivity> parameter
    - Create ActivityError state with message and ActivityType parameters
    - _Requirements: 6.3_
  - [x] 6.3 Implement ActivityBloc class


    - Add @injectable annotation
    - Inject all four use cases as dependencies
    - Initialize with ActivityInitial state
    - Create _cache Map<ActivityType, dynamic> for caching loaded data
    - Register event handlers for all five event types
    - _Requirements: 6.3, 10.2, 10.4_
  - [x] 6.4 Implement _onLoadAppliedJobsRequested handler


    - Check cache first, return cached data if available
    - Emit ActivityLoading(ActivityType.appliedJob)
    - Call getAppliedJobsUseCase with userId
    - On success: cache result, emit AppliedJobsLoaded
    - On failure: emit ActivityError with message and type
    - _Requirements: 1.1, 1.2, 1.3, 10.1, 10.2, 10.4_
  - [x] 6.5 Implement _onLoadHirersRequested handler

    - Check cache first, return cached data if available
    - Emit ActivityLoading(ActivityType.hirer)
    - Call getHirersUseCase with userId
    - On success: cache result, emit HirersLoaded
    - On failure: emit ActivityError with message and type
    - _Requirements: 2.1, 2.2, 2.3, 10.1, 10.2, 10.4_
  - [x] 6.6 Implement _onLoadApplicantsRequested handler

    - Check cache first, return cached data if available
    - Emit ActivityLoading(ActivityType.applicant)
    - Call getApplicantsUseCase with userId
    - On success: cache result, emit ApplicantsLoaded
    - On failure: emit ActivityError with message and type
    - _Requirements: 3.1, 3.2, 3.3, 10.1, 10.2, 10.4_
  - [x] 6.7 Implement _onLoadMyHiresRequested handler

    - Check cache first, return cached data if available
    - Emit ActivityLoading(ActivityType.myHire)
    - Call getMyHiresUseCase with userId
    - On success: cache result, emit MyHiresLoaded
    - On failure: emit ActivityError with message and type
    - _Requirements: 4.1, 4.2, 4.3, 10.1, 10.2, 10.4_
  - [x] 6.8 Implement _onRefreshActivityRequested handler

    - Clear cache for specified ActivityType
    - Dispatch appropriate Load event based on ActivityType
    - _Requirements: 10.5_

- [x] 7. Create reusable UI widgets

  - [x] 7.1 Implement UserChip widget


    - Create StatelessWidget with userId, displayName, and optional avatarUrl parameters
    - Display user avatar using CircleAvatar with CachedNetworkImage
    - Display user name in Text widget
    - Style as Material Chip with appropriate padding and colors
    - _Requirements: 8.3_
  - [x] 7.2 Implement SectionHeader widget


    - Create StatelessWidget with title and optional count parameters
    - Display title in bold Text widget
    - Display count badge if provided
    - Add bottom padding for spacing
    - _Requirements: 8.5_
  - [x] 7.3 Implement EmptyActivityState widget


    - Create StatelessWidget with message and icon parameters
    - Display centered Column with icon and message
    - Use theme colors for styling
    - Add padding for visual balance
    - _Requirements: 5.4_
  - [x] 7.4 Implement ActivityTile widget


    - Create StatelessWidget with ActivityEntity and onMessageTap callback parameters
    - Render different layouts based on activity.type using switch expression
    - For jobs: display title, description preview (max 100 chars), budget, location
    - For talents: display category, subcategory, description preview (max 100 chars), price range
    - Include UserChip widget for user information
    - Add prominent "Message" ElevatedButton that calls onMessageTap
    - Wrap in Card widget with appropriate padding and elevation
    - _Requirements: 8.1, 8.2, 8.3, 8.4, 8.5_

- [x] 8. Implement tab pages for each activity section

  - [x] 8.1 Create AppliedJobsTab widget


    - Create StatefulWidget that listens to ActivityBloc
    - Use BlocBuilder<ActivityBloc, ActivityState> for reactive UI
    - Display CircularProgressIndicator when state is ActivityLoading(ActivityType.appliedJob)
    - Display EmptyActivityState when AppliedJobsLoaded with empty list
    - Display ListView.builder with ActivityTile widgets when AppliedJobsLoaded with data
    - Display error message with retry button when ActivityError
    - Implement RefreshIndicator for pull-to-refresh functionality
    - Dispatch LoadAppliedJobsRequested event in initState
    - _Requirements: 1.1, 1.3, 5.2, 5.3, 5.4, 5.5, 10.1, 10.3, 10.5_
  - [x] 8.2 Create HirersTab widget


    - Create StatefulWidget that listens to ActivityBloc
    - Use BlocBuilder<ActivityBloc, ActivityState> for reactive UI
    - Display CircularProgressIndicator when state is ActivityLoading(ActivityType.hirer)
    - Display EmptyActivityState when HirersLoaded with empty list
    - Display ListView.builder with ActivityTile widgets when HirersLoaded with data
    - Display error message with retry button when ActivityError
    - Implement RefreshIndicator for pull-to-refresh functionality
    - Dispatch LoadHirersRequested event in initState
    - _Requirements: 2.1, 2.3, 5.2, 5.3, 5.4, 5.5, 10.1, 10.3, 10.5_
  - [x] 8.3 Create ApplicantsTab widget


    - Create StatefulWidget that listens to ActivityBloc
    - Use BlocBuilder<ActivityBloc, ActivityState> for reactive UI
    - Display CircularProgressIndicator when state is ActivityLoading(ActivityType.applicant)
    - Display EmptyActivityState when ApplicantsLoaded with empty list
    - Display ListView.builder with ActivityTile widgets when ApplicantsLoaded with data
    - Display error message with retry button when ActivityError
    - Implement RefreshIndicator for pull-to-refresh functionality
    - Dispatch LoadApplicantsRequested event in initState
    - _Requirements: 3.1, 3.3, 5.2, 5.3, 5.4, 5.5, 10.1, 10.3, 10.5_
  - [x] 8.4 Create MyHiresTab widget


    - Create StatefulWidget that listens to ActivityBloc
    - Use BlocBuilder<ActivityBloc, ActivityState> for reactive UI
    - Display CircularProgressIndicator when state is ActivityLoading(ActivityType.myHire)
    - Display EmptyActivityState when MyHiresLoaded with empty list
    - Display ListView.builder with ActivityTile widgets when MyHiresLoaded with data
    - Display error message with retry button when ActivityError
    - Implement RefreshIndicator for pull-to-refresh functionality
    - Dispatch LoadMyHiresRequested event in initState
    - _Requirements: 4.1, 4.3, 5.2, 5.3, 5.4, 5.5, 10.1, 10.3, 10.5_

- [x] 9. Implement ActivityCenterPage with tab navigation


  - Create StatefulWidget with DefaultTabController
  - Create AppBar with title "Activity Center"
  - Create TabBar with four tabs: "Applied Jobs", "Hirers", "Applicants", "My Hires"
  - Create TabBarView with four tab pages: AppliedJobsTab, HirersTab, ApplicantsTab, MyHiresTab
  - Wrap in BlocProvider to provide ActivityBloc to all tabs
  - Get current user ID from authentication and pass to tab pages
  - _Requirements: 5.1, 5.2, 10.1_

- [x] 10. Implement chat integration in ActivityTile

  - [x] 10.1 Create _handleMessageTap method in ActivityTile

    - Get current user ID from authentication context
    - Determine jobId, talentId, and otherUserId based on activity type
    - For AppliedJobActivity: set jobId = activity.job.id, otherUserId = activity.posterUserId
    - For HirerActivity: set talentId = activity.talent.id, otherUserId = activity.hirerUserId
    - For ApplicantActivity: set jobId = activity.job.id, otherUserId = selected applicant userId
    - For MyHireActivity: set talentId = activity.talent.id, otherUserId = activity.providerUserId
    - _Requirements: 1.4, 2.4, 3.4, 4.4_
  - [x] 10.2 Integrate CreateOrGetChatUseCase

    - Get ChatBloc from context using context.read<ChatBloc>()
    - Dispatch CreateOrGetChatRequested event with userId1, userId2, jobId, talentId
    - Listen to ChatBloc stream for state changes
    - _Requirements: 1.4, 2.4, 3.4, 4.4_
  - [x] 10.3 Handle chat navigation

    - When ChatCreated state is received, extract chat.id
    - Navigate to chat screen using context.push('/chat/${chatId}')
    - When ChatError state is received, display SnackBar with error message
    - _Requirements: 1.5, 2.5, 3.5, 4.5, 9.3_

- [x] 11. Remove chat functionality from detail pages


  - [x] 11.1 Update JobDetailPage


    - Remove any "Contact", "Message", or chat-related buttons
    - Remove imports for CreateOrGetChatUseCase and ChatBloc
    - Remove any chat-related event dispatching code
    - Add informational text: "Visit Activity Center to message about this job"
    - _Requirements: 7.1, 7.3_
  - [x] 11.2 Update TalentDetailPage


    - Remove any "Contact", "Message", or chat-related buttons
    - Remove imports for CreateOrGetChatUseCase and ChatBloc
    - Remove any chat-related event dispatching code
    - Add informational text: "Visit Activity Center to message about this talent"
    - _Requirements: 7.2, 7.4_

- [x] 12. Add Activity Center route to navigation


  - Update go_router configuration to add '/activity-center' route
  - Wrap ActivityCenterPage in BlocProvider for ActivityBloc
  - Use getIt<ActivityBloc>() to create bloc instance
  - Add navigation item to main navigation drawer or bottom navigation bar
  - _Requirements: 7.5_

- [x] 13. Run code generation and verify DI setup


  - Run `flutter pub run build_runner build --delete-conflicting-outputs` to generate json_serializable code
  - Run `flutter pub run build_runner build --delete-conflicting-outputs` to generate injectable DI code
  - Verify all @injectable and @lazySingleton classes are registered in injection.config.dart
  - Verify no compilation errors exist
  - _Requirements: 6.2, 6.4_
