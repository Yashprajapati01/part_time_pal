# Chat Module Design Document

## Overview

The Chat Module implements a real-time messaging system that enables direct communication between providers and students within the context of job applications and talent hires. The system integrates seamlessly with the existing Jobs and Talents modules, allowing conversations to be initiated from the Activity Center when a provider selects an applicant or a student selects a hirer.

The feature follows Clean Architecture principles with clear separation between domain, data, and presentation layers. It uses BLoC for state management, get_it + injectable for dependency injection, and Firebase Firestore for real-time data persistence. Each chat is uniquely associated with either a job or a talent (never both), ensuring context-aware conversations.

## Architecture

### Layer Structure

```
lib/features/
├── chat/
│   ├── domain/
│   │   ├── entities/
│   │   │   ├── chat_entity.dart
│   │   │   └── message_entity.dart
│   │   ├── repositories/
│   │   │   └── chat_repository.dart
│   │   └── usecases/
│   │       ├── create_or_get_chat_usecase.dart
│   │       ├── send_message_usecase.dart
│   │       ├── get_messages_usecase.dart
│   │       └── get_user_chats_usecase.dart
│   ├── data/
│   │   ├── models/
│   │   │   ├── chat_model.dart
│   │   │   └── message_model.dart
│   │   ├── datasources/
│   │   │   └── chat_remote_data_source.dart
│   │   └── repositories/
│   │       └── chat_repository_impl.dart
│   └── presentation/
│       ├── bloc/
│       │   ├── chat_bloc.dart
│       │   ├── chat_event.dart
│       │   └── chat_state.dart
│       ├── pages/
│       │   ├── chat_list_page.dart
│       │   └── chat_page.dart
│       └── widgets/
│           ├── message_bubble.dart
│           ├── chat_app_bar.dart
│           └── chat_input_field.dart
```

### Dependency Flow

```
Presentation → Domain ← Data
     ↓           ↓        ↓
   BLoC     UseCases  Repository
     ↓           ↓        ↓
  Widgets      ↓    DataSource
               ↓         ↓
          Repository  Firestore
```


## Components and Interfaces

### Domain Layer

#### ChatEntity
```dart
class ChatEntity {
  final String id;
  final List<String> users;
  final String? jobId;
  final String? talentId;
  final String lastMessage;
  final DateTime lastTimestamp;
  final DateTime createdAt;
}
```

**Purpose:** Pure domain model representing a chat conversation between two users.

**Validation Rules:**
- users: Must contain exactly 2 user IDs
- jobId and talentId: Exactly one must be non-null (XOR constraint)
- lastMessage: Can be empty initially, updated on first message
- All timestamps must be valid DateTime objects

**Business Logic:**
- A chat belongs to either a job OR a talent, never both
- The users array always contains exactly two participants
- lastMessage and lastTimestamp track the most recent message for sorting

#### MessageEntity
```dart
class MessageEntity {
  final String id;
  final String senderId;
  final String text;
  final DateTime timestamp;
  final List<String> attachments;
}
```

**Purpose:** Pure domain model representing a single message within a chat.

**Validation Rules:**
- text: Non-empty string (max 1000 characters)
- senderId: Must be a valid user ID
- attachments: Empty list in initial version (future feature)
- timestamp: Valid DateTime object

#### ChatRepository (Abstract)
```dart
abstract class ChatRepository {
  Future<Either<Failure, ChatEntity>> createOrGetChat({
    required String userId1,
    required String userId2,
    String? jobId,
    String? talentId,
  });
  
  Future<Either<Failure, void>> sendMessage({
    required String chatId,
    required MessageEntity message,
  });
  
  Stream<Either<Failure, List<MessageEntity>>> getMessages(String chatId);
  
  Future<Either<Failure, List<ChatEntity>>> getUserChats(String userId);
}
```

**Purpose:** Defines the contract for chat operations. Returns Either type for functional error handling.


#### UseCases

**CreateOrGetChatUseCase:**
- Validates that exactly one of jobId or talentId is provided
- Validates that users array contains exactly 2 user IDs
- Queries Firestore for existing chat with same users and context (jobId or talentId)
- If exists: Returns existing chat
- If not exists: Creates new chat with initial values
- Returns ChatEntity with chatId

