import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/talent/domain/repositories/talent_repository.dart';
import 'package:part_time_pal_2/features/notifications/domain/usecases/send_hire_notification_usecase.dart';

@lazySingleton
class HireTalentUseCase {
  final TalentRepository repository;
  final SendHireNotificationUseCase sendHireNotificationUseCase;

  HireTalentUseCase(this.repository, this.sendHireNotificationUseCase);

  Future<Either<Failure, void>> call(String talentId, String userId) async {
    // Hire talent
    final result = await repository.hireTalent(talentId, userId);

    return result.fold((failure) => Left(failure), (_) async {
      // Get talent details to send notification
      final talentResult = await repository.getTalentById(talentId);

      // Send notification (don't fail the hire operation if notification fails)
      await talentResult.fold((failure) => Future.value(), (talent) async {
        try {
          await sendHireNotificationUseCase(
            targetUserId: talent.userId,
            senderId: userId,
            talentId: talentId,
            title: 'Hire Request',
            body: 'Someone wants to hire you for ${talent.subCategory}',
          );
        } catch (e) {
          // Log error but don't fail the operation
          print('Failed to send hire notification: $e');
        }
      });

      return const Right(null);
    });
  }
}
