# FCM Backend Server Notification System - Design Document

## Overview

This design document outlines the architecture for implementing a complete FCM v1 notification system for PartTimePal using a backend server approach. The system consists of two main components:

1. **Backend Server**: A Node.js Express server that securely handles FCM v1 API calls using service account credentials
2. **Flutter Client**: Mobile app integration for FCM token management, notification handling, and backend communication

The backend server approach is necessary because FCM v1 API requires OAuth 2.0 authentication with service account credentials, which cannot be securely stored in mobile applications. The server acts as a secure intermediary between the Flutter app and FCM.

## Architecture

### High-Level Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                      Flutter Client (Mobile)                     │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │  Presentation Layer (BLoC)                               │   │
│  │  - NotificationBloc                                      │   │
│  │  - NotificationRouter                                    │   │
│  └──────────────────────────────────────────────────────────┘   │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │  Domain Layer                                            │   │
│  │  - NotificationRepository (interface)                    │   │
│  │  - InitializeFcmUseCase                                  │   │
│  │  - SaveFcmTokenUseCase                                   │   │
│  │  - SendNotificationUseCase                               │   │
│  └──────────────────────────────────────────────────────────┘   │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │  Data Layer                                              │   │
│  │  - NotificationRepositoryImpl                            │   │
│  │  - NotificationApiService (HTTP client)                  │   │
│  │  - FcmService (Firebase Messaging)                       │   │
│  └──────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────┘
                              │
                              │ HTTPS POST
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                    Backend Server (Node.js)                      │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │  Routes Layer                                            │   │
│  │  - POST /notify/apply                                    │   │
│  │  - POST /notify/hire                                     │   │
│  │  - POST /notify/chat                                     │   │
│  └──────────────────────────────────────────────────────────┘   │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │  Controllers Layer                                       │   │
│  │  - notificationController.js                             │   │
│  └──────────────────────────────────────────────────────────┘   │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │  Services Layer                                          │   │
│  │  - fcmService.js (FCM v1 sending)                        │   │
│  └──────────────────────────────────────────────────────────┘   │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │  Middleware                                              │   │
│  │  - logger.js                                             │   │
│  │  - errorHandler.js                                       │   │
│  │  - validateRequest.js                                    │   │
│  └──────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────┘
                              │
                              │ FCM v1 API
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│              Firebase Cloud Messaging (FCM v1)                   │
└─────────────────────────────────────────────────────────────────┘
                              │
                              │ Push Notification
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                      User's Mobile Device                        │
└─────────────────────────────────────────────────────────────────┘
```

### Data Flow Diagrams

#### Apply Notification Flow
```
Student App                Backend Server              FCM              Provider App
    │                           │                      │                    │
    │ 1. Apply to Job           │                      │                    │
    │──────────────────────────>│                      │                    │
    │                           │                      │                    │
    │ 2. POST /notify/apply     │                      │                    │
    │──────────────────────────>│                      │                    │
    │                           │                      │                    │
    │                           │ 3. Fetch FCM Token   │                    │
    │                           │──────────────────────>│                    │
    │                           │    (Firestore)       │                    │
    │                           │                      │                    │
    │                           │ 4. Send FCM v1 Msg   │                    │
    │                           │─────────────────────>│                    │
    │                           │                      │                    │
    │                           │                      │ 5. Push Notification│
    │                           │                      │───────────────────>│
    │                           │                      │                    │
    │ 6. Success Response       │                      │                    │
    │<──────────────────────────│                      │                    │
    │                           │                      │                    │
    │                           │                      │ 7. User Taps       │
    │                           │                      │<───────────────────│
    │                           │                      │                    │
    │                           │                      │ 8. Navigate to     │
    │                           │                      │    Activity Center │
    │                           │                      │───────────────────>│
```

## Components and Interfaces

### Backend Server Components

#### 1. Server Entry Point (server.js)

**Responsibilities:**
- Initialize Express application
- Configure middleware (CORS, body-parser, logger)
- Register routes
- Start HTTP server
- Handle graceful shutdown

**Key Configuration:**
```javascript
const express = require('express');
const cors = require('cors');
const app = express();

// Middleware
app.use(cors());
app.use(express.json());
app.use(logger);

// Routes
app.use('/notify', notificationRoutes);

// Error handler
app.use(errorHandler);