**SendMessageUseCase:**
- Validates message text is non-empty
- Validates chatId exists
- Creates MessageEntity with senderId, text, and server timestamp
- Calls repository.sendMessage()
- Updates chat's lastMessage and lastTimestamp
- Returns void on success

**GetMessagesUseCase:**
- Accepts chatId
- Returns Stream<Either<Failure, List<MessageEntity>>>
- Establishes real-time Firestore listener on messages subcollection
- Orders messages by timestamp ascending
- Emits new list whenever messages change
- Used for real-time message display

**GetUserChatsUseCase:**
- Accepts userId
- Queries chats where users array contains userId
- Orders by lastTimestamp descending (most recent first)
- Returns List<ChatEntity>
- Used for chat list page

### Data Layer

#### ChatModel
```dart
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ChatModel extends ChatEntity {
  ChatModel({
    required String id,
    required List<String> users,
    String? jobId,
    String? talentId,
    required String lastMessage,
    required DateTime lastTimestamp,
    required DateTime createdAt,
  }) : super(...);
  
  factory ChatModel.fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson();
  
  factory ChatModel.fromFirestore(DocumentSnapshot doc);
  Map<String, dynamic> toFirestore();
}
```

**Purpose:** Serializable model extending domain entity. Handles JSON/Firestore conversion.

**Field Mapping:**
- Dart: `lastMessage`, `lastTimestamp`, `createdAt` (camelCase)
- Firestore: `last_message`, `last_timestamp`, `created_at` (snake_case)
- Handled by json_serializable with fieldRename: FieldRename.snake


#### MessageModel
```dart
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class MessageModel extends MessageEntity {
  MessageModel({
    required String id,
    required String senderId,
    required String text,
    required DateTime timestamp,
    required List<String> attachments,
  }) : super(...);
  
  factory MessageModel.fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson();
  
  factory MessageModel.fromFirestore(DocumentSnapshot doc);
  Map<String, dynamic> toFirestore();
}
```

**Purpose:** Serializable model for messages with Firestore timestamp handling.

#### ChatRemoteDataSource

**Interface:**
```dart
abstract class ChatRemoteDataSource {
  Future<ChatModel> createChat(ChatModel chat);
  Future<ChatModel?> findExistingChat({
    required List<String> users,
    String? jobId,
    String? talentId,
  });
  Future<void> sendMessage(String chatId, MessageModel message);
  Stream<List<MessageModel>> fetchMessages(String chatId);
  Future<List<ChatModel>> fetchUserChats(String userId);
}
```

**Implementation:**
- Uses FirebaseFirestore for CRUD operations
- Collection: `chats/`
- Subcollection: `chats/{chatId}/messages/`
- Throws ServerException on Firestore errors

**Key Operations:**

1. **createChat**
   - Method: `.add()`
   - Creates document with auto-ID
   - Returns model with generated ID
   ```dart
   final docRef = await firestore.collection('chats').add(chat.toFirestore());
   return chat.copyWith(id: docRef.id);
   ```

2. **findExistingChat**
   - Query: Compound query with array-contains and equality filters
   - Checks for existing chat with same users and context
   ```dart
   final query = firestore
     .collection('chats')
     .where('users', arrayContains: users[0])
     .where(jobId != null ? 'job_id' : 'talent_id', isEqualTo: jobId ?? talentId);
   
   final snapshot = await query.get();
   // Filter results to ensure both users match
   for (var doc in snapshot.docs) {
     final chatUsers = List<String>.from(doc.data()['users']);
     if (chatUsers.toSet().containsAll(users)) {
       return ChatModel.fromFirestore(doc);
     }
   }
   return null;
   ```


