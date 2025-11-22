# Requirements Document

## Introduction

The Activity Center Module is a centralized hub for managing all user interactions within the PartTimePal application. It consolidates four distinct activity streams: Applied Jobs (for students tracking their applications), Hirers (service providers who want to hire a talent), Applicants (job posters viewing who applied to their jobs), and My Hires (talents that users have chosen to hire). This module replaces the scattered chat entry points from JobDetailPage and TalentDetailPage, making chat accessible exclusively through the Activity Center for better user experience and interaction tracking.

## Glossary

- **Activity Center**: The centralized module that displays all user interactions across jobs and talents
- **Applied Jobs**: Jobs that the current user (as a student) has applied to
- **Hirers**: Service providers who have expressed interest in hiring the current user's talent profile
- **Applicants**: Students who have applied to jobs posted by the current user
- **My Hires**: Talent profiles that the current user has chosen to hire
- **Activity System**: The PartTimePal backend system managing activity data via Firestore
- **Chat System**: The existing PartTimePal chat module for messaging between users
- **User Interface**: The Flutter-based presentation layer displaying activity information
- **Activity Tile**: A reusable UI component displaying a single activity item
- **Message Button**: An interactive button that initiates or navigates to a chat conversation

## Requirements

### Requirement 1

**User Story:** As a student user, I want to view all jobs I have applied to in one place, so that I can track my application status and initiate conversations with job posters

#### Acceptance Criteria

1. WHEN the student user navigates to the Activity Center, THE Activity System SHALL display the Applied Jobs tab as one of the available sections
2. WHEN the Applied Jobs tab is selected, THE Activity System SHALL query Firestore using `jobs.where("applicants", arrayContains: userId)` to retrieve all jobs where the user is listed as an applicant
3. WHEN the Applied Jobs query completes successfully, THE User Interface SHALL display each job as an Activity Tile showing job title, description, budget, and location
4. WHEN the user taps the Message button on an Applied Jobs tile, THE Activity System SHALL invoke CreateOrGetChatUseCase with the jobId parameter to create or retrieve the chat conversation
5. WHEN the chat is created or retrieved successfully, THE User Interface SHALL navigate to the chat screen using `context.push("/chat/${chatId}")`

### Requirement 2

**User Story:** As a service provider, I want to see who wants to hire my talent profile, so that I can respond to potential clients and manage hiring requests

#### Acceptance Criteria

1. WHEN the service provider navigates to the Activity Center, THE Activity System SHALL display the Hirers tab as one of the available sections
2. WHEN the Hirers tab is selected, THE Activity System SHALL query Firestore using `talents.where("user_id", isEqualTo: userId).where("hirers", arrayContains: userId)` to retrieve all talent profiles where the user is both the owner and listed as a hirer
3. WHEN the Hirers query completes successfully, THE User Interface SHALL display each hirer as an Activity Tile showing the talent category, subcategory, description, and hirer information
4. WHEN the user taps the Message button on a Hirers tile, THE Activity System SHALL invoke CreateOrGetChatUseCase with the talentId parameter to create or retrieve the chat conversation
5. WHEN the chat is created or retrieved successfully, THE User Interface SHALL navigate to the chat screen using `context.push("/chat/${chatId}")`

### Requirement 3

**User Story:** As a job poster, I want to view all applicants who applied to my jobs, so that I can review candidates and communicate with potential hires

#### Acceptance Criteria

1. WHEN the job poster navigates to the Activity Center, THE Activity System SHALL display the Applicants tab as one of the available sections
2. WHEN the Applicants tab is selected, THE Activity System SHALL query Firestore using `jobs.where("posted_by", isEqualTo: userId)` to retrieve all jobs posted by the current user
3. WHEN the Applicants query completes successfully, THE User Interface SHALL display each job with its applicants as Activity Tiles showing job title, applicant count, and applicant details
4. WHEN the user taps the Message button on an Applicants tile, THE Activity System SHALL invoke CreateOrGetChatUseCase with the jobId parameter and the selected applicant's userId to create or retrieve the chat conversation
5. WHEN the chat is created or retrieved successfully, THE User Interface SHALL navigate to the chat screen using `context.push("/chat/${chatId}")`

### Requirement 4

**User Story:** As a user who hires talent, I want to see all the talents I have hired, so that I can manage my hired service providers and maintain communication

#### Acceptance Criteria

1. WHEN the user navigates to the Activity Center, THE Activity System SHALL display the My Hires tab as one of the available sections
2. WHEN the My Hires tab is selected, THE Activity System SHALL query Firestore using `talents.where("hirers", arrayContains: userId)` to retrieve all talent profiles where the user is listed as a hirer
3. WHEN the My Hires query completes successfully, THE User Interface SHALL display each hired talent as an Activity Tile showing talent category, subcategory, description, and provider information
4. WHEN the user taps the Message button on a My Hires tile, THE Activity System SHALL invoke CreateOrGetChatUseCase with the talentId parameter to create or retrieve the chat conversation
5. WHEN the chat is created or retrieved successfully, THE User Interface SHALL navigate to the chat screen using `context.push("/chat/${chatId}")`

