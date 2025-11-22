# Implementation Plan

- [x] 1. Set up backend server project structure


  - Create root directory for backend server
  - Initialize Node.js project with package.json
  - Create folder structure: src/config, src/middlewares, src/utils, src/services, src/controllers, src/routes
  - Create .env.example file with required environment variables
  - Create .gitignore to exclude node_modules and serviceAccountKey.json
  - _Requirements: 1.1, 1.2, 16.3_

- [x] 2. Implement backend core infrastructure


  - [x] 2.1 Create server.js entry point


    - Initialize Express application
    - Configure CORS middleware
    - Configure body-parser middleware
    - Register routes
    - Add error handler middleware
    - Start HTTP server on PORT from environment
    - _Requirements: 1.1, 1.2, 1.3_

  - [x] 2.2 Create Firebase configuration module


    - Load service account credentials from environment variables
    - Initialize Firebase Admin SDK
    - Export Firestore and Messaging instances
    - Add error handling for missing credentials
    - _Requirements: 1.1, 8.1_

  - [x] 2.3 Create logger middleware


    - Log incoming request method, path, and timestamp
    - Log request body for debugging
    - Format logs with ISO timestamp
    - _Requirements: 1.3, 10.1_

  - [x] 2.4 Create error handler middleware


    - Catch all errors from routes and controllers
    - Format error responses with success: false
    - Return appropriate HTTP status codes
    - Log errors with stack traces
    - Never expose sensitive information in responses
    - _Requirements: 1.4, 10.1, 10.2, 10.3, 17.1_

- [x] 3. Implement request validation utilities


  - [x] 3.1 Create validateRequest.js utility


    - Implement validateApplyRequest function
    - Implement validateHireRequest function
    - Implement validateChatRequest function
    - Check for required fields: targetUserId, senderId, title, body
    - Check for type-specific fields: jobId, talentId, chatId
    - Return validation errors with field names
    - _Requirements: 7.1, 7.2, 7.3, 7.4_

- [x] 4. Implement FCM service layer


  - [x] 4.1 Create fcmService.js


    - Implement getUserFcmToken method to fetch token from Firestore
    - Handle user not found errors
    - Handle missing FCM token errors
    - _Requirements: 8.1, 8.2, 8.3, 8.4, 8.5_

  - [x] 4.2 Implement FCM message construction

    - Create constructApplyPayload method
    - Create constructHirePayload method
    - Create constructChatPayload method
    - Include notification object with title and body
    - Include data object with type, senderId, click_action
    - Include type-specific IDs (jobId, talentId, chatId)
    - Add Android and APNs platform-specific configuration
    - _Requirements: 9.1, 9.2, 9.3, 9.4, 9.5, 9.6_

  - [x] 4.3 Implement sendNotification method

    - Send notification using admin.messaging().send()
    - Handle invalid token errors
    - Handle FCM service errors
    - Log successful sends
    - Log failed sends with error details
    - _Requirements: 3.4, 10.2, 10.3, 10.4, 10.5_

- [x] 5. Implement notification controllers


  - [x] 5.1 Create notificationController.js


    - Implement sendApplyNotification controller
    - Implement sendHireNotification controller
    - Implement sendChatNotification controller
    - Validate request payload using validators
    - Call fcmService to get token and send notification
    - Return success response with HTTP 200
    - Handle and return errors appropriately
    - _Requirements: 3.1, 3.2, 3.3, 3.5, 4.1, 4.2, 4.3, 4.4, 4.5, 5.1, 5.2, 5.3, 5.4, 5.5_

- [x] 6. Implement notification routes


  - [x] 6.1 Create notificationRoutes.js


    - Define POST /notify/apply route
    - Define POST /notify/hire route
    - Define POST /notify/chat route
    - Connect routes to controller methods
    - _Requirements: 1.5, 3.1, 4.1, 5.1_