3. **sendMessage**
   - Method: `.add()` to messages subcollection + `.update()` on chat document
   - Uses Firestore transaction for atomic updates
   ```dart
   await firestore.runTransaction((transaction) async {
     // Add message to subcollection
     final messageRef = firestore
       .collection('chats')
       .doc(chatId)
       .collection('messages')
       .doc();
     transaction.set(messageRef, message.toFirestore());
     
     // Update chat's lastMessage and lastTimestamp
     final chatRef = firestore.collection('chats').doc(chatId);
     transaction.update(chatRef, {
       'last_message': message.text,
       'last_timestamp': FieldValue.serverTimestamp(),
     });
   });
   ```

4. **fetchMessages**
   - Method: `.snapshots()` for real-time stream
   - Query: `orderBy('timestamp', descending: false)`
   - Returns Stream<List<MessageModel>>
   ```dart
   return firestore
     .collection('chats')
     .doc(chatId)
     .collection('messages')
     .orderBy('timestamp')
     .snapshots()
     .map((snapshot) => snapshot.docs
       .map((doc) => MessageModel.fromFirestore(doc))
       .toList());
   ```

5. **fetchUserChats**
   - Query: `where('users', arrayContains: userId)`
   - Order: `orderBy('last_timestamp', descending: true)`
   - Returns List<ChatModel>
   ```dart
   final snapshot = await firestore
     .collection('chats')
     .where('users', arrayContains: userId)
     .orderBy('last_timestamp', descending: true)
     .get();
   return snapshot.docs
     .map((doc) => ChatModel.fromFirestore(doc))
     .toList();
   ```

**Query Optimization:**
- Index on `users` array field for array-contains queries
- Composite index on `users` + `last_timestamp` for sorted user chats
- Index on `job_id` and `talent_id` for context-based queries
- Index on `timestamp` in messages subcollection for ordering


#### ChatRepositoryImpl

**Purpose:** Implements ChatRepository interface, coordinates data source and applies business logic.

**Responsibilities:**
- Calls ChatRemoteDataSource for Firestore operations
- Enforces XOR constraint (jobId OR talentId, never both)
- Validates chat uniqueness before creation
- Maps exceptions to Failure types
- Transforms streams for real-time updates

**createOrGetChat Implementation:**
```dart
Future<Either<Failure, ChatEntity>> createOrGetChat({
  required String userId1,
  required String userId2,
  String? jobId,
  String? talentId,
}) async {
  try {
    // 1. Validate XOR constraint
    if ((jobId == null && talentId == null) || 
        (jobId != null && talentId != null)) {
      return Left(ValidationFailure(
        'Chat must belong to either a job or talent, not both or neither'
      ));
    }
    
    // 2. Check for existing chat
    final users = [userId1, userId2]..sort();
    final existingChat = await dataSource.findExistingChat(
      users: users,
      jobId: jobId,
      talentId: talentId,
    );
    
    if (existingChat != null) {
      return Right(existingChat);
    }
    
    // 3. Create new chat
    final newChat = ChatModel(
      id: '',
      users: users,
      jobId: jobId,
      talentId: talentId,
      lastMessage: '',
      lastTimestamp: DateTime.now(),
      createdAt: DateTime.now(),
    );
    
    final createdChat = await dataSource.createChat(newChat);
    return Right(createdChat);
  } on ServerException catch (e) {
    return Left(ServerFailure(e.message));
  } catch (e) {
    return Left(ServerFailure(e.toString()));
  }
}
```

**sendMessage Implementation:**
```dart
Future<Either<Failure, void>> sendMessage({
  required String chatId,
  required MessageEntity message,
}) async {
  try {
    // 1. Validate message text
    if (message.text.trim().isEmpty) {
      return Left(ValidationFailure('Message cannot be empty'));
    }
    
    // 2. Send message (updates chat document atomically)
    final messageModel = MessageModel.fromEntity(message);
    await dataSource.sendMessage(chatId, messageModel);
    
    return const Right(null);
  } on ServerException catch (e) {
    return Left(ServerFailure(e.message));
  } catch (e) {
    return Left(ServerFailure(e.toString()));
  }
}
```

**getMessages Implementation:**
```dart
Stream<Either<Failure, List<MessageEntity>>> getMessages(String chatId) {
  try {
    return dataSource.fetchMessages(chatId).map(
      (messages) => Right<Failure, List<MessageEntity>>(messages),
    ).handleError((error) {
      return Left<Failure, List<MessageEntity>>(
        ServerFailure(error.toString()),
      );
    });
  } catch (e) {
    return Stream.value(Left(ServerFailure(e.toString())));
  }
}
```

