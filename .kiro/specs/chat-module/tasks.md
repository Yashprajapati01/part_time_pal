# Implementation Plan

- [x] 1. Set up domain layer entities and repository interface


  - Create ChatEntity with id, users array, jobId, talentId, lastMessage, lastTimestamp, and createdAt fields
  - Create MessageEntity with id, senderId, text, timestamp, and attachments fields
  - Implement Equatable for both entities
  - Define abstract ChatRepository interface with createOrGetChat, sendMessage, getMessages (Stream), and getUserChats methods
  - _Requirements: 1.1, 1.3, 2.1, 2.3, 3.1, 3.4, 4.1_

- [x] 2. Implement domain use cases

  - [x] 2.1 Create CreateOrGetChatUseCase


    - Validate XOR constraint (exactly one of jobId or talentId must be non-null)
    - Validate users array contains exactly 2 user IDs
    - Call repository.createOrGetChat() and return Either result
    - _Requirements: 1.1, 1.2, 1.5, 2.1, 2.2, 2.5, 3.1, 3.4_
  - [x] 2.2 Create SendMessageUseCase


    - Validate message text is non-empty and under 1000 characters
    - Call repository.sendMessage() with chatId and message
    - Return Either<Failure, void>
    - _Requirements: 4.1, 4.3_
  - [x] 2.3 Create GetMessagesUseCase


    - Accept chatId parameter
    - Return Stream<Either<Failure, List<MessageEntity>>>
    - Call repository.getMessages() to establish real-time listener
    - _Requirements: 5.1, 5.2, 5.3_
  - [x] 2.4 Create GetUserChatsUseCase


    - Accept userId parameter
    - Call repository.getUserChats() to fetch all chats for user
    - Return Either<Failure, List<ChatEntity>>
    - _Requirements: 6.1, 6.3_

- [x] 3. Implement data layer models with JSON serialization

  - [x] 3.1 Create ChatModel extending ChatEntity


    - Add @JsonSerializable annotation with fieldRename: FieldRename.snake
    - Implement fromJson, toJson, fromFirestore, and toFirestore methods
    - Handle Firestore Timestamp conversion for lastTimestamp and createdAt
    - Implement copyWith method for immutable updates
    - _Requirements: 1.1, 1.3, 11.1_
  - [x] 3.2 Create MessageModel extending MessageEntity


    - Add @JsonSerializable annotation with fieldRename: FieldRename.snake
    - Implement fromJson, toJson, fromFirestore, and toFirestore methods
    - Handle Firestore Timestamp conversion for timestamp field
    - Implement copyWith method
    - _Requirements: 4.1, 11.2_
  - [x] 3.3 Run build_runner to generate serialization code


    - Execute: flutter pub run build_runner build --delete-conflicting-outputs
    - Verify .g.dart files are generated for both models
    - _Requirements: 11.1, 11.2_

- [x] 4. Implement data source for Firestore operations

  - [x] 4.1 Create ChatRemoteDataSource interface


    - Define createChat, findExistingChat, sendMessage, fetchMessages (Stream), and fetchUserChats methods
    - _Requirements: 1.1, 2.1, 4.1, 5.1, 6.1_
  - [x] 4.2 Implement ChatRemoteDataSourceImpl

    - Inject FirebaseFirestore instance
    - Implement createChat using .add() to chats collection
    - Implement findExistingChat with compound query (array-contains + equality filter)
    - Implement sendMessage using Firestore transaction to atomically add message and update chat
    - Implement fetchMessages using .snapshots() for real-time stream ordered by timestamp
    - Implement fetchUserChats with array-contains query ordered by last_timestamp descending
    - Throw ServerException on Firestore errors
    - _Requirements: 1.1, 1.2, 2.1, 2.2, 4.1, 4.2, 5.1, 5.2, 6.1, 6.2, 10.1, 10.2, 10.3, 11.1, 11.2, 11.3_