// Start server
const PORT = process.env.PORT || 3000;
app.listen(PORT);
```

#### 2. Firebase Configuration (src/config/firebase.js)

**Responsibilities:**
- Initialize Firebase Admin SDK
- Load service account credentials
- Export Firestore and Messaging instances

**Interface:**
```javascript
const admin = require('firebase-admin');

// Initialize with service account
admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

module.exports = {
  db: admin.firestore(),
  messaging: admin.messaging()
};
```

#### 3. FCM Service (src/services/fcmService.js)

**Responsibilities:**
- Fetch user FCM tokens from Firestore
- Construct FCM v1 message payloads
- Send notifications via Firebase Admin SDK
- Handle FCM errors (invalid tokens, etc.)

**Interface:**
```javascript
class FcmService {
  async getUserFcmToken(userId);
  async sendNotification(token, payload);
  constructApplyPayload(data);
  constructHirePayload(data);
  constructChatPayload(data);
}
```

**FCM v1 Message Structure:**
```javascript
{
  token: "user_fcm_token",
  notification: {
    title: "Notification Title",
    body: "Notification Body"
  },
  data: {
    type: "apply" | "hire" | "chat",
    jobId: "...",        // for apply
    talentId: "...",     // for hire
    chatId: "...",       // for chat
    senderId: "...",
    click_action: "FLUTTER_NOTIFICATION_CLICK"
  },
  android: {
    priority: "high"
  },
  apns: {
    headers: {
      "apns-priority": "10"
    }
  }
}
```

#### 4. Notification Controller (src/controllers/notificationController.js)

**Responsibilities:**
- Handle HTTP requests for each notification type
- Validate request payloads
- Call FCM service
- Return appropriate responses

**Interface:**
```javascript
class NotificationController {
  async sendApplyNotification(req, res);
  async sendHireNotification(req, res);
  async sendChatNotification(req, res);
}
```

**Request Payload Schema:**
```javascript
// Apply Notification
{
  targetUserId: string,  // required
  senderId: string,      // required
  title: string,         // required
  body: string,          // required
  jobId: string,         // required
  data?: object          // optional override
}

// Hire Notification
{
  targetUserId: string,  // required
  senderId: string,      // required
  title: string,         // required
  body: string,          // required
  talentId: string,      // required
  data?: object          // optional override
}

// Chat Notification
{
  targetUserId: string,  // required
  senderId: string,      // required
  title: string,         // required
  body: string,          // required
  chatId: string,        // required
  data?: object          // optional override
}
```

#### 5. Request Validator (src/utils/validateRequest.js)

**Responsibilities:**
- Validate required fields
- Check field types and formats
- Return validation errors

**Interface:**
```javascript
function validateApplyRequest(body);
function validateHireRequest(body);
function validateChatRequest(body);
```

#### 6. Logger Middleware (src/middlewares/logger.js)

**Responsibilities:**
- Log incoming requests
- Log request method, path, body
- Log timestamp

**Format:**
```
[2025-11-19T10:30:00.000Z] POST /notify/apply
Body: { targetUserId: "...", senderId: "...", ... }
```

#### 7. Error Handler Middleware (src/middlewares/errorHandler.js)

**Responsibilities:**
- Catch all errors
- Format error responses
- Log errors
- Return appropriate HTTP status codes

**Error Response Format:**
```javascript
{
  success: false,
  error: {
    message: "Error description",
    code: "ERROR_CODE",
    details: {}
  }
}
```

### Flutter Client Components

#### 1. Domain Layer

**NotificationRepository Interface:**
```dart
abstract class NotificationRepository {
  Future<Either<Failure, void>> initializeFcm();
  Future<Either<Failure, String>> getFcmToken();
  Future<Either<Failure, void>> saveFcmToken(String token);
  Future<Either<Failure, void>> sendApplyNotification({
    required String targetUserId,
    required String senderId,
    required String jobId,
    required String title,
    required String body,
  });
  Future<Either<Failure, void>> sendHireNotification({
    required String targetUserId,
    required String senderId,
    required String talentId,
    required String title,
    required String body,
  });
  Future<Either<Failure, void>> sendChatNotification({
    required String targetUserId,
    required String senderId,
    required String chatId,
    required String title,
    required String body,
  });
}
```

**Use Cases:**
- `InitializeFcmUseCase`: Initialize FCM, request permissions, set up handlers
- `SaveFcmTokenUseCase`: Save FCM token to Firestore
- `SendApplyNotificationUseCase`: Send apply notification via backend
- `SendHireNotificationUseCase`: Send hire notification via backend
- `SendChatNotificationUseCase`: Send chat notification via backend

#### 2. Data Layer

**NotificationApiService:**
```dart
class NotificationApiService {
  final String baseUrl;
  final http.Client client;
  