**Error Mapping:**
- ServerException → ServerFailure
- FirebaseException → ServerFailure
- Network errors → NetworkFailure
- Validation errors → ValidationFailure


### Presentation Layer

#### ChatBloc

**Events:**
```dart
sealed class ChatEvent extends Equatable {}

class CreateOrGetChatRequested extends ChatEvent {
  final String userId1;
  final String userId2;
  final String? jobId;
  final String? talentId;
}

class SendMessageRequested extends ChatEvent {
  final String chatId;
  final MessageEntity message;
}

class LoadMessagesRequested extends ChatEvent {
  final String chatId;
}

class LoadUserChatsRequested extends ChatEvent {
  final String userId;
}
```

**States:**
```dart
sealed class ChatState extends Equatable {}

class ChatInitial extends ChatState {}

class ChatLoading extends ChatState {}

class ChatCreated extends ChatState {
  final ChatEntity chat;
}

class MessageSent extends ChatState {}

class MessagesLoaded extends ChatState {
  final List<MessageEntity> messages;
}

class UserChatsLoaded extends ChatState {
  final List<ChatEntity> chats;
}

class ChatError extends ChatState {
  final String message;
}
```

**BLoC Logic:**
- CreateOrGetChatRequested → Validates context → Calls CreateOrGetChatUseCase → Emits ChatCreated
- SendMessageRequested → Validates text → Calls SendMessageUseCase → Emits MessageSent
- LoadMessagesRequested → Calls GetMessagesUseCase → Subscribes to stream → Emits MessagesLoaded on each update
- LoadUserChatsRequested → Calls GetUserChatsUseCase → Emits UserChatsLoaded
- Emits ChatLoading during async operations
- Emits ChatError with user-friendly messages on failures
- Cancels stream subscriptions on bloc close


#### UI Pages

**ChatListPage:**
- Displays all chats for the logged-in user
- Uses BlocBuilder<ChatBloc, ChatState> to react to state changes
- Shows loading indicator during fetch
- List of chat items with:
  - Other participant's name (fetched from user profile)
  - Last message preview (truncated to 50 chars)
  - Timestamp (formatted as relative time: "2m ago", "1h ago", "Yesterday")
  - Job/Talent badge indicating context
- Sorted by lastTimestamp descending (most recent first)
- Empty state: "No conversations yet"
- Tap on chat item navigates to ChatPage with chatId
- Pull-to-refresh to reload chats

**ChatPage:**
- Displays messages for a specific chat
- Uses StreamBuilder to listen to real-time message updates
- Header (ChatAppBar):
  - Back button
  - Other participant's name
  - Job title or Talent category badge
- Message list (ListView):
  - Scrollable message bubbles
  - Auto-scroll to bottom on new message
  - Reverse list (newest at bottom)
- Input area (ChatInputField):
  - Text field for message composition
  - Send button (enabled only when text is non-empty)
  - Attachment button (stub, shows "Coming Soon" toast)
- Shows loading indicator during initial load
- Error handling with retry option

**Widgets:**

**MessageBubble:**
- Displays a single message
- Props: message, isCurrentUser
- Layout:
  - Align right if isCurrentUser, left otherwise
  - Background color: primary color for current user, grey for other
  - Text color: white for current user, black for other
  - Rounded corners (more rounded on opposite side)
  - Padding: 12px horizontal, 8px vertical
  - Max width: 70% of screen width
- Timestamp below bubble (small grey text)
- Word wrap for long text

**ChatAppBar:**
- Custom app bar for chat page
- Shows back button, participant name, and context badge
- Fetches job/talent details based on chat's jobId or talentId
- Displays job title or talent category
- Styled with app theme colors

**ChatInputField:**
- Text input field with send button
- Props: onSend callback, chatId
- Features:
  - Multi-line support (max 5 lines)
  - Auto-expand as user types
  - Send button icon (paper plane)
  - Attachment button icon (paperclip) - stub
  - Clear button when text is present