- [x] 7. Create backend documentation


  - [x] 7.1 Create comprehensive README.md


    - Document project overview and architecture
    - Provide local development setup instructions
    - Document environment variable configuration
    - Explain how to obtain service account key from Firebase
    - Provide example .env configuration
    - _Requirements: 16.1, 16.4_

  - [x] 7.2 Document API endpoints


    - Document POST /notify/apply endpoint with request/response examples
    - Document POST /notify/hire endpoint with request/response examples
    - Document POST /notify/chat endpoint with request/response examples
    - Provide curl examples for each endpoint
    - Create Postman collection JSON
    - _Requirements: 16.5_

  - [x] 7.3 Create deployment guide


    - Document Render deployment steps
    - Explain how to configure environment variables on Render
    - Provide render.yaml configuration example
    - Document how to monitor logs on Render
    - Include troubleshooting section
    - _Requirements: 16.2_

  - [x] 7.4 Document security best practices

    - Explain service account credential protection
    - Document HTTPS requirement for production
    - Explain CORS configuration
    - Document input validation approach
    - _Requirements: 16.5, 17.1, 17.2, 17.3, 17.5_

- [x] 8. Set up Flutter notification domain layer


  - [x] 8.1 Create notification entities


    - Create NotificationEntity with id, type, title, body, data, timestamp
    - Create NotificationPayload with type, jobId, talentId, chatId, senderId
    - Add factory constructors for JSON parsing
    - Add toMap methods for serialization
    - _Requirements: 2.1, 2.2, 2.3_

  - [x] 8.2 Create NotificationRepository interface


    - Define initializeFcm method
    - Define getFcmToken method
    - Define saveFcmToken method
    - Define sendApplyNotification method
    - Define sendHireNotification method
    - Define sendChatNotification method
    - All methods return Either<Failure, T>
    - _Requirements: 2.1, 2.2, 2.3, 2.4, 11.1, 11.2, 12.1, 12.2, 12.3_

  - [x] 8.3 Create notification use cases


    - Create InitializeFcmUseCase
    - Create SaveFcmTokenUseCase
    - Create SendApplyNotificationUseCase
    - Create SendHireNotificationUseCase
    - Create SendChatNotificationUseCase
    - Inject NotificationRepository in each use case
    - Add @lazySingleton annotation for dependency injection
    - _Requirements: 11.1, 11.2, 11.3, 11.4, 11.5, 12.1, 12.2, 12.3, 12.4, 12.5_

- [x] 9. Implement Flutter notification data layer


  - [x] 9.1 Create NotificationApiService


    - Add baseUrl configuration (dev and prod)
    - Inject http.Client for making requests
    - Implement sendApplyNotification method
    - Implement sendHireNotification method
    - Implement sendChatNotification method
    - Make HTTP POST requests to backend endpoints
    - Parse and handle responses
    - Throw exceptions for errors
    - _Requirements: 12.1, 12.2, 12.3, 12.4, 12.5_

  - [x] 9.2 Create FcmService


    - Inject FirebaseMessaging and FirebaseFirestore
    - Implement getToken method
    - Implement requestPermission method
    - Implement saveTokenToFirestore method
    - Implement configureForegroundHandler method
    - Implement configureBackgroundHandler method
    - Implement configureNotificationTapHandler method
    - Implement onTokenRefresh stream
    - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5, 11.1, 11.2, 11.3, 11.4, 11.5_

  - [x] 9.3 Create NotificationRepositoryImpl


    - Inject NotificationApiService and FcmService
    - Implement all NotificationRepository methods
    - Convert exceptions to Failure objects
    - Return Either<Failure, T> for all methods
    - Add @LazySingleton annotation
    - Register as NotificationRepository in DI
    - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5, 11.1, 11.2, 12.1, 12.2, 12.3_

