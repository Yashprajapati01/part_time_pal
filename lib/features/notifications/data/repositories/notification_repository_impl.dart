import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/notifications/data/datasources/notification_api_service.dart';
import 'package:part_time_pal_2/features/notifications/data/services/fcm_service.dart';
import 'package:part_time_pal_2/features/notifications/domain/repositories/notification_repository.dart';

@LazySingleton(as: NotificationRepository)
class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationApiService apiService;
  final FcmService fcmService;

  NotificationRepositoryImpl(this.apiService, this.fcmService);

  @override
  Future<Either<Failure, void>> initializeFcm() async {
    try {
      // Request permissions
      final granted = await fcmService.requestPermission();

      if (!granted) {
        return const Left(
          ServerFailure('Notification permissions not granted'),
        );
      }

      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> getFcmToken() async {
    try {
      final token = await fcmService.getToken();

      if (token == null || token.isEmpty) {
        return const Left(ServerFailure('Failed to get FCM token'));
      }

      return Right(token);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveFcmToken(
    String userId,
    String token,
  ) async {
    try {
      await fcmService.saveTokenToFirestore(userId, token);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> sendApplyNotification({
    required String targetUserId,
    required String senderId,
    required String jobId,
    required String title,
    required String body,
  }) async {
    try {
      await apiService.sendApplyNotification(
        targetUserId: targetUserId,
        senderId: senderId,
        jobId: jobId,
        title: title,
        body: body,
      );
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> sendHireNotification({
    required String targetUserId,
    required String senderId,
    required String talentId,
    required String title,
    required String body,
  }) async {
    try {
      await apiService.sendHireNotification(
        targetUserId: targetUserId,
        senderId: senderId,
        talentId: talentId,
        title: title,
        body: body,
      );
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> sendChatNotification({
    required String targetUserId,
    required String senderId,
    required String chatId,
    required String title,
    required String body,
  }) async {
    try {
      await apiService.sendChatNotification(
        targetUserId: targetUserId,
        senderId: senderId,
        chatId: chatId,
        title: title,
        body: body,
      );
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