- Validation: Prevents sending empty messages
- Clears field after successful send


## Data Models

### Firestore Schema

#### Chats Collection

**Collection:** `chats/`

**Document Structure:**
```json
{
  "id": "auto_generated_id",
  "users": ["user_id_1", "user_id_2"],
  "job_id": "job_123" | null,
  "talent_id": null | "talent_456",
  "last_message": "Hey, are you available this weekend?",
  "last_timestamp": "2024-01-15T14:30:00Z",
  "created_at": "2024-01-15T10:00:00Z"
}
```

**Field Descriptions:**
- `id`: Auto-generated document ID
- `users`: Array of exactly 2 Firebase Auth UIDs (sorted alphabetically)
- `job_id`: Reference to job document (null if talent context)
- `talent_id`: Reference to talent document (null if job context)
- `last_message`: Text of most recent message (for preview)
- `last_timestamp`: Timestamp of most recent message (for sorting)
- `created_at`: Timestamp when chat was created

**Constraints:**
- Exactly one of `job_id` or `talent_id` must be non-null
- `users` array must contain exactly 2 elements
- `users` array should be sorted for consistent querying

#### Messages Subcollection

**Collection:** `chats/{chatId}/messages/`

**Document Structure:**
```json
{
  "id": "auto_generated_id",
  "sender_id": "user_id_1",
  "text": "Hey, are you available this weekend?",
  "timestamp": "2024-01-15T14:30:00Z",
  "attachments": []
}
```

**Field Descriptions:**
- `id`: Auto-generated document ID
- `sender_id`: Firebase Auth UID of message sender
- `text`: Message content (max 1000 characters)
- `timestamp`: When message was sent (server timestamp)
- `attachments`: Array of attachment URLs (empty in initial version)

**Indexes Required:**
- Single field index on `users` (for array-contains queries)
- Composite index on `users` + `last_timestamp` (for sorted user chats)
- Single field index on `job_id` (for job-based chat lookup)
- Single field index on `talent_id` (for talent-based chat lookup)
- Single field index on `timestamp` in messages subcollection (for ordering)


**Security Rules:**
```javascript
match /chats/{chatId} {
  // Users can read chats they are part of
  allow read: if request.auth != null 
    && request.auth.uid in resource.data.users;
  
  // Authenticated users can create chats
  allow create: if request.auth != null 
    && request.auth.uid in request.resource.data.users
    && request.resource.data.users.size() == 2
    && (request.resource.data.job_id != null) != (request.resource.data.talent_id != null);
  
  // Chat participants can update (for lastMessage/lastTimestamp)
  allow update: if request.auth != null 
    && request.auth.uid in resource.data.users;
  
  // Messages subcollection
  match /messages/{messageId} {
    // Chat participants can read messages
    allow read: if request.auth != null 
      && request.auth.uid in get(/databases/$(database)/documents/chats/$(chatId)).data.users;
    
    // Chat participants can create messages
    allow create: if request.auth != null 
      && request.auth.uid in get(/databases/$(database)/documents/chats/$(chatId)).data.users
      && request.resource.data.sender_id == request.auth.uid;
  }
}
```

## Error Handling

### Error Types

**Domain Failures:**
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