- [x] 10. Implement Flutter notification presentation layer


  - [x] 10.1 Create NotificationBloc


    - Define NotificationEvent classes (InitializeFcm, SaveFcmToken, NotificationReceived, NotificationClicked)
    - Define NotificationState classes (Initial, Initializing, Ready, Received, Error)
    - Inject notification use cases
    - Implement event handlers for each event type
    - Emit appropriate states based on results
    - Add @injectable annotation
    - _Requirements: 11.1, 11.2, 11.3, 11.4, 11.5_

  - [x] 10.2 Create NotificationRouter


    - Implement handleNotificationTap static method
    - Parse notification data map
    - Route 'apply' type to /activity?tab=applicants
    - Route 'hire' type to /activity?tab=hirers
    - Route 'chat' type to /chat/{chatId}
    - Handle invalid data by routing to home
    - Use go_router context.go for navigation
    - _Requirements: 6.1, 6.2, 6.3, 6.4, 6.5_

- [x] 11. Integrate notifications with app initialization



  - [x] 11.1 Add NotificationBloc to MultiBlocProvider


    - Import NotificationBloc in main.dart
    - Add BlocProvider for NotificationBloc in providers list
    - Inject NotificationBloc using getIt
    - _Requirements: 11.1_

  - [x] 11.2 Initialize FCM on app launch


    - Dispatch InitializeFcmEvent when app starts
    - Listen for NotificationReady state
    - Handle NotificationError state
    - _Requirements: 11.1, 11.2, 11.3, 11.4, 11.5_

  - [x] 11.3 Save FCM token after authentication


    - Listen to AuthBloc authenticated state
    - Dispatch SaveFcmTokenEvent with userId
    - Handle token save success and errors
    - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5_

- [x] 12. Integrate notifications with Apply flow




  - [ ] 12.1 Update ApplyJobUseCase
    - Inject SendApplyNotificationUseCase
    - After successful job application, get job details
    - Call sendApplyNotification with provider userId as target
    - Pass current userId as senderId
    - Pass jobId and construct title/body




    - Log errors but don't fail the apply operation
    - _Requirements: 13.1, 13.2, 13.3, 13.4, 13.5_

- [ ] 13. Integrate notifications with Hire flow
  - [ ] 13.1 Update HireTalentUseCase
    - Inject SendHireNotificationUseCase




    - After successful talent hire, get talent details
    - Call sendHireNotification with talent owner userId as target
    - Pass current userId as senderId
    - Pass talentId and construct title/body
    - Log errors but don't fail the hire operation
    - _Requirements: 14.1, 14.2, 14.3, 14.4, 14.5_

- [ ] 14. Integrate notifications with Chat flow
  - [ ] 14.1 Update SendMessageUseCase
    - Inject SendChatNotificationUseCase
    - After successful message send, get chat details
    - Determine recipient userId from chat participants
    - Call sendChatNotification with recipient as target
    - Pass sender userId as senderId
    - Pass chatId and message text as body
    - Log errors but don't fail the message send operation
    - _Requirements: 15.1, 15.2, 15.3, 15.4, 15.5_

- [x] 15. Configure dependency injection


  - [x] 15.1 Create notification DI module


    - Create notification_module.dart in features/notifications/di
    - Register NotificationApiService with @lazySingleton
    - Register FcmService with @lazySingleton
    - Register NotificationRepositoryImpl as NotificationRepository




    - Register all use cases with @lazySingleton
    - Register NotificationBloc with @injectable
    - _Requirements: 8.3, 9.3, 10.1_

  - [x] 15.2 Run code generation



    - Run flutter pub run build_runner build --delete-conflicting-outputs

    - Verify all dependencies are registered in injection.config.dart

    - _Requirements: 8.3, 9.3, 10.1_

- [ ] 16. Update app router for notification navigation
  - [ ] 16.1 Update Activity Center route
    - Add optional 'tab' query parameter to activity route
    - Pass tab parameter to ActivityCenterPage
    - Update ActivityCenterPage to accept initialTab parameter

    - Set initial tab based on parameter (applicants or hirers)

    - _Requirements: 6.1, 6.2_

  - [ ] 16.2 Verify chat route
    - Ensure chat route accepts chatId parameter
    - Verify ChatPage can be navigated to with chatId
    - _Requirements: 6.3_