  Future<void> sendApplyNotification({
    required String targetUserId,
    required String senderId,
    required String jobId,
    required String title,
    required String body,
  });
  
  Future<void> sendHireNotification({
    required String targetUserId,
    required String senderId,
    required String talentId,
    required String title,
    required String body,
  });
  
  Future<void> sendChatNotification({
    required String targetUserId,
    required String senderId,
    required String chatId,
    required String title,
    required String body,
  });
}
```

**FcmService:**
```dart
class FcmService {
  final FirebaseMessaging messaging;
  final FirebaseFirestore firestore;
  
  Future<String?> getToken();
  Future<void> requestPermission();
  Future<void> saveTokenToFirestore(String userId, String token);
  void configureForegroundHandler();
  void configureBackgroundHandler();
  void configureNotificationTapHandler();
  Stream<String> onTokenRefresh();
}
```

**NotificationRepositoryImpl:**
```dart
class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationApiService apiService;
  final FcmService fcmService;
  
  // Implements all repository methods
}
```

#### 3. Presentation Layer

**NotificationBloc:**
```dart
// Events
abstract class NotificationEvent {}
class InitializeFcmEvent extends NotificationEvent {}
class SaveFcmTokenEvent extends NotificationEvent {
  final String userId;
}
class NotificationReceivedEvent extends NotificationEvent {
  final RemoteMessage message;
}
class NotificationClickedEvent extends NotificationEvent {
  final Map<String, dynamic> data;
}

// States
abstract class NotificationState {}
class NotificationInitial extends NotificationState {}
class NotificationInitializing extends NotificationState {}
class NotificationReady extends NotificationState {}
class NotificationReceived extends NotificationState {
  final String title;
  final String body;
}
class NotificationError extends NotificationState {
  final String message;
}
```

**NotificationRouter:**
```dart
class NotificationRouter {
  static void handleNotificationTap(
    BuildContext context,
    Map<String, dynamic> data,
  ) {
    final type = data['type'];
    
    switch (type) {
      case 'apply':
        context.go('/activity?tab=applicants');
        break;
      case 'hire':
        context.go('/activity?tab=hirers');
        break;
      case 'chat':
        final chatId = data['chatId'];
        context.go('/chat/$chatId');
        break;
      default:
        context.go('/');
    }
  }
}
```

## Data Models

### Backend Data Models

**User Document (Firestore):**
```javascript
{
  uid: string,
  email: string,
  name: string,
  fcmToken: string,              // FCM device token
  fcmTokenUpdatedAt: Timestamp,  // Last update time
  notificationsEnabled: boolean  // User preference
}
```

**Notification Payload (Backend → FCM):**
```javascript
{
  token: string,
  notification: {
    title: string,
    body: string
  },
  data: {
    type: "apply" | "hire" | "chat",
    jobId?: string,
    talentId?: string,
    chatId?: string,
    senderId: string,
    click_action: "FLUTTER_NOTIFICATION_CLICK"
  },
  android: {
    priority: "high",
    notification: {
      channelId: "high_priority_channel"
    }
  },
  apns: {
    headers: {
      "apns-priority": "10"
    },
    payload: {
      aps: {
        sound: "default"
      }
    }
  }
}
```

### Flutter Data Models

**NotificationEntity:**
```dart
class NotificationEntity {
  final String id;
  final String type;
  final String title;
  final String body;
  final Map<String, dynamic> data;
  final DateTime timestamp;
  
  NotificationEntity({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.data,
    required this.timestamp,
  });
}
```

**NotificationPayload:**
```dart
class NotificationPayload {
  final String type;
  final String? jobId;
  final String? talentId;
  final String? chatId;
  final String senderId;
  