class ValidationFailure extends Failure {
  const ValidationFailure(String message) : super(message);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure(String message) : super(message);
}
```

### Error Flow

1. **Data Layer**: Catches platform exceptions → Throws custom exceptions (ServerException)
2. **Repository**: Catches exceptions → Returns Left(Failure)
3. **UseCase**: Validates input → Passes through Either result
4. **BLoC**: Extracts failure message → Emits ChatError state
5. **UI**: Displays user-friendly error message with retry option

### Validation Rules

**Chat Creation:**
- users: Must contain exactly 2 user IDs
- jobId and talentId: Exactly one must be non-null (XOR)
- Both users must be valid Firebase Auth UIDs

**Message Sending:**
- text: Non-empty, max 1000 characters
- chatId: Must reference existing chat
- senderId: Must be one of the chat participants

**Chat Retrieval:**
- userId: Must be authenticated user
- chatId: Must exist in Firestore


### User-Friendly Error Messages

**Validation Errors:**
- "Message cannot be empty"
- "Chat must belong to either a job or talent"
- "Invalid chat participants"

**Server Errors:**
- "Failed to load chats. Please check your connection and try again."
- "Failed to send message. Please try again."
- "Chat not found. It may have been deleted."

**Authorization Errors:**
- "You don't have permission to access this chat"
- "You must be logged in to send messages"

## Testing Strategy

### Unit Tests

**Domain Layer:**
- **Entities**: Test equality, immutability, validation
  - ChatEntity equality with same values
  - MessageEntity inequality with different values
  - XOR constraint validation (jobId OR talentId)
- **UseCases**: Test validation logic and repository calls with mocks
  - CreateOrGetChatUseCase validates XOR constraint
  - SendMessageUseCase validates non-empty text
  - GetMessagesUseCase returns stream
  - GetUserChatsUseCase filters by userId

**Data Layer:**
- **Models**: Test JSON serialization/deserialization
  - ChatModel.fromJson() correctly parses all fields
  - MessageModel.toJson() correctly serializes all fields
  - ChatModel.fromFirestore() handles Firestore timestamps
  - Null handling for jobId and talentId
- **Repositories**: Test error mapping and data source coordination
  - Repository maps ServerException to ServerFailure
  - Repository enforces XOR constraint
  - Repository checks for existing chats before creation
- **Mock Firestore** for all data source tests

**Presentation Layer:**
- **BLoCs**: Test event handling and state emissions
  - CreateOrGetChatRequested emits ChatLoading then ChatCreated
  - SendMessageRequested emits MessageSent on success
  - LoadMessagesRequested emits MessagesLoaded with stream updates
  - Error events emit ChatError with message
- **Mock UseCases** to control test scenarios

### Widget Tests

- **ChatListPage**: Test list rendering and navigation
  - Displays list of chats
  - Shows empty state when no chats
  - Tap navigates to ChatPage
- **ChatPage**: Test message display and sending
  - Displays messages in correct order
  - Shows loading indicator during fetch
  - Send button disabled when text empty
- **MessageBubble**: Test alignment and styling
  - Current user messages align right
  - Other user messages align left
  - Correct colors applied

### Integration Tests

- End-to-end chat creation from job application
- End-to-end chat creation from talent hire
- End-to-end message sending and real-time updates
- Test chat uniqueness enforcement


## Dependency Injection Setup

### Injectable Configuration

**Chat Module:**
```dart
// Data Source
@LazySingleton(as: ChatRemoteDataSource)
class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final FirebaseFirestore firestore;
  
  ChatRemoteDataSourceImpl(this.firestore);
}

// Repository
@LazySingleton(as: ChatRepository)
class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource dataSource;
  
  ChatRepositoryImpl(this.dataSource);
}

// UseCases
@lazySingleton
class CreateOrGetChatUseCase {
  final ChatRepository repository;
  
  CreateOrGetChatUseCase(this.repository);
}

@lazySingleton
class SendMessageUseCase {
  final ChatRepository repository;
  
  SendMessageUseCase(this.repository);
}

@lazySingleton
class GetMessagesUseCase {
  final ChatRepository repository;
  
  GetMessagesUseCase(this.repository);
}

@lazySingleton
class GetUserChatsUseCase {
  final ChatRepository repository;
  
  GetUserChatsUseCase(this.repository);
}

// BLoC
@injectable
class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final CreateOrGetChatUseCase createOrGetChatUseCase;
  final SendMessageUseCase sendMessageUseCase;
  final GetMessagesUseCase getMessagesUseCase;
  final GetUserChatsUseCase getUserChatsUseCase;
  
  ChatBloc({
    required this.createOrGetChatUseCase,
    required this.sendMessageUseCase,
    required this.getMessagesUseCase,
    required this.getUserChatsUseCase,
  }) : super(ChatInitial());
}
```

### Package Dependencies

No new dependencies required. Uses existing packages:
```yaml
dependencies:
  # Already in project
  firebase_core: ^4.2.1
  cloud_firestore: ^6.1.0
  flutter_bloc: ^8.1.6
  equatable: ^2.0.5
  get_it: ^8.0.2
  injectable: ^2.5.0
  dartz: ^0.10.1
  json_annotation: ^4.9.0
  go_router: ^14.6.2

