import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/chat/domain/entities/chat_entity.dart';
import 'package:part_time_pal_2/features/chat/domain/repositories/chat_repository.dart';

/// Use case for creating a new chat or retrieving an existing one.
///
/// Validates the XOR constraint (exactly one of jobId or talentId must be
/// non-null) and ensures the users array contains exactly 2 user IDs.
@lazySingleton
class CreateOrGetChatUseCase {
  final ChatRepository repository;

  CreateOrGetChatUseCase(this.repository);

  /// Executes the use case.
  ///
  /// Parameters:
  /// - [userId1]: First participant's Firebase Auth UID
  /// - [userId2]: Second participant's Firebase Auth UID
  /// - [jobId]: Reference to job document (null if talent context)
  /// - [talentId]: Reference to talent document (null if job context)
  ///
  /// Returns [Right(ChatEntity)] on success or [Left(Failure)] on error.
  Future<Either<Failure, ChatEntity>> call({
    required String userId1,
    required String userId2,
    String? jobId,
    String? talentId,
  }) async {
    // Validate XOR constraint: exactly one of jobId or talentId must be non-null
    if ((jobId == null && talentId == null) ||
        (jobId != null && talentId != null)) {
      return const Left(
        ValidationFailure(
          'Chat must belong to either a job or talent, not both or neither',
        ),
      );
    }

    // Validate users array contains exactly 2 user IDs
    if (userId1.isEmpty || userId2.isEmpty) {
      return const Left(ValidationFailure('Both user IDs must be provided'));
    }

    if (userId1 == userId2) {
      return const Left(ValidationFailure('Cannot create chat with yourself'));
    }

    // Call repository to create or get chat
    return await repository.createOrGetChat(
      userId1: userId1,
      userId2: userId2,
      jobId: jobId,
      talentId: talentId,
    );
  }
}
