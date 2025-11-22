# Requirements Document

## Introduction

The Jobs Module enables providers to post part-time job opportunities and allows students to discover, browse, and apply to jobs within a 10 km radius of their location. The module supports complete job lifecycle management including creation, editing, application tracking, and status management (open, hired, closed).

## Glossary

- **Job System**: The complete jobs feature module within PartTimePal
- **Provider**: A user who posts job opportunities
- **Student**: A user who browses and applies to jobs
- **Job Entity**: A posted job opportunity with details like title, description, budget, location, and status
- **Applicant**: A student who has applied to a specific job
- **Radius Filter**: Geographic filtering mechanism that limits job discovery to 10 km from user's location
- **Job Status**: Current state of a job (open, hired, closed)
- **Firestore**: Firebase Cloud Firestore database service
- **BLoC**: Business Logic Component pattern for state management
- **Clean Architecture**: Layered architecture pattern separating domain, data, and presentation concerns

## Requirements

### Requirement 1: Job Creation

**User Story:** As a provider, I want to post a new job opportunity with all relevant details, so that students can discover and apply to my job posting.

#### Acceptance Criteria

1. WHEN a provider submits a valid job form, THE Job System SHALL create a new job document in Firestore with all provided fields
2. THE Job System SHALL validate that title, description, budget, schedule, category, and location fields are provided before creation
3. WHEN a job is created, THE Job System SHALL set the status to "open" and record the creation timestamp
4. THE Job System SHALL associate the job with the provider's user ID as the postedBy field
5. WHEN job creation succeeds, THE Job System SHALL navigate the provider to the job details page

### Requirement 2: Job Discovery

**User Story:** As a student, I want to browse jobs within 10 km of my location, so that I can find relevant part-time opportunities nearby.

#### Acceptance Criteria

1. WHEN a student requests nearby jobs, THE Job System SHALL fetch jobs from Firestore and filter by 10 km radius using Haversine distance calculation
2. THE Job System SHALL display only jobs with status "open" in the browsing list
3. WHEN no jobs exist within the radius, THE Job System SHALL display an appropriate empty state message
4. THE Job System SHALL display job cards showing title, category, budget, and distance from user
5. WHEN the student's location is unavailable, THE Job System SHALL prompt for location permission or manual location entry

### Requirement 3: Job Application

**User Story:** As a student, I want to apply to a job posting, so that the provider knows I am interested in the opportunity.

#### Acceptance Criteria

1. WHEN a student applies to a job, THE Job System SHALL add the student's user ID to the job's applicants array using Firestore arrayUnion
2. THE Job System SHALL prevent a student from applying to their own posted job
3. WHEN a student has already applied to a job, THE Job System SHALL display "Applied" status instead of the apply button
4. WHEN application succeeds, THE Job System SHALL update the job's updatedAt timestamp
5. THE Job System SHALL display a success confirmation when application is submitted

### Requirement 4: Job Details View

**User Story:** As a user, I want to view complete details of a job posting, so that I can make an informed decision about applying or managing the job.

#### Acceptance Criteria

1. WHEN a user selects a job, THE Job System SHALL fetch and display all job fields including title, description, budget, negotiable flag, schedule, category, location, status, and applicant count
2. WHERE the user is the job owner, THE Job System SHALL display edit and delete action buttons
3. WHERE the user is a student and not the owner, THE Job System SHALL display the apply button
4. THE Job System SHALL calculate and display the distance from the user's current location to the job location
5. WHEN the job status is not "open", THE Job System SHALL disable the apply button and display the current status

### Requirement 5: Job Editing

**User Story:** As a provider, I want to edit my posted job details, so that I can update information or correct mistakes.

#### Acceptance Criteria

1. WHEN a provider accesses the edit page, THE Job System SHALL pre-fill the form with current job data
2. THE Job System SHALL allow editing of title, description, budget, negotiable flag, schedule, and category fields
3. THE Job System SHALL prevent editing of location, postedBy, applicants, and createdAt fields
4. WHEN the provider submits valid changes, THE Job System SHALL update the job document in Firestore and set updatedAt timestamp
5. WHERE the user is not the job owner, THE Job System SHALL deny access to the edit page

### Requirement 6: Job Deletion

**User Story:** As a provider, I want to delete my posted job, so that I can remove opportunities that are no longer available.

#### Acceptance Criteria

1. WHEN a provider requests job deletion, THE Job System SHALL display a confirmation dialog
2. WHEN deletion is confirmed, THE Job System SHALL remove the job document from Firestore
3. WHERE the user is not the job owner, THE Job System SHALL deny the deletion request
4. WHEN deletion succeeds, THE Job System SHALL navigate the provider back to the jobs browsing page
5. THE Job System SHALL handle deletion errors gracefully and display appropriate error messages

### Requirement 7: Job Status Management

**User Story:** As a provider, I want to update the status of my job posting, so that I can indicate when I have hired someone or closed the position.

#### Acceptance Criteria

1. THE Job System SHALL support three status values: "open", "hired", and "closed"
2. WHEN a provider changes job status, THE Job System SHALL update the status field in Firestore
3. WHERE the user is not the job owner, THE Job System SHALL deny status change requests
4. WHEN status changes to "hired" or "closed", THE Job System SHALL prevent new applications
5. THE Job System SHALL update the updatedAt timestamp when status changes

### Requirement 8: Data Persistence and Sync

**User Story:** As a user, I want my job data to be reliably stored and synchronized, so that I can access current information across devices.

#### Acceptance Criteria

1. THE Job System SHALL store all job data in Firestore under the "jobs" collection
2. WHEN network connectivity is lost, THE Job System SHALL display an appropriate error message
3. THE Job System SHALL use Firestore transactions for concurrent-safe applicant array updates
4. THE Job System SHALL validate data types and constraints before writing to Firestore
5. WHEN Firestore operations fail, THE Job System SHALL provide clear error messages to the user

### Requirement 9: Navigation and Routing

**User Story:** As a user, I want to navigate between job-related screens seamlessly, so that I can efficiently manage and browse job postings.

#### Acceptance Criteria

1. THE Job System SHALL provide routes for /jobs, /jobs/create, /jobs/:id, and /jobs/edit/:id
2. WHEN a user navigates to a job route, THE Job System SHALL use go_router for type-safe navigation
3. THE Job System SHALL pass job IDs as route parameters for details and edit pages
4. WHEN navigation fails, THE Job System SHALL handle errors gracefully and redirect appropriately
5. THE Job System SHALL maintain navigation state for proper back button behavior

### Requirement 10: Error Handling and User Feedback

**User Story:** As a user, I want clear feedback on my actions and any errors that occur, so that I understand what is happening and can take corrective action.

#### Acceptance Criteria

1. WHEN any operation fails, THE Job System SHALL display a user-friendly error message
2. THE Job System SHALL show loading indicators during asynchronous operations
3. WHEN validation fails, THE Job System SHALL highlight invalid fields and display specific error messages
4. THE Job System SHALL provide success confirmations for create, update, delete, and apply operations
5. WHEN permission errors occur, THE Job System SHALL explain the required permissions clearly