dev_dependencies:
  json_serializable: ^6.8.0
  build_runner: ^2.4.13
```

### Initialization

Chat module will be automatically registered when running:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

The injectable annotations will be picked up by the existing injection configuration.


## Navigation Integration

### go_router Configuration

Add to existing router configuration:

```dart
// In lib/config/router/app_router.dart

final router = GoRouter(
  routes: [
    // ... existing routes
    
    // Chat routes
    GoRoute(
      path: '/chat',
      builder: (context, state) => const ChatListPage(),
    ),
    GoRoute(
      path: '/chat/:chatId',
      builder: (context, state) {
        final chatId = state.pathParameters['chatId']!;
        return ChatPage(chatId: chatId);
      },
    ),
  ],
);
```

### Navigation Flow

1. **Activity Center** → Tap applicant → Create/Get chat → `/chat/:chatId` (ChatPage)
2. **Activity Center** → Tap hirer → Create/Get chat → `/chat/:chatId` (ChatPage)
3. **HomePage** → "Messages" button → `/chat` (ChatListPage)
4. **ChatListPage** → Tap chat item → `/chat/:chatId` (ChatPage)
5. **ChatPage** → Back button → Previous page

### Navigation Examples

```dart
// Navigate to chat list
context.go('/chat');

// Navigate to specific chat
context.push('/chat/${chatId}');

// Create or get chat and navigate (from Activity Center)
final result = await createOrGetChat(
  userId1: currentUserId,
  userId2: applicantId,
  jobId: jobId,
);
result.fold(
  (failure) => showError(failure.message),
  (chat) => context.push('/chat/${chat.id}'),
);

// Navigate back
context.pop();
```

### Integration with Activity Center

**From Job Applicants List:**
```dart
// When provider taps an applicant
onApplicantTap(String applicantId, String jobId) async {
  context.read<ChatBloc>().add(
    CreateOrGetChatRequested(
      userId1: currentUserId,
      userId2: applicantId,
      jobId: jobId,
      talentId: null,
    ),
  );
  
  // Listen for ChatCreated state
  // Then navigate to /chat/:chatId
}
```

**From Talent Hirers List:**
```dart
// When student taps a hirer
onHirerTap(String hirerId, String talentId) async {
  context.read<ChatBloc>().add(
    CreateOrGetChatRequested(
      userId1: currentUserId,
      userId2: hirerId,
      jobId: null,
      talentId: talentId,
    ),
  );
  
  // Listen for ChatCreated state
  // Then navigate to /chat/:chatId
}
```


## API Notes

### Firestore Operations Summary

#### 1. Create or Get Chat

**Purpose:** Create a new chat or retrieve existing one for a job/talent context

**Flow:**
1. User taps applicant/hirer in Activity Center
2. ChatBloc emits CreateOrGetChatRequested event
3. CreateOrGetChatUseCase validates XOR constraint (jobId OR talentId)
4. ChatRepositoryImpl calls ChatRemoteDataSource.findExistingChat()
5. DataSource queries Firestore for existing chat with same users and context
6. If found: Return existing chat
7. If not found: Call ChatRemoteDataSource.createChat()
8. Firestore generates auto-ID and returns document reference
9. Repository wraps in Right() and returns
10. BLoC emits ChatCreated state
11. UI navigates to ChatPage with chatId

**Query for Existing Chat:**
```dart
// Query chats where users array contains first user
// AND jobId/talentId matches
final query = firestore
  .collection('chats')
  .where('users', arrayContains: users[0])
  .where(jobId != null ? 'job_id' : 'talent_id', isEqualTo: jobId ?? talentId);

