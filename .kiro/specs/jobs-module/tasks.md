# Implementation Plan

- [x] 1. Set up domain layer entities and repository interface


  - Create JobEntity with all required fields (id, postedBy, title, description, budget, negotiable, schedule, category, location, applicants, status, createdAt, updatedAt)
  - Define JobRepository abstract interface with methods: addJob, updateJob, deleteJob, applyToJob, getNearbyJobs, getJobById
  - Ensure JobEntity extends Equatable for value comparison
  - _Requirements: 1.1, 1.2, 1.3, 1.4, 2.1, 3.1, 4.1, 5.1, 6.1, 7.1_

- [x] 2. Implement domain layer use cases

  - [x] 2.1 Create AddJobUseCase with validation logic


    - Validate required fields (title, description, budget, schedule, category, location)
    - Validate budget >= 0
    - Set initial status to "open" and timestamps
    - Call repository.addJob() and return result
    - _Requirements: 1.1, 1.2, 1.3, 1.4_
  
  - [x] 2.2 Create UpdateJobUseCase with ownership validation


    - Validate ownership (postedBy matches current user)
    - Validate updated fields
    - Preserve immutable fields (postedBy, applicants, createdAt)
    - Update updatedAt timestamp
    - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5_
  
  - [x] 2.3 Create DeleteJobUseCase with ownership validation


    - Validate ownership before deletion
    - Call repository.deleteJob()
    - _Requirements: 6.1, 6.2, 6.3, 6.4_
  
  - [x] 2.4 Create ApplyToJobUseCase with application validation


    - Validate user is not job owner
    - Validate user hasn't already applied
    - Validate job status is "open"
    - Call repository.applyToJob()
    - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5_
  
  - [x] 2.5 Create GetNearbyJobsUseCase for proximity search


    - Accept LocationEntity and radius parameter (default 10km)
    - Call repository.getNearbyJobs()
    - Return sorted list by distance
    - _Requirements: 2.1, 2.2, 2.3, 2.4_
  
  - [x] 2.6 Create GetJobByIdUseCase for job details


    - Accept job ID parameter
    - Call repository.getJobById()
    - Return single JobEntity
    - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5_

- [x] 3. Implement data layer models with JSON serialization


  - Create JobModel extending JobEntity with json_serializable annotations
  - Use fieldRename: FieldRename.snake for Firestore compatibility
  - Use explicitToJson: true for nested LocationModel serialization
  - Implement fromJson, toJson, fromFirestore, and toFirestore methods
  - Handle Firestore Timestamp conversion for createdAt and updatedAt
  - _Requirements: 8.1, 8.2, 8.3, 8.4_

- [x] 4. Implement data layer remote data source

  - [x] 4.1 Create JobRemoteDataSource interface


    - Define methods: createJob, updateJob, deleteJob, applyToJob, fetchAllOpenJobs, fetchJobById
    - _Requirements: 8.1, 8.2_
  
  - [x] 4.2 Implement JobRemoteDataSourceImpl with Firestore operations

    - Implement createJob using Firestore .add() method
    - Implement updateJob using Firestore .update() method
    - Implement deleteJob using Firestore .delete() method
    - Implement applyToJob using FieldValue.arrayUnion for concurrency-safe array updates
    - Implement fetchAllOpenJobs with where('status', isEqualTo: 'open') query
    - Implement fetchJobById using .doc().get() method
    - Throw ServerException on Firestore errors
    - _Requirements: 8.1, 8.2, 8.3, 8.4, 8.5_

- [x] 5. Implement data layer repository


  - Create JobRepositoryImpl implementing JobRepository interface
  - Inject JobRemoteDataSource dependency
  - Implement addJob by calling dataSource.createJob() and wrapping in Either
  - Implement updateJob by calling dataSource.updateJob() and wrapping in Either
  - Implement deleteJob by calling dataSource.deleteJob() and wrapping in Either
  - Implement applyToJob with validation (fetch job, check ownership, check already applied, check status) then call dataSource.applyToJob()
  - Implement getNearbyJobs with Haversine distance filtering and sorting logic
  - Implement getJobById by calling dataSource.fetchJobById() and wrapping in Either
  - Map exceptions to Failure types (ServerException → ServerFailure, etc.)
  - _Requirements: 2.1, 2.2, 3.1, 3.2, 3.3, 8.1, 8.2, 8.3, 8.4, 8.5_

- [x] 6. Implement presentation layer BLoC

  - [x] 6.1 Create JobEvent classes


    - Define sealed JobEvent base class
    - Create AddJobRequested, UpdateJobRequested, DeleteJobRequested, ApplyToJobRequested, LoadNearbyJobsRequested, LoadJobDetailsRequested events
    - All events extend Equatable
    - _Requirements: 1.5, 2.5, 3.5, 4.1, 5.1, 6.1_
  
  - [x] 6.2 Create JobState classes


    - Define sealed JobState base class
    - Create JobInitial, JobLoading, JobCreated, JobUpdated, JobDeleted, JobApplied, JobsLoaded, JobDetailsLoaded, JobError states
    - All states extend Equatable
    - _Requirements: 10.1, 10.2, 10.3, 10.4, 10.5_
  
  - [x] 6.3 Implement JobBloc with event handlers


    - Inject all use cases (AddJobUseCase, UpdateJobUseCase, DeleteJobUseCase, ApplyToJobUseCase, GetNearbyJobsUseCase, GetJobByIdUseCase)
    - Handle AddJobRequested: emit JobLoading, call addJobUseCase, emit JobCreated or JobError
    - Handle UpdateJobRequested: emit JobLoading, call updateJobUseCase, emit JobUpdated or JobError
    - Handle DeleteJobRequested: emit JobLoading, call deleteJobUseCase, emit JobDeleted or JobError
    - Handle ApplyToJobRequested: emit JobLoading, call applyToJobUseCase, emit JobApplied or JobError
    - Handle LoadNearbyJobsRequested: emit JobLoading, call getNearbyJobsUseCase, emit JobsLoaded or JobError
    - Handle LoadJobDetailsRequested: emit JobLoading, call getJobByIdUseCase, emit JobDetailsLoaded or JobError
    - Extract user-friendly error messages from Failure objects
    - _Requirements: 1.5, 2.5, 3.5, 4.1, 5.1, 6.1, 7.1, 10.1, 10.2, 10.3, 10.4, 10.5_

