# Requirements Document

## Introduction

The Chat Module enables real-time messaging between providers and students within the context of job applications and talent hires. The module integrates with the existing Jobs and Talents modules to facilitate communication after a provider selects an applicant or a student selects a hirer. Each chat is associated with either a job or a talent, ensuring context-aware conversations.

## Glossary

- **Chat System**: The complete chat feature module within PartTimePal
- **Chat**: A conversation between exactly two users (provider and student) associated with either a job or talent
- **Message**: A single text communication within a chat, including sender, content, and timestamp
- **Provider**: A user who posts jobs or hires talents
- **Student**: A user who applies to jobs or posts talents
- **Job Context**: A chat initiated from a job application flow
- **Talent Context**: A chat initiated from a talent hire flow
- **Activity Center**: The existing module displaying applicants, hirers, applied jobs, and hired talents
- **Chat Document**: A Firestore document representing a conversation
- **Message Subcollection**: A Firestore subcollection containing all messages for a specific chat
- **Real-time Listener**: A Firestore stream subscription that provides live updates

## Requirements

### Requirement 1: Chat Creation from Job Application

**User Story:** As a provider who posted a job, I want to start a chat with a student who applied, so that I can discuss job details and coordinate next steps.

#### Acceptance Criteria

1. WHEN a provider selects an applicant from the job's applicants list, THE Chat System SHALL create or retrieve a chat document with the jobId and both user IDs
2. THE Chat System SHALL prevent creation of duplicate chats by querying for existing chats with the same jobId and user pair
3. WHEN a chat is created, THE Chat System SHALL initialize the document with users array, jobId, null talentId, and creation timestamp
4. THE Chat System SHALL navigate the provider to the chat page after chat creation or retrieval
5. WHERE a chat already exists for the job and user pair, THE Chat System SHALL return the existing chatId

### Requirement 2: Chat Creation from Talent Hire

**User Story:** As a student who posted a talent, I want to start a chat with a provider who hired me, so that I can discuss service details and arrangements.

#### Acceptance Criteria

1. WHEN a student selects a hirer from the talent's hirers list, THE Chat System SHALL create or retrieve a chat document with the talentId and both user IDs
2. THE Chat System SHALL prevent creation of duplicate chats by querying for existing chats with the same talentId and user pair
3. WHEN a chat is created, THE Chat System SHALL initialize the document with users array, talentId, null jobId, and creation timestamp
4. THE Chat System SHALL navigate the student to the chat page after chat creation or retrieval
5. WHERE a chat already exists for the talent and user pair, THE Chat System SHALL return the existing chatId

### Requirement 3: Chat Context Validation

**User Story:** As a system administrator, I want to ensure data integrity in chat documents, so that each chat is properly associated with either a job or talent but never both.

#### Acceptance Criteria

1. THE Chat System SHALL enforce that every chat document contains either a jobId or a talentId
2. THE Chat System SHALL prevent creation of chat documents with both jobId and talentId populated
3. THE Chat System SHALL prevent creation of chat documents with neither jobId nor talentId populated
4. WHEN validating a chat document, THE Chat System SHALL verify exactly one context field (jobId or talentId) is non-null
5. THE Chat System SHALL reject chat creation requests that violate the single-context rule

### Requirement 4: Message Sending

**User Story:** As a chat participant, I want to send text messages to the other user, so that I can communicate about the job or talent.

#### Acceptance Criteria

1. WHEN a user submits a message, THE Chat System SHALL create a message document in the chat's messages subcollection with senderId, text, and timestamp
2. THE Chat System SHALL update the chat document's lastMessage and lastTimestamp fields with the new message content
3. THE Chat System SHALL validate that the message text is non-empty before sending
4. THE Chat System SHALL use Firestore server timestamp for message ordering consistency
5. WHEN message sending succeeds, THE Chat System SHALL clear the input field and scroll to the newest message

### Requirement 5: Real-time Message Display

**User Story:** As a chat participant, I want to see new messages appear instantly, so that I can have a fluid conversation.

#### Acceptance Criteria

1. WHEN a user opens a chat page, THE Chat System SHALL establish a real-time Firestore listener on the messages subcollection
2. THE Chat System SHALL order messages by timestamp in ascending order (oldest first)
3. WHEN a new message arrives, THE Chat System SHALL automatically update the message list without user action
4. THE Chat System SHALL display each message with sender identification, text content, and formatted timestamp
5. WHEN the chat page is closed, THE Chat System SHALL cancel the Firestore listener to prevent memory leaks

### Requirement 6: Chat List Display

**User Story:** As a user, I want to view all my active chats in one place, so that I can easily access ongoing conversations.

#### Acceptance Criteria

