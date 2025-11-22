import 'package:dartz/dartz.dart';
import 'package:part_time_pal_2/core/error/failures.dart';

abstract class NotificationRepository {
  Future<Either<Failure, void>> initializeFcm();

  Future<Either<Failure, String>> getFcmToken();

  Future<Either<Failure, void>> saveFcmToken(String userId, String token);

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