- [x] 7. Implement presentation layer widgets

  - [x] 7.1 Create JobCard widget


    - Display job title, category, budget, distance, negotiable indicator
    - Show status badge if not "open"
    - Handle tap to navigate to job details
    - Use Card with elevation and rounded corners
    - _Requirements: 2.4, 4.1_
  
  - [x] 7.2 Create JobCategorySelector widget


    - Dropdown with predefined categories: "Home Services", "Tutoring", "Delivery", "Event Help", "Tech Support", "Other"
    - Validate required selection
    - Custom styling to match app theme
    - _Requirements: 1.1, 1.2_
  
  - [x] 7.3 Create BudgetInputField widget


    - Numeric text field with currency formatting
    - Validate >= 0
    - Show currency symbol
    - Support decimal input (2 places)
    - Display error message for invalid input
    - _Requirements: 1.1, 1.2_

- [x] 8. Implement presentation layer pages

  - [x] 8.1 Create JobCreationPage


    - Build form with fields: title, description, budget, negotiable toggle, schedule, category selector
    - Display user location from LocationBloc (read-only)
    - Implement form validation
    - Handle submit button tap: dispatch AddJobRequested event
    - Show loading indicator during creation
    - Navigate to job details on JobCreated state
    - Display error message on JobError state
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5_
  
  - [x] 8.2 Create JobBrowsingPage


    - Display list of JobCard widgets
    - Dispatch LoadNearbyJobsRequested event on page load with user location
    - Show loading indicator during JobLoading state
    - Display jobs on JobsLoaded state
    - Show empty state when no jobs found
    - Implement pull-to-refresh functionality
    - Add floating action button for job creation
    - Handle navigation to job details on card tap
    - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5_
  
  - [x] 8.3 Create JobDetailsPage


    - Accept jobId parameter
    - Dispatch LoadJobDetailsRequested event on page load
    - Display all job fields: title, category, budget, negotiable, schedule, description, distance, applicant count, status, posted date
    - Conditionally show action buttons based on user role (owner: edit/delete/status change, student: apply)
    - Show "Applied" badge if user already applied
    - Disable apply button if status is not "open"
    - Handle apply button tap: dispatch ApplyToJobRequested event
    - Handle edit button tap: navigate to JobEditPage
    - Handle delete button tap: show confirmation dialog, dispatch DeleteJobRequested event
    - Navigate back on JobDeleted state
    - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5, 4.1, 4.2, 4.3, 4.4, 4.5, 6.1, 6.2, 6.3, 6.4, 6.5_
  
  - [x] 8.4 Create JobEditPage


    - Accept jobId parameter
    - Dispatch LoadJobDetailsRequested event to fetch current job data
    - Pre-populate form with existing job data
    - Use same form fields as JobCreationPage (except location)
    - Prevent editing of immutable fields (location, postedBy, applicants, createdAt)
    - Handle update button tap: dispatch UpdateJobRequested event
    - Show loading indicator during update
    - Navigate back to details on JobUpdated state
    - Display error message on JobError state
    - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5_

- [x] 9. Set up dependency injection


  - Add @LazySingleton annotation to JobRemoteDataSourceImpl
  - Add @LazySingleton annotation to JobRepositoryImpl
  - Add @lazySingleton annotation to all use cases
  - Add @injectable annotation to JobBloc
  - Run build_runner to generate injection code
  - _Requirements: 8.1, 8.2_

- [x] 10. Integrate navigation routes



  - Add /jobs route for JobBrowsingPage in app_router.dart
  - Add /jobs/create route for JobCreationPage
  - Add /jobs/:id route for JobDetailsPage with jobId parameter
  - Add /jobs/edit/:id route for JobEditPage with jobId parameter
  - Update HomePage to include navigation to /jobs
  - _Requirements: 9.1, 9.2, 9.3, 9.4, 9.5_

- [ ] 11. Write unit tests for domain layer
  - Test JobEntity equality and immutability
  - Test AddJobUseCase validation logic
  - Test UpdateJobUseCase ownership validation
  - Test ApplyToJobUseCase application validation
  - Test GetNearbyJobsUseCase with mock repository
  - _Requirements: 10.1, 10.2, 10.3, 10.4, 10.5_

- [ ] 12. Write unit tests for data layer
  - Test JobModel JSON serialization and deserialization
  - Test JobRepositoryImpl error mapping
  - Test JobRepositoryImpl distance filtering logic
  - Test JobRemoteDataSourceImpl with mock Firestore
  - _Requirements: 8.4, 8.5, 10.1, 10.2, 10.3, 10.4, 10.5_

- [ ] 13. Write unit tests for presentation layer
  - Test JobBloc event handling and state emissions
  - Mock all use cases for BLoC tests
  - Test error state emissions with failure messages
  - _Requirements: 10.1, 10.2, 10.3, 10.4, 10.5_

- [ ] 14. Write widget tests
  - Test JobCreationPage form validation
  - Test JobBrowsingPage list rendering
  - Test JobDetailsPage conditional button rendering
  - Test JobCard display and tap interaction
  - _Requirements: 10.1, 10.2, 10.3, 10.4, 10.5_