- [x] 5. Implement repository implementation

  - [x] 5.1 Create ChatRepositoryImpl implementing ChatRepository


    - Inject ChatRemoteDataSource
    - Implement createOrGetChat with XOR validation and duplicate check
    - Sort users array alphabetically before querying/creating
    - Call dataSource.findExistingChat() first, then dataSource.createChat() if not found
    - Map ServerException to ServerFailure
    - _Requirements: 1.1, 1.2, 1.5, 2.1, 2.2, 2.5, 3.1, 3.2, 3.4, 10.1, 10.2, 10.3, 10.5_
  - [x] 5.2 Implement sendMessage method

    - Validate message text is non-empty
    - Convert MessageEntity to MessageModel
    - Call dataSource.sendMessage()
    - Return Either<Failure, void>
    - _Requirements: 4.1, 4.2, 4.3, 4.4_
  - [x] 5.3 Implement getMessages method

    - Call dataSource.fetchMessages() to get stream
    - Transform stream to Either type with error handling
    - Return Stream<Either<Failure, List<MessageEntity>>>
    - _Requirements: 5.1, 5.2, 5.3, 5.4_
  - [x] 5.4 Implement getUserChats method

    - Call dataSource.fetchUserChats()
    - Map exceptions to Failures
    - Return Either<Failure, List<ChatEntity>>
    - _Requirements: 6.1, 6.2, 6.3_

- [x] 6. Implement BLoC for state management

  - [x] 6.1 Create ChatEvent sealed class with events


    - CreateOrGetChatRequested with userId1, userId2, jobId, talentId
    - SendMessageRequested with chatId and message
    - LoadMessagesRequested with chatId
    - LoadUserChatsRequested with userId
    - All events extend Equatable
    - _Requirements: 1.1, 2.1, 4.1, 5.1, 6.1_
  - [x] 6.2 Create ChatState sealed class with states


    - ChatInitial, ChatLoading, ChatCreated, MessageSent, MessagesLoaded, UserChatsLoaded, ChatError
    - All states extend Equatable
    - ChatCreated contains ChatEntity
    - MessagesLoaded contains List<MessageEntity>
    - UserChatsLoaded contains List<ChatEntity>
    - ChatError contains error message string
    - _Requirements: 1.4, 4.5, 5.4, 6.4, 12.1, 12.2_
  - [x] 6.3 Implement ChatBloc with event handlers


    - Inject all four use cases via constructor
    - Handle CreateOrGetChatRequested: emit ChatLoading, call use case, emit ChatCreated or ChatError
    - Handle SendMessageRequested: emit ChatLoading, call use case, emit MessageSent or ChatError
    - Handle LoadMessagesRequested: subscribe to stream, emit MessagesLoaded on each update
    - Handle LoadUserChatsRequested: emit ChatLoading, call use case, emit UserChatsLoaded or ChatError
    - Cancel stream subscriptions in close() method
    - _Requirements: 1.1, 1.4, 2.1, 2.4, 4.1, 4.5, 5.1, 5.3, 5.4, 5.5, 6.1, 6.4, 12.1, 12.2_

- [x] 7. Create presentation widgets

  - [x] 7.1 Create MessageBubble widget


    - Accept message and isCurrentUser parameters
    - Align right if isCurrentUser, left otherwise
    - Apply different background colors (primary for current user, grey for other)
    - Apply different text colors (white for current user, black for other)
    - Add rounded corners with more rounding on opposite side
    - Display timestamp below bubble in small grey text
    - Set max width to 70% of screen width
    - Add proper padding (12px horizontal, 8px vertical)
    - _Requirements: 8.1, 8.2, 8.3, 8.4, 8.5_
  - [x] 7.2 Create ChatInputField widget


    - Accept onSend callback and chatId parameters
    - Create multi-line TextField with max 5 lines
    - Add send button (paper plane icon) that's enabled only when text is non-empty
    - Add attachment button (paperclip icon) as stub that shows "Coming Soon" toast
    - Clear text field after successful send
    - Prevent sending empty messages
    - _Requirements: 4.1, 4.3, 4.5, 12.3, 13.2, 13.3_
  - [x] 7.3 Create ChatAppBar widget


    - Display back button, other participant's name, and context badge
    - Accept chatId and chat parameters
    - Fetch and display job title if chat has jobId
    - Fetch and display talent category if chat has talentId
    - Style with app theme colors
    - _Requirements: 7.1, 7.2, 7.3, 7.4_