  factory NotificationPayload.fromMap(Map<String, dynamic> map);
  Map<String, dynamic> toMap();
}
```

## Error Handling

### Backend Error Handling

**Error Types:**
1. **Validation Errors** (400)
   - Missing required fields
   - Invalid field formats
   - Empty values

2. **Not Found Errors** (404)
   - User not found
   - FCM token not found

3. **FCM Errors** (400/500)
   - Invalid FCM token
   - Token expired
   - FCM service unavailable

4. **Server Errors** (500)
   - Firestore connection errors
   - Unexpected exceptions

**Error Response Format:**
```javascript
{
  success: false,
  error: {
    message: "User-friendly error message",
    code: "ERROR_CODE",
    details: {
      field: "fieldName",
      reason: "Detailed reason"
    }
  }
}
```

**Error Handling Strategy:**
- All errors caught by error handler middleware
- Errors logged with full stack trace
- User-friendly messages returned to client
- Sensitive information never exposed

### Flutter Error Handling

**Failure Types:**
```dart
abstract class Failure {
  final String message;
}

class ServerFailure extends Failure {}
class NetworkFailure extends Failure {}
class ValidationFailure extends Failure {}
class PermissionFailure extends Failure {}
```

**Error Handling Strategy:**
- All repository methods return `Either<Failure, T>`
- BLoC emits error states
- UI displays user-friendly error messages
- Errors logged for debugging
- Retry logic for transient failures

## Testing Strategy

### Backend Testing

**Unit Tests:**
- FCM service methods
- Request validators
- Payload constructors
- Error handlers

**Integration Tests:**
- API endpoints with mock Firestore
- FCM sending with mock admin SDK
- End-to-end notification flow

**Test Tools:**
- Jest for unit tests
- Supertest for API testing
- Firebase emulator for Firestore

**Test Coverage Goals:**
- 80%+ code coverage
- All error paths tested
- All validation rules tested

### Flutter Testing

**Unit Tests:**
- Use cases
- Repository implementation
- Data models
- Validators

**Widget Tests:**
- NotificationRouter navigation
- Notification banner display
- Permission dialogs

**Integration Tests:**
- FCM initialization flow
- Token save flow
- Notification sending flow
- End-to-end notification handling

**Test Tools:**
- flutter_test package
- mockito for mocking
- bloc_test for BLoC testing

**Test Coverage Goals:**
- 80%+ code coverage
- All notification types tested
- All navigation paths tested

## Security Considerations

### Backend Security

1. **Service Account Protection:**
   - Store credentials in environment variables
   - Never commit serviceAccountKey.json to git
   - Use .gitignore to exclude credentials
   - Rotate credentials periodically

2. **API Security:**
   - Validate all inputs
   - Sanitize user data
   - Rate limiting (future enhancement)
   - CORS configuration for production

3. **Firestore Security:**
   - Use Firebase Admin SDK (bypasses rules)
   - Validate user existence before operations
   - Log all operations for audit

### Flutter Security

1. **Token Storage:**
   - Store FCM tokens in Firestore only
   - Never store service account credentials
   - Use secure HTTPS for API calls

2. **API Communication:**
   - Use HTTPS in production
   - Validate backend responses
   - Handle network errors gracefully

3. **Permissions:**
   - Request permissions appropriately
   - Handle permission denials
   - Respect user preferences

## Deployment Architecture

### Backend Deployment (Render Free Tier)

**Configuration:**
```yaml
# render.yaml
services:
  - type: web
    name: parttimepal-notifications
    env: node
    buildCommand: npm install
    startCommand: node server.js
    envVars:
      - key: NODE_ENV
        value: production
      - key: PORT
        value: 10000
      - key: FIREBASE_PROJECT_ID
        sync: false
      - key: FIREBASE_CLIENT_EMAIL
        sync: false
      - key: FIREBASE_PRIVATE_KEY
        sync: false
```

**Environment Variables:**
- `FIREBASE_PROJECT_ID`: Firebase project ID
- `FIREBASE_CLIENT_EMAIL`: Service account email
- `FIREBASE_PRIVATE_KEY`: Service account private key
- `PORT`: Server port (default 10000 on Render)
- `NODE_ENV`: Environment (production/development)

**Deployment Steps:**
1. Create Render account
2. Connect GitHub repository
3. Configure environment variables
4. Deploy service
5. Note the service URL

### Flutter Configuration

**Environment-Specific Configuration:**
```dart
class NotificationConfig {
  static const String devBackendUrl = 'http://localhost:3000';
  static const String prodBackendUrl = 'https://parttimepal-notifications.onrender.com';
  
  static String get backendUrl {
    return kReleaseMode ? prodBackendUrl : devBackendUrl;
  }
}
```

## Integration Points

### Apply Flow Integration

**Location:** `lib/features/jobs/domain/usecases/apply_job_usecase.dart`

**Integration Point:**
```dart
class ApplyJobUseCase {
  final JobRepository jobRepository;
  final NotificationRepository notificationRepository;
  