1. WHEN a user opens the chat list page, THE Chat System SHALL fetch all chats where the users array contains the current user's ID
2. THE Chat System SHALL display each chat with the other participant's name, last message preview, and timestamp
3. THE Chat System SHALL sort chats by lastTimestamp in descending order (most recent first)
4. THE Chat System SHALL display a job or talent label indicating the context of each chat
5. WHEN no chats exist, THE Chat System SHALL display an empty state message

### Requirement 7: Chat Context Information Display

**User Story:** As a chat participant, I want to see which job or talent the conversation is about, so that I have context for the discussion.

#### Acceptance Criteria

1. WHEN a chat belongs to a job, THE Chat System SHALL display the job title in the chat page header
2. WHEN a chat belongs to a talent, THE Chat System SHALL display the talent category in the chat page header
3. THE Chat System SHALL fetch job or talent details based on the chat's jobId or talentId
4. THE Chat System SHALL display a context badge indicating whether the chat is job-related or talent-related
5. WHERE job or talent details cannot be fetched, THE Chat System SHALL display a generic context label

### Requirement 8: Message Bubble Rendering

**User Story:** As a chat participant, I want to visually distinguish my messages from the other user's messages, so that I can easily follow the conversation flow.

#### Acceptance Criteria

1. WHEN displaying a message sent by the current user, THE Chat System SHALL align the message bubble to the right side
2. WHEN displaying a message sent by the other user, THE Chat System SHALL align the message bubble to the left side
3. THE Chat System SHALL apply different background colors to distinguish sender and receiver messages
4. THE Chat System SHALL display the timestamp below each message bubble
5. THE Chat System SHALL wrap long text content within the message bubble with proper line breaks

### Requirement 9: Chat Navigation Integration

**User Story:** As a user, I want to navigate to chats from the Activity Center, so that I can easily start conversations with applicants or hirers.

#### Acceptance Criteria

1. THE Chat System SHALL provide routes for /chat (chat list) and /chat/:chatId (specific chat)
2. WHEN a user taps an applicant in the Activity Center, THE Chat System SHALL create or retrieve the chat and navigate to /chat/:chatId
3. WHEN a user taps a hirer in the Activity Center, THE Chat System SHALL create or retrieve the chat and navigate to /chat/:chatId
4. THE Chat System SHALL use go_router for type-safe navigation with chatId as a path parameter
5. WHEN navigation fails, THE Chat System SHALL display an error message and remain on the current page

### Requirement 10: Chat Uniqueness Enforcement

**User Story:** As a system administrator, I want to prevent duplicate chats for the same job or talent between the same users, so that conversations remain consolidated.

#### Acceptance Criteria

1. WHEN creating a chat, THE Chat System SHALL query Firestore for existing chats with matching users array and jobId (or talentId)
2. WHERE an existing chat is found, THE Chat System SHALL return the existing chatId without creating a new document
3. WHERE no existing chat is found, THE Chat System SHALL create a new chat document with a unique auto-generated ID
4. THE Chat System SHALL use Firestore compound queries with array-contains and equality filters for uniqueness checks
5. THE Chat System SHALL handle race conditions by checking for duplicates after creation attempts

### Requirement 11: Data Persistence and Synchronization

**User Story:** As a user, I want my chat messages to be reliably stored and synchronized, so that I can access conversation history across devices.

#### Acceptance Criteria

1. THE Chat System SHALL store all chat documents in the "chats" Firestore collection
2. THE Chat System SHALL store all messages in a "messages" subcollection under each chat document
3. WHEN network connectivity is lost, THE Chat System SHALL display an appropriate error message
4. THE Chat System SHALL use Firestore transactions for atomic updates to lastMessage and lastTimestamp
5. WHEN Firestore operations fail, THE Chat System SHALL provide clear error messages to the user

### Requirement 12: Error Handling and User Feedback

**User Story:** As a user, I want clear feedback on my actions and any errors that occur, so that I understand what is happening and can take corrective action.

#### Acceptance Criteria

1. WHEN any chat operation fails, THE Chat System SHALL display a user-friendly error message
2. THE Chat System SHALL show loading indicators during asynchronous operations like chat creation and message fetching
3. WHEN message sending fails, THE Chat System SHALL retain the message text in the input field for retry
4. THE Chat System SHALL provide success confirmations for chat creation
5. WHEN permission errors occur, THE Chat System SHALL explain the required permissions clearly

### Requirement 13: Attachment Support (Future)

**User Story:** As a chat participant, I want to send images or files in the future, so that I can share additional information beyond text.

#### Acceptance Criteria

1. THE Chat System SHALL include an attachments field in the message model as an empty list
2. THE Chat System SHALL provide a stub UI element for attachment functionality
3. THE Chat System SHALL display a "Coming Soon" message when users attempt to add attachments
4. THE Chat System SHALL structure the data model to support future attachment implementation
5. THE Chat System SHALL not implement actual attachment upload or display in the initial version
