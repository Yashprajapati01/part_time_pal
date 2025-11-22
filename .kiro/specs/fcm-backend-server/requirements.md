# Requirements Document

## Introduction

This document specifies the requirements for implementing a complete FCM (Firebase Cloud Messaging) v1 notification system for PartTimePal using a backend server architecture. The system enables real-time push notifications for job applications, talent hires, and chat messages through a dedicated Node.js backend server that securely handles FCM v1 API calls using service account credentials.

## Glossary

- **FCM**: Firebase Cloud Messaging - Google's cross-platform messaging solution
- **FCM v1 API**: The latest version of Firebase Cloud Messaging API requiring OAuth 2.0 authentication
- **Backend Server**: A Node.js Express server that handles FCM notification sending
- **Service Account**: A special Google account used for server-to-server authentication
- **FCM Token**: A unique device identifier used to send notifications to specific devices
- **Notification System**: The complete backend and Flutter client implementation for push notifications
- **Flutter Client**: The mobile application built with Flutter framework
- **Provider**: A user who posts jobs and hires talents
- **Student**: A user who posts talents and applies to jobs
- **Apply Flow**: The process when a student applies to a provider's job
- **Hire Flow**: The process when a provider hires a student's talent
- **Chat Flow**: The messaging interaction between two users
- **Notification Router**: Flutter component that handles navigation based on notification type
- **Notification API Service**: Flutter service that communicates with the backend server

## Requirements

### Requirement 1: Backend Server Infrastructure

**User Story:** As a system administrator, I want a secure Node.js backend server that handles FCM v1 notifications, so that the Flutter app can send notifications without exposing service account credentials.

#### Acceptance Criteria

1. WHEN the Backend Server is initialized, THE Backend Server SHALL load service account credentials from environment variables
2. WHEN the Backend Server starts, THE Backend Server SHALL configure CORS to accept requests from the Flutter Client
3. WHEN the Backend Server receives a request, THE Backend Server SHALL log the request details including timestamp, endpoint, and payload
4. WHEN the Backend Server encounters an error, THE Backend Server SHALL return a JSON response with error details and appropriate HTTP status code
5. THE Backend Server SHALL expose three POST endpoints: /notify/apply, /notify/hire, and /notify/chat

### Requirement 2: FCM Token Management

**User Story:** As a user, I want my device's FCM token stored securely in Firestore after login, so that I can receive push notifications on my device.

#### Acceptance Criteria

1. WHEN a user logs in successfully, THE Flutter Client SHALL retrieve the device FCM token from Firebase Messaging
2. WHEN the FCM token is retrieved, THE Flutter Client SHALL store the token in Firestore under users/{uid}/fcmToken
3. WHEN the FCM token is stored, THE Flutter Client SHALL update the fcmTokenUpdatedAt field with server timestamp
4. WHEN the FCM token changes, THE Flutter Client SHALL listen for token refresh events and update Firestore
5. IF the FCM token retrieval fails, THEN THE Flutter Client SHALL log the error and retry after 5 seconds

### Requirement 3: Apply Notification Flow

**User Story:** As a job provider, I want to receive a push notification when a student applies to my job, so that I can review the application promptly.

#### Acceptance Criteria

1. WHEN a student applies to a job, THE Flutter Client SHALL call the Backend Server /notify/apply endpoint with targetUserId, senderId, jobId, title, and body
2. WHEN the Backend Server receives an apply notification request, THE Backend Server SHALL fetch the target user's FCM token from Firestore
3. WHEN the FCM token is retrieved, THE Backend Server SHALL construct an FCM v1 payload with notification and data fields
4. WHEN the FCM payload is constructed, THE Backend Server SHALL send the notification using firebase-admin messaging API
5. WHEN the notification is sent successfully, THE Backend Server SHALL return JSON response with success: true

### Requirement 4: Hire Notification Flow

**User Story:** As a student with a talent listing, I want to receive a push notification when a provider wants to hire me, so that I can respond to the hiring request.

#### Acceptance Criteria

1. WHEN a provider hires a talent, THE Flutter Client SHALL call the Backend Server /notify/hire endpoint with targetUserId, senderId, talentId, title, and body
2. WHEN the Backend Server receives a hire notification request, THE Backend Server SHALL fetch the target user's FCM token from Firestore
3. WHEN the FCM token is retrieved, THE Backend Server SHALL construct an FCM v1 payload with type: "hire" in data field
4. WHEN the FCM payload is constructed, THE Backend Server SHALL include talentId and senderId in the data field
5. WHEN the notification is sent successfully, THE Backend Server SHALL return HTTP status 200 with success confirmation

### Requirement 5: Chat Notification Flow