- [ ] 17. Add backend dependencies
  - [ ] 17.1 Create package.json
    - Add express dependency
    - Add firebase-admin dependency


    - Add cors dependency
    - Add dotenv dependency
    - Add nodemon as dev dependency




    - Define start and dev scripts
    - _Requirements: 1.1, 1.2_


- [ ] 18. Add Flutter dependencies
  - [ ] 18.1 Update pubspec.yaml
    - Add firebase_messaging dependency


    - Add http dependency (if not already present)

    - Verify firebase_core is present
    - Verify cloud_firestore is present
    - Run flutter pub get
    - _Requirements: 2.1, 9.1, 9.2_

- [ ] 19. Configure Android for FCM
  - [ ] 19.1 Update AndroidManifest.xml
    - Add POST_NOTIFICATIONS permission
    - Add INTERNET permission
    - Add FCM default channel metadata
    - Add FCM default icon metadata
    - _Requirements: 11.1, 11.2_

  - [ ] 19.2 Create notification channels in MainActivity
    - Create high_priority_channel for important notifications
    - Create default_channel for regular notifications
    - Configure channel importance and sound
    - _Requirements: 11.3_

- [ ] 20. Configure iOS for FCM
  - [ ] 20.1 Update Info.plist
    - Add background modes for remote notifications
    - Add FirebaseAppDelegateProxyEnabled configuration
    - _Requirements: 11.1, 11.2_

  - [ ] 20.2 Enable Push Notifications capability
    - Document steps to enable in Xcode
    - Document APNs certificate/key upload to Firebase
    - _Requirements: 11.2_

- [ ] 21. Create environment configuration
  - [ ] 21.1 Create NotificationConfig class
    - Define devBackendUrl constant
    - Define prodBackendUrl constant
    - Create getter that returns appropriate URL based on build mode
    - _Requirements: 9.1, 12.4, 12.5_

- [ ] 22. Deploy and test backend server
  - [ ] 22.1 Test backend locally
    - Start backend server with npm run dev
    - Test /notify/apply endpoint with curl
    - Test /notify/hire endpoint with curl
    - Test /notify/chat endpoint with curl
    - Verify FCM tokens are fetched from Firestore
    - Verify notifications are sent successfully
    - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5, 4.1, 4.2, 4.3, 4.4, 4.5, 5.1, 5.2, 5.3, 5.4, 5.5_

  - [ ] 22.2 Deploy to Render
    - Create Render account
    - Connect GitHub repository
    - Configure environment variables
    - Deploy service
    - Test deployed endpoints
    - Update Flutter NotificationConfig with production URL
    - _Requirements: 16.2_

- [ ] 23. End-to-end testing
  - [ ] 23.1 Test Apply notification flow
    - Login as Provider and create a job
    - Login as Student and apply to the job
    - Verify Provider receives notification
    - Tap notification and verify navigation to Activity Center Applicants tab
    - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5, 6.1, 13.1, 13.2, 13.3, 13.4, 13.5_

  - [ ] 23.2 Test Hire notification flow
    - Login as Student and create a talent
    - Login as Provider and hire the talent
    - Verify Student receives notification
    - Tap notification and verify navigation to Activity Center Hirers tab
    - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5, 6.2, 14.1, 14.2, 14.3, 14.4, 14.5_

  - [ ] 23.3 Test Chat notification flow
    - Start a chat between two users
    - Send a message from User A
    - Verify User B receives notification with message preview
    - Tap notification and verify navigation to chat page
    - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5, 6.3, 15.1, 15.2, 15.3, 15.4, 15.5_

  - [ ] 23.4 Test notification states
    - Test foreground notification handling
    - Test background notification handling
    - Test terminated app notification handling
    - Test notification tap handling in all states
    - _Requirements: 6.5, 11.3, 11.4, 11.5_