// Filter results to ensure both users match
for (var doc in snapshot.docs) {
  final chatUsers = List<String>.from(doc.data()['users']);
  if (chatUsers.toSet().containsAll(users)) {
    return ChatModel.fromFirestore(doc);
  }
}
```

**Create New Chat:**
```dart
final docRef = await firestore.collection('chats').add({
  'users': [userId1, userId2]..sort(),
  'job_id': jobId,
  'talent_id': talentId,
  'last_message': '',
  'last_timestamp': FieldValue.serverTimestamp(),
  'created_at': FieldValue.serverTimestamp(),
});
```

#### 2. Send Message

**Purpose:** Add a message to a chat and update chat's last message

**Flow:**
1. User types message and taps send
2. ChatBloc emits SendMessageRequested event
3. SendMessageUseCase validates non-empty text
4. ChatRepositoryImpl calls ChatRemoteDataSource.sendMessage()
5. DataSource uses Firestore transaction to:
   - Add message to messages subcollection
   - Update chat's lastMessage and lastTimestamp
6. Repository wraps in Right() and returns
7. BLoC emits MessageSent state
8. UI clears input field and scrolls to bottom

**Transaction:**
```dart
await firestore.runTransaction((transaction) async {
  // Add message to subcollection
  final messageRef = firestore
    .collection('chats')
    .doc(chatId)
    .collection('messages')
    .doc();
  transaction.set(messageRef, {
    'sender_id': senderId,
    'text': text,
    'timestamp': FieldValue.serverTimestamp(),
    'attachments': [],
  });
  
  // Update chat document
  final chatRef = firestore.collection('chats').doc(chatId);
  transaction.update(chatRef, {
    'last_message': text,
    'last_timestamp': FieldValue.serverTimestamp(),
  });
});
```


#### 3. Get Messages (Real-time)

**Purpose:** Stream messages for a chat with real-time updates

**Flow:**
1. User opens ChatPage
2. ChatBloc emits LoadMessagesRequested event
3. GetMessagesUseCase calls repository.getMessages()
4. ChatRepositoryImpl calls ChatRemoteDataSource.fetchMessages()
5. DataSource establishes Firestore snapshots() listener
6. Stream emits initial message list
7. BLoC emits MessagesLoaded state
8. UI displays messages with StreamBuilder
9. When new message arrives, stream emits updated list
10. UI automatically updates without user action
11. When ChatPage closes, BLoC cancels subscription

**Stream Query:**
```dart
return firestore
  .collection('chats')
  .doc(chatId)
  .collection('messages')
  .orderBy('timestamp')
  .snapshots()
  .map((snapshot) => snapshot.docs
    .map((doc) => MessageModel.fromFirestore(doc))
    .toList());
```

#### 4. Get User Chats

**Purpose:** Fetch all chats for the logged-in user

**Flow:**
1. User opens ChatListPage
2. ChatBloc emits LoadUserChatsRequested event
3. GetUserChatsUseCase calls repository.getUserChats()
4. ChatRepositoryImpl calls ChatRemoteDataSource.fetchUserChats()
5. DataSource queries Firestore for chats containing userId
6. Results sorted by lastTimestamp descending
7. Repository wraps in Right() and returns
8. BLoC emits UserChatsLoaded state
9. UI displays chat list

**Query:**
```dart
final snapshot = await firestore
  .collection('chats')
  .where('users', arrayContains: userId)
  .orderBy('last_timestamp', descending: true)
  .get();

return snapshot.docs
  .map((doc) => ChatModel.fromFirestore(doc))
  .toList();
```

### When to Update lastMessage and lastTimestamp

- **Only on new message**: When a message is sent via sendMessage()
- **Atomic update**: Using Firestore transaction to ensure consistency
- **Server timestamp**: Using FieldValue.serverTimestamp() for accurate ordering

### Chat Uniqueness Rule

**Query Logic:**
1. Query chats where users array contains one of the user IDs
2. Filter by jobId (if job context) or talentId (if talent context)
3. Iterate results to find exact match with both users
4. If found: Return existing chatId
5. If not found: Create new chat

**Why this approach:**
- Firestore doesn't support querying arrays for exact matches
- array-contains only checks if array contains at least one element
- Must filter results in application code to ensure both users match
- Prevents duplicate chats for same job/talent between same users