### Requirement 5

**User Story:** As a user, I want the Activity Center to use a tab-based interface, so that I can easily switch between different activity sections

#### Acceptance Criteria

1. WHEN the user navigates to the Activity Center, THE User Interface SHALL display a tab bar with four tabs labeled "Applied Jobs", "Hirers", "Applicants", and "My Hires"
2. WHEN the user taps on any tab, THE User Interface SHALL switch to the corresponding activity section without reloading the entire page
3. WHEN a tab is loading data, THE User Interface SHALL display a loading indicator specific to that tab's content area
4. WHEN a tab has no data to display, THE User Interface SHALL show an empty state message appropriate to that section
5. WHEN a tab encounters an error loading data, THE User Interface SHALL display an error message with a retry option

### Requirement 6

**User Story:** As a developer, I want the Activity Center to follow Clean Architecture with BLoC pattern, so that the codebase is maintainable and testable

#### Acceptance Criteria

1. THE Activity System SHALL implement a domain layer containing ActivityEntity, abstract repositories, and use cases for each activity type
2. THE Activity System SHALL implement a data layer containing ActivityRemoteDataSource using Firestore and ActivityRepositoryImpl
3. THE Activity System SHALL implement a presentation layer using ActivityBloc with events for LoadApplied, LoadApplicants, LoadHirers, and LoadMyHires
4. THE Activity System SHALL use get_it and injectable for dependency injection configuration
5. THE Activity System SHALL use json_serializable for data model serialization and deserialization

### Requirement 7

**User Story:** As a user, I want chat functionality removed from job and talent detail pages, so that all messaging is centralized in the Activity Center

#### Acceptance Criteria

1. THE Activity System SHALL ensure that JobDetailPage does not contain any chat initiation buttons or navigation to chat screens
2. THE Activity System SHALL ensure that TalentDetailPage does not contain any chat initiation buttons or navigation to chat screens
3. WHEN a user views a job detail page, THE User Interface SHALL not display any messaging or contact options
4. WHEN a user views a talent detail page, THE User Interface SHALL not display any messaging or contact options
5. THE Activity System SHALL provide all chat access exclusively through the Activity Center module

### Requirement 8

**User Story:** As a user, I want each activity tile to display relevant information clearly, so that I can quickly understand the context before initiating a conversation

#### Acceptance Criteria

1. WHEN an Activity Tile is displayed for a job, THE User Interface SHALL show the job title, description preview (maximum 100 characters), budget, and location
2. WHEN an Activity Tile is displayed for a talent, THE User Interface SHALL show the talent category, subcategory, description preview (maximum 100 characters), and price range
3. WHEN an Activity Tile displays user information, THE User Interface SHALL show a UserChip widget with the user's name or identifier
4. WHEN an Activity Tile is rendered, THE User Interface SHALL include a prominent Message button for initiating chat
5. THE User Interface SHALL ensure all Activity Tiles follow a consistent visual design pattern across all four activity sections

### Requirement 9

**User Story:** As a user, I want the Activity Center to handle errors gracefully, so that I understand what went wrong and can take corrective action

#### Acceptance Criteria

1. WHEN a Firestore query fails due to network issues, THE Activity System SHALL emit an error state with a user-friendly message indicating connectivity problems
2. WHEN a Firestore query fails due to permission issues, THE Activity System SHALL emit an error state with a message indicating authentication or authorization problems
3. WHEN the CreateOrGetChatUseCase fails, THE User Interface SHALL display a snackbar or dialog with an error message and not navigate to the chat screen
4. WHEN an error state is displayed, THE User Interface SHALL provide a retry button to attempt the operation again
5. THE Activity System SHALL log all errors to the console for debugging purposes while displaying user-friendly messages in the UI

### Requirement 10

**User Story:** As a user, I want the Activity Center to load data efficiently, so that I experience fast response times and smooth interactions

#### Acceptance Criteria

1. WHEN the Activity Center is first opened, THE Activity System SHALL load only the data for the initially selected tab
2. WHEN the user switches to a different tab, THE Activity System SHALL load that tab's data only if it has not been loaded previously
3. WHEN data is being loaded, THE User Interface SHALL display a loading indicator without blocking user interaction with other tabs
4. THE Activity System SHALL cache loaded data in the BLoC state to avoid redundant Firestore queries when switching between tabs
5. WHEN the user pulls to refresh on any tab, THE Activity System SHALL reload that tab's data from Firestore and update the cached state