  Future<Either<Failure, void>> call({
    required String jobId,
    required String userId,
  }) async {
    // 1. Apply to job
    final result = await jobRepository.applyToJob(jobId, userId);
    
    // 2. Send notification
    return result.fold(
      (failure) => Left(failure),
      (_) async {
        // Get job details for notification
        final jobResult = await jobRepository.getJob(jobId);
        
        return jobResult.fold(
          (failure) => Right(null), // Don't fail if notification fails
          (job) async {
            await notificationRepository.sendApplyNotification(
              targetUserId: job.postedBy,
              senderId: userId,
              jobId: jobId,
              title: 'New Application',
              body: 'Someone applied to your ${job.title} position',
            );
            return Right(null);
          },
        );
      },
    );
  }
}
```

### Hire Flow Integration

**Location:** `lib/features/talent/domain/usecases/hire_talent_usecase.dart`

**Integration Point:**
```dart
class HireTalentUseCase {
  final TalentRepository talentRepository;
  final NotificationRepository notificationRepository;
  
  Future<Either<Failure, void>> call({
    required String talentId,
    required String hirerId,
  }) async {
    // 1. Hire talent
    final result = await talentRepository.hireTalent(talentId, hirerId);
    
    // 2. Send notification
    return result.fold(
      (failure) => Left(failure),
      (_) async {
        // Get talent details for notification
        final talentResult = await talentRepository.getTalent(talentId);
        
        return talentResult.fold(
          (failure) => Right(null),
          (talent) async {
            await notificationRepository.sendHireNotification(
              targetUserId: talent.userId,
              senderId: hirerId,
              talentId: talentId,
              title: 'Hire Request',
              body: 'Someone wants to hire you for ${talent.title}',
            );
            return Right(null);
          },
        );
      },
    );
  }
}
```

### Chat Flow Integration

**Location:** `lib/features/chat/domain/usecases/send_message_usecase.dart`

**Integration Point:**
```dart
class SendMessageUseCase {
  final ChatRepository chatRepository;
  final NotificationRepository notificationRepository;
  
  Future<Either<Failure, void>> call({
    required String chatId,
    required MessageEntity message,
  }) async {
    // 1. Send message
    final result = await chatRepository.sendMessage(
      chatId: chatId,
      message: message,
    );
    
    // 2. Send notification
    return result.fold(
      (failure) => Left(failure),
      (_) async {
        // Get chat details for recipient
        final chatResult = await chatRepository.getChat(chatId);
        
        return chatResult.fold(
          (failure) => Right(null),
          (chat) async {
            // Determine recipient
            final recipientId = chat.participants
                .firstWhere((id) => id != message.senderId);
            
            await notificationRepository.sendChatNotification(
              targetUserId: recipientId,
              senderId: message.senderId,
              chatId: chatId,
              title: 'New Message',
              body: message.text,
            );
            return Right(null);
          },
        );
      },
    );
  }
}
```

## Performance Considerations

### Backend Performance

1. **Response Time:**
   - Target: < 500ms per notification
   - Firestore query optimization
   - Connection pooling

2. **Scalability:**
   - Stateless server design
   - Horizontal scaling capability
   - Rate limiting for abuse prevention

3. **Monitoring:**
   - Log response times
   - Track FCM success rates
   - Monitor error rates

### Flutter Performance

1. **Token Management:**
   - Cache token locally
   - Minimize Firestore writes
   - Batch token updates

2. **Notification Handling:**
   - Efficient payload parsing
   - Minimal UI updates
   - Background processing

3. **Network Efficiency:**
   - Retry with exponential backoff
   - Timeout configuration
   - Connection reuse

## Future Enhancements

1. **Notification Preferences:**
   - User settings for notification types
   - Quiet hours configuration
   - Notification frequency limits

2. **Rich Notifications:**
   - Images in notifications
   - Action buttons
   - Notification grouping

3. **Analytics:**
   - Track notification delivery rates
   - Monitor user engagement
   - A/B testing for notification content

4. **Advanced Features:**
   - Scheduled notifications
   - Topic subscriptions
   - Silent notifications for data sync
   - Notification history in-app

## Conclusion

This design provides a complete, production-ready architecture for FCM v1 notifications in PartTimePal. The backend server securely handles FCM authentication while the Flutter client provides a seamless user experience. The system is scalable, maintainable, and follows clean architecture principles.
