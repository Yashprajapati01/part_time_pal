import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/exceptions.dart';
import 'package:part_time_pal_2/features/chat/data/models/chat_model.dart';
import 'package:part_time_pal_2/features/chat/data/models/message_model.dart';

/// Abstract data source interface for chat remote operations.
///
/// Defines methods for interacting with Firestore for chat and message
/// operations.
abstract class ChatRemoteDataSource {
  /// Creates a new chat document in Firestore.
  ///
  /// Returns the created ChatModel with generated ID.
  /// Throws [ServerException] on Firestore errors.
  Future<ChatModel> createChat(ChatModel chat);

  /// Finds an existing chat with the same users and context.
  ///
  /// Returns the existing ChatModel if found, null otherwise.
  /// Throws [ServerException] on Firestore errors.
  Future<ChatModel?> findExistingChat({
    required List<String> users,
    String? jobId,
    String? talentId,
  });

  /// Sends a message in a chat.
  ///
  /// Atomically adds message to subcollection and updates chat's
  /// lastMessage and lastTimestamp.
  /// Throws [ServerException] on Firestore errors.
  Future<void> sendMessage(String chatId, MessageModel message);

  /// Fetches messages for a chat with real-time updates.
  ///
  /// Returns a Stream of MessageModel list ordered by timestamp.
  /// Throws [ServerException] on Firestore errors.
  Stream<List<MessageModel>> fetchMessages(String chatId);

  /// Fetches all chats for a user.
  ///
  /// Returns list of ChatModel sorted by lastTimestamp descending.
  /// Throws [ServerException] on Firestore errors.
  Future<List<ChatModel>> fetchUserChats(String userId);

  /// Fetches a chat by its ID.
  ///
  /// Returns the ChatModel if found.
  /// Throws [ServerException] on Firestore errors or if chat not found.
  Future<ChatModel> getChatById(String chatId);
}

/// Implementation of ChatRemoteDataSource using Firebase Firestore.
@LazySingleton(as: ChatRemoteDataSource)
class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final FirebaseFirestore firestore;

  ChatRemoteDataSourceImpl(this.firestore);

  @override
  Future<ChatModel> createChat(ChatModel chat) async {
    try {
      final docRef = await firestore
          .collection('chats')
          .add(chat.toFirestore());
      return chat.copyWith(id: docRef.id);
    } on FirebaseException catch (e) {
      throw ServerException(
        'Failed to create chat: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw ServerException('Failed to create chat: $e');
    }
  }

  @override
  Future<ChatModel?> findExistingChat({
    required List<String> users,
    String? jobId,
    String? talentId,
  }) async {
    try {
      // Query chats where users array contains first user
      // AND jobId/talentId matches
      final query = firestore
          .collection('chats')
          .where('users', arrayContains: users[0])
          .where(
            jobId != null ? 'job_id' : 'talent_id',
            isEqualTo: jobId ?? talentId,
          );

      final snapshot = await query.get();

      // Filter results to ensure both users match
      for (var doc in snapshot.docs) {
        final chatUsers = List<String>.from(doc.data()['users'] as List);
        if (chatUsers.toSet().containsAll(users)) {
          return ChatModel.fromFirestore(doc);
        }
      }

      return null;
    } on FirebaseException catch (e) {
      throw ServerException(
        'Failed to find existing chat: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw ServerException('Failed to find existing chat: $e');
    }
  }

  @override
  Future<void> sendMessage(String chatId, MessageModel message) async {
    try {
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
    } on FirebaseException catch (e) {
      throw ServerException(
        'Failed to send message: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw ServerException('Failed to send message: $e');
    }
  }

  @override
  Stream<List<MessageModel>> fetchMessages(String chatId) {
    try {
      return firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .orderBy('timestamp')
          .snapshots()
          .map(
            (snapshot) => snapshot.docs
                .map((doc) => MessageModel.fromFirestore(doc))
                .toList(),
          );
    } on FirebaseException catch (e) {
      throw ServerException(
        'Failed to fetch messages: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw ServerException('Failed to fetch messages: $e');
    }
  }

  @override
  Future<List<ChatModel>> fetchUserChats(String userId) async {
    try {
      final snapshot = await firestore
          .collection('chats')
          .where('users', arrayContains: userId)
          .orderBy('last_timestamp', descending: true)
          .get();

      return snapshot.docs.map((doc) => ChatModel.fromFirestore(doc)).toList();
    } on FirebaseException catch (e) {
      throw ServerException(
        'Failed to fetch user chats: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw ServerException('Failed to fetch user chats: $e');
    }
  }

  @override
  Future<ChatModel> getChatById(String chatId) async {
    try {
      final doc = await firestore.collection('chats').doc(chatId).get();

      if (!doc.exists) {
        throw ServerException('Chat not found', code: 'not-found');
      }

      return ChatModel.fromFirestore(doc);
    } on FirebaseException catch (e) {
      throw ServerException('Failed to get chat: ${e.message}', code: e.code);
    } catch (e) {
      throw ServerException('Failed to get chat: $e');
    }
  }
}