**User Story:** As a user engaged in a chat, I want to receive push notifications for new messages, so that I can respond to messages in real-time.

#### Acceptance Criteria

1. WHEN a user sends a chat message, THE Flutter Client SHALL call the Backend Server /notify/chat endpoint with targetUserId, senderId, chatId, title, and body
2. WHEN the Backend Server receives a chat notification request, THE Backend Server SHALL fetch the target user's FCM token from Firestore
3. WHEN the FCM token is retrieved, THE Backend Server SHALL construct an FCM v1 payload with type: "chat" and chatId in data field
4. WHEN the notification includes message text, THE Backend Server SHALL include the message preview in the body field
5. WHEN the notification is sent successfully, THE Backend Server SHALL log the delivery confirmation

### Requirement 6: Notification Routing

**User Story:** As a user, I want to be navigated to the relevant screen when I tap a notification, so that I can view the content related to the notification.

#### Acceptance Criteria

1. WHEN a user taps an apply notification, THE Notification Router SHALL navigate to the Activity Center Applicants tab
2. WHEN a user taps a hire notification, THE Notification Router SHALL navigate to the Activity Center Hirers tab
3. WHEN a user taps a chat notification, THE Notification Router SHALL navigate to the specific chat page using chatId from data field
4. IF the notification data is invalid or missing, THEN THE Notification Router SHALL navigate to the home screen
5. WHEN the app is in terminated state and user taps notification, THE Notification Router SHALL handle the initial notification and navigate appropriately

### Requirement 7: Backend Request Validation

**User Story:** As a system administrator, I want all backend requests validated before processing, so that invalid or malicious requests are rejected.

#### Acceptance Criteria

1. WHEN the Backend Server receives a notification request, THE Backend Server SHALL validate that targetUserId field is present and non-empty
2. WHEN the Backend Server receives a notification request, THE Backend Server SHALL validate that senderId field is present and non-empty
3. WHEN the Backend Server receives a notification request, THE Backend Server SHALL validate that title and body fields are present
4. IF any required field is missing, THEN THE Backend Server SHALL return HTTP status 400 with error message describing missing fields
5. IF the targetUserId does not exist in Firestore, THEN THE Backend Server SHALL return HTTP status 404 with user not found error

### Requirement 8: FCM Token Retrieval

**User Story:** As a backend service, I want to retrieve user FCM tokens from Firestore efficiently, so that notifications can be sent to the correct devices.

#### Acceptance Criteria

1. WHEN the Backend Server needs to send a notification, THE Backend Server SHALL query Firestore users collection with the targetUserId
2. WHEN the Firestore query completes, THE Backend Server SHALL extract the fcmToken field from the user document
3. IF the user document does not exist, THEN THE Backend Server SHALL return HTTP status 404 with error message
4. IF the fcmToken field is null or empty, THEN THE Backend Server SHALL return HTTP status 400 with error message indicating no FCM token
5. WHEN the FCM token is retrieved successfully, THE Backend Server SHALL proceed with notification sending

### Requirement 9: FCM v1 Message Construction

**User Story:** As a backend service, I want to construct properly formatted FCM v1 messages, so that notifications are delivered correctly to devices.

#### Acceptance Criteria

1. WHEN constructing an FCM message, THE Backend Server SHALL include the token field with the user's FCM token
2. WHEN constructing an FCM message, THE Backend Server SHALL include a notification object with title and body fields
3. WHEN constructing an FCM message, THE Backend Server SHALL include a data object with type, senderId, and click_action fields
4. WHEN the notification type is apply, THE Backend Server SHALL include jobId in the data object
5. WHEN the notification type is hire, THE Backend Server SHALL include talentId in the data object
6. WHEN the notification type is chat, THE Backend Server SHALL include chatId in the data object

### Requirement 10: Error Handling and Logging

**User Story:** As a system administrator, I want comprehensive error handling and logging, so that I can troubleshoot issues and monitor system health.

#### Acceptance Criteria

1. WHEN the Backend Server encounters any error, THE Backend Server SHALL log the error with timestamp, endpoint, and error details
2. WHEN an FCM token is invalid or expired, THE Backend Server SHALL log the invalid token and return HTTP status 400
3. WHEN Firestore operations fail, THE Backend Server SHALL log the Firestore error and return HTTP status 500
4. WHEN FCM sending fails, THE Backend Server SHALL log the FCM error code and message
5. WHEN a notification is sent successfully, THE Backend Server SHALL log the success with targetUserId and notification type

### Requirement 11: Flutter Notification Initialization

**User Story:** As a user, I want the notification system initialized when I open the app, so that I can receive notifications immediately.

#### Acceptance Criteria