- [x] 8. Implement ChatPage for individual conversations

  - [x] 8.1 Create ChatPage stateful widget


    - Accept chatId as required parameter
    - Inject ChatBloc via context.read
    - Initialize by dispatching LoadMessagesRequested event in initState
    - _Requirements: 5.1, 9.2, 9.3_
  - [x] 8.2 Build UI with ChatAppBar, message list, and ChatInputField

    - Use Scaffold with ChatAppBar as appBar
    - Use StreamBuilder to listen to MessagesLoaded state
    - Display ListView of MessageBubble widgets in reverse order (newest at bottom)
    - Add ChatInputField at bottom
    - Show loading indicator during initial load
    - Auto-scroll to bottom when new message arrives
    - _Requirements: 5.1, 5.2, 5.3, 5.4, 8.1, 8.2, 8.3, 8.4, 8.5_
  - [x] 8.3 Implement message sending

    - Dispatch SendMessageRequested event when user taps send
    - Create MessageEntity with current user's ID, text, and current timestamp
    - Listen for MessageSent state to clear input field
    - Handle ChatError state by showing error snackbar
    - _Requirements: 4.1, 4.5, 12.1, 12.2_

- [x] 9. Implement ChatListPage for all conversations

  - [x] 9.1 Create ChatListPage stateful widget


    - Inject ChatBloc via context.read
    - Dispatch LoadUserChatsRequested event in initState with current user's ID
    - _Requirements: 6.1_
  - [x] 9.2 Build UI with chat list

    - Use Scaffold with AppBar titled "Messages"
    - Use BlocBuilder to react to UserChatsLoaded state
    - Display ListView of chat items with other participant's name, last message preview, and timestamp
    - Show job/talent badge for each chat based on jobId or talentId
    - Format timestamp as relative time ("2m ago", "1h ago", "Yesterday")
    - Truncate last message preview to 50 characters
    - Show empty state "No conversations yet" when list is empty
    - Add pull-to-refresh to reload chats
    - _Requirements: 6.1, 6.2, 6.3, 6.4, 6.5_
  - [x] 9.3 Implement navigation to ChatPage

    - Tap on chat item navigates to /chat/:chatId using context.push
    - Pass chatId as path parameter
    - _Requirements: 9.1, 9.2, 9.4_

- [x] 10. Add navigation routes to app router


  - Update lib/config/router/app_router.dart to add chat routes
  - Add /chat route for ChatListPage
  - Add /chat/:chatId route for ChatPage with chatId path parameter
  - _Requirements: 9.1, 9.2, 9.4_

- [x] 11. Configure dependency injection


  - [x] 11.1 Add injectable annotations to data source, repository, use cases, and BLoC


    - Annotate ChatRemoteDataSourceImpl with @LazySingleton(as: ChatRemoteDataSource)
    - Annotate ChatRepositoryImpl with @LazySingleton(as: ChatRepository)
    - Annotate all use cases with @lazySingleton
    - Annotate ChatBloc with @injectable
    - _Requirements: All requirements (enables dependency injection)_
  - [x] 11.2 Run build_runner to generate injection code


    - Execute: flutter pub run build_runner build --delete-conflicting-outputs
    - Verify injection code is generated
    - _Requirements: All requirements (enables dependency injection)_

- [x] 12. Integrate chat creation from Activity Center

  - [x] 12.1 Add chat button to job applicants list


    - In job details or applicants page, add "Message" button next to each applicant
    - On tap, dispatch CreateOrGetChatRequested with current user, applicant ID, and jobId
    - Listen for ChatCreated state and navigate to /chat/:chatId
    - _Requirements: 1.1, 1.2, 1.4, 9.2, 9.3_
  - [x] 12.2 Add chat button to talent hirers list


    - In talent details or hirers page, add "Message" button next to each hirer
    - On tap, dispatch CreateOrGetChatRequested with current user, hirer ID, and talentId
    - Listen for ChatCreated state and navigate to /chat/:chatId
    - _Requirements: 2.1, 2.2, 2.4, 9.2, 9.3_

- [x] 13. Add Firestore security rules

  - Update firestore.rules to add chat and messages security rules
  - Allow read on chats if user is in users array
  - Allow create on chats if user is in users array and XOR constraint is met
  - Allow update on chats if user is in users array
  - Allow read on messages if user is in parent chat's users array
  - Allow create on messages if user is in parent chat's users array and sender_id matches auth.uid
  - _Requirements: 11.1, 11.2, 11.3, 11.4, 11.5_

- [x] 14. Create Firestore indexes


  - Add composite index for users + last_timestamp in chats collection
  - Add single field index for job_id in chats collection
  - Add single field index for talent_id in chats collection
  - Add single field index for timestamp in messages subcollection
  - _Requirements: 11.1, 11.2, 11.3_