1. WHEN the Flutter Client launches, THE Flutter Client SHALL initialize Firebase Messaging
2. WHEN Firebase Messaging is initialized, THE Flutter Client SHALL request notification permissions from the operating system
3. WHEN notification permissions are granted, THE Flutter Client SHALL configure foreground message handlers
4. WHEN notification permissions are granted, THE Flutter Client SHALL configure background message handlers
5. WHEN notification permissions are granted, THE Flutter Client SHALL configure notification tap handlers

### Requirement 12: Notification API Service Integration

**User Story:** As a developer, I want a Flutter service that communicates with the backend server, so that notifications can be triggered from various app features.

#### Acceptance Criteria

1. THE Notification API Service SHALL provide a sendApplyNotification method that accepts targetUserId, senderId, jobId, title, and body
2. THE Notification API Service SHALL provide a sendHireNotification method that accepts targetUserId, senderId, talentId, title, and body
3. THE Notification API Service SHALL provide a sendChatNotification method that accepts targetUserId, senderId, chatId, title, and body
4. WHEN any send method is called, THE Notification API Service SHALL make an HTTP POST request to the corresponding backend endpoint
5. WHEN the backend responds with success, THE Notification API Service SHALL return a success result to the caller

### Requirement 13: Apply Flow Integration

**User Story:** As a developer, I want the apply flow to trigger notifications automatically, so that providers are notified when students apply to their jobs.

#### Acceptance Criteria

1. WHEN a student applies to a job, THE Apply Job Usecase SHALL call the Notification API Service sendApplyNotification method
2. WHEN calling sendApplyNotification, THE Apply Job Usecase SHALL pass the job provider's userId as targetUserId
3. WHEN calling sendApplyNotification, THE Apply Job Usecase SHALL pass the current user's userId as senderId
4. WHEN calling sendApplyNotification, THE Apply Job Usecase SHALL pass the job ID and construct appropriate title and body
5. IF the notification sending fails, THEN THE Apply Job Usecase SHALL log the error but continue with the apply operation

### Requirement 14: Hire Flow Integration

**User Story:** As a developer, I want the hire flow to trigger notifications automatically, so that students are notified when providers want to hire them.

#### Acceptance Criteria

1. WHEN a provider hires a talent, THE Hire Talent Usecase SHALL call the Notification API Service sendHireNotification method
2. WHEN calling sendHireNotification, THE Hire Talent Usecase SHALL pass the talent owner's userId as targetUserId
3. WHEN calling sendHireNotification, THE Hire Talent Usecase SHALL pass the current user's userId as senderId
4. WHEN calling sendHireNotification, THE Hire Talent Usecase SHALL pass the talent ID and construct appropriate title and body
5. IF the notification sending fails, THEN THE Hire Talent Usecase SHALL log the error but continue with the hire operation

### Requirement 15: Chat Flow Integration

**User Story:** As a developer, I want the chat flow to trigger notifications automatically, so that users are notified of new messages.

#### Acceptance Criteria

1. WHEN a user sends a chat message, THE Send Chat Message Usecase SHALL call the Notification API Service sendChatNotification method
2. WHEN calling sendChatNotification, THE Send Chat Message Usecase SHALL pass the recipient's userId as targetUserId
3. WHEN calling sendChatNotification, THE Send Chat Message Usecase SHALL pass the sender's userId as senderId
4. WHEN calling sendChatNotification, THE Send Chat Message Usecase SHALL pass the chatId and message preview as body
5. IF the notification sending fails, THEN THE Send Chat Message Usecase SHALL log the error but continue with message sending

### Requirement 16: Backend Server Deployment

**User Story:** As a system administrator, I want clear deployment instructions for the backend server, so that I can deploy it to a production environment.

#### Acceptance Criteria

1. THE Backend Server SHALL include a README with instructions for local development setup
2. THE Backend Server SHALL include a README with instructions for deploying to Render free tier
3. THE Backend Server SHALL include environment variable configuration examples in .env.example file
4. THE Backend Server SHALL include instructions for obtaining and configuring the service account key
5. THE Backend Server SHALL include example curl and Postman requests for testing endpoints

### Requirement 17: Security Best Practices

**User Story:** As a security engineer, I want the system to follow security best practices, so that user data and credentials are protected.

#### Acceptance Criteria

1. THE Backend Server SHALL never expose service account credentials in API responses or logs
2. THE Backend Server SHALL store service account credentials in environment variables, not in source code
3. THE Backend Server SHALL validate all input parameters to prevent injection attacks
4. THE Flutter Client SHALL never store or transmit service account credentials
5. THE Backend Server SHALL use HTTPS in production environments for all API communications
